import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../tokens/swift_tokens.dart';
import 'swift_material_surface.dart';
import 'swift_pressable.dart';

/// 交互控件通用晶透 Liquid Glass 光学配方（与 SwiftMaterialSurface 一脉相承，通透无乳白塑料感）。
LiquidGlassSettings swiftControlGlassSettings(
  BuildContext context, {
  bool elevated = false,
  GlassQuality? quality,
}) {
  final isDark = SwiftColors.isDark(context);
  final resolvedQuality = quality ?? resolveSwiftGlassQuality(context);
  final shadow = elevated && !isDark
      ? const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ]
      : const <BoxShadow>[];

  if (resolvedQuality != GlassQuality.premium) {
    return LiquidGlassSettings(
      glassColor: isDark
          ? (elevated ? const Color(0x281E2028) : const Color(0x1EFFFFFF))
          : (elevated ? const Color(0x42FFFFFF) : const Color(0x36FFFFFF)),
      blur: elevated ? 12.0 : 9.5,
      thickness: elevated ? 11.0 : 9.5,
      refractiveIndex: 1.26,
      lightAngle: GlassDefaults.lightAngle,
      lightIntensity: isDark ? 0.48 : 0.60,
      ambientStrength: isDark ? 0.08 : 0.14,
      fresnelStrength: isDark ? 0.54 : 0.66,
      chromaticAberration: 0.04,
      saturation: isDark ? 1.28 : 1.38,
      edgeAbsorption: isDark ? 0.02 : 0.01,
      shadowElevation: elevated ? 0.85 : 0.0,
      shadow: shadow,
    );
  }

  final frostEnabled =
      GlassAdaptiveScopeData.maybeOf(context)?.frostEnabled ?? true;
  return LiquidGlassSettings(
    glassColor: isDark
        ? (elevated ? const Color(0x281E2028) : const Color(0x1EFFFFFF))
        : (elevated ? const Color(0x42FFFFFF) : const Color(0x36FFFFFF)),
    blur: elevated ? (frostEnabled ? 4.5 : 6.0) : 4.5,
    frost: elevated && frostEnabled ? 1.8 : 0.0,
    frostOpacity: elevated && frostEnabled ? 0.18 : 0.0,
    thickness: elevated ? 28 : 22,
    refractiveIndex: 1.30,
    lensModel: GlassLensModel.spherical,
    lightAngle: GlassDefaults.lightAngle,
    lightIntensity: isDark ? 0.72 : 0.92,
    ambientStrength: isDark ? 0.08 : 0.16,
    fresnelStrength: isDark ? 0.58 : 0.70,
    rimLight: isDark ? 0.90 : 0.98,
    rimShade: 0.0,
    chromaticAberration: 0.05,
    saturation: isDark ? 1.28 : 1.40,
    edgeAbsorption: isDark ? 0.02 : 0.01,
    shadowElevation: elevated ? 0.85 : 0.0,
    shadow: shadow,
    sizeAdaptive: true,
  );
}

/// iOS 27 Liquid Glass 物理弹簧开关（底层委托至 liquid_glass_widgets GlassSwitch）。
///
/// 还原苹果原生 iOS 27 开关按压抬升放大透镜与果冻弹性跳转手感。
class SwiftToggle extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return GlassSwitch(
      value: value,
      onChanged: onChanged,
      activeColor: activeColor ?? SwiftColors.green(context),
      semanticLabel: semanticLabel,
      width: 56,
      height: 28,
      useOwnLayer: true,
      quality: resolveSwiftGlassQuality(
        context,
        desired: GlassQuality.standard,
      ),
    );
  }
}

/// iOS 27 Liquid Glass 物理交互滑块（底层委托至 liquid_glass_widgets GlassSlider）。
///
/// 拖拽时浮起晶透液态玻璃透镜拇指，带果冻弹性与分段轻震动反馈。
class SwiftSlider extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return GlassSlider(
      value: value.clamp(min, max),
      min: min,
      max: max,
      divisions: divisions,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      activeColor: activeColor ?? SwiftColors.accent(context),
      useOwnLayer: true,
      quality: resolveSwiftGlassQuality(
        context,
        desired: GlassQuality.standard,
      ),
    );
  }
}

/// iOS 26/27 Liquid Glass 搜索栏（底层使用 SwiftMaterialSurface 真着色器折射胶囊，
/// 克制细边聚焦高亮，避免刺眼蓝色外发光光晕）。
class SwiftSearchBar extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final double height;
  final double fontSize;
  final List<String>? fontFamilyFallback;
  final bool elevated;

  const SwiftSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    required this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.height = 40.0,
    this.fontSize = 15.0,
    this.fontFamilyFallback,
    this.elevated = true,
  });

  @override
  State<SwiftSearchBar> createState() => _SwiftSearchBarState();
}

class _SwiftSearchBarState extends State<SwiftSearchBar> {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  bool _focused = false;
  bool _hasText = false;

  TextEditingController get _controller =>
      widget.controller ?? (_internalController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant SwiftSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)
          ?.removeListener(_onTextChanged);
      _hasText = _controller.text.isNotEmpty;
      _controller.addListener(_onTextChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)
          ?.removeListener(_onFocusChanged);
      _focused = _focusNode.hasFocus;
      _focusNode.addListener(_onFocusChanged);
    }
  }

  void _onTextChanged() {
    final next = _controller.text.isNotEmpty;
    if (mounted && next != _hasText) {
      setState(() => _hasText = next);
    }
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    (widget.controller ?? _internalController)?.removeListener(_onTextChanged);
    (widget.focusNode ?? _internalFocusNode)?.removeListener(_onFocusChanged);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final inGlass = SwiftGlassScope.of(context);
    final Color? fillOverride = widget.elevated
        ? null
        : (inGlass
            ? (isDark
                ? const Color(0x18FFFFFF)
                : const Color(0x52FFFFFF))
            : (isDark
                ? const Color(0x16FFFFFF)
                : const Color(0x10111827)));

    final Widget innerRow = SizedBox(
      height: widget.height,
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(
            CupertinoIcons.search,
            size: widget.fontSize + 1,
            color: SwiftColors.labelSecondary(context),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: CupertinoTextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              placeholder: widget.placeholder,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              cursorColor: SwiftColors.accent(context),
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: const BoxDecoration(
                color: CupertinoColors.transparent,
              ),
              style: TextStyle(
                fontSize: widget.fontSize,
                fontFamilyFallback: widget.fontFamilyFallback,
                color: SwiftColors.label(context),
              ),
              placeholderStyle: TextStyle(
                fontSize: widget.fontSize,
                fontFamilyFallback: widget.fontFamilyFallback,
                color: SwiftColors.labelTertiary(context),
              ),
            ),
          ),
          if (_hasText)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: SwiftButton(
                icon: CupertinoIcons.xmark_circle_fill,
                iconSize: 16,
                compact: true,
                padding: const EdgeInsets.all(4),
                tintColor: SwiftColors.labelTertiary(context),
                onPressed: () {
                  _controller.clear();
                  widget.onChanged?.call('');
                },
              ),
            )
          else
            const SizedBox(width: 12),
        ],
      ),
    );

    if (!widget.elevated) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: fillOverride,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(SwiftRadius.pill),
            side: BorderSide(
              color: _focused
                  ? SwiftColors.accent(context)
                      .withValues(alpha: isDark ? 0.65 : 0.55)
                  : SwiftColors.hairline(context),
              width: _focused ? 1.15 : 0.6,
            ),
          ),
        ),
        child: innerRow,
      );
    }

    return SwiftMaterialSurface(
      tier: SwiftMaterialTier.elevated,
      radius: SwiftRadius.pill,
      showBorder: true,
      showShadow: true,
      colorOverride: fillOverride,
      borderWidth: _focused ? 1.15 : 0.6,
      borderColorOverride: _focused
          ? SwiftColors.accent(context).withValues(alpha: isDark ? 0.65 : 0.55)
          : null,
      child: innerRow,
    );
  }
}

/// iOS 26/27 Liquid Glass 文本输入框（基于 SwiftMaterialSurface 真折射玻璃容器 +
/// 清晰未聚焦凹槽对比度 + 克制 1.15px 聚焦细边，彻底告别夸张发光光晕与白底隐身）。
class SwiftTextField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? placeholder;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? minLines;
  final int? maxLines;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final VoidCallback? onSuffixTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextStyle? style;
  final TextStyle? placeholderStyle;
  final EdgeInsetsGeometry padding;
  final double radius;

  const SwiftTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.minLines,
    this.maxLines = 1,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.onChanged,
    this.onSubmitted,
    this.style,
    this.placeholderStyle,
    this.padding = const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
    this.radius = 12,
  });

  @override
  State<SwiftTextField> createState() => _SwiftTextFieldState();
}

class _SwiftTextFieldState extends State<SwiftTextField> {
  FocusNode? _internalFocusNode;
  bool _focused = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focused = _focusNode.hasFocus;
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant SwiftTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)
          ?.removeListener(_onFocusChanged);
      _focused = _focusNode.hasFocus;
      _focusNode.addListener(_onFocusChanged);
    }
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    (widget.focusNode ?? _internalFocusNode)?.removeListener(_onFocusChanged);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final inGlass = SwiftGlassScope.of(context);
    final effectiveStyle = widget.style ??
        SwiftTypography.body(context).copyWith(fontSize: 15, height: 1.35);
    final effectivePlaceholderStyle = widget.placeholderStyle ??
        SwiftTypography.body(
          context,
          color: SwiftColors.labelTertiary(context),
        ).copyWith(fontSize: effectiveStyle.fontSize ?? 15, height: 1.35);

    // 亮色白卡片上用柔和冷灰半透明玻璃凹槽确保清晰可见；深色或外层玻璃上用通透微亮玻璃层。
    final Color wellFill = inGlass
        ? (isDark
            ? const Color(0x18FFFFFF)
            : const Color(0x5EFFFFFF))
        : (isDark
            ? const Color(0x16FFFFFF)
            : const Color(0x0F111827));
    final Color idleBorder = inGlass
        ? SwiftGlassScope.cardBorder(context)
        : (isDark
            ? const Color(0x20FFFFFF)
            : const Color(0x180F172A));
    final Color activeBorder = SwiftColors.accent(context).withValues(
      alpha: isDark ? 0.70 : 0.58,
    );

    /*
     * 表单输入框采用零离屏开销的连续曲率超椭圆凹槽，避免页面中十余个输入框各自创建
     * 独立 BackdropFilter / 3D 折射层导致移动端滚动与打字掉帧。
     */
    final borderRadius = BorderRadius.circular(widget.radius);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: wellFill,
        shape: RoundedSuperellipseBorder(
          borderRadius: borderRadius,
          side: BorderSide(
            color: _focused ? activeBorder : idleBorder,
            width: _focused ? 1.15 : 0.6,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: (widget.maxLines == null || widget.maxLines! > 1)
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (widget.prefixIcon != null)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: widget.prefixIcon!,
            ),
          Expanded(
            child: CupertinoTextField(
              controller: widget.controller,
              focusNode: _focusNode,
              placeholder: widget.placeholder,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              minLines: widget.obscureText ? 1 : widget.minLines,
              maxLines: widget.obscureText ? 1 : widget.maxLines,
              enabled: widget.enabled,
              readOnly: widget.readOnly,
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              cursorColor: SwiftColors.accent(context),
              style: effectiveStyle,
              placeholderStyle: effectivePlaceholderStyle,
              padding: widget.padding,
              decoration: const BoxDecoration(
                color: CupertinoColors.transparent,
              ),
            ),
          ),
          if (widget.suffixIcon != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: widget.onSuffixTap != null
                  ? SwiftPressable(
                      onPressed: widget.onSuffixTap,
                      radius: SwiftRadius.pill,
                      pressedScale: 0.90,
                      padding: const EdgeInsets.all(6),
                      child: widget.suffixIcon!,
                    )
                  : Padding(
                      padding: const EdgeInsets.all(6),
                      child: widget.suffixIcon!,
                    ),
            ),
        ],
      ),
    );
  }
}

/// iOS 26/27 Liquid Glass 环形加载指示器（底层委托至 liquid_glass_widgets GlassProgressIndicator）。
class SwiftLoadingIndicator extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color? color;

  const SwiftLoadingIndicator({
    super.key,
    this.size = 20.0,
    this.strokeWidth = 2.4,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final indicatorQuality = resolveSwiftGlassQuality(
      context,
      desired: GlassQuality.standard,
    );
    return GlassProgressIndicator.circular(
      size: size,
      strokeWidth: strokeWidth,
      color: color ?? SwiftColors.accent(context),
      useOwnLayer: true,
      quality: indicatorQuality,
      settings: swiftControlGlassSettings(context, quality: indicatorQuality),
    );
  }
}

/// iOS 26/27 Liquid Glass 日期滚轮选择器（底层委托至 liquid_glass_widgets GlassDatePicker.wheel）。
class SwiftDatePicker extends StatelessWidget {
  final DateTime initialDateTime;
  final DateTime? minimumDate;
  final DateTime? maximumDate;
  final ValueChanged<DateTime>? onDateTimeChanged;

  const SwiftDatePicker({
    super.key,
    required this.initialDateTime,
    this.minimumDate,
    this.maximumDate,
    this.onDateTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassDatePicker.wheel(
      initialDateTime: initialDateTime,
      minimumDate: minimumDate,
      maximumDate: maximumDate,
      onDateTimeChanged: onDateTimeChanged,
      mode: GlassDatePickerMode.date,
      tintColor: SwiftColors.accent(context),
      shape: const LiquidRoundedSuperellipse(borderRadius: 20),
      settings: swiftControlGlassSettings(context),
      quality: resolveSwiftGlassQuality(context),
    );
  }
}
