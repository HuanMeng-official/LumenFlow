import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/swift_haptics.dart';
import '../motion/swift_spring.dart';
import '../tokens/swift_shape.dart';
import '../tokens/swift_tokens.dart';
import 'swift_controls.dart';
import 'swift_material_surface.dart';
import 'swift_pressable.dart';

/// 通用连续曲率超椭圆卡片容器（带 0.5px 暗色镜面高光描边 / 亮色发丝边）。
///
/// 在 Liquid Glass 作用域（[SwiftGlassScope]）内遵循「写字台玻璃板扁平化」原则：
/// - 不可点击的只读卡片（onPressed == null 且未显式指定 color / borderColor）默认压扁在玻璃平面上，
///   去除冗余卡片背景与边框，避免「玻璃里套一堆玻璃卡片」；
/// - 可点击卡片（onPressed != null）保留半透明凹槽与镜面描边，一眼区分可交互热区。
class SwiftCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final bool showBorder;
  final bool flattenInGlass;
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
    this.flattenInGlass = true,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final inGlass = SwiftGlassScope.of(context);
    final flatten = inGlass &&
        flattenInGlass &&
        onPressed == null &&
        color == null &&
        borderColor == null;

    if (flatten) {
      Widget plain = padding != null
          ? Padding(padding: padding!, child: child)
          : child;
      if (margin != null) {
        return Padding(padding: margin!, child: plain);
      }
      return plain;
    }

    final bg = color ??
        (inGlass ? SwiftGlassScope.cardFill(context) : SwiftColors.surface(context));
    final border = borderColor ??
        (inGlass
            ? SwiftGlassScope.cardBorder(context)
            : (isDark
                ? SwiftColors.specularRim(context)
                : SwiftColors.hairline(context)));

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
    final rowContent = Row(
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
    );

    if (onPressed == null && onLongPress == null) {
      return Container(
        padding: padding,
        decoration: SwiftShape.decoration(
          radius: radius,
          color: selected
              ? SwiftColors.accentFill(context)
              : CupertinoColors.transparent,
        ),
        child: rowContent,
      );
    }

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
      child: rowContent,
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

/// 统一的 iOS 26 / macOS 26 悬浮 Liquid Glass 胶囊导航栏（实现 ObstructingPreferredSizeWidget）。
///
/// 相比旧版贴边平铺白条：
/// 1. 左侧返回钮、中间标题与右侧操作区各自包裹于真实折射 Liquid Glass 悬浮胶囊中；
/// 2. shouldFullyObstruct 恒为 false，列表与内容可全出血滚至屏幕顶端并从胶囊之间及背后透出折射；
/// 3. 始终仅显示纯 < 返回图标，不显示冗长上一页文字。
class SwiftGlassNavigationBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  final Widget? leading;
  final Widget? middle;
  final Widget? trailing;
  final bool automaticallyImplyLeading;
  final bool? wrapTrailingInGlass;

  const SwiftGlassNavigationBar({
    super.key,
    this.leading,
    this.middle,
    this.trailing,
    this.automaticallyImplyLeading = true,
    this.wrapTrailingInGlass,
  });

  @override
  Size get preferredSize => const Size.fromHeight(54.0);

  @override
  bool shouldFullyObstruct(BuildContext context) => false;

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final topPadding = MediaQuery.paddingOf(context).top;
    final shouldShowBack = leading == null &&
        automaticallyImplyLeading &&
        (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);

    final Widget? leadingSlot = leading != null
        ? SwiftMaterialSurface(
            tier: SwiftMaterialTier.elevated,
            radius: SwiftRadius.pill,
            showBorder: true,
            showShadow: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              child: Center(widthFactor: 1.0, child: leading!),
            ),
          )
        : (shouldShowBack
            ? SwiftMaterialSurface(
                tier: SwiftMaterialTier.elevated,
                radius: SwiftRadius.pill,
                showBorder: true,
                showShadow: true,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(child: SwiftBackButton()),
                ),
              )
            : null);

    final Widget? middleSlot = middle != null
        ? SwiftMaterialSurface(
            tier: SwiftMaterialTier.elevated,
            radius: SwiftRadius.pill,
            showBorder: true,
            showShadow: true,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DefaultTextStyle(
              style: SwiftTypography.headline(context).copyWith(
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: middle!,
            ),
          )
        : null;

    /*
     * macOS 26 / iOS 26 液态玻璃规范：实心主操作按钮（保存/确认/导入等）本身即为独立悬浮胶囊，
     * 外圈不再套一层玻璃边框；纯图标或次级文本操作才包裹于液态玻璃胶囊内。
     */
    final bool shouldWrapTrailing = wrapTrailingInGlass ??
        !(trailing is SwiftButton &&
            ((trailing! as SwiftButton).style == SwiftButtonStyle.filled ||
                (trailing! as SwiftButton).style ==
                    SwiftButtonStyle.destructive));

    final Widget? trailingSlot = trailing != null
        ? (shouldWrapTrailing
            ? SwiftMaterialSurface(
                tier: SwiftMaterialTier.elevated,
                radius: SwiftRadius.pill,
                showBorder: true,
                showShadow: true,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 34),
                  child: Center(widthFactor: 1.0, child: trailing!),
                ),
              )
            : ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: Center(widthFactor: 1.0, child: trailing!),
              ))
        : null;

    return Stack(
      children: [
        // 顶边极薄渐隐，避免内容在状态栏边缘硬切同时保持胶囊内清晰折射
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topPadding + 20,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [
                          const Color(0xFF0A0B10).withValues(alpha: 0.78),
                          const Color(0xFF0A0B10).withValues(alpha: 0.0),
                        ]
                      : [
                          const Color(0xFFEEF1F8).withValues(alpha: 0.78),
                          const Color(0xFFEEF1F8).withValues(alpha: 0.0),
                        ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12, topPadding + 6, 12, 6),
          child: SizedBox(
            height: 42.0,
            child: SwiftGlassLayer(
              tier: SwiftMaterialTier.elevated,
              showShadow: true,
              child: IconTheme.merge(
                data: IconThemeData(
                  color: SwiftColors.label(context),
                  size: 20,
                ),
                child: NavigationToolbar(
                  leading: leadingSlot,
                  middle: middleSlot,
                  trailing: trailingSlot,
                  middleSpacing: 8,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 统一的 Apple Vibrancy 磨砂半透明导航栏工厂。
///
/// 始终只显示纯 < 返回图标（不显示「< 设置」「< 对话记录」等冗长上一页文字）。
ObstructingPreferredSizeWidget buildSwiftNavigationBar(
  BuildContext context, {
  Widget? leading,
  Widget? middle,
  Widget? trailing,
  String? previousPageTitle,
  bool automaticallyImplyLeading = true,
  bool? wrapTrailingInGlass,
}) {
  return SwiftGlassNavigationBar(
    leading: leading,
    middle: middle,
    trailing: trailing,
    automaticallyImplyLeading: automaticallyImplyLeading,
    wrapTrailingInGlass: wrapTrailingInGlass,
  );
}

/// 专为磨砂玻璃弹窗打造的半透明内嵌输入框（对齐 iOS Alert 输入槽视觉）。
///
/// 避免纯白实体输入框贴在毛玻璃上显得突兀：
/// 1. 采用半透明微凹槽填充（亮色白玻璃 38% / 暗色黑玻璃 26%）+ 0.5px 细边框；
/// 2. 聚焦时平滑过渡为柔和强调色细边，字号与内边距紧凑贴合原生 iOS Alert 比例。
class SwiftDialogTextField extends StatefulWidget {
  final TextEditingController controller;
  final String? placeholder;
  final bool autofocus;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final Widget? suffixIcon;
  final VoidCallback? onSuffixTap;
  final int? minLines;
  final int? maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const SwiftDialogTextField({
    super.key,
    required this.controller,
    this.placeholder,
    this.autofocus = false,
    this.obscureText = false,
    this.textInputAction,
    this.suffixIcon,
    this.onSuffixTap,
    this.minLines,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<SwiftDialogTextField> createState() => _SwiftDialogTextFieldState();
}

class _SwiftDialogTextFieldState extends State<SwiftDialogTextField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SwiftTextField(
      controller: widget.controller,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      obscureText: widget.obscureText,
      textInputAction: widget.textInputAction,
      suffixIcon: widget.suffixIcon,
      onSuffixTap: widget.onSuffixTap,
      placeholder: widget.placeholder,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      radius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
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

/// 原生 iOS / SwiftUI .alert() 风格磨砂弹窗。
///
/// 还原苹果原生 Alert 的核心视觉与动效特征：
/// 1. 270px 经典宽度（含自定义输入内容时放宽至 296px）、14px 连续超椭圆磨砂材质；
/// 2. 正文区与操作区由 0.5px 贯穿发丝线分隔，双按钮由 0.5px 竖线平分、44px 满格纯文字点击反馈；
/// 3. iOS 标志性的 1.10 → 1.0 弹簧落定入场动画 + Esc 快捷关闭。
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

  List<SwiftDialogAction> _orderedActions() {
    final list = widget.actions;
    if (list.length <= 1) return list;
    // iOS 26 / macOS 26 上下胶囊确认弹窗约定：主要/危险操作胶囊置顶，取消/次要胶囊置底。
    final first = list.first;
    final firstIsSecondary = !first.isDefault && !first.isDestructive;
    final hasPrimaryLater =
        list.skip(1).any((a) => a.isDefault || a.isDestructive);
    if (firstIsSecondary && hasPrimaryLater) {
      return [...list.skip(1), first];
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final orderedActions = _orderedActions();
    final alertWidth = widget.content != null ? 324.0 : 306.0;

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
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16) +
                MediaQuery.viewInsetsOf(context),
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _springController,
                widget.routeAnimation,
              ]),
              builder: (context, child) {
                final reversing =
                    widget.routeAnimation.status == AnimationStatus.reverse;
                final double scale;
                if (reversing) {
                  final opacity =
                      Curves.easeOut.transform(widget.routeAnimation.value);
                  scale = 0.96 + 0.04 * opacity;
                } else {
                  final p = _springController.value;
                  scale = 0.92 + 0.08 * p;
                }
                return Transform.scale(scale: scale, child: child);
              },
              child: GlassMaterializeTransition(
                animation: widget.routeAnimation,
                scaleFrom: 1.0,
                contentSigma: 4.5,
                child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: alertWidth,
                  maxHeight:
                      (MediaQuery.sizeOf(context).height -
                              MediaQuery.viewInsetsOf(context).vertical -
                              32)
                          .clamp(160.0, double.infinity),
                ),
                child: SwiftMaterialSurface(
                  tier: SwiftMaterialTier.elevated,
                  radius: 32,
                  showBorder: true,
                  showShadow: true,
                  child: SwiftGlassScope(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  textAlign: TextAlign.start,
                                  style: SwiftTypography.headline(context)
                                      .copyWith(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.25,
                                        height: 1.28,
                                      ),
                                ),
                                if (widget.message != null &&
                                    widget.message!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    widget.message!,
                                    textAlign: TextAlign.start,
                                    style: SwiftTypography.subheadline(
                                      context,
                                      color: SwiftColors.labelSecondary(
                                        context,
                                      ),
                                    ).copyWith(fontSize: 14, height: 1.42),
                                  ),
                                ],
                                if (widget.content != null) ...[
                                  const SizedBox(height: 14),
                                  widget.content!,
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (orderedActions.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (int i = 0;
                                    i < orderedActions.length;
                                    i++) ...[
                                  if (i > 0) const SizedBox(height: 8),
                                  _SwiftAlertActionPill(
                                    action: orderedActions[i],
                                    prominentSingle:
                                        orderedActions.length == 1,
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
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

class _SwiftAlertActionPill extends StatelessWidget {
  final SwiftDialogAction action;
  final bool prominentSingle;

  const _SwiftAlertActionPill({
    required this.action,
    required this.prominentSingle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = SwiftColors.isDark(context);
    final isDestructive = action.isDestructive;
    final isPrimary = !isDestructive && (action.isDefault || prominentSingle);

    final Color bg;
    final Color fg;
    final BorderSide? border;

    if (isDestructive) {
      bg = SwiftColors.red(context);
      fg = CupertinoColors.white;
      border = null;
    } else if (isPrimary) {
      bg = SwiftColors.accent(context);
      fg = CupertinoColors.white;
      border = null;
    } else {
      bg = isDark
          ? const Color(0xFFFFFFFF).withValues(alpha: 0.11)
          : const Color(0xFF000000).withValues(alpha: 0.06);
      fg = SwiftColors.label(context);
      border = BorderSide(
        color: isDark
            ? const Color(0xFFFFFFFF).withValues(alpha: 0.14)
            : const Color(0xFF000000).withValues(alpha: 0.04),
        width: 0.5,
      );
    }

    return SwiftPressable(
      onPressed: () {
        if (isDestructive) {
          SwiftHaptics.medium();
        } else {
          SwiftHaptics.selection();
        }
        action.onPressed?.call();
      },
      radius: SwiftRadius.pill,
      pressedScale: 0.97,
      backgroundColor: bg,
      borderSide: border,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 22),
        child: Center(
          child: Text(
            action.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: SwiftTypography.body(context, color: fg).copyWith(
              fontSize: 16,
              height: 1.25,
              fontWeight: FontWeight.w600,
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

/// 原生 iOS 风格 Vibrancy 磨砂底部操作表（替代陈旧发灰的 CupertinoActionSheet）。
///
/// 采用与 showSwiftAlertDialog 完全一致的 Apple 玻璃光学材质：
/// 1. 轻盈 24% 遮罩 + 鲜活度提亮实时毛玻璃 + 镜面高光亮边 + 0.5px 贯穿发丝分割线；
/// 2. 独立底部取消玻璃胶囊 + SwiftSpring.snappy 底部弹簧滑入 + Esc 快捷关闭。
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
                    final dy = (1.0 - progress) * 44.0;
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: child,
                    );
                  },
                  child: GlassMaterializeTransition(
                    animation: widget.routeAnimation,
                    alignment: Alignment.bottomCenter,
                    scaleFrom: 1.0,
                    contentSigma: 4.0,
                    child: SwiftGlassLayer(
                      tier: SwiftMaterialTier.elevated,
                      showShadow: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      SwiftMaterialSurface(
                        tier: SwiftMaterialTier.elevated,
                        radius: 30,
                        showBorder: true,
                        showShadow: true,
                        child: SwiftGlassScope(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  (screenHeight * 0.68).clamp(200.0, 620.0),
                            ),
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (hasHeader) ...[
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        12,
                                        8,
                                        12,
                                        10,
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
                                                color:
                                                    SwiftColors.labelSecondary(
                                                  context,
                                                ),
                                              ).copyWith(
                                                fontSize: 13.5,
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
                                                color:
                                                    SwiftColors.labelSecondary(
                                                  context,
                                                ),
                                              ).copyWith(
                                                fontSize: 12.5,
                                                height: 1.38,
                                              ),
                                            ),
                                          ],
                                          if (widget.header != null) ...[
                                            if ((widget.title != null &&
                                                    widget.title!.isNotEmpty) ||
                                                (widget.message != null &&
                                                    widget.message!
                                                        .isNotEmpty))
                                              const SizedBox(height: 10),
                                            widget.header!,
                                          ],
                                        ],
                                      ),
                                    ),
                                    Container(
                                      height: 0.5,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      color: dividerColor,
                                    ),
                                    const SizedBox(height: 6),
                                  ],
                                  for (int i = 0;
                                      i < widget.actions.length;
                                      i++) ...[
                                    if (i > 0) const SizedBox(height: 4),
                                    _SwiftActionSheetCell(
                                      action: widget.actions[i],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (widget.cancelLabel != null) ...[
                        const SizedBox(height: 10),
                        SwiftMaterialSurface(
                          tier: SwiftMaterialTier.elevated,
                          radius: SwiftRadius.pill,
                          showBorder: true,
                          showShadow: true,
                          padding: const EdgeInsets.all(4),
                          child: _SwiftActionSheetCell(
                            isCancel: true,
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
        ),
      ),
    );
  }
}

class _SwiftActionSheetCell extends StatelessWidget {
  final SwiftActionSheetAction action;
  final bool isCancel;

  const _SwiftActionSheetCell({
    required this.action,
    this.isCancel = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor = action.isDestructive
        ? SwiftColors.red(context)
        : (isCancel
            ? SwiftColors.label(context)
            : (action.isDefault
                ? SwiftColors.accent(context)
                : SwiftColors.label(context)));

    return SwiftPressable(
      onPressed: () {
        if (action.isDestructive) {
          SwiftHaptics.medium();
        } else {
          SwiftHaptics.selection();
        }
        action.onPressed?.call();
      },
      radius: isCancel ? SwiftRadius.pill : SwiftRadius.concentric(30, 10),
      pressedScale: 0.975,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 22),
        child: Center(
          child: DefaultTextStyle(
            style: SwiftTypography.body(context, color: textColor).copyWith(
              fontSize: 16.5,
              height: 1.25,
              fontWeight: (action.isDefault || isCancel)
                  ? FontWeight.w600
                  : FontWeight.w500,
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
