import 'dart:ui' show ColorFilter, ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../tokens/swift_tokens.dart';

/// 构造 Apple `UIVisualEffectView` 风格的高斯模糊 + 鲜活度（Vibrancy）饱和度提亮滤镜。
///
/// 纯高斯模糊会把底层的文字与彩色元素糊成发灰的一片；叠加约 1.45× 的 Rec.709
/// 饱和度增强后，底层的气泡蓝、语法高亮和图标色彩能通透地透出毛玻璃表面。
ImageFilter buildSwiftGlassFilter(double sigma, {double saturation = 1.45}) {
  final inv = 1.0 - saturation;
  final r = inv * 0.2126;
  final g = inv * 0.7152;
  final b = inv * 0.0722;
  final saturationFilter = ColorFilter.matrix(<double>[
    r + saturation, g, b, 0, 0,
    r, g + saturation, b, 0, 0,
    r, g, b + saturation, 0, 0,
    0, 0, 0, 1, 0,
  ]);
  return ImageFilter.compose(
    outer: saturationFilter,
    inner: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
  );
}

/// Apple 风格半透明材质容器（超椭圆裁切 + Vibrancy 实时毛玻璃 + 镜面高光渐变与亮边 + 柔光阴影）。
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
    this.borderWidth = 0.75,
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
        (enableBlur
            ? SwiftColors.specularRim(context)
            : SwiftColors.hairline(context));

    final sigma = SwiftColors.materialBlurSigma(context, tier);

    // 顶部轻微玻璃高光折射渐变，让玻璃表面具有 Apple 光学通透质感
    final glassGradient = enableBlur
        ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    Color.alphaBlend(
                      const Color(0xFFFFFFFF).withValues(alpha: 0.06),
                      fillColor,
                    ),
                    fillColor,
                  ]
                : [
                    Color.alphaBlend(
                      const Color(0xFFFFFFFF).withValues(alpha: 0.16),
                      fillColor,
                    ),
                    fillColor,
                  ],
          )
        : null;

    Widget inner = Container(
      padding: padding,
      decoration: ShapeDecoration(
        color: glassGradient == null ? fillColor : null,
        gradient: glassGradient,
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
        filter: buildSwiftGlassFilter(sigma),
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
            side: !isDark && enableBlur
                ? BorderSide(
                    color: const Color(0xFF000000).withValues(alpha: 0.06),
                    width: 0.5,
                  )
                : BorderSide.none,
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
                color: const Color(0xFF000000).withValues(alpha: 0.05),
                blurRadius: 8,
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
