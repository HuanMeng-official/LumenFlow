import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/swift_haptics.dart';
import '../motion/swift_spring.dart';
import '../tokens/swift_shape.dart';
import '../tokens/swift_tokens.dart';
import 'swift_pressable.dart';

/// SwiftUI DisclosureGroup 物理弹簧折叠容器。
///
/// 适用于 AI 思考过程（Reasoning）与工具调用（Tool Call）卡片：
/// 展开/收起时同步驱动高度弹簧过渡、内容柔和淡入以及右侧/左侧箭头旋转。
class SwiftDisclosureGroup extends StatefulWidget {
  final bool isExpanded;
  final ValueChanged<bool> onChanged;
  final Widget header;
  final Widget? content;
  final WidgetBuilder? contentBuilder;
  final double radius;
  final Color? backgroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry headerPadding;
  final EdgeInsetsGeometry contentPadding;
  final bool showChevron;
  final bool chevronOnLeading;

  const SwiftDisclosureGroup({
    super.key,
    required this.isExpanded,
    required this.onChanged,
    required this.header,
    this.content,
    this.contentBuilder,
    this.radius = SwiftRadius.sm,
    this.backgroundColor,
    this.borderColor,
    this.headerPadding =
        const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    this.contentPadding = const EdgeInsets.fromLTRB(12, 0, 12, 12),
    this.showChevron = true,
    this.chevronOnLeading = false,
  }) : assert(
         content != null || contentBuilder != null,
         'Either content or contentBuilder must be provided.',
       );

  @override
  State<SwiftDisclosureGroup> createState() => _SwiftDisclosureGroupState();
}

class _SwiftDisclosureGroupState extends State<SwiftDisclosureGroup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late bool _shouldBuildContent;

  @override
  void initState() {
    super.initState();
    _shouldBuildContent = widget.isExpanded;
    _controller = AnimationController.unbounded(
      vsync: this,
      value: widget.isExpanded ? 1.0 : 0.0,
    )..addListener(_handleAnimationTick);
  }

  void _handleAnimationTick() {
    final visible = widget.isExpanded || _controller.value > 0.001;
    if (visible != _shouldBuildContent && mounted) {
      setState(() {
        _shouldBuildContent = visible;
      });
    }
  }

  @override
  void didUpdateWidget(covariant SwiftDisclosureGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isExpanded != widget.isExpanded) {
      if (widget.isExpanded && !_shouldBuildContent) {
        _shouldBuildContent = true;
      }
      _controller.animateSpringTo(
        widget.isExpanded ? 1.0 : 0.0,
        spring: SwiftSpring.smooth,
        reducedMotion: SwiftMotion.reduced(context),
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleAnimationTick);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final bg = widget.backgroundColor ??
        (isDark
            ? const Color(0xFFFFFFFF).withValues(alpha: 0.06)
            : const Color(0xFFFFFFFF).withValues(alpha: 0.60));
    final border = widget.borderColor ??
        (isDark
            ? const Color(0xFFFFFFFF).withValues(alpha: 0.12)
            : const Color(0xFFFFFFFF).withValues(alpha: 0.85));

    final chevron = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value.clamp(0.0, 1.0);
        return Transform.rotate(
          angle: t * (math.pi / 2),
          child: child,
        );
      },
      child: Icon(
        CupertinoIcons.chevron_right,
        size: 13,
        color: SwiftColors.labelTertiary(context),
      ),
    );

    return DecoratedBox(
      decoration: SwiftShape.decoration(
        radius: widget.radius,
        color: bg,
        side: BorderSide(color: border, width: 0.5),
      ),
      child: SwiftSquircleClip(
        radius: widget.radius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwiftPressable(
              onPressed: () {
                SwiftHaptics.selection();
                widget.onChanged(!widget.isExpanded);
              },
              pressedScale: 0.99,
              radius: widget.radius,
              padding: widget.headerPadding,
              child: Row(
                children: [
                  if (widget.showChevron && widget.chevronOnLeading) ...[
                    chevron,
                    const SizedBox(width: 8),
                  ],
                  Expanded(child: widget.header),
                  if (widget.showChevron && !widget.chevronOnLeading) ...[
                    const SizedBox(width: 8),
                    chevron,
                  ],
                ],
              ),
            ),
            if (_shouldBuildContent)
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final t = _controller.value.clamp(0.0, 1.0);
                  if (t <= 0.001 && !widget.isExpanded) {
                    return const SizedBox.shrink();
                  }
                  if (t >= 0.999 && widget.isExpanded) {
                    return child!;
                  }
                  return ClipRect(
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      heightFactor: t,
                      child: child,
                    ),
                  );
                },
                child: SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: widget.contentPadding,
                    child: widget.content ?? widget.contentBuilder!(context),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
