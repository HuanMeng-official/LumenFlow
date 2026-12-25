import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/conversation.dart';
import '../models/conversation_memory.dart';
import '../models/memory_note.dart';
import '../models/message.dart';
import '../models/preset_import_result.dart';
import '../models/prompt_preset.dart';
import '../l10n/app_localizations.dart';

import 'dart:io';

import 'version_service.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:archive/archive.dart';
import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as path;

import '../models/attachment.dart';
import '../utils/file_save_utils.dart';
import '../utils/path_utils.dart';

import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'computer_use_preview_store.dart';

import 'conversation_archive_payload.dart';
import 'conversation_database.dart';
import 'file_service.dart';
import 'lumenflow_archive.dart';
import 'memory_transfer.dart';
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
       _promptService = promptService ?? PromptService();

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

  // 数据库实例
  final ConversationDatabase _db;
  final PromptService _promptService;

  static pw.Font? _pdfRegularFont;
  static pw.Font? _pdfBoldFont;

  Future<(pw.Font, pw.Font)> _loadPdfFonts() async {
    final regular = _pdfRegularFont ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansSC-Regular.ttf'),
    );
    final bold = _pdfBoldFont ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansSC-Bold.ttf'),
    );
    return (regular, bold);
  }

  // 内存缓存（由于是单例，实例变量也是全局共享的）
  List<Conversation>? _cachedConversations;
  bool _isCacheDirty = false;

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
    // 如果缓存存在且未脏，直接返回缓存
    if (_cachedConversations != null && !_isCacheDirty && !forceReload) {
      return List.from(_cachedConversations!);
    }

    final conversations = await _db.getConversations();
    _sortConversations(conversations);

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

  /// 创建新对话
  Future<Conversation> createNewConversation({
    String? title,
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

    // 更新缓存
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
    await _db.updateConversation(conversation);

    // 更新缓存
    if (_cachedConversations != null) {
      final index = _cachedConversations!.indexWhere(
        (c) => c.id == conversation.id,
      );
      if (index != -1) {
        _cachedConversations![index] = conversation.copyWith(
          updatedAt: conversation.updatedAt,
        );
        // 重新排序，确保置顶和最新对话在前面
        _sortConversations(_cachedConversations!);
      } else {
        // 如果对话不存在，添加它
        _cachedConversations!.insert(
          0,
          conversation.copyWith(updatedAt: conversation.updatedAt),
        );
        _sortConversations(_cachedConversations!);
      }
      _isCacheDirty = false;
    }

    if (_cachedConversations != null) {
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

    final conversations = _cachedConversations;
    if (conversations == null) return;
    final index = conversations.indexWhere(
      (conversation) => conversation.id == conversationId,
    );
    if (index == -1) return;
    conversations[index] = conversations[index].copyWith(
      thinkingMode: thinkingMode,
      promptPresetEnabled: promptPresetEnabled,
      promptPresetId: promptPresetId,
    );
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

    final conversations = _cachedConversations;
    if (conversations == null) return;
    final index = conversations.indexWhere(
      (conversation) => conversation.id == conversationId,
    );
    if (index == -1) return;
    conversations[index] = conversations[index].copyWith(isPinned: isPinned);
    _sortConversations(conversations);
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
      final fileService = FileService();
      final attachmentsDir = path.normalize(
        await PathUtils.getAttachmentsDirPath(),
      );
      for (final attachmentPath in paths) {
        try {
          final normalizedPath = path.normalize(attachmentPath);
          // 只清理应用附件目录内的托管文件，绝不删除用户选择的原始文件。
          if (!path.isWithin(attachmentsDir, normalizedPath)) continue;
          if (!await _db.isAttachmentPathReferenced(attachmentPath)) {
            await fileService.deleteAttachment(attachmentPath);
          }
        } catch (error) {
          debugPrint('Could not delete conversation attachment: $error');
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

    // 更新缓存
    _cachedConversations?.removeWhere((c) => c.id == conversationId);
    _loadedConversationIds.remove(conversationId);

    final currentId = await getCurrentConversationId();
    if (currentId == conversationId) {
      await _db.clearCurrentConversationId();
    }
    _emitSyncChange(ConversationSyncChangeType.delete, conversationId);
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
  Future<void> deleteConversationMemory(String conversationId) =>
      _db.deleteConversationMemory(conversationId);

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
    // 先检查缓存
    if (_loadedConversationIds.contains(id) && _cachedConversations != null) {
      try {
        final hit = _cachedConversations!.firstWhere((c) => c.id == id);
        _markConversationLoaded(id);
        return hit;
      } catch (e) {
        // 缓存中找不到，继续从数据库加载
      }
    }

    // 从数据库加载完整对话
    final conversation = await _db.getConversationById(id);

    if (conversation != null) {
      // 更新缓存；只有真正存入了完整对话才标记为已加载
      if (_cachedConversations != null) {
        final index = _cachedConversations!.indexWhere((c) => c.id == id);
        if (index != -1) {
          _cachedConversations![index] = conversation;
        } else {
          _cachedConversations!.add(conversation);
          _sortConversations(_cachedConversations!);
        }
        _markConversationLoaded(id);
      }
    }

    return conversation;
  }

  /// 更新对话标题
  Future<void> updateConversationTitle(
    String conversationId,
    String title,
  ) async {
    await _db.updateConversationTitle(conversationId, title);

    // 更新缓存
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

  String _presetContentHash(PromptPreset preset) {
    return preset.contentHash ??
        sha256
            .convert(
              utf8.encode(
                PromptService.normalizePresetContent(preset.systemPrompt),
              ),
            )
            .toString();
  }

  // 构建导出快照。内置预设只写 id；用户预设携带正文，便于跨设备恢复。
  Future<Map<String, dynamic>?> _buildPresetSnapshot(
    Conversation conversation,
    bool includePresetSnapshot,
  ) async {
    if (!includePresetSnapshot ||
        !conversation.promptPresetEnabled ||
        conversation.promptPresetId.isEmpty) {
      return null;
    }

    final preset = await _promptService.findPresetById(
      conversation.promptPresetId,
    );
    if (preset == null) {
      return {'id': conversation.promptPresetId};
    }
    if (!preset.id.startsWith('user_')) {
      return {'id': preset.id};
    }
    return {
      'id': preset.id,
      'name': preset.name,
      'author': preset.author,
      'version': preset.version,
      'content_hash': _presetContentHash(preset),
      'system_prompt': preset.systemPrompt,
    };
  }

  /// 导出对话为JSON格式
  /// 返回原始对话的JSON表示
  Future<Map<String, dynamic>> exportConversationToJson(
    String conversationId,
    AppLocalizations l10n, {
    bool includePresetSnapshot = false,
  }) async {
    final conversation = await getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }
    final exportable =
        await ComputerUsePreviewStore.inlineConversationForExport(conversation);
    final json = exportable.toJson();
    final memory = await getConversationMemory(conversationId);
    if (memory != null && !memory.isEmpty) {
      json['memory'] = memory.toJson();
    }
    final pendingNotes = await getMemoryNotes(
      conversationId,
      onlyPending: true,
    );
    if (pendingNotes.isNotEmpty) {
      json['memory_notes'] = pendingNotes.map((note) => note.toJson()).toList();
    }
    final snapshot = await _buildPresetSnapshot(
      conversation,
      includePresetSnapshot,
    );
    if (snapshot != null) {
      json['prompt_preset_snapshot'] = snapshot;
    }
    return json;
  }

  /// 导出 v2 对话 .lumenflow 归档。
  Future<List<int>> exportConversationArchive(
    String conversationId,
    AppLocalizations l10n, {
    bool includeCharacter = false,
  }) async {
    final conversation = await getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }

    PromptPreset? preset;
    if (includeCharacter &&
        conversation.promptPresetEnabled &&
        conversation.promptPresetId.isNotEmpty) {
      preset = await _promptService.findPresetById(
        conversation.promptPresetId,
      );
    }

    var conversationJson = await exportConversationToJson(
      conversationId,
      l10n,
    );

    final attachmentFiles = await _collectAttachmentFiles(conversation);
    final attachments = <String, List<int>>{};
    var attachmentIndex = 1;
    for (final entry in attachmentFiles.entries) {
      final bytes = await File(entry.key).readAsBytes();
      final base = _safeAttachmentName(
        entry.value.fileName,
        attachmentIndex,
      );
      attachments['conversation/attachments/${attachmentIndex}_$base'] =
          bytes;
      attachmentIndex++;
    }

    CharacterArchiveFiles? character;
    if (includeCharacter && preset != null && !preset.isBroken) {
      final promptFile = preset.promptFile;
      final canExportCharacter =
          promptFile == null
              ? preset.systemPrompt.trimLeft().startsWith(
                  '<system_instruction',
                )
              : !promptFile.toLowerCase().endsWith('.txt');
      if (canExportCharacter) {
        try {
          final characterArchiveBytes =
              await _promptService.exportCharacterCardArchive(preset);
          final characterArchive = await LumenflowArchive.readAsync(
            characterArchiveBytes,
          );
          final xml = characterArchive.files['character/character.xml'];
          if (xml != null) {
            final stageFiles = <String, List<int>>{
              for (final entry in characterArchive.files.entries)
                if (entry.key.startsWith('character/stages/'))
                  entry.key: entry.value,
            };
            character = CharacterArchiveFiles(
              meta: characterArchive.files['character/meta.json'],
              xml: xml,
              worldInfo:
                  characterArchive.files['character/world_info.json'],
              growth: characterArchive.files['character/growth.json'],
              avatar: characterArchive.files['character/avatar.png'],
              illustration:
                  characterArchive.files['character/illustration.png'],
              stageFiles: stageFiles,
            );
          }
        } catch (error) {
          debugPrint('Skipping character archive in conversation export: $error');
        }
      }
    }
    if (includeCharacter && character == null && preset != null) {
      // 非 XML 或无法读取的角色卡改用快照，避免整个对话导出失败。
      conversationJson = await exportConversationToJson(
        conversationId,
        l10n,
        includePresetSnapshot: true,
      );
    }

    final versionInfo = await VersionService().getVersionInfo();
    return ConversationArchivePayload.buildArchiveAsync(
      conversation: conversationJson,
      attachments: attachments,
      character: character,
      title: conversation.title,
      language: l10n.localeName,
      appVersion: versionInfo['version'] ?? 'unknown',
    );
  }

  String _safeAttachmentName(String raw, int index) {
    final name = _sanitizeAttachmentName(raw);
    return name == 'attachment' ? 'attachment_$index' : name;
  }

  /// 从指定消息处分叉出一个新会话，源会话保持不变。
  ///
  /// 优先按 [messageId] 在完整历史中定位分叉点，避免前端分页切片导致索引偏移。
  Future<Conversation> forkConversation({
    required String sourceConversationId,
    required int messageIndex,
    String? messageId,
    required String title,
  }) async {
    final source = await getConversationById(sourceConversationId);
    if (source == null || source.messages.isEmpty) {
      throw StateError('Conversation not found');
    }
    final resolvedIndex = (messageId != null && messageId.isNotEmpty)
        ? source.messages.indexWhere((m) => m.id == messageId)
        : messageIndex;
    if (resolvedIndex < 0 || resolvedIndex >= source.messages.length) {
      throw StateError('Message not found');
    }

    final stamp = DateTime.now().microsecondsSinceEpoch;
    final forkId = 'fork_$stamp';
    final messages = <Message>[];
    final messageIdMap = <String, String>{};
    final fileService = FileService();
    for (var index = 0; index <= resolvedIndex; index++) {
      final sourceMessage = source.messages[index];
      final messageId = '${forkId}_m$index';
      messageIdMap[sourceMessage.id] = messageId;
      final attachments = <Attachment>[];
      for (
        var attachmentIndex = 0;
        attachmentIndex < sourceMessage.attachments.length;
        attachmentIndex++
      ) {
        final attachment = sourceMessage.attachments[attachmentIndex];
        // 复制附件文件，避免源会话删除后分叉会话的附件一起失效。
        String? copiedPath;
        if (attachment.filePath != null && attachment.filePath!.isNotEmpty) {
          try {
            final attachmentsDirPath = await PathUtils.getAttachmentsDirPath();
            if (await PathUtils.isPathWithinDirectory(
              attachment.filePath!,
              attachmentsDirPath,
            )) {
              final sourceFile = File(attachment.filePath!);
              if (await sourceFile.exists()) {
                copiedPath = await fileService.saveAttachment(sourceFile);
              }
            }
          } catch (error) {
            debugPrint('Could not copy fork attachment: $error');
          }
        }
        attachments.add(
          Attachment(
            id: '${messageId}_a$attachmentIndex',
            fileName: attachment.fileName,
            filePath: copiedPath,
            url: attachment.url,
            type: attachment.type,
            fileSize: attachment.fileSize,
            mimeType: attachment.mimeType,
            createdAt: attachment.createdAt,
          ),
        );
      }

      messages.add(
        Message(
          id: messageId,
          content: sourceMessage.content,
          reasoningContent: sourceMessage.reasoningContent,
          reasoningDurationMs: sourceMessage.reasoningDurationMs,
          tokenUsage: sourceMessage.tokenUsage,
          isUser: sourceMessage.isUser,
          timestamp: sourceMessage.timestamp,
          status: sourceMessage.status == MessageStatus.sending
              ? MessageStatus.sent
              : sourceMessage.status,
          attachments: attachments,
          variants: sourceMessage.variants,
          activeVariantIndex: sourceMessage.activeVariantIndex,
          toolCalls: sourceMessage.toolCalls,
        ),
      );
    }

    final fork = Conversation(
      id: forkId,
      title: title,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      messages: messages,
      thinkingMode: source.thinkingMode,
      promptPresetEnabled: source.promptPresetEnabled,
      promptPresetId: source.promptPresetId,
      platformId: source.platformId,
      model: source.model,
    );

    await _db.importConversation(fork);

    // 记忆与待合并便签也随分叉走，避免长对话首次发送时重新整理。
    try {
      final sourceMemory = await getConversationMemory(sourceConversationId);
      if (sourceMemory != null &&
          (!sourceMemory.isEmpty ||
              sourceMemory.coveredUntilMessageId != null)) {
        final remapped = remapImportedMemory(
          sourceMemory,
          messageIdMap: messageIdMap,
          importedMessages: messages,
        );
        await _db.saveConversationMemory(forkId, remapped);
      }

      final pendingNotes = await getMemoryNotes(
        sourceConversationId,
        onlyPending: true,
      );
      var noteIndex = 0;
      for (final note in pendingNotes) {
        final oldSource = note.sourceMessageId;
        if (oldSource != null && !messageIdMap.containsKey(oldSource)) {
          continue;
        }
        await _db.appendMemoryNote(
          MemoryNote(
            id: '${forkId}_note_${noteIndex++}',
            conversationId: forkId,
            kind: note.kind,
            text: note.text,
            quote: note.quote,
            reason: note.reason,
            sourceMessageId: oldSource == null ? null : messageIdMap[oldSource],
            createdAt: note.createdAt,
            status: MemoryNoteStatus.pending,
          ),
        );
      }
    } catch (error) {
      debugPrint('Could not copy fork memory: $error');
    }

    final cached = _cachedConversations;
    if (cached != null) {
      cached.add(fork);
      _markConversationLoaded(fork.id);
      _sortConversations(cached);
      _isCacheDirty = false;
    } else {
      _isCacheDirty = true;
    }
    await setCurrentConversationId(fork.id);
    return fork;
  }

  /// 导入 v2 .lumenflow 对话归档。
  Future<Conversation> importConversationArchive({
    required List<int> bytes,
    required AppLocalizations l10n,
    Future<bool> Function(String name)? confirmPresetImport,
  }) async {
    final ConversationArchivePayload payload;
    try {
      payload = ConversationArchivePayload.parse(
        await LumenflowArchive.readAsync(bytes),
      );
    } on FormatException catch (error) {
      if (error.message.contains('Legacy lumenflow v1') ||
          error.message.contains('Missing character')) {
        rethrow;
      }
      throw FormatException(l10n.conversationImportInvalid);
    } catch (_) {
      throw FormatException(l10n.conversationImportInvalid);
    }
    return _importConversationPayload(
      payload,
      l10n: l10n,
      confirmPresetImport: confirmPresetImport,
    );
  }

  /// 跨设备无缝流转：按原会话 ID 与原消息 ID 原地合并/更新 .lumenflow 对话归档，
  /// 不产生重复的 imported_* 副本，并保留本机已配置的模型绑定。
  Future<({Conversation conversation, bool applied})>
  upsertSyncedConversationArchive({
    required List<int> bytes,
    required AppLocalizations l10n,
    SettingsService? settingsService,
    bool preserveExistingModelBinding = true,
    bool forceOverwrite = false,
  }) async {
    final ConversationArchivePayload payload;
    try {
      payload = ConversationArchivePayload.parse(
        await LumenflowArchive.readAsync(bytes),
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw FormatException(l10n.conversationImportInvalid);
    }

    return runWithoutSyncBroadcast(() async {
      final rawMap = payload.conversation;
      final Conversation incoming;
      try {
        incoming = Conversation.fromJson(rawMap);
      } catch (_) {
        throw FormatException(l10n.conversationImportInvalid);
      }

      final existing = await _db.getConversationById(incoming.id);
      if (existing != null && !forceOverwrite) {
        if (incoming.updatedAt.isBefore(existing.updatedAt)) {
          return (conversation: existing, applied: false);
        }
        if (incoming.updatedAt.isAtSameMomentAs(existing.updatedAt) &&
            incoming.messages.length <= existing.messages.length &&
            _hasIdenticalConversationSnapshot(existing, incoming)) {
          return (conversation: existing, applied: false);
        }
      }

      var syncedPresetId = incoming.promptPresetId;
      final rawSnapshot = rawMap['prompt_preset_snapshot'];
      if (rawSnapshot is Map) {
        final snapshot = rawSnapshot.cast<String, dynamic>();
        final snapshotId = (snapshot['id'] as String?) ?? syncedPresetId;
        final targetId = syncedPresetId.isNotEmpty
            ? syncedPresetId
            : snapshotId;
        final snapshotContent =
            (snapshot['system_prompt'] as String?)?.trim() ?? '';
        final snapshotHash = snapshot['content_hash'] as String?;
        final local = targetId.isEmpty
            ? null
            : await _promptService.findPresetById(targetId);

        if (local == null && snapshotContent.isNotEmpty) {
          final name = (snapshot['name'] as String?) ?? targetId;
          final created = await _promptService.importPresetFromSnapshot(
            name: name,
            content: snapshotContent,
            author: snapshot['author'] as String?,
            version: snapshot['version'] as String?,
            contentHash: snapshotHash,
          );
          syncedPresetId = created.id;
        } else if (local != null &&
            snapshotHash != null &&
            snapshotContent.isNotEmpty) {
          final localHash = _presetContentHash(local);
          if (localHash != snapshotHash) {
            final created = await _promptService.importPresetFromSnapshot(
              name: (snapshot['name'] as String?) ?? local.name,
              content: snapshotContent,
              author: snapshot['author'] as String?,
              version: snapshot['version'] as String?,
              contentHash: snapshotHash,
            );
            syncedPresetId = created.id;
          }
        }
      }

      if (payload.character != null) {
        final characterName = _characterName(
          payload.character!,
          incoming.title,
        );
        final local = syncedPresetId.isEmpty
            ? null
            : await _promptService.findPresetById(syncedPresetId);
        if (local == null) {
          final characterBytes = _buildCharacterArchive(
            payload.character!,
            characterName,
            l10n.localeName,
          );
          try {
            final created = await _promptService.importCharacterCardArchive(
              characterBytes,
            );
            syncedPresetId = created.id;
          } on PresetDuplicateException catch (duplicate) {
            syncedPresetId = duplicate.existing.id;
          } catch (error) {
            debugPrint('Skipping embedded character card during sync: $error');
          }
        } else {
          syncedPresetId = local.id;
        }
      }

      // 复用已有本地附件路径，避免重复落盘；仅新出现的附件才写入磁盘。
      final existingAttachmentsById = <String, Attachment>{};
      if (existing != null) {
        for (final msg in existing.messages) {
          for (final att in msg.attachments) {
            existingAttachmentsById[att.id] = att;
          }
        }
      }

      final fileService = FileService();
      final attachmentEntries = payload.attachments;
      final usedAttachmentEntries = <String>{};
      final messages = <Message>[];

      for (final message in incoming.messages) {
        final attachments = <Attachment>[];
        for (final attachment in message.attachments) {
          final entryName = _findAttachmentEntry(
            attachmentEntries,
            usedAttachmentEntries,
            attachment.fileName,
          );
          String? savedPath;
          int? importedSize;

          final localAtt = existingAttachmentsById[attachment.id];
          if (localAtt != null &&
              localAtt.filePath != null &&
              localAtt.filePath!.isNotEmpty &&
              await File(localAtt.filePath!).exists()) {
            savedPath = localAtt.filePath;
            importedSize = localAtt.fileSize;
            if (entryName != null) {
              usedAttachmentEntries.add(entryName);
            }
          } else if (entryName != null) {
            usedAttachmentEntries.add(entryName);
            final data = attachmentEntries[entryName]!;
            savedPath = await fileService.saveAttachmentBytes(
              data,
              attachment.fileName,
            );
            importedSize = data.length;
          }

          attachments.add(
            Attachment(
              id: attachment.id,
              fileName: attachment.fileName,
              filePath: savedPath,
              url: attachment.url,
              type: attachment.type,
              fileSize: importedSize ?? attachment.fileSize,
              mimeType: attachment.mimeType,
              createdAt: attachment.createdAt,
            ),
          );
        }

        messages.add(
          Message(
            id: message.id,
            content: message.content,
            reasoningContent: message.reasoningContent,
            reasoningDurationMs: message.reasoningDurationMs,
            tokenUsage: message.tokenUsage,
            isUser: message.isUser,
            timestamp: message.timestamp,
            status: message.status == MessageStatus.sending
                ? MessageStatus.sent
                : message.status,
            attachments: attachments,
            variants: message.variants,
            activeVariantIndex: message.activeVariantIndex,
            toolCalls: message.toolCalls,
          ),
        );
      }

      String resolvedPlatformId;
      String resolvedModel;
      if (existing != null && preserveExistingModelBinding) {
        resolvedPlatformId = existing.platformId;
        resolvedModel = existing.model;
      } else {
        final sanitized = await (settingsService ?? SettingsService())
            .sanitizeConversationModelBinding(
              platformId: incoming.platformId,
              model: incoming.model,
            );
        resolvedPlatformId = sanitized.platformId;
        resolvedModel = sanitized.model;
      }

      final merged = Conversation(
        id: incoming.id,
        title: incoming.title.trim().isEmpty
            ? l10n.newConversation
            : incoming.title,
        createdAt: existing?.createdAt ?? incoming.createdAt,
        updatedAt: incoming.updatedAt,
        messages: messages,
        thinkingMode: incoming.thinkingMode,
        promptPresetEnabled: incoming.promptPresetEnabled,
        promptPresetId: syncedPresetId,
        isPinned: incoming.isPinned,
        platformId: resolvedPlatformId,
        model: resolvedModel,
      );

      final sanitizedMerged =
          ComputerUsePreviewStore.stripUntrustedPreviewPaths(merged);
      final externalizedMerged =
          await ComputerUsePreviewStore.externalizeConversation(
            sanitizedMerged,
          );
      await _db.updateConversation(externalizedMerged);

      final rawMemory = rawMap['memory'];
      if (rawMemory is Map) {
        try {
          final memory = ConversationMemory.fromJson(
            rawMemory.cast<String, dynamic>(),
          );
          if (!memory.isEmpty || memory.coveredUntilMessageId != null) {
            await _db.saveConversationMemory(merged.id, memory);
          }
        } catch (_) {}
      }

      final rawNotes = rawMap['memory_notes'];
      if (rawNotes is List) {
        final existingNotes = await _db.getMemoryNotes(merged.id);
        final existingNoteIds = existingNotes.map((n) => n.id).toSet();
        for (final rawNote in rawNotes) {
          if (rawNote is! Map) continue;
          try {
            final note = MemoryNote.fromJson(rawNote.cast<String, dynamic>());
            if (note.text.trim().isEmpty || existingNoteIds.contains(note.id)) {
              continue;
            }
            await _db.appendMemoryNote(
              MemoryNote(
                id: note.id,
                conversationId: merged.id,
                kind: note.kind,
                text: note.text,
                quote: note.quote,
                reason: note.reason,
                sourceMessageId: note.sourceMessageId,
                createdAt: note.createdAt,
                status: MemoryNoteStatus.pending,
              ),
            );
          } catch (_) {}
        }
      }

      final cached = _cachedConversations;
      if (cached != null) {
        final index = cached.indexWhere((c) => c.id == externalizedMerged.id);
        if (index != -1) {
          cached[index] = externalizedMerged;
        } else {
          cached.add(externalizedMerged);
        }
        _markConversationLoaded(externalizedMerged.id);
        _sortConversations(cached);
        _isCacheDirty = false;
      } else {
        _isCacheDirty = true;
      }

      return (conversation: externalizedMerged, applied: true);
    });
  }

  static bool _hasIdenticalConversationSnapshot(
    Conversation local,
    Conversation incoming,
  ) {
    if (local.title != incoming.title ||
        local.isPinned != incoming.isPinned ||
        local.thinkingMode != incoming.thinkingMode ||
        local.promptPresetEnabled != incoming.promptPresetEnabled ||
        local.promptPresetId != incoming.promptPresetId ||
        local.messages.length != incoming.messages.length) {
      return false;
    }
    for (var i = 0; i < local.messages.length; i++) {
      final a = local.messages[i];
      final b = incoming.messages[i];
      if (a.id != b.id ||
          a.content != b.content ||
          a.reasoningContent != b.reasoningContent ||
          a.status != b.status ||
          a.variants.length != b.variants.length ||
          a.toolCalls.length != b.toolCalls.length) {
        return false;
      }
    }
    return true;
  }

  /// 导入裸 JSON 对话文件（不带附件）。
  Future<Conversation> importConversationFromJson({
    required List<int> bytes,
    required AppLocalizations l10n,
    Future<bool> Function(String name)? confirmPresetImport,
  }) async {
    final Map<String, dynamic> rawMap;
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map) {
        throw const FormatException('not an object');
      }
      final map = decoded.cast<String, dynamic>();
      if (map['_format'] == 'lumenflow' || map['_type'] == 'conversation') {
        throw const FormatException('legacy lumenflow');
      }
      if (map['messages'] is! List || map['id'] is! String) {
        throw const FormatException('not a conversation');
      }
      rawMap = map;
    } catch (_) {
      throw FormatException(l10n.conversationImportInvalid);
    }

    return _importConversationPayload(
      ConversationArchivePayload(
        conversation: rawMap,
        attachments: const {},
      ),
      l10n: l10n,
      confirmPresetImport: confirmPresetImport,
    );
  }

  Future<Conversation> _importConversationPayload(
    ConversationArchivePayload payload, {
    required AppLocalizations l10n,
    Future<bool> Function(String name)? confirmPresetImport,
  }) async {
    final rawMap = payload.conversation;
    Conversation imported;
    try {
      imported = Conversation.fromJson(rawMap);
    } catch (_) {
      throw FormatException(l10n.conversationImportInvalid);
    }

    var importedPresetId = imported.promptPresetId;
    final rawSnapshot = rawMap['prompt_preset_snapshot'];
    if (rawSnapshot is Map) {
      final snapshot = rawSnapshot.cast<String, dynamic>();
      final snapshotId = (snapshot['id'] as String?) ?? importedPresetId;
      final targetId = importedPresetId.isNotEmpty
          ? importedPresetId
          : snapshotId;
      final snapshotContent =
          (snapshot['system_prompt'] as String?)?.trim() ?? '';
      final snapshotHash = snapshot['content_hash'] as String?;
      final presetService = _promptService;
      final local = targetId.isEmpty
          ? null
          : await presetService.findPresetById(targetId);

      if (local == null && snapshotContent.isNotEmpty) {
        final name = (snapshot['name'] as String?) ?? targetId;
        final confirmed = await confirmPresetImport?.call(name) ?? false;
        if (confirmed) {
          final created = await presetService.importPresetFromSnapshot(
            name: name,
            content: snapshotContent,
            author: snapshot['author'] as String?,
            version: snapshot['version'] as String?,
            contentHash: snapshotHash,
          );
          importedPresetId = created.id;
        }
      } else if (local != null &&
          snapshotHash != null &&
          snapshotContent.isNotEmpty) {
        final localHash = _presetContentHash(local);
        if (localHash != snapshotHash) {
          final name = (snapshot['name'] as String?) ?? local.name;
          final confirmed = await confirmPresetImport?.call(name) ?? false;
          if (confirmed) {
            final created = await presetService.importPresetFromSnapshot(
              name: name,
              content: snapshotContent,
              author: snapshot['author'] as String?,
              version: snapshot['version'] as String?,
              contentHash: snapshotHash,
            );
            importedPresetId = created.id;
          }
        }
      }
    }

    if (payload.character != null) {
      final characterName = _characterName(
        payload.character!,
        imported.title,
      );
      final local = importedPresetId.isEmpty
          ? null
          : await _promptService.findPresetById(importedPresetId);
      if (local == null) {
        final confirmed =
            confirmPresetImport == null ||
            await confirmPresetImport(characterName);
        if (confirmed) {
          final characterBytes = _buildCharacterArchive(
            payload.character!,
            characterName,
            l10n.localeName,
          );
          try {
            final created = await _promptService.importCharacterCardArchive(
              characterBytes,
            );
            importedPresetId = created.id;
          } on PresetDuplicateException catch (duplicate) {
            importedPresetId = duplicate.existing.id;
          } catch (error) {
            debugPrint('Skipping embedded character card: $error');
          }
        }
      } else {
        importedPresetId = local.id;
      }
    }

    final stamp = DateTime.now().microsecondsSinceEpoch;
    final conversationId = 'imported_$stamp';
    final attachmentEntries = payload.attachments;

    final fileService = FileService();
    final usedAttachmentEntries = <String>{};
    final messages = <Message>[];
    final messageIdMap = <String, String>{};
    var messageIndex = 0;

    for (final message in imported.messages) {
      final messageId = '${conversationId}_m${messageIndex++}';
      messageIdMap[message.id] = messageId;
      final attachments = <Attachment>[];
      var attachmentIndex = 0;

      for (final attachment in message.attachments) {
        final entryName = _findAttachmentEntry(
          attachmentEntries,
          usedAttachmentEntries,
          attachment.fileName,
        );
        String? savedPath;
        int? importedSize;
        if (entryName != null) {
          usedAttachmentEntries.add(entryName);
          final data = attachmentEntries[entryName]!;
          savedPath = await fileService.saveAttachmentBytes(
            data,
            attachment.fileName,
          );
          importedSize = data.length;
        }

        attachments.add(
          Attachment(
            id: '${messageId}_a${attachmentIndex++}',
            fileName: attachment.fileName,
            filePath: savedPath,
            url: attachment.url,
            type: attachment.type,
            fileSize: importedSize ?? attachment.fileSize,
            mimeType: attachment.mimeType,
            createdAt: attachment.createdAt,
          ),
        );
      }

      messages.add(
        Message(
          id: messageId,
          content: message.content,
          reasoningContent: message.reasoningContent,
          reasoningDurationMs: message.reasoningDurationMs,
          tokenUsage: message.tokenUsage,
          isUser: message.isUser,
          timestamp: message.timestamp,
          status: message.status == MessageStatus.sending
              ? MessageStatus.sent
              : message.status,
          attachments: attachments,
          variants: message.variants,
          activeVariantIndex: message.activeVariantIndex,
          toolCalls: message.toolCalls,
        ),
      );
    }

    final conversation = Conversation(
      id: conversationId,
      title: imported.title.trim().isEmpty
          ? l10n.newConversation
          : imported.title,
      createdAt: imported.createdAt,
      updatedAt: DateTime.now(),
      messages: messages,
      thinkingMode: imported.thinkingMode,
      promptPresetEnabled: imported.promptPresetEnabled,
      promptPresetId: importedPresetId,
      isPinned: imported.isPinned,
      platformId: imported.platformId,
      model: imported.model,
    );

    final sanitizedConversation =
        ComputerUsePreviewStore.stripUntrustedPreviewPaths(conversation);
    final externalizedConversation =
        await ComputerUsePreviewStore.externalizeConversation(
          sanitizedConversation,
        );
    await _db.importConversation(externalizedConversation);

    /*
     * 记忆跟着对话走：消息 ID 已重新生成，需要重映射边界和来源 ID，
     * 并按新 ID 重算指纹，否则下一次发送会误判记忆失效。
     */
    final rawMemory = rawMap['memory'];
    if (rawMemory is Map) {
      try {
        final memory = ConversationMemory.fromJson(
          rawMemory.cast<String, dynamic>(),
        );
        if (!memory.isEmpty || memory.coveredUntilMessageId != null) {
          final remapped = remapImportedMemory(
            memory,
            messageIdMap: messageIdMap,
            importedMessages: messages,
          );
          await _db.saveConversationMemory(conversation.id, remapped);
        }
      } catch (_) {
        // 记忆损坏不应阻止对话导入；下次发送会按消息重建。
      }
    }

    /*
     * 主动便签也要跟着对话走：保留待合并便签，重映射来源消息并重新生成 ID，
     * 避免不同导入会话之间主键冲突。
     */
    final rawNotes = rawMap['memory_notes'];
    if (rawNotes is List) {
      var noteIndex = 0;
      for (final rawNote in rawNotes) {
        if (rawNote is! Map) continue;
        try {
          final note = MemoryNote.fromJson(rawNote.cast<String, dynamic>());
          if (note.text.trim().isEmpty) continue;

          final oldSource = note.sourceMessageId;
          final source = oldSource == null ? null : messageIdMap[oldSource];
          await _db.appendMemoryNote(
            MemoryNote(
              id: '${conversation.id}_note_${noteIndex++}',
              conversationId: conversation.id,
              kind: note.kind,
              text: note.text,
              quote: note.quote,
              reason: note.reason,
              sourceMessageId: source,
              createdAt: note.createdAt,
              status: MemoryNoteStatus.pending,
            ),
          );
        } catch (_) {
          // 单条便签损坏不影响对话导入。
        }
      }
    }

    final cached = _cachedConversations;
    if (cached != null) {
      cached.add(externalizedConversation);
      _markConversationLoaded(externalizedConversation.id);
      _sortConversations(cached);
      _isCacheDirty = false;
    } else {
      _isCacheDirty = true;
    }

    return externalizedConversation;
  }

  String _characterName(CharacterArchiveFiles character, String fallback) {
    final meta = character.meta;
    if (meta != null) {
      try {
        final decoded = jsonDecode(utf8.decode(meta));
        if (decoded is Map) {
          final name = decoded['name'];
          if (name is String && name.trim().isNotEmpty) {
            return name.trim();
          }
        }
      } catch (_) {
        // Fall through to role_name.
      }
    }

    try {
      final xml = utf8.decode(character.xml);
      final match = RegExp(
        r'<role_name>([\s\S]*?)</role_name>',
      ).firstMatch(xml);
      final name = match?.group(1)?.trim();
      if (name != null && name.isNotEmpty) {
        return name;
      }
    } catch (_) {
      // Fall through to the conversation title.
    }
    return fallback;
  }

  Uint8List _buildCharacterArchive(
    CharacterArchiveFiles character,
    String title,
    String language,
  ) {
    final files = character.toArchiveFiles();
    final manifest = LumenflowManifest(
      type: LumenflowArchiveType.characterCard,
      created: DateTime.now().toUtc(),
      appVersion: 'unknown',
      title: title,
      language: language,
      includesCharacter: true,
      files: const [],
    );
    return Uint8List.fromList(LumenflowArchive.write(manifest, files));
  }

  String _sanitizeAttachmentName(String raw) {
    var name = raw
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'[\u0000-\u001F]'), '')
        .trim();
    if (name.isEmpty || name == '.' || name == '..') {
      name = 'attachment';
    }
    if (name.length > 120) {
      name = name.substring(0, 120);
    }
    return name;
  }

  String? _findAttachmentEntry(
    Map<String, List<int>> entries,
    Set<String> used,
    String fileName,
  ) {
    final target = _sanitizeAttachmentName(fileName);
    for (final name in entries.keys) {
      if (used.contains(name)) continue;
      final archived = path.posix.basename(name);
      final withoutIndex = archived.replaceFirst(RegExp(r'^\d+_'), '');
      if (withoutIndex == target) return name;
    }
    // 匹配失败时宁可让附件缺失，也不要把别的附件错配给这条消息。
    return null;
  }

  /// 导出对话为纯文本格式
  /// 返回人类可读的文本表示
  Future<String> exportConversationToText(
    String conversationId,
    AppLocalizations l10n,
  ) async {
    final conversation = await getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }

    final buffer = StringBuffer();
    buffer.writeln('${l10n.exportConversationTitle}${conversation.title}');
    buffer.writeln(
      '${l10n.exportCreatedTime}${conversation.createdAt.toLocal()}',
    );
    buffer.writeln(
      '${l10n.exportUpdatedTime}${conversation.updatedAt.toLocal()}',
    );
    buffer.writeln('${l10n.exportMessageCount}${conversation.messages.length}');
    buffer.writeln('=' * 40);

    for (final message in conversation.messages) {
      final sender = message.isUser ? l10n.user : l10n.aiAssistant;
      final time = message.timestamp.toLocal().toString();
      buffer.writeln('\n[$sender - $time]');
      buffer.writeln(message.content);
      if (message.reasoningContent != null &&
          message.reasoningContent!.isNotEmpty) {
        buffer.writeln('\n${l10n.exportReasoningProcess}');
        buffer.writeln(message.reasoningContent!);
      }
      if (message.attachments.isNotEmpty) {
        buffer.writeln(
          '\n${l10n.exportAttachments(message.attachments.length)}',
        );
        for (final attachment in message.attachments) {
          buffer.writeln(
            '  - ${attachment.fileName} (${attachment.fileSize}${l10n.exportBytes})',
          );
        }
      }
    }

    return buffer.toString();
  }

  /// 导出对话为PDF格式
  /// 返回PDF文件的字节列表
  Future<List<int>> exportConversationToPdf(
    String conversationId,
    AppLocalizations l10n,
  ) async {
    final conversation = await getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }

    final (regularFont, boldFont) = await _loadPdfFonts();
    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: regularFont,
        bold: boldFont,
        italic: regularFont,
        boldItalic: boldFont,
      ),
    );

    // 添加元数据
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  conversation.title,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                '${l10n.exportCreatedTime}${conversation.createdAt.toLocal()}',
              ),
              pw.Text(
                '${l10n.exportUpdatedTime}${conversation.updatedAt.toLocal()}',
              ),
              pw.Text(
                '${l10n.exportMessageCount}${conversation.messages.length}',
              ),
              pw.Divider(),
              pw.SizedBox(height: 20),
            ],
          );
        },
      ),
    );

    // 添加消息页面（使用MultiPage自动分页）
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(72.0), // 1 inch margin
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        build: (pw.Context context) {
          final messageWidgets = <pw.Widget>[];

          for (final message in conversation.messages) {
            final sender = message.isUser ? l10n.user : l10n.aiAssistant;
            final time = message.timestamp.toLocal().toString();
            final borderColor = message.isUser
                ? PdfColors.blue
                : PdfColors.green;

            final messageWidget = pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 25),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left: pw.BorderSide(color: borderColor, width: 4),
                ),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          sender,
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: borderColor,
                          ),
                        ),
                      ),
                      pw.Text(
                        time,
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    message.content,
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                  if (message.reasoningContent != null &&
                      message.reasoningContent!.isNotEmpty)
                    pw.Container(
                      margin: const pw.EdgeInsets.only(top: 12),
                      padding: const pw.EdgeInsets.all(8),
                      decoration: const pw.BoxDecoration(
                        borderRadius: pw.BorderRadius.all(
                          pw.Radius.circular(4),
                        ),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            l10n.exportThinkingProcess,
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.grey,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            message.reasoningContent!,
                            style: pw.TextStyle(
                              fontSize: 11,
                              color: PdfColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (message.attachments.isNotEmpty)
                    pw.Container(
                      margin: const pw.EdgeInsets.only(top: 12),
                      padding: const pw.EdgeInsets.all(8),
                      decoration: const pw.BoxDecoration(
                        borderRadius: pw.BorderRadius.all(
                          pw.Radius.circular(4),
                        ),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            l10n.exportAttachmentsLabel,
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.grey,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          for (final attachment in message.attachments)
                            pw.Text(
                              '  • ${attachment.fileName} (${attachment.fileSize}${l10n.exportBytes})',
                              style: pw.TextStyle(
                                fontSize: 11,
                                color: PdfColors.grey,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            );

            messageWidgets.add(messageWidget);
          }

          return messageWidgets;
        },
      ),
    );

    // 保存PDF
    return pdf.save();
  }

  /*
   * 收集对话中的所有附件文件路径
   * 返回Map<原始文件路径, 附件对象>
   */
  Future<Map<String, Attachment>> _collectAttachmentFiles(
    Conversation conversation,
  ) async {
    final attachmentFiles = <String, Attachment>{};
    final attachmentsDirPath = await PathUtils.getAttachmentsDirPath();

    for (final message in conversation.messages) {
      for (final attachment in message.attachments) {
        if (attachment.filePath != null && attachment.filePath!.isNotEmpty) {
          if (!await PathUtils.isPathWithinDirectory(
            attachment.filePath!,
            attachmentsDirPath,
          )) {
            continue;
          }
          final file = File(attachment.filePath!);
          if (await file.exists()) {
            attachmentFiles[attachment.filePath!] = attachment;
          }
        }
      }
    }

    return attachmentFiles;
  }

  /// 导出对话为指定格式（包含附件）
  /// 对于txt/json/lumenflow格式，返回包含对话文件和附件的ZIP文件字节
  /// 对于pdf格式，返回嵌入附件的PDF文件字节
  Future<List<int>> exportConversationWithAttachments(
    String conversationId,
    String format,
    AppLocalizations l10n, {
    bool includePresetSnapshot = false,
  }) async {
    final conversation = await getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }

    // .lumenflow 是独立归档格式，不能走普通 ZIP 分支。
    if (format == 'lumenflow') {
      return exportConversationArchive(
        conversationId,
        l10n,
        includeCharacter: includePresetSnapshot,
      );
    }

    // 收集所有附件文件
    final attachmentFiles = await _collectAttachmentFiles(conversation);

    if (format == 'pdf') {
      // PDF格式：嵌入附件到PDF中
      return await _exportConversationToPdfWithAttachments(
        conversation,
        attachmentFiles,
        l10n,
      );
    } else {
      // txt/json/lumenflow格式：创建ZIP文件
      return await _exportConversationToZip(
        conversation,
        format,
        attachmentFiles,
        l10n,
        includePresetSnapshot: includePresetSnapshot,
      );
    }
  }

  // 导出对话为ZIP文件（包含对话文件和附件）
  Future<List<int>> _exportConversationToZip(
    Conversation conversation,
    String format,
    Map<String, Attachment> attachmentFiles,
    AppLocalizations l10n, {
    bool includePresetSnapshot = false,
  }) async {
    final archive = Archive();

    // 1. 生成对话文件
    String conversationContent;
    String conversationFileName;

    switch (format) {
      case 'txt':
        final text = await exportConversationToText(conversation.id, l10n);
        conversationContent = text;
        conversationFileName = 'conversation.txt';
        break;
      case 'json':
        final jsonData = await exportConversationToJson(
          conversation.id,
          l10n,
          includePresetSnapshot: includePresetSnapshot,
        );
        conversationContent = jsonEncode(jsonData);
        conversationFileName = 'conversation.json';
        break;
      default:
        throw Exception('不支持的导出格式: $format');
    }

    // 添加对话文件到ZIP
    final conversationBytes = utf8.encode(conversationContent);
    archive.addFile(
      ArchiveFile(
        conversationFileName,
        conversationBytes.length,
        conversationBytes,
      ),
    );

    // 2. 添加附件文件到ZIP（放在attachments子目录中）
    if (attachmentFiles.isNotEmpty) {
      final usedNames = <String>{}; // 跟踪已使用的文件名，避免冲突

      for (final entry in attachmentFiles.entries) {
        final filePath = entry.key;
        final attachment = entry.value;
        final file = File(filePath);

        if (await file.exists()) {
          final fileBytes = await file.readAsBytes();

          // 生成唯一且安全的文件名，避免 ZIP 路径遍历
          String baseName = _sanitizeAttachmentName(attachment.fileName);
          if (baseName.isEmpty) {
            baseName = 'attachment_${usedNames.length + 1}';
          }
          String zipPath = 'attachments/$baseName';
          int counter = 1;

          while (usedNames.contains(zipPath)) {
            final ext = baseName.contains('.')
                ? baseName.substring(baseName.lastIndexOf('.'))
                : '';
            final nameWithoutExt = ext.isNotEmpty
                ? baseName.substring(0, baseName.lastIndexOf('.'))
                : baseName;
            zipPath = 'attachments/${nameWithoutExt}_($counter)$ext';
            counter++;
          }

          usedNames.add(zipPath);
          archive.addFile(ArchiveFile(zipPath, fileBytes.length, fileBytes));
        }
      }
    }

    // 3. 创建ZIP文件
    final zipEncoder = ZipEncoder();
    final zipBytes = zipEncoder.encode(archive);

    return zipBytes;
  }

  // 构建PDF中的附件部件
  pw.Widget _buildAttachmentsWidget(
    List<Attachment> attachments,
    Map<String, Attachment> attachmentFiles,
    AppLocalizations l10n,
  ) {
    final attachmentWidgets = <pw.Widget>[];

    for (final attachment in attachments) {
      // 仅使用经 _collectAttachmentFiles 目录边界校验过的受管附件路径。
      String? filePath;
      if (attachment.filePath != null &&
          attachmentFiles.containsKey(attachment.filePath)) {
        filePath = attachment.filePath;
      } else {
        for (final entry in attachmentFiles.entries) {
          if (entry.value.id == attachment.id) {
            filePath = entry.key;
            break;
          }
        }
      }

      if (filePath == null) {
        // 文件不存在，只显示基本信息
        attachmentWidgets.add(
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${attachment.fileName} (${attachment.fileSize}${l10n.exportBytes})',
                  style: pw.TextStyle(fontSize: 11, color: PdfColors.grey),
                ),
                pw.Text(
                  '文件未找到',
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.red),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      final file = File(filePath);
      if (!file.existsSync()) {
        // 文件不存在
        attachmentWidgets.add(
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${attachment.fileName} (${attachment.fileSize}${l10n.exportBytes})',
                  style: pw.TextStyle(fontSize: 11, color: PdfColors.grey),
                ),
                pw.Text(
                  '文件不存在: $filePath',
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.red),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      try {
        if (attachment.type == AttachmentType.image) {
          // 图片附件：限制最大 25MB 后读取缩略图，避免大图 OOM
          const maxPdfImageBytes = 25 * 1024 * 1024;
          if (file.lengthSync() > maxPdfImageBytes) {
            attachmentWidgets.add(
              _buildFileInfoWidget(attachment, l10n, '图片文件过大，已省略预览'),
            );
            continue;
          }
          final fileBytes = file.readAsBytesSync();
          try {
            final image = pw.MemoryImage(fileBytes);
            attachmentWidgets.add(
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 12),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      '${attachment.fileName} (${attachment.fileSize}${l10n.exportBytes})',
                      style: pw.TextStyle(fontSize: 11, color: PdfColors.grey),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Container(
                      constraints: const pw.BoxConstraints(
                        maxWidth: 300,
                        maxHeight: 200,
                      ),
                      child: pw.Image(image),
                    ),
                  ],
                ),
              ),
            );
          } catch (e) {
            // 图片加载失败，显示文件信息
            attachmentWidgets.add(
              _buildFileInfoWidget(attachment, l10n, '图片加载失败: $e'),
            );
          }
        } else if (attachment.type == AttachmentType.document) {
          // 文档附件：显示文件信息和内容预览（仅读取前 5000 字节，避免整文件读入内存）
          if (attachment.mimeType?.startsWith('text/') == true ||
              attachment.fileName.toLowerCase().endsWith('.txt') ||
              attachment.fileName.toLowerCase().endsWith('.md')) {
            try {
              final raf = file.openSync();
              final List<int> previewBytes;
              try {
                previewBytes = raf.readSync(5000);
              } finally {
                raf.closeSync();
              }
              final content = utf8.decode(
                previewBytes,
                allowMalformed: true,
              ); // 限制预览长度；截断可能落在多字节字符中间
              attachmentWidgets.add(
                pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 12),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        '${attachment.fileName} (${attachment.fileSize}${l10n.exportBytes})',
                        style: pw.TextStyle(
                          fontSize: 11,
                          color: PdfColors.grey,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Container(
                        padding: const pw.EdgeInsets.all(8),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(
                            color: PdfColors.grey,
                            width: 0.5,
                          ),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(4),
                          ),
                        ),
                        child: pw.Text(
                          content,
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey,
                          ),
                          maxLines: 20,
                          overflow: pw.TextOverflow.clip,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } catch (e) {
              attachmentWidgets.add(
                _buildFileInfoWidget(attachment, l10n, '内容预览失败'),
              );
            }
          } else {
            // 非文本文档，只显示文件信息
            attachmentWidgets.add(
              _buildFileInfoWidget(attachment, l10n, '文档文件'),
            );
          }
        } else {
          // 其他类型附件（音频、视频等）：显示文件信息
          attachmentWidgets.add(
            _buildFileInfoWidget(
              attachment,
              l10n,
              '${attachment.type.toString().split('.').last}文件',
            ),
          );
        }
      } catch (e) {
        // 文件读取失败
        attachmentWidgets.add(
          _buildFileInfoWidget(attachment, l10n, '文件读取失败: $e'),
        );
      }
    }

    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 12),
      padding: const pw.EdgeInsets.all(8),
      decoration: const pw.BoxDecoration(
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            l10n.exportAttachmentsLabel,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey,
            ),
          ),
          pw.SizedBox(height: 5),
          ...attachmentWidgets,
        ],
      ),
    );
  }

  // 构建文件信息部件（通用）
  pw.Widget _buildFileInfoWidget(
    Attachment attachment,
    AppLocalizations l10n,
    String description,
  ) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            '${attachment.fileName} (${attachment.fileSize}${l10n.exportBytes})',
            style: pw.TextStyle(fontSize: 11, color: PdfColors.grey),
          ),
          if (description.isNotEmpty)
            pw.Text(
              description,
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
            ),
        ],
      ),
    );
  }

  // 导出对话为PDF（嵌入附件）
  Future<List<int>> _exportConversationToPdfWithAttachments(
    Conversation conversation,
    Map<String, Attachment> attachmentFiles,
    AppLocalizations l10n,
  ) async {
    final (regularFont, boldFont) = await _loadPdfFonts();
    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: regularFont,
        bold: boldFont,
        italic: regularFont,
        boldItalic: boldFont,
      ),
    );

    // 添加元数据
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  conversation.title,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                '${l10n.exportCreatedTime}${conversation.createdAt.toLocal()}',
              ),
              pw.Text(
                '${l10n.exportUpdatedTime}${conversation.updatedAt.toLocal()}',
              ),
              pw.Text(
                '${l10n.exportMessageCount}${conversation.messages.length}',
              ),
              pw.Divider(),
              pw.SizedBox(height: 20),
            ],
          );
        },
      ),
    );

    // 添加消息页面（使用MultiPage自动分页）
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(72.0), // 1 inch margin
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        build: (pw.Context context) {
          final messageWidgets = <pw.Widget>[];

          for (final message in conversation.messages) {
            final sender = message.isUser ? l10n.user : l10n.aiAssistant;
            final time = message.timestamp.toLocal().toString();
            final borderColor = message.isUser
                ? PdfColors.blue
                : PdfColors.green;

            final messageWidget = pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 25),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left: pw.BorderSide(color: borderColor, width: 4),
                ),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          sender,
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: borderColor,
                          ),
                        ),
                      ),
                      pw.Text(
                        time,
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    message.content,
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                  if (message.reasoningContent != null &&
                      message.reasoningContent!.isNotEmpty)
                    pw.Container(
                      margin: const pw.EdgeInsets.only(top: 12),
                      padding: const pw.EdgeInsets.all(8),
                      decoration: const pw.BoxDecoration(
                        borderRadius: pw.BorderRadius.all(
                          pw.Radius.circular(4),
                        ),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            l10n.exportThinkingProcess,
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.grey,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            message.reasoningContent!,
                            style: pw.TextStyle(
                              fontSize: 11,
                              color: PdfColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (message.attachments.isNotEmpty)
                    _buildAttachmentsWidget(
                      message.attachments,
                      attachmentFiles,
                      l10n,
                    ),
                ],
              ),
            );

            messageWidgets.add(messageWidget);
          }

          return messageWidgets;
        },
      ),
    );

    // 保存PDF
    return pdf.save();
  }

  /// 保存文件到设备
  /// 返回包含文件路径和位置标识的Map
  /// locationType: 'download', 'external', 'app', 'saved', 'cancelled'
  Future<Map<String, String>> saveExportFile(
    String fileName,
    List<int> bytes,
  ) async {
    final result = await saveExportBytes(fileName: fileName, bytes: bytes);
    return {'filePath': result.filePath, 'locationType': result.locationType};
  }
}
