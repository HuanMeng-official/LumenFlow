import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';

/// 设置页面开关组件（采用 `SwiftToggle` 按压拉伸物理弹簧开关 + 整行悬停与点击交互）。
class SettingsSwitchTile extends StatelessWidget {
  final String title;
  final bool value;
  final String? subtitle;
  final ValueChanged<bool> onChanged;

  /// 可选的工具/高级设置按钮：渲染在开关左侧，点击打开该项的详细设置而不触发开关切换。
  final VoidCallback? onSettingsPressed;

  const SettingsSwitchTile({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.onChanged,
    this.onSettingsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SwiftPressable(
      onPressed: () {
        SwiftHaptics.light();
        onChanged(!value);
      },
      pressedScale: 0.995,
      radius: 0,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SwiftTypography.body(context).copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    height: 1.32,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    style: SwiftTypography.footnote(context).copyWith(
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onSettingsPressed != null) ...[
            const SizedBox(width: 8),
            SwiftPressable(
              onPressed: () {
                SwiftHaptics.light();
                onSettingsPressed!();
              },
              radius: SwiftRadius.pill,
              pressedScale: 0.90,
              padding: const EdgeInsets.all(7),
              child: Icon(
                CupertinoIcons.gear,
                size: 18,
                color: SwiftColors.labelSecondary(context),
              ),
            ),
            const SizedBox(width: 6),
          ] else
            const SizedBox(width: 16),
          SwiftToggle(
            value: value,
            onChanged: onChanged,
            semanticLabel: title,
          ),
        ],
      ),
    );
  }
}
