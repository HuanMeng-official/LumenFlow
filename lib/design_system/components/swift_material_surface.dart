import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../tokens/swift_tokens.dart';

/// Apple 风格半透明材质容器（超椭圆裁切 + 按需 BackdropFilter + 0.5px 镜面高光内描边 + 柔光阴影）。
class SwiftMaterialSurface extends StatelessWidget {
  final Widget child;
  final SwiftMaterialTier tier;
  final double radius;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool enableBlur;
  final bool showBorder;
  final bool showShadow;
  final Color? colorOverride;
  final Color? borderColorOverride;
  final double borderWidth;

  const SwiftMaterialSurface({
    super.key,
    required this.child,
    this.tier = SwiftMaterialTier.regular,
    this.radius = SwiftRadius.md,
    this.borderRadius,
    this.padding,
    this.margin,
    this.enableBlur = true,
    this.showBorder = true,
    this.showShadow = false,
    this.colorOverride,
    this.borderColorOverride,
    this.borderWidth = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(radius);
    final fillColor = colorOverride ??
        (enableBlur
            ? SwiftColors.materialFill(context, tier)
            : (tier == SwiftMaterialTier.sidebar
                ? SwiftColors.sidebarOpaque(context)
                : SwiftColors.elevatedOpaque(context)));
    final borderColor = borderColorOverride ??
        (isDark
            ? SwiftColors.specularRim(context)
            : SwiftColors.hairline(context));

    final sigma = SwiftColors.materialBlurSigma(context, tier);

    Widget inner = Container(
      padding: padding,
      decoration: ShapeDecoration(
        color: fillColor,
        shape: RoundedSuperellipseBorder(
          borderRadius: effectiveBorderRadius,
          side: showBorder
              ? BorderSide(color: borderColor, width: borderWidth)
              : BorderSide.none,
        ),
      ),
      child: child,
    );

    if (enableBlur && sigma > 0) {
      inner = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: inner,
      );
    }

    Widget clipped = ClipRSuperellipse(
      borderRadius: effectiveBorderRadius,
      child: inner,
    );

    if (showShadow) {
      clipped = DecoratedBox(
        decoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(
            borderRadius: effectiveBorderRadius,
          ),
          shadows: [
            BoxShadow(
              color: SwiftColors.ambientShadow(context),
              blurRadius: isDark ? 32 : 24,
              spreadRadius: isDark ? -2 : -4,
              offset: const Offset(0, 10),
            ),
            if (!isDark)
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: clipped,
      );
    }

    if (margin != null) {
      return Padding(padding: margin!, child: clipped);
    }
    return clipped;
  }
}
