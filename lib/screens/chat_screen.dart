import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../ai/contracts/tool_approval.dart';
import '../controllers/chat_message_action_helper.dart';
import '../controllers/chat_screen_controller.dart';
import '../controllers/chat_scroll_stream_controller.dart';
import '../controllers/chat_send_pipeline.dart';
import '../controllers/chat_session_controller.dart';
import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/attachment.dart';
import '../models/message.dart';
import '../models/token_usage.dart';
import '../models/user_profile.dart';
import '../services/ai_service.dart';
import '../services/background_execution_service.dart';
import '../services/chat_roleplay_memory_coordinator.dart';
import '../services/conversation_service.dart';
import '../services/cross_chat_recall_service.dart';
import '../services/global_memory_service.dart';
import '../services/live_update_service.dart';
import '../services/notification_service.dart';
import '../services/phone_link/phone_link_manager.dart';
import '../services/phone_link/phone_link_models.dart';
import '../services/preset_repository.dart';
import '../services/settings_service.dart';
import '../services/user_service.dart';
import '../utils/platform_utils.dart';
import '../widgets/chat/chat_banners.dart';
import '../widgets/chat/chat_export_helper.dart';
import '../widgets/chat/chat_inspector_drawer.dart';
import '../widgets/chat/chat_message_list_view.dart';
import '../widgets/chat/chat_model_selector_helper.dart';
import '../widgets/chat/chat_more_options_menu.dart';
import '../widgets/chat/chat_selection_bar.dart';
import '../widgets/chat/chat_top_bars.dart';
import '../widgets/chat_input.dart';
import '../widgets/preset_unavailable_dialog.dart';
import '../widgets/shell_approval_dialog.dart';
import 'appearance_settings_screen.dart';
import 'conversation_list_screen.dart';
import 'memory_viewer_screen.dart';
import 'message_search_screen.dart';
import 'settings_screen.dart';
import 'share_image_preview_screen.dart';

export '../widgets/chat/chat_empty_state.dart' show TypingIndicator;

/// 主聊天界面，负责页面视图装配、生命周期监听与弹窗/页面导航。
///
/// 子域模块拆分结构：
/// - 会话状态、分页、持久化与记忆同步：`ChatSessionController`
/// - 发送与流式编排：`ChatSendPipeline` + `ChatSendController`
/// - 记忆、成长阶段、世界书与自动标题：`ChatRoleplayMemoryCoordinator`
/// - 滚动跟随、搜索定位与流式单气泡刷新：`ChatScrollStreamController`
/// - 消息变体、分页历史与编辑弹窗：`ChatMessageActionHelper`
/// - 顶栏 / 检查器 / 空状态 / 悬浮横幅 / 列表 / 菜单 / 导出：`lib/widgets/chat/`
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    this.embedded = false,
    this.controller,
    this.onConversationChanged,
    this.onConversationListChanged,
    this.onOpenSettings,
    this.onOpenBackgroundAppearance,
    this.initialConversationId,
    this.previousPageTitle,
    this.conversationService,
    this.leadingDesktopWidget,
    this.acceptDesktopDrop = true,
  });

  /// 桌面嵌入模式：不渲染移动端导航栏。
  final bool embedded;
  final ChatScreenController? controller;
  final ValueChanged<String?>? onConversationChanged;
  final VoidCallback? onConversationListChanged;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onOpenBackgroundAppearance;
  final String? initialConversationId;
  final String? previousPageTitle;

  /// 测试注入；生产环境使用默认单例。
  final ConversationService? conversationService;

  /// 桌面端顶栏左侧可选插槽（例如侧栏收起时的展开按钮）。
  final Widget? leadingDesktopWidget;

  /// 桌面端当前聊天页是否处于前台可接收文件拖拽/剪贴板贴图状态。
  final bool acceptDesktopDrop;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final ChatScrollStreamController _scrollStream = ChatScrollStreamController();
  final AIService _aiService = AIService();
  late final ConversationService _conversationService;
  final SettingsService _settingsService = SettingsService();
  final NotificationService _notificationService = NotificationService();
  final LiveUpdateService _liveUpdateService = LiveUpdateService();
  final BackgroundExecutionService _backgroundExecutionService =
      BackgroundExecutionService();
  final PresetRepository _presetRepository = PresetRepository.instance;
  final UserService _userService = UserService();
  final GlobalMemoryService _globalMemoryService = GlobalMemoryService();
  final CrossChatRecallService _crossChatRecallService =
      CrossChatRecallService();
  final ConversationToolApprovalMemory _toolApprovalMemory =
      ConversationToolApprovalMemory();

  late final ChatRoleplayMemoryCoordinator _roleplayMemory;
  late final ChatSessionController _session;
  late final ChatSendPipeline _sendPipeline;

  StreamSubscription<PhoneLinkLiveUpdateEvent>? _liveSyncSub;

  // 纯界面外观与面板状态
  UserProfile? _userProfile;
  String _backgroundImagePath = SettingsService.defaultBackgroundImagePath;
  double _backgroundImageOpacity =
      SettingsService.defaultBackgroundImageOpacity;
  Locale? _lastAppliedLocale;
  bool _inspectorOpen = false;
  int _inspectorTab = 0; // 0: 记忆档案, 1: 世界书
  bool _autoExpandThinking = SettingsService.autoExpandThinkingNotifier.value;
  bool _isSelectionMode = false;
  final Set<String> _selectedMessageIds = <String>{};

  @override
  void initState() {
    super.initState();
    _conversationService = widget.conversationService ?? ConversationService();
    _roleplayMemory = ChatRoleplayMemoryCoordinator(
      conversationService: _conversationService,
      settingsService: _settingsService,
      aiService: _aiService,
    );
    _session = ChatSessionController(
      conversationService: _conversationService,
      settingsService: _settingsService,
      liveUpdateService: _liveUpdateService,
      roleplayMemory: _roleplayMemory,
      presetRepository: _presetRepository,
      onConversationChanged: (id) => widget.onConversationChanged?.call(id),
      onConversationListChanged: () => widget.onConversationListChanged?.call(),
      onClearMessageKeys: _scrollStream.clearMessageKeys,
      onRemoveMessageKeys: _scrollStream.removeMessageKeys,
      onCancelStreaming: () => _scrollStream.cancelStreaming(isMounted: mounted),
      onResetScrollToBottomButton: () =>
          _scrollStream.showScrollToBottomNotifier.value = false,
    )..addListener(_onSessionChanged);

    _sendPipeline = ChatSendPipeline(
      conversationService: _conversationService,
      settingsService: _settingsService,
      aiService: _aiService,
      notificationService: _notificationService,
      liveUpdateService: _liveUpdateService,
      backgroundExecutionService: _backgroundExecutionService,
      globalMemoryService: _globalMemoryService,
      crossChatRecallService: _crossChatRecallService,
      toolApprovalMemory: _toolApprovalMemory,
      roleplayMemoryCoordinator: _roleplayMemory,
    );

    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_handleSelectionEscapeKey);
    _presetRepository.addListener(_onExternalChange);
    UserService.profileNotifier.addListener(_onUserProfileChanged);
    SettingsService.autoExpandThinkingNotifier.addListener(
      _onAutoExpandThinkingChanged,
    );
    PhoneLinkManager.instance.addListener(_onExternalChange);
    unawaited(_initPhoneLink());

    widget.controller?.attach(
      owner: this,
      openConversation: _openConversation,
      createNewConversation: _createNewConversation,
      clearCurrentConversation: _clearToEmptyConversation,
      refreshConfiguration: () => unawaited(_checkConfiguration()),
    );

    _scrollStream.attachScrollListener(
      hasMessages: () => _session.messages.isNotEmpty,
      hasMoreOlderMessages: () => _session.hasMoreOlderMessages,
      isLoadingOlderMessages: () => _session.isLoadingOlderMessages,
      onLoadOlderMessages: () => unawaited(_loadOlderMessages()),
    );

    _initializeApp();
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(this);
      widget.controller?.attach(
        owner: this,
        openConversation: _openConversation,
        createNewConversation: _createNewConversation,
        clearCurrentConversation: _clearToEmptyConversation,
        refreshConfiguration: () => unawaited(_checkConfiguration()),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.resumed:
        _notificationService.setAppForegroundState(true);
        PhoneLinkManager.instance.onAppResumed();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _notificationService.setAppForegroundState(false);
        break;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentLocale = Localizations.maybeLocaleOf(context);
    if (_lastAppliedLocale == currentLocale && _lastAppliedLocale != null) {
      return;
    }
    _lastAppliedLocale = currentLocale;
    unawaited(_session.loadCurrentModel());
    unawaited(_loadBackgroundSettings());
    unawaited(_presetRepository.ensureLoaded());
  }

  @override
  void dispose() {
    _liveSyncSub?.cancel();
    PhoneLinkManager.instance.removeListener(_onExternalChange);
    _presetRepository.removeListener(_onExternalChange);
    UserService.profileNotifier.removeListener(_onUserProfileChanged);
    SettingsService.autoExpandThinkingNotifier.removeListener(
      _onAutoExpandThinkingChanged,
    );
    widget.controller?.detach(this);
    _session.removeListener(_onSessionChanged);
    _session.dispose();
    unawaited(_aiService.dispose());
    _scrollStream.dispose();
    HardwareKeyboard.instance.removeHandler(_handleSelectionEscapeKey);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool _handleSelectionEscapeKey(KeyEvent event) {
    if (!mounted || !_isSelectionMode) return false;
    if (event is! KeyDownEvent) return false;
    if (event.logicalKey != LogicalKeyboardKey.escape) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    _exitSelectionMode();
    return true;
  }

  List<Message> get _selectableMessages => _session.messages
      .where((m) => m.status != MessageStatus.sending)
      .toList(growable: false);

  void _enterSelectionMode(Message initialMessage) {
    if (initialMessage.status == MessageStatus.sending) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSelectionMode = true;
      _selectedMessageIds
        ..clear()
        ..add(initialMessage.id);
    });
  }

  void _exitSelectionMode() {
    if (!_isSelectionMode && _selectedMessageIds.isEmpty) return;
    setState(() {
      _isSelectionMode = false;
      _selectedMessageIds.clear();
    });
  }

  void _toggleMessageSelection(Message message) {
    if (!_isSelectionMode || message.status == MessageStatus.sending) return;
    setState(() {
      if (!_selectedMessageIds.remove(message.id)) {
        _selectedMessageIds.add(message.id);
      }
    });
  }

  void _toggleSelectAllMessages() {
    final selectable = _selectableMessages;
    if (selectable.isEmpty) return;
    final allSelected = selectable.every(
      (m) => _selectedMessageIds.contains(m.id),
    );
    setState(() {
      if (allSelected) {
        _selectedMessageIds.clear();
      } else {
        _selectedMessageIds
          ..clear()
          ..addAll(selectable.map((m) => m.id));
      }
    });
  }

  bool get _canSelectRange {
    if (_selectedMessageIds.length < 2) return false;
    final selectable = _selectableMessages;
    var first = -1;
    var last = -1;
    for (var i = 0; i < selectable.length; i++) {
      if (_selectedMessageIds.contains(selectable[i].id)) {
        if (first < 0) first = i;
        last = i;
      }
    }
    if (first < 0 || last - first < 2) return false;
    for (var i = first + 1; i < last; i++) {
      if (!_selectedMessageIds.contains(selectable[i].id)) {
        return true;
      }
    }
    return false;
  }

  void _selectRangeBetweenEndpoints() {
    final selectable = _selectableMessages;
    var first = -1;
    var last = -1;
    for (var i = 0; i < selectable.length; i++) {
      if (_selectedMessageIds.contains(selectable[i].id)) {
        if (first < 0) first = i;
        last = i;
      }
    }
    if (first < 0 || last <= first) return;
    setState(() {
      for (var i = first; i <= last; i++) {
        _selectedMessageIds.add(selectable[i].id);
      }
    });
  }

  Future<void> _openShareImagePreview() async {
    final selected = _selectableMessages
        .where((m) => _selectedMessageIds.contains(m.id))
        .toList(growable: false);
    if (selected.isEmpty) return;

    final activePreset = _session.activePreset;
    final activeStageId = ChatRoleplayMemoryCoordinator.activeStageIdForPreset(
      activePreset,
      _session.currentMemory,
    );

    await Navigator.of(context).push<void>(
      CupertinoPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => ShareImagePreviewScreen(
          title: _session.currentTitle,
          messages: selected,
          userProfile: _userProfile,
          activePreset: activePreset,
          activeStageId: activeStageId,
          assistantName: _session.currentModel,
        ),
      ),
    );
  }

  // 初始化与监听
  Future<void> _initializeApp() async {
    final startupToken = _session.sessionToken;
    await _checkConfiguration();
    if (!mounted || _session.sessionToken != startupToken) return;

    final conversationId =
        widget.initialConversationId ??
        await _conversationService.resolveConversationForStartup();
    if (!mounted || _session.sessionToken != startupToken) return;
    if (conversationId != null) {
      await _openConversation(conversationId);
    }
  }

  void _onSessionChanged() {
    if (!mounted) return;
    if (_isSelectionMode) {
      final validIds = _selectableMessages.map((m) => m.id).toSet();
      _selectedMessageIds.removeWhere((id) => !validIds.contains(id));
      if (validIds.isEmpty) {
        _isSelectionMode = false;
        _selectedMessageIds.clear();
      }
    }
    setState(() {});
  }

  void _onExternalChange() {
    if (mounted) setState(() {});
  }

  void _onUserProfileChanged() {
    final updated = UserService.profileNotifier.value;
    if (!mounted || updated == null) return;
    setState(() => _userProfile = updated);
  }

  void _onAutoExpandThinkingChanged() {
    final next = SettingsService.autoExpandThinkingNotifier.value;
    if (!mounted || _autoExpandThinking == next) return;
    setState(() => _autoExpandThinking = next);
  }

  Future<void> _initPhoneLink() async {
    final manager = PhoneLinkManager.instance;
    await manager.initialize();
    if (!mounted) return;
    await _liveSyncSub?.cancel();
    if (!mounted) return;
    _liveSyncSub = manager.liveConversationUpdateStream.listen(
      _onLiveConversationUpdate,
    );
  }

  Future<void> _onLiveConversationUpdate(
    PhoneLinkLiveUpdateEvent event,
  ) async {
    if (!mounted) return;
    final currentId = _session.currentConversation?.id;
    if (currentId == null || currentId != event.conversationId) return;

    if (event.type == PhoneLinkLiveUpdateType.delete) {
      if (widget.embedded) {
        await _clearToEmptyConversation(onlyIfId: event.conversationId);
      } else {
        // 仅移除当前 ChatScreen 自身路由，避免误弹顶层弹窗或子设置页。
        final route = ModalRoute.of(context);
        if (route != null && route.isActive && !route.isFirst) {
          Navigator.of(context).removeRoute(route);
        }
      }
      return;
    }

    if (_session.isGenerating || _session.isPreparingSend) return;
    final reloaded = await _session.reloadInPlace(event.conversationId);
    if (reloaded && mounted && _scrollStream.autoScrollToBottom) {
      _scrollToBottom(force: false);
    }
  }

  Future<void> _checkConfiguration() async {
    final liveUpdateEnabled = await _settingsService.getLiveUpdateEnabled();
    final memoryCompressionEnabled = await _settingsService
        .getMemoryCompressionEnabled();
    final autoExpandThinking = await _settingsService.getAutoExpandThinking();
    await _presetRepository.ensureLoaded();
    final userProfile = await _userService.getUserProfile();
    final backgroundImagePath = await _settingsService.getBackgroundImagePath();
    final backgroundImageOpacity = await _settingsService
        .getBackgroundImageOpacity();
    if (!mounted) return;
    _session.applySettingsSnapshot(
      liveUpdateEnabled: liveUpdateEnabled,
      memoryCompressionEnabled: memoryCompressionEnabled,
    );
    setState(() {
      _autoExpandThinking = autoExpandThinking;
      _userProfile = userProfile;
      _backgroundImagePath = backgroundImagePath;
      _backgroundImageOpacity = backgroundImageOpacity;
    });
    await _session.loadCurrentModel();
  }

  Future<void> _loadBackgroundSettings() async {
    final backgroundImagePath = await _settingsService.getBackgroundImagePath();
    final backgroundImageOpacity = await _settingsService
        .getBackgroundImageOpacity();
    if (!mounted) return;
    setState(() {
      _backgroundImagePath = backgroundImagePath;
      _backgroundImageOpacity = backgroundImageOpacity;
    });
  }

  // 会话操作与滚动桥接
  Future<void> _openConversation(
    String conversationId, {
    bool forceReload = false,
  }) async {
    _exitSelectionMode();
    final l10n = AppLocalizations.of(context)!;
    final loaded = await _session.loadConversation(
      conversationId,
      forceReload: forceReload,
      interruptedLabel: l10n.responseInterrupted,
    );
    if (loaded && mounted) {
      _scrollToBottom(force: true);
    }
  }

  Future<void> _createNewConversation() async {
    _exitSelectionMode();
    final l10n = AppLocalizations.of(context)!;
    await _session.createNewConversation(defaultTitle: l10n.newConversation);
  }

  Future<void> _clearToEmptyConversation({String? onlyIfId}) async {
    _exitSelectionMode();
    final l10n = AppLocalizations.of(context)!;
    await _session.clearToEmpty(
      defaultTitle: l10n.newConversation,
      onlyIfId: onlyIfId,
    );
  }

  Future<void> _loadOlderMessages() async {
    final scrollCtrl = _scrollStream.scrollController;
    final previousMaxExtent = scrollCtrl.hasClients
        ? scrollCtrl.position.maxScrollExtent
        : 0.0;
    final previousPixels = scrollCtrl.hasClients
        ? scrollCtrl.position.pixels
        : 0.0;
    final inserted = await _session.loadOlderMessages();
    if (inserted && mounted) {
      _scrollStream.preserveAnchorAfterPrepend(
        previousMaxExtent: previousMaxExtent,
        previousPixels: previousPixels,
        isMounted: () => mounted,
      );
    }
  }

  void _scrollToBottom({bool force = false}) {
    _scrollStream.scrollToBottom(
      force: force,
      isMounted: () => mounted,
      isGenerating: () => _session.isGenerating,
      isReducedMotion: () => mounted && AppMotion.reduced(context),
    );
  }

  // 发送消息与消息级 CRUD
  Future<void> _sendMessage(
    String content, {
    List<Attachment> attachments = const [],
    bool skipUserMessage = false,
    Message? targetAiMessage,
    List<Message>? historyOverride,
    String initialAnswer = '',
    String initialReasoning = '',
    int? initialReasoningDurationMs,
    TokenUsage? initialTokenUsage,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    await _sendPipeline.execute(
      request: ChatSendRequest(
        content: content,
        attachments: attachments,
        skipUserMessage: skipUserMessage,
        targetAiMessage: targetAiMessage,
        historyOverride: historyOverride,
        initialAnswer: initialAnswer,
        initialReasoning: initialReasoning,
        initialReasoningDurationMs: initialReasoningDurationMs,
        initialTokenUsage: initialTokenUsage,
      ),
      session: _session,
      ui: ChatSendUiDelegate(
        isMounted: () => mounted,
        onShowConfigurationDialog: _showConfigurationDialog,
        onConfirmDisableUnavailablePreset: () => showPresetUnavailableDialog(
          context,
          AppLocalizations.of(context)!,
        ),
        onScrollToBottom: _scrollToBottom,
        onBeginStreamingUi: _scrollStream.beginStreaming,
        onScheduleStreamingUpdate: (message) {
          _scrollStream.scheduleStreamingBubbleUpdate(
            message: message,
            onUpdateMessageInList: _session.updateMessageInListSilently,
            isMounted: () => mounted,
            onFallbackSetState: () => setState(() {}),
            isGenerating: () => _session.isGenerating,
            isReducedMotion: () => mounted && AppMotion.reduced(context),
          );
        },
        onFinishStreamingUi: (message, {required bool isCurrent}) {
          _scrollStream.finishStreamingUpdate(message.id, isMounted: mounted);
          if (!mounted) return;
          _session.finishStreamingMessage(message, isCurrent: isCurrent);
        },
        onRequestShellApproval: (request, cancellationToken) =>
            showShellApprovalDialog(
              context: context,
              request: request,
              cancellationToken: cancellationToken,
            ),
        onRequestMcpApproval: (request, cancellationToken) =>
            showMcpToolApprovalDialog(
              context: context,
              request: request,
              cancellationToken: cancellationToken,
            ),
        onRequestComputerUseApproval: (request, cancellationToken) =>
            showComputerUseApprovalDialog(
              context: context,
              request: request,
              cancellationToken: cancellationToken,
            ),
      ),
      l10n: l10n,
    );
  }

  Future<void> _editUserMessage(Message message) async {
    final editedContent = await ChatMessageActionHelper.showEditMessageDialog(
      context,
      message,
    );
    if (!mounted) return;
    if (editedContent != null &&
        editedContent.trim().isNotEmpty &&
        editedContent != message.content) {
      await _resubmitMessage(message, editedContent);
    }
  }

  Future<void> _resubmitMessage(Message message, String newContent) async {
    final actionToken = _session.sessionToken;
    if (_session.activeSendController != null) {
      await _session.stopActiveGenerationForReset();
      if (!mounted || actionToken != _session.sessionToken) return;
    }

    final messageIndex = _session.findMessageIndexById(message.id);
    if (messageIndex == -1) return;

    _session.truncateAfterIndex(
      messageIndex,
      updatedAtIndex: newContent != message.content
          ? message.copyWith(content: newContent)
          : null,
    );
    await _sendMessage(
      newContent,
      attachments: message.attachments,
      skipUserMessage: true,
    );
  }

  Future<void> _regenerateAiResponse(Message message) async {
    final l10n = AppLocalizations.of(context)!;
    final actionToken = _session.sessionToken;
    final confirmed = await ChatMessageActionHelper.showConfirmDialog(
      context: context,
      title: l10n.regenerateResponse,
      message: l10n.regenerateConfirm,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.confirm,
    );
    if (!confirmed || !mounted || actionToken != _session.sessionToken) return;

    if (_session.activeSendController != null) {
      await _session.stopActiveGenerationForReset();
      if (!mounted || actionToken != _session.sessionToken) return;
    }

    final messageIndex = _session.findMessageIndexById(message.id);
    if (messageIndex <= 0 || !_session.messages[messageIndex - 1].isUser) {
      return;
    }

    final userMessage = _session.messages[messageIndex - 1];
    final prepared = ChatMessageActionHelper.prepareRegenerateTarget(
      _session.messages[messageIndex],
    );
    final history = await ChatMessageActionHelper.resolveHistoryBeforeMessage(
      conversationService: _conversationService,
      conversationId: _session.currentConversation?.id,
      hasMoreOlderMessages: _session.hasMoreOlderMessages,
      localMessages: _session.messages,
      localBoundaryIndex: messageIndex - 1,
      boundaryMessageId: userMessage.id,
    );
    if (!mounted || actionToken != _session.sessionToken) return;

    _session.truncateAfterIndex(messageIndex, updatedAtIndex: prepared);
    await _session.saveCurrentConversation();
    if (!mounted || actionToken != _session.sessionToken) return;

    await _sendMessage(
      userMessage.content,
      attachments: userMessage.attachments,
      skipUserMessage: true,
      targetAiMessage: prepared,
      historyOverride: history,
    );
  }

  Future<void> _continueGeneration(Message message) async {
    if (_session.isGenerating || message.isUser) return;
    final actionToken = _session.sessionToken;
    final l10n = AppLocalizations.of(context)!;
    final messageIndex = _session.findMessageIndexById(message.id);
    if (messageIndex == -1 || messageIndex != _session.messages.length - 1) {
      return;
    }

    final target = ChatMessageActionHelper.prepareContinueTarget(message);
    _session.replaceMessageAt(messageIndex, target);
    await _session.saveCurrentConversation();
    if (!mounted || actionToken != _session.sessionToken) return;

    final continueHistory =
        await ChatMessageActionHelper.resolveHistoryThroughMessage(
          conversationService: _conversationService,
          conversationId: _session.currentConversation?.id,
          hasMoreOlderMessages: _session.hasMoreOlderMessages,
          localMessages: _session.messages,
          localTargetIndex: messageIndex,
          targetMessageId: target.id,
        );
    if (!mounted || actionToken != _session.sessionToken) return;

    await _sendMessage(
      l10n.continueGenerationPrompt,
      skipUserMessage: true,
      targetAiMessage: target,
      historyOverride: continueHistory,
      initialAnswer: target.content,
      initialReasoning: target.reasoningContent ?? '',
      initialReasoningDurationMs: target.reasoningDurationMs,
      initialTokenUsage: target.tokenUsage,
    );
  }

  Future<void> _deleteMessage(Message message) async {
    final l10n = AppLocalizations.of(context)!;
    final actionToken = _session.sessionToken;
    final confirmed = await ChatMessageActionHelper.showConfirmDialog(
      context: context,
      title: l10n.deleteMessage,
      message: l10n.deleteMessageConfirm,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.delete,
      isDestructive: true,
    );
    if (!confirmed || !mounted || actionToken != _session.sessionToken) return;

    if (_session.activeSendController != null) {
      await _session.stopActiveGenerationForReset();
      if (!mounted || actionToken != _session.sessionToken) return;
    }
    await _session.deleteMessageById(message.id);
  }

  Future<void> _forkConversation(Message message) async {
    final conversation = _session.currentConversation;
    if (conversation == null || _session.isGenerating) return;
    final actionToken = _session.sessionToken;
    final index = _session.findMessageIndexById(message.id);
    if (index == -1) return;

    final l10n = AppLocalizations.of(context)!;
    final fork = await _conversationService.forkConversation(
      sourceConversationId: conversation.id,
      messageIndex: index,
      messageId: message.id,
      title: '${_session.currentTitle} · ${l10n.forkConversation}',
    );
    if (!mounted) return;
    if (actionToken != _session.sessionToken) {
      widget.onConversationListChanged?.call();
      return;
    }
    await _openConversation(fork.id);
  }

  Future<void> _clearCurrentConversation() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ChatMessageActionHelper.showConfirmDialog(
      context: context,
      title: l10n.clearConversation,
      message: l10n.clearConversationConfirm,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.delete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await _session.clearCurrentConversationMessages();
  }

  // 导航、菜单、模型选择与 Handoff
  void _showConfigurationDialog() {
    final l10n = AppLocalizations.of(context)!;
    showAppAlertDialog<void>(
      context: context,
      title: l10n.needConfiguration,
      message: l10n.configureAPIPrompt,
      actions: [
        AppDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        AppDialogAction(
          label: l10n.goToSettings,
          isDefault: true,
          onPressed: () {
            Navigator.pop(context);
            _openSettings();
          },
        ),
      ],
    );
  }

  Future<void> _openSettings() async {
    final openSettings = widget.onOpenSettings;
    if (openSettings != null) {
      openSettings();
      return;
    }
    await Navigator.push(
      context,
      CupertinoPageRoute<void>(builder: (context) => const SettingsScreen()),
    );
    if (!mounted) return;
    await _checkConfiguration();
    if (!mounted) return;
    await _session.loadCurrentModel();
    if (!mounted) return;
    await _loadBackgroundSettings();
  }

  Future<void> _openBackgroundAppearance() async {
    final callback = widget.onOpenBackgroundAppearance;
    if (callback != null) {
      callback();
      return;
    }
    await Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute<void>(
        builder: (_) => const AppearanceSettingsScreen(),
      ),
    );
    if (!mounted) return;
    await _loadBackgroundSettings();
  }

  Future<void> _openConversationList() async {
    await Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (context) => ConversationListScreen(
          service: _conversationService,
          selectedConversationId: _session.currentConversation?.id,
          onBeforeDeleteConversation: (deletedId) async {
            if (_session.currentConversation?.id == deletedId) {
              await _clearToEmptyConversation();
            }
          },
          onConversationSelected: (conversationId) {
            if (conversationId != null) {
              _openConversation(conversationId);
            } else {
              _clearToEmptyConversation();
            }
          },
        ),
      ),
    );
  }

  Future<void> _openMessageSearch() async {
    final l10n = AppLocalizations.of(context)!;
    final actionToken = _session.sessionToken;
    await _session.ensureAllMessagesLoaded();
    if (!mounted || actionToken != _session.sessionToken) return;
    final snapshot = List<Message>.from(_session.messages);
    final String? messageId;
    if (useWideLayout(MediaQuery.sizeOf(context))) {
      messageId = await showAppModalWindow<String>(
        context: context,
        title: l10n.searchMessages,
        maxWidth: 640,
        maxHeight: 540,
        builder: (_) => MessageSearchScreen(messages: snapshot, embedded: true),
      );
    } else {
      messageId = await Navigator.push<String>(
        context,
        CupertinoPageRoute(
          builder: (context) => MessageSearchScreen(messages: snapshot),
        ),
      );
    }

    if (messageId != null && mounted && actionToken == _session.sessionToken) {
      await _scrollStream.scrollToMessage(
        messageId,
        _session.messages,
        isMounted: () => mounted,
      );
    }
  }

  void _openMemoryViewer() {
    final conversation = _session.currentConversation;
    if (conversation == null) return;
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => MemoryViewerScreen(
          conversationId: conversation.id,
          conversationService: _conversationService,
          roleplayMode: _session.roleplayActive,
          preset: _session.activePreset,
          memoryCompressionEnabled: _session.memoryCompressionEnabled,
          revision: _session.memoryRevision,
          onMemoryChanged: () =>
              unawaited(_session.refreshMemory(conversation.id)),
        ),
      ),
    );
  }

  Future<void> _showModelSelector({BuildContext? anchorContext}) async {
    final actionToken = _session.sessionToken;
    final selection = await pickConversationModelBinding(
      context: context,
      settingsService: _settingsService,
      boundPlatformId: _session.boundPlatformId,
      boundModel: _session.boundModel,
      anchorContext: anchorContext,
    );
    if (selection == null || !mounted || actionToken != _session.sessionToken) {
      return;
    }
    await _session.applyModelBinding(
      platformId: selection.followGlobal ? '' : selection.platformId,
      model: selection.followGlobal ? '' : selection.model,
    );
  }

  void _showMoreOptions({BuildContext? anchorContext}) {
    final hasWorldInfo = _session.activePreset?.worldInfo != null;
    showChatMoreOptionsMenu(
      context: context,
      anchorContext: anchorContext,
      hasConversation: _session.currentConversation != null,
      hasWorldInfo: hasWorldInfo,
      inspectorOpen: _inspectorOpen,
      canSendHandoff: PhoneLinkManager.instance.canSendHandoff,
      onToggleInspector: () => setState(() => _inspectorOpen = !_inspectorOpen),
      onOpenMemoryViewer: _openMemoryViewer,
      onOpenBackgroundAppearance: _openBackgroundAppearance,
      onShowExportFormat: () => showChatExportFormatSheet(
        context: context,
        conversation: _session.currentConversation,
        conversationService: _conversationService,
      ),
      onSendHandoff: _sendCurrentConversationHandoff,
      onOpenSettings: _openSettings,
      onClearConversation: _clearCurrentConversation,
    );
  }

  Future<void> _sendCurrentConversationHandoff() async {
    final conv = _session.currentConversation;
    if (conv == null) return;
    final l10n = AppLocalizations.of(context)!;
    final manager = PhoneLinkManager.instance;
    try {
      if (manager.isDesktop) {
        await manager.pushConversationToMobile(conv.id, l10n);
      } else {
        await manager.pushConversationToHost(conv.id, l10n);
      }
      if (!mounted) return;
      await showAppAlertDialog<void>(
        context: context,
        title: l10n.phoneLinkSendHandoff,
        message: l10n.phoneLinkHandoffSent,
        actions: [
          AppDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    } catch (e) {
      if (!mounted) return;
      await showAppAlertDialog<void>(
        context: context,
        title: l10n.error,
        message: e.toString(),
        actions: [
          AppDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    }
  }

  // 页面装配
  @override
  Widget build(BuildContext context) {
    final isWide = useWideLayout(MediaQuery.sizeOf(context));
    final activePreset = _session.activePreset;
    final activeStageId = ChatRoleplayMemoryCoordinator.activeStageIdForPreset(
      activePreset,
      _session.currentMemory,
    );

    final chatBody = Builder(
      builder: (innerContext) {
        final isDark = AppColors.isDark(innerContext);
        final mediaPadding = MediaQuery.paddingOf(innerContext);
        final topInset = widget.embedded ? 62.0 : (mediaPadding.top + 58.0);
        final bottomReserve = (isWide ? 136.0 : 128.0) + mediaPadding.bottom;
        final hasWallpaper = _backgroundImagePath.isNotEmpty;
        // 自定义壁纸开启时叠加克制护读底垫（Apple backerColor），保障玻璃胶囊内图标/文字对比度。
        final Color? wallpaperBackerColor = hasWallpaper
            ? (isDark
                  ? Color.fromRGBO(
                      12,
                      13,
                      18,
                      (0.16 + _backgroundImageOpacity * 0.22).clamp(0.16, 0.36),
                    )
                  : Color.fromRGBO(
                      255,
                      255,
                      255,
                      (0.18 + _backgroundImageOpacity * 0.22).clamp(0.18, 0.38),
                    ))
            : null;
        final scrollEdgeFadeColor = isDark
            ? const Color(0xFF0C0E14)
            : const Color(0xFFF2F4FA);

        /*
         * 使用 GlassBackdropGroup.hoisted 将聊天页互不重叠的悬浮液态玻璃（顶栏、
         * 状态横幅、回到底部按钮、附件预览、输入胶囊）合并为最多 2 次全屏拷贝；
         * 背景与消息列表位于 backdrop 槽内自动退出合批，避免列表内元素干扰悬浮栏。
         */
        return GlassBackdropGroup.hoisted(
          backdrop: Stack(
            children: [
              Positioned.fill(
                child: ChatBackgroundLayer(
                  embedded: widget.embedded,
                  backgroundImagePath: _backgroundImagePath,
                  backgroundImageOpacity: _backgroundImageOpacity,
                ),
              ),
              Positioned.fill(
                child: GlassScrollEdgeEffect(
                  style: hasWallpaper
                      ? GlassScrollEdgeStyle.blur
                      : GlassScrollEdgeStyle.soft,
                  topFadeHeight:
                      widget.embedded ? 34.0 : mediaPadding.top + 32.0,
                  bottomFadeHeight: mediaPadding.bottom + 42.0,
                  maxSigma: 12.0,
                  fadeColor: scrollEdgeFadeColor,
                  child: ChatMessageListView(
                    messages: _session.messages,
                    scrollController: _scrollStream.scrollController,
                    keyForMessage: _scrollStream.keyForMessage,
                    streamingMessageId: _scrollStream.streamingMessageId,
                    streamingMessageNotifier:
                        _scrollStream.streamingMessageNotifier,
                    hasMoreOlderMessages: _session.hasMoreOlderMessages,
                    isLoadingOlderMessages: _session.isLoadingOlderMessages,
                    isLoading: _session.isLoading,
                    isGenerating: _session.isGenerating,
                    isConfigured: _session.isConfigured,
                    isWide: isWide,
                    topInset: topInset,
                    bottomReserve: bottomReserve,
                    userProfile: _userProfile,
                    activePreset: activePreset,
                    activeStageId: activeStageId,
                    assistantName: _session.currentModel,
                    autoExpandThinking: _autoExpandThinking,
                    onEdit: _editUserMessage,
                    onRegenerate: _regenerateAiResponse,
                    onResubmit: (msg) => _resubmitMessage(msg, msg.content),
                    onVariantChanged: _session.switchMessageVariant,
                    onDelete: _deleteMessage,
                    onContinue: _continueGeneration,
                    onFork: _forkConversation,
                    onTakeControl: _session.stopGenerating,
                    isSelectionMode: _isSelectionMode,
                    selectedMessageIds: _selectedMessageIds,
                    onEnterSelectionMode: _enterSelectionMode,
                    onToggleSelection: _toggleMessageSelection,
                  ),
                ),
              ),
            ],
          ),
          overlay: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: widget.embedded
                    ? ChatDesktopTopBar(
                        title: _session.currentTitle,
                        currentModel: _session.currentModel,
                        hasMessages: _session.messages.isNotEmpty,
                        inspectorOpen: _inspectorOpen,
                        leadingWidget: widget.leadingDesktopWidget,
                        backerColor: wallpaperBackerColor,
                        onShowModelSelector: (anchor) =>
                            _showModelSelector(anchorContext: anchor),
                        onOpenMessageSearch: _openMessageSearch,
                        onToggleInspector: () =>
                            setState(() => _inspectorOpen = !_inspectorOpen),
                        onShowMoreOptions: (anchor) =>
                            _showMoreOptions(anchorContext: anchor),
                        moreOptionsItems: buildChatMoreOptionsPopoverItems(
                          context: context,
                          hasConversation: _session.currentConversation != null,
                          hasWorldInfo: _session.activePreset?.worldInfo != null,
                          inspectorOpen: _inspectorOpen,
                          canSendHandoff:
                              PhoneLinkManager.instance.canSendHandoff,
                          onToggleInspector: () =>
                              setState(() => _inspectorOpen = !_inspectorOpen),
                          onOpenMemoryViewer: _openMemoryViewer,
                          onOpenBackgroundAppearance: _openBackgroundAppearance,
                          onShowExportFormat: () => showChatExportFormatSheet(
                            context: context,
                            conversation: _session.currentConversation,
                            conversationService: _conversationService,
                          ),
                          onSendHandoff: _sendCurrentConversationHandoff,
                          onOpenSettings: _openSettings,
                          onClearConversation: _clearCurrentConversation,
                        ),
                      )
                    : ChatMobileFloatingTopBar(
                        title: _session.currentTitle,
                        currentModel: _session.currentModel,
                        hasMessages: _session.messages.isNotEmpty,
                        hasConversation: _session.currentConversation != null,
                        backerColor: wallpaperBackerColor,
                        onOpenConversationList: _openConversationList,
                        onShowModelSelector: () => _showModelSelector(),
                        onOpenMessageSearch: _openMessageSearch,
                        onOpenMemoryViewer: _openMemoryViewer,
                        onShowMoreOptions: () => _showMoreOptions(),
                      ),
              ),
              if (!_session.isConfigured)
                Positioned(
                  top: topInset + 6,
                  left: isWide ? 20 : 12,
                  right: isWide ? 20 : 12,
                  child: ChatUnconfiguredBanner(
                    onOpenSettings: _openSettings,
                    backerColor: wallpaperBackerColor,
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_session.stageTransitionBanner != null)
                      ChatStageTransitionBanner(
                        message: _session.stageTransitionBanner!,
                        isWide: isWide,
                        onTap: () {
                          _session.dismissStageTransitionBanner();
                          if (isWide) {
                            setState(() {
                              _inspectorTab = 0;
                              _inspectorOpen = true;
                            });
                          } else {
                            _openMemoryViewer();
                          }
                        },
                        onDismiss: _session.dismissStageTransitionBanner,
                      ),
                    if (_session.memoryStatus != null)
                      ChatMemoryStatusBanner(
                        status: _session.memoryStatus!,
                        isWide: isWide,
                      ),
                    if (!_isSelectionMode)
                      ChatScrollToBottomButton(
                        showNotifier: _scrollStream.showScrollToBottomNotifier,
                        hasMessages: _session.messages.isNotEmpty,
                        backerColor: wallpaperBackerColor,
                        onPressed: () => _scrollToBottom(force: true),
                      ),
                    AnimatedSwitcher(
                      duration: AppMotion.reduced(context)
                          ? AppMotion.reducedDuration
                          : AppSpring.snappy.approximateDuration,
                      switchInCurve: AppSpring.snappy.approximateCurve,
                      switchOutCurve: Curves.easeOut,
                      child: _isSelectionMode
                          ? ChatSelectionBar(
                              key: const ValueKey('chat_selection_bar'),
                              selectedCount: _selectedMessageIds.length,
                              allSelected:
                                  _selectableMessages.isNotEmpty &&
                                  _selectableMessages.every(
                                    (m) => _selectedMessageIds.contains(m.id),
                                  ),
                              canSelectRange: _canSelectRange,
                              onCancel: _exitSelectionMode,
                              onToggleSelectAll: _toggleSelectAllMessages,
                              onSelectRange: _selectRangeBetweenEndpoints,
                              onShareImage: () =>
                                  unawaited(_openShareImagePreview()),
                              backerColor: wallpaperBackerColor,
                            )
                          : ChatInput(
                              key: const ValueKey('chat_input'),
                              onSendMessage: (content, attachments) =>
                                  _sendMessage(
                                    content,
                                    attachments: attachments,
                                  ),
                              onStopGenerating: _session.stopGenerating,
                              onAttachmentsSelected: (_) async {},
                              enabled:
                                  _session.isConfigured ||
                                  PhoneLinkManager
                                      .instance
                                      .isRemoteExecutionActive,
                              thinkingMode: _session.thinkingMode,
                              onThinkingModeChanged: _session.setThinkingMode,
                              promptPresetEnabled: _session.promptPresetEnabled,
                              onPromptPresetEnabledChanged: (enabled) {
                                if (!enabled) _inspectorTab = 0;
                                _session.setPromptPresetEnabled(enabled);
                              },
                              currentPresetId: _session.currentPresetId,
                              onPresetSelected: (presetId) {
                                if (_session
                                        .findPresetById(presetId)
                                        ?.worldInfo ==
                                    null) {
                                  _inspectorTab = 0;
                                }
                                _session.selectPreset(presetId);
                              },
                              presets: _session.presets,
                              currentPresetUnavailable:
                                  _session.isCurrentPresetUnavailable,
                              onShowModelSelector: _showModelSelector,
                              currentModelName: _session.currentModel,
                              isGenerating:
                                  _session.isGenerating ||
                                  _session.isPreparingSend,
                              backerColor: wallpaperBackerColor,
                              acceptDesktopDrop: widget.acceptDesktopDrop,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    if (widget.embedded) {
      return SafeArea(
        bottom: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: AppToastScope(child: chatBody)),
            AnimatedSize(
              duration: AppMotion.reduced(context)
                  ? Duration.zero
                  : AppSpring.smooth.approximateDuration,
              curve: AppSpring.smooth.approximateCurve,
              alignment: Alignment.centerLeft,
              child: _inspectorOpen
                  ? SizedBox(
                      width: 362,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 10, 10, 10),
                        child: AppSurface(
                          tier: AppSurfaceTier.sidebar,
                          radius: AppRadius.lg,
                          showBorder: true,
                          showShadow: true,
                          child: ChatInspectorDrawer(
                            conversation: _session.currentConversation,
                            conversationService: _conversationService,
                            roleplayActive: _session.roleplayActive,
                            activePreset: activePreset,
                            currentMemory: _session.currentMemory,
                            memoryCompressionEnabled:
                                _session.memoryCompressionEnabled,
                            memoryRevision: _session.memoryRevision,
                            inspectorTab: _inspectorTab,
                            onTabChanged: (value) =>
                                setState(() => _inspectorTab = value),
                            onClose: () =>
                                setState(() => _inspectorOpen = false),
                            onMemoryChanged: () {
                              final id = _session.currentConversation?.id;
                              if (id != null) {
                                unawaited(_session.refreshMemory(id));
                              }
                            },
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }

    return PopScope(
      canPop: !_isSelectionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isSelectionMode) {
          _exitSelectionMode();
        }
      },
      child: CupertinoPageScaffold(
        backgroundColor: AppColors.canvas(context),
        child: chatBody,
      ),
    );
  }
}
