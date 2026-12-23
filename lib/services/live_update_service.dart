import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';

/// Android 16+ Live Update 服务
///
/// 用于展示实时进度更新的通知（Promoted Ongoing / ProgressStyle），支持：
/// 1. 实时显示 AI 思考与输出内容
/// 2. 进度追踪、状态栏实时胶囊短文本（shortCriticalText）
/// 3. 原生与 Dart 双重节流，避免触发系统通知限流
/// 4. 系统实时更新权限检测与设置页跳转
class LiveUpdateService {
  static final LiveUpdateService _instance = LiveUpdateService._internal();
  factory LiveUpdateService() => _instance;
  LiveUpdateService._internal();

  static const MethodChannel _channel =
      MethodChannel('me.huanmeng.lumenflow/live_update');

  static const Duration _updateThrottleInterval = Duration(milliseconds: 350);

  bool _isInitialized = false;
  bool _isAvailable = false;
  Future<void>? _initFuture;

  Timer? _throttleTimer;
  DateTime? _lastUpdateSentAt;
  Map<String, dynamic>? _pendingUpdateArgs;

  /// 初始化服务（幂等，并发安全）
  Future<void> initialize() {
    if (_isInitialized) return Future<void>.value();
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    if (Platform.isAndroid) {
      try {
        _isAvailable =
            await _channel.invokeMethod<bool>('isLiveUpdateAvailable') ?? false;
      } catch (_) {
        _isAvailable = false;
      }
    } else {
      _isAvailable = false;
    }
    _isInitialized = true;
  }

  // 检查当前系统是否支持 Android 16+ Live Update
  bool get isAvailable => _isAvailable;

  /// 检查应用是否已获得 Android 16+ 实时更新（Promoted Notifications）权限
  Future<bool> canPostPromotedNotifications() async {
    await initialize();
    if (!_isAvailable) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'canPostPromotedNotifications',
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// 打开系统「实时更新通知」权限设置页（不支持时自动降级到应用通知设置页）
  Future<bool> openPromotionSettings() async {
    await initialize();
    if (!_isAvailable) return false;
    try {
      return await _channel.invokeMethod<bool>('openPromotionSettings') ??
          false;
    } catch (_) {
      return false;
    }
  }

  void _clearPendingThrottle() {
    _throttleTimer?.cancel();
    _throttleTimer = null;
    _pendingUpdateArgs = null;
  }

  /// 启动 Live Update 通知
  ///
  /// [title] - 通知标题，默认为 "LumenFlow"
  /// [statusText] - 初始状态文案（如 "正在思考..."）
  /// [shortCriticalText] - 状态栏胶囊短文案（建议 ≤ 7 字符）
  Future<bool> startLiveUpdate({
    String title = 'LumenFlow',
    String? statusText,
    String? shortCriticalText,
  }) async {
    await initialize();
    if (!_isInitialized) {
      await initialize();
    }
    if (!_isAvailable) {
      return false;
    }

    _clearPendingThrottle();
    _lastUpdateSentAt = null;

    try {
      final result = await _channel.invokeMethod<bool>('startLiveUpdate', {
        'title': title,
        'statusText': statusText,
        'shortCriticalText': shortCriticalText,
      });
      return result ?? true;
    } catch (_) {
      return false;
    }
  }

  /// 更新通知内容（实时显示 AI 思考/输出，内置节流）
  Future<bool> updateContent(
    String content, {
    bool isThinking = false,
    String? shortCriticalText,
    String? fallbackText,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }
    if (!_isAvailable) {
      return false;
    }

    final args = <String, dynamic>{
      'content': content,
      'isThinking': isThinking,
      'shortCriticalText': shortCriticalText,
      'fallbackText': fallbackText,
    };

    final now = DateTime.now();
    final lastSent = _lastUpdateSentAt;
    if (lastSent == null ||
        now.difference(lastSent) >= _updateThrottleInterval) {
      _clearPendingThrottle();
      return _dispatchUpdate(args);
    }

    _pendingUpdateArgs = args;
    if (_throttleTimer == null || !_throttleTimer!.isActive) {
      final remaining = _updateThrottleInterval - now.difference(lastSent);
      _throttleTimer = Timer(remaining, () {
        final pending = _pendingUpdateArgs;
        _pendingUpdateArgs = null;
        _throttleTimer = null;
        if (pending != null) {
          unawaited(_dispatchUpdate(pending));
        }
      });
    }
    return true;
  }

  Future<bool> _dispatchUpdate(Map<String, dynamic> args) async {
    _lastUpdateSentAt = DateTime.now();
    try {
      await _channel.invokeMethod('updateContent', args);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 标记 Live Update 为完成状态
  Future<bool> complete({
    String? title,
    String? content,
    String? shortCriticalText,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }
    if (!_isAvailable) {
      return false;
    }

    _clearPendingThrottle();
    _lastUpdateSentAt = null;

    try {
      await _channel.invokeMethod('completeLiveUpdate', {
        'title': title,
        'content': content,
        'shortCriticalText': shortCriticalText,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 停止并取消 Live Update 通知
  Future<bool> stopLiveUpdate() async {
    if (!_isInitialized) {
      await initialize();
    }
    if (!_isAvailable) {
      return false;
    }

    _clearPendingThrottle();
    _lastUpdateSentAt = null;

    try {
      await _channel.invokeMethod('stopLiveUpdate');
      return true;
    } catch (_) {
      return false;
    }
  }
}
