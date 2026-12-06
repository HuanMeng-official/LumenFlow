import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../motion/swift_haptics.dart';
import '../motion/swift_spring.dart';
import '../tokens/swift_shape.dart';
import '../tokens/swift_tokens.dart';
import 'swift_material_surface.dart';
import 'swift_pressable.dart';

/// 通用连续曲率超椭圆卡片容器（带 0.5px 暗色镜面高光描边 / 亮色发丝边）。
class SwiftCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final bool showBorder;
  final VoidCallback? onPressed;

  const SwiftCard({
    super.key,
    required this.child,
    this.radius = SwiftRadius.sm,
    this.padding,
    this.margin,
    this.color,
    this.borderColor,
    this.showBorder = true,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final bg = color ?? SwiftColors.surface(context);
    final border = borderColor ??
        (isDark
            ? SwiftColors.specularRim(context)
            : SwiftColors.hairline(context));

    Widget content = DecoratedBox(
      decoration: SwiftShape.decoration(
        radius: radius,
        color: bg,
        side: showBorder
            ? BorderSide(color: border, width: 0.5)
            : BorderSide.none,
      ),
      child: SwiftSquircleClip(
        radius: radius,
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );

    if (onPressed != null) {
      content = SwiftPressable(
        onPressed: onPressed,
        radius: radius,
        pressedScale: 0.985,
        enableHaptic: true,
        child: content,
      );
    }

    if (margin != null) {
      return Padding(padding: margin!, child: content);
    }
    return content;
  }
}

/// 通用 SwiftUI 列表行（带桌面 Hover 高亮、按压物理缩放、超椭圆裁切与移动端震动）。
class SwiftListRow extends StatelessWidget {
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final bool selected;
  final double radius;
  final EdgeInsetsGeometry padding;

  const SwiftListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.selected = false,
    this.radius = 0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
  });

  @override
  Widget build(BuildContext context) {
    return SwiftPressable(
      onPressed: onPressed,
      onLongPress: onLongPress,
      radius: radius,
      pressedScale: radius > 0 ? 0.985 : 0.994,
      enableHaptic: onPressed != null,
      backgroundColor:
          selected ? SwiftColors.accentFill(context) : CupertinoColors.transparent,
      hoverColor: selected
          ? SwiftColors.accentFill(context)
          : SwiftColors.hoverFill(context),
      padding: padding,
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                title,
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  subtitle!,
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// 语义小胶囊徽标（如模型能力标签、计数、状态提示）。
class SwiftBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? color;
  final Color? backgroundColor;

  const SwiftBadge({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final fg = color ?? SwiftColors.accent(context);
    final bg = backgroundColor ??
        fg.withValues(alpha: SwiftColors.isDark(context) ? 0.18 : 0.11);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: SwiftShape.decoration(
        radius: 6.5,
        color: bg,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11.5, color: fg),
            const SizedBox(width: 3.5),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SwiftTypography.caption(
              context,
              color: fg,
              tabularFigures: true,
            ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// 统一的半透明磨砂移动端 `CupertinoNavigationBar` 工厂。
CupertinoNavigationBar buildSwiftNavigationBar(
  BuildContext context, {
  Widget? leading,
  Widget? middle,
  Widget? trailing,
  String? previousPageTitle,
  bool automaticallyImplyLeading = true,
}) {
  return CupertinoNavigationBar(
    backgroundColor: SwiftColors.materialFill(
      context,
      SwiftMaterialTier.regular,
    ),
    automaticallyImplyLeading: automaticallyImplyLeading,
    previousPageTitle: previousPageTitle,
    leading: leading,
    middle: middle,
    trailing: trailing,
    border: Border(
      bottom: BorderSide(
        color: SwiftColors.hairline(context),
        width: 0.5,
      ),
    ),
  );
}

/// SwiftUI 风格物理弹簧弹窗操作项
class SwiftDialogAction {
  final String label;
  final VoidCallback? onPressed;
  final bool isDefault;
  final bool isDestructive;

  const SwiftDialogAction({
    required this.label,
    this.onPressed,
    this.isDefault = false,
    this.isDestructive = false,
  });
}

/// 物理弹簧半透明居中 Alert 弹窗（替代生硬的 `CupertinoAlertDialog`）。
Future<T?> showSwiftAlertDialog<T>({
  required BuildContext context,
  required String title,
  String? message,
  Widget? content,
  required List<SwiftDialogAction> actions,
  bool barrierDismissible = true,
}) {
  return Navigator.of(context, rootNavigator: false).push<T>(
    _SwiftAlertRoute<T>(
      title: title,
      message: message,
      content: content,
      actions: actions,
      barrierDismissible: barrierDismissible,
    ),
  );
}

class _SwiftAlertRoute<T> extends PopupRoute<T> {
  final String title;
  final String? message;
  final Widget? content;
  final List<SwiftDialogAction> actions;
  @override
  final bool barrierDismissible;

  _SwiftAlertRoute({
    required this.title,
    required this.message,
    required this.content,
    required this.actions,
    required this.barrierDismissible,
  });

  @override
  Color? get barrierColor => CupertinoColors.black.withValues(alpha: 0.36);

  @override
  String? get barrierLabel => 'Dismiss alert';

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
    return _SwiftAlertOverlay(
      routeAnimation: animation,
      title: title,
      message: message,
      content: content,
      actions: actions,
      barrierDismissible: barrierDismissible,
    );
  }
}

class _SwiftAlertOverlay extends StatefulWidget {
  final Animation<double> routeAnimation;
  final String title;
  final String? message;
  final Widget? content;
  final List<SwiftDialogAction> actions;
  final bool barrierDismissible;

  const _SwiftAlertOverlay({
    required this.routeAnimation,
    required this.title,
    required this.message,
    required this.content,
    required this.actions,
    required this.barrierDismissible,
  });

  @override
  State<_SwiftAlertOverlay> createState() => _SwiftAlertOverlayState();
}

class _SwiftAlertOverlayState extends State<_SwiftAlertOverlay>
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
    final horizontalActions = widget.actions.length <= 2;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (widget.barrierDismissible) {
            Navigator.of(context).maybePop();
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _springController,
                widget.routeAnimation,
              ]),
              builder: (context, child) {
                final reversing =
                    widget.routeAnimation.status == AnimationStatus.reverse;
                final p = reversing
                    ? Curves.easeIn.transform(widget.routeAnimation.value)
                    : _springController.value;
                final scale = 0.90 + 0.10 * p;
                return Opacity(
                  opacity: p.clamp(0.0, 1.0),
                  child: Transform.scale(scale: scale, child: child),
                );
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: SwiftMaterialSurface(
                  tier: SwiftMaterialTier.elevated,
                  radius: 20,
                  showShadow: true,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: SwiftTypography.headline(context),
                      ),
                      if (widget.message != null &&
                          widget.message!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.message!,
                          textAlign: TextAlign.center,
                          style: SwiftTypography.footnote(
                            context,
                            color: SwiftColors.labelSecondary(context),
                          ).copyWith(fontSize: 13.5, height: 1.45),
                        ),
                      ],
                      if (widget.content != null) ...[
                        const SizedBox(height: 12),
                        widget.content!,
                      ],
                      const SizedBox(height: 18),
                      if (horizontalActions)
                        Row(
                          children: [
                            for (int i = 0; i < widget.actions.length; i++) ...[
                              if (i > 0) const SizedBox(width: 10),
                              Expanded(
                                child: _buildActionButton(
                                  context,
                                  widget.actions[i],
                                ),
                              ),
                            ],
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (int i = 0; i < widget.actions.length; i++) ...[
                              if (i > 0) const SizedBox(height: 8),
                              _buildActionButton(context, widget.actions[i]),
                            ],
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, SwiftDialogAction action) {
    final style = action.isDestructive
        ? SwiftButtonStyle.destructive
        : action.isDefault
            ? SwiftButtonStyle.filled
            : SwiftButtonStyle.glass;

    return SwiftButton(
      label: action.label,
      style: style,
      radius: 12,
      enableHaptic: true,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onPressed: () {
        if (action.isDestructive) {
          SwiftHaptics.medium();
        }
        action.onPressed?.call();
      },
    );
  }
}
