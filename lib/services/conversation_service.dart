import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';
import '../models/conversation.dart';
import '../models/conversation_memory.dart';
import '../models/memory_note.dart';
import '../models/message.dart';
import '../utils/path_utils.dart';
import 'computer_use_preview_store.dart';
import 'conversation/conversation_export_service.dart';
import 'conversation/conversation_fork_service.dart';
import 'conversation/conversation_import_service.dart';
import 'conversation_database.dart';
import 'file_service.dart';
import 'prompt_service.dart';
import 'settings_service.dart';

/// 本地对话发生可跨设备同步的变更类型。
enum ConversationSyncChangeType { upsert, delete }

/// 本地对话变更事件（供局域网无缝流转监听）。
class ConversationSyncChange {
  const ConversationSyncChange({
    required this.type,
    required this.conversationId,
  });

  final ConversationSyncChangeType type;
  final String conversationId;
}

/// 对话服务，管理对话的持久化存储和CRUD操作
///
/// 使用SQLite作为本地存储，存储对话列表和当前对话ID
/// 提供对话的创建、读取、更新、删除等完整功能
///
/// 性能优化:
/// 1. 单例模式，确保缓存全局共享
/// 2. 内存缓存对话列表，减少磁盘IO
/// 3. 异步操作队列防止并发冲突
/// 4. 延迟加载消息，只在需要时加载
///
/// 设计特点:
/// 1. 自动按更新时间排序（最近更新的对话在前）
/// 2. 维护当前对话ID，支持快速切换
/// 3. 线程安全的异步操作
/// 4. 支持从 SharedPreferences 自动迁移数据
class ConversationService {
  // 单例实例
  static final ConversationService _instance = ConversationService._internal();
  factory ConversationService() => _instance;

  ConversationService._internal({
    ConversationDatabase? database,
    PromptService? promptService,
  }) : _db = database ?? ConversationDatabase(),
       _promptService = promptService ?? PromptService() {
    _exportService = ConversationExportService(
      getConversationById: getConversationById,
      getConversationMemory: getConversationMemory,
      getMemoryNotes: getMemoryNotes,
      promptService: _promptService,
    );
    _importService = ConversationImportService(
      db: _db,
      promptService: _promptService,
      runWithoutSyncBroadcast: runWithoutSyncBroadcast,
      onConversationUpserted: _upsertLoadedConversationInCache,
      nextImportedConversationId: () => _generatePrefixedId('imported'),
    );
    _forkService = ConversationForkService(
      db: _db,
      getConversationById: getConversationById,
      getConversationMemory: getConversationMemory,
      getMemoryNotes: getMemoryNotes,
      setCurrentConversationId: setCurrentConversationId,
      onConversationCreated: _upsertLoadedConversationInCache,
      nextForkConversationId: () => _generatePrefixedId('fork'),
    );
  }

  /// 创建测试专用实例，使用独立数据库以避免共享单例缓存。
  @visibleForTesting
  factory ConversationService.forTesting(
    ConversationDatabase database, {
    PromptService? promptService,
  }) {
    return ConversationService._internal(
      database: database,
      promptService: promptService,
    );
  }

  // 数据库与协作者
  final ConversationDatabase _db;
  final PromptService _promptService;
  late final ConversationExportService _exportService;
  late final ConversationImportService _importService;
  late final ConversationForkService _forkService;

  // 内存缓存（由于是单例，实例变量也是全局共享的）
  List<Conversation>? _cachedConversations;
  bool _isCacheDirty = false;
  int _cacheMutationGeneration = 0;

  // 完整消息体 LRU 缓存上限，避免长时间切换会话导致内存持续增长。
  static const int _maxLoadedConversations = 8;

  // 内存缓存已加载消息的对话ID（按最近访问顺序排列，队首最旧）
  final LinkedHashSet<String> _loadedConversationIds = LinkedHashSet<String>();

  final StreamController<ConversationSyncChange> _syncChangeController =
      StreamController<ConversationSyncChange>.broadcast();
  int _suppressSyncBroadcastDepth = 0;

  /// 本地对话变更事件流（用于局域网设备间自动实时同步）。
  Stream<ConversationSyncChange> get syncChanges =>
      _syncChangeController.stream;

  void _emitSyncChange(
    ConversationSyncChangeType type,
    String conversationId,
  ) {
    if (_suppressSyncBroadcastDepth > 0 ||
        conversationId.isEmpty ||
        _syncChangeController.isClosed) {
      return;
    }
    _syncChangeController.add(
      ConversationSyncChange(type: type, conversationId: conversationId),
    );
  }

  /// 在屏蔽同步广播的上下文中执行本地写入（用于应用远端同步，防止回声循环）。
  Future<T> runWithoutSyncBroadcast<T>(Future<T> Function() action) async {
    _suppressSyncBroadcastDepth++;
    try {
      return await action();
    } finally {
      _suppressSyncBroadcastDepth--;
    }
  }

  /// 读取跨设备增量同步清单（每个会话的 ID、更新时间与消息数量）。
  Future<List<({String id, int updatedAtMs, int messageCount})>>
  getConversationSyncManifest() => _db.getConversationSyncManifest();

  /// 读取跨设备删除墓碑（conversationId -> deletedAtMs），防止离线删除在重连后复活。
  Future<Map<String, int>> getDeletedConversationTombstones() =>
      _db.getDeletedConversationTombstones();

  /// 记录跨设备删除墓碑。
  Future<void> recordDeletedConversationTombstone(
    String conversationId,
    int deletedAtMs,
  ) => _db.recordDeletedConversationTombstone(conversationId, deletedAtMs);

  void _markConversationLoaded(String id) {
    _loadedConversationIds.remove(id);
    _loadedConversationIds.add(id);
    while (_loadedConversationIds.length > _maxLoadedConversations) {
      final oldestId = _loadedConversationIds.first;
      _loadedConversationIds.remove(oldestId);
      final cached = _cachedConversations;
      if (cached != null) {
        final index = cached.indexWhere((c) => c.id == oldestId);
        if (index != -1 && cached[index].messages.isNotEmpty) {
          cached[index] = cached[index].copyWith(messages: const []);
        }
      }
    }
  }

  void _upsertLoadedConversationInCache(Conversation conversation) {
    _cacheMutationGeneration++;
    final cached = _cachedConversations;
    if (cached != null) {
      final index = cached.indexWhere((c) => c.id == conversation.id);
      if (index != -1) {
        cached[index] = conversation;
      } else {
        cached.add(conversation);
      }
      _markConversationLoaded(conversation.id);
      _sortConversations(cached);
      _isCacheDirty = false;
    } else {
      _isCacheDirty = true;
    }
    if (conversation.messages.isNotEmpty) {
      _emitSyncChange(ConversationSyncChangeType.upsert, conversation.id);
    }
  }

  // 置顶会话始终排在未置顶会话之前；同组内按更新时间倒序。
  void _sortConversations(List<Conversation> conversations) {
    conversations.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  /// 从本地存储加载所有对话（带缓存）
  /// 返回按更新时间倒序排序的对话列表（最近更新的在前）
  Future<List<Conversation>> loadConversations({
    bool forceReload = false,
  }) async {
    if (_cachedConversations != null && !_isCacheDirty && !forceReload) {
      return List.from(_cachedConversations!);
    }

    final mutationGen = _cacheMutationGeneration;
    final conversations = await _db.getConversations();
    _sortConversations(conversations);

    // 若加载期间发生了并发写操作，不以陈旧快照覆盖新缓存，留待下次刷新重新对齐。
    if (mutationGen != _cacheMutationGeneration) {
      _isCacheDirty = true;
      return _cachedConversations != null
          ? List.from(_cachedConversations!)
          : List.from(conversations);
    }

    _cachedConversations = conversations;
    // The list entries are metadata stubs, not fully loaded conversations.
    _loadedConversationIds.clear();
    _isCacheDirty = false;
    return List.from(conversations);
  }

  /// 搜索标题、消息正文或思考内容；空查询回退到完整列表。
  Future<List<Conversation>> searchConversations(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return loadConversations(forceReload: true);
    }
    return _db.searchConversations(trimmed);
  }

  /// 分页加载指定对话的最新或更早一页消息（超长对话秒开与上滑懒加载）。
  Future<ConversationPageResult?> getConversationPage(
    String conversationId, {
    int limit = 50,
    DateTime? beforeTimestamp,
    String? beforeMessageId,
  }) {
    return _db.getConversationPage(
      conversationId,
      limit: limit,
      beforeTimestamp: beforeTimestamp,
      beforeMessageId: beforeMessageId,
    );
  }

  /// 清除缓存（用于测试或强制重新加载）
  void clearCache() {
    _cacheMutationGeneration++;
    _cachedConversations = null;
    _isCacheDirty = true;
    _loadedConversationIds.clear();
  }

  Future<String?> getCurrentConversationId() async {
    final id = await _db.getCurrentConversationId();
    return (id == null || id.isEmpty) ? null : id;
  }

  Future<void> setCurrentConversationId(String conversationId) async {
    await _db.setCurrentConversationId(conversationId);
  }

  /// 启动时选择要恢复的会话。
  ///
  /// 优先使用仍存在的 current id；否则打开最近一条已有会话。
  /// 返回 null 表示确实没有任何会话，由用户首次发送时再创建，
  /// 避免每次启动都凭空多出一条「新对话」。
  Future<String?> resolveConversationForStartup() async {
    final currentId = await getCurrentConversationId();
    if (currentId != null && currentId.isNotEmpty) {
      final current = await getConversationById(currentId);
      if (current != null) return current.id;
    }

    final conversations = await loadConversations(forceReload: true);
    if (conversations.isEmpty) return null;
    return conversations.first.id;
  }

  static int _conversationIdSequence = 0;

  static String _generateConversationId() {
    final nowMicros = DateTime.now().microsecondsSinceEpoch;
    final seq = _conversationIdSequence++;
    return '${nowMicros}_$seq';
  }

  static String _generatePrefixedId(String prefix) {
    return '${prefix}_${_generateConversationId()}';
  }

  /// 创建新对话
  Future<Conversation> createNewConversation({
    String? title,
    bool thinkingMode = false,
    bool promptPresetEnabled = false,
    String promptPresetId = '',
    String platformId = '',
    String model = '',
  }) async {
    final now = DateTime.now();
    final conversation = Conversation(
      id: _generateConversationId(),
      title: title ?? '新对话',
      createdAt: now,
      updatedAt: now,
      messages: [],
      thinkingMode: thinkingMode,
      promptPresetEnabled: promptPresetEnabled,
      promptPresetId: promptPresetId,
      platformId: platformId,
      model: model,
    );

    await _db.createConversation(
      id: conversation.id,
      title: conversation.title,
      createdAt: conversation.createdAt,
      updatedAt: conversation.updatedAt,
      thinkingMode: conversation.thinkingMode,
      promptPresetEnabled: conversation.promptPresetEnabled,
      promptPresetId: conversation.promptPresetId,
      platformId: conversation.platformId,
      model: conversation.model,
    );

    await setCurrentConversationId(conversation.id);

    _cacheMutationGeneration++;
    final cached = _cachedConversations;
    if (cached != null) {
      cached.insert(0, conversation);
      _sortConversations(cached);
    }
    _isCacheDirty = false;

    return conversation;
  }

  /// 更新对话
  Future<void> updateConversation(Conversation conversation) async {
    final previous = await _db.getConversationById(conversation.id);
    await _db.updateConversation(conversation);

    if (previous != null) {
      await _cleanupRemovedMedia(previous, conversation);
    }

    _cacheMutationGeneration++;
    if (_cachedConversations != null) {
      final index = _cachedConversations!.indexWhere(
        (c) => c.id == conversation.id,
      );
      if (index != -1) {
        _cachedConversations![index] = conversation.copyWith(
          updatedAt: conversation.updatedAt,
        );
        _sortConversations(_cachedConversations!);
      } else {
        _cachedConversations!.insert(
          0,
          conversation.copyWith(updatedAt: conversation.updatedAt),
        );
        _sortConversations(_cachedConversations!);
      }
      _isCacheDirty = false;
      _markConversationLoaded(conversation.id);
    }

    if (conversation.messages.isNotEmpty) {
      _emitSyncChange(ConversationSyncChangeType.upsert, conversation.id);
    }
  }

  /// 更新会话级思考模式与角色预设，不改变消息排序。
  Future<void> updateConversationPreferences(
    String conversationId, {
    required bool thinkingMode,
    required bool promptPresetEnabled,
    required String promptPresetId,
  }) async {
    await _db.updateConversationPreferences(
      conversationId,
      thinkingMode: thinkingMode,
      promptPresetEnabled: promptPresetEnabled,
      promptPresetId: promptPresetId,
    );

    _cacheMutationGeneration++;
    final conversations = _cachedConversations;
    if (conversations != null) {
      final index = conversations.indexWhere(
        (conversation) => conversation.id == conversationId,
      );
      if (index != -1) {
        final now = DateTime.now();
        final prev = conversations[index];
        final nextUpdated = prev.updatedAt.isBefore(now)
            ? now
            : prev.updatedAt.add(const Duration(milliseconds: 1));
        conversations[index] = prev.copyWith(
          thinkingMode: thinkingMode,
          promptPresetEnabled: promptPresetEnabled,
          promptPresetId: promptPresetId,
          updatedAt: nextUpdated,
        );
      }
    }
    _emitSyncChange(ConversationSyncChangeType.upsert, conversationId);
  }

  /// 更新会话级绑定的平台与模型，不改变消息排序。
  Future<void> updateConversationModel(
    String conversationId, {
    required String platformId,
    required String model,
  }) async {
    await _db.updateConversationModel(
      conversationId,
      platformId: platformId,
      model: model,
    );

    _cacheMutationGeneration++;
    final conversations = _cachedConversations;
    if (conversations == null) return;
    final index = conversations.indexWhere(
      (conversation) => conversation.id == conversationId,
    );
    if (index == -1) return;
    conversations[index] = conversations[index].copyWith(
      platformId: platformId,
      model: model,
    );
  }

  /// 更新会话置顶状态并重排缓存。
  Future<void> setConversationPinned(
    String conversationId,
    bool isPinned,
  ) async {
    await _db.updateConversationPinned(conversationId, isPinned);

    _cacheMutationGeneration++;
    final conversations = _cachedConversations;
    if (conversations != null) {
      final index = conversations.indexWhere(
        (conversation) => conversation.id == conversationId,
      );
      if (index != -1) {
        final now = DateTime.now();
        final prev = conversations[index];
        final nextUpdated = prev.updatedAt.isBefore(now)
            ? now
            : prev.updatedAt.add(const Duration(milliseconds: 1));
        conversations[index] = prev.copyWith(
          isPinned: isPinned,
          updatedAt: nextUpdated,
        );
        _sortConversations(conversations);
      }
    }
    _emitSyncChange(ConversationSyncChangeType.upsert, conversationId);
  }

  /// 追加一条消息并同步已加载的缓存。
  Future<void> appendMessage(String conversationId, Message message) async {
    await _db.appendMessage(conversationId, message);
    _applyMessageToCache(conversationId, message);
    if (message.status != MessageStatus.sending) {
      _emitSyncChange(ConversationSyncChangeType.upsert, conversationId);
    }
  }

  /// 更新一条消息并同步已加载的缓存。
  Future<void> updateMessage(String conversationId, Message message) async {
    await _db.updateMessage(message);
    _applyMessageToCache(conversationId, message);
    if (message.status != MessageStatus.sending) {
      _emitSyncChange(ConversationSyncChangeType.upsert, conversationId);
    }
  }

  // 只更新已经完全加载到内存的对话，避免把消息半成品写回列表缓存。
  void _applyMessageToCache(String conversationId, Message message) {
    _cacheMutationGeneration++;
    final conversations = _cachedConversations;
    if (conversations == null) return;

    final conversationIndex = conversations.indexWhere(
      (c) => c.id == conversationId,
    );
    if (conversationIndex == -1) return;

    final now = DateTime.now();
    final touchedAt = message.timestamp.isAfter(now) ? message.timestamp : now;

    final conversation = conversations[conversationIndex];
    if (!_loadedConversationIds.contains(conversationId)) {
      conversations[conversationIndex] = conversation.copyWith(
        updatedAt: touchedAt,
      );
      _sortConversations(conversations);
      return;
    }

    final messages = List<Message>.from(conversation.messages);
    final messageIndex = messages.indexWhere((m) => m.id == message.id);
    if (messageIndex == -1) {
      messages.add(message);
    } else {
      messages[messageIndex] = message;
    }

    conversations[conversationIndex] = conversation.copyWith(
      messages: messages,
      updatedAt: touchedAt,
    );
    _sortConversations(conversations);
  }

  /// 删除对话
  Future<void> deleteConversation(String conversationId) async {
    // 先取出附件路径；删除数据库行后再清理不再被引用的文件。
    final conversation = await getConversationById(conversationId);
    await _db.deleteConversation(conversationId);

    if (conversation != null) {
      final paths = <String>{
        for (final message in conversation.messages)
          for (final attachment in message.attachments)
            if (attachment.filePath != null &&
                attachment.filePath!.isNotEmpty)
              attachment.filePath!,
      };
      if (paths.isNotEmpty) {
        final fileService = FileService();
        final attachmentsDir = await PathUtils.getAttachmentsDirPath();
        for (final attachmentPath in paths) {
          try {
            // 只清理应用附件目录内的托管文件（解析符号链接），绝不删除外部原始文件。
            if (!await PathUtils.isPathWithinDirectory(
              attachmentPath,
              attachmentsDir,
            )) {
              continue;
            }
            if (!await _db.isAttachmentPathReferenced(attachmentPath)) {
              await fileService.deleteAttachment(attachmentPath);
            }
          } catch (error) {
            debugPrint('Could not delete conversation attachment: $error');
          }
        }
      }

      // 同步清理不再被引用的 Computer Use 受管预览截屏文件。
      final previewPaths = ComputerUsePreviewStore.collectPreviewPaths(
        conversation,
      );
      if (previewPaths.isNotEmpty) {
        await ComputerUsePreviewStore.deleteUnreferencedPreviews(
          previewPaths,
          _db.isComputerUsePreviewPathReferenced,
        );
      }
    }

    _cacheMutationGeneration++;
    _cachedConversations?.removeWhere((c) => c.id == conversationId);
    _loadedConversationIds.remove(conversationId);

    final currentId = await getCurrentConversationId();
    if (currentId == conversationId) {
      await _db.clearCurrentConversationId();
    }
    _emitSyncChange(ConversationSyncChangeType.delete, conversationId);
  }

  /// 清理不再被数据库引用的受管 Computer Use 预览截屏文件。
  Future<void> cleanupUnreferencedPreviews(Iterable<String> candidatePaths) {
    return ComputerUsePreviewStore.deleteUnreferencedPreviews(
      candidatePaths,
      _db.isComputerUsePreviewPathReferenced,
    );
  }

  Future<void> _cleanupRemovedMedia(
    Conversation previous,
    Conversation next,
  ) async {
    Set<String> collectAttachmentPaths(Conversation conv) {
      final result = <String>{};
      for (final message in conv.messages) {
        for (final attachment in message.attachments) {
          final filePath = attachment.filePath;
          if (filePath != null && filePath.isNotEmpty) {
            result.add(filePath);
          }
        }
        for (final variant in message.variants) {
          for (final attachment in variant.attachments) {
            final filePath = attachment.filePath;
            if (filePath != null && filePath.isNotEmpty) {
              result.add(filePath);
            }
          }
        }
      }
      return result;
    }

    final removedAttachmentPaths = collectAttachmentPaths(
      previous,
    ).difference(collectAttachmentPaths(next));
    if (removedAttachmentPaths.isNotEmpty) {
      final fileService = FileService();
      final attachmentsDir = await PathUtils.getAttachmentsDirPath();
      for (final attachmentPath in removedAttachmentPaths) {
        try {
          if (!await PathUtils.isPathWithinDirectory(
            attachmentPath,
            attachmentsDir,
          )) {
            continue;
          }
          if (!await _db.isAttachmentPathReferenced(attachmentPath)) {
            await fileService.deleteAttachment(attachmentPath);
          }
        } catch (error) {
          debugPrint('Could not delete removed attachment: $error');
        }
      }
    }

    final removedPreviewPaths = ComputerUsePreviewStore.collectPreviewPaths(
      previous,
    ).difference(ComputerUsePreviewStore.collectPreviewPaths(next));
    if (removedPreviewPaths.isNotEmpty) {
      await cleanupUnreferencedPreviews(removedPreviewPaths);
    }
  }

  /// 读取会话记忆；不存在时返回 null。
  Future<ConversationMemory?> getConversationMemory(String conversationId) =>
      _db.getConversationMemory(conversationId);

  /// 保存会话记忆。
  Future<void> saveConversationMemory(
    String conversationId,
    ConversationMemory memory,
  ) => _db.saveConversationMemory(conversationId, memory);

  /// 删除会话记忆。
  Future<void> deleteConversationMemory(String conversationId) async {
    await _db.deleteConversationMemory(conversationId);
    _cacheMutationGeneration++;
    final conversations = _cachedConversations;
    if (conversations != null) {
      final index = conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        final now = DateTime.now();
        final prev = conversations[index];
        final nextUpdated = prev.updatedAt.isBefore(now)
            ? now
            : prev.updatedAt.add(const Duration(milliseconds: 1));
        conversations[index] = prev.copyWith(updatedAt: nextUpdated);
      }
    }
    _emitSyncChange(ConversationSyncChangeType.upsert, conversationId);
  }

  /// 追加一条对话模型主动记录的记忆便签。
  Future<void> appendMemoryNote(MemoryNote note) => _db.appendMemoryNote(note);

  /// 读取会话记忆便签；[onlyPending] 为 true 时只返回待合并条目。
  Future<List<MemoryNote>> getMemoryNotes(
    String conversationId, {
    bool onlyPending = false,
  }) => _db.getMemoryNotes(conversationId, onlyPending: onlyPending);

  /// 标记便签已被后台维护模型合并。
  Future<void> markMemoryNotesProcessed(
    String conversationId,
    Iterable<String> noteIds,
  ) => _db.markMemoryNotesProcessed(conversationId, noteIds);

  /// 根据ID获取对话（带缓存优化）
  Future<Conversation?> getConversationById(String id) async {
    if (_loadedConversationIds.contains(id) && _cachedConversations != null) {
      try {
        final hit = _cachedConversations!.firstWhere((c) => c.id == id);
        _markConversationLoaded(id);
        return hit;
      } catch (_) {
        // 缓存中找不到，继续从数据库加载
      }
    }

    final conversation = await _db.getConversationById(id);

    if (conversation != null && _cachedConversations != null) {
      final index = _cachedConversations!.indexWhere((c) => c.id == id);
      if (index != -1) {
        _cachedConversations![index] = conversation;
      } else {
        _cachedConversations!.add(conversation);
        _sortConversations(_cachedConversations!);
      }
      _markConversationLoaded(id);
    }

    return conversation;
  }

  /// 更新对话标题
  Future<void> updateConversationTitle(
    String conversationId,
    String title,
  ) async {
    await _db.updateConversationTitle(conversationId, title);

    _cacheMutationGeneration++;
    if (_cachedConversations != null) {
      final index = _cachedConversations!.indexWhere(
        (c) => c.id == conversationId,
      );
      if (index != -1) {
        _cachedConversations![index] = _cachedConversations![index].copyWith(
          title: title,
          updatedAt: DateTime.now(),
        );
        _sortConversations(_cachedConversations!);
      }
    }
    _emitSyncChange(ConversationSyncChangeType.upsert, conversationId);
  }

  /// 导出对话为JSON格式
  Future<Map<String, dynamic>> exportConversationToJson(
    String conversationId,
    AppLocalizations l10n, {
    bool includePresetSnapshot = false,
  }) => _exportService.exportConversationToJson(
    conversationId,
    l10n,
    includePresetSnapshot: includePresetSnapshot,
  );

  /// 导出 v2 对话 .lumenflow 归档。
  Future<List<int>> exportConversationArchive(
    String conversationId,
    AppLocalizations l10n, {
    bool includeCharacter = false,
  }) => _exportService.exportConversationArchive(
    conversationId,
    l10n,
    includeCharacter: includeCharacter,
  );

  /// 从指定消息处分叉出一个新会话，源会话保持不变。
  Future<Conversation> forkConversation({
    required String sourceConversationId,
    required int messageIndex,
    String? messageId,
    required String title,
  }) => _forkService.forkConversation(
    sourceConversationId: sourceConversationId,
    messageIndex: messageIndex,
    messageId: messageId,
    title: title,
  );

  /// 导入 v2 .lumenflow 对话归档。
  Future<Conversation> importConversationArchive({
    required List<int> bytes,
    required AppLocalizations l10n,
    Future<bool> Function(String name)? confirmPresetImport,
  }) => _importService.importConversationArchive(
    bytes: bytes,
    l10n: l10n,
    confirmPresetImport: confirmPresetImport,
  );

  /// 跨设备无缝流转：按原会话 ID 与原消息 ID 原地合并/更新 .lumenflow 对话归档，
  /// 不产生重复的 imported_* 副本，并保留本机已配置的模型绑定。
  Future<({Conversation conversation, bool applied})>
  upsertSyncedConversationArchive({
    required List<int> bytes,
    required AppLocalizations l10n,
    SettingsService? settingsService,
    bool preserveExistingModelBinding = true,
    bool forceOverwrite = false,
  }) => _importService.upsertSyncedConversationArchive(
    bytes: bytes,
    l10n: l10n,
    settingsService: settingsService,
    preserveExistingModelBinding: preserveExistingModelBinding,
    forceOverwrite: forceOverwrite,
  );

  /// 导入裸 JSON 对话文件（不带附件）。
  Future<Conversation> importConversationFromJson({
    required List<int> bytes,
    required AppLocalizations l10n,
    Future<bool> Function(String name)? confirmPresetImport,
  }) => _importService.importConversationFromJson(
    bytes: bytes,
    l10n: l10n,
    confirmPresetImport: confirmPresetImport,
  );

  /// 导出对话为纯文本格式
  Future<String> exportConversationToText(
    String conversationId,
    AppLocalizations l10n,
  ) => _exportService.exportConversationToText(conversationId, l10n);

  /// 导出对话为PDF格式
  Future<List<int>> exportConversationToPdf(
    String conversationId,
    AppLocalizations l10n,
  ) => _exportService.exportConversationToPdf(conversationId, l10n);

  /// 导出对话为指定格式（包含附件）
  Future<List<int>> exportConversationWithAttachments(
    String conversationId,
    String format,
    AppLocalizations l10n, {
    bool includePresetSnapshot = false,
  }) => _exportService.exportConversationWithAttachments(
    conversationId,
    format,
    l10n,
    includePresetSnapshot: includePresetSnapshot,
  );

  /// 保存文件到设备
  Future<Map<String, String>> saveExportFile(
    String fileName,
    List<int> bytes,
  ) => _exportService.saveExportFile(fileName, bytes);
}
