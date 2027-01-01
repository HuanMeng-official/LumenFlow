import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/haptics.dart';
import '../tokens/tokens.dart';
import 'surface.dart';

/// 分段控件单项描述
class AppSegmentItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const AppSegmentItem({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// iOS 27 Liquid Glass 分段控制器（底层委托至 liquid_glass_widgets GlassSegmentedControl）。
///
/// 支持拖拽滑动切换、真实果冻形变物理指示器与按压抬升折射透镜。
class AppSegmentedControl<T> extends StatelessWidget {
  final List<AppSegmentItem<T>> items;
  final T? selected;
  final ValueChanged<T> onChanged;
  final double height;
  final double radius;

  const AppSegmentedControl({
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

    // 未选择任何项（selected == null）时直接渲染中性未选中胶囊，避免被强行映射到索引 0
    // 导致第 0 项看似已选中且点击无响应。
    if (idx < 0) {
      final isDark = AppColors.isDark(context);
      final effectiveRadius = radius >= 900 ? height / 2 : radius;
      return SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: isDark
                ? const Color(0x22FFFFFF)
                : const Color(0x120F172A),
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(effectiveRadius),
              side: BorderSide(
                color: isDark
                    ? const Color(0x26FFFFFF)
                    : const Color(0x1A0F172A),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              for (final item in items)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      AppHaptics.selection();
                      onChanged(item.value);
                    },
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.icon != null) ...[
                            Icon(
                              item.icon,
                              size: 14,
                              color: AppColors.labelSecondary(context),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.subheadline(
                              context,
                              color: AppColors.labelSecondary(context),
                              weight: FontWeight.w500,
                            ).copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final hasIconAndLabel = items.any(
      (item) => item.icon != null && item.label.isNotEmpty,
    );
    final effectiveHeight = hasIconAndLabel && height < 42 ? 42.0 : height;

    return GlassSegmentedControl(
      segments: [
        for (final item in items)
          GlassSegment(
            icon: item.icon != null ? Icon(item.icon, size: 14) : null,
            label: item.label,
          ),
      ],
      selectedIndex: idx,
      onSegmentSelected: (newIndex) {
        if (newIndex >= 0 && newIndex < items.length) {
          final target = items[newIndex].value;
          if (target != selected) {
            AppHaptics.selection();
            onChanged(target);
          }
        }
      },
      height: effectiveHeight,
      borderRadius: radius >= 900 ? GlassDefaults.capsuleRadius : radius,
      useOwnLayer: true,
      quality: resolveAppGlassQuality(
        context,
        desired: GlassQuality.standard,
      ),
      selectedTextStyle: AppTypography.subheadline(
        context,
        color: AppColors.label(context),
        weight: FontWeight.w600,
      ).copyWith(fontSize: 13),
      unselectedTextStyle: AppTypography.subheadline(
        context,
        color: AppColors.labelSecondary(context),
        weight: FontWeight.w500,
      ).copyWith(fontSize: 13),
    );
  }
}
