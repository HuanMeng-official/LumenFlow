import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/physics.dart';

/// SwiftUI 物理弹簧动效体系。
///
/// 使用 Apple SwiftUI 同源参数 `(response, dampingFraction)` 换算真实物理刚度与阻尼：
/// `stiffness = (2π / response)^2`，`damping = 4π * dampingFraction / response`（质量 `m = 1`）。
final class SwiftSpring {
  final double response;
  final double dampingFraction;
  final double mass;

  const SwiftSpring({
    required this.response,
    required this.dampingFraction,
    this.mass = 1.0,
  });

  /// `.snappy`：利落、几乎无过冲——按钮回弹、开关、分段滑块、Popover 弹出、选中指示器
  static const SwiftSpring snappy = SwiftSpring(
    response: 0.26,
    dampingFraction: 0.86,
  );

  /// `.smooth`：丝滑、克制零弹跳——折叠面板、侧栏展开收起、Modal Sheet、页面转场
  static const SwiftSpring smooth = SwiftSpring(
    response: 0.38,
    dampingFraction: 0.94,
  );

  /// `.bouncy`：轻快有弹性——Tab 图标轻弹、发送↔停止按钮变形、附件 Chip 弹入
  static const SwiftSpring bouncy = SwiftSpring(
    response: 0.42,
    dampingFraction: 0.72,
  );

  /// `.interactiveSpring`：极低延迟跟手——可拖拽 Sheet 吸附、滑动返回、Slider 拖拽
  static const SwiftSpring interactive = SwiftSpring(
    response: 0.18,
    dampingFraction: 0.86,
  );

  double get stiffness {
    final omega = (2 * math.pi) / response;
    return mass * omega * omega;
  }

  double get damping {
    return 4 * math.pi * dampingFraction * mass / response;
  }

  SpringDescription get description => SpringDescription(
    mass: mass,
    stiffness: stiffness,
    damping: damping,
  );

  /// 创建从 [from] 到 [to] 的真实物理弹簧仿真，保留当前初速度 [velocity]。
  SpringSimulation simulation({
    required double from,
    required double to,
    double velocity = 0.0,
    Tolerance tolerance = const Tolerance(distance: 1e-4, velocity: 1e-4),
  }) {
    return SpringSimulation(
      description,
      from,
      to,
      velocity,
      tolerance: tolerance,
    );
  }

  /// 在不能直接使用无界 `AnimationController` 的隐式过渡场景下提供近似曲线。
  Curve get approximateCurve {
    if (dampingFraction < 0.78) {
      return Curves.easeOutBack;
    }
    if (response <= 0.28) {
      return const Cubic(0.22, 1.0, 0.36, 1.0);
    }
    return const Cubic(0.25, 0.95, 0.30, 1.0);
  }

  Duration get approximateDuration =>
      Duration(milliseconds: (response * 1100).round().clamp(140, 520));
}

/// 辅助读取系统无障碍「减弱动态效果」设置。
abstract final class SwiftMotion {
  static bool reduced(BuildContext context) {
    if (!context.mounted) return false;
    final mq = MediaQuery.maybeOf(context);
    return (mq?.disableAnimations ?? false) || (mq?.accessibleNavigation ?? false);
  }

  static const Duration reducedDuration = Duration(milliseconds: 110);
}

/// 为 `AnimationController` 添加一键可打断弹簧驱动能力。
///
/// 控制器建议以 `AnimationController.unbounded` 或包含过冲余量的范围初始化，
/// 从而完整保留 `.bouncy` 的微过冲质感。
extension SwiftSpringControllerX on AnimationController {
  TickerFuture animateSpringTo(
    double target, {
    SwiftSpring spring = SwiftSpring.snappy,
    double? velocity,
    bool reducedMotion = false,
  }) {
    if (reducedMotion) {
      return animateTo(
        target,
        duration: SwiftMotion.reducedDuration,
        curve: Curves.easeOut,
      );
    }
    final v = velocity ?? this.velocity;
    return animateWith(
      spring.simulation(from: value, to: target, velocity: v),
    );
  }
}
