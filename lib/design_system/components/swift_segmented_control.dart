import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/swift_haptics.dart';
import '../motion/swift_spring.dart';
import '../tokens/swift_shape.dart';
import '../tokens/swift_tokens.dart';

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

/// SwiftUI Picker(.segmented) 物理弹簧滑动分段控制器。
///
/// 选中胶囊通过 `SwiftSpring.snappy` 真实物理仿真在各选项之间连续滑动，
/// 支持同心超椭圆圆角与桌面端未选中项 Hover 轻高亮。
class SwiftSegmentedControl<T> extends StatefulWidget {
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
    this.radius = 10,
  });

  @override
  State<SwiftSegmentedControl<T>> createState() =>
      _SwiftSegmentedControlState<T>();
}

class _SwiftSegmentedControlState<T> extends State<SwiftSegmentedControl<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideController;
  int? _hoveredIndex;

  int get _selectedIndex {
    if (widget.selected == null) return -1;
    return widget.items.indexWhere((item) => item.value == widget.selected);
  }

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController.unbounded(
      vsync: this,
      value: _selectedIndex < 0 ? 0.0 : _selectedIndex.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant SwiftSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final idx = _selectedIndex;
    if (idx < 0) return;
    final newIndex = idx.toDouble();
    if (oldWidget.selected == null) {
      _slideController.value = newIndex;
    } else if ((_slideController.value - newIndex).abs() > 1e-4) {
      _slideController.animateSpringTo(
        newIndex,
        spring: SwiftSpring.snappy,
        reducedMotion: SwiftMotion.reduced(context),
      );
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final isDark = SwiftColors.isDark(context);
    const double inset = 2.5;
    final innerRadius = SwiftRadius.concentric(widget.radius, inset);
    final count = widget.items.length;

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(inset),
      decoration: SwiftShape.decoration(
        radius: widget.radius,
        color: SwiftColors.fill(context),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / count;
          final segmentHeight = constraints.maxHeight;

          return Stack(
            children: [
              // 连续弹簧滑动的选中胶囊
              if (_selectedIndex >= 0)
                AnimatedBuilder(
                animation: _slideController,
                builder: (context, child) {
                  final clampedIndex = _slideController.value.clamp(
                    -0.12,
                    count - 0.88,
                  );
                  return Positioned(
                    left: clampedIndex * segmentWidth,
                    top: 0,
                    width: segmentWidth,
                    height: segmentHeight,
                    child: child!,
                  );
                },
                child: DecoratedBox(
                  decoration: SwiftShape.decoration(
                    radius: innerRadius,
                    color: isDark
                        ? const Color(0xFF32323A)
                        : const Color(0xFFFFFFFF),
                    side: BorderSide(
                      color: isDark
                          ? SwiftColors.specularRim(context)
                          : const Color(0xFF000000).withValues(alpha: 0.05),
                      width: 0.5,
                    ),
                    shadows: [
                      BoxShadow(
                        color: const Color(0xFF000000)
                            .withValues(alpha: isDark ? 0.28 : 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              // 各分段的交互热区与文本
              Row(
                children: [
                  for (int i = 0; i < count; i++)
                    Expanded(
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => setState(() => _hoveredIndex = i),
                        onExit: (_) {
                          if (_hoveredIndex == i) {
                            setState(() => _hoveredIndex = null);
                          }
                        },
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            final target = widget.items[i].value;
                            if (target != widget.selected) {
                              SwiftHaptics.selection();
                              widget.onChanged(target);
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            alignment: Alignment.center,
                            decoration: SwiftShape.decoration(
                              radius: innerRadius,
                              color: _hoveredIndex == i && i != _selectedIndex
                                  ? SwiftColors.hoverFill(context)
                                  : CupertinoColors.transparent,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (widget.items[i].icon != null) ...[
                                  Icon(
                                    widget.items[i].icon,
                                    size: 13.5,
                                    color: i == _selectedIndex
                                        ? SwiftColors.label(context)
                                        : SwiftColors.labelSecondary(context),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Flexible(
                                  child: AnimatedDefaultTextStyle(
                                    duration: const Duration(milliseconds: 140),
                                    style: SwiftTypography.subheadline(
                                      context,
                                      color: i == _selectedIndex
                                          ? SwiftColors.label(context)
                                          : SwiftColors.labelSecondary(context),
                                      weight: i == _selectedIndex
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ).copyWith(fontSize: 13),
                                    child: Text(
                                      widget.items[i].label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
