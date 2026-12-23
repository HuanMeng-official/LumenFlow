import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/motion/swift_spring.dart';
import '../design_system/tokens/swift_tokens.dart';
import '../models/avatar_frame.dart';

/// 为任意圆形头像叠加纯 Flutter 矢量动态头像框。
///
/// 1. frame == AvatarFrame.none 时零额外开销，直接返回原始子组件；
/// 2. 启用动画时仅通过 RepaintBoundary 重绘边框画布，不重建内部头像图片；
/// 3. 自动尊重系统「减弱动态效果」无障碍设置（静态定格在最佳相位）。
class AvatarFrameDecoration extends StatefulWidget {
  final AvatarFrame frame;
  final double size;
  final bool animate;
  final Widget child;

  const AvatarFrameDecoration({
    super.key,
    required this.frame,
    required this.size,
    this.animate = true,
    required this.child,
  });

  @override
  State<AvatarFrameDecoration> createState() => _AvatarFrameDecorationState();
}

class _AvatarFrameDecorationState extends State<AvatarFrameDecoration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isAnimating = false;

  Duration get _period {
    switch (widget.frame) {
      case AvatarFrame.liquidGlass:
        return const Duration(milliseconds: 6000);
      case AvatarFrame.sakura:
        return const Duration(milliseconds: 6200);
      case AvatarFrame.catEars:
        return const Duration(milliseconds: 4200);
      case AvatarFrame.butterfly:
        return const Duration(milliseconds: 3200);
      case AvatarFrame.none:
        return const Duration(milliseconds: 4000);
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _period);
  }

  void _syncController(bool shouldAnimate) {
    _isAnimating = shouldAnimate;
    if (!shouldAnimate) {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      return;
    }
    if (_controller.duration != _period) {
      _controller.duration = _period;
    }
    if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shouldAnimate =
        widget.frame.isAnimated &&
        widget.animate &&
        !SwiftMotion.reduced(context);
    _syncController(shouldAnimate);
  }

  @override
  void didUpdateWidget(covariant AvatarFrameDecoration oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldAnimate =
        widget.frame.isAnimated &&
        widget.animate &&
        !SwiftMotion.reduced(context);
    _syncController(shouldAnimate);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.frame == AvatarFrame.none) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: widget.child,
      );
    }

    final isDark = SwiftColors.isDark(context);
    final accent = SwiftColors.accent(context);
    final size = widget.size;
    /*
     * 头像内缩留出精致的环状边框与微隙，外层总尺寸仍精确保持 size × size，
     * 装饰耳/蝴蝶/花瓣通过 clipBehavior: Clip.none 自然探出少许，不破坏任何行布局。
     */
    final ringThickness = (size * 0.088).clamp(2.0, 5.2);
    final innerGap = (size * 0.036).clamp(0.8, 2.2);
    final innerSize = math.max(12.0, size - 2 * (ringThickness + innerGap));

    final innerAvatar = SizedBox(
      width: innerSize,
      height: innerSize,
      child: widget.child,
    );

    Widget buildFrameLayer(double phase) {
      return CustomPaint(
        size: Size.square(size),
        painter: _AvatarFramePainter(
          frame: widget.frame,
          phase: phase,
          ringThickness: ringThickness,
          isDark: isDark,
          accent: accent,
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (widget.frame == AvatarFrame.catEars)
            Positioned.fill(
              child: RepaintBoundary(
                child: _isAnimating
                    ? AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) => CustomPaint(
                          size: Size.square(size),
                          painter: _CatEarsUnderlayPainter(
                            phase: _controller.value,
                            ringThickness: ringThickness,
                            isDark: isDark,
                            accent: accent,
                          ),
                        ),
                      )
                    : CustomPaint(
                        size: Size.square(size),
                        painter: _CatEarsUnderlayPainter(
                          phase: 0.2,
                          ringThickness: ringThickness,
                          isDark: isDark,
                          accent: accent,
                        ),
                      ),
              ),
            ),
          innerAvatar,
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: _isAnimating
                    ? AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) =>
                            buildFrameLayer(_controller.value),
                      )
                    : buildFrameLayer(0.18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CatEarsUnderlayPainter extends CustomPainter {
  final double phase;
  final double ringThickness;
  final bool isDark;
  final Color accent;

  const _CatEarsUnderlayPainter({
    required this.phase,
    required this.ringThickness,
    required this.isDark,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - ringThickness * 0.5;
    final bob = math.sin(phase * math.pi * 2) * (size.width * 0.012);

    _drawEar(
      canvas,
      center: center,
      radius: radius,
      angleDeg: -130,
      tilt: -0.28,
      bob: bob,
      size: size.width,
    );
    _drawEar(
      canvas,
      center: center,
      radius: radius,
      angleDeg: -50,
      tilt: 0.28,
      bob: -bob * 0.6,
      size: size.width,
    );
  }

  void _drawEar(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double angleDeg,
    required double tilt,
    required double bob,
    required double size,
  }) {
    final rad = angleDeg * math.pi / 180;
    final baseCenter = Offset(
      center.dx + math.cos(rad) * (radius * 0.88),
      center.dy + math.sin(rad) * (radius * 0.88) + bob,
    );
    final earWidth = size * 0.26;
    final earHeight = size * 0.28;

    canvas.save();
    canvas.translate(baseCenter.dx, baseCenter.dy);
    canvas.rotate(tilt);

    final outerPath = Path()
      ..moveTo(-earWidth * 0.52, earHeight * 0.22)
      ..quadraticBezierTo(-earWidth * 0.34, -earHeight * 0.58, 0, -earHeight * 0.78)
      ..quadraticBezierTo(earWidth * 0.34, -earHeight * 0.58, earWidth * 0.52, earHeight * 0.22)
      ..close();

    final outerGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? const [Color(0xFFFFB7D5), Color(0xFFFF6E9F)]
          : const [Color(0xFFFF9EC4), Color(0xFFFF5C93)],
    ).createShader(
      Rect.fromCenter(
        center: Offset.zero,
        width: earWidth,
        height: earHeight * 1.4,
      ),
    );

    canvas.drawPath(outerPath, Paint()..shader = outerGrad);

    canvas.drawPath(
      outerPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (size * 0.022).clamp(0.8, 1.8)
        ..color = CupertinoColors.white.withValues(alpha: isDark ? 0.65 : 0.9),
    );

    final innerPath = Path()
      ..moveTo(-earWidth * 0.28, earHeight * 0.14)
      ..quadraticBezierTo(-earWidth * 0.16, -earHeight * 0.32, 0, -earHeight * 0.44)
      ..quadraticBezierTo(earWidth * 0.16, -earHeight * 0.32, earWidth * 0.28, earHeight * 0.14)
      ..close();
    canvas.drawPath(
      innerPath,
      Paint()..color = const Color(0xFFFFE1EC).withValues(alpha: 0.92),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CatEarsUnderlayPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.isDark != isDark ||
      oldDelegate.accent != accent;
}

class _AvatarFramePainter extends CustomPainter {
  final AvatarFrame frame;
  final double phase;
  final double ringThickness;
  final bool isDark;
  final Color accent;

  const _AvatarFramePainter({
    required this.frame,
    required this.phase,
    required this.ringThickness,
    required this.isDark,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - ringThickness / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final angle = phase * math.pi * 2;

    switch (frame) {
      case AvatarFrame.none:
        return;
      case AvatarFrame.liquidGlass:
        _paintLiquidGlass(canvas, center, radius, rect, angle, size.width);
      case AvatarFrame.sakura:
        _paintSakura(canvas, center, radius, rect, angle, size.width);
      case AvatarFrame.catEars:
        _paintCatEarsRing(canvas, center, radius, rect, angle, size.width);
      case AvatarFrame.butterfly:
        _paintButterfly(canvas, center, radius, rect, angle, size.width);
    }
  }

  void _paintLiquidGlass(
    Canvas canvas,
    Offset center,
    double radius,
    Rect rect,
    double angle,
    double size,
  ) {
    final prismShader = SweepGradient(
      colors: [
        const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.55 : 0.95),
        const Color(0xFF93C5FD).withValues(alpha: isDark ? 0.72 : 0.85),
        const Color(0xFFF5D0FE).withValues(alpha: isDark ? 0.72 : 0.85),
        const Color(0xFFA5F3FC).withValues(alpha: isDark ? 0.75 : 0.88),
        const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.55 : 0.95),
      ],
      transform: GradientRotation(angle),
    ).createShader(rect);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringThickness * 1.15
        ..shader = prismShader,
    );

    canvas.drawCircle(
      center,
      radius + ringThickness * 0.45,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (size * 0.015).clamp(0.6, 1.3)
        ..color = CupertinoColors.white.withValues(alpha: isDark ? 0.45 : 0.9),
    );
    canvas.drawCircle(
      center,
      radius - ringThickness * 0.45,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (size * 0.012).clamp(0.5, 1.0)
        ..color = accent.withValues(alpha: isDark ? 0.35 : 0.22),
    );

    final breathe = 0.65 + 0.35 * math.sin(angle);
    final specular = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringThickness * 0.42
      ..strokeCap = StrokeCap.round
      ..color = CupertinoColors.white.withValues(alpha: 0.9 * breathe);
    canvas.drawArc(rect, -math.pi * 0.82, math.pi * 0.28, false, specular);
    canvas.drawArc(rect, math.pi * 0.16, math.pi * 0.18, false, specular);
  }

  void _paintSakura(
    Canvas canvas,
    Offset center,
    double radius,
    Rect rect,
    double angle,
    double size,
  ) {
    final sakuraShader = SweepGradient(
      colors: const [
        Color(0xFFFFD6E7),
        Color(0xFFFF7AA8),
        Color(0xFFFFB3D0),
        Color(0xFFF472B6),
        Color(0xFFFFD6E7),
      ],
      transform: GradientRotation(angle * 0.35),
    ).createShader(rect);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringThickness
        ..shader = sakuraShader,
    );

    canvas.drawCircle(
      center,
      radius + ringThickness * 0.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (size * 0.013).clamp(0.5, 1.1)
        ..color = CupertinoColors.white.withValues(alpha: 0.8),
    );

    final sway = math.sin(angle) * 0.14;

    final topRight = Offset(
      center.dx + math.cos(-0.68) * (radius + ringThickness * 0.15),
      center.dy + math.sin(-0.68) * (radius + ringThickness * 0.15),
    );
    _drawSakuraBlossom(
      canvas,
      topRight,
      (size * 0.135).clamp(3.6, 11.2),
      rotation: 0.3 + sway,
    );

    final bottomLeft = Offset(
      center.dx + math.cos(2.48) * (radius + ringThickness * 0.1),
      center.dy + math.sin(2.48) * (radius + ringThickness * 0.1),
    );
    _drawSakuraBlossom(
      canvas,
      bottomLeft,
      (size * 0.10).clamp(2.8, 8.2),
      rotation: -0.5 - sway,
    );

    if (size >= 34) {
      final petal1 = Offset(
        center.dx +
            math.cos(-2.35 + sway * 0.6) * (radius + ringThickness * 0.65),
        center.dy +
            math.sin(-2.35 + sway * 0.6) * (radius + ringThickness * 0.65),
      );
      _drawSinglePetal(
        canvas,
        petal1,
        (size * 0.055).clamp(2.0, 4.8),
        rotation: angle * 0.4,
      );
      final petal2 = Offset(
        center.dx +
            math.cos(0.72 - sway * 0.8) * (radius + ringThickness * 0.65),
        center.dy +
            math.sin(0.72 - sway * 0.8) * (radius + ringThickness * 0.65),
      );
      _drawSinglePetal(
        canvas,
        petal2,
        (size * 0.048).clamp(1.8, 4.2),
        rotation: -angle * 0.4 + 1.2,
      );
    }
  }

  void _paintCatEarsRing(
    Canvas canvas,
    Offset center,
    double radius,
    Rect rect,
    double angle,
    double size,
  ) {
    final ringShader = SweepGradient(
      colors: const [
        Color(0xFFFF9EC4),
        Color(0xFFFFD1E3),
        Color(0xFFFF6B9E),
        Color(0xFFFFB8D2),
        Color(0xFFFF9EC4),
      ],
      transform: GradientRotation(angle * 0.25),
    ).createShader(rect);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringThickness * 1.05
        ..shader = ringShader,
    );

    final bellPos = Offset(center.dx, center.dy + radius + ringThickness * 0.12);
    final bellR = (size * 0.068).clamp(2.0, 5.4);
    canvas.drawCircle(
      bellPos,
      bellR,
      Paint()..color = const Color(0xFFFDE047),
    );
    canvas.drawCircle(
      bellPos,
      bellR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (size * 0.014).clamp(0.6, 1.2)
        ..color = const Color(0xFFD97706),
    );
    canvas.drawCircle(
      Offset(bellPos.dx - bellR * 0.25, bellPos.dy - bellR * 0.25),
      bellR * 0.26,
      Paint()..color = CupertinoColors.white.withValues(alpha: 0.9),
    );

    final sparkle = 0.5 + 0.5 * math.sin(angle * 2);
    if (size >= 34) {
      _drawFourPointStar(
        canvas,
        Offset(center.dx + radius * 0.78, center.dy - radius * 0.82),
        (size * 0.055).clamp(2.0, 4.5) * (0.7 + 0.3 * sparkle),
        const Color(0xFFFFE4F0),
      );
    }
  }

  void _paintButterfly(
    Canvas canvas,
    Offset center,
    double radius,
    Rect rect,
    double angle,
    double size,
  ) {
    final dreamyShader = SweepGradient(
      colors: const [
        Color(0xFFC4B5FD),
        Color(0xFFF9A8D4),
        Color(0xFF93C5FD),
        Color(0xFFE879F9),
        Color(0xFFC4B5FD),
      ],
      transform: GradientRotation(angle * 0.35),
    ).createShader(rect);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringThickness
        ..shader = dreamyShader,
    );

    final perch = Offset(
      center.dx + math.cos(-0.62) * (radius + ringThickness * 0.35),
      center.dy + math.sin(-0.62) * (radius + ringThickness * 0.35),
    );
    final flap = 0.65 + 0.35 * math.sin(angle * 2);
    final wingSpan = (size * 0.165).clamp(4.2, 14.0);

    canvas.save();
    canvas.translate(perch.dx, perch.dy);
    canvas.rotate(0.42);

    void drawWingPair(double sign) {
      final sx = sign * flap;
      final upper = Path()
        ..moveTo(0, 0)
        ..cubicTo(
          sx * wingSpan * 0.65,
          -wingSpan * 0.95,
          sx * wingSpan * 1.18,
          -wingSpan * 0.35,
          sx * wingSpan * 0.35,
          wingSpan * 0.12,
        )
        ..close();
      final lower = Path()
        ..moveTo(0, wingSpan * 0.04)
        ..cubicTo(
          sx * wingSpan * 0.78,
          wingSpan * 0.16,
          sx * wingSpan * 0.68,
          wingSpan * 0.78,
          sx * wingSpan * 0.08,
          wingSpan * 0.42,
        )
        ..close();

      final wingPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0xFFE879F9),
            Color(0xFF93C5FD),
          ],
        ).createShader(
          Rect.fromCenter(
            center: Offset.zero,
            width: wingSpan * 2,
            height: wingSpan * 2,
          ),
        );
      canvas.drawPath(upper, wingPaint);
      canvas.drawPath(lower, wingPaint);

      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (size * 0.013).clamp(0.5, 1.1)
        ..color = CupertinoColors.white.withValues(alpha: 0.85);
      canvas.drawPath(upper, rimPaint);
      canvas.drawPath(lower, rimPaint);
    }

    drawWingPair(-1);
    drawWingPair(1);

    canvas.drawLine(
      Offset(0, -wingSpan * 0.28),
      Offset(0, wingSpan * 0.34),
      Paint()
        ..strokeWidth = (size * 0.022).clamp(0.8, 1.8)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF4C1D95),
    );
    canvas.restore();

    if (size >= 34) {
      for (var i = 0; i < 3; i++) {
        final dustAngle = -0.92 - i * 0.24;
        final dustAlpha =
            (0.85 - i * 0.22) * (0.65 + 0.35 * math.sin(angle + i));
        final dustPos = Offset(
          center.dx +
              math.cos(dustAngle) * (radius + ringThickness * (0.6 + i * 0.18)),
          center.dy +
              math.sin(dustAngle) * (radius + ringThickness * (0.6 + i * 0.18)),
        );
        canvas.drawCircle(
          dustPos,
          (size * (0.026 - i * 0.005)).clamp(0.9, 2.2),
          Paint()..color = const Color(0xFFF5D0FE).withValues(alpha: dustAlpha),
        );
      }
    }
  }

  void _drawSakuraBlossom(
    Canvas canvas,
    Offset center,
    double r, {
    double rotation = 0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    for (var i = 0; i < 5; i++) {
      canvas.save();
      canvas.rotate(i * (math.pi * 2 / 5));
      final petal = Path()
        ..moveTo(0, 0)
        ..cubicTo(-r * 0.48, -r * 0.28, -r * 0.42, -r * 0.96, -r * 0.08, -r * 0.98)
        ..lineTo(0, -r * 0.80)
        ..lineTo(r * 0.08, -r * 0.98)
        ..cubicTo(r * 0.42, -r * 0.96, r * 0.48, -r * 0.28, 0, 0)
        ..close();
      canvas.drawPath(
        petal,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: const [Color(0xFFFF85B3), Color(0xFFFFE4F0)],
          ).createShader(Rect.fromLTWH(-r, -r, r * 2, r)),
      );
      canvas.restore();
    }

    canvas.drawCircle(
      Offset.zero,
      r * 0.20,
      Paint()..color = const Color(0xFFFDE047),
    );
    canvas.restore();
  }

  void _drawSinglePetal(
    Canvas canvas,
    Offset center,
    double r, {
    double rotation = 0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final path = Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(-r * 0.85, 0, 0, -r)
      ..quadraticBezierTo(r * 0.85, 0, 0, r)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFFFB7D5).withValues(alpha: 0.92),
    );
    canvas.restore();
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double r,
    Color color,
  ) {
    final path = Path();
    const inner = 0.26;
    for (var i = 0; i < 8; i++) {
      final radius = i.isEven ? r : r * inner;
      final a = i * (math.pi / 4);
      final p = Offset(
        center.dx + math.cos(a) * radius,
        center.dy + math.sin(a) * radius,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _AvatarFramePainter oldDelegate) =>
      oldDelegate.frame != frame ||
      oldDelegate.phase != phase ||
      oldDelegate.ringThickness != ringThickness ||
      oldDelegate.isDark != isDark ||
      oldDelegate.accent != accent;
}
