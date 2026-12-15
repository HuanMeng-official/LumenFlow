import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import '../contracts/ai_error.dart';
import '../contracts/cancellation_token.dart';

const int defaultMaxHttpBodyBytes = 16 * 1024 * 1024;
const int defaultMaxErrorBodyBytes = 2 * 1024 * 1024;

/// 以 O(1) 可撤销监听方式等待 [future] 或在 [token] 取消时立即抛出取消错误。
Future<T> raceWithCancellation<T>(
  Future<T> future,
  CancellationToken? token,
) {
  if (token == null) return future;
  token.throwIfCancelled();

  final completer = Completer<T>();
  late final void Function() removeListener;
  removeListener = token.addListener(() {
    if (!completer.isCompleted) {
      completer.completeError(
        const AIError(
          type: AIErrorType.cancelled,
          message: 'Request cancelled',
        ),
      );
    }
  });

  future.then(
    (value) {
      removeListener();
      if (!completer.isCompleted) {
        completer.complete(value);
      }
    },
    onError: (Object error, StackTrace stackTrace) {
      removeListener();
      if (!completer.isCompleted) {
        completer.completeError(error, stackTrace);
      }
    },
  );

  return completer.future;
}

/// 在字节上限、超时与取消信号约束下读取 HTTP 响应体，使用 `allowMalformed: true`
/// 防止非 UTF-8 网关错误页掩盖原始 HTTP 状态码。
Future<String> readBoundedUtf8Stream(
  Stream<List<int>> stream, {
  required Duration timeout,
  CancellationToken? token,
  int maxBytes = defaultMaxHttpBodyBytes,
}) async {
  token?.throwIfCancelled();

  final builder = BytesBuilder(copy: false);
  final completer = Completer<String>();
  StreamSubscription<List<int>>? subscription;
  Timer? timer;
  void Function()? removeCancel;

  void cleanup() {
    timer?.cancel();
    timer = null;
    removeCancel?.call();
    removeCancel = null;
  }

  void fail(Object error, [StackTrace? stackTrace]) {
    if (completer.isCompleted) return;
    cleanup();
    final sub = subscription;
    subscription = null;
    if (sub != null) {
      unawaited(sub.cancel().catchError((Object _) {}));
    }
    completer.completeError(error, stackTrace);
  }

  timer = Timer(timeout, () {
    fail(TimeoutException('Stream read timed out', timeout));
  });

  removeCancel = token?.addListener(() {
    fail(
      const AIError(
        type: AIErrorType.cancelled,
        message: 'Request cancelled',
      ),
    );
  });

  subscription = stream.listen(
    (chunk) {
      if (completer.isCompleted) return;
      if (builder.length + chunk.length > maxBytes) {
        fail(
          const AIError(
            type: AIErrorType.invalidResponse,
            message: 'Response body exceeded size limit',
          ),
        );
        return;
      }
      builder.add(chunk);
    },
    onError: (Object error, StackTrace stackTrace) {
      fail(error, stackTrace);
    },
    onDone: () {
      if (completer.isCompleted) return;
      cleanup();
      completer.complete(
        utf8.decode(builder.takeBytes(), allowMalformed: true),
      );
    },
    cancelOnError: true,
  );

  return completer.future;
}

/// 异步排空并丢弃未消费的响应流，避免底层 keep-alive Socket 滞留。
void drainAndIgnore(Stream<List<int>> stream) {
  unawaited(stream.drain<void>().catchError((Object _) {}));
}
