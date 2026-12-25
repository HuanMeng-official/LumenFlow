import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../ai/contracts/cancellation_token.dart';
import '../l10n/app_localizations.dart';
import '../models/character_growth.dart';
import '../models/conversation.dart';
import '../models/conversation_memory.dart';
import '../models/message.dart';
import '../models/prompt_preset.dart';
import '../services/background_execution_service.dart';
import '../services/character_growth_engine.dart';
import '../services/chat_roleplay_memory_coordinator.dart';
import '../services/conversation_service.dart';
import '../services/live_update_service.dart';
import '../services/memory_service.dart';
import '../services/preset_repository.dart';
import '../services/settings_service.dart';
import 'chat_message_action_helper.dart';
import 'chat_send_controller.dart';

/// 管理当前聊天会话的全部业务状态、分页加载、持久化、记忆同步与代际防串台令牌。
class ChatSessionController extends ChangeNotifier {
  ChatSessionController({
    required this.conversationService,
    required this.settingsService,
    required this.liveUpdateService,
    required this.roleplayMemory,
    required this.presetRepository,
    this.onConversationChanged,
    this.onConversationListChanged,
    this.onClearMessageKeys,
    this.onRemoveMessageKeys,
    this.onCancelStreaming,
    this.onResetScrollToBottomButton,
  });

  static const int initialMessagePageSize = 50;
  static const int olderMessagePageSize = 40;

  final ConversationService conversationService;
  final SettingsService settingsService;
  final LiveUpdateService liveUpdateService;
  final ChatRoleplayMemoryCoordinator roleplayMemory;
  final PresetRepository presetRepository;

  final ValueChanged<String?>? onConversationChanged;
  final VoidCallback? onConversationListChanged;
  final VoidCallback? onClearMessageKeys;
  final void Function(Iterable<String> ids)? onRemoveMessageKeys;
  final VoidCallback? onCancelStreaming;
  final VoidCallback? onResetScrollToBottomButton;

  final List<Message> messages = [];
  Conversation? currentConversation;
  String currentTitle = '';
  bool autoTitleGenerated = false;
  bool isLoading = false;
  bool isConfigured = false;
  bool isGenerating = false;
  bool hasMoreOlderMessages = false;
  bool isLoadingOlderMessages = false;
  DateTime? _pageBoundaryTimestamp;
  String? _pageBoundaryMessageId;
  final Set<String> _deletedMessageIdsSinceLoad = <String>{};
  bool thinkingMode = false;
  bool liveUpdateEnabled = true;
  bool promptPresetEnabled = false;
  String currentPresetId = '';
  String boundPlatformId = '';
  String boundModel = '';
  String currentModel = '';

  ConversationMemory? currentMemory;
  int memoryRevision = 0;
  String? memoryStatus;
  String? stageTransitionBanner;
  bool memoryCompressionEnabled = true;

  /// 会话切换/新建/清空/销毁代际令牌，防止异步回调跨会话串台。
  int sessionToken = 0;
  int? preparingSessionToken;
  bool get isPreparingSend => preparingSessionToken == sessionToken;

  ChatSendController? activeSendController;
  CancellationToken? activeCancellationToken;
  BackgroundTaskLease? activeBackgroundLease;

  bool _disposed = false;
  bool get isDisposed => _disposed;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  List<PromptPreset> get presets => presetRepository.presets;

  bool get roleplayActive => promptPresetEnabled && currentPresetId.isNotEmpty;

  PromptPreset? get activePreset =>
      roleplayActive ? findPresetById(currentPresetId) : null;

  bool get isCurrentPresetUnavailable {
    if (!roleplayActive) return false;
    final preset = findPresetById(currentPresetId);
    return preset == null || preset.isBroken;
  }

  PromptPreset? findPresetById(String id) {
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  int findMessageIndexById(String messageId) {
    for (var i = 0; i < messages.length; i++) {
      if (messages[i].id == messageId) return i;
    }
    return -1;
  }

  String? lastUserMessageId() {
    for (var i = messages.length - 1; i >= 0; i--) {
      if (messages[i].isUser) return messages[i].id;
    }
    return null;
  }

  // ===========================================================================
  // 发送状态变更钩子（供 ChatSendPipeline 与页面调用）
  // ===========================================================================

  int? tryBeginPreparingSend() {
    final token = sessionToken;
    if (preparingSessionToken == token) return null;
    preparingSessionToken = token;
    _safeNotify();
    return token;
  }

  /// 发送首条消息自动新建草稿会话后，将防重入准备锁平滑迁移至新的代际令牌，
  /// 避免 `createNewConversation` 递增 `sessionToken` 导致准备锁提前失效引发并发重发。
  int carryPreparingSendToCurrentToken(int previousToken) {
    final nextToken = sessionToken;
    if (preparingSessionToken == previousToken) {
      preparingSessionToken = nextToken;
      _safeNotify();
    }
    return nextToken;
  }

  void endPreparingSend(int token) {
    if (preparingSessionToken == token) {
      preparingSessionToken = null;
      _safeNotify();
    }
  }

  void addUserMessageAndStartLoading(Message userMessage) {
    messages.add(userMessage);
    isLoading = true;
    _safeNotify();
  }

  void setLoading(bool loading) {
    isLoading = loading;
    _safeNotify();
  }

  void updateFirstMessageTitle(String newTitle) {
    currentTitle = newTitle;
    currentConversation = currentConversation?.copyWith(title: newTitle);
    _safeNotify();
  }

  void addOrReplaceAiMessage(Message aiMessage, {required bool isReplacement}) {
    if (!isReplacement) {
      messages.add(aiMessage);
    } else {
      final index = findMessageIndexById(aiMessage.id);
      if (index != -1) messages[index] = aiMessage;
    }
    isLoading = false;
    _safeNotify();
  }

  void updateMessageInListSilently(Message message) {
    final index = findMessageIndexById(message.id);
    if (index != -1) {
      messages[index] = message;
    }
  }

  void setGenerating(bool value) {
    isGenerating = value;
    _safeNotify();
  }

  void finishStreamingMessage(Message message, {required bool isCurrent}) {
    updateMessageInListSilently(message);
    if (isCurrent) {
      isGenerating = false;
    }
    _safeNotify();
  }

  void setCurrentMemoryCache(String conversationId, ConversationMemory? memory) {
    if (!_disposed && currentConversation?.id == conversationId) {
      currentMemory = memory;
    }
  }

  void notifyListChanged() {
    onConversationListChanged?.call();
  }

  // ===========================================================================
  // 配置、模型绑定与偏好
  // ===========================================================================

  void applySettingsSnapshot({
    required bool liveUpdateEnabled,
    required bool memoryCompressionEnabled,
  }) {
    this.liveUpdateEnabled = liveUpdateEnabled;
    this.memoryCompressionEnabled = memoryCompressionEnabled;
    _safeNotify();
  }

  Future<void> loadCurrentModel() async {
    final loadToken = sessionToken;
    final config = await settingsService.resolvePlatformConfig(
      platformId: boundPlatformId,
      model: boundModel,
    );
    final configured =
        config.isConfigured || SettingsService.isPlatformUsable(config.platform);
    if (_disposed || loadToken != sessionToken) return;
    currentModel = config.model;
    isConfigured = configured;
    _safeNotify();
  }

  Future<void> applyModelBinding({
    required String platformId,
    required String model,
  }) async {
    final normalizedPlatformId = platformId.trim();
    final normalizedModel = model.trim();
    boundPlatformId = normalizedPlatformId;
    boundModel = normalizedModel;
    _safeNotify();

    final conversation = currentConversation;
    if (conversation != null) {
      final updated = conversation.copyWith(
        platformId: normalizedPlatformId,
        model: normalizedModel,
      );
      currentConversation = updated;
      await conversationService.updateConversationModel(
        updated.id,
        platformId: normalizedPlatformId,
        model: normalizedModel,
      );
    }
    await loadCurrentModel();
  }

  void savePreferences() {
    final conversation = currentConversation;
    if (conversation == null) return;
    final updated = conversation.copyWith(
      thinkingMode: thinkingMode,
      promptPresetEnabled: promptPresetEnabled,
      promptPresetId: currentPresetId,
    );
    currentConversation = updated;
    unawaited(
      conversationService.updateConversationPreferences(
        updated.id,
        thinkingMode: updated.thinkingMode,
        promptPresetEnabled: updated.promptPresetEnabled,
        promptPresetId: updated.promptPresetId,
      ),
    );
  }

  void setThinkingMode(bool enabled) {
    thinkingMode = enabled;
    _safeNotify();
    savePreferences();
  }

  void setPromptPresetEnabled(bool enabled) {
    promptPresetEnabled = enabled;
    stageTransitionBanner = null;
    if (!enabled) {
      currentPresetId = '';
    }
    _safeNotify();
    savePreferences();
  }

  void selectPreset(String presetId) {
    currentPresetId = presetId;
    promptPresetEnabled = true;
    stageTransitionBanner = null;
    _safeNotify();
    savePreferences();
  }

  void disableUnavailablePreset() {
    promptPresetEnabled = false;
    currentPresetId = '';
    _safeNotify();
    savePreferences();
  }

  void dismissStageTransitionBanner() {
    if (stageTransitionBanner == null) return;
    stageTransitionBanner = null;
    _safeNotify();
  }

  // ===========================================================================
  // 记忆与成长状态同步
  // ===========================================================================

  Future<void> refreshMemory(String conversationId) async {
    final memory = await roleplayMemory.loadMemory(conversationId);
    if (_disposed || currentConversation?.id != conversationId) return;
    currentMemory = memory;
    memoryRevision++;
    _safeNotify();
  }

  void handleStageTransition(
    String conversationId,
    AppLocalizations l10n,
    GrowthEvaluationResult result,
  ) {
    if (_disposed || currentConversation?.id != conversationId) return;
    final banner = ChatRoleplayMemoryCoordinator.formatStageTransitionBanner(
      l10n,
      result,
    );
    if (banner == null) return;
    stageTransitionBanner = banner;
    _safeNotify();
    unawaited(refreshMemory(conversationId));
  }

  void setMemoryStatus(
    String conversationId,
    AppLocalizations l10n,
    MemoryStatusStage stage,
    int? current,
    int? total,
  ) {
    if (_disposed || currentConversation?.id != conversationId) return;
    memoryStatus = ChatRoleplayMemoryCoordinator.formatMemoryStatus(
      l10n,
      stage,
      current: current,
      total: total,
    );
    _safeNotify();
  }

  void clearMemoryStatusAndRefresh(String conversationId) {
    if (_disposed || currentConversation?.id != conversationId) return;
    memoryStatus = null;
    _safeNotify();
    unawaited(refreshMemory(conversationId));
  }

  /// 回复完成后的会话内收尾：消费成长过渡轮次、自动生成标题、后台滚动记忆压缩。
  Future<void> handlePostComplete({
    required String conversationId,
    required String sendPlatformId,
    required String sendModel,
    required bool roleplayMode,
    required String characterName,
    required String characterDescription,
    required CharacterGrowthConfig? growthConfig,
    required AppLocalizations l10n,
  }) async {
    if (growthConfig != null) {
      final nextMemory = await roleplayMemory.consumePendingTransitionTurn(
        conversationId,
      );
      if (nextMemory != null &&
          !_disposed &&
          currentConversation?.id == conversationId) {
        currentMemory = nextMemory;
        memoryRevision++;
        _safeNotify();
      }
    }

    if (!autoTitleGenerated &&
        !_disposed &&
        currentConversation?.id == conversationId) {
      final newTitle = await roleplayMemory.generateAutoTitle(
        conversationId: conversationId,
        snapshotMessages: List<Message>.from(messages),
        platformId: sendPlatformId,
        model: sendModel,
        l10n: l10n,
      );
      if (newTitle != null && !_disposed) {
        if (currentConversation?.id == conversationId) {
          currentTitle = newTitle;
          currentConversation = currentConversation!.copyWith(title: newTitle);
          autoTitleGenerated = true;
          _safeNotify();
        }
        onConversationListChanged?.call();
      }
    }

    if (_disposed || currentConversation?.id != conversationId) return;
    var memoryMessages = List<Message>.from(messages);
    if (hasMoreOlderMessages) {
      try {
        final fullConv = await conversationService.getConversationById(
          conversationId,
        );
        if (fullConv != null && fullConv.messages.isNotEmpty) {
          memoryMessages = fullConv.messages;
        }
      } catch (_) {}
    }

    unawaited(
      roleplayMemory.updateMemoryInBackground(
        conversationId: conversationId,
        messages: memoryMessages,
        l10n: l10n,
        platformId: sendPlatformId,
        model: sendModel,
        roleplayMode: roleplayMode,
        characterName: characterName,
        characterDescription: characterDescription,
        growthConfig: growthConfig,
        onStatus: (stage, {current, total}) =>
            setMemoryStatus(conversationId, l10n, stage, current, total),
        onStageTransition: (result) =>
            handleStageTransition(conversationId, l10n, result),
        onFinally: () => clearMemoryStatusAndRefresh(conversationId),
      ),
    );
  }

  // ===========================================================================
  // 生成停止与会话生命周期
  // ===========================================================================

  void clearSendRuntimeHandlesIfCurrent({
    ChatSendController? controller,
    CancellationToken? cancellationToken,
  }) {
    if (controller != null && identical(activeSendController, controller)) {
      activeSendController = null;
    }
    if (cancellationToken != null &&
        identical(activeCancellationToken, cancellationToken)) {
      activeCancellationToken = null;
    }
  }

  Future<void> stopActiveGenerationForReset() async {
    final cancelToken = activeCancellationToken;
    activeCancellationToken = null;
    cancelToken?.cancel();

    final controller = activeSendController;
    if (controller != null) {
      if (controller.isActive) {
        await controller.stop();
      } else {
        await controller.dispose();
      }
      if (identical(activeSendController, controller)) {
        activeSendController = null;
      }
    }
    if (Platform.isAndroid && liveUpdateService.isAvailable) {
      await liveUpdateService.stopLiveUpdate();
    }
    final lease = activeBackgroundLease;
    activeBackgroundLease = null;
    if (lease != null) {
      await lease.release(keepNotification: false);
    }
    onCancelStreaming?.call();
  }

  void stopGenerating() {
    final controller = activeSendController;
    if (controller != null && controller.isActive) {
      unawaited(controller.stop());
    }
  }

  /// 统一的会话加载入口；加载成功返回 true。
  Future<bool> loadConversation(
    String conversationId, {
    bool forceReload = false,
    required String interruptedLabel,
  }) async {
    if (!forceReload &&
        currentConversation?.id == conversationId &&
        messages.isNotEmpty) {
      return false;
    }

    final loadToken = ++sessionToken;
    if (activeSendController != null) {
      await stopActiveGenerationForReset();
    }
    if (_disposed || loadToken != sessionToken) return false;

    final page = await conversationService.getConversationPage(
      conversationId,
      limit: initialMessagePageSize,
    );
    if (_disposed || loadToken != sessionToken || page == null) return false;

    final fullConversation = page.conversation;
    final cleanup = ChatMessageActionHelper.cleanInterruptedMessages(
      fullConversation.messages,
      interruptedLabel: interruptedLabel,
    );

    currentConversation = fullConversation;
    messages
      ..clear()
      ..addAll(cleanup.processedMessages);
    hasMoreOlderMessages = page.hasMoreOlder;
    isLoadingOlderMessages = false;
    _deletedMessageIdsSinceLoad.clear();
    _pageBoundaryTimestamp = messages.isEmpty ? null : messages.first.timestamp;
    _pageBoundaryMessageId = messages.isEmpty ? null : messages.first.id;
    onClearMessageKeys?.call();
    currentTitle = fullConversation.title;
    thinkingMode = fullConversation.thinkingMode;
    promptPresetEnabled = fullConversation.promptPresetEnabled;
    currentPresetId = fullConversation.promptPresetId;
    boundPlatformId = fullConversation.platformId;
    boundModel = fullConversation.model;
    // 若对话已有超过一页历史，或当前标题与首条用户消息截断的默认标题不同，
    // 说明用户已手动重命名或此前已生成过标题，重开后不再被自动标题覆盖。
    final firstUserMessage = messages.cast<Message?>().firstWhere(
      (m) => m != null && m.isUser,
      orElse: () => null,
    );
    final expectedDefaultTitle = firstUserMessage == null
        ? null
        : Conversation.generateTitle(firstUserMessage.content);
    autoTitleGenerated =
        page.hasMoreOlder ||
        (expectedDefaultTitle != null &&
            fullConversation.title != expectedDefaultTitle);
    currentMemory = null;
    stageTransitionBanner = null;
    isGenerating = false;
    isLoading = false;
    memoryStatus = null;
    _safeNotify();

    unawaited(refreshMemory(fullConversation.id));
    await loadCurrentModel();
    if (_disposed || loadToken != sessionToken) return false;

    if (cleanup.removedEmptySending) {
      if (page.hasMoreOlder) {
        final complete = await conversationService.getConversationById(
          conversationId,
        );
        if (_disposed || loadToken != sessionToken) return false;
        if (complete != null) {
          final fullCleanup = ChatMessageActionHelper.cleanInterruptedMessages(
            complete.messages,
            interruptedLabel: interruptedLabel,
          );
          await conversationService.updateConversation(
            complete.copyWith(messages: fullCleanup.processedMessages),
          );
        }
      } else {
        await conversationService.updateConversation(
          fullConversation.copyWith(messages: cleanup.processedMessages),
        );
      }
    } else if (cleanup.interruptedUpdates.isNotEmpty) {
      for (final fixed in cleanup.interruptedUpdates) {
        await conversationService.updateMessage(fullConversation.id, fixed);
      }
    }

    await conversationService.setCurrentConversationId(fullConversation.id);
    if (_disposed || loadToken != sessionToken) return false;
    onConversationChanged?.call(fullConversation.id);
    return true;
  }

  /// Phone Link 实时同步时原地热刷新当前会话，成功刷新返回 true。
  Future<bool> reloadInPlace(String conversationId) async {
    final limit = math.max(initialMessagePageSize, messages.length + 10);
    final page = await conversationService.getConversationPage(
      conversationId,
      limit: limit,
    );
    if (_disposed ||
        page == null ||
        currentConversation?.id != conversationId ||
        isGenerating ||
        isPreparingSend) {
      return false;
    }
    final conv = page.conversation;
    final modelBindingChanged =
        boundPlatformId != conv.platformId || boundModel != conv.model;
    currentConversation = conv;
    messages
      ..clear()
      ..addAll(conv.messages);
    hasMoreOlderMessages = page.hasMoreOlder;
    isLoadingOlderMessages = false;
    _deletedMessageIdsSinceLoad.clear();
    _pageBoundaryTimestamp = messages.isEmpty ? null : messages.first.timestamp;
    _pageBoundaryMessageId = messages.isEmpty ? null : messages.first.id;
    onClearMessageKeys?.call();
    currentTitle = conv.title;
    thinkingMode = conv.thinkingMode;
    promptPresetEnabled = conv.promptPresetEnabled;
    currentPresetId = conv.promptPresetId;
    boundPlatformId = conv.platformId;
    boundModel = conv.model;
    _safeNotify();
    unawaited(refreshMemory(conv.id));
    if (modelBindingChanged) {
      unawaited(loadCurrentModel());
    }
    return true;
  }

  Future<void> createNewConversation({
    required String defaultTitle,
    bool preserveDraftModelBinding = false,
    int? carryPreparingLockFromToken,
  }) async {
    final createToken = ++sessionToken;
    if (carryPreparingLockFromToken != null &&
        preparingSessionToken == carryPreparingLockFromToken) {
      preparingSessionToken = createToken;
    }
    await stopActiveGenerationForReset();
    if (_disposed || createToken != sessionToken) return;

    final conversation = await conversationService.createNewConversation(
      title: defaultTitle,
      thinkingMode: preserveDraftModelBinding ? thinkingMode : false,
      promptPresetEnabled: preserveDraftModelBinding
          ? promptPresetEnabled
          : false,
      promptPresetId: preserveDraftModelBinding ? currentPresetId : '',
      platformId: preserveDraftModelBinding ? boundPlatformId : '',
      model: preserveDraftModelBinding ? boundModel : '',
    );
    if (_disposed || createToken != sessionToken) return;

    currentConversation = conversation;
    messages.clear();
    hasMoreOlderMessages = false;
    isLoadingOlderMessages = false;
    _deletedMessageIdsSinceLoad.clear();
    _pageBoundaryTimestamp = null;
    _pageBoundaryMessageId = null;
    onClearMessageKeys?.call();
    onResetScrollToBottomButton?.call();
    currentTitle = conversation.title;
    thinkingMode = conversation.thinkingMode;
    promptPresetEnabled = conversation.promptPresetEnabled;
    currentPresetId = conversation.promptPresetId;
    boundPlatformId = conversation.platformId;
    boundModel = conversation.model;
    autoTitleGenerated = false;
    currentMemory = null;
    stageTransitionBanner = null;
    isGenerating = false;
    isLoading = false;
    memoryStatus = null;
    memoryRevision++;
    _safeNotify();

    await loadCurrentModel();
    if (_disposed || createToken != sessionToken) return;
    onConversationChanged?.call(conversation.id);
  }

  Future<void> clearToEmpty({
    required String defaultTitle,
    String? onlyIfId,
  }) async {
    if (onlyIfId != null && currentConversation?.id != onlyIfId) return;

    final resetToken = ++sessionToken;
    await stopActiveGenerationForReset();
    if (_disposed || resetToken != sessionToken) return;

    currentConversation = null;
    messages.clear();
    hasMoreOlderMessages = false;
    isLoadingOlderMessages = false;
    _deletedMessageIdsSinceLoad.clear();
    _pageBoundaryTimestamp = null;
    _pageBoundaryMessageId = null;
    onClearMessageKeys?.call();
    onResetScrollToBottomButton?.call();
    currentTitle = defaultTitle;
    thinkingMode = false;
    promptPresetEnabled = false;
    currentPresetId = '';
    boundPlatformId = '';
    boundModel = '';
    autoTitleGenerated = false;
    currentMemory = null;
    stageTransitionBanner = null;
    isGenerating = false;
    isLoading = false;
    memoryStatus = null;
    memoryRevision++;
    _safeNotify();

    await loadCurrentModel();
    if (_disposed || resetToken != sessionToken) return;
    onConversationChanged?.call(null);
  }

  Future<void> clearCurrentConversationMessages() async {
    final clearToken = ++sessionToken;
    await stopActiveGenerationForReset();
    if (_disposed || clearToken != sessionToken) return;

    final conversationId = currentConversation?.id;
    messages.clear();
    hasMoreOlderMessages = false;
    isLoadingOlderMessages = false;
    _deletedMessageIdsSinceLoad.clear();
    _pageBoundaryTimestamp = null;
    _pageBoundaryMessageId = null;
    onClearMessageKeys?.call();
    onResetScrollToBottomButton?.call();
    currentMemory = null;
    stageTransitionBanner = null;
    isGenerating = false;
    isLoading = false;
    memoryStatus = null;
    memoryRevision++;
    _safeNotify();

    if (conversationId != null) {
      await conversationService.deleteConversationMemory(conversationId);
      if (_disposed || clearToken != sessionToken) return;
    }
    await saveCurrentConversation();
  }

  Future<void> saveCurrentConversation() async {
    final conversation = currentConversation;
    if (conversation == null) return;
    final saveToken = sessionToken;
    final localMessages = List<Message>.from(messages);
    final hasMoreOlder = hasMoreOlderMessages;
    final boundaryTime = _pageBoundaryTimestamp;
    final boundaryId = _pageBoundaryMessageId;
    final deletedIds = Set<String>.from(_deletedMessageIdsSinceLoad);

    // 始终拉取数据库最新元数据（如外部列表页刚修改的置顶状态/标题），避免消息级保存将其覆写回滚。
    final full = await conversationService.getConversationById(conversation.id);
    if (_disposed || saveToken != sessionToken) return;

    var messagesToPersist = localMessages;
    if (hasMoreOlder && full != null && full.messages.isNotEmpty) {
      final loadedIds = localMessages.map((m) => m.id).toSet();
      final olderPrefix = full.messages.where((m) {
        if (loadedIds.contains(m.id) || deletedIds.contains(m.id)) {
          return false;
        }
        if (boundaryTime == null) return false;
        if (m.timestamp.isBefore(boundaryTime)) return true;
        if (m.timestamp.isAtSameMomentAs(boundaryTime) && boundaryId != null) {
          return m.id.compareTo(boundaryId) < 0;
        }
        return false;
      });
      messagesToPersist = <Message>[...olderPrefix, ...localMessages];
    }

    final baseConversation = full ?? conversation;
    final updatedConversation = baseConversation.copyWith(
      messages: messagesToPersist,
      updatedAt: DateTime.now(),
      thinkingMode: thinkingMode,
      promptPresetEnabled: promptPresetEnabled,
      promptPresetId: currentPresetId,
      platformId: boundPlatformId,
      model: boundModel,
    );
    await conversationService.updateConversation(updatedConversation);
    if (_disposed || saveToken != sessionToken) return;
    currentConversation = updatedConversation;
    currentTitle = updatedConversation.title;
    _safeNotify();
    onConversationListChanged?.call();
  }

  /// 分页加载更早的历史消息；若实际插入了旧消息返回 true。
  Future<bool> loadOlderMessages() async {
    final conversationId = currentConversation?.id;
    final cursorTimestamp =
        _pageBoundaryTimestamp ??
        (messages.isEmpty ? null : messages.first.timestamp);
    final cursorId =
        _pageBoundaryMessageId ?? (messages.isEmpty ? null : messages.first.id);
    if (conversationId == null ||
        !hasMoreOlderMessages ||
        isLoadingOlderMessages ||
        cursorTimestamp == null) {
      return false;
    }
    final token = sessionToken;
    isLoadingOlderMessages = true;
    _safeNotify();

    try {
      final page = await conversationService.getConversationPage(
        conversationId,
        limit: olderMessagePageSize,
        beforeTimestamp: cursorTimestamp,
        beforeMessageId: cursorId,
      );
      if (_disposed ||
          token != sessionToken ||
          currentConversation?.id != conversationId) {
        return false;
      }
      if (page == null) {
        hasMoreOlderMessages = false;
        isLoadingOlderMessages = false;
        _safeNotify();
        return false;
      }

      final existingIds = messages.map((m) => m.id).toSet();
      final older = page.conversation.messages
          .where(
            (m) =>
                !existingIds.contains(m.id) &&
                !_deletedMessageIdsSinceLoad.contains(m.id),
          )
          .toList(growable: false);

      if (older.isNotEmpty) {
        messages.insertAll(0, older);
        _pageBoundaryTimestamp = older.first.timestamp;
        _pageBoundaryMessageId = older.first.id;
      }
      hasMoreOlderMessages = page.hasMoreOlder && older.isNotEmpty;
      isLoadingOlderMessages = false;
      _safeNotify();
      return older.isNotEmpty;
    } catch (_) {
      if (!_disposed && token == sessionToken) {
        isLoadingOlderMessages = false;
        _safeNotify();
      }
      return false;
    }
  }

  Future<void> ensureAllMessagesLoaded() async {
    final conversationId = currentConversation?.id;
    if (conversationId == null || !hasMoreOlderMessages) return;
    final token = sessionToken;
    final full = await conversationService.getConversationById(conversationId);
    if (_disposed ||
        full == null ||
        token != sessionToken ||
        currentConversation?.id != conversationId) {
      return;
    }
    final loadedById = <String, Message>{for (final m in messages) m.id: m};
    final merged = <Message>[
      for (final m in full.messages)
        if (!_deletedMessageIdsSinceLoad.contains(m.id))
          loadedById[m.id] ?? m,
    ];
    final fullIds = full.messages.map((m) => m.id).toSet();
    for (final m in messages) {
      if (!fullIds.contains(m.id)) merged.add(m);
    }
    messages
      ..clear()
      ..addAll(merged);
    hasMoreOlderMessages = false;
    isLoadingOlderMessages = false;
    _pageBoundaryTimestamp = messages.isEmpty ? null : messages.first.timestamp;
    _pageBoundaryMessageId = messages.isEmpty ? null : messages.first.id;
    _safeNotify();
  }

  // ===========================================================================
  // 消息级变更操作
  // ===========================================================================

  void truncateAfterIndex(int messageIndex, {Message? updatedAtIndex}) {
    if (updatedAtIndex != null) {
      messages[messageIndex] = updatedAtIndex;
    }
    onRemoveMessageKeys?.call(
      messages.sublist(messageIndex + 1).map((m) => m.id),
    );
    messages.removeRange(messageIndex + 1, messages.length);
    _safeNotify();
  }

  void replaceMessageAt(int index, Message message) {
    messages[index] = message;
    _safeNotify();
  }

  Future<void> switchMessageVariant(Message message, int index) async {
    final updated = ChatMessageActionHelper.applyVariantSelection(
      message,
      index,
    );
    if (updated == null) return;
    final messageIndex = findMessageIndexById(message.id);
    if (messageIndex == -1) return;

    messages[messageIndex] = updated;
    _safeNotify();

    final conversation = currentConversation;
    if (conversation != null) {
      await conversationService.updateMessage(conversation.id, updated);
    }
  }

  Future<void> deleteMessageById(String messageId) async {
    _deletedMessageIdsSinceLoad.add(messageId);
    messages.removeWhere((item) => item.id == messageId);
    onRemoveMessageKeys?.call([messageId]);
    isGenerating = false;
    _safeNotify();
    await saveCurrentConversation();
  }

  @override
  void dispose() {
    _disposed = true;
    sessionToken++;
    final lease = activeBackgroundLease;
    activeBackgroundLease = null;
    if (lease != null) {
      unawaited(lease.release(keepNotification: false));
    }
    final cancelToken = activeCancellationToken;
    activeCancellationToken = null;
    cancelToken?.cancel();
    final controller = activeSendController;
    if (controller != null) {
      if (Platform.isAndroid && liveUpdateService.isAvailable) {
        unawaited(liveUpdateService.stopLiveUpdate());
      }
      unawaited(controller.dispose());
    }
    activeSendController = null;
    super.dispose();
  }
}
