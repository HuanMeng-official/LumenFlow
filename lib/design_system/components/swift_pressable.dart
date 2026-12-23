import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/swift_haptics.dart';
import '../motion/swift_spring.dart';
import '../tokens/swift_shape.dart';
import '../tokens/swift_tokens.dart';
import 'swift_material_surface.dart';

/// 替代生硬 CupertinoButton 透明度硬闪的物理按压原语。
///
/// 按下时触发 SwiftSpring.snappy 微缩放 + 柔和底色高亮，
/// 桌面端附带丝滑 Hover 底色与指针光标，移动端附带可选触觉反馈。
class SwiftPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? hoverColor;
  final Color? pressedColor;
  final BorderSide? borderSide;
  final bool enableHaptic;
  final String? semanticLabel;
  final HitTestBehavior behavior;

  const SwiftPressable({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.pressedScale = 0.965,
    this.radius = SwiftRadius.xs,
    this.padding,
    this.backgroundColor,
    this.hoverColor,
    this.pressedColor,
    this.borderSide,
    this.enableHaptic = false,
    this.semanticLabel,
    this.behavior = HitTestBehavior.opaque,
  });

  @override
  State<SwiftPressable> createState() => _SwiftPressableState();
}

class _SwiftPressableState extends State<SwiftPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  bool _hovered = false;
  bool _pressed = false;
  bool _active = true;
  bool _reducedMotion = false;

  bool get _enabled => widget.onPressed != null || widget.onLongPress != null;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController.unbounded(
      vsync: this,
      value: 1.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = SwiftMotion.reduced(context);
  }

  @override
  void didUpdateWidget(covariant SwiftPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && (_pressed || _hovered)) {
      _pressed = false;
      _hovered = false;
      _scaleController.animateSpringTo(
        1.0,
        spring: SwiftSpring.snappy,
        reducedMotion: _reducedMotion,
      );
    }
  }

  @override
  void activate() {
    super.activate();
    _active = true;
  }

  @override
  void deactivate() {
    _active = false;
    super.deactivate();
  }

  @override
  void dispose() {
    _active = false;
    _scaleController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    _pressed = value;
    /*
     * 组件卸载/失活过程中 TapGestureRecognizer 会触发自发 onTapCancel，
     * 此时 element 已处于 inactive 状态，禁止再访问 InheritedWidget 或 setState。
     */
    if (!_active || !mounted) return;
    setState(() {});
    _scaleController.animateSpringTo(
      value ? widget.pressedScale : 1.0,
      spring: SwiftSpring.snappy,
      reducedMotion: _reducedMotion,
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.backgroundColor ?? CupertinoColors.transparent;
    final Color effectiveColor;
    if (!_enabled) {
      effectiveColor = baseColor;
    } else if (_pressed) {
      effectiveColor = widget.pressedColor ??
          (baseColor == CupertinoColors.transparent
              ? SwiftColors.pressFill(context)
              : Color.alphaBlend(SwiftColors.pressFill(context), baseColor));
    } else if (_hovered) {
      effectiveColor = widget.hoverColor ??
          (baseColor == CupertinoColors.transparent
              ? SwiftColors.hoverFill(context)
              : Color.alphaBlend(SwiftColors.hoverFill(context), baseColor));
    } else {
      effectiveColor = baseColor;
    }

    Widget content = AnimatedContainer(
      duration: _reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      padding: widget.padding,
      decoration: SwiftShape.decoration(
        radius: widget.radius,
        color: effectiveColor,
        side: widget.borderSide ?? BorderSide.none,
      ),
      child: widget.child,
    );

    content = AnimatedBuilder(
      animation: _scaleController,
      builder: (context, child) {
        final scale = _scaleController.value.clamp(0.85, 1.05);
        return Transform.scale(scale: scale, child: child);
      },
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 140),
        opacity: _enabled ? 1.0 : 0.42,
        child: content,
      ),
    );

    if (widget.semanticLabel != null) {
      content = Semantics(
        button: true,
        enabled: _enabled,
        label: widget.semanticLabel,
        child: content,
      );
    }

    return MouseRegion(
      cursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) {
        if (_active && mounted && !_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_active && mounted && _hovered) setState(() => _hovered = false);
      },
      child: GestureDetector(
        behavior: widget.behavior,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed == null
            ? null
            : () {
                if (widget.enableHaptic) {
                  SwiftHaptics.selection();
                }
                widget.onPressed!();
              },
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                SwiftHaptics.light();
                widget.onLongPress!();
              },
        child: content,
      ),
    );
  }
}

/// SwiftUI 按钮视觉变体
enum SwiftButtonStyle {
  plain,
  tinted,
  filled,
  glass,
  destructive,
}

/// SwiftUI 风格通用按钮，支持纯图标、图文胶囊与主要操作按钮。
class SwiftButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String? label;
  final IconData? icon;
  final IconData? trailingIcon;
  final Widget? child;
  final SwiftButtonStyle style;
  final double? radius;
  final EdgeInsetsGeometry? padding;
  final double iconSize;
  final double fontSize;
  final Color? tintColor;
  final bool compact;
  final bool enableHaptic;
  final String? semanticLabel;

  const SwiftButton({
    super.key,
    required this.onPressed,
    this.label,
    this.icon,
    this.trailingIcon,
    this.child,
    this.style = SwiftButtonStyle.plain,
    this.radius,
    this.padding,
    this.iconSize = 16,
    this.fontSize = 13.5,
    this.tintColor,
    this.compact = false,
    this.enableHaptic = false,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final accent = tintColor ?? SwiftColors.accent(context);
    final isDark = SwiftColors.isDark(context);

    Color bg;
    Color fg;
    BorderSide border = BorderSide.none;

    switch (style) {
      case SwiftButtonStyle.plain:
        bg = CupertinoColors.transparent;
        fg = tintColor ?? SwiftColors.label(context);
      case SwiftButtonStyle.tinted:
        bg = accent.withValues(alpha: isDark ? 0.18 : 0.11);
        fg = accent;
      case SwiftButtonStyle.filled:
        bg = accent;
        fg = CupertinoColors.white;
      case SwiftButtonStyle.glass:
        bg = CupertinoColors.transparent;
        fg = tintColor ?? SwiftColors.label(context);
      case SwiftButtonStyle.destructive:
        final red = SwiftColors.red(context);
        bg = red.withValues(alpha: isDark ? 0.18 : 0.10);
        fg = red;
    }

    final isIconOnly = child == null && label == null && icon != null;
    final effectivePadding = padding ??
        (isIconOnly
            ? EdgeInsets.all(compact ? 6 : 8)
            : EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: compact ? 6 : 9,
              ));
    final effectiveRadius =
        radius ?? (isIconOnly ? SwiftRadius.xs : SwiftRadius.sm);

    final Widget inner = Align(
      alignment: Alignment.center,
      widthFactor: 1.0,
      heightFactor: 1.0,
      child: child ??
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) Icon(icon, size: iconSize, color: fg),
              if (icon != null && label != null) const SizedBox(width: 6),
              if (label != null)
                Flexible(
                  child: Text(
                    label!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: SwiftTypography.subheadline(
                      context,
                      color: fg,
                      weight: style == SwiftButtonStyle.filled
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ).copyWith(fontSize: fontSize),
                  ),
                ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 4),
                Icon(
                  trailingIcon,
                  size: iconSize - 3,
                  color: fg.withValues(alpha: 0.72),
                ),
              ],
            ],
          ),
    );

    final pressable = SwiftPressable(
      onPressed: onPressed,
      pressedScale: isIconOnly ? 0.91 : 0.965,
      radius: effectiveRadius,
      padding: effectivePadding,
      backgroundColor: bg,
      borderSide: border,
      enableHaptic: enableHaptic,
      semanticLabel: semanticLabel ?? label,
      child: inner,
    );

    if (style == SwiftButtonStyle.glass) {
      return SwiftMaterialSurface(
        tier: SwiftMaterialTier.thin,
        radius: effectiveRadius,
        showBorder: true,
        showShadow: false,
        child: pressable,
      );
    }

    return pressable;
  }
}
