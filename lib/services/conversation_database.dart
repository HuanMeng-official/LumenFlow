import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/conversation.dart';
import '../models/conversation_memory.dart';
import '../models/global_memory.dart';
import '../models/memory_note.dart';
import '../models/message.dart';
import '../utils/path_utils.dart';
import 'conversation_database_worker.dart';

/// 分页加载单个会话消息的返回结果。
class ConversationPageResult {
  const ConversationPageResult({
    required this.conversation,
    required this.totalMessageCount,
    required this.hasMoreOlder,
  });

  final Conversation conversation;
  final int totalMessageCount;
  final bool hasMoreOlder;
}

/// 数据库管理类，通过单一归属的后台 DB Worker Isolate 使用 sqlite3 实现对话数据与记忆持久化。
///
/// 数据库结构：
/// 1. conversations：对话元数据和对话级设置（思考模式、预设角色、置顶、绑定平台与模型）。
/// 2. messages：消息正文、思考内容、多版本回复、工具调用记录与 Token 用量。
/// 3. attachments：消息附件（文件、图片等）。
/// 4. conversation_memory：长会话的滚动记忆、情绪快照、角色扮演状态与记忆账本。
/// 5. conversation_memory_notes：模型主动写入、等待合并的记忆便签。
/// 6. global_memories：仅在普通对话生效的跨对话全局记忆。
/// 7. settings：应用级键值数据，例如当前对话 ID 和迁移标记。
///
/// 并发与持久性保障：
/// 1. 单一连接归属：原生 sqlite3.Database 句柄仅在专属后台 Worker Isolate 内打开、读写、checkpoint
///   与关闭，绝不跨 Isolate 共享数据库连接对象。
/// 2. 零并发写锁冲突：主线程不再直接打开数据库文件，所有读写与维护操作全部通过单一 Worker Isolate
///   的 FIFO 消息队列串行执行，并配合 WAL 与 busy_timeout = 5000，彻底避免 database is locked。
/// 3. 批量事务化：所有多语句和批量写入均在 Worker 内包裹于 BEGIN IMMEDIATE TRANSACTION ... COMMIT
///   （失败回滚）并使用预编译语句，避免逐条 fsync。
/// 4. 记忆表刻意不使用外键级联，避免 INSERT OR REPLACE 对话时误删记忆。
class ConversationDatabase {
  // 单例实例
  static final ConversationDatabase _instance =
      ConversationDatabase._internal();
  factory ConversationDatabase() => _instance;

  ConversationDatabase._internal({
    this._databasePath,
    this._preferences,
    this._skipLegacyFileMigration = false,
    this._beforeMigration,
  });

  /// 创建测试专用实例，使用独立数据库路径和可注入的偏好设置。
  @visibleForTesting
  factory ConversationDatabase.forTesting({
    required String databasePath,
    SharedPreferences? preferences,
    bool skipLegacyFileMigration = true,
    Future<void> Function()? beforeMigration,
  }) {
    return ConversationDatabase._internal(
      databasePath: databasePath,
      preferences: preferences,
      skipLegacyFileMigration: skipLegacyFileMigration,
      beforeMigration: beforeMigration,
    );
  }

  final String? _databasePath;
  final SharedPreferences? _preferences;
  final bool _skipLegacyFileMigration;
  final Future<void> Function()? _beforeMigration;

  /// 当前数据库结构版本。
  ///
  /// 1. v1：初始结构，包含 conversations、messages、attachments 和
  ///   settings 表。
  /// 2. v2：对话级设置（思考模式、预设角色开关与 ID、置顶），以及消息的
  ///   多版本字段（variants、active_variant_index）。
  /// 3. v3：新增 conversation_memory，用于长会话的滚动记忆。
  /// 4. v4：新增 conversation_memory_notes，用于模型主动写入、等待合并的
  ///   记忆便签。
  /// 5. v5：conversation_memory 新增 roleplay_state，保存角色扮演的
  ///   结构化状态。
  /// 6. v6：messages 新增 tool_calls，保存每轮回复的工具调用与结果。
  /// 7. v7：新增 global_memories，保存仅在普通对话生效的跨对话全局记忆。
  /// 8. v8：messages 新增 reasoning_duration_ms，保存每轮思考耗时（毫秒）。
  /// 9. v9：messages 新增 token_usage，保存每轮回复的 Token 用量 JSON。
  /// 10. v10：conversations 新增 platform_id 与 model，支持按会话绑定平台和模型。
  /// 11. v11：messages 新增 (conversation_id, timestamp) 复合索引，并建立外部内容
  ///   FTS5（trigram 分词）全文检索虚拟表及自动同步触发器。
  /// 12. v12：修复 updateConversation 触发级联删除绕过 FTS5 触发器的问题，并对存量库重建 FTS5 索引。
  static const int schemaVersion = 12;

  // 专属后台 DB Worker Isolate 通信状态（仅此 Facade 持有通道，绝不持有 sqlite3.Database）。
  Isolate? _workerIsolate;
  SendPort? _workerSendPort;
  ReceivePort? _receivePort;
  ReceivePort? _exitPort;
  int _generation = 0;
  int _nextRequestId = 1;
  final Map<int, Completer<Object?>> _pending = <int, Completer<Object?>>{};

  bool _isReady = false;
  Future<void>? _initFuture;
  int _debugInitCount = 0;

  // 主线程侧的异步锁：保护写入快路径状态、维护窗口与关闭时序。
  Completer<void>? _writeLock;
  Completer<void>? _maintenanceLock;

  // 流式持久化快路径状态：当 toolCalls 与 variants 未变化时，连跨 Isolate 拷贝都直接跳过。
  String? _lastStreamingMessageId;
  List<MessageToolCall>? _lastStreamingToolCalls;
  int _lastStreamingAttachmentCount = -1;

  // 成功初始化的次数，用于验证并发初始化只执行一次。
  @visibleForTesting
  int get debugInitCount => _debugInitCount;

  /// 读取数据库结构版本，用于测试迁移行为。
  @visibleForTesting
  Future<int> debugSchemaVersion() async {
    return (await _invoke<int>('debug_schema_version'));
  }

  /// 测试专用：在后台 DB Worker Isolate 内执行原始 SQL（避免测试代码直接打开同一数据库文件）。
  @visibleForTesting
  Future<void> debugExecute(
    String sql, [
    List<Object?> parameters = const <Object?>[],
  ]) {
    return _synchronized(() async {
      await _invoke<void>('debug_execute', <Object?>[sql, parameters]);
    });
  }

  /// 测试专用：返回当前持有 SQLite 连接的 Worker Isolate 调试名称。
  @visibleForTesting
  Future<String> debugWorkerIsolateName() {
    return _invoke<String>('debug_isolate_name');
  }

  /// 测试专用：返回当前数据库是否已启用 FTS5 trigram 全文检索索引。
  @visibleForTesting
  Future<bool> debugFts5Enabled() {
    return _invoke<bool>('debug_fts5_enabled');
  }

  void _clearStreamingFastPath() {
    _lastStreamingMessageId = null;
    _lastStreamingToolCalls = null;
    _lastStreamingAttachmentCount = -1;
  }

  /// 显式确保后台 DB Worker 已启动并完成建表与结构迁移（绝不暴露底层连接句柄）。
  Future<void> ensureReady() async {
    while (true) {
      final maintenance = _maintenanceLock;
      if (maintenance != null) {
        await maintenance.future;
        continue;
      }
      final pending = _initFuture;
      if (pending != null) {
        await pending;
      } else if (!_isReady || _workerSendPort == null) {
        await _ensureInitialized();
      }
      if (_isReady && _workerSendPort != null && _maintenanceLock == null) {
        return;
      }
    }
  }

  // 等待维护窗口结束并确保后台 DB Worker 已初始化就绪，然后发送一次 RPC。
  Future<T> _invoke<T>(
    String op, [
    List<Object?> args = const <Object?>[],
  ]) async {
    while (true) {
      final maintenance = _maintenanceLock;
      if (maintenance != null) {
        await maintenance.future;
        continue;
      }
      final pending = _initFuture;
      if (pending != null) {
        await pending;
      } else if (!_isReady || _workerSendPort == null) {
        await _ensureInitialized();
      }
      final port = _workerSendPort;
      if (_isReady && port != null && _maintenanceLock == null) {
        final result = await _sendRaw(port, op, args);
        return result as T;
      }
    }
  }

  Future<Object?> _sendRaw(
    SendPort port,
    String op,
    List<Object?> args,
  ) {
    final id = _nextRequestId++;
    final completer = Completer<Object?>();
    _pending[id] = completer;
    port.send(<Object?>[id, op, args]);
    return completer.future;
  }

  Future<SendPort> _spawnWorker() async {
    final existingPort = _workerSendPort;
    if (existingPort != null) return existingPort;

    final gen = ++_generation;
    final receivePort = ReceivePort();
    final exitPort = ReceivePort();
    final readyCompleter = Completer<SendPort>();

    _receivePort = receivePort;
    _exitPort = exitPort;

    receivePort.listen((dynamic message) {
      if (gen != _generation) return;
      if (message is SendPort) {
        if (!readyCompleter.isCompleted) {
          readyCompleter.complete(message);
        }
        return;
      }
      if (message is List && message.length >= 3) {
        final id = message[0] as int;
        final ok = message[1] as bool;
        final payload = message[2];
        final completer = _pending.remove(id);
        if (completer == null || completer.isCompleted) return;
        if (ok) {
          completer.complete(payload);
        } else {
          completer.completeError(rehydrateConversationDbError(payload));
        }
      }
    });

    exitPort.listen((_) {
      if (gen != _generation) return;
      _isReady = false;
      _workerIsolate = null;
      _workerSendPort = null;
      _receivePort?.close();
      _receivePort = null;
      _exitPort?.close();
      _exitPort = null;
      _clearStreamingFastPath();
      if (!readyCompleter.isCompleted) {
        readyCompleter.completeError(
          StateError('ConversationDatabase worker exited before handshake'),
        );
      }
      _failAllPending(
        StateError('ConversationDatabase worker exited unexpectedly'),
      );
    });

    final isolate = await Isolate.spawn<SendPort>(
      conversationDbWorkerMain,
      receivePort.sendPort,
      onExit: exitPort.sendPort,
      debugName: 'LumenFlowDbWorker#$gen',
    );
    if (gen != _generation) {
      isolate.kill(priority: Isolate.immediate);
      throw StateError('ConversationDatabase worker superseded during spawn');
    }

    _workerIsolate = isolate;
    final sendPort = await readyCompleter.future;
    if (gen != _generation) {
      isolate.kill(priority: Isolate.immediate);
      throw StateError('ConversationDatabase worker superseded after handshake');
    }

    _workerSendPort = sendPort;
    return sendPort;
  }

  void _failAllPending(Object error) {
    if (_pending.isEmpty) return;
    final entries = _pending.values.toList(growable: false);
    _pending.clear();
    for (final completer in entries) {
      if (!completer.isCompleted) {
        completer.completeError(error);
      }
    }
  }

  // 优雅关闭后台 DB Worker：等待 FIFO 队列清空 -> WAL checkpoint -> db.close() -> 释放文件句柄。
  Future<void> _shutdownWorker() async {
    _isReady = false;
    _clearStreamingFastPath();

    final port = _workerSendPort;
    final isolate = _workerIsolate;
    final receivePort = _receivePort;
    final exitPort = _exitPort;

    var gracefulClosed = false;
    if (port != null) {
      try {
        await _sendRaw(port, 'shutdown', const <Object?>[]).timeout(
          const Duration(seconds: 5),
        );
        gracefulClosed = true;
      } catch (_) {
        // 超时或 Worker 已异常退出时走强制回收路径。
      }
    }

    _generation++;
    _workerSendPort = null;
    _workerIsolate = null;
    _receivePort = null;
    _exitPort = null;

    receivePort?.close();
    exitPort?.close();
    if (!gracefulClosed) {
      isolate?.kill(priority: Isolate.immediate);
    }
    _failAllPending(StateError('ConversationDatabase closed'));
  }

  /// 在独占维护窗口内关闭数据库并阻止并发重开，用于整库备份恢复与回滚。
  Future<T> runDuringMaintenance<T>(Future<T> Function() action) {
    return _synchronized(() async {
      final gate = Completer<void>();
      _maintenanceLock = gate;
      try {
        final pending = _initFuture;
        if (pending != null) {
          try {
            await pending;
          } catch (_) {
            // 忽略进行中的初始化失败，继续关闭维护。
          }
        }
        _initFuture = null;
        await _shutdownWorker();
        return await action();
      } finally {
        if (identical(_maintenanceLock, gate)) {
          _maintenanceLock = null;
        }
        if (!gate.isCompleted) {
          gate.complete();
        }
      }
    });
  }

  // 单飞初始化：并发调用共享同一个 Future，结束后清除以便失败重试。
  Future<void> _ensureInitialized() {
    final existing = _initFuture;
    if (existing != null) return existing;

    final future = _init();
    _initFuture = future;
    future.then<void>(
      (_) {
        if (identical(_initFuture, future)) {
          _initFuture = null;
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_initFuture, future)) {
          _initFuture = null;
        }
      },
    );
    return future;
  }

  // 初始化数据库：平台路径与 SharedPreferences 在主 Isolate 读取，SQLite 建表与迁移在 DB Worker 执行。
  Future<void> _init() async {
    if (_isReady && _workerSendPort != null) return;

    try {
      if (!_skipLegacyFileMigration) {
        await PathUtils.migrateOldDataIfNeeded();
      }

      final dbPath = _databasePath ?? await PathUtils.getDatabasePath();
      final port = await _spawnWorker();

      final openResult = (await _sendRaw(
        port,
        'open',
        <Object?>[dbPath],
      ) as Map)
          .cast<String, bool>();

      if (openResult['needsLegacyGlobalPrefs'] == true) {
        final prefs = _preferences ?? await SharedPreferences.getInstance();
        final legacyThinking = prefs.getBool('thinking_mode') ?? false;
        final legacyPresetEnabled =
            prefs.getBool('prompt_preset_enabled') ?? false;
        final legacyPresetId = prefs.getString('prompt_preset_id') ?? '';
        await _sendRaw(port, 'backfill_legacy_prefs', <Object?>[
          legacyThinking,
          legacyPresetEnabled,
          legacyPresetId,
        ]);
      }

      // Test-only gate: pauses before prefs migration.
      await _beforeMigration?.call();

      if (openResult['needsPrefsMigration'] == true) {
        final prefs = _preferences ?? await SharedPreferences.getInstance();
        final conversationsString = prefs.getString('conversations');
        final currentConversationId =
            prefs.getString('current_conversation_id');
        await _sendRaw(port, 'migrate_from_prefs', <Object?>[
          conversationsString,
          currentConversationId,
        ]);
      }

      // 只有初始化（含迁移）全部成功后才对外发布就绪状态。
      _isReady = true;
      _debugInitCount++;
    } catch (_) {
      await _shutdownWorker();
      rethrow;
    }
  }

  // 获取异步锁，确保写操作与维护操作按顺序执行。
  Future<T> _synchronized<T>(Future<T> Function() action) async {
    while (_writeLock != null) {
      await _writeLock!.future;
    }

    final lock = Completer<void>();
    _writeLock = lock;
    try {
      return await action();
    } finally {
      _writeLock = null;
      lock.complete();
    }
  }

  /// 获取所有对话（按置顶与更新时间倒序）
  Future<List<Conversation>> getConversations() async {
    final result = await _invoke<List<dynamic>>('get_conversations');
    return result.cast<Conversation>();
  }

  /// 获取跨设备增量同步清单（每个会话的 ID、更新时间戳与消息条数）。
  Future<List<({String id, int updatedAtMs, int messageCount})>>
  getConversationSyncManifest() async {
    final rows = await _invoke<List<dynamic>>('get_sync_manifest');
    return rows
        .cast<List<Object?>>()
        .map(
          (entry) => (
            id: entry[0] as String,
            updatedAtMs: entry[1] as int,
            messageCount: entry[2] as int,
          ),
        )
        .toList(growable: false);
  }

  /// 读取已删除会话的跨设备同步墓碑（conversationId -> deletedAtMs）。
  Future<Map<String, int>> getDeletedConversationTombstones() async {
    final raw = await _invoke<Map<Object?, Object?>>('get_deleted_tombstones');
    return raw.map((k, v) => MapEntry(k as String, (v as num).toInt()));
  }

  /// 记录已删除会话墓碑（用于跨设备同步防复活）。
  Future<void> recordDeletedConversationTombstone(
    String conversationId,
    int deletedAtMs,
  ) {
    return _synchronized(() async {
      await _invoke<void>('record_deleted_tombstone', <Object?>[
        conversationId,
        deletedAtMs,
      ]);
    });
  }

  /// 按标题、消息正文或思考内容搜索对话。
  Future<List<Conversation>> searchConversations(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getConversations();
    final result = await _invoke<List<dynamic>>(
      'search_conversations',
      <Object?>[trimmed],
    );
    return result.cast<Conversation>();
  }

  /// 获取指定对话的完整数据（包含消息与附件）
  Future<Conversation?> getConversationById(String id) {
    return _invoke<Conversation?>('get_conversation_by_id', <Object?>[id]);
  }

  /// 分页加载指定对话的最新或更早一页消息（命中 (conversation_id, timestamp) 复合索引）。
  Future<ConversationPageResult?> getConversationPage(
    String id, {
    int limit = 50,
    DateTime? beforeTimestamp,
    String? beforeMessageId,
  }) async {
    final raw = await _invoke<Map<Object?, Object?>?>(
      'get_conversation_page',
      <Object?>[
        id,
        limit,
        beforeTimestamp?.millisecondsSinceEpoch,
        beforeMessageId,
      ],
    );
    if (raw == null) return null;
    return ConversationPageResult(
      conversation: raw['conversation'] as Conversation,
      totalMessageCount: raw['totalMessageCount'] as int,
      hasMoreOlder: raw['hasMoreOlder'] as bool,
    );
  }

  /// 创建新对话
  Future<Conversation> createConversation({
    required String id,
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
    bool thinkingMode = false,
    bool promptPresetEnabled = false,
    String promptPresetId = '',
    bool isPinned = false,
    String platformId = '',
    String model = '',
  }) {
    return _synchronized(() async {
      return _invoke<Conversation>('create_conversation', <Object?>[
        id,
        title,
        createdAt.millisecondsSinceEpoch,
        updatedAt.millisecondsSinceEpoch,
        thinkingMode,
        promptPresetEnabled,
        promptPresetId,
        isPinned,
        platformId,
        model,
      ]);
    });
  }

  /// 原子导入一个完整对话（包含消息和附件，单个事务内批量预编译写入）。
  Future<void> importConversation(Conversation conversation) {
    return _synchronized(() async {
      await _invoke<void>('import_conversation', <Object?>[conversation]);
    });
  }

  /// 更新对话（单个事务内原子重写消息与附件）。
  Future<void> updateConversation(Conversation conversation) {
    return _synchronized(() async {
      await _invoke<void>('update_conversation', <Object?>[conversation]);
      _clearStreamingFastPath();
    });
  }

  /// 更新会话置顶状态。
  Future<void> updateConversationPinned(
    String conversationId,
    bool isPinned,
  ) {
    return _synchronized(() async {
      await _invoke<void>(
        'update_conversation_pinned',
        <Object?>[conversationId, isPinned],
      );
    });
  }

  /// 只更新会话级偏好，不修改更新时间或消息内容。
  Future<void> updateConversationPreferences(
    String conversationId, {
    required bool thinkingMode,
    required bool promptPresetEnabled,
    required String promptPresetId,
  }) {
    return _synchronized(() async {
      await _invoke<void>('update_conversation_preferences', <Object?>[
        conversationId,
        thinkingMode,
        promptPresetEnabled,
        promptPresetId,
      ]);
    });
  }

  /// 更新会话级绑定的平台与模型，不修改更新时间或消息内容。
  Future<void> updateConversationModel(
    String conversationId, {
    required String platformId,
    required String model,
  }) {
    return _synchronized(() async {
      await _invoke<void>('update_conversation_model', <Object?>[
        conversationId,
        platformId,
        model,
      ]);
    });
  }

  /// 追加一条消息及其附件，并更新对话的最近更新时间。
  Future<void> appendMessage(
    String conversationId,
    Message message,
  ) {
    return _synchronized(() async {
      await _invoke<void>(
        'append_message',
        <Object?>[conversationId, message],
      );
    });
  }

  /// 更新一条消息及其附件；消息不存在时抛出 [StateError]。
  ///
  /// 流式输出期间若 toolCalls、variants 与附件数量未变化，走轻量文本快路径，
  /// 避免在每轮流式落盘时把数 MB 的截图 Base64 跨 Isolate 拷贝和重复 JSON 编码。
  Future<void> updateMessage(Message message) {
    return _synchronized(() async {
      final canUseStreamingFastPath =
          message.status == MessageStatus.sending &&
          message.variants.isEmpty &&
          message.id == _lastStreamingMessageId &&
          identical(message.toolCalls, _lastStreamingToolCalls) &&
          message.attachments.length == _lastStreamingAttachmentCount;

      if (canUseStreamingFastPath) {
        final tokenUsageJson =
            message.tokenUsage == null || !message.tokenUsage!.hasData
            ? null
            : jsonEncode(message.tokenUsage!.toJson());
        await _invoke<void>('update_message_streaming_text', <Object?>[
          message.id,
          message.content,
          message.reasoningContent,
          message.reasoningDurationMs,
          message.status.index,
          tokenUsageJson,
          message.timestamp.millisecondsSinceEpoch,
        ]);
        return;
      }

      await _invoke<void>('update_message_full', <Object?>[message]);

      if (message.status == MessageStatus.sending &&
          message.variants.isEmpty) {
        _lastStreamingMessageId = message.id;
        _lastStreamingToolCalls = message.toolCalls;
        _lastStreamingAttachmentCount = message.attachments.length;
      } else if (_lastStreamingMessageId == message.id) {
        _clearStreamingFastPath();
      }
    });
  }

  /// 删除对话（连带清理记忆，因为没有用 CASCADE 外键）。
  Future<void> deleteConversation(String conversationId) {
    return _synchronized(() async {
      await _invoke<void>('delete_conversation', <Object?>[conversationId]);
      _clearStreamingFastPath();
    });
  }

  /// 读取会话记忆；不存在时返回 null。
  Future<ConversationMemory?> getConversationMemory(String conversationId) {
    return _invoke<ConversationMemory?>(
      'get_conversation_memory',
      <Object?>[conversationId],
    );
  }

  /// 写入/覆盖会话记忆。
  ///
  /// 会话已被删除时直接忽略，避免后台记忆更新在删除之后写回孤儿数据。
  Future<void> saveConversationMemory(
    String conversationId,
    ConversationMemory memory,
  ) {
    return _synchronized(() async {
      await _invoke<void>(
        'save_conversation_memory',
        <Object?>[conversationId, memory],
      );
    });
  }

  /// 删除会话记忆，不影响会话本身。
  Future<void> deleteConversationMemory(
    String conversationId, {
    bool touchUpdatedAt = true,
  }) {
    return _synchronized(() async {
      await _invoke<void>(
        'delete_conversation_memory',
        <Object?>[conversationId, touchUpdatedAt],
      );
    });
  }

  /// 追加一条对话模型主动记录的记忆便签。
  Future<void> appendMemoryNote(MemoryNote note) {
    return _synchronized(() async {
      await _invoke<void>('append_memory_note', <Object?>[note]);
    });
  }

  /// 读取会话的记忆便签；[onlyPending] 为 true 时只返回待合并条目。
  Future<List<MemoryNote>> getMemoryNotes(
    String conversationId, {
    bool onlyPending = false,
  }) async {
    final result = await _invoke<List<dynamic>>(
      'get_memory_notes',
      <Object?>[conversationId, onlyPending],
    );
    return result.cast<MemoryNote>();
  }

  /// 标记便签已被后台维护模型合并（在事务内分批更新）。
  Future<void> markMemoryNotesProcessed(
    String conversationId,
    Iterable<String> noteIds,
  ) async {
    final ids = noteIds.toList(growable: false);
    if (ids.isEmpty) return;

    await _synchronized(() async {
      await _invoke<void>(
        'mark_memory_notes_processed',
        <Object?>[conversationId, ids],
      );
    });
  }

  /// 更新对话标题
  Future<void> updateConversationTitle(String conversationId, String title) {
    return _synchronized(() async {
      await _invoke<void>(
        'update_conversation_title',
        <Object?>[conversationId, title],
      );
    });
  }

  /// 获取当前对话 ID；空字符串视为没有当前对话。
  Future<String?> getCurrentConversationId() {
    return _invoke<String?>('get_current_conversation_id');
  }

  /// 清除当前对话 ID。
  Future<void> clearCurrentConversationId() {
    return _synchronized(() async {
      await _invoke<void>('clear_current_conversation_id');
    });
  }

  /// 判断附件文件是否仍被任意会话引用。
  ///
  /// 历史记录可能混用 / 和 \，因此逐条用 path.equals 归一化比较，
  /// 而不是依赖 SQLite 的精确字符串匹配。
  Future<bool> isAttachmentPathReferenced(String filePath) {
    return _invoke<bool>(
      'is_attachment_path_referenced',
      <Object?>[filePath],
    );
  }

  /// 判断 Computer Use 桌面预览截屏文件是否仍被任意会话消息引用。
  Future<bool> isComputerUsePreviewPathReferenced(String filePath) {
    return _invoke<bool>(
      'is_preview_path_referenced',
      <Object?>[filePath],
    );
  }

  /// 设置当前对话 ID
  Future<void> setCurrentConversationId(String conversationId) {
    return _synchronized(() async {
      await _invoke<void>(
        'set_current_conversation_id',
        <Object?>[conversationId],
      );
    });
  }

  /// 获取对话数量
  Future<int> getConversationCount() {
    return _invoke<int>('get_conversation_count');
  }

  /// 获取全部跨对话全局记忆（按更新时间倒序）。
  Future<List<GlobalMemoryEntry>> getAllGlobalMemories() async {
    final result = await _invoke<List<dynamic>>('get_all_global_memories');
    return result.cast<GlobalMemoryEntry>();
  }

  /// 插入或更新单条跨对话全局记忆。
  Future<void> upsertGlobalMemory(GlobalMemoryEntry entry) {
    return _synchronized(() async {
      await _invoke<void>('upsert_global_memory', <Object?>[entry]);
    });
  }

  /// 删除单条跨对话全局记忆。
  Future<bool> deleteGlobalMemory(String id) {
    return _synchronized(() async {
      return _invoke<bool>('delete_global_memory', <Object?>[id]);
    });
  }

  /// 清空全部跨对话全局记忆。
  Future<void> clearGlobalMemories() {
    return _synchronized(() async {
      await _invoke<void>('clear_global_memories');
    });
  }

  /// 在单个事务中原子替换全部跨对话全局记忆（用于整理去重或导入备份）。
  Future<void> replaceAllGlobalMemories(List<GlobalMemoryEntry> entries) {
    return _synchronized(() async {
      await _invoke<void>(
        'replace_all_global_memories',
        <Object?>[entries.toList(growable: false)],
      );
    });
  }

  /// 仅检索其他「普通对话」（严格排除角色扮演对话与当前对话）的消息候选集。
  ///
  /// 在 SQL 层按关键词做初步 LIKE 过滤（匹配任意关键词），避免将整库消息全部拉进内存。
  Future<List<Map<String, Object?>>> queryOtherNormalConversationMessages({
    required String excludeConversationId,
    required List<String> terms,
    int limit = 200,
  }) async {
    if (terms.isEmpty) return const <Map<String, Object?>>[];
    final result = await _invoke<List<dynamic>>(
      'query_other_normal_messages',
      <Object?>[excludeConversationId, terms.toList(growable: false), limit],
    );
    return result.cast<Map<String, Object?>>();
  }

  /// 仅检索其他「普通对话」的会话记忆摘要与事实候选集。
  Future<List<Map<String, Object?>>> queryOtherNormalConversationMemories({
    required String excludeConversationId,
    int limit = 100,
  }) async {
    final result = await _invoke<List<dynamic>>(
      'query_other_normal_memories',
      <Object?>[excludeConversationId, limit],
    );
    return result.cast<Map<String, Object?>>();
  }

  /// 返回当前实例对应的 SQLite 数据库文件路径。
  Future<String> resolveDatabasePath() async {
    return _databasePath ?? await PathUtils.getDatabasePath();
  }

  /// 使用 VACUUM INTO 在后台 Worker 内导出一致性单文件 SQLite 快照（无需关闭数据库连接，零拷贝传回字节）。
  Future<List<int>> exportSnapshotBytes() {
    return _synchronized(() async {
      final transferable = await _invoke<TransferableTypedData>(
        'export_snapshot_bytes',
      );
      return transferable.materialize().asUint8List();
    });
  }

  /// 重建 FTS5 全文检索索引（用于整库恢复后对齐外部内容表的 rowid）。
  Future<void> rebuildFtsIndexes() {
    return _synchronized(() async {
      await _invoke<void>('rebuild_fts_indexes');
    });
  }

  /// 整库恢复后，将 attachments.file_path 中来自源设备的绝对路径重映射为当前设备的附件目录路径。
  Future<int> remapAttachmentPaths(String targetAttachmentsDirPath) {
    return _synchronized(() async {
      return _invoke<int>(
        'remap_attachment_paths',
        <Object?>[targetAttachmentsDirPath],
      );
    });
  }

  /// 整库恢复后，将 messages.tool_calls 中 Computer Use 截屏路径重映射为当前设备的受管目录路径。
  Future<int> remapComputerUsePreviewPaths(String targetPreviewsDirPath) {
    return _synchronized(() async {
      return _invoke<int>(
        'remap_preview_paths',
        <Object?>[targetPreviewsDirPath],
      );
    });
  }

  /// 获取跨对话全局记忆条目数量。
  Future<int> getGlobalMemoryCount() {
    return _invoke<int>('get_global_memory_count');
  }

  /// 关闭数据库连接与后台 Worker Isolate，并把初始化状态重置为未初始化。
  Future<void> close() async {
    await _synchronized(() async {
      final pending = _initFuture;
      if (pending != null) {
        try {
          await pending;
        } catch (_) {}
      }
      _initFuture = null;
      await _shutdownWorker();
    });
  }
}
