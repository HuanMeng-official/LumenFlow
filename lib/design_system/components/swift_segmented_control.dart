import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/swift_haptics.dart';
import '../tokens/swift_tokens.dart';
import 'swift_material_surface.dart';

/// 分段控件单项描述
class SwiftSegmentItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const SwiftSegmentItem({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// iOS 27 Liquid Glass 分段控制器（底层委托至 `liquid_glass_widgets` `GlassSegmentedControl`）。
///
/// 支持拖拽滑动切换、真实果冻形变物理指示器与按压抬升折射透镜。
class SwiftSegmentedControl<T> extends StatelessWidget {
  final List<SwiftSegmentItem<T>> items;
  final T? selected;
  final ValueChanged<T> onChanged;
  final double height;
  final double radius;

  const SwiftSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.height = 34,
    this.radius = GlassDefaults.capsuleRadius,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final idx = selected == null
        ? -1
        : items.indexWhere((item) => item.value == selected);
    final selectedIndex = idx < 0 ? 0 : idx;

    return GlassSegmentedControl(
      segments: [
        for (final item in items)
          GlassSegment(
            icon: item.icon != null ? Icon(item.icon, size: 14) : null,
            label: item.label,
          ),
      ],
      selectedIndex: selectedIndex,
      onSegmentSelected: (newIndex) {
        if (newIndex >= 0 && newIndex < items.length) {
          final target = items[newIndex].value;
          if (target != selected) {
            SwiftHaptics.selection();
            onChanged(target);
          }
        }
      },
      height: height,
      borderRadius: radius >= 900 ? GlassDefaults.capsuleRadius : radius,
      useOwnLayer: true,
      quality: resolveSwiftGlassQuality(
        context,
        desired: GlassQuality.standard,
      ),
      selectedTextStyle: SwiftTypography.subheadline(
        context,
        color: SwiftColors.label(context),
        weight: FontWeight.w600,
      ).copyWith(fontSize: 13),
      unselectedTextStyle: SwiftTypography.subheadline(
        context,
        color: SwiftColors.labelSecondary(context),
        weight: FontWeight.w500,
      ).copyWith(fontSize: 13),
    );
  }
}
