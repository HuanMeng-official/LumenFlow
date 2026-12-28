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
        ? AppColors.red(context)
        : (isEnabled
            ? AppColors.accent(context)
            : AppColors.labelTertiary(context));
    final titleColor = isDestructive
        ? AppColors.red(context)
        : (isEnabled
            ? AppColors.label(context)
            : AppColors.labelTertiary(context));

    return AppPressable(
      onPressed: onTap,
      pressedScale: 0.992,
      radius: 0,
      enableHaptic: true,
      hoverColor: isDestructive
          ? AppColors.red(context).withValues(alpha: 0.08)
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
                  style: AppTypography.body(context, color: titleColor)
                      .copyWith(fontSize: 15.5, height: 1.32),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTypography.footnote(
                      context,
                      color: isEnabled
                          ? AppColors.labelSecondary(context)
                          : AppColors.labelTertiary(context),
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
                color: AppColors.labelTertiary(context),
              ),
        ],
      ),
    );
  }
}
