import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/swift_haptics.dart';
import '../tokens/swift_tokens.dart';
import 'swift_material_surface.dart';
import 'swift_popover_menu.dart';
import 'swift_pressable.dart';

/// 交互控件通用晶透 Liquid Glass 光学配方（与 SwiftMaterialSurface 一脉相承，通透无乳白塑料感）。
LiquidGlassSettings swiftControlGlassSettings(
  BuildContext context, {
  bool elevated = false,
  GlassQuality? quality,
}) {
  final isDark = SwiftColors.isDark(context);
  final resolvedQuality = quality ?? resolveSwiftGlassQuality(context);
  final frostEnabled =
      GlassAdaptiveScopeData.maybeOf(context)?.frostEnabled ?? true;
  return buildSwiftMaterialGlassSettings(
    isDark: isDark,
    tier: elevated ? SwiftMaterialTier.elevated : SwiftMaterialTier.regular,
    quality: resolvedQuality,
    showShadow: elevated,
    frostEnabled: frostEnabled,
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
      // 底层为纯矢量环形绘制，无需单独分配 AdaptiveLiquidGlassLayer 避免与外层玻璃胶囊嵌套。
      useOwnLayer: false,
      quality: indicatorQuality,
      settings: swiftControlGlassSettings(context, quality: indicatorQuality),
    );
  }
}

/// iOS 26/27 & macOS 原生风格 Liquid Glass 日期选择器（默认紧凑胶囊 + 锚定月历 Popover）。
///
/// 对齐 SwiftUI `DatePicker(..., displayedComponents: .date).datePickerStyle(.compact)`：
/// 1. 默认渲染为行内 36pt 紧凑日期胶囊，点击后在胶囊就近位置弹出 34pt 超椭圆毛玻璃月历；
/// 2. 顶部年月支持一键切换为年月双滚轮快速跳年份，自动按当前 Locale 本地化月份、星期与日期格式；
/// 3. 也可通过 [style] 切换为内联月历（graphical）或滚轮（wheel）。
class SwiftDatePicker extends StatelessWidget {
  final DateTime initialDateTime;
  final DateTime? minimumDate;
  final DateTime? maximumDate;
  final int minimumYear;
  final int? maximumYear;
  final ValueChanged<DateTime>? onDateTimeChanged;
  final GlassDatePickerStyle style;
  final String? placeholder;
  final bool hasSelection;

  const SwiftDatePicker({
    super.key,
    required this.initialDateTime,
    this.minimumDate,
    this.maximumDate,
    this.minimumYear = 1900,
    this.maximumYear,
    this.onDateTimeChanged,
    this.style = GlassDatePickerStyle.compact,
    this.placeholder,
    this.hasSelection = true,
  });

  static List<String> _localizedMonthNames(Locale? locale) {
    final lang = locale?.languageCode ?? 'en';
    if (lang == 'zh' || lang == 'lzh') {
      return const [
        '1月',
        '2月',
        '3月',
        '4月',
        '5月',
        '6月',
        '7月',
        '8月',
        '9月',
        '10月',
        '11月',
        '12月',
      ];
    }
    try {
      final tag = locale?.toLanguageTag();
      final fmt = DateFormat.MMMM(tag);
      return [
        for (var m = 1; m <= 12; m++) fmt.format(DateTime(2024, m, 1)),
      ];
    } catch (_) {
      return const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
    }
  }

  static List<String> _localizedWeekdayNames(Locale? locale) {
    final lang = locale?.languageCode ?? 'en';
    if (lang == 'zh' || lang == 'lzh') {
      return const ['日', '一', '二', '三', '四', '五', '六'];
    }
    try {
      final tag = locale?.toLanguageTag();
      final fmt = DateFormat.E(tag);
      // 2024-01-07 是周日，对应 firstDayOfWeek: 7
      return [
        for (var i = 0; i < 7; i++)
          fmt.format(DateTime(2024, 1, 7 + i)).toUpperCase(),
      ];
    } catch (_) {
      return const ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    }
  }

  static String _formatLocalizedDate(DateTime date, Locale? locale) {
    final lang = locale?.languageCode ?? 'en';
    if (lang == 'zh' || lang == 'lzh') {
      return '${date.year}年${date.month}月${date.day}日';
    }
    try {
      return DateFormat.yMMMd(locale?.toLanguageTag()).format(date);
    } catch (_) {
      return DateFormat.yMMMd().format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    final monthNames = _localizedMonthNames(locale);
    final weekdayNames = _localizedWeekdayNames(locale);

    if (style == GlassDatePickerStyle.compact) {
      final label = (!hasSelection && placeholder != null)
          ? placeholder!
          : _formatLocalizedDate(initialDateTime, locale);
      final quality = resolveSwiftMenuMorphQuality(context);

      return GlassPopover(
        quality: quality,
        popoverWidth: 320,
        popoverHeight: 332,
        popoverBorderRadius: 34,
        alignment: GlassMenuAlignment.bottomRight,
        autoAdjustToScreen: true,
        screenPadding: const EdgeInsets.all(14),
        morphSpeed: MorphSpeed.normal,
        blurRampDuration: Duration.zero,
        triggerBuilder: (triggerContext, toggle) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: CupertinoColors.tertiarySystemFill
                  .resolveFrom(triggerContext),
            ),
            child: Center(
              widthFactor: 1.0,
              heightFactor: 1.0,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.35,
                  color: SwiftColors.label(triggerContext),
                ),
              ),
            ),
          ),
        ),
        contentBuilder: (popoverContext, close) => _SwiftCompactCalendarContent(
          initialDateTime: initialDateTime,
          minimumDate: minimumDate,
          maximumDate: maximumDate,
          minimumYear: minimumYear,
          maximumYear: maximumYear ?? maximumDate?.year,
          monthNames: monthNames,
          weekdayNames: weekdayNames,
          onDateTimeChanged: onDateTimeChanged,
        ),
      );
    }

    return GlassDatePicker(
      initialDateTime: initialDateTime,
      minimumDate: minimumDate,
      maximumDate: maximumDate,
      minimumYear: minimumYear,
      maximumYear: maximumYear ?? maximumDate?.year,
      onDateTimeChanged: onDateTimeChanged,
      mode: GlassDatePickerMode.date,
      style: style,
      tintColor: SwiftColors.accent(context),
      monthNames: monthNames,
      weekdayNames: weekdayNames,
      dateFormatter: (date) => (!hasSelection && placeholder != null)
          ? placeholder!
          : _formatLocalizedDate(date, locale),
      settings: swiftControlGlassSettings(context),
      quality: resolveSwiftGlassQuality(context),
    );
  }
}

/// 渲染在 [GlassPopover] 液态玻璃弹出层内的原生 iOS 26/27 月历视图。
///
/// 触发胶囊文字保持默认标签色，月历内部所有交互强调元素（`>` 展开箭头、
/// `<` `>` 翻月箭头、选中日期圆圈与“今天”高亮）统一跟随当前主题色 [SwiftColors.accent]。
class _SwiftCompactCalendarContent extends StatefulWidget {
  final DateTime initialDateTime;
  final DateTime? minimumDate;
  final DateTime? maximumDate;
  final int minimumYear;
  final int? maximumYear;
  final List<String> monthNames;
  final List<String> weekdayNames;
  final ValueChanged<DateTime>? onDateTimeChanged;

  const _SwiftCompactCalendarContent({
    required this.initialDateTime,
    required this.minimumDate,
    required this.maximumDate,
    required this.minimumYear,
    required this.maximumYear,
    required this.monthNames,
    required this.weekdayNames,
    required this.onDateTimeChanged,
  });

  @override
  State<_SwiftCompactCalendarContent> createState() =>
      _SwiftCompactCalendarContentState();
}

class _SwiftCompactCalendarContentState
    extends State<_SwiftCompactCalendarContent> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth;
  late PageController _pageController;
  bool _showMonthYear = false;

  static int _monthToPage(DateTime m) => (m.year - 1) * 12 + (m.month - 1);
  static DateTime _pageToMonth(int page) => DateTime(1, page + 1, 1);

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDateTime;
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
    _pageController = PageController(
      initialPage: _monthToPage(_displayedMonth),
    );
  }

  @override
  void didUpdateWidget(covariant _SwiftCompactCalendarContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDateTime != widget.initialDateTime) {
      _selectedDate = widget.initialDateTime;
      final nextMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
      if (nextMonth != _displayedMonth) {
        _displayedMonth = nextMonth;
        _syncPageController();
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _syncPageController() {
    final target = _monthToPage(_displayedMonth);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target);
    } else {
      _pageController.dispose();
      _pageController = PageController(initialPage: target);
    }
  }

  bool _isDateDisabled(DateTime date) {
    if (date.year < widget.minimumYear) return true;
    if (widget.maximumYear != null && date.year > widget.maximumYear!) {
      return true;
    }
    if (widget.minimumDate != null) {
      final min = DateTime(
        widget.minimumDate!.year,
        widget.minimumDate!.month,
        widget.minimumDate!.day,
      );
      if (date.isBefore(min)) return true;
    }
    if (widget.maximumDate != null) {
      final max = DateTime(
        widget.maximumDate!.year,
        widget.maximumDate!.month,
        widget.maximumDate!.day,
      );
      if (date.isAfter(max)) return true;
    }
    return false;
  }

  void _stepMonth(int delta) {
    final nextMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + delta,
      1,
    );
    if (nextMonth.year < widget.minimumYear) return;
    if (widget.maximumYear != null && nextMonth.year > widget.maximumYear!) {
      return;
    }
    SwiftHaptics.selection();
    setState(() => _displayedMonth = nextMonth);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        _monthToPage(nextMonth),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _selectDay(DateTime day) {
    if (_isDateDisabled(day)) return;
    final updated = DateTime(
      day.year,
      day.month,
      day.day,
      _selectedDate.hour,
      _selectedDate.minute,
    );
    SwiftHaptics.selection();
    setState(() => _selectedDate = updated);
    widget.onDateTimeChanged?.call(updated);
  }

  @override
  Widget build(BuildContext context) {
    final accent = SwiftColors.accent(context);
    final labelColor = SwiftColors.label(context);
    final secondaryColor = SwiftColors.labelSecondary(context);
    final disabledColor = SwiftColors.labelTertiary(context);
    final headerText =
        '${widget.monthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                const SizedBox(width: 6),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        SwiftHaptics.selection();
                        setState(() {
                          _showMonthYear = !_showMonthYear;
                          if (!_showMonthYear) {
                            _syncPageController();
                          }
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              headerText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.35,
                                color: _showMonthYear ? accent : labelColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          AnimatedRotation(
                            turns: _showMonthYear ? 0.25 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              CupertinoIcons.chevron_right,
                              size: 13.5,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!_showMonthYear) ...[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _stepMonth(-1),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        CupertinoIcons.chevron_left,
                        size: 18,
                        color: accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _stepMonth(1),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        CupertinoIcons.chevron_right,
                        size: 18,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_showMonthYear)
            Expanded(
              child: _SwiftMonthYearWheel(
                displayedMonth: _displayedMonth,
                monthNames: widget.monthNames,
                minimumYear: widget.minimumYear,
                maximumYear: widget.maximumYear,
                minimumDate: widget.minimumDate,
                maximumDate: widget.maximumDate,
                onChanged: (month) => setState(() => _displayedMonth = month),
              ),
            )
          else ...[
            const SizedBox(height: 6),
            Row(
              children: [
                for (final day in widget.weekdayNames)
                  Expanded(
                    child: SizedBox(
                      height: 18,
                      child: Center(
                        child: Text(
                          day,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: secondaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const PageScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                onPageChanged: (page) {
                  final nextMonth = _pageToMonth(page);
                  if (nextMonth.year != _displayedMonth.year ||
                      nextMonth.month != _displayedMonth.month) {
                    setState(() => _displayedMonth = nextMonth);
                  }
                },
                itemBuilder: (pageCtx, page) {
                  final monthDate = _pageToMonth(page);
                  return _buildMonthGrid(
                    monthDate: monthDate,
                    accent: accent,
                    labelColor: labelColor,
                    disabledColor: disabledColor,
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthGrid({
    required DateTime monthDate,
    required Color accent,
    required Color labelColor,
    required Color disabledColor,
  }) {
    final year = monthDate.year;
    final month = monthDate.month;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekday = DateTime(year, month, 1).weekday;
    final leading = firstWeekday % 7;
    final rowCount = ((leading + daysInMonth) / 7).ceil();
    final today = DateTime.now();

    final rows = <Widget>[];
    for (var r = 0; r < rowCount; r++) {
      final cells = <Widget>[];
      for (var c = 0; c < 7; c++) {
        final index = r * 7 + c;
        if (index < leading || index >= leading + daysInMonth) {
          cells.add(const Expanded(child: SizedBox.shrink()));
          continue;
        }
        final dayNum = index - leading + 1;
        final cellDate = DateTime(year, month, dayNum);
        final isSelected = cellDate.year == _selectedDate.year &&
            cellDate.month == _selectedDate.month &&
            cellDate.day == _selectedDate.day;
        final isToday = cellDate.year == today.year &&
            cellDate.month == today.month &&
            cellDate.day == today.day;
        final isDisabled = _isDateDisabled(cellDate);

        Color? circleColor;
        Color textColor;
        if (isSelected) {
          circleColor = accent;
          textColor = CupertinoColors.white;
        } else if (isDisabled) {
          textColor = disabledColor;
        } else if (isToday) {
          circleColor = accent.withValues(alpha: 0.14);
          textColor = accent;
        } else {
          textColor = labelColor;
        }

        cells.add(
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isDisabled ? null : () => _selectDay(cellDate),
              child: Center(
                child: Container(
                  width: rowCount > 5 ? 34 : 38,
                  height: rowCount > 5 ? 34 : 38,
                  decoration: circleColor != null
                      ? BoxDecoration(
                          shape: BoxShape.circle,
                          color: circleColor,
                        )
                      : null,
                  alignment: Alignment.center,
                  child: Text(
                    '$dayNum',
                    style: TextStyle(
                      fontSize: 17.5,
                      letterSpacing: -0.35,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: textColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
      rows.add(Expanded(child: Row(children: cells)));
    }
    return Column(children: rows);
  }
}

class _SwiftMonthYearWheel extends StatefulWidget {
  final DateTime displayedMonth;
  final List<String> monthNames;
  final int minimumYear;
  final int? maximumYear;
  final DateTime? minimumDate;
  final DateTime? maximumDate;
  final ValueChanged<DateTime> onChanged;

  const _SwiftMonthYearWheel({
    required this.displayedMonth,
    required this.monthNames,
    required this.minimumYear,
    required this.maximumYear,
    required this.minimumDate,
    required this.maximumDate,
    required this.onChanged,
  });

  @override
  State<_SwiftMonthYearWheel> createState() => _SwiftMonthYearWheelState();
}

class _SwiftMonthYearWheelState extends State<_SwiftMonthYearWheel> {
  late final int _firstYear;
  late final int _yearCount;
  late final FixedExtentScrollController _monthController;
  late final FixedExtentScrollController _yearController;
  late int _month;
  late int _year;

  @override
  void initState() {
    super.initState();
    _month = widget.displayedMonth.month;
    _year = widget.displayedMonth.year;
    final minDateYear = widget.minimumDate?.year;
    final minBound = minDateYear != null
        ? (widget.minimumYear > minDateYear ? widget.minimumYear : minDateYear)
        : widget.minimumYear;
    _firstYear = minBound < _year ? minBound : _year;

    final maxDateYear = widget.maximumDate?.year;
    final maxBound = widget.maximumYear ?? maxDateYear ?? (_year + 20);
    final lastYear = maxBound > _year ? maxBound : _year;
    _yearCount = (lastYear - _firstYear + 1).clamp(1, 500);

    _monthController = FixedExtentScrollController(initialItem: _month - 1);
    _yearController = FixedExtentScrollController(
      initialItem: (_year - _firstYear).clamp(0, _yearCount - 1),
    );
  }

  @override
  void dispose() {
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _emit() {
    SwiftHaptics.selection();
    widget.onChanged(DateTime(_year, _month, 1));
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 20,
      letterSpacing: -0.4,
      color: SwiftColors.label(context),
    );
    final overlayColor = CupertinoColors.tertiarySystemFill.resolveFrom(context);

    return Stack(
      alignment: Alignment.center,
      children: [
        IgnorePointer(
          child: Container(
            height: 34,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: overlayColor,
              borderRadius: BorderRadius.circular(17),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              flex: 55,
              child: CupertinoPicker(
                scrollController: _monthController,
                itemExtent: 34,
                selectionOverlay: const SizedBox.shrink(),
                onSelectedItemChanged: (i) {
                  _month = i + 1;
                  _emit();
                },
                children: [
                  for (final m in widget.monthNames)
                    Center(child: Text(m, style: style)),
                ],
              ),
            ),
            Expanded(
              flex: 45,
              child: CupertinoPicker(
                scrollController: _yearController,
                itemExtent: 34,
                selectionOverlay: const SizedBox.shrink(),
                onSelectedItemChanged: (i) {
                  _year = _firstYear + i;
                  _emit();
                },
                children: [
                  for (var y = _firstYear; y < _firstYear + _yearCount; y++)
                    Center(child: Text('$y', style: style)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
