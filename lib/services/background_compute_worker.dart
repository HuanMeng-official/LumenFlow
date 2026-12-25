import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'lumenflow_archive.dart';

/// 常驻后台计算 Worker Isolate（延迟启动、全生命周期复用、异常自动重建）。
///
/// 专门承载高频或较重的纯 Dart CPU 任务，彻底移出 Flutter UI 主 Isolate：
/// 1. 手机连接（Phone Link）全部 AES-256-GCM 加解密与 JSON 编解码；
/// 2. Computer Use 桌面截屏与同步归档的大体积 Base64 编解码；
/// 3. .lumenflow v2.0 对话/角色卡 ZIP 压缩、解压与 SHA-256 校验。
///
/// 使用 TransferableTypedData 传输大字节数组，避免跨 Isolate 二次拷贝。
class BackgroundComputeWorker {
  BackgroundComputeWorker._();

  static final BackgroundComputeWorker instance = BackgroundComputeWorker._();

  Isolate? _isolate;
  SendPort? _workerSendPort;
  ReceivePort? _responsePort;
  ReceivePort? _exitPort;
  StreamSubscription<dynamic>? _responseSub;
  Future<SendPort>? _startFuture;
  Completer<SendPort>? _readyCompleter;
  int _generation = 0;
  int _nextRequestId = 1;
  final Map<int, Completer<Object?>> _pending = <int, Completer<Object?>>{};

  Future<SendPort> _ensureStarted() {
    final existing = _workerSendPort;
    if (existing != null) return Future<SendPort>.value(existing);
    return _startFuture ??= _spawnWorker();
  }

  Future<SendPort> _spawnWorker() async {
    final generation = ++_generation;
    final readyCompleter = Completer<SendPort>();
    _readyCompleter = readyCompleter;
    final responsePort = ReceivePort();
    _responsePort = responsePort;

    _responseSub = responsePort.listen(
      (dynamic message) {
        if (generation != _generation) return;
        if (message is SendPort) {
          _workerSendPort = message;
          if (!readyCompleter.isCompleted) {
            readyCompleter.complete(message);
          }
          if (identical(_readyCompleter, readyCompleter)) {
            _readyCompleter = null;
          }
          return;
        }
        if (message is List && message.length >= 3) {
          final id = message[0] as int;
          final ok = message[1] as bool;
          final payload = message[2];
          final completer = _pending.remove(id);
          if (completer == null || completer.isCompleted) return;
          if (ok) {
            completer.complete(payload);
          } else {
            completer.completeError(_rehydrateError(payload));
          }
        }
      },
      onDone: () {
        if (generation != _generation) return;
        _handleWorkerClosed(
          StateError('BackgroundComputeWorker closed'),
          expectedGeneration: generation,
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        if (generation != _generation) return;
        _handleWorkerClosed(error, expectedGeneration: generation);
      },
    );

    try {
      final exitPort = ReceivePort();
      _exitPort = exitPort;
      exitPort.listen((_) {
        exitPort.close();
        if (generation != _generation) return;
        _handleWorkerClosed(
          StateError('BackgroundComputeWorker exited'),
          expectedGeneration: generation,
        );
      });
      final spawned = await Isolate.spawn<SendPort>(
        _workerMain,
        responsePort.sendPort,
        onExit: exitPort.sendPort,
        debugName: 'LumenFlowComputeWorker',
      );
      if (generation != _generation) {
        spawned.kill(priority: Isolate.immediate);
        if (!readyCompleter.isCompleted) {
          readyCompleter.completeError(
            StateError('BackgroundComputeWorker disposed during spawn'),
          );
        }
        throw StateError('BackgroundComputeWorker disposed during spawn');
      }
      _isolate = spawned;
      return await readyCompleter.future;
    } catch (error) {
      _handleWorkerClosed(error, expectedGeneration: generation);
      rethrow;
    }
  }

  void _handleWorkerClosed(Object error, {int? expectedGeneration}) {
    if (expectedGeneration != null && expectedGeneration != _generation) {
      return;
    }
    _generation++;
    _workerSendPort = null;
    _startFuture = null;
    final ready = _readyCompleter;
    _readyCompleter = null;
    if (ready != null && !ready.isCompleted) {
      ready.completeError(error);
    }
    _isolate = null;
    final sub = _responseSub;
    _responseSub = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
    _responsePort?.close();
    _responsePort = null;
    _exitPort?.close();
    _exitPort = null;

    if (_pending.isNotEmpty) {
      final inflight = List<Completer<Object?>>.from(_pending.values);
      _pending.clear();
      for (final completer in inflight) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
      }
    }
  }

  Future<T> _call<T>(String op, List<Object?> args) async {
    final sendPort = await _ensureStarted();
    final id = _nextRequestId++;
    final completer = Completer<Object?>();
    _pending[id] = completer;
    try {
      sendPort.send(<Object?>[id, op, args]);
    } catch (error) {
      _pending.remove(id);
      _handleWorkerClosed(error);
      rethrow;
    }
    final result = await completer.future;
    return result as T;
  }

  /// 在常驻 Worker Isolate 中使用 AES-256-GCM 加密 Phone Link JSON 载荷。
  Future<Map<String, dynamic>> encryptPhoneLinkJson(
    Map<String, dynamic> payload,
    String sharedSecretBase64, {
    String? aad,
  }) async {
    final result = await _call<Map<Object?, Object?>>(
      'phone_link_encrypt',
      <Object?>[payload, sharedSecretBase64, aad],
    );
    return result.cast<String, dynamic>();
  }

  /// 在常驻 Worker Isolate 中解密 Phone Link AES-256-GCM 载荷并解析 JSON。
  Future<Map<String, dynamic>> decryptPhoneLinkJson(
    String n,
    String c,
    String m,
    String sharedSecretBase64, {
    String? aad,
  }) async {
    final result = await _call<Map<Object?, Object?>>(
      'phone_link_decrypt',
      <Object?>[n, c, m, sharedSecretBase64, aad],
    );
    return result.cast<String, dynamic>();
  }

  /// 在常驻 Worker Isolate 中执行大体积 Base64 解码（零拷贝回传字节）。
  Future<Uint8List> decodeBase64(String encoded) async {
    final transferable = await _call<TransferableTypedData>(
      'base64_decode',
      <Object?>[encoded],
    );
    return transferable.materialize().asUint8List();
  }

  /// 在常驻 Worker Isolate 中执行大体积 Base64 编码。
  Future<String> encodeBase64(Uint8List bytes) {
    final transferable = TransferableTypedData.fromList(<Uint8List>[bytes]);
    return _call<String>('base64_encode', <Object?>[transferable]);
  }

  /// 在常驻 Worker Isolate 中打包 .lumenflow v2.0 ZIP 归档（含 SHA-256 校验）。
  Future<Uint8List> writeLumenflowArchive(
    LumenflowManifest manifest,
    List<LumenflowArchiveFile> files,
  ) async {
    final encodedFiles = <List<Object?>>[
      for (final file in files)
        <Object?>[
          file.path,
          file.role,
          TransferableTypedData.fromList(<Uint8List>[
            file.bytes is Uint8List
                ? file.bytes as Uint8List
                : Uint8List.fromList(file.bytes),
          ]),
        ],
    ];
    final transferable = await _call<TransferableTypedData>(
      'lumenflow_write',
      <Object?>[manifest.toJson(), encodedFiles],
    );
    return transferable.materialize().asUint8List();
  }

  /// 在常驻 Worker Isolate 中解包并校验 .lumenflow v2.0 ZIP 归档。
  Future<LumenflowArchive> readLumenflowArchive(List<int> bytes) async {
    final uint8 = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    final transferable = TransferableTypedData.fromList(<Uint8List>[uint8]);
    final raw = await _call<List<Object?>>(
      'lumenflow_read',
      <Object?>[transferable],
    );
    final manifestJson = (raw[0] as Map).cast<String, dynamic>();
    final rawFiles = raw[1] as List<Object?>;
    final files = <String, List<int>>{};
    for (final entry in rawFiles) {
      final pair = entry as List<Object?>;
      final path = pair[0] as String;
      final data = (pair[1] as TransferableTypedData)
          .materialize()
          .asUint8List();
      files[path] = data;
    }
    return LumenflowArchive(
      manifest: LumenflowManifest.fromJson(manifestJson),
      files: files,
    );
  }

  /// 释放常驻 Worker Isolate（主要用于测试清理）。
  Future<void> dispose() async {
    final isolate = _isolate;
    _handleWorkerClosed(StateError('BackgroundComputeWorker disposed'));
    isolate?.kill(priority: Isolate.immediate);
  }

  static Object _rehydrateError(Object? payload) {
    if (payload is List && payload.length >= 2) {
      final kind = payload[0] as String;
      final message = payload[1] as String;
      switch (kind) {
        case 'passphrase_required':
          return LumenflowPassphraseRequiredException(message);
        case 'invalid_passphrase':
          return LumenflowInvalidPassphraseException(message);
        case 'format':
          return FormatException(message);
        case 'argument':
          return ArgumentError(message);
        case 'state':
          return StateError(message);
      }
    }
    return StateError(payload?.toString() ?? 'Unknown worker error');
  }
}

// 常驻 Worker Isolate 入口：复用加密算法实例与密钥缓存，逐条异步处理消息。
void _workerMain(SendPort hostPort) {
  final receivePort = ReceivePort();
  hostPort.send(receivePort.sendPort);

  final aesGcm = AesGcm.with256bits();
  final secureRandom = Random.secure();
  final secretKeyCache = <String, SecretKey>{};

  SecretKey secretKeyFor(String sharedSecretBase64) {
    final cached = secretKeyCache[sharedSecretBase64];
    if (cached != null) return cached;
    if (secretKeyCache.length >= 16) {
      secretKeyCache.clear();
    }
    return secretKeyCache[sharedSecretBase64] = SecretKey(
      base64Decode(sharedSecretBase64),
    );
  }

  List<Object?> serializeError(Object error) {
    if (error is LumenflowPassphraseRequiredException) {
      return <Object?>['passphrase_required', error.message];
    }
    if (error is LumenflowInvalidPassphraseException) {
      return <Object?>['invalid_passphrase', error.message];
    }
    if (error is FormatException) {
      return <Object?>['format', error.message];
    }
    if (error is ArgumentError) {
      return <Object?>['argument', error.message?.toString() ?? error.toString()];
    }
    if (error is StateError) {
      return <Object?>['state', error.message];
    }
    return <Object?>['unknown', error.toString()];
  }

  Future<Object?> handle(String op, List<Object?> args) async {
    switch (op) {
      case 'phone_link_encrypt':
        final payload = (args[0] as Map).cast<String, dynamic>();
        final secretBase64 = args[1] as String;
        final aadText = args.length > 2 ? args[2] as String? : null;
        final aadBytes = aadText != null && aadText.isNotEmpty
            ? utf8.encode(aadText)
            : const <int>[];
        final plaintext = utf8.encode(jsonEncode(payload));
        final secretKey = secretKeyFor(secretBase64);
        final nonce = List<int>.generate(
          12,
          (_) => secureRandom.nextInt(256),
          growable: false,
        );
        final box = await aesGcm.encrypt(
          plaintext,
          secretKey: secretKey,
          nonce: nonce,
          aad: aadBytes,
        );
        return <String, dynamic>{
          'n': base64Encode(box.nonce),
          'c': base64Encode(box.cipherText),
          'm': base64Encode(box.mac.bytes),
        };

      case 'phone_link_decrypt':
        final n = args[0] as String;
        final c = args[1] as String;
        final m = args[2] as String;
        final secretBase64 = args[3] as String;
        final aadText = args.length > 4 ? args[4] as String? : null;
        final aadBytes = aadText != null && aadText.isNotEmpty
            ? utf8.encode(aadText)
            : const <int>[];
        final nonce = base64Decode(n);
        final cipherText = base64Decode(c);
        final macBytes = base64Decode(m);
        if (nonce.length != 12) {
          throw const FormatException('Invalid Phone Link AES-GCM nonce length');
        }
        if (macBytes.length != 16) {
          throw const FormatException('Invalid Phone Link AES-GCM MAC length');
        }
        final secretKey = secretKeyFor(secretBase64);
        final box = SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes));
        final clearBytes = await aesGcm.decrypt(
          box,
          secretKey: secretKey,
          aad: aadBytes,
        );
        final decoded = jsonDecode(utf8.decode(clearBytes));
        if (decoded is! Map) {
          throw const FormatException('Encrypted Phone Link payload is not a JSON object');
        }
        return decoded.cast<String, dynamic>();

      case 'base64_decode':
        final encoded = args[0] as String;
        final bytes = base64Decode(encoded);
        return TransferableTypedData.fromList(<Uint8List>[bytes]);

      case 'base64_encode':
        final bytes = (args[0] as TransferableTypedData)
            .materialize()
            .asUint8List();
        return base64Encode(bytes);

      case 'lumenflow_write':
        final manifestJson = (args[0] as Map).cast<String, dynamic>();
        final rawFiles = args[1] as List<Object?>;
        final manifest = LumenflowManifest.fromJson(manifestJson);
        final files = <LumenflowArchiveFile>[
          for (final item in rawFiles)
            () {
              final triple = item as List<Object?>;
              return LumenflowArchiveFile(
                path: triple[0] as String,
                role: triple[1] as String,
                bytes: (triple[2] as TransferableTypedData)
                    .materialize()
                    .asUint8List(),
              );
            }(),
        ];
        final encoded = LumenflowArchive.write(manifest, files);
        final uint8 = encoded is Uint8List
            ? encoded
            : Uint8List.fromList(encoded);
        return TransferableTypedData.fromList(<Uint8List>[uint8]);

      case 'lumenflow_read':
        final bytes = (args[0] as TransferableTypedData)
            .materialize()
            .asUint8List();
        final archive = LumenflowArchive.read(bytes);
        final outFiles = <List<Object?>>[
          for (final entry in archive.files.entries)
            <Object?>[
              entry.key,
              TransferableTypedData.fromList(<Uint8List>[
                entry.value is Uint8List
                    ? entry.value as Uint8List
                    : Uint8List.fromList(entry.value),
              ]),
            ],
        ];
        return <Object?>[archive.manifest.toJson(), outFiles];

      default:
        throw ArgumentError('Unsupported worker op: $op');
    }
  }

  receivePort.listen((dynamic message) {
    if (message is! List || message.length < 3) return;
    final id = message[0] as int;
    final op = message[1] as String;
    final args = (message[2] as List).cast<Object?>();

    Future<void>(() async {
      try {
        final result = await handle(op, args);
        hostPort.send(<Object?>[id, true, result]);
      } catch (error) {
        hostPort.send(<Object?>[id, false, serializeError(error)]);
      }
    });
  });
}
