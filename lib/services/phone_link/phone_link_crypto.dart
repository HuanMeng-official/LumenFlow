import 'dart:collection';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto_hash;
import 'package:cryptography/cryptography.dart';

import '../background_compute_worker.dart';

/// 局域网手机连接加密与密钥派生工具。
///
/// 1. 配对阶段：采用基于 Curve25519 的平衡式口令认证密钥交换协议（CPace-X25519）：
///    双方通过 Elligator2 将 6 位一次性配对码与客户端随机挑战映射到 Curve25519 素数阶子群生成元 G，
///    再以独立临时标量交换公钥分片 Ya / Yb 并计算共享点 K，最后在两步握手中完成双向密钥确认。
///    即使主动中间人截获并丢弃局域网明文配对报文，也无法离线穷举 6 位配对码。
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

  static const int x25519KeyLength = 32;

  static final BigInt _curve25519P = (BigInt.one << 255) - BigInt.from(19);
  static final BigInt _curve25519A = BigInt.from(486662);
  static final BigInt _curve25519A24 = BigInt.from(121665);
  static final BigInt _curve25519ExpLegendre =
      (_curve25519P - BigInt.one) >> 1;
  static final BigInt _curve25519ExpInv = _curve25519P - BigInt.two;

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

  /// 生成 CPace-X25519 随机 32 字节临时私钥标量。
  static Uint8List generateCpaceScalar() {
    final bytes = Uint8List(x25519KeyLength);
    for (var i = 0; i < x25519KeyLength; i++) {
      bytes[i] = _secureRandom.nextInt(256);
    }
    // 按 RFC 7748 规范钳位（8 的倍数，最高有效位固定在 bit 254）。
    bytes[0] &= 248;
    bytes[31] &= 127;
    bytes[31] |= 64;
    return bytes;
  }

  /// 在后台 Isolate 中生成 CPace-X25519 公钥分片 `Y = [scalar] * G(pairingCode, clientNonce)`。
  static Future<String> computeCpacePublicShareBase64({
    required Uint8List scalar,
    required String pairingCode,
    required String clientNonce,
  }) async {
    final scalarCopy = Uint8List.fromList(scalar);
    final shareBytes = await Isolate.run(() {
      final generator = _deriveCpaceGenerator(pairingCode, clientNonce);
      return x25519ScalarMult(scalarCopy, generator);
    });
    if (!_isNonZero32(shareBytes)) {
      throw const FormatException('Degenerate CPace public share');
    }
    return base64Encode(shareBytes);
  }

  /// 在后台 Isolate 中计算 CPace-X25519 共享点并派生双向确认密钥与 32 字节会话主密钥。
  ///
  /// 若对端分片落入 Curve25519 低阶子群（乘积为全零），立即抛出 [FormatException]。
  static Future<
    ({String sharedSecretBase64, String clientProof, String serverProof})
  >
  finishCpaceHandshake({
    required Uint8List localScalar,
    required String remoteShareBase64,
    required String clientShareBase64,
    required String serverShareBase64,
    required String clientNonce,
    required String serverNonce,
    required String deviceId,
  }) async {
    if (!isValidX25519PublicKeyBase64(remoteShareBase64)) {
      throw const FormatException('Invalid CPace remote share');
    }
    final scalarCopy = Uint8List.fromList(localScalar);
    final remoteBytes = Uint8List.fromList(
      base64Decode(remoteShareBase64.trim()),
    );
    final sharedPoint = await Isolate.run(
      () => x25519ScalarMult(scalarCopy, remoteBytes),
    );
    if (!_isNonZero32(sharedPoint)) {
      throw const FormatException('Low-order CPace peer share rejected');
    }

    final transcript =
        '$clientNonce|$serverNonce|$deviceId|$clientShareBase64|$serverShareBase64';
    final salt = utf8.encode('lumenflow-cpace-v3:$transcript');
    final ikm = SecretKey(sharedPoint);

    final sharedSecretKey = await _hkdf.deriveKey(
      secretKey: ikm,
      nonce: salt,
      info: utf8.encode('lumenflow-phone-link-v1'),
    );
    final c2sConfirmKey = await _hkdf.deriveKey(
      secretKey: ikm,
      nonce: salt,
      info: utf8.encode('lumenflow-cpace-confirm-c2s'),
    );
    final s2cConfirmKey = await _hkdf.deriveKey(
      secretKey: ikm,
      nonce: salt,
      info: utf8.encode('lumenflow-cpace-confirm-s2c'),
    );

    final c2sMac = await _hmacSha256.calculateMac(
      utf8.encode('c2s|$transcript'),
      secretKey: c2sConfirmKey,
    );
    final s2cMac = await _hmacSha256.calculateMac(
      utf8.encode('s2c|$transcript'),
      secretKey: s2cConfirmKey,
    );

    return (
      sharedSecretBase64: base64Encode(await sharedSecretKey.extractBytes()),
      clientProof: base64Url.encode(c2sMac.bytes).replaceAll('=', ''),
      serverProof: base64Url.encode(s2cMac.bytes).replaceAll('=', ''),
    );
  }

  /// RFC 7748 Curve25519 Montgomery 梯子标量乘法（支持任意曲线基点，供 CPace-X25519 使用）。
  static Uint8List x25519ScalarMult(Uint8List scalar, Uint8List uCoord) {
    if (scalar.length != x25519KeyLength || uCoord.length != x25519KeyLength) {
      throw const FormatException('X25519 inputs must be 32 bytes');
    }
    final clamped = Uint8List.fromList(scalar);
    clamped[0] &= 248;
    clamped[31] &= 127;
    clamped[31] |= 64;
    final k = _decodeLittleEndian(clamped);

    final uBytes = Uint8List.fromList(uCoord);
    uBytes[31] &= 127; // RFC 7748: 屏蔽 u 坐标最高位。
    final x1 = _decodeLittleEndian(uBytes) % _curve25519P;

    final p = _curve25519P;
    var x2 = BigInt.one;
    var z2 = BigInt.zero;
    var x3 = x1;
    var z3 = BigInt.one;
    var swap = 0;

    for (var t = 254; t >= 0; t--) {
      final kt = ((k >> t) & BigInt.one).toInt();
      swap ^= kt;
      if (swap != 0) {
        final tmpX = x2;
        x2 = x3;
        x3 = tmpX;
        final tmpZ = z2;
        z2 = z3;
        z3 = tmpZ;
      }
      swap = kt;

      final a = (x2 + z2) % p;
      final aa = (a * a) % p;
      final b = (x2 - z2) % p;
      final bb = (b * b) % p;
      final e = (aa - bb) % p;
      final c = (x3 + z3) % p;
      final d = (x3 - z3) % p;
      final da = (d * a) % p;
      final cb = (c * b) % p;

      final sum = (da + cb) % p;
      final diff = (da - cb) % p;
      x3 = (sum * sum) % p;
      z3 = (x1 * ((diff * diff) % p)) % p;
      x2 = (aa * bb) % p;
      z2 = (e * ((aa + (_curve25519A24 * e) % p) % p)) % p;
    }

    if (swap != 0) {
      final tmpX = x2;
      x2 = x3;
      x3 = tmpX;
      final tmpZ = z2;
      z2 = z3;
      z3 = tmpZ;
    }

    final result = (x2 * z2.modPow(_curve25519ExpInv, p)) % p;
    return _encodeLittleEndian32(result);
  }

  /// 通过 Elligator2 将 `(pairingCode, clientNonce)` 哈希映射到 Curve25519 主曲线上的 u 坐标。
  static Uint8List _deriveCpaceGenerator(
    String pairingCode,
    String clientNonce,
  ) {
    final p = _curve25519P;
    final a = _curve25519A;
    for (var counter = 0; counter < 16; counter++) {
      final digest = crypto_hash.sha256
          .convert(
            utf8.encode(
              'lumenflow-cpace-gen-v3|$counter|$pairingCode|$clientNonce',
            ),
          )
          .bytes;
      final buf = Uint8List.fromList(digest);
      buf[31] &= 127;
      final r = _decodeLittleEndian(buf) % p;
      if (r == BigInt.zero) continue;

      final r2 = (r * r) % p;
      final denom = (BigInt.one + (BigInt.two * r2) % p) % p;
      if (denom == BigInt.zero) continue;

      final u1 = ((-a) % p * denom.modPow(_curve25519ExpInv, p)) % p;
      final u1Sq = (u1 * u1) % p;
      final g = (((u1Sq * u1) % p) + ((a * u1Sq) % p) + u1) % p;
      final legendre = g.modPow(_curve25519ExpLegendre, p);

      final u = (g == BigInt.zero || legendre == BigInt.one)
          ? u1
          : ((-u1 - a) % p);
      if (u == BigInt.zero) continue;
      return _encodeLittleEndian32(u);
    }
    throw StateError('Failed to derive CPace generator');
  }

  static BigInt _decodeLittleEndian(Uint8List bytes) {
    var value = BigInt.zero;
    for (var i = bytes.length - 1; i >= 0; i--) {
      value = (value << 8) | BigInt.from(bytes[i]);
    }
    return value;
  }

  static Uint8List _encodeLittleEndian32(BigInt value) {
    final out = Uint8List(x25519KeyLength);
    var v = value;
    final mask = BigInt.from(0xFF);
    for (var i = 0; i < x25519KeyLength; i++) {
      out[i] = (v & mask).toInt();
      v >>= 8;
    }
    return out;
  }

  static bool _isNonZero32(Uint8List bytes) {
    if (bytes.length != x25519KeyLength) return false;
    var acc = 0;
    for (final b in bytes) {
      acc |= b;
    }
    return acc != 0;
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
