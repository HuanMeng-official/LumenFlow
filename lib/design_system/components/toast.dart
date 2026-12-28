import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/haptics.dart';
import '../motion/spring.dart';
import '../tokens/tokens.dart';
import 'surface.dart';

/// 轻量液态玻璃提示条语义风格。
enum AppToastTone {
  info,
  success,
  error,
}

/// 标记局部 Toast 水平居中区域（如桌面端分栏布局中的右侧聊天主区）。
///
/// 子树内调用 [showAppToast] 时会自动以该区域的水平边界居中定位，
/// 避免因左侧边栏或右侧抽屉导致提示胶囊视觉偏离。
class AppToastScope extends StatefulWidget {
  final Widget child;

  const AppToastScope({super.key, required this.child});

  @override
  State<AppToastScope> createState() => _AppToastScopeState();
}

class _AppToastScopeState extends State<AppToastScope> {
  Rect? resolveBoundsInOverlay(RenderBox overlayBox) {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    final topLeft = renderObject.localToGlobal(
      Offset.zero,
      ancestor: overlayBox,
    );
    return topLeft & renderObject.size;
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedAppToastScope(
      scopeState: this,
      child: widget.child,
    );
  }
}

class _InheritedAppToastScope extends InheritedWidget {
  final _AppToastScopeState scopeState;

  const _InheritedAppToastScope({
    required this.scopeState,
    required super.child,
  });

  static _AppToastScopeState? maybeOf(BuildContext context) {
    return context
        .getElementForInheritedWidgetOfExactType<_InheritedAppToastScope>()
        ?.widget
        .let((w) => (w as _InheritedAppToastScope).scopeState);
  }

  @override
  bool updateShouldNotify(covariant _InheritedAppToastScope oldWidget) =>
      scopeState != oldWidget.scopeState;
}

extension _WidgetLetX on Widget {
  T let<T>(T Function(Widget widget) block) => block(this);
}

OverlayEntry? _activeToastEntry;
VoidCallback? _activeToastDismiss;

/// 在当前区域顶部居中展示一条自动消失的液态玻璃轻提示胶囊，不阻塞用户点击或滚动。
///
/// 若调用点位于 [AppToastScope] 内，则相对该区域水平居中；否则相对全屏居中。
/// 连续调用时会自动替换上一条提示，避免多条重叠。
void showAppToast(
  BuildContext context, {
  required String message,
  AppToastTone tone = AppToastTone.info,
  IconData? icon,
  Duration duration = const Duration(milliseconds: 1800),
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  double? anchorLeft;
  double? anchorRight;
  final scopeState = _InheritedAppToastScope.maybeOf(context);
  final overlayBox = overlay.context.findRenderObject();
  if (scopeState != null && overlayBox is RenderBox && overlayBox.hasSize) {
    final bounds = scopeState.resolveBoundsInOverlay(overlayBox);
    if (bounds != null && bounds.width > 40) {
      anchorLeft = bounds.left.clamp(0.0, overlayBox.size.width);
      anchorRight = (overlayBox.size.width - bounds.right).clamp(
        0.0,
        overlayBox.size.width,
      );
    }
  }

  _activeToastDismiss?.call();
  _activeToastDismiss = null;
  _activeToastEntry?.remove();
  _activeToastEntry = null;

  if (tone == AppToastTone.success) {
    AppHaptics.selection();
  } else if (tone == AppToastTone.error) {
    AppHaptics.medium();
  }

  late final OverlayEntry entry;
  var removed = false;

  void removeEntry() {
    if (removed) return;
    removed = true;
    entry.remove();
    if (identical(_activeToastEntry, entry)) {
      _activeToastEntry = null;
      _activeToastDismiss = null;
    }
  }

  entry = OverlayEntry(
    builder: (overlayContext) => _AppToastOverlay(
      message: message,
      tone: tone,
      icon: icon,
      duration: duration,
      anchorLeft: anchorLeft,
      anchorRight: anchorRight,
      onRegisterDismiss: (dismiss) {
        if (identical(_activeToastEntry, entry)) {
          _activeToastDismiss = dismiss;
        }
      },
      onDismissed: removeEntry,
    ),
  );

  _activeToastEntry = entry;
  overlay.insert(entry);
}

class _AppToastOverlay extends StatefulWidget {
  final String message;
  final AppToastTone tone;
  final IconData? icon;
  final Duration duration;
  final double? anchorLeft;
  final double? anchorRight;
  final ValueChanged<VoidCallback> onRegisterDismiss;
  final VoidCallback onDismissed;

  const _AppToastOverlay({
    required this.message,
    required this.tone,
    required this.icon,
    required this.duration,
    required this.anchorLeft,
    required this.anchorRight,
    required this.onRegisterDismiss,
    required this.onDismissed,
  });

  @override
  State<_AppToastOverlay> createState() => _AppToastOverlayState();
}

class _AppToastOverlayState extends State<_AppToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final _ClampedToastAnimation _materializeAnimation;
  Timer? _dismissTimer;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 0.0);
    _materializeAnimation = _ClampedToastAnimation(
      parent: _controller,
      isReversing: () => _dismissing,
    );
    widget.onRegisterDismiss(_dismissImmediately);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.animateSpringTo(
        1.0,
        spring: AppSpring.snappy,
        reducedMotion: AppMotion.reduced(context),
      );
      _dismissTimer = Timer(widget.duration, _startDismiss);
    });
  }

  void _dismissImmediately() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _dismissing = true;
    widget.onDismissed();
  }

  Future<void> _startDismiss() async {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    _dismissTimer?.cancel();
    _dismissTimer = null;
    final reduced = AppMotion.reduced(context);
    try {
      await _controller.animateTo(
        0.0,
        duration: reduced
            ? Duration.zero
            : const Duration(milliseconds: 160),
        curve: Curves.easeIn,
      );
    } catch (_) {
      // 控制器在退场途中销毁时直接清理
    }
    widget.onDismissed();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final IconData resolvedIcon;
    final Color iconColor;
    switch (widget.tone) {
      case AppToastTone.success:
        resolvedIcon = widget.icon ?? CupertinoIcons.checkmark_circle_fill;
        iconColor = AppColors.green(context);
      case AppToastTone.error:
        resolvedIcon =
            widget.icon ?? CupertinoIcons.exclamationmark_circle_fill;
        iconColor = AppColors.red(context);
      case AppToastTone.info:
        resolvedIcon = widget.icon ?? CupertinoIcons.info_circle_fill;
        iconColor = AppColors.accent(context);
    }

    return Positioned(
      top: topInset + 64,
      left: (widget.anchorLeft ?? 0.0) + 20,
      right: (widget.anchorRight ?? 0.0) + 20,
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final value = _controller.value;
              final dy = (1.0 - value) * -14.0;
              final scale = 0.94 + 0.06 * value.clamp(0.0, 1.08);
              return Transform.translate(
                offset: Offset(0, dy),
                child: Transform.scale(scale: scale, child: child),
              );
            },
            child: GlassMaterializeTransition(
              animation: _materializeAnimation,
              alignment: Alignment.topCenter,
              scaleFrom: 1.0,
              contentSigma: 3.5,
              child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: AppSurface(
                key: const ValueKey('app_toast_pill'),
                tier: AppSurfaceTier.elevated,
                radius: AppRadius.pill,
                showBorder: true,
                showShadow: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(resolvedIcon, size: 16, color: iconColor),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subheadline(
                          context,
                          color: AppColors.label(context),
                          weight: FontWeight.w500,
                        ).copyWith(fontSize: 13.5, height: 1.3),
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
    );
  }
}

class _ClampedToastAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _ClampedToastAnimation({
    required this.parent,
    required this.isReversing,
  });

  @override
  final Animation<double> parent;
  final bool Function() isReversing;

  @override
  double get value => parent.value.clamp(0.0, 1.0);

  @override
  AnimationStatus get status {
    if (isReversing()) {
      return value <= 0.0 ? AnimationStatus.dismissed : AnimationStatus.reverse;
    }
    return value >= 1.0 ? AnimationStatus.completed : AnimationStatus.forward;
  }
}
