import 'dart:io';

import 'package:flutter/services.dart';

/// 移动端后台执行租约（幂等释放，防止多处回调重复释放或遗漏）。
class BackgroundTaskLease {
  BackgroundTaskLease._(this._onRelease, {required this.startedNative});

  final Future<void> Function(bool keepNotification) _onRelease;

  /// 原生后台保活服务/任务是否成功启动。
  /// 在 Android 上为 true 且传入了 `useLiveUpdate: true` 时，前台服务已复用
  /// Live Update 通知通道，无需再额外调用 `startLiveUpdate`。
  final bool startedNative;

  bool _released = false;

  Future<void> release({bool keepNotification = false}) async {
    if (_released) return;
    _released = true;
    await _onRelease(keepNotification);
  }
}

/// 移动端后台执行保活服务。
///
/// - **Android**：在 AI 流式生成期间启动轻量 `dataSync` 前台服务与 WakeLock，
///   防止切后台/锁屏后系统冻结进程并切断 TCP socket；在 Android 16+ 且启用
///   Live Update 时直接复用同一通知 ID，避免产生重复通知。
/// - **iOS**：通过 `UIApplication.beginBackgroundTask` 向系统申请后台执行窗口，
///   尽量让进行中的 AI 流式响应在切后台后平滑完成。
/// - **桌面端**：空实现。
class BackgroundExecutionService {
  static final BackgroundExecutionService _instance =
      BackgroundExecutionService._internal();
  factory BackgroundExecutionService() => _instance;
  BackgroundExecutionService._internal();

  static const MethodChannel _channel = MethodChannel(
    'me.huanmeng.lumenflow/background_execution',
  );

  int _leaseCounter = 0;

  bool get isSupported => Platform.isAndroid || Platform.isIOS;

  Future<BackgroundTaskLease> beginTask({
    String title = 'LumenFlow',
    String? statusText,
    String? shortCriticalText,
    bool useLiveUpdate = false,
  }) async {
    if (!isSupported) {
      return BackgroundTaskLease._((_) async {}, startedNative: false);
    }

    final leaseId =
        'lease_${DateTime.now().microsecondsSinceEpoch}_${_leaseCounter++}';
    var started = false;
    try {
      started =
          await _channel.invokeMethod<bool>('beginTask', {
            'leaseId': leaseId,
            'title': title,
            'statusText': statusText,
            'shortCriticalText': shortCriticalText,
            'useLiveUpdate': useLiveUpdate,
          }) ??
          false;
    } catch (_) {
      started = false;
    }

    if (!started) {
      return BackgroundTaskLease._((_) async {}, startedNative: false);
    }

    return BackgroundTaskLease._(
      (keepNotification) async {
        try {
          await _channel.invokeMethod<bool>('endTask', {
            'leaseId': leaseId,
            'keepNotification': keepNotification,
          });
        } catch (_) {
          // 忽略平台通道释放异常
        }
      },
      startedNative: true,
    );
  }
}
