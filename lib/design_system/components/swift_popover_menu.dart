import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/swift_haptics.dart';
import '../motion/swift_spring.dart';
import '../tokens/swift_tokens.dart';
import 'swift_material_surface.dart';
import 'swift_pressable.dart';

/// SwiftUI Popover 菜单项定义。
class SwiftPopoverItem {
  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final bool isDestructive;
  final bool isDividerBefore;
  final VoidCallback onTap;

  const SwiftPopoverItem({
    required this.label,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.selected = false,
    this.isDestructive = false,
    this.isDividerBefore = false,
  });
}

/// 从锚点位置物理弹簧展开的 macOS / iPadOS 风格半透明 Popover 菜单。
///
/// 相比 showCupertinoDialog 的硬弹出：
/// 1. 自动根据锚点方向计算 Alignment 缩放原点，使用 SwiftSpring.snappy 弹性展开；
/// 2. 磨砂材质 + 0.5px 顶部高光内描边 + 柔光外阴影；
/// 3. 悬停高亮胶囊带柔和过渡，支持 Esc 关闭。
Future<void> showSwiftPopoverMenu({
  required BuildContext anchorContext,
  required List<SwiftPopoverItem> items,
  double width = 240,
  bool alignRight = false,
  bool preferAbove = false,
}) async {
  final renderBox = anchorContext.findRenderObject() as RenderBox?;
  final overlayBox =
      Overlay.of(anchorContext).context.findRenderObject() as RenderBox?;
  if (renderBox == null || overlayBox == null) return;

  final offset = renderBox.localToGlobal(Offset.zero, ancestor: overlayBox);
  final anchorSize = renderBox.size;
  final screenSize = overlayBox.size;

  final rawLeft =
      alignRight ? offset.dx + anchorSize.width - width : offset.dx;
  final left = rawLeft.clamp(
    12.0,
    (screenSize.width - width - 12.0).clamp(12.0, double.infinity),
  );
  final spaceBelow = screenSize.height - (offset.dy + anchorSize.height + 12);
  final openAbove = preferAbove || (spaceBelow < 200 && offset.dy > spaceBelow);
  final top = (offset.dy + anchorSize.height + 6).clamp(
    12.0,
    (screenSize.height - 160.0).clamp(12.0, double.infinity),
  );
  final bottom = (screenSize.height - offset.dy + 6).clamp(
    12.0,
    (screenSize.height - 160.0).clamp(12.0, double.infinity),
  );
  final maxHeight = openAbove
      ? (offset.dy - 24).clamp(120.0, 400.0)
      : (screenSize.height - top - 24).clamp(120.0, 400.0);

  // 计算与锚点对齐的缩放原点
  final anchorCenterX = offset.dx + anchorSize.width / 2;
  final alignX = (((anchorCenterX - left) / width) * 2 - 1).clamp(-0.9, 0.9);
  final origin = Alignment(alignX, openAbove ? 1.0 : -1.0);

  await Navigator.of(anchorContext, rootNavigator: false).push<void>(
    _SwiftPopoverRoute(
      left: left,
      top: openAbove ? null : top,
      bottom: openAbove ? bottom : null,
      width: width,
      maxHeight: maxHeight,
      origin: origin,
      items: items,
    ),
  );
}

class _SwiftPopoverRoute extends PopupRoute<void> {
  final double left;
  final double? top;
  final double? bottom;
  final double width;
  final double maxHeight;
  final Alignment origin;
  final List<SwiftPopoverItem> items;

  _SwiftPopoverRoute({
    required this.left,
    required this.top,
    required this.bottom,
    required this.width,
    required this.maxHeight,
    required this.origin,
    required this.items,
  });

  @override
  Color? get barrierColor => CupertinoColors.black.withValues(alpha: 0.01);

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => 'Dismiss menu';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 240);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 160);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _SwiftPopoverOverlay(
      left: left,
      top: top,
      bottom: bottom,
      width: width,
      maxHeight: maxHeight,
      origin: origin,
      items: items,
      routeAnimation: animation,
    );
  }
}

class _SwiftPopoverOverlay extends StatefulWidget {
  final double left;
  final double? top;
  final double? bottom;
  final double width;
  final double maxHeight;
  final Alignment origin;
  final List<SwiftPopoverItem> items;
  final Animation<double> routeAnimation;

  const _SwiftPopoverOverlay({
    required this.left,
    required this.top,
    required this.bottom,
    required this.width,
    required this.maxHeight,
    required this.origin,
    required this.items,
    required this.routeAnimation,
  });

  @override
  State<_SwiftPopoverOverlay> createState() => _SwiftPopoverOverlayState();
}

class _SwiftPopoverOverlayState extends State<_SwiftPopoverOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _springController;

  @override
  void initState() {
    super.initState();
    _springController = AnimationController.unbounded(vsync: this, value: 0.0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _springController.animateSpringTo(
        1.0,
        spring: SwiftSpring.snappy,
        reducedMotion: SwiftMotion.reduced(context),
      );
    });
  }

  @override
  void dispose() {
    _springController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double outerRadius = 22;
    const double outerPad = 6;
    final innerRadius = SwiftRadius.concentric(outerRadius, outerPad);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            Positioned(
              left: widget.left,
              top: widget.top,
              bottom: widget.bottom,
              width: widget.width,
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _springController,
                  widget.routeAnimation,
                ]),
                builder: (context, child) {
                  final routeVal = widget.routeAnimation.value;
                  final isDismissing =
                      widget.routeAnimation.status == AnimationStatus.reverse;
                  final progress = isDismissing
                      ? Curves.easeIn.transform(routeVal)
                      : _springController.value;
                  final scale = 0.90 + 0.10 * progress;

                  return Transform.scale(
                    scale: scale,
                    alignment: widget.origin,
                    child: child,
                  );
                },
                child: GlassMaterializeTransition(
                  animation: widget.routeAnimation,
                  alignment: widget.origin,
                  scaleFrom: 1.0,
                  contentSigma: 4.0,
                  child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: widget.maxHeight),
                  child: SwiftMaterialSurface(
                    tier: SwiftMaterialTier.elevated,
                    radius: outerRadius,
                    padding: const EdgeInsets.all(outerPad),
                    showShadow: true,
                    child: SwiftGlassScope(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final item in widget.items) ...[
                              if (item.isDividerBefore)
                                Container(
                                  height: 0.5,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  color: SwiftColors.hairline(context),
                                ),
                              _SwiftPopoverRow(
                                item: item,
                                radius: innerRadius,
                                onSelect: () {
                                  SwiftHaptics.selection();
                                  Navigator.of(context).pop();
                                  item.onTap();
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwiftPopoverRow extends StatelessWidget {
  final SwiftPopoverItem item;
  final double radius;
  final VoidCallback onSelect;

  const _SwiftPopoverRow({
    required this.item,
    required this.radius,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final fg = item.isDestructive
        ? SwiftColors.red(context)
        : item.selected
            ? SwiftColors.accent(context)
            : SwiftColors.label(context);

    final baseBg =
        item.selected ? SwiftColors.accentFill(context) : CupertinoColors.transparent;
    final hoverBg = item.isDestructive
        ? SwiftColors.red(context).withValues(alpha: 0.12)
        : (item.selected
            ? SwiftColors.accentFill(context)
            : SwiftColors.hoverFill(context));

    return SwiftPressable(
      onPressed: onSelect,
      radius: radius,
      pressedScale: 0.975,
      backgroundColor: baseBg,
      hoverColor: hoverBg,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8.5),
      child: Row(
        children: [
          if (item.icon != null) ...[
            Icon(item.icon, size: 15.5, color: fg),
            const SizedBox(width: 9),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwiftTypography.subheadline(
                    context,
                    color: fg,
                    weight: item.selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                if (item.subtitle != null && item.subtitle!.isNotEmpty)
                  Text(
                    item.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SwiftTypography.caption(context),
                  ),
              ],
            ),
          ),
          if (item.selected) ...[
            const SizedBox(width: 6),
            Icon(
              CupertinoIcons.checkmark,
              size: 14,
              color: SwiftColors.accent(context),
            ),
          ],
        ],
      ),
    );
  }
}
