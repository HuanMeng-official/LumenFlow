import 'package:cupertino_ui/cupertino_ui.dart';

/// Apple 连续曲率超椭圆（Squircle）形状封装。
///
/// 基于 Flutter 原生 `RoundedSuperellipseBorder` 与 `ClipRSuperellipse`，
/// 替代生硬的圆弧 `BorderRadius.circular`。
abstract final class SwiftShape {
  /// 构造统一半径的超椭圆边框形状。
  static RoundedSuperellipseBorder squircle(
    double radius, {
    BorderSide side = BorderSide.none,
  }) {
    return RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
      side: side,
    );
  }

  /// 构造自定义四角半径的超椭圆边框形状（常用于顶部圆角 Sheet 或不对称消息气泡）。
  static RoundedSuperellipseBorder squircleOnly({
    double topLeft = 0,
    double topRight = 0,
    double bottomLeft = 0,
    double bottomRight = 0,
    BorderSide side = BorderSide.none,
  }) {
    return RoundedSuperellipseBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(topLeft),
        topRight: Radius.circular(topRight),
        bottomLeft: Radius.circular(bottomLeft),
        bottomRight: Radius.circular(bottomRight),
      ),
      side: side,
    );
  }

  /// 构造带超椭圆形状的 `ShapeDecoration`。
  static ShapeDecoration decoration({
    required double radius,
    Color? color,
    Gradient? gradient,
    BorderSide side = BorderSide.none,
    List<BoxShadow>? shadows,
  }) {
    return ShapeDecoration(
      color: color,
      gradient: gradient,
      shape: squircle(radius, side: side),
      shadows: shadows,
    );
  }
}

/// 使用超椭圆路径裁切子组件。
class SwiftSquircleClip extends StatelessWidget {
  final double radius;
  final BorderRadiusGeometry? borderRadius;
  final Clip clipBehavior;
  final Widget child;

  const SwiftSquircleClip({
    super.key,
    this.radius = 12,
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRSuperellipse(
      borderRadius: borderRadius ?? BorderRadius.circular(radius),
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}
