import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../advanced_settings_screen.dart';
import '../appearance_settings_screen.dart';
import '../conversation_settings_screen.dart';
import '../phone_link_screen.dart';
import '../providers_models_screen.dart';
import '../tool_management_screen.dart';
import '../user_profile_screen.dart';
import '../voice_settings_screen.dart';

/// 桌面端统一设置分组枚举
enum DesktopSettingsCategory {
  providers,
  conversation,
  appearance,
  profile,
  tools,
  voice,
  phoneLink,
  advanced,
}

class _SettingsNavItem {
  final DesktopSettingsCategory category;
  final IconData icon;
  final Color badgeColor;
  final String label;

  const _SettingsNavItem({
    required this.category,
    required this.icon,
    required this.badgeColor,
    required this.label,
  });
}

/// 桌面端两栏系统设置（macOS 系统设置风格：228px 侧栏 + 6 个原生分组 + 平滑跨页过渡）。
class DesktopSettingsScreen extends StatefulWidget {
  final DesktopSettingsCategory initialCategory;

  /// 是否以内嵌于 showSwiftModalWindow 模态窗口的方式展示。
  final bool inModal;

  const DesktopSettingsScreen({
    super.key,
    this.initialCategory = DesktopSettingsCategory.providers,
    this.inModal = false,
  });

  @override
  State<DesktopSettingsScreen> createState() => _DesktopSettingsScreenState();
}

class _DesktopSettingsScreenState extends State<DesktopSettingsScreen> {
  late DesktopSettingsCategory _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialCategory;
  }

  List<_SettingsNavItem> _buildNavItems(AppLocalizations l10n) => [
    _SettingsNavItem(
      category: DesktopSettingsCategory.providers,
      icon: CupertinoIcons.cube_box,
      badgeColor: const Color(0xFF007AFF),
      label: l10n.providersAndModels,
    ),
    _SettingsNavItem(
      category: DesktopSettingsCategory.conversation,
      icon: CupertinoIcons.chat_bubble_2,
      badgeColor: const Color(0xFF34C759),
      label: l10n.conversationAndMemory,
    ),
    _SettingsNavItem(
      category: DesktopSettingsCategory.appearance,
      icon: CupertinoIcons.paintbrush,
      badgeColor: const Color(0xFF5856D6),
      label: l10n.appearanceAndLanguage,
    ),
    _SettingsNavItem(
      category: DesktopSettingsCategory.profile,
      icon: CupertinoIcons.person_fill,
      badgeColor: const Color(0xFF5AC8FA),
      label: l10n.userProfile,
    ),
    _SettingsNavItem(
      category: DesktopSettingsCategory.tools,
      icon: CupertinoIcons.wrench,
      badgeColor: const Color(0xFFFF9500),
      label: l10n.toolManagement,
    ),
    _SettingsNavItem(
      category: DesktopSettingsCategory.voice,
      icon: CupertinoIcons.waveform,
      badgeColor: const Color(0xFFFF2D55),
      label: l10n.voiceSettingsTitle,
    ),
    _SettingsNavItem(
      category: DesktopSettingsCategory.phoneLink,
      icon: CupertinoIcons.device_phone_portrait,
      badgeColor: const Color(0xFF30B0C7),
      label: l10n.phoneLinkTitle,
    ),
    _SettingsNavItem(
      category: DesktopSettingsCategory.advanced,
      icon: CupertinoIcons.info_circle,
      badgeColor: const Color(0xFF8E8E93),
      label: l10n.notificationsDataAbout,
    ),
  ];

  Widget _buildDetailScreen() {
    switch (_selected) {
      case DesktopSettingsCategory.providers:
        return const ProvidersModelsScreen(
          key: ValueKey('providers'),
          embedded: true,
        );
      case DesktopSettingsCategory.conversation:
        return const ConversationSettingsScreen(
          key: ValueKey('conversation'),
          embedded: true,
        );
      case DesktopSettingsCategory.appearance:
        return const AppearanceSettingsScreen(
          key: ValueKey('appearance'),
          embedded: true,
        );
      case DesktopSettingsCategory.profile:
        return const UserProfileScreen(
          key: ValueKey('profile'),
          embedded: true,
        );
      case DesktopSettingsCategory.tools:
        return const ToolManagementScreen(
          key: ValueKey('tools'),
          embedded: true,
        );
      case DesktopSettingsCategory.voice:
        return const VoiceSettingsScreen(
          key: ValueKey('voice'),
          embedded: true,
        );
      case DesktopSettingsCategory.phoneLink:
        return const PhoneLinkScreen(
          key: ValueKey('phone_link'),
          embedded: true,
        );
      case DesktopSettingsCategory.advanced:
        return const AdvancedSettingsScreen(
          key: ValueKey('advanced'),
          embedded: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = _buildNavItems(l10n);
    final reduced = SwiftMotion.reduced(context);
    final isDark = SwiftColors.isDark(context);

    final sidebarInner = SafeArea(
      right: false,
      top: !widget.inModal,
      bottom: !widget.inModal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              widget.inModal ? 16 : 12,
              widget.inModal ? 16 : 12,
              14,
              10,
            ),
            child: Row(
              children: [
                if (!widget.inModal) ...[
                  SwiftButton(
                    icon: CupertinoIcons.back,
                    iconSize: 18,
                    compact: true,
                    tintColor: SwiftColors.accent(context),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    l10n.settings,
                    style: SwiftTypography.title2(context).copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 14),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final selected = item.category == _selected;
                final selectedBg = isDark
                    ? SwiftColors.accent(context).withValues(alpha: 0.24)
                    : SwiftColors.accent(context).withValues(alpha: 0.14);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: SwiftPressable(
                    onPressed: () {
                      if (_selected != item.category) {
                        setState(() => _selected = item.category);
                      }
                    },
                    radius: 11,
                    pressedScale: 0.98,
                    backgroundColor:
                        selected ? selectedBg : CupertinoColors.transparent,
                    hoverColor:
                        selected ? selectedBg : SwiftColors.hoverFill(context),
                    borderSide: selected
                        ? BorderSide(
                            color: SwiftColors.accent(context)
                                .withValues(alpha: isDark ? 0.36 : 0.22),
                            width: 0.5,
                          )
                        : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: SwiftShape.decoration(
                            radius: 7.5,
                            color: item.badgeColor,
                            shadows: [
                              BoxShadow(
                                color: item.badgeColor.withValues(alpha: 0.28),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            item.icon,
                            size: 14,
                            color: CupertinoColors.white,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwiftTypography.subheadline(
                              context,
                              color: selected
                                  ? SwiftColors.accent(context)
                                  : SwiftColors.label(context),
                              weight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );

    /*
     * 原生 macOS 系统设置标准分栏结构：
     * 左侧导航栏承接整窗 Liquid Glass 透底材质；右侧详情页使用纯净实心分组画布，
     * 避免在一大块透明玻璃上突兀漂浮白色卡片块。
     */
    final body = Row(
      children: [
        if (widget.inModal)
          SizedBox(
            width: 232,
            child: ColoredBox(
              color: isDark
                  ? const Color(0xFF14151B).withValues(alpha: 0.28)
                  : const Color(0xFFFFFFFF).withValues(alpha: 0.22),
              child: sidebarInner,
            ),
          )
        else
          Container(
            width: 228,
            color: SwiftColors.sidebarOpaque(context),
            child: sidebarInner,
          ),
        Container(
          width: 0.5,
          color: SwiftColors.hairline(context),
        ),
        Expanded(
          child: SwiftGlassScope(
            enabled: false,
            child: ColoredBox(
              color: SwiftColors.groupedCanvas(context),
              child: AnimatedSwitcher(
                duration: reduced
                    ? SwiftMotion.reducedDuration
                    : const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
                child: _buildDetailScreen(),
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.inModal) {
      return body;
    }

    return CupertinoPageScaffold(
      backgroundColor: SwiftColors.groupedCanvas(context),
      child: body,
    );
  }
}
