import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';

/// 设置页面操作按钮组件（SwiftUI 行交互 + 语义强调/危险态 + 触觉反馈）。
class SettingsActionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isDestructive;
  final String? subtitle;
  final Widget? trailing;

  const SettingsActionTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;
    final accentColor = isDestructive
        ? SwiftColors.red(context)
        : (isEnabled
            ? SwiftColors.accent(context)
            : SwiftColors.labelTertiary(context));
    final titleColor = isDestructive
        ? SwiftColors.red(context)
        : (isEnabled
            ? SwiftColors.label(context)
            : SwiftColors.labelTertiary(context));

    return SwiftPressable(
      onPressed: onTap,
      pressedScale: 0.992,
      radius: 0,
      enableHaptic: true,
      hoverColor: isDestructive
          ? SwiftColors.red(context).withValues(alpha: 0.08)
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 19, color: accentColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SwiftTypography.body(context, color: titleColor)
                      .copyWith(fontSize: 15.5, height: 1.32),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: SwiftTypography.footnote(
                      context,
                      color: isEnabled
                          ? SwiftColors.labelSecondary(context)
                          : SwiftColors.labelTertiary(context),
                    ).copyWith(fontSize: 12.5),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ??
              Icon(
                CupertinoIcons.chevron_right,
                size: 15,
                color: SwiftColors.labelTertiary(context),
              ),
        ],
      ),
    );
  }
}
