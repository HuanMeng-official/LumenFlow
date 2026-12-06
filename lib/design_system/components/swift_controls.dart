import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/swift_haptics.dart';
import '../motion/swift_spring.dart';
import '../tokens/swift_tokens.dart';

/// 原生 SwiftUI `Toggle` 物理弹簧开关。
///
/// 还原 iOS / macOS 开关的关键手感：
/// 1. 按住时白色圆形 Thumb 横向轻微拉伸（Press Stretch）；
/// 2. 切换位置使用 `SwiftSpring.snappy` 弹簧驱动，支持拖拽越过中线触发；
/// 3. 移动端附带轻触觉反馈。
class SwiftToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;
  final String? semanticLabel;

  const SwiftToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.semanticLabel,
  });

  @override
  State<SwiftToggle> createState() => _SwiftToggleState();
}

class _SwiftToggleState extends State<SwiftToggle>
    with TickerProviderStateMixin {
  late final AnimationController _positionController;
  late final AnimationController _stretchController;
  bool _dragging = false;

  static const double _width = 48;
  static const double _height = 28;
  static const double _padding = 2.5;
  static const double _thumbBase = _height - _padding * 2;
  static const double _stretchExtra = 5.0;

  bool get _enabled => widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _positionController = AnimationController.unbounded(
      vsync: this,
      value: widget.value ? 1.0 : 0.0,
    );
    _stretchController = AnimationController.unbounded(
      vsync: this,
      value: 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant SwiftToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_dragging) {
      _positionController.animateSpringTo(
        widget.value ? 1.0 : 0.0,
        spring: SwiftSpring.snappy,
        reducedMotion: SwiftMotion.reduced(context),
      );
    }
  }

  @override
  void dispose() {
    _positionController.dispose();
    _stretchController.dispose();
    super.dispose();
  }

  void _setStretched(bool stretched) {
    _stretchController.animateSpringTo(
      stretched ? 1.0 : 0.0,
      spring: SwiftSpring.snappy,
      reducedMotion: SwiftMotion.reduced(context),
    );
  }

  void _toggle() {
    if (!_enabled) return;
    SwiftHaptics.light();
    widget.onChanged!(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final activeTrack = widget.activeColor ?? SwiftColors.green(context);
    final inactiveTrack = isDark
        ? const Color(0xFF39393D)
        : const Color(0xFFE5E5EA);

    return Semantics(
      toggled: widget.value,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => _setStretched(true) : null,
          onTapCancel: _enabled ? () => _setStretched(false) : null,
          onTapUp: _enabled ? (_) => _setStretched(false) : null,
          onTap: _enabled ? _toggle : null,
          onHorizontalDragStart: _enabled
              ? (_) {
                  _dragging = true;
                  _setStretched(true);
                }
              : null,
          onHorizontalDragUpdate: _enabled
              ? (details) {
                  final travel = _width - _padding * 2 - _thumbBase;
                  final next = (_positionController.value +
                          details.delta.dx / travel)
                      .clamp(0.0, 1.0);
                  _positionController.value = next;
                }
              : null,
          onHorizontalDragEnd: _enabled
              ? (details) {
                  _dragging = false;
                  _setStretched(false);
                  final velocity = details.primaryVelocity ?? 0;
                  final bool target;
                  if (velocity.abs() > 160) {
                    target = velocity > 0;
                  } else {
                    target = _positionController.value >= 0.5;
                  }
                  _positionController.animateSpringTo(
                    target ? 1.0 : 0.0,
                    spring: SwiftSpring.snappy,
                    reducedMotion: SwiftMotion.reduced(context),
                  );
                  if (target != widget.value) {
                    SwiftHaptics.light();
                    widget.onChanged!(target);
                  }
                }
              : null,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 140),
            opacity: _enabled ? 1.0 : 0.45,
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _positionController,
                _stretchController,
              ]),
              builder: (context, _) {
                final pos = _positionController.value.clamp(0.0, 1.0);
                final stretch = _stretchController.value.clamp(0.0, 1.0);
                final trackColor = Color.lerp(inactiveTrack, activeTrack, pos)!;
                final thumbWidth = _thumbBase + _stretchExtra * stretch;
                final travel = _width - _padding * 2 - thumbWidth;
                final left = _padding + travel * pos;

                return Container(
                  width: _width,
                  height: _height,
                  decoration: BoxDecoration(
                    color: trackColor,
                    borderRadius: BorderRadius.circular(_height / 2),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: left,
                        top: _padding,
                        width: thumbWidth,
                        height: _thumbBase,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: CupertinoColors.white,
                            borderRadius: BorderRadius.circular(_thumbBase / 2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF000000)
                                    .withValues(alpha: 0.16),
                                blurRadius: 4,
                                offset: const Offset(0, 1.5),
                              ),
                              BoxShadow(
                                color: const Color(0xFF000000)
                                    .withValues(alpha: 0.06),
                                blurRadius: 1,
                                offset: const Offset(0, 0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// 原生 SwiftUI `Slider` 物理交互滑块。
///
/// 拖拽时轨道微妙增粗、Thumb 弹簧轻弹放大，两端触达时触发轻震动。
class SwiftSlider extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final Color? activeColor;

  const SwiftSlider({
    super.key,
    required this.value,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    required this.onChanged,
    this.onChangeEnd,
    this.activeColor,
  });

  @override
  State<SwiftSlider> createState() => _SwiftSliderState();
}

class _SwiftSliderState extends State<SwiftSlider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _activeController;
  bool _atEdge = false;

  bool get _enabled => widget.onChanged != null && widget.max > widget.min;

  @override
  void initState() {
    super.initState();
    _activeController = AnimationController.unbounded(vsync: this, value: 0.0);
  }

  @override
  void dispose() {
    _activeController.dispose();
    super.dispose();
  }

  void _setActive(bool active) {
    _activeController.animateSpringTo(
      active ? 1.0 : 0.0,
      spring: SwiftSpring.snappy,
      reducedMotion: SwiftMotion.reduced(context),
    );
  }

  double _snap(double normalized) {
    final clamped = normalized.clamp(0.0, 1.0);
    if (widget.divisions != null && widget.divisions! > 0) {
      final step = (clamped * widget.divisions!).round() / widget.divisions!;
      return widget.min + step * (widget.max - widget.min);
    }
    return widget.min + clamped * (widget.max - widget.min);
  }

  void _updateFromLocalDx(double dx, double width) {
    if (!_enabled || width <= 0) return;
    const thumbPad = 12.0;
    final usable = (width - thumbPad * 2).clamp(1.0, double.infinity);
    final normalized = ((dx - thumbPad) / usable).clamp(0.0, 1.0);
    final nextValue = _snap(normalized);

    final nowAtEdge = normalized <= 0.0 || normalized >= 1.0;
    if (nowAtEdge && !_atEdge) {
      SwiftHaptics.selection();
    }
    _atEdge = nowAtEdge;

    if ((nextValue - widget.value).abs() > 1e-6) {
      if (widget.divisions != null) {
        SwiftHaptics.selection();
      }
      widget.onChanged!(nextValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final normalized = widget.max > widget.min
        ? ((widget.value - widget.min) / (widget.max - widget.min))
            .clamp(0.0, 1.0)
        : 0.0;
    final activeColor = widget.activeColor ?? SwiftColors.accent(context);
    final trackBg = SwiftColors.fill(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 200.0;
        const thumbPad = 12.0;
        final usable = (width - thumbPad * 2).clamp(1.0, double.infinity);

        return MouseRegion(
          cursor: _enabled ? SystemMouseCursors.grab : SystemMouseCursors.basic,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _enabled
                ? (d) {
                    _setActive(true);
                    _updateFromLocalDx(d.localPosition.dx, width);
                  }
                : null,
            onTapUp: _enabled
                ? (_) {
                    _setActive(false);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            onHorizontalDragStart: _enabled
                ? (d) {
                    _setActive(true);
                    _updateFromLocalDx(d.localPosition.dx, width);
                  }
                : null,
            onHorizontalDragUpdate: _enabled
                ? (d) => _updateFromLocalDx(d.localPosition.dx, width)
                : null,
            onHorizontalDragEnd: _enabled
                ? (_) {
                    _setActive(false);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 140),
              opacity: _enabled ? 1.0 : 0.45,
              child: SizedBox(
                height: 32,
                width: width,
                child: AnimatedBuilder(
                  animation: _activeController,
                  builder: (context, _) {
                    final a = _activeController.value.clamp(0.0, 1.0);
                    final trackHeight = 4.0 + 2.5 * a;
                    final thumbSize = 20.0 + 3.0 * a;
                    final thumbCenterX = thumbPad + usable * normalized;

                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        // 底层轨道
                        Positioned(
                          left: thumbPad,
                          right: thumbPad,
                          child: Container(
                            height: trackHeight,
                            decoration: BoxDecoration(
                              color: trackBg,
                              borderRadius:
                                  BorderRadius.circular(trackHeight / 2),
                            ),
                          ),
                        ),
                        // 激活轨道
                        Positioned(
                          left: thumbPad,
                          width: usable * normalized,
                          child: Container(
                            height: trackHeight,
                            decoration: BoxDecoration(
                              color: activeColor,
                              borderRadius:
                                  BorderRadius.circular(trackHeight / 2),
                            ),
                          ),
                        ),
                        // 圆形滑钮
                        Positioned(
                          left: thumbCenterX - thumbSize / 2,
                          child: Container(
                            width: thumbSize,
                            height: thumbSize,
                            decoration: BoxDecoration(
                              color: CupertinoColors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF000000)
                                    .withValues(alpha: 0.06),
                                width: 0.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF000000)
                                      .withValues(alpha: 0.16 + 0.06 * a),
                                  blurRadius: 6 + 4 * a,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
