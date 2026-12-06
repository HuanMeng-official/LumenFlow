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

/// 纯图标返回按钮（无上一页标题文字，保留物理按压反馈与移动端触觉）。
class SwiftBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const SwiftBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SwiftPressable(
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      pressedScale: 0.88,
      radius: SwiftRadius.pill,
      enableHaptic: true,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Icon(
        CupertinoIcons.chevron_back,
        size: 22,
        color: SwiftColors.accent(context),
      ),
    );
  }
}

/// 统一的 Apple Vibrancy 磨砂半透明导航栏（实现 `ObstructingPreferredSizeWidget`）。
///
/// 相比 `CupertinoNavigationBar` 的纯灰高斯模糊：
/// - 采用 `buildSwiftGlassFilter`（高斯模糊 + 1.45× Vibrancy 鲜活度提亮）与顶部玻璃高光渐变；
/// - `shouldFullyObstruct` 恒为 `false`，确保列表内容可全出血滚入顶栏玻璃下方；
/// - 始终仅显示纯 `<` 返回图标，不显示冗长上一页文字。
class SwiftGlassNavigationBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  final Widget? leading;
  final Widget? middle;
  final Widget? trailing;
  final bool automaticallyImplyLeading;

  const SwiftGlassNavigationBar({
    super.key,
    this.leading,
    this.middle,
    this.trailing,
    this.automaticallyImplyLeading = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(44.0);

  @override
  bool shouldFullyObstruct(BuildContext context) => false;

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final topPadding = MediaQuery.paddingOf(context).top;
    final fillColor = SwiftColors.materialFill(
      context,
      SwiftMaterialTier.regular,
    );
    final sigma = SwiftColors.materialBlurSigma(
      context,
      SwiftMaterialTier.regular,
    );
    final shouldShowBack = leading == null &&
        automaticallyImplyLeading &&
        (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);

    final topColor = Color.alphaBlend(
      const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.06 : 0.16),
      fillColor,
    );

    return ClipRect(
      child: BackdropFilter(
        filter: buildSwiftGlassFilter(sigma),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, fillColor],
            ),
            border: Border(
              bottom: BorderSide(
                color: isDark
                    ? SwiftColors.specularRim(context)
                    : SwiftColors.hairline(context),
                width: 0.5,
              ),
            ),
          ),
          child: SizedBox(
            height: 44.0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: IconTheme.merge(
                data: IconThemeData(
                  color: SwiftColors.accent(context),
                  size: 22,
                ),
                child: DefaultTextStyle(
                  style: SwiftTypography.headline(context).copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: NavigationToolbar(
                    leading: leading ??
                        (shouldShowBack ? const SwiftBackButton() : null),
                    middle: middle,
                    trailing: trailing,
                    middleSpacing: 6,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 统一的 Apple Vibrancy 磨砂半透明导航栏工厂。
///
/// 始终只显示纯 `<` 返回图标（不显示「< 设置」「< 对话记录」等冗长上一页文字）。
ObstructingPreferredSizeWidget buildSwiftNavigationBar(
  BuildContext context, {
  Widget? leading,
  Widget? middle,
  Widget? trailing,
  String? previousPageTitle,
  bool automaticallyImplyLeading = true,
}) {
  return SwiftGlassNavigationBar(
    leading: leading,
    middle: middle,
    trailing: trailing,
    automaticallyImplyLeading: automaticallyImplyLeading,
  );
}

/// 专为磨砂玻璃弹窗打造的半透明内嵌输入框（对齐 iOS Alert 输入槽视觉）。
///
/// 避免纯白实体输入框贴在毛玻璃上显得突兀：
/// - 采用半透明微凹槽填充（亮色白玻璃 38% / 暗色黑玻璃 26%）+ 0.5px 细边框；
/// - 聚焦时平滑过渡为柔和强调色细边，字号与内边距紧凑贴合原生 iOS Alert 比例。
class SwiftDialogTextField extends StatefulWidget {
  final TextEditingController controller;
  final String? placeholder;
  final bool autofocus;
  final int? minLines;
  final int? maxLines;
  final ValueChanged<String>? onSubmitted;

  const SwiftDialogTextField({
    super.key,
    required this.controller,
    this.placeholder,
    this.autofocus = false,
    this.minLines,
    this.maxLines = 1,
    this.onSubmitted,
  });

  @override
  State<SwiftDialogTextField> createState() => _SwiftDialogTextFieldState();
}

class _SwiftDialogTextFieldState extends State<SwiftDialogTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final fillColor = isDark
        ? const Color(0xFF000000).withValues(alpha: 0.26)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.36);
    final idleBorder = isDark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.14)
        : const Color(0xFF3C3C43).withValues(alpha: 0.18);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      decoration: SwiftShape.decoration(
        radius: 8,
        color: fillColor,
        side: BorderSide(
          color: _focused ? SwiftColors.accentBorder(context) : idleBorder,
          width: _focused ? 1.0 : 0.5,
        ),
      ),
      child: CupertinoTextField(
        controller: widget.controller,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        placeholder: widget.placeholder,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        onSubmitted: widget.onSubmitted,
        clearButtonMode: widget.maxLines == 1
            ? OverlayVisibilityMode.editing
            : OverlayVisibilityMode.never,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: const BoxDecoration(color: CupertinoColors.transparent),
        cursorColor: SwiftColors.accent(context),
        style: SwiftTypography.body(context).copyWith(
          fontSize: 14.5,
          height: 1.35,
        ),
        placeholderStyle: SwiftTypography.body(
          context,
          color: SwiftColors.labelTertiary(context),
        ).copyWith(
          fontSize: 14.5,
          height: 1.35,
        ),
      ),
    );
  }
}

/// SwiftUI / iOS 原生风格弹窗操作项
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

/// 原生 iOS / SwiftUI `.alert()` 风格磨砂弹窗。
///
/// 还原苹果原生 Alert 的核心视觉与动效特征：
/// - 270px 经典宽度（含自定义输入内容时放宽至 296px）、14px 连续超椭圆磨砂材质；
/// - 正文区与操作区由 0.5px 贯穿发丝线分隔，双按钮由 0.5px 竖线平分、44px 满格纯文字点击反馈；
/// - iOS 标志性的 `1.10 → 1.0` 弹簧落定入场动画 + `Esc` 快捷关闭。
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
  Color? get barrierColor => CupertinoColors.black.withValues(alpha: 0.24);

  @override
  String? get barrierLabel => 'Dismiss alert';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 220);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 140);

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
    final isDark = SwiftColors.isDark(context);
    final horizontalActions = widget.actions.length == 2;
    final alertWidth = widget.content != null ? 296.0 : 270.0;
    final dividerColor = isDark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.16)
        : const Color(0xFF3C3C43).withValues(alpha: 0.22);
    final surfaceFill = isDark
        ? const Color(0xFF26262E).withValues(alpha: 0.52)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.50);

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
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _springController,
                widget.routeAnimation,
              ]),
              builder: (context, child) {
                final reversing =
                    widget.routeAnimation.status == AnimationStatus.reverse;
                final double opacity;
                final double scale;
                if (reversing) {
                  opacity = Curves.easeOut.transform(widget.routeAnimation.value);
                  scale = 1.0;
                } else {
                  final p = _springController.value;
                  opacity = p.clamp(0.0, 1.0);
                  // 原生 iOS Alert 标志性微缩落定：1.10 → 1.0
                  scale = 1.10 - 0.10 * p;
                }
                return Opacity(
                  opacity: opacity,
                  child: Transform.scale(scale: scale, child: child),
                );
              },
              child: SizedBox(
                width: alertWidth,
                child: SwiftMaterialSurface(
                  tier: SwiftMaterialTier.elevated,
                  radius: 14,
                  colorOverride: surfaceFill,
                  showBorder: true,
                  showShadow: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 19, 16, 19),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              textAlign: TextAlign.center,
                              style: SwiftTypography.headline(context).copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                height: 1.28,
                              ),
                            ),
                            if (widget.message != null &&
                                widget.message!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.message!,
                                textAlign: TextAlign.center,
                                style: SwiftTypography.footnote(
                                  context,
                                  color: SwiftColors.label(context)
                                      .withValues(alpha: 0.86),
                                ).copyWith(fontSize: 13, height: 1.38),
                              ),
                            ],
                            if (widget.content != null) ...[
                              const SizedBox(height: 12),
                              widget.content!,
                            ],
                          ],
                        ),
                      ),
                      if (widget.actions.isNotEmpty) ...[
                        Container(height: 0.5, color: dividerColor),
                        if (horizontalActions)
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _SwiftAlertActionCell(
                                    action: widget.actions[0],
                                  ),
                                ),
                                Container(width: 0.5, color: dividerColor),
                                Expanded(
                                  child: _SwiftAlertActionCell(
                                    action: widget.actions[1],
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (int i = 0; i < widget.actions.length; i++) ...[
                                if (i > 0)
                                  Container(height: 0.5, color: dividerColor),
                                _SwiftAlertActionCell(
                                  action: widget.actions[i],
                                ),
                              ],
                            ],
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
    );
  }
}

class _SwiftAlertActionCell extends StatefulWidget {
  final SwiftDialogAction action;

  const _SwiftAlertActionCell({required this.action});

  @override
  State<_SwiftAlertActionCell> createState() => _SwiftAlertActionCellState();
}

class _SwiftAlertActionCellState extends State<_SwiftAlertActionCell> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    final Color textColor = action.isDestructive
        ? SwiftColors.red(context)
        : SwiftColors.accent(context);
    final Color bg = _pressed
        ? SwiftColors.pressFill(context)
        : (_hovered
            ? SwiftColors.hoverFill(context)
            : CupertinoColors.transparent);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          if (action.isDestructive) {
            SwiftHaptics.medium();
          } else {
            SwiftHaptics.selection();
          }
          action.onPressed?.call();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          constraints: const BoxConstraints(minHeight: 44),
          color: bg,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Text(
            action.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: SwiftTypography.body(context, color: textColor).copyWith(
              fontSize: 17,
              height: 1.2,
              fontWeight: action.isDefault ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

/// 原生 iOS / SwiftUI 磨砂底部操作菜单项。
class SwiftActionSheetAction {
  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final bool isDefault;
  final bool isDestructive;

  const SwiftActionSheetAction({
    this.label,
    this.child,
    this.onPressed,
    this.isDefault = false,
    this.isDestructive = false,
  }) : assert(label != null || child != null);
}

/// 原生 iOS 风格 Vibrancy 磨砂底部操作表（替代陈旧发灰的 `CupertinoActionSheet`）。
///
/// 采用与 `showSwiftAlertDialog` 完全一致的 Apple 玻璃光学材质：
/// - 轻盈 24% 遮罩 + 鲜活度提亮实时毛玻璃 + 镜面高光亮边 + 0.5px 贯穿发丝分割线；
/// - 独立底部取消玻璃胶囊 + `SwiftSpring.snappy` 底部弹簧滑入 + `Esc` 快捷关闭。
Future<T?> showSwiftActionSheet<T>({
  required BuildContext context,
  String? title,
  String? message,
  Widget? header,
  required List<SwiftActionSheetAction> actions,
  String? cancelLabel,
  VoidCallback? onCancel,
  bool barrierDismissible = true,
}) {
  return Navigator.of(context, rootNavigator: false).push<T>(
    _SwiftActionSheetRoute<T>(
      title: title,
      message: message,
      header: header,
      actions: actions,
      cancelLabel: cancelLabel,
      onCancel: onCancel,
      barrierDismissible: barrierDismissible,
    ),
  );
}

class _SwiftActionSheetRoute<T> extends PopupRoute<T> {
  final String? title;
  final String? message;
  final Widget? header;
  final List<SwiftActionSheetAction> actions;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  @override
  final bool barrierDismissible;

  _SwiftActionSheetRoute({
    required this.title,
    required this.message,
    required this.header,
    required this.actions,
    required this.cancelLabel,
    required this.onCancel,
    required this.barrierDismissible,
  });

  @override
  Color? get barrierColor => CupertinoColors.black.withValues(alpha: 0.24);

  @override
  String? get barrierLabel => 'Dismiss action sheet';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 280);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _SwiftActionSheetOverlay(
      routeAnimation: animation,
      title: title,
      message: message,
      header: header,
      actions: actions,
      cancelLabel: cancelLabel,
      onCancel: onCancel,
      barrierDismissible: barrierDismissible,
    );
  }
}

class _SwiftActionSheetOverlay extends StatefulWidget {
  final Animation<double> routeAnimation;
  final String? title;
  final String? message;
  final Widget? header;
  final List<SwiftActionSheetAction> actions;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final bool barrierDismissible;

  const _SwiftActionSheetOverlay({
    required this.routeAnimation,
    required this.title,
    required this.message,
    required this.header,
    required this.actions,
    required this.cancelLabel,
    required this.onCancel,
    required this.barrierDismissible,
  });

  @override
  State<_SwiftActionSheetOverlay> createState() =>
      _SwiftActionSheetOverlayState();
}

class _SwiftActionSheetOverlayState extends State<_SwiftActionSheetOverlay>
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
    final isDark = SwiftColors.isDark(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final dividerColor = isDark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.16)
        : const Color(0xFF3C3C43).withValues(alpha: 0.22);
    final surfaceFill = isDark
        ? const Color(0xFF26262E).withValues(alpha: 0.52)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.50);
    final cancelFill = isDark
        ? const Color(0xFF2A2A33).withValues(alpha: 0.62)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.62);
    final hasHeader = (widget.title != null && widget.title!.isNotEmpty) ||
        (widget.message != null && widget.message!.isNotEmpty) ||
        widget.header != null;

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
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _springController,
                    widget.routeAnimation,
                  ]),
                  builder: (context, child) {
                    final reversing = widget.routeAnimation.status ==
                        AnimationStatus.reverse;
                    final progress = reversing
                        ? Curves.easeIn.transform(widget.routeAnimation.value)
                        : _springController.value;
                    final opacity = progress.clamp(0.0, 1.0);
                    final dy = (1.0 - progress) * 44.0;
                    return Opacity(
                      opacity: opacity,
                      child: Transform.translate(
                        offset: Offset(0, dy),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwiftMaterialSurface(
                        tier: SwiftMaterialTier.elevated,
                        radius: 14,
                        colorOverride: surfaceFill,
                        showBorder: true,
                        showShadow: true,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: (screenHeight * 0.68).clamp(200.0, 620.0),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (hasHeader)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      14,
                                      16,
                                      13,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (widget.title != null &&
                                            widget.title!.isNotEmpty)
                                          Text(
                                            widget.title!,
                                            textAlign: TextAlign.center,
                                            style: SwiftTypography.footnote(
                                              context,
                                              color: SwiftColors.labelSecondary(
                                                context,
                                              ),
                                            ).copyWith(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        if (widget.message != null &&
                                            widget.message!.isNotEmpty) ...[
                                          if (widget.title != null &&
                                              widget.title!.isNotEmpty)
                                            const SizedBox(height: 4),
                                          Text(
                                            widget.message!,
                                            textAlign: TextAlign.center,
                                            style: SwiftTypography.footnote(
                                              context,
                                              color: SwiftColors.labelSecondary(
                                                context,
                                              ),
                                            ).copyWith(
                                              fontSize: 12.5,
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                        if (widget.header != null) ...[
                                          if ((widget.title != null &&
                                                  widget.title!.isNotEmpty) ||
                                              (widget.message != null &&
                                                  widget.message!.isNotEmpty))
                                            const SizedBox(height: 8),
                                          widget.header!,
                                        ],
                                      ],
                                    ),
                                  ),
                                for (int i = 0;
                                    i < widget.actions.length;
                                    i++) ...[
                                  if (hasHeader || i > 0)
                                    Container(height: 0.5, color: dividerColor),
                                  _SwiftActionSheetCell(
                                    action: widget.actions[i],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (widget.cancelLabel != null) ...[
                        const SizedBox(height: 8),
                        SwiftMaterialSurface(
                          tier: SwiftMaterialTier.elevated,
                          radius: 14,
                          colorOverride: cancelFill,
                          showBorder: true,
                          showShadow: true,
                          child: _SwiftActionSheetCell(
                            action: SwiftActionSheetAction(
                              label: widget.cancelLabel!,
                              isDefault: true,
                              onPressed: widget.onCancel ??
                                  () => Navigator.of(context).pop(),
                            ),
                          ),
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
    );
  }
}

class _SwiftActionSheetCell extends StatefulWidget {
  final SwiftActionSheetAction action;

  const _SwiftActionSheetCell({required this.action});

  @override
  State<_SwiftActionSheetCell> createState() => _SwiftActionSheetCellState();
}

class _SwiftActionSheetCellState extends State<_SwiftActionSheetCell> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    final Color textColor = action.isDestructive
        ? SwiftColors.red(context)
        : SwiftColors.accent(context);
    final Color bg = _pressed
        ? SwiftColors.pressFill(context)
        : (_hovered
            ? SwiftColors.hoverFill(context)
            : CupertinoColors.transparent);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          if (action.isDestructive) {
            SwiftHaptics.medium();
          } else {
            SwiftHaptics.selection();
          }
          action.onPressed?.call();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          constraints: const BoxConstraints(minHeight: 52),
          color: bg,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: DefaultTextStyle(
            style: SwiftTypography.body(context, color: textColor).copyWith(
              fontSize: 17,
              height: 1.25,
              fontWeight: action.isDefault ? FontWeight.w600 : FontWeight.w400,
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: textColor, size: 19),
              child: action.child ??
                  Text(
                    action.label!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
