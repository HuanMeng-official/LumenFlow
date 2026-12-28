import 'dart:io' show Platform;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import '../services/user_service.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/settings/settings_navigation_tile.dart';
import '../widgets/settings/settings_search_catalog.dart';
import '../widgets/settings/settings_section.dart';
import 'advanced_settings_screen.dart';
import 'appearance_settings_screen.dart';
import 'conversation_settings_screen.dart';
import 'phone_link_screen.dart';
import 'providers_models_screen.dart';
import 'tool_management_screen.dart';
import 'user_profile_screen.dart';
import 'voice_settings_screen.dart';

/// 移动端设置主页（原生 Apple iOS 设置风格）
///
/// 顶部展示搜索栏与个人档案卡片，下方按语义分为 3 组带彩色徽标的入口，保持极简清爽。
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final UserService _userService = UserService();
  final TextEditingController _searchController = TextEditingController();
  UserProfile? _userProfile;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    UserService.profileNotifier.addListener(_onProfileChanged);
    _loadProfile();
  }

  @override
  void dispose() {
    UserService.profileNotifier.removeListener(_onProfileChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onProfileChanged() {
    final updated = UserService.profileNotifier.value;
    if (!mounted || updated == null) return;
    setState(() => _userProfile = updated);
  }

  Future<void> _loadProfile() async {
    final profile = await _userService.getUserProfile();
    if (!mounted) return;
    setState(() => _userProfile = profile);
  }

  Future<void> _pushScreen(Widget screen) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute<void>(builder: (_) => screen),
    );
    await _loadProfile();
  }

  Widget _screenForCategory(SettingsCategoryId category, AppLocalizations l10n) {
    switch (category) {
      case SettingsCategoryId.profile:
        return UserProfileScreen(previousPageTitle: l10n.settings);
      case SettingsCategoryId.providers:
        return ProvidersModelsScreen(previousPageTitle: l10n.settings);
      case SettingsCategoryId.conversation:
        return ConversationSettingsScreen(previousPageTitle: l10n.settings);
      case SettingsCategoryId.tools:
        return ToolManagementScreen(previousPageTitle: l10n.settings);
      case SettingsCategoryId.voice:
        return VoiceSettingsScreen(previousPageTitle: l10n.settings);
      case SettingsCategoryId.appearance:
        return AppearanceSettingsScreen(previousPageTitle: l10n.settings);
      case SettingsCategoryId.phoneLink:
        return PhoneLinkScreen(previousPageTitle: l10n.settings);
      case SettingsCategoryId.advanced:
        return AdvancedSettingsScreen(previousPageTitle: l10n.settings);
    }
  }

  List<Widget> _buildSearchResults(AppLocalizations l10n) {
    final isDesktop =
        Platform.isWindows || Platform.isMacOS || Platform.isLinux;
    final catalog = buildSettingsSearchCatalog(
      l10n,
      includeDesktopOnly: isDesktop,
    );
    final matches = <(SettingsSearchEntry entry, String reason)>[];
    for (final entry in catalog) {
      final reason = entry.matchReason(_searchQuery);
      if (reason != null) {
        matches.add((entry, reason));
      }
    }

    if (matches.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          child: Center(
            child: Text(
              l10n.settingsSearchNoResults,
              style: AppTypography.subheadline(
                context,
                color: AppColors.labelSecondary(context),
              ),
            ),
          ),
        ),
      ];
    }

    return [
      SettingsSection(
        title: '',
        children: [
          for (final match in matches)
            SettingsNavigationTile(
              title: match.$1.title,
              subtitle: match.$2.isNotEmpty ? match.$2 : null,
              icon: match.$1.icon,
              badgeColor: match.$1.badgeColor,
              onTap: () => _pushScreen(_screenForCategory(match.$1.category, l10n)),
            ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = _userProfile;
    final isSearching = _searchQuery.trim().isNotEmpty;
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final isDark = AppColors.isDark(context);

    return CupertinoPageScaffold(
      backgroundColor: AppColors.groupedCanvas(context),
      navigationBar: canPop
          ? buildAppNavigationBar(
              context,
              middle: Text(l10n.settings),
            )
          : null,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: DecoratedBox(
          decoration: AppColors.atmosphericDecoration(context),
          child: Builder(
            builder: (innerContext) {
              final topInset = MediaQuery.paddingOf(innerContext).top;
              final listView = ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: MediaQuery.paddingOf(innerContext) +
                    const EdgeInsets.only(top: 10, bottom: 32),
                children: [
                  if (!canPop)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                      child: Text(
                        l10n.settings,
                        style: AppTypography.largeTitle(context).copyWith(
                          fontSize: 32,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: AppSearchBar(
                          controller: _searchController,
                          placeholder: l10n.settingsSearchPlaceholder,
                          height: 36,
                          fontSize: 14.5,
                          elevated: false,
                          onChanged: (value) =>
                              setState(() => _searchQuery = value),
                        ),
                      ),
                    ),
                  ),
                  if (isSearching)
                    ..._buildSearchResults(l10n)
                  else ...[
                    SettingsSection(
                      title: '',
                      children: [
                        AppPressable(
                          onPressed: () => _pushScreen(
                            UserProfileScreen(previousPageTitle: l10n.settings),
                          ),
                          pressedScale: 0.992,
                          radius: 0,
                          enableHaptic: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              if (profile != null)
                                AvatarWidget(userProfile: profile, size: 52)
                              else
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: AppColors.fill(context),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    CupertinoIcons.person_fill,
                                    size: 26,
                                    color: AppColors.labelSecondary(context),
                                  ),
                                ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (profile?.username.isNotEmpty ?? false)
                                          ? profile!.username
                                          : l10n.userProfile,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.headline(context)
                                          .copyWith(fontSize: 17),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.userProfileSummarySubtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.footnote(context),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                CupertinoIcons.chevron_right,
                                size: 15,
                                color: AppColors.labelTertiary(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // 第 1 组：AI 核心能力
                    SettingsSection(
                      title: '',
                      children: [
                        SettingsNavigationTile(
                          title: l10n.providersAndModels,
                          icon: CupertinoIcons.cube_box,
                          badgeColor: const Color(0xFF007AFF),
                          onTap: () => _pushScreen(
                            ProvidersModelsScreen(
                              previousPageTitle: l10n.settings,
                            ),
                          ),
                        ),
                        SettingsNavigationTile(
                          title: l10n.conversationAndMemory,
                          icon: CupertinoIcons.chat_bubble_2,
                          badgeColor: const Color(0xFF34C759),
                          onTap: () => _pushScreen(
                            ConversationSettingsScreen(
                              previousPageTitle: l10n.settings,
                            ),
                          ),
                        ),
                        SettingsNavigationTile(
                          title: l10n.toolManagement,
                          icon: CupertinoIcons.wrench,
                          badgeColor: const Color(0xFFFF9500),
                          onTap: () => _pushScreen(
                            ToolManagementScreen(
                              previousPageTitle: l10n.settings,
                            ),
                          ),
                        ),
                        SettingsNavigationTile(
                          title: l10n.voiceSettingsTitle,
                          icon: CupertinoIcons.waveform,
                          badgeColor: const Color(0xFFFF2D55),
                          onTap: () => _pushScreen(
                            VoiceSettingsScreen(
                              previousPageTitle: l10n.settings,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // 第 2 组：体验与互联
                    SettingsSection(
                      title: '',
                      children: [
                        SettingsNavigationTile(
                          title: l10n.appearanceAndLanguage,
                          icon: CupertinoIcons.paintbrush,
                          badgeColor: const Color(0xFF5856D6),
                          onTap: () => _pushScreen(
                            AppearanceSettingsScreen(
                              previousPageTitle: l10n.settings,
                            ),
                          ),
                        ),
                        SettingsNavigationTile(
                          title: l10n.phoneLinkTitle,
                          icon: CupertinoIcons.device_phone_portrait,
                          badgeColor: const Color(0xFF30B0C7),
                          onTap: () => _pushScreen(
                            PhoneLinkScreen(previousPageTitle: l10n.settings),
                          ),
                        ),
                      ],
                    ),
                    // 第 3 组：系统与数据
                    SettingsSection(
                      title: '',
                      children: [
                        SettingsNavigationTile(
                          title: l10n.notificationsDataAbout,
                          icon: CupertinoIcons.info_circle,
                          badgeColor: const Color(0xFF8E8E93),
                          onTap: () => _pushScreen(
                            AdvancedSettingsScreen(
                              previousPageTitle: l10n.settings,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );

              if (canPop || topInset <= 0) {
                return listView;
              }

              return Stack(
                children: [
                  listView,
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: topInset + 18,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: isDark
                                ? [
                                    const Color(0xFF0A0B10)
                                        .withValues(alpha: 0.88),
                                    const Color(0xFF0A0B10)
                                        .withValues(alpha: 0.0),
                                  ]
                                : [
                                    const Color(0xFFEEF1F8)
                                        .withValues(alpha: 0.88),
                                    const Color(0xFFEEF1F8)
                                        .withValues(alpha: 0.0),
                                  ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
