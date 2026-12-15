import 'dart:async';

import 'ai_error.dart';

class CancellationToken {
  final Completer<void> _completer = Completer<void>();
  final List<void Function()> _listeners = <void Function()>[];
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  Future<void> get whenCancelled => _completer.future;

  /// 注册可撤销的取消监听器；返回取消注册的清理函数，避免在 `whenCancelled` 上累积监听器。
  void Function() addListener(void Function() listener) {
    if (_cancelled) {
      listener();
      return _noop;
    }
    _listeners.add(listener);
    return () {
      _listeners.remove(listener);
    };
  }

  static void _noop() {}

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final snapshot = List<void Function()>.of(_listeners);
    _listeners.clear();
    if (!_completer.isCompleted) {
      _completer.complete();
    }
    for (final listener in snapshot) {
      try {
        listener();
      } catch (_) {
        // Best-effort cancellation hook.
      }
    }
  }

  void throwIfCancelled() {
    if (_cancelled) {
      throw const AIError(
        type: AIErrorType.cancelled,
        message: 'Request cancelled',
      );
    }
  }
}
