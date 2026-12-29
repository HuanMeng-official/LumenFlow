import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/prompt_preset.dart';
import '../services/conversation_service.dart';
import '../services/full_backup_service.dart';
import '../services/phone_link/phone_link_manager.dart';
import '../services/phone_link/phone_link_models.dart';
import 'chat_screen.dart';
import 'conversation_list_screen.dart';
import 'preset_management_screen.dart';
import 'settings_screen.dart';

/// 移动端三栏底部 Tab 根外壳（对话 · 角色 · 设置）。
///
/// 采用半透明磨砂 AppTabBar + AppSpring.bouncy 图标轻弹与触觉反馈，
/// 列表滚动可自然透出底栏下方；进入聊天线程后推入根导航栈自动隐藏底部 Tab 栏。
class MobileHomeShell extends StatefulWidget {
  const MobileHomeShell({super.key, this.conversationService});

  final ConversationService? conversationService;

  @override
  State<MobileHomeShell> createState() => _MobileHomeShellState();
}

class _MobileHomeShellState extends State<MobileHomeShell>
    with WidgetsBindingObserver {
  late final ConversationService _conversationService =
      widget.conversationService ?? ConversationService();
  final ValueNotifier<int> _conversationRefreshNotifier = ValueNotifier<int>(0);
  final List<GlobalKey<NavigatorState>> _tabNavigatorKeys = List.generate(
    3,
    (_) => GlobalKey<NavigatorState>(),
  );
  final List<int> _tabStackDepths = <int>[0, 0, 0];
  late final List<_TabNavigatorObserver> _tabObservers = List.generate(
    3,
    (index) => _TabNavigatorObserver(
      onDepthChanged: (depth) => _handleTabDepthChanged(index, depth),
    ),
  );
  final Set<int> _mountedTabs = <int>{0};
  int _currentIndex = 0;
  bool _isPushingChat = false;
  int _chatPushGeneration = 0;
  StreamSubscription<PhoneLinkHandoffEvent>? _handoffSub;
  StreamSubscription<PhoneLinkLiveUpdateEvent>? _liveSyncSub;
  StreamSubscription<FullBackupRestoreResult>? _syncSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FullBackupService.restoreRevision.addListener(_onFullBackupRestored);
    unawaited(_initPhoneLink());
  }

  void _onFullBackupRestored() {
    if (!mounted) return;
    _conversationService.clearCache();
    _refreshConversations();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      PhoneLinkManager.instance.onAppResumed();
    }
  }

  Future<void> _initPhoneLink() async {
    final manager = PhoneLinkManager.instance;
    await manager.initialize();
    if (!mounted) return;
    await _handoffSub?.cancel();
    await _liveSyncSub?.cancel();
    await _syncSub?.cancel();
    if (!mounted) return;
    _handoffSub = manager.incomingHandoffStream.listen(_onIncomingHandoff);
    _liveSyncSub = manager.liveConversationUpdateStream.listen((_) {
      _conversationService.clearCache();
      _refreshConversations();
    });
    _syncSub = manager.incomingSyncStream.listen((_) {
      _conversationService.clearCache();
      _refreshConversations();
    });
  }

  Future<void> _onIncomingHandoff(PhoneLinkHandoffEvent event) async {
    if (!mounted) return;
    _conversationService.clearCache();
    _refreshConversations();
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final dialogContext = rootNavigator.context;
    final l10n = AppLocalizations.of(context)!;
    final openNow = await showAppAlertDialog<bool>(
      context: dialogContext,
      title: l10n.phoneLinkHandoffReceivedTitle,
      message: l10n.phoneLinkHandoffReceivedMessage(
        event.fromDeviceName,
        event.title,
      ),
      actions: [
        AppDialogAction(
          label: l10n.cancel,
          onPressed: () => rootNavigator.pop(false),
        ),
        AppDialogAction(
          label: l10n.phoneLinkHandoffOpenNow,
          isDefault: true,
          onPressed: () => rootNavigator.pop(true),
        ),
      ],
    );
    if (openNow == true && mounted) {
      rootNavigator.popUntil((route) => route.isFirst);
      _isPushingChat = false;
      setState(() {
        _mountedTabs.add(0);
        _currentIndex = 0;
      });
      await _openConversation(event.conversationId);
    }
  }

  void _handleTabDepthChanged(int tabIndex, int depth) {
    final normalized = depth < 0 ? 0 : depth;
    if (_tabStackDepths[tabIndex] == normalized) return;
    _tabStackDepths[tabIndex] = normalized;
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  bool get _activeTabCanPop => _tabStackDepths[_currentIndex] > 0;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    FullBackupService.restoreRevision.removeListener(_onFullBackupRestored);
    _handoffSub?.cancel();
    _liveSyncSub?.cancel();
    _syncSub?.cancel();
    _conversationRefreshNotifier.dispose();
    super.dispose();
  }

  void _refreshConversations() {
    if (!mounted) return;
    _conversationRefreshNotifier.value++;
  }

  Future<void> _openConversation(String? conversationId) async {
    if (conversationId == null || !mounted || _isPushingChat) {
      if (conversationId == null) _refreshConversations();
      return;
    }
    final generation = ++_chatPushGeneration;
    _isPushingChat = true;
    try {
      final l10n = AppLocalizations.of(context)!;
      await Navigator.of(context, rootNavigator: true).push(
        CupertinoPageRoute<void>(
          builder: (_) => ChatScreen(
            initialConversationId: conversationId,
            previousPageTitle: l10n.conversations,
            conversationService: _conversationService,
            onConversationListChanged: _refreshConversations,
          ),
        ),
      );
      _refreshConversations();
    } finally {
      if (_chatPushGeneration == generation) {
        _isPushingChat = false;
      }
    }
  }

  Future<void> _startChatWithPreset(PromptPreset preset) async {
    if (_isPushingChat) return;
    final generation = ++_chatPushGeneration;
    _isPushingChat = true;
    try {
      final l10n = AppLocalizations.of(context)!;
      final conversation = await _conversationService.createNewConversation(
        title: preset.name.trim().isNotEmpty
            ? preset.name
            : l10n.newConversation,
        promptPresetEnabled: true,
        promptPresetId: preset.id,
      );
      if (!mounted || _chatPushGeneration != generation) return;
      _refreshConversations();
      setState(() {
        _mountedTabs.add(0);
        _currentIndex = 0;
      });
      await Navigator.of(context, rootNavigator: true).push(
        CupertinoPageRoute<void>(
          builder: (_) => ChatScreen(
            initialConversationId: conversation.id,
            previousPageTitle: l10n.conversations,
            conversationService: _conversationService,
            onConversationListChanged: _refreshConversations,
          ),
        ),
      );
      _refreshConversations();
    } finally {
      if (_chatPushGeneration == generation) {
        _isPushingChat = false;
      }
    }
  }

  Widget _buildTabLayer({
    required Key key,
    required bool active,
    required Widget child,
  }) {
    /*
     * 使用 Visibility(maintainSize: true) 替代 Offstage/IndexedStack，
     * 隐藏 Tab 跳过绘制与交互但保持正常布局，避免子页内 SelectableRegion 触发未布局断言。
     * 必须绑定稳定 Key：否则按 0 -> 2 -> 1 顺序懒挂载时，Flutter 会按位置把 Tab 2 的
     * CupertinoTabView(NavigatorState) 错复用到新插入的 Tab 1，导致选中「角色预设」却显示「设置」。
     */
    return Positioned.fill(
      key: key,
      child: IgnorePointer(
        ignoring: !active,
        child: ExcludeFocus(
          excluding: !active,
          child: ExcludeSemantics(
            excluding: !active,
            child: TickerMode(
              enabled: active,
              child: Visibility(
                visible: active,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mediaQuery = MediaQuery.of(context);
    // 让列表自然滚过悬浮毛玻璃底栏胶囊下方与四周，同时保留底部安全边距
    final tabContentMediaQuery = mediaQuery.copyWith(
      padding: mediaQuery.padding.copyWith(
        bottom: mediaQuery.padding.bottom + 84,
      ),
    );

    return PopScope(
      canPop: !_activeTabCanPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final tabNav = _tabNavigatorKeys[_currentIndex].currentState;
        if (tabNav != null && tabNav.canPop()) {
          unawaited(tabNav.maybePop());
        }
      },
      child: ColoredBox(
        color: AppColors.canvas(context),
        child: Stack(
          children: [
            Positioned.fill(
              child: MediaQuery(
                data: tabContentMediaQuery,
                child: Stack(
                  children: [
                    _buildTabLayer(
                      key: const ValueKey<int>(0),
                      active: _currentIndex == 0,
                      child: RepaintBoundary(
                        child: CupertinoTabView(
                          navigatorKey: _tabNavigatorKeys[0],
                          navigatorObservers: <NavigatorObserver>[
                            _tabObservers[0],
                          ],
                          builder: (_) => ValueListenableBuilder<int>(
                            valueListenable: _conversationRefreshNotifier,
                            builder: (_, refreshToken, _) =>
                                ConversationListScreen(
                              isRootTab: true,
                              service: _conversationService,
                              refreshToken: refreshToken,
                              onConversationSelected: _openConversation,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_mountedTabs.contains(1))
                      _buildTabLayer(
                        key: const ValueKey<int>(1),
                        active: _currentIndex == 1,
                        child: RepaintBoundary(
                          child: CupertinoTabView(
                            navigatorKey: _tabNavigatorKeys[1],
                            navigatorObservers: <NavigatorObserver>[
                              _tabObservers[1],
                            ],
                            builder: (_) => PresetManagementScreen(
                              onStartChatWithPreset: _startChatWithPreset,
                            ),
                          ),
                        ),
                      ),
                    if (_mountedTabs.contains(2))
                      _buildTabLayer(
                        key: const ValueKey<int>(2),
                        active: _currentIndex == 2,
                        child: RepaintBoundary(
                          child: CupertinoTabView(
                            navigatorKey: _tabNavigatorKeys[2],
                            navigatorObservers: <NavigatorObserver>[
                              _tabObservers[2],
                            ],
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AppTabBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  if (_currentIndex != index) {
                    setState(() {
                      _mountedTabs.add(index);
                      _currentIndex = index;
                    });
                  } else {
                    _tabNavigatorKeys[index].currentState?.popUntil(
                      (route) => route.isFirst,
                    );
                  }
                },
                items: [
                  AppTabItem(
                    icon: CupertinoIcons.chat_bubble_2,
                    activeIcon: CupertinoIcons.chat_bubble_2_fill,
                    label: l10n.conversations,
                  ),
                  AppTabItem(
                    icon: CupertinoIcons.person_2,
                    activeIcon: CupertinoIcons.person_2_fill,
                    label: l10n.characters,
                  ),
                  AppTabItem(
                    icon: CupertinoIcons.gear_alt,
                    activeIcon: CupertinoIcons.gear_alt_fill,
                    label: l10n.settings,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabNavigatorObserver extends NavigatorObserver {
  _TabNavigatorObserver({required this.onDepthChanged});

  final ValueChanged<int> onDepthChanged;
  int _routeCount = 0;

  void _notify() {
    onDepthChanged(_routeCount > 1 ? _routeCount - 1 : 0);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routeCount++;
    _notify();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_routeCount > 0) _routeCount--;
    _notify();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_routeCount > 0) _routeCount--;
    _notify();
  }
}
