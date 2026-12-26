import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import '../services/user_service.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/settings/settings_navigation_tile.dart';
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
/// 顶部展示个人档案卡片，下方收拢为 5 组带彩色徽标的入口，不展示多余右侧摘要文字。
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final UserService _userService = UserService();
  UserProfile? _userProfile;

  @override
  void initState() {
    super.initState();
    UserService.profileNotifier.addListener(_onProfileChanged);
    _loadProfile();
  }

  @override
  void dispose() {
    UserService.profileNotifier.removeListener(_onProfileChanged);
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
    await Navigator.of(context).push(
      CupertinoPageRoute(builder: (_) => screen),
    );
    _loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = _userProfile;

    return CupertinoPageScaffold(
      backgroundColor: SwiftColors.groupedCanvas(context),
      child: DecoratedBox(
        decoration: SwiftColors.atmosphericDecoration(context),
        child: Builder(
          builder: (innerContext) => ListView(
            padding: MediaQuery.paddingOf(innerContext) +
                const EdgeInsets.only(top: 10, bottom: 32),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Text(
                  l10n.settings,
                  style: SwiftTypography.largeTitle(context).copyWith(
                    fontSize: 32,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              SettingsSection(
              title: '',
              children: [
                SwiftPressable(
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
                            color: SwiftColors.fill(context),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            CupertinoIcons.person_fill,
                            size: 26,
                            color: SwiftColors.labelSecondary(context),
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
                              style: SwiftTypography.headline(context)
                                  .copyWith(fontSize: 17),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.userProfileSummarySubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SwiftTypography.footnote(context),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: 15,
                        color: SwiftColors.labelTertiary(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SettingsSection(
              title: '',
              children: [
                SettingsNavigationTile(
                  title: l10n.providersAndModels,
                  icon: CupertinoIcons.cube_box,
                  badgeColor: const Color(0xFF007AFF),
                  onTap: () => _pushScreen(
                    ProvidersModelsScreen(previousPageTitle: l10n.settings),
                  ),
                ),
                SettingsNavigationTile(
                  title: l10n.conversationAndMemory,
                  icon: CupertinoIcons.chat_bubble_2,
                  badgeColor: const Color(0xFF34C759),
                  onTap: () => _pushScreen(
                    ConversationSettingsScreen(previousPageTitle: l10n.settings),
                  ),
                ),
                SettingsNavigationTile(
                  title: l10n.appearanceAndLanguage,
                  icon: CupertinoIcons.paintbrush,
                  badgeColor: const Color(0xFF5856D6),
                  onTap: () => _pushScreen(
                    AppearanceSettingsScreen(previousPageTitle: l10n.settings),
                  ),
                ),
                SettingsNavigationTile(
                  title: l10n.toolManagement,
                  icon: CupertinoIcons.wrench,
                  badgeColor: const Color(0xFFFF9500),
                  onTap: () => _pushScreen(
                    ToolManagementScreen(previousPageTitle: l10n.settings),
                  ),
                ),
                SettingsNavigationTile(
                  title: l10n.voiceSettingsTitle,
                  icon: CupertinoIcons.waveform,
                  badgeColor: const Color(0xFFFF2D55),
                  onTap: () => _pushScreen(
                    VoiceSettingsScreen(previousPageTitle: l10n.settings),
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
                SettingsNavigationTile(
                  title: l10n.notificationsDataAbout,
                  icon: CupertinoIcons.info_circle,
                  badgeColor: const Color(0xFF8E8E93),
                  onTap: () => _pushScreen(
                    AdvancedSettingsScreen(previousPageTitle: l10n.settings),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}
