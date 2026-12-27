import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../controllers/chat_screen_controller.dart';
import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/prompt_preset.dart';
import '../../models/user_profile.dart';
import '../../services/conversation_service.dart';
import '../../services/full_backup_service.dart';
import '../../services/phone_link/phone_link_manager.dart';
import '../../services/phone_link/phone_link_models.dart';
import '../../services/preset_repository.dart';
import '../../services/preset_ui_actions.dart';
import '../../services/user_service.dart';
import '../../utils/conversation_utils.dart';
import '../../widgets/desktop/sidebar_footer.dart';
import '../../widgets/preset_detail_view.dart';
import '../chat_screen.dart';
import '../conversation_list_screen.dart';
import '../preset_management_screen.dart';
import 'desktop_settings_screen.dart';

/// 桌面端两栏工作区（macOS NavigationSplitView 风格：可弹簧折叠的 264px 侧栏 + 主舞台）。
class DesktopHomeScreen extends StatefulWidget {
  const DesktopHomeScreen({super.key});

  @override
  State<DesktopHomeScreen> createState() => _DesktopHomeScreenState();
}

class _DesktopHomeScreenState extends State<DesktopHomeScreen>
    with SingleTickerProviderStateMixin {
  final ChatScreenController _chatController = ChatScreenController();
  final ConversationListController _conversationListController =
      ConversationListController();
  final ConversationService _conversationService = ConversationService();
  final PresetRepository _presetRepository = PresetRepository.instance;
  final UserService _userService = UserService();

  late final AnimationController _sidebarController;

  static const double _sidebarWidth = 264;

  int _sidebarTab = 0; // 0: 对话, 1: 角色预设
  bool _sidebarOpen = true;
  String? _currentConversationId;
  String? _selectedPresetId;
  int _sidebarRefreshToken = 0;
  UserProfile? _userProfile;
  StreamSubscription<PhoneLinkHandoffEvent>? _handoffSub;
  StreamSubscription<PhoneLinkLiveUpdateEvent>? _liveSyncSub;
  StreamSubscription<FullBackupRestoreResult>? _syncSub;

  @override
  void initState() {
    super.initState();
    _sidebarController = AnimationController.unbounded(
      vsync: this,
      value: 1.0,
    );
    _presetRepository.addListener(_onPresetsChanged);
    _presetRepository.ensureLoaded();
    UserService.profileNotifier.addListener(_onUserProfileChanged);
    _loadUserProfile();
    unawaited(_initPhoneLink());
  }

  Future<void> _initPhoneLink() async {
    final manager = PhoneLinkManager.instance;
    await manager.initialize();
    if (!mounted) return;
    _handoffSub?.cancel();
    _handoffSub = manager.incomingHandoffStream.listen(_onIncomingHandoff);
    _liveSyncSub?.cancel();
    _liveSyncSub = manager.liveConversationUpdateStream.listen((_) {
      if (!mounted) return;
      _conversationService.clearCache();
      setState(() => _sidebarRefreshToken++);
    });
    _syncSub?.cancel();
    _syncSub = manager.incomingSyncStream.listen(_onIncomingFullSync);
  }

  Future<void> _onIncomingHandoff(PhoneLinkHandoffEvent event) async {
    if (!mounted) return;
    _conversationService.clearCache();
    setState(() => _sidebarRefreshToken++);

    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final dialogContext = rootNavigator.context;
    final l10n = AppLocalizations.of(context)!;
    final openNow = await showSwiftAlertDialog<bool>(
      context: dialogContext,
      title: l10n.phoneLinkHandoffReceivedTitle,
      message: l10n.phoneLinkHandoffReceivedMessage(
        event.fromDeviceName,
        event.title,
      ),
      actions: [
        SwiftDialogAction(
          label: l10n.cancel,
          onPressed: () => rootNavigator.pop(false),
        ),
        SwiftDialogAction(
          label: l10n.phoneLinkHandoffOpenNow,
          isDefault: true,
          onPressed: () => rootNavigator.pop(true),
        ),
      ],
    );
    if (openNow == true && mounted) {
      rootNavigator.popUntil((route) => route.isFirst);
      setState(() {
        _sidebarTab = 0;
        _currentConversationId = event.conversationId;
        _sidebarRefreshToken++;
      });
      await _chatController.openConversation(
        event.conversationId,
        forceReload: true,
      );
    }
  }

  Future<void> _onIncomingFullSync(FullBackupRestoreResult result) async {
    if (!mounted) return;
    _conversationService.clearCache();
    _chatController.refreshConfiguration();
    final profile = await _userService.getUserProfile();
    if (!mounted) return;
    setState(() {
      _userProfile = profile;
      _sidebarRefreshToken++;
    });
    await _handleConversationSelected(null);
  }

  @override
  void dispose() {
    _handoffSub?.cancel();
    _liveSyncSub?.cancel();
    _syncSub?.cancel();
    _sidebarController.dispose();
    _presetRepository.removeListener(_onPresetsChanged);
    UserService.profileNotifier.removeListener(_onUserProfileChanged);
    super.dispose();
  }

  void _onUserProfileChanged() {
    final updated = UserService.profileNotifier.value;
    if (!mounted || updated == null) return;
    setState(() {
      _userProfile = updated;
    });
  }

  void _toggleSidebar() {
    setState(() => _sidebarOpen = !_sidebarOpen);
    _sidebarController.animateSpringTo(
      _sidebarOpen ? 1.0 : 0.0,
      spring: SwiftSpring.smooth,
      reducedMotion: SwiftMotion.reduced(context),
    );
  }

  void _onPresetsChanged() {
    if (!mounted) return;
    setState(() {
      _ensureSelectedPreset();
    });
  }

  PromptPreset? _resolveSelectedPreset() {
    final presets = _presetRepository.presets;
    if (presets.isEmpty) return null;
    if (_selectedPresetId != null) {
      for (final preset in presets) {
        if (preset.id == _selectedPresetId) return preset;
      }
    }
    return presets.first;
  }

  void _ensureSelectedPreset() {
    final resolved = _resolveSelectedPreset();
    _selectedPresetId = resolved?.id;
  }

  Future<void> _loadUserProfile() async {
    final profile = await _userService.getUserProfile();
    if (!mounted) return;
    setState(() {
      _userProfile = profile;
    });
  }

  void _handleConversationChanged(String? conversationId) {
    if (!mounted) return;
    setState(() {
      _currentConversationId = conversationId;
      _sidebarRefreshToken++;
    });
  }

  void _refreshSidebar() {
    if (!mounted) return;
    setState(() => _sidebarRefreshToken++);
  }

  Future<void> _handleBeforeDeleteConversation(String conversationId) async {
    await _chatController.clearCurrentConversation(onlyIfId: conversationId);
  }

  Future<void> _handleConversationSelected(String? conversationId) async {
    if (conversationId != null) {
      await _chatController.openConversation(conversationId);
      return;
    }

    final conversations = await _conversationService.loadConversations();
    final nextConversation = mostRecentlyUpdatedConversation(conversations);
    if (nextConversation == null) {
      await _chatController.clearCurrentConversation();
    } else {
      await _chatController.openConversation(nextConversation.id);
    }
  }

  Future<void> _startChatWithPreset(PromptPreset preset) async {
    final l10n = AppLocalizations.of(context)!;
    final conversation = await _conversationService.createNewConversation(
      title: preset.name.trim().isNotEmpty ? preset.name : l10n.newConversation,
      promptPresetEnabled: true,
      promptPresetId: preset.id,
    );
    if (!mounted) return;
    setState(() {
      _sidebarTab = 0;
      _currentConversationId = conversation.id;
      _sidebarRefreshToken++;
    });
    await _chatController.openConversation(conversation.id);
  }

  Future<void> _importPreset() async {
    final imported = await PresetUiActions.pickAndImportPreset(context);
    if (imported != null && mounted) {
      setState(() => _selectedPresetId = imported.id);
    }
  }

  Future<void> _createCharacterCard() async {
    final created = await PresetUiActions.openCharacterStudio(context);
    if (created != null && mounted) {
      setState(() => _selectedPresetId = created.id);
    }
  }

  Future<void> _openSettings({
    DesktopSettingsCategory initialCategory = DesktopSettingsCategory.providers,
  }) async {
    await showSwiftModalWindow<void>(
      context: context,
      maxWidth: 940,
      maxHeight: 660,
      showCloseButton: true,
      builder: (_) => DesktopSettingsScreen(
        initialCategory: initialCategory,
        inModal: true,
      ),
    );
    _chatController.refreshConfiguration();
    final profile = await _userService.getUserProfile();
    if (!mounted) return;
    setState(() {
      _userProfile = profile;
      _sidebarRefreshToken++;
    });
  }

  Widget _buildSidebarHeader(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 10),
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
              SwiftButton(
                icon: CupertinoIcons.sidebar_left,
                iconSize: 16.5,
                compact: true,
                tintColor: SwiftColors.labelSecondary(context),
                onPressed: _toggleSidebar,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'LumenFlow',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwiftTypography.headline(context).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_sidebarTab == 0) ...[
                SwiftButton(
                  icon: CupertinoIcons.folder_open,
                  iconSize: 16,
                  compact: true,
                  tintColor: SwiftColors.labelSecondary(context),
                  onPressed: () =>
                      _conversationListController.importConversation(),
                ),
                const SizedBox(width: 2),
                SwiftButton(
                  icon: CupertinoIcons.square_pencil,
                  iconSize: 17,
                  compact: true,
                  tintColor: SwiftColors.accent(context),
                  onPressed: () =>
                      _conversationListController.createNewConversation(),
                ),
              ] else ...[
                SwiftButton(
                  icon: CupertinoIcons.folder_open,
                  iconSize: 16,
                  compact: true,
                  tintColor: SwiftColors.labelSecondary(context),
                  onPressed: _importPreset,
                ),
                const SizedBox(width: 2),
                SwiftButton(
                  icon: CupertinoIcons.square_pencil,
                  iconSize: 17,
                  compact: true,
                  tintColor: SwiftColors.accent(context),
                  onPressed: _createCharacterCard,
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
          child: SwiftSegmentedControl<int>(
            selected: _sidebarTab,
            height: 34,
            radius: SwiftRadius.pill,
            items: [
              SwiftSegmentItem(
                value: 0,
                label: l10n.conversations,
              ),
              SwiftSegmentItem(
                value: 1,
                label: l10n.characters,
              ),
            ],
            onChanged: (value) {
              setState(() {
                _sidebarTab = value;
                if (value == 1) _ensureSelectedPreset();
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPresetMainStage(BuildContext context, AppLocalizations l10n) {
    final stageBackdrop = SwiftColors.atmosphericDecoration(context);
    final leadingToggle = _sidebarOpen
        ? null
        : SwiftButton(
            icon: CupertinoIcons.sidebar_left,
            iconSize: 16.5,
            compact: true,
            tintColor: SwiftColors.labelSecondary(context),
            onPressed: _toggleSidebar,
          );

    final preset = _resolveSelectedPreset();
    if (preset == null) {
      return DecoratedBox(
        decoration: stageBackdrop,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.person_2,
                    size: 48,
                    color: SwiftColors.labelTertiary(context),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noPresetsAvailable,
                    style: SwiftTypography.subheadline(
                      context,
                      color: SwiftColors.labelSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwiftButton(
                    label: l10n.importButton,
                    icon: CupertinoIcons.plus,
                    style: SwiftButtonStyle.filled,
                    radius: SwiftRadius.pill,
                    onPressed: _importPreset,
                  ),
                ],
              ),
            ),
            if (leadingToggle != null)
              Positioned(
                top: 10,
                left: 16,
                child: SwiftMaterialSurface(
                  tier: SwiftMaterialTier.elevated,
                  radius: SwiftRadius.pill,
                  showBorder: true,
                  showShadow: true,
                  padding: const EdgeInsets.all(4),
                  child: leadingToggle,
                ),
              ),
          ],
        ),
      );
    }

    return DecoratedBox(
      decoration: stageBackdrop,
      child: PresetDetailView(
        key: ValueKey(preset.id),
        preset: preset,
        wide: true,
        leadingDesktopWidget: leadingToggle,
        onStartChat: () => _startChatWithPreset(preset),
        onEdit: preset.isUserPreset
            ? () => PresetUiActions.editPreset(context, preset)
            : null,
        onDuplicate: () async {
          final duplicated = await PresetUiActions.duplicatePreset(
            context,
            preset,
          );
          if (duplicated != null && mounted) {
            setState(() => _selectedPresetId = duplicated.id);
          }
        },
        onExport: () => PresetUiActions.exportPreset(context, preset),
        onDelete: preset.isUserPreset
            ? () async {
                final deleted = await PresetUiActions.confirmAndDeletePreset(
                  context,
                  preset,
                );
                if (deleted && mounted) {
                  setState(() => _ensureSelectedPreset());
                }
              }
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedPreset = _resolveSelectedPreset();

    final sidebarContent = SizedBox(
      width: _sidebarWidth + 14,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
        child: SwiftMaterialSurface(
          tier: SwiftMaterialTier.sidebar,
          radius: SwiftRadius.lg,
          showBorder: true,
          showShadow: true,
          child: SwiftGlassScope(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSidebarHeader(context, l10n),
                Expanded(
                  child: IndexedStack(
                    index: _sidebarTab,
                    children: [
                      ConversationListScreen(
                        embedded: true,
                        compact: true,
                        showEmbeddedHeader: false,
                        controller: _conversationListController,
                        refreshToken: _sidebarRefreshToken,
                        selectedConversationId: _currentConversationId,
                        onBeforeDeleteConversation:
                            _handleBeforeDeleteConversation,
                        onConversationSelected: _handleConversationSelected,
                      ),
                      PresetManagementScreen(
                        embedded: true,
                        sidebarOnly: true,
                        selectedPresetId: selectedPreset?.id,
                        onPresetSelected: (preset) {
                          setState(() => _selectedPresetId = preset.id);
                        },
                        onStartChatWithPreset: _startChatWithPreset,
                      ),
                    ],
                  ),
                ),
                SidebarFooter(
                  userProfile: _userProfile,
                  onOpenProfile: () => _openSettings(
                    initialCategory: DesktopSettingsCategory.profile,
                  ),
                  onOpenSettings: () => _openSettings(
                    initialCategory: DesktopSettingsCategory.providers,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return DecoratedBox(
      decoration: SwiftColors.atmosphericDecoration(context),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _sidebarController,
            builder: (context, child) {
              final t = _sidebarController.value.clamp(0.0, 1.0);
              if (t <= 0.002 && !_sidebarOpen) {
                return const SizedBox.shrink();
              }
              return ClipRect(
                child: Align(
                  alignment: Alignment.centerRight,
                  widthFactor: t,
                  child: child!,
                ),
              );
            },
            child: RepaintBoundary(child: sidebarContent),
          ),
          Expanded(
            child: RepaintBoundary(
              child: Stack(
              children: [
                /*
                 * 保持 ChatScreen 始终参与布局（不使用会触发 Offstage 的 IndexedStack），
                 * 避免后台流式输出或列表更新时 SelectableRegion 触发 RenderParagraph 未布局断言。
                 */
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: _sidebarTab != 0,
                    child: ExcludeFocus(
                      excluding: _sidebarTab != 0,
                      child: ExcludeSemantics(
                        excluding: _sidebarTab != 0,
                        child: ChatScreen(
                          embedded: true,
                          controller: _chatController,
                          leadingDesktopWidget: _sidebarOpen
                              ? null
                              : SwiftButton(
                                  icon: CupertinoIcons.sidebar_left,
                                  iconSize: 16.5,
                                  compact: true,
                                  tintColor: SwiftColors.labelSecondary(
                                    context,
                                  ),
                                  onPressed: _toggleSidebar,
                                ),
                          onConversationChanged: _handleConversationChanged,
                          onConversationListChanged: _refreshSidebar,
                          onOpenSettings: () => _openSettings(
                            initialCategory: DesktopSettingsCategory.providers,
                          ),
                          onOpenBackgroundAppearance: () => _openSettings(
                            initialCategory: DesktopSettingsCategory.appearance,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // 仅在切换到角色预设页时挂载详情舞台，避免 Offstage 内的 ReadOnlyMarkdown 报错
                if (_sidebarTab == 1)
                  Positioned.fill(
                    child: _buildPresetMainStage(context, l10n),
                  ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}
