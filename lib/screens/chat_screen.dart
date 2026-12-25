import 'package:cupertino_ui/cupertino_ui.dart';

import 'dart:io';
import 'dart:async';
import 'dart:math' as math;

import '../ai/contracts/cancellation_token.dart';
import '../ai/contracts/tool_approval.dart';
import '../ai/tools/builtin_cross_chat_recall_tool.dart';
import '../ai/tools/builtin_global_memory_tool.dart';
import '../ai/tools/builtin_memory_recall_tool.dart';
import '../controllers/chat_send_controller.dart';
import '../controllers/chat_screen_controller.dart';
import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/character_growth.dart';
import '../models/conversation_memory.dart';
import '../models/message.dart';
import '../models/attachment.dart';
import '../models/ai_platform.dart';
import '../models/conversation.dart';
import '../models/token_usage.dart';
import '../models/global_memory.dart';
import '../models/memory_note.dart';
import '../models/prompt_preset.dart';
import '../models/roleplay_memory.dart';
import '../models/user_profile.dart';
import '../models/world_info.dart';
import '../services/ai_service.dart';
import '../services/character_growth_engine.dart';
import '../services/conversation_memory_store.dart';
import '../services/conversation_service.dart';
import '../services/cross_chat_recall_service.dart';
import '../services/global_memory_service.dart';
import '../services/memory_recall.dart';
import '../services/memory_service.dart';
import '../services/phone_link/phone_link_manager.dart';
import '../services/phone_link/phone_link_models.dart';
import '../services/settings_service.dart';
import '../services/notification_service.dart';
import '../services/live_update_service.dart';
import '../services/background_execution_service.dart';
import '../services/preset_repository.dart';
import '../services/user_service.dart';
import '../services/world_info_service.dart';
import '../utils/app_theme.dart';
import '../utils/platform_utils.dart';
import '../utils/preset_sections.dart';
import '../widgets/conversation_model_picker.dart';
import '../widgets/desktop/desktop_popover.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';
import '../widgets/preset_sections_view.dart';
import '../widgets/preset_unavailable_dialog.dart';
import '../widgets/shell_approval_dialog.dart';
import '../widgets/world_info_activation_panel.dart';
import 'appearance_settings_screen.dart';
import 'settings_screen.dart';
import 'conversation_list_screen.dart';
import 'memory_viewer_screen.dart';
import 'message_search_screen.dart';

/// 主聊天界面，用户与AI进行交互的核心屏幕
///
/// 功能特性:
/// 1. 显示对话消息列表
/// 2. 处理用户输入和文件附件
/// 3. 调用AI服务获取响应
/// 4. 管理对话历史记录
/// 5. 支持流式输出显示
/// 6. 提供设置和对话管理功能
///
/// 设计模式:
/// 使用StatefulWidget管理本地状态，包括消息列表、加载状态、当前对话等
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

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

/*
 * ChatScreen的状态类，管理界面的所有状态和业务逻辑
 *
 * 状态变量:
 * 1. _messages: 当前对话的消息列表
 * 2. _isLoading: 是否正在加载AI响应
 * 3. _isConfigured: 应用是否已完成配置（API密钥等）
 * 4. _currentConversation: 当前对话对象
 * 5. _currentTitle: 当前对话标题
 *
 * 服务实例:
 * 1. _aiService: AI服务，处理与AI模型的通信
 * 2. _conversationService: 对话服务，管理对话的CRUD操作
 * 3. _settingsService: 设置服务，读取应用配置
 */
class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final List<Message> _messages = [];
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _messageKeys = {};
  final AIService _aiService = AIService();
  late final ConversationService _conversationService;
  final SettingsService _settingsService = SettingsService();
  final NotificationService _notificationService = NotificationService();
  final LiveUpdateService _liveUpdateService = LiveUpdateService();
  final BackgroundExecutionService _backgroundExecutionService =
      BackgroundExecutionService();
  BackgroundTaskLease? _activeBackgroundLease;
  final PresetRepository _presetRepository = PresetRepository.instance;
  final UserService _userService = UserService();
  final GlobalMemoryService _globalMemoryService = GlobalMemoryService();
  final CrossChatRecallService _crossChatRecallService =
      CrossChatRecallService();
  final ConversationToolApprovalMemory _toolApprovalMemory =
      ConversationToolApprovalMemory();

  bool _isLoading = false;
  bool _isConfigured = false;
  static const int _initialMessagePageSize = 50;
  static const int _olderMessagePageSize = 40;
  bool _hasMoreOlderMessages = false;
  bool _isLoadingOlderMessages = false;
  bool _thinkingMode = false;
  bool _liveUpdateEnabled = true;
  bool _promptPresetEnabled = false;
  String _currentPresetId = '';
  Conversation? _currentConversation;
  String _currentTitle = '';
  bool _autoTitleGenerated = false; // 是否已经自动生成过标题
  String _boundPlatformId = ''; // 当前会话绑定的平台 ID（空字符串表示跟随全局）
  String _boundModel = ''; // 当前会话绑定的模型名称（空字符串表示跟随平台默认）
  String _currentModel = ''; // 当前生效的模型名称（用于顶栏与消息副标题展示）
  UserProfile? _userProfile; // 全局用户信息，预加载避免每个气泡重复加载

  // 聊天背景设置
  String _backgroundImagePath = SettingsService.defaultBackgroundImagePath;
  double _backgroundImageOpacity =
      SettingsService.defaultBackgroundImageOpacity;

  Timer? _setStateTimer; // 批量setState定时器
  bool _pendingStateUpdate = false; // 是否有待处理的state更新
  Timer? _streamingNotifyTimer; // 流式单气泡局部刷新节流定时器
  Message? _pendingStreamingMessage; // 待刷新的最新流式消息快照
  String? _streamingMessageId; // 当前正在流式输出的消息ID
  final ValueNotifier<Message?> _streamingMessageNotifier =
      ValueNotifier<Message?>(null); // 仅驱动正在流式输出的单条气泡重建
  bool _autoScrollToBottom = true; // 是否贴底自动跟随（鼠标滚轮或手势上滑后立即释放）
  bool _isProgrammaticScroll = false; // 区分代码自动滚底与用户手动滚动
  int _scrollGeneration = 0; // 避免重叠滚动动画提前重置 _isProgrammaticScroll
  VoidCallback? _scrollListener; // 滚动监听器
  final ValueNotifier<bool> _showScrollToBottomNotifier = ValueNotifier<bool>(
    false,
  ); // 仅驱动回到底部悬浮胶囊显隐，避免滚动时整页 setState

  // AI生成控制相关变量
  ChatSendController? _sendController; // 当前流式发送的编排器
  CancellationToken? _activeCancellationToken; // 当前发送/工具调用的取消令牌
  String? _memoryStatus; // 当前记忆整理状态
  bool _isGenerating = false; // 是否正在生成AI回复
  int? _preparingSessionToken; // 按会话代际令牌防重入，切换会话后自动解除旧锁
  bool get _isPreparingSend =>
      _preparingSessionToken == _conversationSessionToken;
  int _memoryNoteCounter = 0; // 主动记忆便签的本地序号

  // 对话加载控制
  int _conversationSessionToken = 0; // 会话切换/新建/清空/销毁代际令牌，防止异步串台
  StreamSubscription<PhoneLinkLiveUpdateEvent>? _liveSyncSub;
  Locale? _lastAppliedLocale; // 避免桌面窗口缩放触发 didChangeDependencies 重复读配置
  bool _inspectorOpen = false; // 桌面右侧检查器抽屉开关
  int _inspectorTab = 0; // 0: 记忆档案, 1: 世界书
  ConversationMemory? _currentMemory; // 当前对话的记忆缓存（用于成长阶段与世界书门控）
  int _memoryRevision = 0; // 记忆版本号，驱动检查器内实时刷新
  String? _stageTransitionBanner; // 阶段跃迁轻量提示横幅
  bool _memoryCompressionEnabled = true; // 缓存记忆压缩开关状态
  bool _autoExpandThinking =
      SettingsService.autoExpandThinkingNotifier.value; // 是否默认展开思考过程

  @override
  void initState() {
    super.initState();
    _conversationService = widget.conversationService ?? ConversationService();
    // 添加生命周期观察者
    WidgetsBinding.instance.addObserver(this);
    _presetRepository.addListener(_onPresetsChanged);
    UserService.profileNotifier.addListener(_onUserProfileChanged);
    SettingsService.autoExpandThinkingNotifier.addListener(
      _onAutoExpandThinkingChanged,
    );
    PhoneLinkManager.instance.addListener(_onPhoneLinkChanged);
    unawaited(_initPhoneLink());

    widget.controller?.attach(
      owner: this,
      openConversation: _setCurrentConversation,
      createNewConversation: _createNewConversation,
      clearCurrentConversation: _clearToEmptyConversation,
      refreshConfiguration: () => unawaited(_checkConfiguration()),
    );

    /*
     * 根据用户距底部的实际距离维护贴底状态，避免鼠标滚轮瞬间结束
     * isScrollingNotifier 后仍被自动滚底强行拉回底部。
     */
    _scrollListener = () {
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      final distanceFromBottom = position.maxScrollExtent - position.pixels;
      if (!_isProgrammaticScroll) {
        if (distanceFromBottom > 48.0) {
          _autoScrollToBottom = false;
        } else if (distanceFromBottom <= 24.0) {
          _autoScrollToBottom = true;
        }
      }
      final shouldShow =
          _messages.isNotEmpty &&
          position.maxScrollExtent > 120.0 &&
          (_showScrollToBottomNotifier.value
              ? distanceFromBottom > 48.0
              : distanceFromBottom > 120.0);
      if (_showScrollToBottomNotifier.value != shouldShow) {
        _showScrollToBottomNotifier.value = shouldShow;
      }
      if (_hasMoreOlderMessages &&
          !_isLoadingOlderMessages &&
          !_isProgrammaticScroll &&
          position.pixels <= 160.0) {
        unawaited(_loadOlderMessages());
      }
    };
    _scrollController.addListener(_scrollListener!);

    /*
     * 初始化状态
     * 1. 检查API配置是否完成
     * 2. 加载指定会话、最近使用的对话或进入空状态
     */
    _initializeApp();
  }

  // 初始化应用：检查配置并加载当前对话
  Future<void> _initializeApp() async {
    final startupToken = _conversationSessionToken;
    await _checkConfiguration();
    if (!mounted || _conversationSessionToken != startupToken) return;

    final conversationId =
        widget.initialConversationId ??
        await _conversationService.resolveConversationForStartup();
    if (!mounted || _conversationSessionToken != startupToken) return;
    if (conversationId != null) {
      await _setCurrentConversation(conversationId);
    }
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(this);
      widget.controller?.attach(
        owner: this,
        openConversation: _setCurrentConversation,
        createNewConversation: _createNewConversation,
        clearCurrentConversation: _clearToEmptyConversation,
        refreshConfiguration: () => unawaited(_checkConfiguration()),
      );
    }
  }

  // 预设仓库（导入、删除、语言切换）更新后刷新角色胶囊和选择列表。
  void _onPresetsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  // 用户资料（头像、头像框、用户名）修改后实时同步聊天气泡头像。
  void _onUserProfileChanged() {
    final updated = UserService.profileNotifier.value;
    if (!mounted || updated == null) return;
    setState(() {
      _userProfile = updated;
    });
  }

  // 默认展开思考过程偏好修改后实时同步当前会话气泡。
  void _onAutoExpandThinkingChanged() {
    final next = SettingsService.autoExpandThinkingNotifier.value;
    if (!mounted || _autoExpandThinking == next) return;
    setState(() {
      _autoExpandThinking = next;
    });
  }

  List<PromptPreset> get _presets => _presetRepository.presets;

  void _onPhoneLinkChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _initPhoneLink() async {
    final manager = PhoneLinkManager.instance;
    await manager.initialize();
    if (!mounted) return;
    _liveSyncSub?.cancel();
    _liveSyncSub = manager.liveConversationUpdateStream.listen(
      _onLiveConversationUpdate,
    );
  }

  Future<void> _onLiveConversationUpdate(
    PhoneLinkLiveUpdateEvent event,
  ) async {
    if (!mounted) return;
    final currentId = _currentConversation?.id;
    if (currentId == null || currentId != event.conversationId) return;

    if (event.type == PhoneLinkLiveUpdateType.delete) {
      if (widget.embedded) {
        await _clearToEmptyConversation(onlyIfId: event.conversationId);
      } else if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      return;
    }

    // 若本机正在流式生成，不强行打断；否则原地热刷新当前对话内容，实现同一对话无缝续聊。
    if (_isGenerating || _isPreparingSend) return;
    await _reloadCurrentConversationInPlace(event.conversationId);
  }

  Future<void> _reloadCurrentConversationInPlace(String conversationId) async {
    final limit = math.max(_initialMessagePageSize, _messages.length + 10);
    final page = await _conversationService.getConversationPage(
      conversationId,
      limit: limit,
    );
    if (!mounted ||
        page == null ||
        _currentConversation?.id != conversationId ||
        _isGenerating ||
        _isPreparingSend) {
      return;
    }
    final conv = page.conversation;
    setState(() {
      _currentConversation = conv;
      _messages
        ..clear()
        ..addAll(conv.messages);
      _hasMoreOlderMessages = page.hasMoreOlder;
      _isLoadingOlderMessages = false;
      _messageKeys.clear();
      _currentTitle = conv.title;
      _thinkingMode = conv.thinkingMode;
      _promptPresetEnabled = conv.promptPresetEnabled;
      _currentPresetId = conv.promptPresetId;
    });
    unawaited(_refreshCurrentMemory(conv.id));
    if (_autoScrollToBottom) {
      _scrollToBottom(force: false);
    }
  }

  // 向上滑动触顶时按页懒加载更早的历史消息，并保持当前可视锚点不跳动。
  Future<void> _loadOlderMessages() async {
    final conversationId = _currentConversation?.id;
    if (conversationId == null ||
        !_hasMoreOlderMessages ||
        _isLoadingOlderMessages ||
        _messages.isEmpty) {
      return;
    }
    final sessionToken = _conversationSessionToken;
    final oldest = _messages.first;
    final previousMaxExtent = _scrollController.hasClients
        ? _scrollController.position.maxScrollExtent
        : 0.0;
    final previousPixels = _scrollController.hasClients
        ? _scrollController.position.pixels
        : 0.0;

    setState(() {
      _isLoadingOlderMessages = true;
    });

    try {
      final page = await _conversationService.getConversationPage(
        conversationId,
        limit: _olderMessagePageSize,
        beforeTimestamp: oldest.timestamp,
        beforeMessageId: oldest.id,
      );
      if (!mounted ||
          sessionToken != _conversationSessionToken ||
          _currentConversation?.id != conversationId) {
        return;
      }
      if (page == null) {
        setState(() {
          _hasMoreOlderMessages = false;
          _isLoadingOlderMessages = false;
        });
        return;
      }

      final existingIds = _messages.map((m) => m.id).toSet();
      final older = page.conversation.messages
          .where((m) => !existingIds.contains(m.id))
          .toList(growable: false);

      setState(() {
        if (older.isNotEmpty) {
          _messages.insertAll(0, older);
        }
        _hasMoreOlderMessages = page.hasMoreOlder && older.isNotEmpty;
        _isLoadingOlderMessages = false;
      });

      if (older.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_scrollController.hasClients) return;
          final delta =
              _scrollController.position.maxScrollExtent - previousMaxExtent;
          if (delta > 0) {
            _isProgrammaticScroll = true;
            try {
              _scrollController.jumpTo(
                (previousPixels + delta).clamp(
                  0.0,
                  _scrollController.position.maxScrollExtent,
                ),
              );
            } finally {
              _isProgrammaticScroll = false;
            }
          }
        });
      }
    } catch (_) {
      if (mounted && sessionToken == _conversationSessionToken) {
        setState(() {
          _isLoadingOlderMessages = false;
        });
      }
    }
  }

  // 在需要全量消息（如会话内搜索跳转）时一次性补齐尚未分页加载的更早历史消息。
  Future<void> _ensureAllMessagesLoaded() async {
    final conversationId = _currentConversation?.id;
    if (conversationId == null || !_hasMoreOlderMessages) return;
    final sessionToken = _conversationSessionToken;
    final full = await _conversationService.getConversationById(conversationId);
    if (!mounted ||
        full == null ||
        sessionToken != _conversationSessionToken ||
        _currentConversation?.id != conversationId) {
      return;
    }
    final loadedById = <String, Message>{for (final m in _messages) m.id: m};
    final merged = <Message>[
      for (final m in full.messages) loadedById[m.id] ?? m,
    ];
    final fullIds = full.messages.map((m) => m.id).toSet();
    for (final m in _messages) {
      if (!fullIds.contains(m.id)) {
        merged.add(m);
      }
    }
    setState(() {
      _messages
        ..clear()
        ..addAll(merged);
      _hasMoreOlderMessages = false;
      _isLoadingOlderMessages = false;
    });
  }

  Future<void> _sendCurrentConversationHandoff() async {
    final conv = _currentConversation;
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
      await showSwiftAlertDialog<void>(
        context: context,
        title: l10n.phoneLinkSendHandoff,
        message: l10n.phoneLinkHandoffSent,
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    } catch (e) {
      if (!mounted) return;
      await showSwiftAlertDialog<void>(
        context: context,
        title: l10n.error,
        message: e.toString(),
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    }
  }

  @override
  void dispose() {
    _conversationSessionToken++;
    _liveSyncSub?.cancel();
    PhoneLinkManager.instance.removeListener(_onPhoneLinkChanged);
    _presetRepository.removeListener(_onPresetsChanged);
    UserService.profileNotifier.removeListener(_onUserProfileChanged);
    SettingsService.autoExpandThinkingNotifier.removeListener(
      _onAutoExpandThinkingChanged,
    );
    widget.controller?.detach(this);
    // 取消所有定时器与局部刷新器
    _setStateTimer?.cancel();
    _streamingNotifyTimer?.cancel();
    _streamingMessageNotifier.dispose();
    // 释放发送控制器与移动端后台保活租约
    final lease = _activeBackgroundLease;
    _activeBackgroundLease = null;
    if (lease != null) {
      unawaited(lease.release(keepNotification: false));
    }
    final cancelToken = _activeCancellationToken;
    _activeCancellationToken = null;
    cancelToken?.cancel();
    final controller = _sendController;
    if (controller != null) {
      if (Platform.isAndroid && _liveUpdateService.isAvailable) {
        unawaited(_liveUpdateService.stopLiveUpdate());
      }
      unawaited(controller.dispose());
    }
    _sendController = null;
    unawaited(_aiService.dispose());
    // 移除滚动监听器
    if (_scrollListener != null) {
      _scrollController.removeListener(_scrollListener!);
      _scrollListener = null;
    }
    _showScrollToBottomNotifier.dispose();
    _scrollController.dispose();
    // 移除生命周期观察者
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // 监听应用前后台状态变化
    switch (state) {
      case AppLifecycleState.resumed:
        // 应用回到前台
        _notificationService.setAppForegroundState(true);
        PhoneLinkManager.instance.onAppResumed();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // 应用进入后台或隐藏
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
    // 只在首次挂载或语言变更时刷新，避免桌面缩放每一帧重复读配置。
    _loadCurrentModel();
    _loadBackgroundSettings();
    unawaited(_presetRepository.ensureLoaded());
  }

  /*
   * 检查应用配置状态
   *
   * 调用设置服务检查API密钥等必要配置是否已设置
   * 更新_isConfigured状态变量，控制界面显示和交互
   * 同时预加载用户头像，避免每个消息气泡重复加载
   */
  Future<void> _checkConfiguration() async {
    final liveUpdateEnabled = await _settingsService.getLiveUpdateEnabled();
    final memoryCompressionEnabled = await _settingsService
        .getMemoryCompressionEnabled();
    final autoExpandThinking = await _settingsService.getAutoExpandThinking();
    await _presetRepository.ensureLoaded();
    // 预加载用户头像，避免每个消息气泡重复加载
    final userProfile = await _userService.getUserProfile();
    // 加载聊天背景设置
    final backgroundImagePath = await _settingsService.getBackgroundImagePath();
    final backgroundImageOpacity = await _settingsService
        .getBackgroundImageOpacity();
    if (!mounted) return;
    setState(() {
      _liveUpdateEnabled = liveUpdateEnabled;
      _memoryCompressionEnabled = memoryCompressionEnabled;
      _autoExpandThinking = autoExpandThinking;
      _userProfile = userProfile;
      _backgroundImagePath = backgroundImagePath;
      _backgroundImageOpacity = backgroundImageOpacity;
    });

    // 解析当前会话生效的平台与模型配置，并更新 _isConfigured 与 _currentModel
    await _loadCurrentModel();
  }

  Future<void> _stopActiveGenerationForReset() async {
    final cancelToken = _activeCancellationToken;
    _activeCancellationToken = null;
    cancelToken?.cancel();

    final activeController = _sendController;
    if (activeController != null) {
      if (activeController.isActive) {
        await activeController.stop();
      } else {
        await activeController.dispose();
      }
      if (identical(_sendController, activeController)) {
        _sendController = null;
      }
    }
    if (Platform.isAndroid && _liveUpdateService.isAvailable) {
      await _liveUpdateService.stopLiveUpdate();
    }
    final lease = _activeBackgroundLease;
    _activeBackgroundLease = null;
    if (lease != null) {
      await lease.release(keepNotification: false);
    }
    _streamingNotifyTimer?.cancel();
    _streamingNotifyTimer = null;
    _pendingStreamingMessage = null;
    _streamingMessageId = null;
    if (mounted) {
      _streamingMessageNotifier.value = null;
    }
  }

  /*
   * 设置当前对话（统一的对话加载入口）
   *
   * 根据对话ID从数据库加载完整对话（包含消息），更新界面状态
   * 这是所有对话切换操作的唯一入口点
   */
  Future<void> _setCurrentConversation(
    String conversationId, {
    bool forceReload = false,
  }) async {
    // 如果已经是当前对话，且对话不为空，则跳过加载（强制刷新除外）
    if (!forceReload &&
        _currentConversation?.id == conversationId &&
        _messages.isNotEmpty) {
      return;
    }

    final loadToken = ++_conversationSessionToken;

    // 切换对话前先停止并持久化当前生成，避免加载时丢弃半成品 AI 消息
    final activeController = _sendController;
    if (activeController != null &&
        _currentConversation?.id != conversationId) {
      await _stopActiveGenerationForReset();
    }

    if (!mounted || loadToken != _conversationSessionToken) return;

    final l10n = AppLocalizations.of(context)!;
    final page = await _conversationService.getConversationPage(
      conversationId,
      limit: _initialMessagePageSize,
    );

    if (!mounted || loadToken != _conversationSessionToken || page == null) {
      return;
    }
    final fullConversation = page.conversation;

    // 清理不完整的消息：将状态为sending的AI消息标记为error
    final processedMessages = <Message>[];
    final interruptedUpdates = <Message>[];
    var removedEmptySending = false;
    for (final message in fullConversation.messages) {
      if (!message.isUser && message.status == MessageStatus.sending) {
        if (message.content.isEmpty && message.attachments.isEmpty) {
          removedEmptySending = true;
          continue;
        } else {
          final fixed = message.copyWith(
            status: MessageStatus.error,
            content: '${message.content}\n\n[${l10n.responseInterrupted}]',
          );
          processedMessages.add(fixed);
          interruptedUpdates.add(fixed);
        }
      } else {
        processedMessages.add(message);
      }
    }

    setState(() {
      _currentConversation = fullConversation;
      _messages
        ..clear()
        ..addAll(processedMessages);
      _hasMoreOlderMessages = page.hasMoreOlder;
      _isLoadingOlderMessages = false;
      _messageKeys.clear();
      _currentTitle = fullConversation.title;
      _thinkingMode = fullConversation.thinkingMode;
      _promptPresetEnabled = fullConversation.promptPresetEnabled;
      _currentPresetId = fullConversation.promptPresetId;
      _boundPlatformId = fullConversation.platformId;
      _boundModel = fullConversation.model;
      _autoTitleGenerated = false; // 重置标题生成标志
      _currentMemory = null;
      _stageTransitionBanner = null;
      _isGenerating = false;
      _isLoading = false;
      _memoryStatus = null;
    });
    unawaited(_refreshCurrentMemory(fullConversation.id));
    await _loadCurrentModel();
    if (!mounted || loadToken != _conversationSessionToken) return;

    // 保存处理后的对话，确保状态更新持久化（存在未加载旧消息时绝不整库覆盖）。
    if (removedEmptySending) {
      if (page.hasMoreOlder) {
        final complete = await _conversationService.getConversationById(
          conversationId,
        );
        if (complete != null) {
          final cleaned = complete.messages
              .where(
                (m) =>
                    m.isUser ||
                    m.status != MessageStatus.sending ||
                    m.content.isNotEmpty ||
                    m.attachments.isNotEmpty,
              )
              .map(
                (m) => (!m.isUser && m.status == MessageStatus.sending)
                    ? m.copyWith(
                        status: MessageStatus.error,
                        content: '${m.content}\n\n[${l10n.responseInterrupted}]',
                      )
                    : m,
              )
              .toList(growable: false);
          await _conversationService.updateConversation(
            complete.copyWith(messages: cleaned),
          );
        }
      } else {
        await _conversationService.updateConversation(
          fullConversation.copyWith(messages: processedMessages),
        );
      }
    } else if (interruptedUpdates.isNotEmpty) {
      for (final fixed in interruptedUpdates) {
        await _conversationService.updateMessage(fullConversation.id, fixed);
      }
    }

    await _conversationService.setCurrentConversationId(fullConversation.id);
    if (!mounted || loadToken != _conversationSessionToken) return;
    widget.onConversationChanged?.call(fullConversation.id);
    _scrollToBottom(force: true);
  }

  /*
   * 创建新的对话
   *
   * 调用对话服务创建新的对话对象
   * 重置消息列表和对话标题，更新状态
   */
  Future<void> _createNewConversation({
    bool preserveDraftModelBinding = false,
  }) async {
    final createToken = ++_conversationSessionToken;
    await _stopActiveGenerationForReset();
    if (!mounted || createToken != _conversationSessionToken) return;

    final l10n = AppLocalizations.of(context)!;
    final initialPlatformId = preserveDraftModelBinding ? _boundPlatformId : '';
    final initialModel = preserveDraftModelBinding ? _boundModel : '';
    final conversation = await _conversationService.createNewConversation(
      title: l10n.newConversation,
      platformId: initialPlatformId,
      model: initialModel,
    );
    if (!mounted || createToken != _conversationSessionToken) return;
    setState(() {
      _currentConversation = conversation;
      _messages.clear();
      _hasMoreOlderMessages = false;
      _isLoadingOlderMessages = false;
      _messageKeys.clear();
      _showScrollToBottomNotifier.value = false;
      _currentTitle = conversation.title;
      _thinkingMode = conversation.thinkingMode;
      _promptPresetEnabled = conversation.promptPresetEnabled;
      _currentPresetId = conversation.promptPresetId;
      _boundPlatformId = conversation.platformId;
      _boundModel = conversation.model;
      _autoTitleGenerated = false; // 重置标题生成标志
      _currentMemory = null;
      _stageTransitionBanner = null;
      _isGenerating = false;
      _isLoading = false;
      _memoryStatus = null;
      _memoryRevision++;
    });
    await _loadCurrentModel();
    if (!mounted || createToken != _conversationSessionToken) return;
    widget.onConversationChanged?.call(conversation.id);
  }

  /*
   * 将右侧聊天界面清空为空白待发状态（不向数据库写入新记录）。
   *
   * 用于删除当前对话前中止流式生成并重置界面，防止旧消息滞留或向已删会话回写。
   */
  Future<void> _clearToEmptyConversation({String? onlyIfId}) async {
    if (onlyIfId != null && _currentConversation?.id != onlyIfId) {
      return;
    }
    final resetToken = ++_conversationSessionToken;
    await _stopActiveGenerationForReset();
    if (!mounted || resetToken != _conversationSessionToken) return;

    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _currentConversation = null;
      _messages.clear();
      _hasMoreOlderMessages = false;
      _isLoadingOlderMessages = false;
      _messageKeys.clear();
      _showScrollToBottomNotifier.value = false;
      _currentTitle = l10n.newConversation;
      _thinkingMode = false;
      _promptPresetEnabled = false;
      _currentPresetId = '';
      _boundPlatformId = '';
      _boundModel = '';
      _autoTitleGenerated = false;
      _currentMemory = null;
      _stageTransitionBanner = null;
      _isGenerating = false;
      _isLoading = false;
      _memoryStatus = null;
      _memoryRevision++;
    });
    await _loadCurrentModel();
    if (!mounted || resetToken != _conversationSessionToken) return;
    widget.onConversationChanged?.call(null);
  }

  /*
   * 保存当前对话
   *
   * 将当前消息列表和更新时间保存到对话对象中
   * 调用对话服务更新数据库中的对话记录
   */
  Future<void> _saveCurrentConversation() async {
    final conversation = _currentConversation;
    if (conversation == null) return;
    final saveToken = _conversationSessionToken;
    final localMessages = List<Message>.from(_messages);
    final hasMoreOlder = _hasMoreOlderMessages;

    List<Message> messagesToPersist = localMessages;
    if (hasMoreOlder) {
      final full = await _conversationService.getConversationById(
        conversation.id,
      );
      if (!mounted || saveToken != _conversationSessionToken) return;
      if (full != null && full.messages.isNotEmpty) {
        final oldestLoadedTime = localMessages.isEmpty
            ? null
            : localMessages.first.timestamp;
        final loadedIds = localMessages.map((m) => m.id).toSet();
        final olderPrefix = full.messages.where((m) {
          if (loadedIds.contains(m.id)) return false;
          return oldestLoadedTime == null ||
              m.timestamp.isBefore(oldestLoadedTime) ||
              m.timestamp.isAtSameMomentAs(oldestLoadedTime);
        });
        messagesToPersist = <Message>[...olderPrefix, ...localMessages];
      }
    }
    final updatedConversation = conversation.copyWith(
      messages: messagesToPersist,
      updatedAt: DateTime.now(),
    );
    await _conversationService.updateConversation(updatedConversation);
    if (!mounted || saveToken != _conversationSessionToken) return;
    setState(() {
      _currentConversation = updatedConversation;
    });
    widget.onConversationListChanged?.call();
  }

  // 流式输出期间的局部气泡刷新（不触发整页 setState，避免每 100ms 重建顶栏/底栏液态玻璃与全部历史气泡）
  void _scheduleStreamingBubbleUpdate(Message message) {
    final index = _findMessageIndexById(message.id);
    if (index != -1) {
      _messages[index] = message;
    }
    if (_streamingMessageId != message.id) {
      _batchedSetState(() {});
      return;
    }
    _pendingStreamingMessage = message;
    if (_streamingNotifyTimer == null || !_streamingNotifyTimer!.isActive) {
      // 长回复流式期间自适应拉大单气泡刷新间隔，避免超长 Markdown 反复全量解析占满 UI 帧预算。
      final contentLen =
          message.content.length + (message.reasoningContent?.length ?? 0);
      final throttleMs = contentLen > 6000
          ? 125
          : contentLen > 2000
          ? 85
          : 50;
      _streamingNotifyTimer = Timer(Duration(milliseconds: throttleMs), () {
        _streamingNotifyTimer = null;
        final pending = _pendingStreamingMessage;
        _pendingStreamingMessage = null;
        if (!mounted || pending == null) return;
        if (_streamingMessageId == pending.id) {
          _streamingMessageNotifier.value = pending;
          if (_autoScrollToBottom) {
            _scrollToBottom(force: false);
          }
        }
      });
    }
  }

  // 结束流式输出并同步最终消息与页面状态
  void _finishStreamingUpdate(Message message, {required bool isCurrent}) {
    _streamingNotifyTimer?.cancel();
    _streamingNotifyTimer = null;
    _pendingStreamingMessage = null;
    if (!mounted) {
      _streamingMessageId = null;
      return;
    }
    final index = _findMessageIndexById(message.id);
    if (index != -1) {
      _messages[index] = message;
    }
    if (_streamingMessageId == message.id) {
      _streamingMessageId = null;
      _streamingMessageNotifier.value = null;
    }
    setState(() {
      if (isCurrent) {
        _isGenerating = false;
      }
    });
  }

  /*
   * 批量setState（流式输出期间使用）
   *
   * 使用定时器合并多个setState调用，减少UI重绘次数
   * 每100ms最多触发一次setState，提高流式输出时的流畅度
   */
  void _batchedSetState(VoidCallback fn) {
    fn(); // 先执行函数更新数据
    if (!_pendingStateUpdate) {
      _pendingStateUpdate = true;
      _setStateTimer = Timer(const Duration(milliseconds: 100), () {
        if (mounted) {
          setState(() {}); // 触发一次UI更新
        }
        _pendingStateUpdate = false;
      });
    }
  }

  /*
   * 滚动消息列表到底部
   *
   * 仅当用户当前处于贴底跟随状态（或显式 force: true）时触发，
   * 用户用鼠标滚轮或拖拽向上浏览历史时不会再强行弹回底部。
   */
  void _scrollToBottom({bool force = false}) {
    if (force) {
      _autoScrollToBottom = true;
      if (_showScrollToBottomNotifier.value) {
        _showScrollToBottomNotifier.value = false;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (!force && !_autoScrollToBottom) return;
      final target = _scrollController.position.maxScrollExtent;
      if ((target - _scrollController.position.pixels).abs() < 1.0) return;

      /*
       * 流式输出自动贴底改用单帧轻量 jumpTo，避免每 50~125ms 反复起停 260ms 动画 Ticker 引起抖动；
       * 用户主动点击回底、发送消息或切换会话（force: true）仍保留平滑过渡动画。
       */
      if ((!force && _isGenerating) || SwiftMotion.reduced(context)) {
        _scrollGeneration++;
        _isProgrammaticScroll = true;
        try {
          _scrollController.jumpTo(target);
        } finally {
          _isProgrammaticScroll = false;
        }
        return;
      }

      final generation = ++_scrollGeneration;
      _isProgrammaticScroll = true;
      _scrollController
          .animateTo(
            target,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
          )
          .whenComplete(() {
            if (_scrollGeneration == generation) {
              _isProgrammaticScroll = false;
            }
          });
    });
  }

  Future<void> _openMessageSearch() async {
    final l10n = AppLocalizations.of(context)!;
    await _ensureAllMessagesLoaded();
    if (!mounted) return;
    final snapshot = List<Message>.from(_messages);
    final String? messageId;
    if (useWideLayout(MediaQuery.sizeOf(context))) {
      messageId = await showSwiftModalWindow<String>(
        context: context,
        title: l10n.searchMessages,
        maxWidth: 640,
        maxHeight: 540,
        builder: (_) => MessageSearchScreen(
          messages: snapshot,
          embedded: true,
        ),
      );
    } else {
      messageId = await Navigator.push<String>(
        context,
        CupertinoPageRoute(
          builder: (context) => MessageSearchScreen(messages: snapshot),
        ),
      );
    }

    if (messageId != null && mounted) {
      await _scrollToMessage(messageId);
    }
  }

  /*
   * 搜索页返回后定位到目标消息。ListView 是懒构建的，先按索引估算滚动，
   * 等目标气泡进入构建范围后再用 ensureVisible 精确对齐。
   */
  Future<void> _scrollToMessage(String messageId) async {
    final index = _messages.indexWhere((message) => message.id == messageId);
    if (index == -1) return;

    final key = _messageKeys.putIfAbsent(messageId, () => GlobalKey());
    for (var attempt = 0; attempt < 12; attempt++) {
      if (!mounted) return;

      final targetContext = key.currentContext;
      if (targetContext != null && targetContext.mounted) {
        await Scrollable.ensureVisible(
          targetContext,
          alignment: 0.3,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
        return;
      }

      if (!_scrollController.hasClients) {
        await Future<void>.delayed(const Duration(milliseconds: 80));
        continue;
      }

      final position = _scrollController.position;
      if (position.maxScrollExtent <= 0) {
        await Future<void>.delayed(const Duration(milliseconds: 80));
        continue;
      }

      /*
       * Find the messages that ListView has actually built, then move toward
       * the target instead of repeatedly jumping to the same estimate.
       */
      var firstBuilt = -1;
      var lastBuilt = -1;
      for (var i = 0; i < _messages.length; i++) {
        if (_messageKeys[_messages[i].id]?.currentContext != null) {
          if (firstBuilt == -1) firstBuilt = i;
          lastBuilt = i;
        }
      }

      double target;
      if (firstBuilt != -1 && index > lastBuilt) {
        target = position.pixels + position.viewportDimension * 0.8;
      } else if (firstBuilt != -1 && index < firstBuilt) {
        target = position.pixels - position.viewportDimension * 0.8;
      } else {
        final fraction = _messages.length <= 1
            ? 0.0
            : index / (_messages.length - 1);
        target = position.maxScrollExtent * fraction;
      }

      await _scrollController.animateTo(
        target.clamp(0.0, position.maxScrollExtent),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
  }

  /*
   * 处理用户选择的附件
   *
   * 参数:
   *   attachments - 用户选择的附件列表
   * 说明:
   *   附件已由ChatInput组件管理，此处无需处理
   */
  Future<void> _handleAttachmentsSelected(List<Attachment> attachments) async {
    /*
     * 附件已由ChatInput组件管理，此处无需处理
     * 保留此方法以保持回调兼容性
     */
  }

  /*
   * 处理思考模式开关变化
   *
   * 参数:
   *   enabled - 思考模式是否启用
   * 说明:
   *   思考模式属于当前会话，切换会话时各自恢复。
   */
  void _handleThinkingModeChanged(bool enabled) {
    setState(() {
      _thinkingMode = enabled;
    });
    _saveConversationPreferences();
  }

  // 处理预设提示词模式开关变化
  void _handlePromptPresetEnabledChanged(bool enabled) {
    setState(() {
      _promptPresetEnabled = enabled;
      _stageTransitionBanner = null;
      if (!enabled) {
        _currentPresetId = '';
        _inspectorTab = 0;
      }
    });
    _saveConversationPreferences();
  }

  // 处理预设选择变化
  void _handlePresetSelected(String presetId) {
    setState(() {
      _currentPresetId = presetId;
      _promptPresetEnabled = true;
      _stageTransitionBanner = null;
      if (_findPresetById(presetId)?.worldInfo == null) {
        _inspectorTab = 0;
      }
    });
    _saveConversationPreferences();
  }

  PromptPreset? _findPresetById(String id) {
    for (final preset in _presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  Future<void> _refreshCurrentMemory(String conversationId) async {
    try {
      final memory = await _conversationService.getConversationMemory(
        conversationId,
      );
      if (!mounted || _currentConversation?.id != conversationId) return;
      setState(() {
        _currentMemory = memory;
        _memoryRevision++;
      });
    } catch (_) {
      // 读取记忆缓存失败不应阻塞聊天。
    }
  }

  String? _activeStageIdForPreset(PromptPreset? preset) {
    final config = preset?.growthConfig;
    if (config == null) return null;
    return CharacterGrowthEngine.currentStage(
      config,
      _currentMemory?.roleplay,
    ).id;
  }

  void _handleStageTransition(
    String conversationId,
    AppLocalizations l10n,
    GrowthEvaluationResult result,
  ) {
    if (!mounted ||
        _currentConversation?.id != conversationId ||
        !result.didTransition) {
      return;
    }
    final targetStage = result.transitionedTo!;
    final milestoneTitle = result.milestone?.title.trim() ?? '';
    final banner =
        milestoneTitle.isNotEmpty && !milestoneTitle.contains('→')
        ? l10n.growthStageChangedBannerWithTitle(
            milestoneTitle,
            targetStage.name,
          )
        : l10n.growthStageChangedBanner(targetStage.name);
    setState(() {
      _stageTransitionBanner = banner;
    });
    unawaited(_refreshCurrentMemory(conversationId));
  }

  Future<void> _consumePendingTransitionTurn(String conversationId) async {
    try {
      final memory = await _conversationService.getConversationMemory(
        conversationId,
      );
      final roleplay = memory?.roleplay;
      if (memory == null ||
          roleplay == null ||
          roleplay.pendingTransition == null) {
        return;
      }
      final nextRoleplay = CharacterGrowthEngine.consumeTransitionTurn(
        roleplay,
      );
      final nextMemory = memory.copyWith(roleplay: nextRoleplay);
      await _conversationService.saveConversationMemory(
        conversationId,
        nextMemory,
      );
      if (!mounted || _currentConversation?.id != conversationId) return;
      setState(() {
        _currentMemory = nextMemory;
        _memoryRevision++;
      });
    } catch (_) {
      // 消耗过渡轮次失败不影响对话。
    }
  }

  // 激活当前角色卡世界书，并按 position 拆分注入块。
  WorldInfoInjection _buildWorldInfoInjection(
    String currentContent,
    List<Message> history, {
    RoleplayMemory? roleplayMemory,
  }) {
    if (!_promptPresetEnabled || _currentPresetId.isEmpty) {
      return const WorldInfoInjection();
    }

    final preset = _findPresetById(_currentPresetId);
    final worldInfo = preset?.worldInfo;
    if (worldInfo == null) return const WorldInfoInjection();

    final growthConfig = preset?.growthConfig;
    final growthContext = growthConfig == null
        ? null
        : CharacterGrowthEngine.buildWorldInfoContext(
            growthConfig,
            roleplayMemory ?? _currentMemory?.roleplay,
          );

    final eligible = history
        .where(
          (message) =>
              message.status != MessageStatus.error &&
              message.content.trim().isNotEmpty,
        )
        .toList(growable: false);

    /*
     * 只有历史最后一条就是当前用户消息时才跳过追加；不能只在更早的消息里
     * 找到相同文本，否则连续发送相同内容会少算一条扫描消息。
     */
    final currentAlreadyInHistory =
        eligible.isNotEmpty &&
        eligible.last.isUser &&
        eligible.last.content == currentContent;

    final activation = WorldInfoService.activateWithExpansion(
      worldInfo,
      eligible.map((message) => message.content).toList(growable: false),
      currentContent: currentContent,
      currentAlreadyInHistory: currentAlreadyInHistory,
      growthContext: growthContext,
    );
    return WorldInfoService.buildInjection(activation);
  }

  // 当前会话已启用角色模式，但预设不存在或角色卡文件不可用。
  bool get _isCurrentPresetUnavailable {
    if (!_promptPresetEnabled || _currentPresetId.isEmpty) return false;
    final preset = _findPresetById(_currentPresetId);
    return preset == null || preset.isBroken;
  }

  // 发送前确认：关闭不可用的角色模式继续发送，或取消。
  Future<bool> _confirmDisableUnavailablePreset() {
    final l10n = AppLocalizations.of(context)!;
    return showPresetUnavailableDialog(context, l10n);
  }

  // 将思考模式与角色预设写回当前会话。
  void _saveConversationPreferences() {
    final conversation = _currentConversation;
    if (conversation == null) return;

    final updated = conversation.copyWith(
      thinkingMode: _thinkingMode,
      promptPresetEnabled: _promptPresetEnabled,
      promptPresetId: _currentPresetId,
    );
    _currentConversation = updated;
    unawaited(
      _conversationService.updateConversationPreferences(
        updated.id,
        thinkingMode: updated.thinkingMode,
        promptPresetEnabled: updated.promptPresetEnabled,
        promptPresetId: updated.promptPresetId,
      ),
    );
  }

  /*
   * 自动生成对话标题
   *
   * 在对话达到指定轮次后，调用AI生成更准确的标题
   */
  Future<void> _generateAutoTitle({
    String? platformId,
    String? model,
  }) async {
    final targetConversationId = _currentConversation?.id;
    if (targetConversationId == null || _autoTitleGenerated) return;
    final snapshotMessages = List<Message>.from(_messages);
    final effectivePlatformId = platformId ?? _boundPlatformId;
    final effectiveModel = model ?? _boundModel;

    // 检查是否启用自动标题生成
    final autoTitleEnabled = await _settingsService.getAutoTitleEnabled();
    if (!autoTitleEnabled || !mounted) return;

    // 获取配置的生成轮次
    final autoTitleRounds = await _settingsService.getAutoTitleRounds();
    if (!mounted) return;

    // 计算实际对话轮次（用户消息数量）
    final userMessageCount = snapshotMessages.where((msg) => msg.isUser).length;

    // 检查是否达到生成轮次
    if (userMessageCount >= autoTitleRounds) {
      try {
        final l10n = AppLocalizations.of(context)!;
        // 调用AI服务生成标题
        final newTitle = await _aiService.generateConversationTitle(
          snapshotMessages,
          platformId: effectivePlatformId,
          model: effectiveModel,
          l10n: l10n,
        );

        // 始终更新发起请求时锁定的目标会话 ID，防止切会话后串写新会话标题
        if (newTitle.isNotEmpty) {
          await _conversationService.updateConversationTitle(
            targetConversationId,
            newTitle,
          );
          if (!mounted) return;
          if (_currentConversation?.id == targetConversationId) {
            setState(() {
              _currentTitle = newTitle;
              _currentConversation = _currentConversation!.copyWith(
                title: newTitle,
              );
              _autoTitleGenerated = true; // 标记已生成
            });
          }
          widget.onConversationListChanged?.call();
        }
      } catch (e) {
        // 生成标题失败不影响对话继续
      }
    }
  }

  // 发送前补齐记忆，返回注入 system prompt 的 <memory> 块。
  Future<String> _ensureMemoryBlock({
    required String conversationId,
    required List<Message> history,
    required int historyRounds,
    required AppLocalizations l10n,
    String? platformId,
    String? model,
    bool roleplayMode = false,
    String characterName = '',
    String characterDescription = '',
    CharacterGrowthConfig? growthConfig,
  }) async {
    final store = ConversationMemoryStore(_conversationService);
    final service = MemoryService(
      store: store,
      client: AIServiceMemoryUpdateClient(
        _aiService,
        l10n,
        platformId: platformId,
        model: model,
      ),
      noteStore: store,
    );
    try {
      return await service.ensureUpToDate(
        conversationId: conversationId,
        eligibleMessages: history,
        historyRounds: historyRounds,
        roleplayMode: roleplayMode,
        characterName: characterName,
        characterDescription: characterDescription,
        growthConfig: growthConfig,
        onStatus: (stage, {current, total}) {
          _setMemoryStatus(conversationId, l10n, stage, current, total);
        },
        onStageTransition: (result) {
          _handleStageTransition(conversationId, l10n, result);
        },
      );
    } catch (_) {
      return '';
    } finally {
      if (mounted && _currentConversation?.id == conversationId) {
        setState(() {
          _memoryStatus = null;
        });
        unawaited(_refreshCurrentMemory(conversationId));
      }
    }
  }

  // 回复完成后在后台提前整理记忆，正常情况不会阻塞下一次发送。
  Future<void> _updateMemoryInBackground({
    required String conversationId,
    required List<Message> messages,
    required AppLocalizations l10n,
    String? platformId,
    String? model,
    bool roleplayMode = false,
    String characterName = '',
    String characterDescription = '',
    CharacterGrowthConfig? growthConfig,
  }) async {
    final memoryEnabled = await _settingsService.getMemoryCompressionEnabled();
    final historyEnabled = await _settingsService.getEnableHistory();
    if (!memoryEnabled || !historyEnabled) return;

    final historyRounds = await _settingsService.getHistoryContextLength();
    final store = ConversationMemoryStore(_conversationService);
    final service = MemoryService(
      store: store,
      client: AIServiceMemoryUpdateClient(
        _aiService,
        l10n,
        platformId: platformId,
        model: model,
      ),
      noteStore: store,
    );
    try {
      await service.updateInBackground(
        conversationId: conversationId,
        eligibleMessages: messages,
        historyRounds: historyRounds,
        roleplayMode: roleplayMode,
        characterName: characterName,
        characterDescription: characterDescription,
        growthConfig: growthConfig,
        onStatus: (stage, {current, total}) {
          _setMemoryStatus(conversationId, l10n, stage, current, total);
        },
        onStageTransition: (result) {
          _handleStageTransition(conversationId, l10n, result);
        },
      );
    } catch (_) {
      // 记忆整理失败不影响对话。
    } finally {
      if (mounted && _currentConversation?.id == conversationId) {
        setState(() {
          _memoryStatus = null;
        });
        unawaited(_refreshCurrentMemory(conversationId));
      }
    }
  }

  void _setMemoryStatus(
    String conversationId,
    AppLocalizations l10n,
    MemoryStatusStage stage,
    int? current,
    int? total,
  ) {
    if (!mounted || _currentConversation?.id != conversationId) return;
    setState(() {
      _memoryStatus = switch (stage) {
        MemoryStatusStage.failed => l10n.memoryCompressionFailed,
        _ when current != null && total != null && total > 1 =>
          l10n.memoryCompressingProgress(current, total),
        _ => l10n.memoryCompressing,
      };
    });
  }

  String? _lastUserMessageId() {
    for (var i = _messages.length - 1; i >= 0; i--) {
      if (_messages[i].isUser) return _messages[i].id;
    }
    return null;
  }

  // 对话模型调用 remember_note 时，立即把便签追加到当前会话。
  Future<void> _recordMemoryNote({
    required String conversationId,
    required String? sourceMessageId,
    required MemoryNoteDraft draft,
  }) async {
    final note = MemoryNote(
      id: 'note_${DateTime.now().microsecondsSinceEpoch}_${_memoryNoteCounter++}',
      conversationId: conversationId,
      kind: draft.kind,
      text: draft.text,
      quote: draft.quote,
      reason: draft.reason,
      sourceMessageId: sourceMessageId,
      createdAt: DateTime.now(),
    );
    await _conversationService.appendMemoryNote(note);
  }

  /*
   * 发送消息到AI模型并处理响应
   *
   * 参数:
   *   content - 用户输入的文本内容
   *   attachments - 附件列表（可选）
   * 流程:
   *   1. 验证输入（非空文本或附件）
   *   2. 检查应用配置状态
   *   3. 创建用户消息对象并添加到消息列表
   *   4. 如果是第一条消息，生成对话标题
   *   5. 调用AI服务的流式接口获取响应
   *   6. 实时更新AI消息内容（流式输出）
   *   7. 处理完成和错误状态
   *   8. 保存对话到本地存储
   */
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
    final preparingToken = _conversationSessionToken;
    if (_preparingSessionToken == preparingToken) return;
    if (mounted) {
      setState(() {
        _preparingSessionToken = preparingToken;
      });
    } else {
      _preparingSessionToken = preparingToken;
    }
    try {
      await _sendMessageInternal(
        content,
        attachments: attachments,
        skipUserMessage: skipUserMessage,
        targetAiMessage: targetAiMessage,
        historyOverride: historyOverride,
        initialAnswer: initialAnswer,
        initialReasoning: initialReasoning,
        initialReasoningDurationMs: initialReasoningDurationMs,
        initialTokenUsage: initialTokenUsage,
      );
    } finally {
      if (_preparingSessionToken == preparingToken) {
        if (mounted) {
          setState(() {
            _preparingSessionToken = null;
          });
        } else {
          _preparingSessionToken = null;
        }
      }
    }
  }

  Future<void> _sendMessageInternal(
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
    if (content.trim().isEmpty && attachments.isEmpty) return;

    if (!_isConfigured && !PhoneLinkManager.instance.isRemoteExecutionActive) {
      _showConfigurationDialog();
      return;
    }

    // 角色预设已被删除或角色卡文件缺失时，禁止把空预设静默发送出去。
    if (_isCurrentPresetUnavailable) {
      final disableAndSend = await _confirmDisableUnavailablePreset();
      if (!disableAndSend || !mounted) return;
      setState(() {
        _promptPresetEnabled = false;
        _currentPresetId = '';
      });
      _saveConversationPreferences();
    }

    if (_currentConversation == null) {
      await _createNewConversation(preserveDraftModelBinding: true);
    }
    if (!mounted || _currentConversation == null) return;
    final sessionToken = _conversationSessionToken;

    final previousController = _sendController;
    if (previousController != null) {
      if (previousController.isActive) {
        await previousController.stop();
      } else {
        await previousController.dispose();
      }
      if (!mounted || sessionToken != _conversationSessionToken) return;
    }

    // 获取预设提示词内容（如果预设模式启用）
    String presetSystemPrompt = '';
    if (_promptPresetEnabled && _currentPresetId.isNotEmpty) {
      final preset = _presets.firstWhere(
        (preset) => preset.id == _currentPresetId,
        orElse: () => PromptPreset(
          id: '',
          name: '',
          description: '',
          author: '',
          version: '',
          systemPrompt: '',
        ),
      );
      if (preset.id.isNotEmpty) {
        presetSystemPrompt = preset.systemPrompt;
      }
    }

    Message? userMessage;
    if (!skipUserMessage) {
      final userNow = DateTime.now();
      userMessage = Message(
        id: '${userNow.microsecondsSinceEpoch}_u',
        content: content,
        isUser: true,
        timestamp: userNow,
        attachments: attachments,
      );

      setState(() {
        _messages.add(userMessage!);
        _isLoading = true;
      });

      if (!_hasMoreOlderMessages &&
          _messages.length == 1 &&
          _currentConversation != null) {
        final newTitle = Conversation.generateTitle(content);
        final targetId = _currentConversation!.id;
        await _conversationService.updateConversationTitle(
          targetId,
          newTitle,
        );
        if (!mounted || sessionToken != _conversationSessionToken) return;
        setState(() {
          _currentTitle = newTitle;
          _currentConversation = _currentConversation!.copyWith(
            title: newTitle,
          );
        });
        widget.onConversationListChanged?.call();
      }
    } else {
      setState(() {
        _isLoading = true;
      });
    }

    _scrollToBottom(force: true);
    if (userMessage != null && _currentConversation != null) {
      await _conversationService.appendMessage(
        _currentConversation!.id,
        userMessage,
      );
      if (!mounted || sessionToken != _conversationSessionToken) return;
      widget.onConversationListChanged?.call();
    } else {
      await _saveCurrentConversation();
      if (!mounted || sessionToken != _conversationSessionToken) return;
    }

    // 启动移动端后台保活与 Android 16+ Live Update 通知
    final liveUpdateTitle = l10n.liveUpdateAIResponse;
    var useLiveUpdate = false;
    if (Platform.isAndroid && _liveUpdateEnabled) {
      await _liveUpdateService.initialize();
      if (!mounted || sessionToken != _conversationSessionToken) return;
      useLiveUpdate = _liveUpdateService.isAvailable;
    }

    final previousLease = _activeBackgroundLease;
    _activeBackgroundLease = null;
    if (previousLease != null) {
      await previousLease.release(keepNotification: false);
      if (!mounted || sessionToken != _conversationSessionToken) return;
    }

    final backgroundLease = await _backgroundExecutionService.beginTask(
      title: liveUpdateTitle,
      statusText: l10n.liveUpdateThinking,
      shortCriticalText: l10n.liveUpdateThinkingShort,
      useLiveUpdate: useLiveUpdate,
    );
    if (!mounted || sessionToken != _conversationSessionToken) {
      await backgroundLease.release(keepNotification: false);
      return;
    }
    _activeBackgroundLease = backgroundLease;

    var liveUpdateActive = false;
    if (useLiveUpdate) {
      if (backgroundLease.startedNative) {
        // Android 前台服务已直接复用 Live Update 通知通道
        liveUpdateActive = true;
      } else {
        liveUpdateActive = await _liveUpdateService.startLiveUpdate(
          title: liveUpdateTitle,
          statusText: l10n.liveUpdateThinking,
          shortCriticalText: l10n.liveUpdateThinkingShort,
        );
        if (!mounted || sessionToken != _conversationSessionToken) {
          if (liveUpdateActive) {
            await _liveUpdateService.stopLiveUpdate();
          }
          if (identical(_activeBackgroundLease, backgroundLease)) {
            _activeBackgroundLease = null;
          }
          await backgroundLease.release(keepNotification: false);
          return;
        }
      }
    }

    Future<void> releaseBackground({required bool keepNotification}) async {
      if (identical(_activeBackgroundLease, backgroundLease)) {
        _activeBackgroundLease = null;
      }
      await backgroundLease.release(keepNotification: keepNotification);
    }

    final aiNow = DateTime.now();
    final aiMessage =
        targetAiMessage ??
        Message(
          id: '${aiNow.microsecondsSinceEpoch}_a',
          content: '',
          reasoningContent: null,
          isUser: false,
          timestamp: aiNow,
          status: MessageStatus.sending,
        );

    setState(() {
      if (targetAiMessage == null) {
        _messages.add(aiMessage);
      } else {
        final index = _findMessageIndexById(aiMessage.id);
        if (index != -1) {
          _messages[index] = aiMessage;
        }
      }
      _isLoading = false;
    });
    _scrollToBottom();

    final conversationId = _currentConversation!.id;
    final titleAtSend = _currentTitle;
    final sendPlatformId = _boundPlatformId;
    final sendModel = _boundModel;
    List<Message> historySource = _messages;
    if (historyOverride == null && _hasMoreOlderMessages) {
      final full = await _conversationService.getConversationById(
        conversationId,
      );
      if (full != null && full.messages.isNotEmpty) {
        historySource = full.messages;
      }
    }
    final history =
        historyOverride ?? ChatSendController.buildHistory(historySource);

    /*
     * 发送前补齐记忆：旧消息即将滑出原文窗口时，宁可多等一会儿，也不能
     * 让模型在“没有前情”的状态下回答。
     */
    var memoryBlock = '';
    final memoryEnabled = await _settingsService.getMemoryCompressionEnabled();
    final historyEnabled = await _settingsService.getEnableHistory();
    final roleplayMode = _promptPresetEnabled && _currentPresetId.isNotEmpty;
    final roleplayPreset = roleplayMode
        ? _findPresetById(_currentPresetId)
        : null;
    final growthConfig = roleplayPreset?.growthConfig;
    final characterName = roleplayPreset?.name ?? _currentTitle;
    final characterDescription = roleplayPreset?.description ?? '';
    var historyRounds = 0;
    if (memoryEnabled && historyEnabled) {
      historyRounds = await _settingsService.getHistoryContextLength();
      memoryBlock = await _ensureMemoryBlock(
        conversationId: conversationId,
        history: history,
        historyRounds: historyRounds,
        l10n: l10n,
        platformId: sendPlatformId,
        model: sendModel,
        roleplayMode: roleplayMode,
        characterName: characterName,
        characterDescription: characterDescription,
        growthConfig: growthConfig,
      );
    }

    ConversationMemory? latestMemory = _currentMemory;
    if (growthConfig != null) {
      try {
        latestMemory = await _conversationService.getConversationMemory(
          conversationId,
        );
        if (mounted && _currentConversation?.id == conversationId) {
          _currentMemory = latestMemory;
        }
      } catch (_) {
        // 使用已有内存缓存兜底。
      }
    }

    final worldInfo = _buildWorldInfoInjection(
      content,
      history,
      roleplayMemory: latestMemory?.roleplay,
    );
    final effectivePresetPrompt = (growthConfig != null &&
            presetSystemPrompt.trim().isNotEmpty)
        ? '$presetSystemPrompt\n\n'
              '${CharacterGrowthEngine.buildStagePromptBlock(growthConfig, latestMemory?.roleplay)}'
        : presetSystemPrompt;

    final noteSourceMessageId = _lastUserMessageId();
    final eligibleHistory = history
        .where(
          (message) =>
              message.status != MessageStatus.error &&
              message.content.trim().isNotEmpty,
        )
        .toList(growable: false);
    final rawWindowSize = historyRounds * 2;
    final recentMessageIds = <String>{
      ...(eligibleHistory.length > rawWindowSize
          ? eligibleHistory
                .skip(eligibleHistory.length - rawWindowSize)
                .map((message) => message.id)
          : const <String>[]),
      ?noteSourceMessageId,
    };
    final recallEnabled =
        memoryEnabled &&
        historyEnabled &&
        eligibleHistory.length > rawWindowSize;

    MemoryRecallHandler? recallHandler;
    if (recallEnabled) {
      final recallService = MemoryRecallService(_conversationService);
      recallHandler = (query) => recallService.search(
        conversationId: conversationId,
        query: query,
        excludeMessageIds: recentMessageIds,
      );
    }

    /*
     * 跨对话全局记忆与跨对话历史检索严格仅在「普通对话」模式下启用，
     * 角色扮演模式下彻底隔离，不注入、不读写、不检索，也不提供开启开关。
     */
    final globalMemoryEnabled =
        !roleplayMode && await _settingsService.getGlobalMemoryEnabled();
    var globalMemoryBlock = '';
    var hadGlobalMemoryToolWrite = false;
    GlobalMemorySaveHandler? globalMemorySaveHandler;
    GlobalMemoryForgetHandler? globalMemoryForgetHandler;
    CrossChatRecallHandler? crossChatRecallHandler;
    if (globalMemoryEnabled) {
      try {
        globalMemoryBlock = await _globalMemoryService.buildPromptBlock();
      } catch (e) {
        debugPrint('读取全局记忆失败: $e');
      }
      globalMemorySaveHandler = ({
        required String content,
        required category,
        String? replaceId,
      }) async {
        hadGlobalMemoryToolWrite = true;
        return _globalMemoryService.saveFromTool(
          content: content,
          category: category,
          replaceId: replaceId,
          conversationId: conversationId,
        );
      };
      globalMemoryForgetHandler = ({String? id, String? query}) =>
          _globalMemoryService.forgetFromTool(id: id, query: query);
      crossChatRecallHandler = (query) => _crossChatRecallService.search(
        excludeConversationId: conversationId,
        query: query,
      );
    }

    if (!mounted || sessionToken != _conversationSessionToken) {
      return;
    }

    final shellCancellationToken = CancellationToken();
    _activeCancellationToken = shellCancellationToken;
    ChatSendController? controllerRef;
    final controller = ChatSendController(
      conversationService: _conversationService,
      conversationId: conversationId,
      initialMessage: aiMessage,
      history: history,
      initialAnswer: initialAnswer,
      initialReasoning: initialReasoning,
      initialReasoningDurationMs: initialReasoningDurationMs,
      initialTokenUsage: initialTokenUsage,
      appendInitialMessage: targetAiMessage == null,
      openStream: () {
        if (PhoneLinkManager.instance.isRemoteExecutionActive) {
          return PhoneLinkManager.instance.client.streamRemoteChat(
            message: content,
            history: history,
            conversationId: conversationId,
            thinkingMode: _thinkingMode,
            presetSystemPrompt: effectivePresetPrompt,
            worldInfoBlock: worldInfo.systemBlock,
            beforePresetWorldInfoBlock: worldInfo.beforePresetBlock,
            afterPresetWorldInfoBlock: worldInfo.afterPresetBlock,
            globalMemoryBlock: globalMemoryBlock,
            memoryBlock: memoryBlock,
            cancellationToken: shellCancellationToken,
          );
        }
        return _aiService.sendMessageStreaming(
          content,
          history,
          attachments: attachments,
          thinkingMode: _thinkingMode,
          presetSystemPrompt: effectivePresetPrompt,
          worldInfoBlock: worldInfo.systemBlock,
          beforePresetWorldInfoBlock: worldInfo.beforePresetBlock,
          afterPresetWorldInfoBlock: worldInfo.afterPresetBlock,
          atDepthWorldInfo: worldInfo.atDepth,
          globalMemoryBlock: globalMemoryBlock,
          memoryBlock: memoryBlock,
          memoryNoteSink: (memoryEnabled && historyEnabled)
              ? (draft) => _recordMemoryNote(
                  conversationId: conversationId,
                  sourceMessageId: noteSourceMessageId,
                  draft: draft,
                )
              : null,
          memoryRecallHandler: recallHandler,
          globalMemorySaveHandler: globalMemorySaveHandler,
          globalMemoryForgetHandler: globalMemoryForgetHandler,
          crossChatRecallHandler: crossChatRecallHandler,
          shellApprovalHandler: (request) => showShellApprovalDialog(
            context: context,
            request: request,
            cancellationToken: shellCancellationToken,
          ),
          mcpApprovalHandler: (request) => showMcpToolApprovalDialog(
            context: context,
            request: request,
            cancellationToken: shellCancellationToken,
          ),
          computerUseApprovalHandler: (request) =>
              showComputerUseApprovalDialog(
                context: context,
                request: request,
                cancellationToken: shellCancellationToken,
              ),
          toolApprovalMemory: _toolApprovalMemory,
          conversationId: conversationId,
          cancellationToken: shellCancellationToken,
          platformId: sendPlatformId,
          model: sendModel,
          l10n: l10n,
        );
      },
      onUpdate: (message) {
        _scheduleStreamingBubbleUpdate(message);
        if (identical(_sendController, controllerRef) && liveUpdateActive) {
          final content = message.content;
          final reasoning = message.reasoningContent ?? '';
          String tailExcerpt(String text) =>
              text.length > 400 ? text.substring(text.length - 400) : text;
          if (content.isNotEmpty) {
            unawaited(
              _liveUpdateService.updateContent(
                tailExcerpt(content),
                isThinking: false,
                fallbackText: l10n.liveUpdateThinking,
              ),
            );
          } else if (reasoning.isNotEmpty) {
            unawaited(
              _liveUpdateService.updateContent(
                tailExcerpt(reasoning),
                isThinking: true,
                shortCriticalText: l10n.liveUpdateThinkingShort,
                fallbackText: l10n.liveUpdateThinking,
              ),
            );
          }
        }
      },
      onComplete: (message) async {
        final isCurrent = identical(_sendController, controllerRef);
        _finishStreamingUpdate(message, isCurrent: isCurrent);
        var keepLiveUpdateNotification = false;
        if (identical(_sendController, controllerRef) && liveUpdateActive) {
          liveUpdateActive = false;
          keepLiveUpdateNotification = true;
          await _liveUpdateService.complete(
            title: l10n.liveUpdateCompletedTitle(liveUpdateTitle),
            content: message.content.trim().isNotEmpty
                ? message.content
                : l10n.liveUpdateCompleted,
            shortCriticalText: l10n.liveUpdateCompletedShort,
          );
        }
        await releaseBackground(keepNotification: keepLiveUpdateNotification);
        final notificationEnabled = await _settingsService
            .getNotificationEnabled();
        if (notificationEnabled) {
          await _notificationService.showAIResponseCompleted(
            message.content,
            conversationTitle: titleAtSend,
          );
        }
        if (!mounted) return;
        if (globalMemoryEnabled) {
          final turnMessages = <Message>[
            ...history,
            ?userMessage,
            message,
          ];
          unawaited(
            _globalMemoryService
                .consolidateAfterTurn(
                  conversationId: conversationId,
                  recentMessages: turnMessages,
                  client: AIServiceMemoryUpdateClient(
                    _aiService,
                    l10n,
                    platformId: sendPlatformId,
                    model: sendModel,
                  ),
                  hadToolWrite: hadGlobalMemoryToolWrite,
                )
                .catchError((Object e) {
                  debugPrint('后台全局记忆提炼与去重失败: $e');
                  return const GlobalMemoryConsolidationResult(
                    added: 0,
                    updated: 0,
                    deleted: 0,
                    totalAfter: 0,
                  );
                }),
          );
        }
        if (mounted && _currentConversation?.id == conversationId) {
          if (growthConfig != null) {
            await _consumePendingTransitionTurn(conversationId);
          }
          await _generateAutoTitle(
            platformId: sendPlatformId,
            model: sendModel,
          );
          // 若存在未加载的更早分页消息，从数据库读取完整历史再更新记忆，
          // 防止 MemoryService 指纹失配清空前 N-50 条长期记忆。
          var memoryMessages = List<Message>.from(_messages);
          if (_hasMoreOlderMessages) {
            try {
              final fullConv = await _conversationService.getConversationById(
                conversationId,
              );
              if (fullConv != null && fullConv.messages.isNotEmpty) {
                memoryMessages = fullConv.messages;
              }
            } catch (_) {}
          }
          unawaited(
            _updateMemoryInBackground(
              conversationId: conversationId,
              messages: memoryMessages,
              l10n: l10n,
              platformId: sendPlatformId,
              model: sendModel,
              roleplayMode: roleplayMode,
              characterName: characterName,
              characterDescription: characterDescription,
              growthConfig: growthConfig,
            ),
          );
        }
      },
      onError: (message) async {
        final isCurrent = identical(_sendController, controllerRef);
        _finishStreamingUpdate(message, isCurrent: isCurrent);
        if (isCurrent && liveUpdateActive) {
          liveUpdateActive = false;
          await _liveUpdateService.stopLiveUpdate();
        }
        await releaseBackground(keepNotification: false);
      },
      onStopped: (message) async {
        shellCancellationToken.cancel();
        final isCurrent = identical(_sendController, controllerRef);
        _finishStreamingUpdate(message, isCurrent: isCurrent);
        if (isCurrent && liveUpdateActive) {
          liveUpdateActive = false;
          await _liveUpdateService.stopLiveUpdate();
        }
        await releaseBackground(keepNotification: false);
      },
      errorContentBuilder: (error) =>
          '${l10n.errorPrefix}: ${error.toString().replaceAll('Exception: ', '')}',
      emptyResponseContent: '${l10n.errorPrefix}：API 未返回任何响应内容',
    );

    if (!mounted || sessionToken != _conversationSessionToken) {
      if (liveUpdateActive) {
        liveUpdateActive = false;
        await _liveUpdateService.stopLiveUpdate();
      }
      await releaseBackground(keepNotification: false);
      return;
    }

    controllerRef = controller;
    _sendController = controller;
    _streamingMessageId = aiMessage.id;
    _streamingMessageNotifier.value = aiMessage;
    setState(() {
      _isGenerating = true;
    });

    try {
      await controller.start();
    } catch (e) {
      shellCancellationToken.cancel();
      await controller.dispose();
      final isCurrent = identical(_sendController, controllerRef);
      if (isCurrent && liveUpdateActive) {
        liveUpdateActive = false;
        await _liveUpdateService.stopLiveUpdate();
      }
      await releaseBackground(keepNotification: false);
      final errorMessage = Message(
        id: aiMessage.id,
        content:
            '${l10n.errorPrefix}: ${e.toString().replaceAll('Exception: ', '')}',
        reasoningContent: null,
        isUser: false,
        timestamp: aiMessage.timestamp,
        status: MessageStatus.error,
      );
      _finishStreamingUpdate(errorMessage, isCurrent: isCurrent);
      if (mounted && sessionToken == _conversationSessionToken && isCurrent) {
        await _saveCurrentConversation();
      }
    }
  }

  // 停止AI生成
  void _stopGenerating() {
    final controller = _sendController;
    if (controller != null && controller.isActive) {
      unawaited(controller.stop());
    }
  }

  // 通过消息ID查找消息索引
  int _findMessageIndexById(String messageId) {
    for (int i = 0; i < _messages.length; i++) {
      if (_messages[i].id == messageId) return i;
    }
    return -1;
  }

  // 编辑用户消息
  Future<void> _editUserMessage(Message message) async {
    final l10n = AppLocalizations.of(context)!;
    final textController = TextEditingController(text: message.content);

    try {
      final editedContent = await showSwiftAlertDialog<String>(
        context: context,
        title: l10n.editMessageDialogTitle,
        content: SwiftDialogTextField(
          controller: textController,
          placeholder: l10n.editMessageHint,
          maxLines: 5,
          minLines: 1,
          autofocus: true,
        ),
        actions: [
          SwiftDialogAction(
            label: l10n.cancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
          SwiftDialogAction(
            label: l10n.confirmEdit,
            isDefault: true,
            onPressed: () {
              Navigator.of(context).pop(textController.text.trim());
            },
          ),
        ],
      );

      if (!mounted) return;
      if (editedContent != null &&
          editedContent.trim().isNotEmpty &&
          editedContent != message.content) {
        await _resubmitMessage(message, editedContent);
      }
    } finally {
      // 等待弹窗退场淡出动画结束后再释放控制器，避免退场帧读取已释放的 controller
      Future<void>.delayed(
        const Duration(milliseconds: 300),
        textController.dispose,
      );
    }
  }

  // 重新提交消息（编辑后或原样重新提交）
  Future<void> _resubmitMessage(Message message, String newContent) async {
    final actionToken = _conversationSessionToken;
    // 停止当前正在进行的生成并等待持久化完成，避免旧流回写覆盖截断状态
    if (_sendController != null) {
      await _stopActiveGenerationForReset();
      if (!mounted || actionToken != _conversationSessionToken) return;
    }

    final messageIndex = _findMessageIndexById(message.id);
    if (messageIndex == -1) {
      return;
    }

    // 更新用户消息内容（如果编辑过）
    if (newContent != message.content) {
      setState(() {
        _messages[messageIndex] = message.copyWith(content: newContent);
      });
    }

    // 删除该消息之后的所有消息（包括对应的AI响应）并清理过期 GlobalKey
    setState(() {
      for (var i = messageIndex + 1; i < _messages.length; i++) {
        _messageKeys.remove(_messages[i].id);
      }
      _messages.removeRange(messageIndex + 1, _messages.length);
    });

    // 重新发送消息，保留原始附件，跳过用户消息添加
    await _sendMessage(
      newContent,
      attachments: message.attachments,
      skipUserMessage: true,
    );
  }

  // 重新生成AI响应
  Future<void> _regenerateAiResponse(Message message) async {
    final l10n = AppLocalizations.of(context)!;
    final actionToken = _conversationSessionToken;

    // 确认对话框
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.regenerateResponse,
      message: l10n.regenerateConfirm,
      actions: [
        SwiftDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        SwiftDialogAction(
          label: l10n.confirm,
          isDefault: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );

    if (confirmed != true ||
        !mounted ||
        actionToken != _conversationSessionToken) {
      return;
    }

    // 停止当前正在进行的生成并等待持久化完成
    if (_sendController != null) {
      await _stopActiveGenerationForReset();
      if (!mounted || actionToken != _conversationSessionToken) return;
    }

    final messageIndex = _findMessageIndexById(message.id);
    if (messageIndex <= 0 || !_messages[messageIndex - 1].isUser) {
      return;
    }

    final userMessage = _messages[messageIndex - 1];
    final target = _messages[messageIndex];
    final variants = target.variants.isNotEmpty
        ? List<MessageVariant>.from(target.variants)
        : [
            MessageVariant(
              content: target.content,
              reasoningContent: target.reasoningContent,
              reasoningDurationMs: target.reasoningDurationMs,
              tokenUsage: target.tokenUsage,
              timestamp: target.timestamp,
              status: target.status,
              toolCalls: target.toolCalls,
            ),
          ];
    final newVariant = MessageVariant(
      content: '',
      reasoningContent: null,
      reasoningDurationMs: null,
      tokenUsage: null,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );
    final prepared = target.copyWith(
      content: '',
      reasoningContent: '',
      reasoningDurationMs: null,
      tokenUsage: null,
      timestamp: newVariant.timestamp,
      status: MessageStatus.sending,
      variants: [...variants, newVariant],
      activeVariantIndex: variants.length,
      toolCalls: const [],
    );

    // 若存在未加载旧分页，从完整数据库历史构造 historyOverride，防止截断记忆与上下文。
    List<Message> history = messageIndex <= 1
        ? <Message>[]
        : List<Message>.from(_messages.sublist(0, messageIndex - 1));
    final currentConvId = _currentConversation?.id;
    if (_hasMoreOlderMessages && currentConvId != null) {
      final full = await _conversationService.getConversationById(
        currentConvId,
      );
      if (!mounted || actionToken != _conversationSessionToken) return;
      if (full != null) {
        final fullUserIdx = full.messages.indexWhere(
          (m) => m.id == userMessage.id,
        );
        if (fullUserIdx > 0) {
          history = List<Message>.from(full.messages.sublist(0, fullUserIdx));
        }
      }
    }

    // 保留目标消息并追加新版本，删除它之后的消息并清理过期 GlobalKey。
    if (!mounted || actionToken != _conversationSessionToken) return;
    setState(() {
      for (var i = messageIndex + 1; i < _messages.length; i++) {
        _messageKeys.remove(_messages[i].id);
      }
      _messages.removeRange(messageIndex + 1, _messages.length);
      _messages[messageIndex] = prepared;
    });
    await _saveCurrentConversation();
    if (!mounted || actionToken != _conversationSessionToken) return;

    await _sendMessage(
      userMessage.content,
      attachments: userMessage.attachments,
      skipUserMessage: true,
      targetAiMessage: prepared,
      historyOverride: history,
    );
  }

  // 从当前回复末尾继续生成。
  Future<void> _continueGeneration(Message message) async {
    if (_isGenerating || message.isUser) return;
    final actionToken = _conversationSessionToken;

    final l10n = AppLocalizations.of(context)!;
    final messageIndex = _findMessageIndexById(message.id);
    if (messageIndex == -1 || messageIndex != _messages.length - 1) {
      return;
    }

    final variants = message.variants.isNotEmpty
        ? List<MessageVariant>.from(message.variants)
        : [
            MessageVariant(
              content: message.content,
              reasoningContent: message.reasoningContent,
              reasoningDurationMs: message.reasoningDurationMs,
              tokenUsage: message.tokenUsage,
              timestamp: message.timestamp,
              status: message.status,
              toolCalls: message.toolCalls,
            ),
          ];
    final activeIndex = message.variants.isEmpty
        ? 0
        : message.activeVariantIndex.clamp(0, variants.length - 1);
    final target = message.copyWith(
      variants: variants,
      activeVariantIndex: activeIndex,
    );

    setState(() {
      _messages[messageIndex] = target;
    });
    await _saveCurrentConversation();
    if (!mounted || actionToken != _conversationSessionToken) return;

    List<Message> continueHistory = List<Message>.from(
      _messages.sublist(0, messageIndex + 1),
    );
    final currentConvId = _currentConversation?.id;
    if (_hasMoreOlderMessages && currentConvId != null) {
      final full = await _conversationService.getConversationById(
        currentConvId,
      );
      if (!mounted || actionToken != _conversationSessionToken) return;
      if (full != null && full.messages.isNotEmpty) {
        final fullIdx = full.messages.indexWhere((m) => m.id == target.id);
        if (fullIdx >= 0) {
          continueHistory = List<Message>.from(
            full.messages.sublist(0, fullIdx + 1),
          );
        }
      }
    }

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

  // 切换 AI 回复版本。
  Future<void> _switchMessageVariant(Message message, int index) async {
    if (index < 0 || index >= message.variants.length) return;
    final messageIndex = _findMessageIndexById(message.id);
    if (messageIndex == -1) return;

    final variant = message.variants[index];
    final updated = message.copyWith(
      content: variant.content,
      reasoningContent: variant.reasoningContent ?? '',
      reasoningDurationMs: variant.reasoningDurationMs,
      tokenUsage: variant.tokenUsage,
      timestamp: variant.timestamp,
      status: variant.status,
      activeVariantIndex: index,
      toolCalls: variant.toolCalls,
    );

    setState(() {
      _messages[messageIndex] = updated;
    });

    final conversation = _currentConversation;
    if (conversation != null) {
      await _conversationService.updateMessage(conversation.id, updated);
    }
  }

  // 删除单条消息。
  Future<void> _deleteMessage(Message message) async {
    final l10n = AppLocalizations.of(context)!;
    final actionToken = _conversationSessionToken;
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.deleteMessage,
      message: l10n.deleteMessageConfirm,
      actions: [
        SwiftDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        SwiftDialogAction(
          label: l10n.delete,
          isDestructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (confirmed != true ||
        !mounted ||
        actionToken != _conversationSessionToken) {
      return;
    }

    if (_sendController != null) {
      await _stopActiveGenerationForReset();
      if (!mounted || actionToken != _conversationSessionToken) return;
    }
    setState(() {
      _messages.removeWhere((item) => item.id == message.id);
      _messageKeys.remove(message.id);
      _isGenerating = false;
    });
    await _saveCurrentConversation();
  }

  // 从指定消息处分叉出新会话（按 messageId 在完整历史中精确定位，兼容分页场景）。
  Future<void> _forkConversation(Message message) async {
    final conversation = _currentConversation;
    if (conversation == null || _isGenerating) return;
    final index = _findMessageIndexById(message.id);
    if (index == -1) return;

    final l10n = AppLocalizations.of(context)!;
    final fork = await _conversationService.forkConversation(
      sourceConversationId: conversation.id,
      messageIndex: index,
      messageId: message.id,
      title: '$_currentTitle · ${l10n.forkConversation}',
    );
    await _setCurrentConversation(fork.id);
  }

  /*
   * 显示配置提示对话框
   *
   * 当用户尝试发送消息但应用未配置API密钥时显示
   * 提供选项：取消或跳转到设置界面
   */
  void _showConfigurationDialog() {
    final l10n = AppLocalizations.of(context)!;
    showSwiftAlertDialog<void>(
      context: context,
      title: l10n.needConfiguration,
      message: l10n.configureAPIPrompt,
      actions: [
        SwiftDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        SwiftDialogAction(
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

  /*
   * 打开设置界面
   *
   * 使用CupertinoPageRoute导航到SettingsScreen
   * 返回后重新检查配置状态
   */
  Future<void> _openSettings() async {
    final openSettings = widget.onOpenSettings;
    if (openSettings != null) {
      openSettings();
      return;
    }
    await Navigator.push(
      context,
      CupertinoPageRoute(builder: (context) => const SettingsScreen()),
    );
    await _checkConfiguration();
    await _loadCurrentModel();
    await _loadBackgroundSettings();
  }

  /*
   * 打开对话列表界面
   *
   * 导航到ConversationListScreen并传递回调函数
   * 当用户选择对话时，接收对话ID并加载对应的对话数据
   */
  Future<void> _openConversationList() async {
    await Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => ConversationListScreen(
          service: _conversationService,
          selectedConversationId: _currentConversation?.id,
          onBeforeDeleteConversation: (deletedId) async {
            if (_currentConversation?.id == deletedId) {
              await _clearToEmptyConversation();
            }
          },
          onConversationSelected: (conversationId) {
            if (conversationId != null) {
              // 使用统一的入口加载对话
              _setCurrentConversation(conversationId);
            } else {
              _clearToEmptyConversation();
            }
          },
        ),
      ),
    );
  }

  /*
   * 清除当前对话的所有消息
   *
   * 显示确认对话框，用户确认后清空消息列表并保存对话
   */
  Future<void> _clearCurrentConversation() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.clearConversation,
      message: l10n.clearConversationConfirm,
      actions: [
        SwiftDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        SwiftDialogAction(
          label: l10n.delete,
          isDestructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    _conversationSessionToken++;
    await _stopActiveGenerationForReset();
    if (!mounted) return;
    final conversationId = _currentConversation?.id;
    setState(() {
      _messages.clear();
      _messageKeys.clear();
      _showScrollToBottomNotifier.value = false;
      _currentMemory = null;
      _stageTransitionBanner = null;
      _isGenerating = false;
      _isLoading = false;
      _memoryStatus = null;
      _memoryRevision++;
    });
    if (conversationId != null) {
      await _conversationService.deleteConversationMemory(
        conversationId,
      );
    }
    await _saveCurrentConversation();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cjkFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );
    final isWide = useWideLayout(MediaQuery.sizeOf(context));
    final activePreset = _promptPresetEnabled && _currentPresetId.isNotEmpty
        ? _findPresetById(_currentPresetId)
        : null;

    /*
     * 构建聊天界面布局
     * 包含：背景层、可透底滚入顶栏与输入胶囊背后的消息列表、以及悬浮磨砂输入区。
     */
    final chatBody = Builder(
      builder: (innerContext) {
        final isDark = SwiftColors.isDark(innerContext);
        final mediaPadding = MediaQuery.paddingOf(innerContext);
        final topInset = widget.embedded
            ? 62.0
            : (mediaPadding.top + 58.0);
        final bottomReserve = (isWide ? 136.0 : 128.0) + mediaPadding.bottom;

        return Stack(
          children: [
            // 移动端柔和冷色呼吸底纹，让悬浮毛玻璃胶囊与卡片在无自定义壁纸时也能呈现层次感
            if (!widget.embedded && _backgroundImagePath.isEmpty)
              Positioned.fill(
                child: RepaintBoundary(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? const [
                                Color(0xFF0A0B10),
                                Color(0xFF0E1017),
                                Color(0xFF08090D),
                              ]
                            : const [
                                Color(0xFFEEF1F8),
                                Color(0xFFF6F7FB),
                                Color(0xFFEBEFF7),
                              ],
                      ),
                    ),
                  ),
                ),
              ),

            /*
             * 背景层（使用 Image.opacity 避免 Opacity 触发全屏离屏 saveLayer，
             * 并按视口物理宽度限制解码尺寸，避免高分辨率壁纸占用过量显存与模糊采样开销）
             */
            if (_backgroundImagePath.isNotEmpty)
              Positioned.fill(
                child: RepaintBoundary(
                  child: Image.file(
                    File(_backgroundImagePath),
                    fit: BoxFit.cover,
                    cacheWidth:
                        (MediaQuery.sizeOf(innerContext).width *
                                MediaQuery.devicePixelRatioOf(innerContext))
                            .round()
                            .clamp(640, 2560),
                    gaplessPlayback: true,
                    opacity: AlwaysStoppedAnimation<double>(
                      _backgroundImageOpacity,
                    ),
                  ),
                ),
              ),

            /*
             * 消息列表层（铺满全高，自然滚入顶栏与悬浮输入胶囊背后呈现毛玻璃模糊；
             * RepaintBoundary 将滚动与流式重绘与外层悬浮液态玻璃隔离）
             */
            Positioned.fill(
              child: RepaintBoundary(
                child: _messages.isEmpty
                    ? Padding(
                        padding: EdgeInsets.only(
                          top: topInset,
                          bottom: bottomReserve,
                        ),
                        child: _buildEmptyState(),
                      )
                    : ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.fromLTRB(
                        isWide ? 24 : 16,
                        topInset + 14 + (!_isConfigured ? 44 : 0),
                        isWide ? 24 : 16,
                        bottomReserve,
                      ),
                      itemCount:
                          (_hasMoreOlderMessages ? 1 : 0) +
                          _messages.length +
                          (_isLoading ? 1 : 0),
                      physics: const AlwaysScrollableScrollPhysics(),
                      addAutomaticKeepAlives: true,
                      addRepaintBoundaries: true,
                      scrollCacheExtent: ScrollCacheExtent.pixels(500),
                      itemBuilder: (context, index) {
                        final leadingOffset = _hasMoreOlderMessages ? 1 : 0;
                        if (_hasMoreOlderMessages && index == 0) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: _isLoadingOlderMessages
                                  ? const SwiftLoadingIndicator(size: 16)
                                  : const SizedBox(height: 16),
                            ),
                          );
                        }
                        final messageIndex = index - leadingOffset;
                        if (messageIndex == _messages.length && _isLoading) {
                          return const TypingIndicator();
                        }
                        final message = _messages[messageIndex];
                        final bubbleKey = _messageKeys.putIfAbsent(
                          message.id,
                          () => GlobalKey(),
                        );
                        final activeStageId =
                            _activeStageIdForPreset(activePreset);
                        final continueCallback =
                            messageIndex == _messages.length - 1 &&
                                    !message.isUser &&
                                    !_isGenerating
                                ? _continueGeneration
                                : null;

                        Widget buildBubble(Message currentMessage) =>
                            MessageBubble(
                              key: bubbleKey,
                              message: currentMessage,
                              userProfile: _userProfile,
                              activePreset: activePreset,
                              activeStageId: activeStageId,
                              assistantName: _currentModel,
                              autoExpandThinking: _autoExpandThinking,
                              onEdit: _editUserMessage,
                              onRegenerate: _regenerateAiResponse,
                              onResubmit: (msg) =>
                                  _resubmitMessage(msg, msg.content),
                              onVariantChanged: _switchMessageVariant,
                              onDelete: _deleteMessage,
                              onContinue: continueCallback,
                              onFork: _forkConversation,
                              onTakeControl:
                                  (currentMessage.id == _streamingMessageId &&
                                          _isGenerating)
                                      ? _stopGenerating
                                      : null,
                            );

                        if (message.id == _streamingMessageId) {
                          return ValueListenableBuilder<Message?>(
                            valueListenable: _streamingMessageNotifier,
                            builder: (context, streamingMessage, _) {
                              final resolved =
                                  streamingMessage != null &&
                                          streamingMessage.id == message.id
                                      ? streamingMessage
                                      : message;
                              return buildBubble(resolved);
                            },
                          );
                        }
                        return buildBubble(message);
                      },
                    ),
              ),
            ),

            /*
             * 顶部极薄边缘渐隐（仅覆盖顶边 22px，既防止文字在顶边硬切，
             * 又保留完整色彩进入悬浮液态玻璃胶囊发生清晰折射）
             */
            if (_backgroundImagePath.isEmpty)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: (widget.embedded ? 22.0 : mediaPadding.top + 18.0),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? [
                                const Color(0xFF0C0E14).withValues(alpha: 0.82),
                                const Color(0xFF0C0E14).withValues(alpha: 0.0),
                              ]
                            : [
                                const Color(0xFFF2F4FA).withValues(alpha: 0.82),
                                const Color(0xFFF2F4FA).withValues(alpha: 0.0),
                              ],
                      ),
                    ),
                  ),
                ),
              ),

            // 悬浮 Liquid Glass 顶栏胶囊（桌面与移动端统一悬浮，消息可从胶囊间与背后滚过）
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: widget.embedded
                  ? _buildDesktopTopBar(innerContext)
                  : _buildMobileFloatingTopBar(innerContext),
            ),

            // 未配置 API 悬浮液态玻璃胶囊提示条
            if (!_isConfigured)
              Positioned(
                top: topInset + 6,
                left: isWide ? 20 : 12,
                right: isWide ? 20 : 12,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTokens.chatMaxWidth,
                    ),
                    child: SwiftMaterialSurface(
                      tier: SwiftMaterialTier.elevated,
                      radius: SwiftRadius.pill,
                      showBorder: true,
                      showShadow: true,
                      padding: const EdgeInsets.fromLTRB(14, 7, 8, 7),
                      child: Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: CupertinoColors.systemOrange
                                  .withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              CupertinoIcons.exclamationmark_triangle_fill,
                              size: 14,
                              color: CupertinoColors.systemOrange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.pleaseConfigureAPI,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                fontFamilyFallback: cjkFallback,
                                color: SwiftColors.label(innerContext),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SwiftButton(
                            label: l10n.settingsButton,
                            compact: true,
                            radius: SwiftRadius.pill,
                            style: SwiftButtonStyle.filled,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            onPressed: _openSettings,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // 底部悬浮区（阶段提示、记忆状态与磨砂输入胶囊，直接浮于消息列表上方）
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_stageTransitionBanner != null)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        isWide ? 20 : 12,
                        0,
                        isWide ? 20 : 12,
                        6,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppTokens.chatMaxWidth,
                          ),
                          child: SwiftMaterialSurface(
                            tier: SwiftMaterialTier.elevated,
                            radius: SwiftRadius.pill,
                            showBorder: true,
                            showShadow: true,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  CupertinoIcons.flag_fill,
                                  size: 14,
                                  color: SwiftColors.accent(innerContext),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      setState(() {
                                        _stageTransitionBanner = null;
                                        if (isWide) {
                                          _inspectorTab = 0;
                                          _inspectorOpen = true;
                                        }
                                      });
                                      if (!isWide) {
                                        _openMemoryViewer();
                                      }
                                    },
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _stageTransitionBanner!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: SwiftColors.accent(
                                                innerContext,
                                              ),
                                              fontFamilyFallback: cjkFallback,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          CupertinoIcons.chevron_right,
                                          size: 13,
                                          color: SwiftColors.accent(
                                            innerContext,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                SwiftButton(
                                  icon: CupertinoIcons.xmark,
                                  iconSize: 12.5,
                                  compact: true,
                                  padding: const EdgeInsets.all(3),
                                  tintColor: SwiftColors.labelSecondary(
                                    innerContext,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _stageTransitionBanner = null;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_memoryStatus != null)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        isWide ? 20 : 12,
                        0,
                        isWide ? 20 : 12,
                        6,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppTokens.chatMaxWidth,
                          ),
                          child: SwiftMaterialSurface(
                            tier: SwiftMaterialTier.elevated,
                            radius: SwiftRadius.pill,
                            showBorder: true,
                            showShadow: true,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            child: Row(
                              children: [
                                const SwiftLoadingIndicator(size: 14, strokeWidth: 2),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _memoryStatus!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: SwiftColors.labelSecondary(
                                        innerContext,
                                      ),
                                      fontFamilyFallback: cjkFallback,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ValueListenableBuilder<bool>(
                    valueListenable: _showScrollToBottomNotifier,
                    builder: (context, visible, child) {
                      final show = visible && _messages.isNotEmpty;
                      final reduced = SwiftMotion.reduced(context);
                      return IgnorePointer(
                        ignoring: !show,
                        child: AnimatedSlide(
                          offset: show ? Offset.zero : const Offset(0, 0.35),
                          duration: reduced
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: AnimatedOpacity(
                            opacity: show ? 1.0 : 0.0,
                            duration: reduced
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SwiftMaterialSurface(
                        tier: SwiftMaterialTier.elevated,
                        radius: SwiftRadius.pill,
                        showBorder: true,
                        showShadow: true,
                        child: SizedBox(
                          width: 36,
                          height: 36,
                          child: Center(
                            child: SwiftButton(
                              key: const ValueKey('chat_scroll_to_bottom_btn'),
                              icon: CupertinoIcons.arrow_down,
                              iconSize: 16,
                              compact: true,
                              radius: SwiftRadius.pill,
                              enableHaptic: true,
                              semanticLabel: l10n.scrollToBottom,
                              tintColor: SwiftColors.label(innerContext),
                              onPressed: () => _scrollToBottom(force: true),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ChatInput(
                    onSendMessage: (content, attachments) =>
                        _sendMessage(content, attachments: attachments),
                    onStopGenerating: _stopGenerating,
                    onAttachmentsSelected: _handleAttachmentsSelected,
                    enabled:
                        _isConfigured ||
                        PhoneLinkManager.instance.isRemoteExecutionActive,
                    thinkingMode: _thinkingMode,
                    onThinkingModeChanged: _handleThinkingModeChanged,
                    promptPresetEnabled: _promptPresetEnabled,
                    onPromptPresetEnabledChanged:
                        _handlePromptPresetEnabledChanged,
                    currentPresetId: _currentPresetId,
                    onPresetSelected: _handlePresetSelected,
                    presets: _presets,
                    currentPresetUnavailable: _isCurrentPresetUnavailable,
                    onShowModelSelector: _showModelSelector,
                    currentModelName: _currentModel,
                    isGenerating: _isGenerating || _isPreparingSend,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );

    if (widget.embedded) {
      return SafeArea(
        bottom: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: SwiftToastScope(child: chatBody)),
            AnimatedSize(
              duration: SwiftMotion.reduced(context)
                  ? Duration.zero
                  : SwiftSpring.smooth.approximateDuration,
              curve: SwiftSpring.smooth.approximateCurve,
              alignment: Alignment.centerLeft,
              child: _inspectorOpen
                  ? SizedBox(
                      width: 362,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 10, 10, 10),
                        child: SwiftMaterialSurface(
                          tier: SwiftMaterialTier.sidebar,
                          radius: SwiftRadius.lg,
                          showBorder: true,
                          showShadow: true,
                          child: _buildInspectorDrawer(
                            context,
                            l10n,
                            activePreset,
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

    return CupertinoPageScaffold(
      backgroundColor: SwiftColors.canvas(context),
      child: chatBody,
    );
  }

  Widget _buildMobileFloatingTopBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canPop = Navigator.of(context).canPop();
    final topPadding = MediaQuery.paddingOf(context).top;
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    final leadingPill = SwiftMaterialSurface(
      tier: SwiftMaterialTier.elevated,
      radius: SwiftRadius.pill,
      showBorder: true,
      showShadow: true,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: canPop
              ? const SwiftBackButton()
              : SwiftButton(
                  icon: CupertinoIcons.chat_bubble_2,
                  iconSize: 19,
                  compact: true,
                  tintColor: SwiftColors.accent(context),
                  onPressed: _openConversationList,
                ),
        ),
      ),
    );

    final middlePill = SwiftMaterialSurface(
      tier: SwiftMaterialTier.elevated,
      radius: SwiftRadius.pill,
      showBorder: true,
      showShadow: true,
      child: SwiftPressable(
        onPressed: () => _showModelSelector(),
        radius: SwiftRadius.pill,
        pressedScale: 0.96,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _currentTitle.isEmpty ? l10n.aiAssistant : _currentTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.2,
                fontFamilyFallback: fontFallback,
                color: SwiftColors.label(context),
              ),
            ),
            if (_currentModel.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _currentModel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: SwiftColors.labelSecondary(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    CupertinoIcons.chevron_down,
                    size: 9.5,
                    color: SwiftColors.labelTertiary(context),
                  ),
                ],
              ),
          ],
        ),
      ),
    );

    final trailingPill = SwiftMaterialSurface(
      tier: SwiftMaterialTier.elevated,
      radius: SwiftRadius.pill,
      showBorder: true,
      showShadow: true,
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      child: SizedBox(
        height: 36,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwiftButton(
              icon: CupertinoIcons.search,
              iconSize: 16.5,
              compact: true,
              padding: const EdgeInsets.all(5.5),
              tintColor: _messages.isEmpty
                  ? SwiftColors.labelTertiary(context)
                  : SwiftColors.label(context),
              onPressed: _messages.isEmpty ? null : _openMessageSearch,
            ),
            if (_currentConversation != null)
              SwiftButton(
                icon: CupertinoIcons.square_stack_3d_up,
                iconSize: 16.5,
                compact: true,
                padding: const EdgeInsets.all(5.5),
                tintColor: SwiftColors.label(context),
                onPressed: _openMemoryViewer,
              ),
            SwiftButton(
              icon: CupertinoIcons.ellipsis,
              iconSize: 16.5,
              compact: true,
              padding: const EdgeInsets.all(5.5),
              tintColor: SwiftColors.label(context),
              onPressed: () => _showMoreOptions(),
            ),
          ],
        ),
      ),
    );

    return SwiftGlassLayer(
      tier: SwiftMaterialTier.elevated,
      showShadow: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, topPadding + 6, 12, 6),
        child: SizedBox(
          height: 44,
          child: NavigationToolbar(
            centerMiddle: true,
            middleSpacing: 6,
            leading: leadingPill,
            middle: middlePill,
            trailing: trailingPill,
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTopBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    return SwiftGlassLayer(
      tier: SwiftMaterialTier.elevated,
      showShadow: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 14, 6),
        child: Row(
        children: [
          if (widget.leadingDesktopWidget != null) ...[
            SwiftMaterialSurface(
              tier: SwiftMaterialTier.elevated,
              radius: SwiftRadius.pill,
              showBorder: true,
              showShadow: true,
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
              child: widget.leadingDesktopWidget!,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: SwiftMaterialSurface(
                tier: SwiftMaterialTier.elevated,
                radius: SwiftRadius.pill,
                showBorder: true,
                showShadow: true,
                child: Builder(
                  builder: (anchorContext) => SwiftPressable(
                    onPressed: () =>
                        _showModelSelector(anchorContext: anchorContext),
                    radius: SwiftRadius.pill,
                    pressedScale: 0.98,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            _currentTitle.isEmpty
                                ? l10n.aiAssistant
                                : _currentTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamilyFallback: fontFallback,
                              color: SwiftColors.label(context),
                            ),
                          ),
                        ),
                        if (_currentModel.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 7),
                            child: Text(
                              '·',
                              style: TextStyle(
                                fontSize: 14,
                                color: SwiftColors.labelTertiary(context),
                              ),
                            ),
                          ),
                          Flexible(
                            child: Text(
                              _currentModel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: SwiftColors.labelSecondary(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            CupertinoIcons.chevron_down,
                            size: 11,
                            color: SwiftColors.labelTertiary(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SwiftMaterialSurface(
            tier: SwiftMaterialTier.elevated,
            radius: SwiftRadius.pill,
            showBorder: true,
            showShadow: true,
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwiftButton(
                  icon: CupertinoIcons.search,
                  iconSize: 16,
                  compact: true,
                  tintColor: _messages.isEmpty
                      ? SwiftColors.labelTertiary(context)
                      : SwiftColors.label(context),
                  onPressed: _messages.isEmpty ? null : _openMessageSearch,
                ),
                const SizedBox(width: 2),
                SwiftButton(
                  icon: CupertinoIcons.sidebar_right,
                  iconSize: 16,
                  compact: true,
                  radius: SwiftRadius.pill,
                  style: _inspectorOpen
                      ? SwiftButtonStyle.tinted
                      : SwiftButtonStyle.plain,
                  tintColor: _inspectorOpen
                      ? SwiftColors.accent(context)
                      : SwiftColors.label(context),
                  onPressed: () =>
                      setState(() => _inspectorOpen = !_inspectorOpen),
                ),
                const SizedBox(width: 2),
                Builder(
                  builder: (anchorContext) => SwiftButton(
                    icon: CupertinoIcons.ellipsis,
                    iconSize: 17,
                    compact: true,
                    tintColor: SwiftColors.label(context),
                    onPressed: () =>
                        _showMoreOptions(anchorContext: anchorContext),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildInspectorDrawer(
    BuildContext context,
    AppLocalizations l10n,
    PromptPreset? activePreset,
  ) {
    final roleplayActive =
        _promptPresetEnabled && _currentPresetId.isNotEmpty;
    final worldInfo = roleplayActive ? activePreset?.worldInfo : null;
    final hasWorldInfo = worldInfo != null;
    final effectiveTab = hasWorldInfo ? _inspectorTab : 0;

    return SwiftGlassScope(
      child: ColoredBox(
        color: CupertinoColors.transparent,
        child: Column(
          children: [
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: SwiftColors.hairline(context),
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  if (hasWorldInfo)
                    Expanded(
                      child: SwiftSegmentedControl<int>(
                        selected: effectiveTab,
                        height: 32,
                        radius: SwiftRadius.pill,
                        items: [
                          SwiftSegmentItem(
                            value: 0,
                            label: l10n.memoryViewerTitle,
                          ),
                          SwiftSegmentItem(
                            value: 1,
                            label: l10n.worldInfo,
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _inspectorTab = value),
                      ),
                    )
                  else
                    Expanded(
                      child: Text(
                        roleplayActive
                            ? l10n.memoryViewerRoleplayTitle
                            : l10n.memoryViewerTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SwiftTypography.headline(context).copyWith(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  SwiftButton(
                    icon: CupertinoIcons.xmark,
                    iconSize: 13.5,
                    compact: true,
                    style: SwiftButtonStyle.glass,
                    radius: SwiftRadius.pill,
                    tintColor: SwiftColors.labelSecondary(context),
                    onPressed: () => setState(() => _inspectorOpen = false),
                  ),
                ],
              ),
            ),
            Expanded(
              child: (effectiveTab == 0 || worldInfo == null)
                  ? (_currentConversation == null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              l10n.memoryViewerEmptyTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTokens.labelSecondary(context),
                              ),
                            ),
                          ),
                        )
                      : MemoryViewerScreen(
                          key: ValueKey(_currentConversation!.id),
                          conversationId: _currentConversation!.id,
                          conversationService: _conversationService,
                          roleplayMode: roleplayActive,
                          preset: activePreset,
                          embedded: true,
                          memoryCompressionEnabled: _memoryCompressionEnabled,
                          revision: _memoryRevision,
                          onMemoryChanged: () {
                            final id = _currentConversation?.id;
                            if (id != null) {
                              unawaited(_refreshCurrentMemory(id));
                            }
                          },
                        ))
                  : _buildInspectorWorldInfoList(
                      context: context,
                      l10n: l10n,
                      worldInfo: worldInfo,
                      growthConfig: activePreset?.growthConfig,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInspectorWorldInfoList({
    required BuildContext context,
    required AppLocalizations l10n,
    required WorldInfo worldInfo,
    CharacterGrowthConfig? growthConfig,
  }) {
    final growthContext = growthConfig == null
        ? null
        : CharacterGrowthEngine.buildWorldInfoContext(
            growthConfig,
            _currentMemory?.roleplay,
          );
    final unlockedEntries = <WorldInfoEntry>[];
    final lockedVisibleEntries =
        <({WorldInfoEntry entry, WorldInfoSkipReason reason})>[];
    var hiddenLockedCount = 0;

    for (final entry in worldInfo.entries) {
      final lockReason = WorldInfoService.checkUnlock(entry, growthContext);
      if (lockReason == null) {
        unlockedEntries.add(entry);
      } else if (entry.unlock?.hiddenUntilUnlocked == true) {
        hiddenLockedCount++;
      } else {
        lockedVisibleEntries.add((entry: entry, reason: lockReason));
      }
    }

    final hasGatedEntries = worldInfo.entries.any(
      (entry) => entry.unlock?.hasConditions == true,
    );

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        if (worldInfo.background.trim().isNotEmpty) ...[
          Text(
            l10n.worldInfoBackground,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTokens.labelSecondary(context),
            ),
          ),
          const SizedBox(height: 6),
          PresetSectionsView(
            sections: [PresetSection(text: worldInfo.background)],
            showLabels: false,
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.presetDetailWorldInfoStats(
                  worldInfo.entries.length,
                  worldInfo.scanDepth,
                  worldInfo.budgetTokens,
                ),
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppTokens.labelTertiary(context),
                ),
              ),
            ),
            if (hasGatedEntries)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTokens.accentSoft(context),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n.growthUnlockedProgress(
                    unlockedEntries.length,
                    worldInfo.entries.length,
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.accent(context),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        for (final entry in unlockedEntries) ...[
          WorldInfoEntryPreviewCard(entry: entry, compact: true),
          const SizedBox(height: 8),
        ],
        for (final locked in lockedVisibleEntries) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppTokens.fillSoft(context),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              border: Border.all(
                color: AppTokens.separator(context),
                width: 0.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.lock_fill,
                  size: 13,
                  color: AppTokens.labelTertiary(context),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    locked.entry.title.trim().isEmpty
                        ? locked.entry.id
                        : locked.entry.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTokens.labelSecondary(context),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  worldInfoSkipReasonLabel(locked.reason, l10n),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTokens.labelTertiary(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (hiddenLockedCount > 0)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTokens.fillSoft(context),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.lock_fill,
                  size: 13,
                  color: AppTokens.labelTertiary(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.growthHiddenLoreCount(hiddenLockedCount),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTokens.labelSecondary(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /*
   * 构建空状态界面
   *
   * 当消息列表为空时显示，包含图标和提示文本
   */
  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    final cjkFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );
    final activePreset = _promptPresetEnabled && _currentPresetId.isNotEmpty
        ? _findPresetById(_currentPresetId)
        : null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              activePreset != null
                  ? CupertinoIcons.person_crop_circle
                  : CupertinoIcons.chat_bubble_2,
              size: 46,
              color: AppTokens.labelTertiary(context),
            ),
            const SizedBox(height: 14),
            Text(
              activePreset != null ? activePreset.name : l10n.startChatting,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                fontFamilyFallback: cjkFallback,
                color: AppTokens.labelSecondary(context),
              ),
            ),
            if (activePreset != null &&
                activePreset.description.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Text(
                  activePreset.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontFamilyFallback: cjkFallback,
                    color: AppTokens.labelTertiary(context),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openBackgroundAppearance() async {
    final callback = widget.onOpenBackgroundAppearance;
    if (callback != null) {
      callback();
      return;
    }
    await Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute(
        builder: (_) => const AppearanceSettingsScreen(),
      ),
    );
    await _loadBackgroundSettings();
  }

  // 解析当前会话生效的平台与模型配置（优先会话绑定，缺省或已删除时回退全局默认）。
  Future<void> _loadCurrentModel() async {
    final loadToken = _conversationSessionToken;
    final config = await _settingsService.resolvePlatformConfig(
      platformId: _boundPlatformId,
      model: _boundModel,
    );
    final configured =
        config.isConfigured || SettingsService.isPlatformUsable(config.platform);
    if (!mounted || loadToken != _conversationSessionToken) return;
    setState(() {
      _currentModel = config.model;
      _isConfigured = configured;
    });
  }

  // 加载聊天背景设置
  Future<void> _loadBackgroundSettings() async {
    final backgroundImagePath = await _settingsService.getBackgroundImagePath();
    final backgroundImageOpacity = await _settingsService
        .getBackgroundImageOpacity();
    if (mounted) {
      setState(() {
        _backgroundImagePath = backgroundImagePath;
        _backgroundImageOpacity = backgroundImageOpacity;
      });
    }
  }

  bool _isPlatformSelectable(AIPlatform platform) {
    if (platform.availableModels.isEmpty && platform.defaultModel.isEmpty) {
      return false;
    }
    return SettingsService.isPlatformUsable(platform);
  }

  // 显示会话级模型选择器（支持跨已配置平台切换，只绑定当前会话，不修改全局默认）
  Future<void> _showModelSelector({BuildContext? anchorContext}) async {
    final globalDefaultConfig = await _settingsService
        .getActivePlatformConfig();
    final effectiveConfig = await _settingsService.resolvePlatformConfig(
      platformId: _boundPlatformId,
      model: _boundModel,
    );
    final allPlatforms = await _settingsService.getPlatforms();

    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;

    final selectable = <AIPlatform>[];
    final seenIds = <String>{};

    void addIfEligible(AIPlatform? platform, {bool force = false}) {
      if (platform == null || seenIds.contains(platform.id)) return;
      final hasModels =
          platform.availableModels.isNotEmpty ||
          platform.defaultModel.isNotEmpty ||
          (platform.id == effectiveConfig.platform.id &&
              effectiveConfig.model.isNotEmpty);
      if (!hasModels) return;
      if (force || _isPlatformSelectable(platform)) {
        seenIds.add(platform.id);
        selectable.add(platform);
      }
    }

    // 排序：当前会话正在使用的平台优先，其次全局默认平台，其余按配置列表顺序排列。
    addIfEligible(effectiveConfig.platform, force: true);
    addIfEligible(globalDefaultConfig.platform);
    for (final platform in allPlatforms) {
      addIfEligible(platform);
    }

    if (selectable.isEmpty) {
      await showSwiftAlertDialog<void>(
        context: context,
        title: l10n.noModelsAvailable,
        message: l10n.configureAPIPrompt,
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      return;
    }

    final hasExplicitBinding =
        _boundPlatformId.isNotEmpty || _boundModel.isNotEmpty;
    final selection = await showConversationModelPicker(
      context: context,
      // ignore: use_build_context_synchronously
      anchorContext: anchorContext?.mounted == true ? anchorContext : null,
      platforms: selectable,
      effectiveConfig: effectiveConfig,
      globalDefaultConfig: globalDefaultConfig,
      hasExplicitBinding: hasExplicitBinding,
    );
    if (selection == null || !mounted) return;

    if (selection.followGlobal) {
      await _applyConversationModelBinding(platformId: '', model: '');
    } else {
      await _applyConversationModelBinding(
        platformId: selection.platformId,
        model: selection.model,
      );
    }
  }

  // 将模型与平台绑定写入当前会话，不改动全局默认设置。
  Future<void> _applyConversationModelBinding({
    required String platformId,
    required String model,
  }) async {
    final normalizedPlatformId = platformId.trim();
    final normalizedModel = model.trim();
    setState(() {
      _boundPlatformId = normalizedPlatformId;
      _boundModel = normalizedModel;
    });

    final conversation = _currentConversation;
    if (conversation != null) {
      final updated = conversation.copyWith(
        platformId: normalizedPlatformId,
        model: normalizedModel,
      );
      _currentConversation = updated;
      await _conversationService.updateConversationModel(
        updated.id,
        platformId: normalizedPlatformId,
        model: normalizedModel,
      );
    }

    await _loadCurrentModel();
  }

  // 显示更多选项菜单（宽屏使用右上就地 Popover，移动端使用 ActionSheet）
  void _showMoreOptions({BuildContext? anchorContext}) {
    final l10n = AppLocalizations.of(context)!;

    if (anchorContext != null &&
        anchorContext.mounted &&
        useWideLayout(MediaQuery.sizeOf(context))) {
      final hasWorldInfo =
          _promptPresetEnabled &&
          _currentPresetId.isNotEmpty &&
          _findPresetById(_currentPresetId)?.worldInfo != null;
      showDesktopPopoverMenu(
        anchorContext: anchorContext,
        alignRight: true,
        width: 240,
        items: [
          DesktopPopoverItem(
            label: hasWorldInfo ? l10n.inspectorMemoryAndLore : l10n.viewMemory,
            icon: CupertinoIcons.sidebar_right,
            selected: _inspectorOpen,
            onTap: () => setState(() => _inspectorOpen = !_inspectorOpen),
          ),
          DesktopPopoverItem(
            label: l10n.chatBackground,
            icon: CupertinoIcons.photo,
            onTap: _openBackgroundAppearance,
          ),
          DesktopPopoverItem(
            label: l10n.exportConversation,
            icon: CupertinoIcons.arrow_down_doc,
            onTap: _showExportFormatDialog,
          ),
          if (_currentConversation != null &&
              PhoneLinkManager.instance.canSendHandoff)
            DesktopPopoverItem(
              label: l10n.phoneLinkSendHandoff,
              icon: CupertinoIcons.device_phone_portrait,
              onTap: _sendCurrentConversationHandoff,
            ),
          DesktopPopoverItem(
            label: l10n.settings,
            icon: CupertinoIcons.settings,
            onTap: _openSettings,
          ),
          DesktopPopoverItem(
            label: l10n.clearConversation,
            icon: CupertinoIcons.clear,
            isDestructive: true,
            isDividerBefore: true,
            onTap: _clearCurrentConversation,
          ),
        ],
      );
      return;
    }

    final primaryColor = SwiftColors.accent(context);
    final destructiveColor = SwiftColors.red(context);
    showSwiftActionSheet<void>(
      context: context,
      actions: [
        SwiftActionSheetAction(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.settings, size: 19, color: primaryColor),
              const SizedBox(width: 8),
              Text(l10n.settings),
            ],
          ),
          onPressed: () {
            Navigator.pop(context);
            _openSettings();
          },
        ),
        if (_currentConversation != null)
          SwiftActionSheetAction(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.square_list,
                  size: 19,
                  color: primaryColor,
                ),
                const SizedBox(width: 8),
                Text(l10n.viewMemory),
              ],
            ),
            onPressed: () {
              Navigator.pop(context);
              _openMemoryViewer();
            },
          ),
        SwiftActionSheetAction(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.photo, size: 19, color: primaryColor),
              const SizedBox(width: 8),
              Text(l10n.chatBackground),
            ],
          ),
          onPressed: () {
            Navigator.pop(context);
            _openBackgroundAppearance();
          },
        ),
        SwiftActionSheetAction(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.arrow_down_doc,
                size: 19,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(l10n.exportConversation),
            ],
          ),
          onPressed: () {
            Navigator.pop(context);
            _showExportFormatDialog();
          },
        ),
        if (_currentConversation != null &&
            PhoneLinkManager.instance.canSendHandoff)
          SwiftActionSheetAction(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.device_phone_portrait,
                  size: 19,
                  color: primaryColor,
                ),
                const SizedBox(width: 8),
                Text(l10n.phoneLinkSendHandoff),
              ],
            ),
            onPressed: () {
              Navigator.pop(context);
              _sendCurrentConversationHandoff();
            },
          ),
        SwiftActionSheetAction(
          isDestructive: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.clear, size: 19, color: destructiveColor),
              const SizedBox(width: 8),
              Text(l10n.clearConversation),
            ],
          ),
          onPressed: () {
            Navigator.pop(context);
            _clearCurrentConversation();
          },
        ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  void _openMemoryViewer() {
    final conversation = _currentConversation;
    if (conversation == null) return;
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => MemoryViewerScreen(
          conversationId: conversation.id,
          conversationService: _conversationService,
          roleplayMode: _promptPresetEnabled && _currentPresetId.isNotEmpty,
          preset: _promptPresetEnabled
              ? _findPresetById(_currentPresetId)
              : null,
          memoryCompressionEnabled: _memoryCompressionEnabled,
          revision: _memoryRevision,
          onMemoryChanged: () {
            unawaited(_refreshCurrentMemory(conversation.id));
          },
        ),
      ),
    );
  }

  void _showExportFormatDialog() {
    final l10n = AppLocalizations.of(context)!;
    var includePresetCard = false;
    void export(String format) {
      Navigator.pop(context);
      _exportCurrentConversation(
        format,
        includePresetSnapshot:
            includePresetCard && (format == 'json' || format == 'lumenflow'),
      );
    }

    showSwiftActionSheet<void>(
      context: context,
      title: l10n.exportFormat,
      message: l10n.includePresetCardHint,
      header: StatefulBuilder(
        builder: (headerContext, setSheetState) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.includePresetCard,
                  style: SwiftTypography.subheadline(headerContext),
                ),
              ),
              SwiftToggle(
                value: includePresetCard,
                onChanged: (value) =>
                    setSheetState(() => includePresetCard = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        SwiftActionSheetAction(
          label: l10n.exportFormatTxt,
          onPressed: () => export('txt'),
        ),
        SwiftActionSheetAction(
          label: l10n.exportFormatJson,
          onPressed: () => export('json'),
        ),
        SwiftActionSheetAction(
          label: l10n.exportFormatLumenflow,
          onPressed: () => export('lumenflow'),
        ),
        SwiftActionSheetAction(
          label: l10n.exportFormatPdf,
          onPressed: () => export('pdf'),
        ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  Future<void> _exportCurrentConversation(
    String format, {
    bool includePresetSnapshot = false,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    if (_currentConversation == null) {
      showSwiftAlertDialog<void>(
        context: context,
        title: l10n.exportConversationFailed,
        message: '当前暂无可导出的对话',
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      return;
    }

    try {
      List<int> bytes;
      String fileName;

      // 生成文件名（包含时间戳确保唯一性）
      final safeTitle = _currentConversation!.title
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(' ', '_');
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      if (format == 'lumenflow') {
        bytes = await _conversationService.exportConversationArchive(
          _currentConversation!.id,
          l10n,
          includeCharacter: includePresetSnapshot,
        );
        fileName = '${safeTitle}_$timestamp.lumenflow';
      } else {
        // 使用新的导出方法（包含附件）
        bytes = await _conversationService.exportConversationWithAttachments(
          _currentConversation!.id,
          format,
          l10n,
          includePresetSnapshot: includePresetSnapshot,
        );
        if (format == 'pdf') {
          fileName = '${safeTitle}_$timestamp.pdf';
        } else {
          // 对于ZIP文件，在文件名中包含原始格式信息
          fileName = '${safeTitle}_$timestamp.$format.zip';
        }
      }

      // 保存文件
      final result = await _conversationService.saveExportFile(fileName, bytes);
      final filePath = result['filePath']!;
      final locationType = result['locationType']!;

      // 用户取消了保存
      if (locationType == 'cancelled') {
        return;
      }

      // 显示成功消息
      if (mounted) {
        final String content;
        if (locationType == 'saved') {
          content = l10n.exportSaved;
        } else {
          // 根据位置类型获取本地化的目录名称
          String locationName;
          switch (locationType) {
            case 'external':
              locationName = l10n.externalStorageDirectory;
              break;
            case 'app':
              locationName = l10n.appDocumentsDirectory;
              break;
            default:
              locationName = l10n.downloadDirectory;
          }
          content = l10n.exportLocation(locationName, filePath);
        }

        showSwiftAlertDialog<void>(
          context: context,
          title: l10n.exportConversationSuccess,
          message: content,
          actions: [
            SwiftDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      }
    } catch (e) {
      if (mounted) {
        showSwiftAlertDialog<void>(
          context: context,
          title: l10n.exportConversationFailed,
          message: l10n.exportConversationError(e.toString()),
          actions: [
            SwiftDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      }
    }
  }
}

/// 打字指示器组件，显示AI正在输入的状态
///
/// 显示一个包含活动指示器的灰色气泡，表示AI正在生成响应
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SwiftMaterialSurface(
                tier: SwiftMaterialTier.thin,
                radius: SwiftRadius.pill,
                showBorder: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: const SwiftLoadingIndicator(size: 16, strokeWidth: 2.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
