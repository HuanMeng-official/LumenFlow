import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

/// 移动端触觉反馈编排（桌面端与 Web 自动静默，避免报错或多余调用）。
abstract final class SwiftHaptics {
  static bool get _supported =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  /// 分段切换、选中项切换、Slider 刻度反馈
  static void selection() {
    if (!_supported) return;
    HapticFeedback.selectionClick();
  }

  /// 开关切换、轻触发送、长按菜单弹出
  static void light() {
    if (!_supported) return;
    HapticFeedback.lightImpact();
  }

  /// 停止生成、删除确认等较强语义反馈
  static void medium() {
    if (!_supported) return;
    HapticFeedback.mediumImpact();
  }
}
