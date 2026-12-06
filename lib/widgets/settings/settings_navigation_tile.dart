import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';

/// 设置页面导航跳转组件（SwiftUI InsetGrouped 行 + 超椭圆彩色徽标 + 悬停按压反馈）。
class SettingsNavigationTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? badgeColor;
  final VoidCallback onTap;

  const SettingsNavigationTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final leading = badgeColor != null
        ? Container(
            width: 28,
            height: 28,
            decoration: SwiftShape.decoration(
              radius: 7.5,
              color: badgeColor,
            ),
            child: Icon(
              icon,
              size: 15.5,
              color: CupertinoColors.white,
            ),
          )
        : Icon(
            icon,
            size: 20,
            color: SwiftColors.accent(context),
          );

    return SwiftPressable(
      onPressed: onTap,
      pressedScale: 0.992,
      radius: 0,
      enableHaptic: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SwiftTypography.body(context).copyWith(
                    fontSize: 15.5,
                    height: 1.32,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SwiftTypography.footnote(context).copyWith(
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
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
