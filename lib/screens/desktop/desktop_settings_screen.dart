import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../advanced_settings_screen.dart';
import '../appearance_settings_screen.dart';
import '../conversation_settings_screen.dart';
import '../providers_models_screen.dart';
import '../tool_management_screen.dart';
import '../user_profile_screen.dart';

/// 桌面端统一设置分组枚举
enum DesktopSettingsCategory {
  providers,
  conversation,
  appearance,
  profile,
  tools,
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

  /// 是否以内嵌于 `showSwiftModalWindow` 模态窗口的方式展示。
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

    final body = Row(
      children: [
        Container(
          width: 228,
          color: widget.inModal
              ? SwiftColors.sidebarOpaque(context).withValues(alpha: 0.34)
              : SwiftColors.sidebarOpaque(context),
          child: SafeArea(
            right: false,
            top: !widget.inModal,
            bottom: !widget.inModal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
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
                          style: SwiftTypography.headline(context),
                        ),
                      ),
                      if (widget.inModal)
                        SwiftButton(
                          icon: CupertinoIcons.xmark,
                          iconSize: 13.5,
                          compact: true,
                          style: SwiftButtonStyle.glass,
                          radius: SwiftRadius.pill,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final selected = item.category == _selected;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: SwiftPressable(
                          onPressed: () {
                            if (_selected != item.category) {
                              setState(() => _selected = item.category);
                            }
                          },
                          radius: SwiftRadius.xs,
                          pressedScale: 0.98,
                          backgroundColor: selected
                              ? SwiftColors.accent(context)
                              : CupertinoColors.transparent,
                          hoverColor: selected
                              ? SwiftColors.accent(context)
                              : SwiftColors.hoverFill(context),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: SwiftShape.decoration(
                                  radius: 6.5,
                                  color: selected
                                      ? CupertinoColors.white.withValues(
                                          alpha: 0.22,
                                        )
                                      : item.badgeColor,
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 13.5,
                                  color: CupertinoColors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SwiftTypography.subheadline(
                                    context,
                                    color: selected
                                        ? CupertinoColors.white
                                        : SwiftColors.label(context),
                                    weight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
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
          ),
        ),
        Container(
          width: 0.5,
          color: SwiftColors.hairline(context),
        ),
        Expanded(
          child: ColoredBox(
            color: widget.inModal
                ? SwiftColors.groupedCanvas(context).withValues(alpha: 0.44)
                : SwiftColors.groupedCanvas(context),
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
