import 'dart:collection';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../background_compute_worker.dart';

/// 局域网手机连接加密与密钥派生工具。
///
/// 1. 配对阶段：采用 PBKDF2 强化的配对码双向认证证明（不在网络上明文传输配对码）
///    + X25519 临时密钥交换 + 绑定双方公钥与随机挑战的 HKDF-SHA256 派生会话主密钥。
/// 2. 通信阶段：所有敏感 JSON 载荷与 WebSocket 帧使用 AES-256-GCM 认证加密，
///    绑定方向/端点/设备 ID 作为 AAD，并附带防重放时间戳与随机 nonce。
/// 3. 请求鉴权：HTTP/WebSocket 握手头附带基于共享密钥签名的 HMAC-SHA256 防重放签名，
///    防止被动嗅探静态 Token 伪造请求。
/// 4. 整库同步：通过 HKDF 从共享密钥派生专用同步口令，复用 .lumenflow v2.1 加密传输。
class PhoneLinkCrypto {
  static final X25519 _x25519 = X25519();
  static final Hkdf _hkdf = Hkdf(
    hmac: Hmac.sha256(),
    outputLength: 32,
  );
  static final Hmac _hmacSha256 = Hmac.sha256();
  static final Random _secureRandom = Random.secure();

  static const int _pairingProofPbkdf2Iterations = 120000;
  static const int x25519KeyLength = 32;

  static String generatePairingCode() {
    final value = _secureRandom.nextInt(1000000);
    return value.toString().padLeft(6, '0');
  }

  static String generateRandomToken({int byteLength = 32}) {
    final bytes = List<int>.generate(
      byteLength,
      (_) => _secureRandom.nextInt(256),
      growable: false,
    );
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  static Future<SimpleKeyPair> generateEphemeralKeyPair() {
    return _x25519.newKeyPair();
  }

  static Future<String> extractPublicKeyBase64(SimpleKeyPair keyPair) async {
    final pub = await keyPair.extractPublicKey();
    return base64Encode(pub.bytes);
  }

  /// 校验是否为合法的 Base64 编码 32 字节 X25519 公钥。
  static bool isValidX25519PublicKeyBase64(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return false;
    try {
      final decoded = base64Decode(trimmed);
      if (decoded.length != x25519KeyLength) return false;
      // 拒绝全零低阶点
      return decoded.any((b) => b != 0);
    } catch (_) {
      return false;
    }
  }

  /// 基于配对码与客户端随机挑战派生配对证明密钥（后台 Isolate 执行 PBKDF2-HMAC-SHA256，
  /// 避免局域网明文发送配对码，并大幅提高实时中间人离线爆破成本）。
  static Future<Uint8List> derivePairingAuthKey({
    required String pairingCode,
    required String clientNonce,
  }) async {
    final codeBytes = Uint8List.fromList(utf8.encode(pairingCode));
    final saltBytes = Uint8List.fromList(
      utf8.encode('lumenflow-pair-auth-v2:$clientNonce'),
    );
    return Isolate.run(() async {
      final pbkdf2 = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: _pairingProofPbkdf2Iterations,
        bits: 256,
      );
      final key = await pbkdf2.deriveKey(
        secretKey: SecretKey(codeBytes),
        nonce: saltBytes,
      );
      return Uint8List.fromList(await key.extractBytes());
    });
  }

  static Future<String> computeClientPairingProof({
    required List<int> authKey,
    required String clientPublicKey,
    required String deviceId,
    required String clientNonce,
  }) async {
    final mac = await _hmacSha256.calculateMac(
      utf8.encode('c2s|$clientPublicKey|$deviceId|$clientNonce'),
      secretKey: SecretKey(authKey),
    );
    return base64Url.encode(mac.bytes).replaceAll('=', '');
  }

  static Future<String> computeServerPairingProof({
    required List<int> authKey,
    required String serverPublicKey,
    required String clientPublicKey,
    required String clientNonce,
  }) async {
    final mac = await _hmacSha256.calculateMac(
      utf8.encode('s2c|$serverPublicKey|$clientPublicKey|$clientNonce'),
      secretKey: SecretKey(authKey),
    );
    return base64Url.encode(mac.bytes).replaceAll('=', '');
  }

  /// 基于 X25519 共享密钥与 6 位配对码派生 32 字节会话主密钥（Base64）。
  ///
  /// 可选传入 [transcriptSalt] 绑定双方公钥与随机挑战，防止公钥替换。
  static Future<String> deriveSharedSecretBase64({
    required SimpleKeyPair localKeyPair,
    required String remotePublicKeyBase64,
    required String pairingCode,
    String? transcriptSalt,
  }) async {
    if (!isValidX25519PublicKeyBase64(remotePublicKeyBase64)) {
      throw const FormatException('Invalid X25519 public key');
    }
    final remoteBytes = base64Decode(remotePublicKeyBase64.trim());
    final remotePublicKey = SimplePublicKey(
      remoteBytes,
      type: KeyPairType.x25519,
    );
    final shared = await _x25519.sharedSecretKey(
      keyPair: localKeyPair,
      remotePublicKey: remotePublicKey,
    );
    final saltString = transcriptSalt != null && transcriptSalt.isNotEmpty
        ? 'lumenflow-pair:$pairingCode:$transcriptSalt'
        : 'lumenflow-pair:$pairingCode';
    final derived = await _hkdf.deriveKey(
      secretKey: shared,
      nonce: utf8.encode(saltString),
      info: utf8.encode('lumenflow-phone-link-v1'),
    );
    final bytes = await derived.extractBytes();
    return base64Encode(bytes);
  }

  /// 构造方向/端点/设备绑定的 AES-GCM AAD，防止跨端点或双向帧反射攻击。
  static String buildFrameAad({
    required String direction,
    required String endpoint,
    required String deviceId,
  }) => 'lumenflow-pl-v2|$direction|$endpoint|$deviceId';

  /// 为 HTTP / WebSocket 请求生成带时间戳与一次性 nonce 的 HMAC 鉴权头，
  /// 防止被动嗅探静态 Token 伪造或重放请求。
  static Future<Map<String, String>> buildSignedAuthHeaders({
    required String method,
    required String path,
    required String deviceId,
    required String authToken,
    required String sharedSecretBase64,
  }) async {
    final ts = DateTime.now().millisecondsSinceEpoch.toString();
    final nonce = generateRandomToken(byteLength: 16);
    final sig = await _computeRequestSignature(
      method: method,
      path: path,
      deviceId: deviceId,
      authToken: authToken,
      sharedSecretBase64: sharedSecretBase64,
      timestampMs: ts,
      nonce: nonce,
    );
    return <String, String>{
      'authorization': 'Bearer $authToken',
      'x-lumenflow-device-id': deviceId,
      'x-lumenflow-ts': ts,
      'x-lumenflow-nonce': nonce,
      'x-lumenflow-sig': sig,
    };
  }

  /// 校验 HTTP / WebSocket 请求签名与防重放窗口。
  static Future<bool> verifySignedAuthHeaders({
    required String method,
    required String path,
    required String deviceId,
    required String authToken,
    required String sharedSecretBase64,
    required String timestampMs,
    required String nonce,
    required String signature,
    required PhoneLinkReplayGuard replayGuard,
  }) async {
    if (timestampMs.isEmpty || nonce.isEmpty || signature.isEmpty) {
      return false;
    }
    final ts = int.tryParse(timestampMs);
    if (ts == null) return false;
    if (!replayGuard.isTimestampFresh(ts)) return false;

    final expected = await _computeRequestSignature(
      method: method,
      path: path,
      deviceId: deviceId,
      authToken: authToken,
      sharedSecretBase64: sharedSecretBase64,
      timestampMs: timestampMs,
      nonce: nonce,
    );
    if (!constantTimeEquals(expected, signature)) {
      return false;
    }
    return replayGuard.acceptNonce('$deviceId:$method:$path:$nonce', ts);
  }

  static Future<String> _computeRequestSignature({
    required String method,
    required String path,
    required String deviceId,
    required String authToken,
    required String sharedSecretBase64,
    required String timestampMs,
    required String nonce,
  }) async {
    final secretKey = SecretKey(base64Decode(sharedSecretBase64));
    final authKey = await _hkdf.deriveKey(
      secretKey: secretKey,
      nonce: utf8.encode('lumenflow-http-auth-v2'),
      info: utf8.encode(authToken),
    );
    final canonical =
        '${method.toUpperCase()}\n$path\n$deviceId\n$timestampMs\n$nonce';
    final mac = await _hmacSha256.calculateMac(
      utf8.encode(canonical),
      secretKey: authKey,
    );
    return base64Url.encode(mac.bytes).replaceAll('=', '');
  }

  /// 从共享主密钥派生专用于局域网整库备份加密传输的高熵口令。
  static Future<String> deriveBackupPassphrase(
    String sharedSecretBase64, {
    String? purpose,
  }) async {
    final secretKey = SecretKey(base64Decode(sharedSecretBase64));
    final info = purpose != null && purpose.isNotEmpty
        ? 'full-backup-passphrase:$purpose'
        : 'full-backup-passphrase';
    final derived = await _hkdf.deriveKey(
      secretKey: secretKey,
      nonce: utf8.encode('lumenflow-sync-backup-v1'),
      info: utf8.encode(info),
    );
    final bytes = await derived.extractBytes();
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  /// 使用 AES-256-GCM 加密 JSON 对象，全程在常驻后台 Worker Isolate 中执行，
  /// 输出 {"n": ..., "c": ..., "m": ...}。
  static Future<Map<String, dynamic>> encryptJson(
    Map<String, dynamic> payload,
    String sharedSecretBase64, {
    String? aad,
  }) {
    return BackgroundComputeWorker.instance.encryptPhoneLinkJson(
      payload,
      sharedSecretBase64,
      aad: aad,
    );
  }

  /// 在常驻后台 Worker Isolate 中解密 AES-256-GCM 封装的 JSON 对象。
  static Future<Map<String, dynamic>> decryptJson(
    Map<String, dynamic> envelope,
    String sharedSecretBase64, {
    String? aad,
  }) {
    final n = envelope['n']?.toString() ?? '';
    final c = envelope['c']?.toString() ?? '';
    final m = envelope['m']?.toString() ?? '';
    return BackgroundComputeWorker.instance.decryptPhoneLinkJson(
      n,
      c,
      m,
      sharedSecretBase64,
      aad: aad,
    );
  }

  /// 常量时间字符串比较，避免配对码 / Token 时序侧信道。
  static bool constantTimeEquals(String a, String b) {
    final bytesA = utf8.encode(a);
    final bytesB = utf8.encode(b);
    if (bytesA.length != bytesB.length) return false;
    var diff = 0;
    for (var i = 0; i < bytesA.length; i++) {
      diff |= bytesA[i] ^ bytesB[i];
    }
    return diff == 0;
  }
}

/// 局域网防重放窗口（时间戳新鲜度校验 + 有界 nonce 去重表）。
class PhoneLinkReplayGuard {
  PhoneLinkReplayGuard({
    this.maxClockSkew = const Duration(minutes: 5),
    this.maxEntries = 4096,
  });

  final Duration maxClockSkew;
  final int maxEntries;
  final LinkedHashMap<String, int> _seen = LinkedHashMap<String, int>();

  bool isTimestampFresh(int timestampMs) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (now - timestampMs).abs() <= maxClockSkew.inMilliseconds;
  }

  bool acceptNonce(String nonceKey, int timestampMs) {
    if (!isTimestampFresh(timestampMs)) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    _pruneExpired(now);
    if (_seen.containsKey(nonceKey)) return false;
    // 记录本地接收时间（单调非降），避免客户端时钟偏前导致过期条目被队头阻塞清理。
    _seen[nonceKey] = now;
    while (_seen.length > maxEntries) {
      _seen.remove(_seen.keys.first);
    }
    return true;
  }

  void clear() => _seen.clear();

  void _pruneExpired(int nowMs) {
    final cutoff = nowMs - maxClockSkew.inMilliseconds * 2;
    while (_seen.isNotEmpty) {
      final firstKey = _seen.keys.first;
      if (_seen[firstKey]! < cutoff) {
        _seen.remove(firstKey);
      } else {
        break;
      }
    }
  }
}
