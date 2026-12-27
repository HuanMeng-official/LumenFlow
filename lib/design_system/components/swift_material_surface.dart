import 'dart:math' as math;
import 'dart:ui' show ColorFilter, ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../tokens/swift_tokens.dart';

/// 当前是否为默认使用 ANGLE/OpenGLES 后端的桌面平台（Windows / Linux）。
///
/// 这些平台默认采用 GlassQuality.standard 以保障毫秒级冷启动，同时支持在外观设置中
/// 手动开启「高级 3D 液态玻璃折射」升级到 GlassQuality.premium。
bool get isDesktopAngleGlassPlatform =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux);

/// Windows / Linux 上用户是否主动开启了高级 3D 液态玻璃折射（GlassQuality.premium）。
///
/// 冷启动首帧始终以 false 渲染以确保秒开不白屏；若用户已保存开启，首帧上屏后会在后台
/// 预热完多通道着色器再自动置为 true 平滑升级。
final ValueNotifier<bool> desktopPremiumGlass = ValueNotifier<bool>(false);

/// 将 [desktopPremiumGlass] 注入整棵组件树，使切换 2D/3D 液态玻璃时无需重建应用根节点。
class SwiftGlassQualityScope extends InheritedNotifier<ValueNotifier<bool>> {
  SwiftGlassQualityScope({
    super.key,
    ValueNotifier<bool>? notifier,
    required super.child,
  }) : super(notifier: notifier ?? desktopPremiumGlass);

  static bool premiumOverrideOf(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<SwiftGlassQualityScope>();
    return scope?.notifier?.value ?? desktopPremiumGlass.value;
  }
}

/// 解析当前平台与作用域允许的最高液态玻璃渲染质量。
///
/// 1. iOS / macOS / Android（原生 Metal / Vulkan）默认启用 GlassQuality.premium；
/// 2. Windows / Linux（Impeller ANGLE OpenGLESSDF）默认使用 GlassQuality.standard，
///   当用户通过 [desktopPremiumGlass] 主动开启高级 3D 折射时返回 GlassQuality.premium；
/// 3. Web 始终限制在 GlassQuality.standard；
/// 4. 若上层存在 GlassAdaptiveScope 且未处于桌面手动高级覆盖模式，则进一步受限于自适应帧率上限。
GlassQuality resolveSwiftGlassQuality(
  BuildContext context, {
  GlassQuality desired = GlassQuality.premium,
}) {
  if (desired == GlassQuality.minimal) return GlassQuality.minimal;

  if (isDesktopAngleGlassPlatform) {
    final premiumEnabled = SwiftGlassQualityScope.premiumOverrideOf(context);
    if (premiumEnabled) {
      return desired;
    }
    return GlassQuality.standard;
  }

  GlassQuality resolved = desired;
  if (kIsWeb && resolved == GlassQuality.premium) {
    resolved = GlassQuality.standard;
  }

  final scopeQuality = GlassAdaptiveScopeData.maybeOf(context)?.effectiveQuality;
  if (scopeQuality != null) {
    if (scopeQuality == GlassQuality.minimal) {
      return GlassQuality.minimal;
    }
    if (scopeQuality == GlassQuality.standard &&
        resolved == GlassQuality.premium) {
      return GlassQuality.standard;
    }
  }
  return resolved;
}

/// 标识当前子树直接承载在半透明 Liquid Glass 表面之上（如侧栏检视器、独立悬浮模态窗等）。
///
/// 在该作用域内，SwiftCard 与 SettingsSection 自动切换为半透明磨砂玻璃凹槽底色，
/// 与外层液态玻璃融为一体，避免出现“透明玻璃上突兀贴纯白实心块”的割裂感。
class SwiftGlassScope extends InheritedWidget {
  final bool enabled;

  const SwiftGlassScope({
    super.key,
    this.enabled = true,
    required super.child,
  });

  static bool of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<SwiftGlassScope>()
            ?.enabled ??
        false;
  }

  /// 位于 Liquid Glass 容器内部的卡片填充色。
  static Color cardFill(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    return isDark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.075)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.56);
  }

  /// 位于 Liquid Glass 容器内部的卡片镜面描边色。
  static Color cardBorder(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    return isDark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.14)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.78);
  }

  @override
  bool updateShouldNotify(SwiftGlassScope oldWidget) =>
      enabled != oldWidget.enabled;
}

/// 构造 Apple UIVisualEffectView 风格的高斯模糊 + 鲜活度（Vibrancy）滤镜。
///
/// 用于全宽贴边条状表面（无倒角玻璃边）的实时磨砂渲染。
ImageFilter buildSwiftGlassFilter(
  double sigma, {
  double saturation = 1.50,
  bool isDark = false,
}) {
  final inv = 1.0 - saturation;
  final r = inv * 0.2126;
  final g = inv * 0.7152;
  final b = inv * 0.0722;
  final lift = isDark ? 0.0 : 12.0;
  final vibrancyFilter = ColorFilter.matrix(<double>[
    r + saturation, g, b, 0, lift,
    r, g + saturation, b, 0, lift,
    r, g, b + saturation, 0, lift,
    0, 0, 0, 1, 0,
  ]);
  return ImageFilter.compose(
    outer: vibrancyFilter,
    inner: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
  );
}

class _SwiftSharedGlassLayerScope extends InheritedWidget {
  final SwiftMaterialTier tier;
  final bool showShadow;

  const _SwiftSharedGlassLayerScope({
    required this.tier,
    required this.showShadow,
    required super.child,
  });

  static _SwiftSharedGlassLayerScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SwiftSharedGlassLayerScope>();
  }

  @override
  bool updateShouldNotify(_SwiftSharedGlassLayerScope oldWidget) =>
      tier != oldWidget.tier || showShadow != oldWidget.showShadow;
}

/// 构造指定材质层级与渲染质量对应的 LiquidGlassSettings 光学配方。
LiquidGlassSettings buildSwiftMaterialGlassSettings({
  required bool isDark,
  required SwiftMaterialTier tier,
  required GlassQuality quality,
  bool showShadow = false,
  bool frostEnabled = true,
  Color? colorOverride,
  Color? backerColor,
}) {
  final baseShadows = isDark
      ? const <BoxShadow>[]
      : const <BoxShadow>[
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ];

  if (quality != GlassQuality.premium) {
    LiquidGlassSettings tuned;
    switch (tier) {
      case SwiftMaterialTier.ultraThin:
        tuned = LiquidGlassSettings(
          glassColor: isDark
              ? const Color(0x16FFFFFF)
              : const Color(0x30F8F8F8),
          blur: 7.0,
          thickness: 9.5,
          refractiveIndex: 1.22,
          lightAngle: GlassDefaults.lightAngle,
          lightIntensity: isDark ? 0.36 : 0.48,
          ambientStrength: isDark ? 0.06 : 0.12,
          fresnelStrength: isDark ? 0.42 : 0.54,
          chromaticAberration: 0.0,
          saturation: isDark ? 1.25 : 1.45,
          edgeAbsorption: isDark ? 0.025 : 0.015,
          shadowElevation: showShadow ? 0.7 : 0.0,
          shadow: showShadow ? baseShadows : const <BoxShadow>[],
          backerColor: backerColor,
        );
      case SwiftMaterialTier.thin:
        tuned = LiquidGlassSettings(
          glassColor: isDark
              ? const Color(0x1CFFFFFF)
              : const Color(0x3CF8F8F8),
          blur: 8.5,
          thickness: 10.0,
          refractiveIndex: 1.24,
          lightAngle: GlassDefaults.lightAngle,
          lightIntensity: isDark ? 0.40 : 0.52,
          ambientStrength: isDark ? 0.07 : 0.13,
          fresnelStrength: isDark ? 0.46 : 0.58,
          chromaticAberration: 0.0,
          saturation: isDark ? 1.28 : 1.50,
          edgeAbsorption: isDark ? 0.025 : 0.018,
          shadowElevation: showShadow ? 0.8 : 0.0,
          shadow: showShadow ? baseShadows : const <BoxShadow>[],
          backerColor: backerColor,
        );
      case SwiftMaterialTier.regular:
        tuned = LiquidGlassSettings(
          glassColor: isDark
              ? const Color(0x20FFFFFF)
              : const Color(0x4CF8F8F8),
          blur: 10.0,
          thickness: 10.5,
          refractiveIndex: 1.24,
          lightAngle: GlassDefaults.lightAngle,
          lightIntensity: isDark ? 0.42 : 0.56,
          ambientStrength: isDark ? 0.08 : 0.14,
          fresnelStrength: isDark ? 0.48 : 0.62,
          chromaticAberration: 0.0,
          saturation: isDark ? 1.32 : 1.55,
          edgeAbsorption: isDark ? 0.03 : 0.02,
          shadowElevation: showShadow ? 0.85 : 0.0,
          shadow: showShadow ? baseShadows : const <BoxShadow>[],
          backerColor: backerColor,
        );
      case SwiftMaterialTier.sidebar:
        tuned = LiquidGlassSettings(
          glassColor: isDark
              ? const Color(0x2C1A1B22)
              : const Color(0x64F8F8F8),
          blur: 15.0,
          thickness: 9.5,
          refractiveIndex: 1.22,
          lightAngle: GlassDefaults.lightAngle,
          lightIntensity: isDark ? 0.34 : 0.48,
          ambientStrength: isDark ? 0.08 : 0.16,
          fresnelStrength: isDark ? 0.38 : 0.52,
          chromaticAberration: 0.0,
          saturation: isDark ? 1.28 : 1.45,
          edgeAbsorption: isDark ? 0.025 : 0.015,
          shadowElevation: showShadow ? 0.90 : 0.0,
          shadow: showShadow ? baseShadows : const <BoxShadow>[],
          backerColor: backerColor,
        );
      case SwiftMaterialTier.elevated:
        tuned = LiquidGlassSettings(
          glassColor: isDark
              ? const Color(0x261E2028)
              : const Color(0x58F8F8F8),
          blur: 11.5,
          thickness: 11.0,
          refractiveIndex: 1.26,
          lightAngle: GlassDefaults.lightAngle,
          lightIntensity: isDark ? 0.46 : 0.60,
          ambientStrength: isDark ? 0.09 : 0.15,
          fresnelStrength: isDark ? 0.52 : 0.66,
          chromaticAberration: 0.0,
          saturation: isDark ? 1.35 : 1.60,
          edgeAbsorption: isDark ? 0.03 : 0.02,
          shadowElevation: showShadow ? 1.0 : 0.0,
          shadow: showShadow ? baseShadows : const <BoxShadow>[],
          backerColor: backerColor,
        );
    }

    if (colorOverride != null) {
      tuned = tuned.copyWith(glassColor: colorOverride);
    }
    return tuned;
  }

  /*
   * 对齐 Apple iOS 27 原生校准的 Liquid Glass 光学配方（GlassLensModel.paraxial）：
   * - 与 GlassThemeData.ios27() 同源的近轴薄棱镜折边 + frostClamp 雾度钳位 + 零色散；
   * - 暗色模式采用 frostWeight: 1.0（免去额外 frost-weight backdrop pass）与轻度 bodyShade 护读；
   * - ultraThin / thin 省去昂贵的双通道 frost，仅保留单通道低 blur + 3D 折射；
   * - regular / elevated / sidebar 响应 GlassAdaptiveScope.frostEnabled 步进降载。
   */
  const double topLit = math.pi / 2;
  const double bottomLit = -math.pi / 2;
  LiquidGlassSettings tuned;
  switch (tier) {
    case SwiftMaterialTier.ultraThin:
      tuned = LiquidGlassSettings(
        glassColor: isDark
            ? const Color(0x16FFFFFF)
            : const Color(0x42F8F8F8),
        blur: 1.8,
        blurWeight: isDark ? 2.0 : 0.9,
        thickness: 26,
        refractiveIndex: 1.22,
        lensModel: GlassLensModel.paraxial,
        lightAngle: isDark ? bottomLit : topLit,
        lightIntensity: 0.0,
        ambientStrength: 0.0,
        fresnelStrength: 0.0,
        rimLight: isDark ? 0.85 : 0.90,
        rimShade: 0.65,
        rimShadeEnds: isDark ? 0.0 : 0.25,
        bodyShade: isDark ? 0.16 : 0.0,
        chromaticAberration: 0.0,
        saturation: isDark ? 1.32 : 1.75,
        edgeAbsorption: isDark ? 0.03 : 0.025,
        shadowElevation: showShadow ? 0.7 : 0.0,
        shadow: showShadow ? baseShadows : const <BoxShadow>[],
        backerColor: backerColor,
        sizeAdaptive: true,
      );
    case SwiftMaterialTier.thin:
      tuned = LiquidGlassSettings(
        glassColor: isDark
            ? const Color(0x1AFFFFFF)
            : const Color(0x52F8F8F8),
        blur: 2.6,
        blurWeight: isDark ? 2.2 : 0.9,
        thickness: 28,
        refractiveIndex: 1.24,
        lensModel: GlassLensModel.paraxial,
        lightAngle: isDark ? bottomLit : topLit,
        lightIntensity: 0.0,
        ambientStrength: 0.0,
        fresnelStrength: 0.0,
        rimLight: isDark ? 0.95 : 0.95,
        rimShade: 0.75,
        rimShadeEnds: isDark ? 0.0 : 0.28,
        bodyShade: isDark ? 0.20 : 0.0,
        chromaticAberration: 0.0,
        saturation: isDark ? 1.35 : 1.85,
        edgeAbsorption: isDark ? 0.032 : 0.028,
        shadowElevation: showShadow ? 0.8 : 0.0,
        shadow: showShadow ? baseShadows : const <BoxShadow>[],
        backerColor: backerColor,
        sizeAdaptive: true,
      );
    case SwiftMaterialTier.regular:
      tuned = LiquidGlassSettings(
        glassColor: isDark
            ? const Color(0x1EFFFFFF)
            : const Color(0x6AF8F8F8),
        blur: frostEnabled ? 0.8 : 3.2,
        blurWeight: isDark ? 2.4 : 0.85,
        frost: frostEnabled ? 5.0 : 0.0,
        frostOpacity: frostEnabled ? 0.42 : 0.0,
        frostClamp: isDark ? -0.45 : 0.38,
        frostWeight: isDark ? 1.0 : 1.6,
        thickness: 30,
        refractiveIndex: 1.24,
        lensModel: GlassLensModel.paraxial,
        lightAngle: isDark ? bottomLit : topLit,
        lightIntensity: 0.0,
        ambientStrength: 0.0,
        fresnelStrength: 0.0,
        rimLight: isDark ? 1.05 : 1.0,
        rimShade: 0.85,
        rimShadeEnds: isDark ? 0.0 : 0.30,
        bodyShade: isDark ? 0.24 : 0.0,
        chromaticAberration: 0.0,
        saturation: isDark ? 1.38 : 1.95,
        edgeAbsorption: isDark ? 0.035 : 0.032,
        shadowElevation: showShadow ? 0.85 : 0.0,
        shadow: showShadow ? baseShadows : const <BoxShadow>[],
        backerColor: backerColor,
        sizeAdaptive: true,
      );
    case SwiftMaterialTier.sidebar:
      tuned = LiquidGlassSettings(
        glassColor: isDark
            ? const Color(0x281A1B22)
            : const Color(0x78F8F8F8),
        blur: frostEnabled ? 1.4 : 5.0,
        blurWeight: isDark ? 2.4 : 0.85,
        frost: frostEnabled ? 7.5 : 0.0,
        frostOpacity: frostEnabled ? 0.50 : 0.0,
        frostClamp: isDark ? -0.45 : 0.40,
        frostWeight: isDark ? 1.0 : 1.8,
        thickness: 28,
        refractiveIndex: 1.22,
        lensModel: GlassLensModel.paraxial,
        lightAngle: isDark ? bottomLit : topLit,
        lightIntensity: 0.0,
        ambientStrength: 0.0,
        fresnelStrength: 0.0,
        rimLight: isDark ? 0.90 : 0.95,
        rimShade: 0.80,
        rimShadeEnds: isDark ? 0.0 : 0.25,
        bodyShade: isDark ? 0.28 : 0.0,
        chromaticAberration: 0.0,
        saturation: isDark ? 1.32 : 1.80,
        edgeAbsorption: isDark ? 0.032 : 0.028,
        shadowElevation: showShadow ? 0.90 : 0.0,
        shadow: showShadow ? baseShadows : const <BoxShadow>[],
        backerColor: backerColor,
        sizeAdaptive: true,
      );
    case SwiftMaterialTier.elevated:
      tuned = LiquidGlassSettings(
        glassColor: isDark
            ? const Color(0x221E2028)
            : const Color(0x7AF8F8F8),
        blur: frostEnabled ? 0.6 : 3.5,
        blurWeight: isDark ? 2.5 : 0.8,
        frost: frostEnabled ? 6.5 : 0.0,
        frostOpacity: frostEnabled ? 0.46 : 0.0,
        frostClamp: isDark ? -0.45 : 0.40,
        frostWeight: isDark ? 1.0 : 1.8,
        thickness: 32,
        refractiveIndex: 1.24,
        lensModel: GlassLensModel.paraxial,
        lightAngle: isDark ? bottomLit : topLit,
        lightIntensity: 0.0,
        ambientStrength: 0.0,
        fresnelStrength: 0.0,
        rimLight: isDark ? 1.12 : 1.0,
        rimShade: 0.92,
        rimShadeEnds: isDark ? 0.0 : 0.30,
        bodyShade: isDark ? 0.26 : 0.0,
        chromaticAberration: 0.0,
        saturation: isDark ? 1.40 : 2.05,
        edgeAbsorption: isDark ? 0.035 : 0.035,
        shadowElevation: showShadow ? 1.0 : 0.0,
        shadow: showShadow ? baseShadows : const <BoxShadow>[],
        backerColor: backerColor,
        sizeAdaptive: true,
      );
  }

  if (colorOverride != null) {
    tuned = tuned.copyWith(glassColor: colorOverride);
  }
  return tuned;
}

/// 共享液态玻璃合批渲染层。
///
/// 将同一区域内多个相邻的 [SwiftMaterialSurface]（例如顶栏的 3 个悬浮胶囊）包裹在
/// 单个 AdaptiveLiquidGlassLayer 中，使它们共享一次背景采样与离屏渲染管线，
/// 大幅降低移动端高刷屏的 GPU 显存带宽开销。
class SwiftGlassLayer extends StatelessWidget {
  final Widget child;
  final SwiftMaterialTier tier;
  final bool showShadow;
  final double blendAmount;
  final Color? backerColor;

  const SwiftGlassLayer({
    super.key,
    required this.child,
    this.tier = SwiftMaterialTier.elevated,
    this.showShadow = true,
    this.blendAmount = 0.0,
    this.backerColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final glassQuality = resolveSwiftGlassQuality(context);
    final frostEnabled =
        GlassAdaptiveScopeData.maybeOf(context)?.frostEnabled ?? true;
    final settings = buildSwiftMaterialGlassSettings(
      isDark: isDark,
      tier: tier,
      quality: glassQuality,
      showShadow: showShadow,
      frostEnabled: frostEnabled,
      backerColor: backerColor,
    );

    return AdaptiveLiquidGlassLayer(
      settings: settings,
      quality: glassQuality,
      blendAmount: blendAmount,
      child: _SwiftSharedGlassLayerScope(
        tier: tier,
        showShadow: showShadow,
        child: child,
      ),
    );
  }
}

/// Apple iOS 27 Liquid Glass 半透明材质容器。
///
/// 底层接入 liquid_glass_widgets 的真实 Fragment Shader 折射引擎（AdaptiveGlass）：
/// 1. 在 Impeller 平台（Windows / macOS / iOS / Android）自动启用 GlassQuality.premium
///   真实 3D 倒角折射、边缘透镜弯曲与定向镜面高光；
/// 2. 处于同层级 [SwiftGlassLayer] 内时自动合批渲染（useOwnLayer: false），避免重复采样；
/// 3. 在 Skia / Web / 测试环境中无缝降级为轻量着色器或磨砂模糊，零崩溃；
/// 4. radius == 0 的全宽平条自动走实时 Vibrancy BackdropFilter 通道。
class SwiftMaterialSurface extends StatefulWidget {
  final Widget child;
  final SwiftMaterialTier tier;
  final double radius;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool enableBlur;
  final bool showBorder;
  final bool showShadow;
  final bool? useOwnLayer;
  final Color? colorOverride;
  final Color? backerColor;
  final Color? borderColorOverride;
  final double borderWidth;
  final EdgeInsets clipExpansion;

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
    this.useOwnLayer,
    this.colorOverride,
    this.backerColor,
    this.borderColorOverride,
    this.borderWidth = 0.75,
    this.clipExpansion = EdgeInsets.zero,
  });

  @override
  State<SwiftMaterialSurface> createState() => _SwiftMaterialSurfaceState();
}

class _SwiftMaterialSurfaceState extends State<SwiftMaterialSurface> {
  /*
   * 为子组件树提供稳定身份：当 AdaptiveGlass 在 standard / premium / minimal
   * 或 enableBlur 等渲染分支间切换外层包装类型时，Flutter 会直接 reparent 子树，
   * 避免内部的侧栏列表、设置弹窗、输入框等有状态组件被销毁重建（丢失焦点、分页或控制器绑定）。
   */
  final GlobalKey _contentKey = GlobalKey();

  LiquidShape _resolveLiquidShape(BuildContext context) {
    if (widget.borderRadius == null) {
      return widget.radius >= 900
          ? const LiquidRoundedSuperellipse(
              borderRadius: GlassDefaults.capsuleRadius,
            )
          : LiquidRoundedSuperellipse(borderRadius: widget.radius);
    }
    final resolved = widget.borderRadius!.resolve(Directionality.of(context));
    final topRadius = math.max(resolved.topLeft.x, resolved.topRight.x);
    final bottomRadius =
        math.max(resolved.bottomLeft.x, resolved.bottomRight.x);
    if ((topRadius - bottomRadius).abs() > 0.01) {
      return LiquidVerticalRoundedSuperellipse(
        topRadius: topRadius >= 900 ? GlassDefaults.capsuleRadius : topRadius,
        bottomRadius:
            bottomRadius >= 900 ? GlassDefaults.capsuleRadius : bottomRadius,
      );
    }
    return topRadius >= 900
        ? const LiquidRoundedSuperellipse(
            borderRadius: GlassDefaults.capsuleRadius,
          )
        : LiquidRoundedSuperellipse(borderRadius: topRadius);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final effectiveBorderRadius =
        widget.borderRadius ?? BorderRadius.circular(widget.radius);
    final Widget keyedChild = KeyedSubtree(
      key: _contentKey,
      child: widget.child,
    );

    // 不启用模糊：直接走实心超椭圆表面
    if (!widget.enableBlur) {
      final opaqueFill = widget.colorOverride ??
          (widget.tier == SwiftMaterialTier.sidebar
              ? SwiftColors.sidebarOpaque(context)
              : SwiftColors.elevatedOpaque(context));
      final borderColor =
          widget.borderColorOverride ?? SwiftColors.hairline(context);
      Widget result = ClipRSuperellipse(
        borderRadius: effectiveBorderRadius,
        child: Container(
          padding: widget.padding,
          decoration: ShapeDecoration(
            color: opaqueFill,
            shape: RoundedSuperellipseBorder(
              borderRadius: effectiveBorderRadius,
              side: widget.showBorder
                  ? BorderSide(color: borderColor, width: widget.borderWidth)
                  : BorderSide.none,
            ),
          ),
          child: keyedChild,
        ),
      );
      if (widget.margin != null) {
        result = Padding(padding: widget.margin!, child: result);
      }
      return result;
    }

    // 全宽直角条（radius == 0）：走轻量 Vibrancy BackdropFilter 避免倒角折边，
    // 并在系统开启「减弱透明度」时自动退化为高不透明度表面。
    if (widget.radius <= 0 && widget.borderRadius == null) {
      final reduceTransparency =
          GlassAccessibilityData.of(context).reduceTransparency;
      final fillColor = reduceTransparency
          ? (widget.tier == SwiftMaterialTier.sidebar
              ? SwiftColors.sidebarOpaque(context)
              : SwiftColors.elevatedOpaque(context))
          : (widget.colorOverride ??
              SwiftColors.materialFill(context, widget.tier));
      final sigma = SwiftColors.materialBlurSigma(context, widget.tier);
      Widget bar = reduceTransparency
          ? Container(
              padding: widget.padding,
              color: fillColor,
              child: keyedChild,
            )
          : ClipRect(
              child: BackdropFilter(
                filter: buildSwiftGlassFilter(sigma, isDark: isDark),
                child: Container(
                  padding: widget.padding,
                  color: fillColor,
                  child: keyedChild,
                ),
              ),
            );
      if (widget.margin != null) {
        bar = Padding(padding: widget.margin!, child: bar);
      }
      return bar;
    }

    // 核心：iOS 27 真实着色器 Liquid Glass 表面（支持对称与非对称顶部圆角超椭圆）
    final LiquidShape shape = _resolveLiquidShape(context);

    /*
     * 保持子树结构恒定，避免 borderColorOverride 或 padding 在聚焦/失焦等状态切换时
     * 增删外层包装节点导致内部 CupertinoTextField 等有状态子组件被卸载重建并丢失焦点。
     */
    final hasCustomBorder =
        widget.borderColorOverride != null && widget.showBorder;
    final Widget content = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: hasCustomBorder
          ? ShapeDecoration(
              shape: RoundedSuperellipseBorder(
                borderRadius: effectiveBorderRadius,
                side: BorderSide(
                  color: widget.borderColorOverride!,
                  width: widget.borderWidth,
                ),
              ),
            )
          : const BoxDecoration(),
      child: Padding(
        padding: widget.padding ?? EdgeInsets.zero,
        child: keyedChild,
      ),
    );

    final glassQuality = resolveSwiftGlassQuality(context);
    final frostEnabled =
        GlassAdaptiveScopeData.maybeOf(context)?.frostEnabled ?? true;
    final sharedScope = _SwiftSharedGlassLayerScope.maybeOf(context);
    final canShareLayer = sharedScope != null &&
        sharedScope.tier == widget.tier &&
        sharedScope.showShadow == widget.showShadow &&
        widget.colorOverride == null &&
        widget.backerColor == null;
    final settings = buildSwiftMaterialGlassSettings(
      isDark: isDark,
      tier: widget.tier,
      quality: glassQuality,
      showShadow: widget.showShadow,
      frostEnabled: frostEnabled,
      colorOverride: widget.colorOverride,
      backerColor: widget.backerColor,
    );

    /*
     * 嵌套在父级液态玻璃表面内部（SwiftGlassScope == true）且未显式要求独立层的子玻璃控件，
     * 自动走 AdaptiveGlass.vibrancy（对齐 UIKit UIVibrancyEffect）：保留半透明填充与镜面高光，
     * 彻底避免双层 BackdropFilter 递归采样导致的 GPU tile-memory 抖动与视觉发脏。
     */
    final useNestedVibrancy =
        widget.useOwnLayer == null && !canShareLayer && SwiftGlassScope.of(context);
    if (useNestedVibrancy) {
      Widget nested = AdaptiveGlass.vibrancy(
        shape: shape,
        settings: settings,
        child: content,
      );
      if (widget.margin != null) {
        nested = Padding(padding: widget.margin!, child: nested);
      }
      return nested;
    }

    final effectiveUseOwnLayer = widget.useOwnLayer ?? !canShareLayer;

    Widget glass = AdaptiveGlass(
      shape: shape,
      settings: settings,
      quality: glassQuality,
      useOwnLayer: effectiveUseOwnLayer,
      clipBehavior: Clip.antiAlias,
      clipExpansion: widget.clipExpansion,
      allowElevation: widget.tier == SwiftMaterialTier.elevated,
      child: content,
    );

    if (widget.margin != null) {
      glass = Padding(padding: widget.margin!, child: glass);
    }
    return glass;
  }
}
