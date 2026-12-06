import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';

/// 桌面端就地弹出菜单项定义（委托至 LumenSwift `SwiftPopoverItem`）。
class DesktopPopoverItem {
  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final bool isDestructive;
  final bool isDividerBefore;
  final VoidCallback onTap;

  const DesktopPopoverItem({
    required this.label,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.selected = false,
    this.isDestructive = false,
    this.isDividerBefore = false,
  });
}

/// 在触发组件下方就地展开的 macOS 风格物理弹簧 Popover 菜单。
Future<void> showDesktopPopoverMenu({
  required BuildContext anchorContext,
  required List<DesktopPopoverItem> items,
  double width = 236,
  bool alignRight = false,
  bool preferAbove = false,
}) {
  return showSwiftPopoverMenu(
    anchorContext: anchorContext,
    width: width,
    alignRight: alignRight,
    preferAbove: preferAbove,
    items: [
      for (final item in items)
        SwiftPopoverItem(
          label: item.label,
          subtitle: item.subtitle,
          icon: item.icon,
          selected: item.selected,
          isDestructive: item.isDestructive,
          isDividerBefore: item.isDividerBefore,
          onTap: item.onTap,
        ),
    ],
  );
}
