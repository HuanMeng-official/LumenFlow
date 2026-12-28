import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/haptics.dart';
import '../motion/spring.dart';
import '../tokens/tokens.dart';
import 'surface.dart';
import 'pressable.dart';

/// 移动端 Sheet 高度档位（对齐 SwiftUI .presentationDetents）
enum AppSheetDetent {
  /// 约 56% 屏高
  medium(0.56),

  /// 约 90% 屏高
  large(0.90);

  final double fraction;
  const AppSheetDetent(this.fraction);
}

/// 移动端可拖拽多档位物理弹簧 Sheet（支持 Grabber 拖拽切换档位与下拉关闭）。
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  List<AppSheetDetent> detents = const [
    AppSheetDetent.medium,
    AppSheetDetent.large,
  ],
  AppSheetDetent? initialDetent,
  bool showGrabber = true,
  bool isDismissible = true,
  bool enableBlur = true,
  bool useRootNavigator = true,
}) {
  assert(detents.isNotEmpty);
  final sorted = [...detents]..sort((a, b) => a.fraction.compareTo(b.fraction));
  final initial = initialDetent ?? sorted.first;

  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _AppSheetRoute<T>(
      builder: builder,
      detents: sorted,
      initialDetent: initial,
      showGrabber: showGrabber,
      isDismissible: isDismissible,
      enableBlur: enableBlur,
    ),
  );
}

class _AppSheetRoute<T> extends PopupRoute<T> {
  final WidgetBuilder builder;
  final List<AppSheetDetent> detents;
  final AppSheetDetent initialDetent;
  final bool showGrabber;
  final bool isDismissible;
  final bool enableBlur;

  _AppSheetRoute({
    required this.builder,
    required this.detents,
    required this.initialDetent,
    required this.showGrabber,
    required this.isDismissible,
    required this.enableBlur,
  });

  @override
  Color? get barrierColor => CupertinoColors.black.withValues(alpha: 0.18);

  @override
  bool get barrierDismissible => isDismissible;

  @override
  String? get barrierLabel => 'Dismiss sheet';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 340);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 240);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _AppSheetContainer(
      routeAnimation: animation,
      detents: detents,
      initialDetent: initialDetent,
      showGrabber: showGrabber,
      isDismissible: isDismissible,
      enableBlur: enableBlur,
      child: Builder(builder: builder),
    );
  }
}

class _AppSheetContainer extends StatefulWidget {
  final Animation<double> routeAnimation;
  final List<AppSheetDetent> detents;
  final AppSheetDetent initialDetent;
  final bool showGrabber;
  final bool isDismissible;
  final bool enableBlur;
  final Widget child;

  const _AppSheetContainer({
    required this.routeAnimation,
    required this.detents,
    required this.initialDetent,
    required this.showGrabber,
    required this.isDismissible,
    required this.enableBlur,
    required this.child,
  });

  @override
  State<_AppSheetContainer> createState() => _AppSheetContainerState();
}

class _AppSheetContainerState extends State<_AppSheetContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fractionController;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _fractionController = AnimationController.unbounded(
      vsync: this,
      value: 0.0,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fractionController.animateSpringTo(
        widget.initialDetent.fraction,
        spring: AppSpring.smooth,
        reducedMotion: AppMotion.reduced(context),
      );
    });
  }

  @override
  void dispose() {
    _fractionController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details, double screenHeight) {
    if (screenHeight <= 0 || _dismissing) return;
    final deltaFraction = -details.delta.dy / screenHeight;
    final maxFraction = widget.detents.last.fraction;
    final next = _fractionController.value + deltaFraction;
    // 超过最高档位时加入橡皮筋阻尼
    if (next > maxFraction) {
      final over = next - maxFraction;
      _fractionController.value = maxFraction + over * 0.25;
    } else {
      _fractionController.value = next.clamp(0.0, 0.96);
    }
  }

  void _onDragEnd(DragEndDetails details, double screenHeight) {
    if (_dismissing || screenHeight <= 0) return;
    final vyFraction = -(details.primaryVelocity ?? 0) / screenHeight;
    final projected = _fractionController.value + vyFraction * 0.14;
    final lowest = widget.detents.first.fraction;

    if (widget.isDismissible &&
        (projected < lowest * 0.65 || vyFraction < -1.8)) {
      _dismissing = true;
      AppHaptics.selection();
      unawaited(() async {
        final popped = await Navigator.of(context).maybePop();
        if (!popped && mounted) {
          _dismissing = false;
          unawaited(
            _fractionController.animateSpringTo(
              lowest,
              spring: AppSpring.interactive,
              reducedMotion: AppMotion.reduced(context),
            ),
          );
        }
      }());
      return;
    }

    // 吸附到最近的档位
    AppSheetDetent nearest = widget.detents.first;
    double bestDist = (projected - nearest.fraction).abs();
    for (final d in widget.detents.skip(1)) {
      final dist = (projected - d.fraction).abs();
      if (dist < bestDist) {
        bestDist = dist;
        nearest = d;
      }
    }
    AppHaptics.selection();
    _fractionController.animateSpringTo(
      nearest.fraction,
      spring: AppSpring.interactive,
      velocity: vyFraction,
      reducedMotion: AppMotion.reduced(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final topPadding = MediaQuery.paddingOf(context).top;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final availableHeight = (screenHeight - keyboardInset - topPadding)
        .clamp(160.0, screenHeight);
    final topCorners = const BorderRadius.only(
      topLeft: Radius.circular(AppRadius.lg),
      topRight: Radius.circular(AppRadius.lg),
    );

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _fractionController,
            widget.routeAnimation,
          ]),
          builder: (context, child) {
            final isReversing =
                widget.routeAnimation.status == AnimationStatus.reverse;
            final fraction = isReversing
                ? _fractionController.value *
                    Curves.easeIn.transform(widget.routeAnimation.value)
                : _fractionController.value;
            final visibleHeight =
                (screenHeight * fraction).clamp(0.0, availableHeight);
            final minLower = availableHeight < 160.0 ? availableHeight : 160.0;
            final minLayoutHeight =
                (screenHeight * widget.detents.first.fraction)
                    .clamp(minLower, availableHeight);
            /*
             * 展开/收起或下拉关闭低于最低档位时保持内部布局高度不变，改为整体向下位移，
             * 彻底避免高度逼近 0 时内部 Column / Header 出现 RenderFlex overflow。
             */
            final layoutHeight = visibleHeight < minLayoutHeight
                ? minLayoutHeight
                : visibleHeight;
            final translateY = (layoutHeight - visibleHeight).clamp(
              0.0,
              layoutHeight,
            );

            return ClipRect(
              child: Transform.translate(
                offset: Offset(0, translateY),
                child: SizedBox(
                  width: double.infinity,
                  height: layoutHeight,
                  child: child,
                ),
              ),
            );
          },
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: AppSurface(
              tier: AppSurfaceTier.elevated,
              borderRadius: topCorners,
              enableBlur: widget.enableBlur,
              showShadow: true,
              child: Column(
                children: [
                  if (widget.showGrabber)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onVerticalDragUpdate: (d) =>
                          _onDragUpdate(d, screenHeight),
                      onVerticalDragEnd: (d) => _onDragEnd(d, screenHeight),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.only(top: 10, bottom: 8),
                        alignment: Alignment.center,
                        child: Container(
                          width: 38,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: AppColors.labelTertiary(context)
                                .withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  Expanded(child: widget.child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 桌面端居中 macOS 风格模态 Sheet 窗口（用于设置中心、模型选择、角色检视等）。
///
/// 采用 AppRadius.xl（28px）超椭圆容器 + AppSpring.smooth 缩放淡入，
/// 附带右上角/自定义关闭能力以及 Esc 快捷键退出。
Future<T?> showAppModalWindow<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 900,
  double maxHeight = 640,
  String? title,
  bool showCloseButton = true,
  bool barrierDismissible = true,
  bool enableBlur = true,
  bool useRootNavigator = true,
}) {
  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _AppModalWindowRoute<T>(
      builder: builder,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      title: title,
      showCloseButton: showCloseButton,
      barrierDismissible: barrierDismissible,
      enableBlur: enableBlur,
    ),
  );
}

class _AppModalWindowRoute<T> extends PopupRoute<T> {
  final WidgetBuilder builder;
  final double maxWidth;
  final double maxHeight;
  final String? title;
  final bool showCloseButton;
  @override
  final bool barrierDismissible;
  final bool enableBlur;

  _AppModalWindowRoute({
    required this.builder,
    required this.maxWidth,
    required this.maxHeight,
    required this.title,
    required this.showCloseButton,
    required this.barrierDismissible,
    required this.enableBlur,
  });

  @override
  Color? get barrierColor => CupertinoColors.black.withValues(alpha: 0.09);

  @override
  String? get barrierLabel => 'Dismiss modal';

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
    return _AppModalWindowOverlay(
      routeAnimation: animation,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      title: title,
      showCloseButton: showCloseButton,
      barrierDismissible: barrierDismissible,
      enableBlur: enableBlur,
      child: Builder(builder: builder),
    );
  }
}

class _AppModalWindowOverlay extends StatefulWidget {
  final Animation<double> routeAnimation;
  final double maxWidth;
  final double maxHeight;
  final String? title;
  final bool showCloseButton;
  final bool barrierDismissible;
  final bool enableBlur;
  final Widget child;

  const _AppModalWindowOverlay({
    required this.routeAnimation,
    required this.maxWidth,
    required this.maxHeight,
    required this.title,
    required this.showCloseButton,
    required this.barrierDismissible,
    required this.enableBlur,
    required this.child,
  });

  @override
  State<_AppModalWindowOverlay> createState() =>
      _AppModalWindowOverlayState();
}

class _AppModalWindowOverlayState extends State<_AppModalWindowOverlay>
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
        spring: AppSpring.smooth,
        reducedMotion: AppMotion.reduced(context),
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
    final screen = MediaQuery.sizeOf(context);
    final minW = widget.maxWidth < 360.0 ? widget.maxWidth : 360.0;
    final minH = widget.maxHeight < 320.0 ? widget.maxHeight : 320.0;
    final width = (screen.width - 64).clamp(minW, widget.maxWidth);
    final height = (screen.height - 64).clamp(minH, widget.maxHeight);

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
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _springController,
              widget.routeAnimation,
            ]),
            builder: (context, child) {
              final isReversing =
                  widget.routeAnimation.status == AnimationStatus.reverse;
              final progress = isReversing
                  ? Curves.easeIn.transform(widget.routeAnimation.value)
                  : _springController.value;
              final scale = 0.94 + 0.06 * progress;

              return Transform.scale(scale: scale, child: child);
            },
            child: GlassMaterializeTransition(
              animation: widget.routeAnimation,
              scaleFrom: 1.0,
              contentSigma: 4.5,
              child: SizedBox(
              width: width,
              height: height,
              child: AppSurface(
                tier: AppSurfaceTier.elevated,
                radius: AppRadius.xl,
                enableBlur: widget.enableBlur,
                showShadow: true,
                child: AppGlassScope(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Column(
                          children: [
                            if (widget.title != null)
                              Container(
                                height: 54,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: AppColors.hairline(context),
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        widget.title!,
                                        style:
                                            AppTypography.headline(context),
                                      ),
                                    ),
                                    if (widget.showCloseButton)
                                      AppButton(
                                        icon: CupertinoIcons.xmark,
                                        iconSize: 15,
                                        compact: true,
                                        style: AppButtonStyle.glass,
                                        radius: AppRadius.pill,
                                        onPressed: () =>
                                            Navigator.of(context).maybePop(),
                                      ),
                                  ],
                                ),
                              ),
                            Expanded(child: widget.child),
                          ],
                        ),
                      ),
                      if (widget.title == null && widget.showCloseButton)
                        Positioned(
                          top: 12,
                          right: 14,
                          child: AppButton(
                            icon: CupertinoIcons.xmark,
                            iconSize: 14,
                            compact: true,
                            style: AppButtonStyle.glass,
                            radius: AppRadius.pill,
                            onPressed: () => Navigator.of(context).maybePop(),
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
    );
  }
}
