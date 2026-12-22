import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// 局域网手机连接加密与密钥派生工具。
///
/// - 配对阶段：采用 X25519 临时密钥交换 + 6 位配对码作盐的 HKDF-SHA256 派生会话主密钥。
/// - 通信阶段：所有敏感 JSON 载荷与 WebSocket 帧使用 AES-256-GCM 认证加密。
/// - 整库同步：通过 HKDF 从共享密钥派生专用同步口令，复用 `.lumenflow` 归档加密传输。
class PhoneLinkCrypto {
  static final X25519 _x25519 = X25519();
  static final Hkdf _hkdf = Hkdf(
    hmac: Hmac.sha256(),
    outputLength: 32,
  );
  static final Random _secureRandom = Random.secure();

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

  /// 基于 X25519 共享密钥与 6 位配对码派生 32 字节会话主密钥（Base64）。
  static Future<String> deriveSharedSecretBase64({
    required SimpleKeyPair localKeyPair,
    required String remotePublicKeyBase64,
    required String pairingCode,
  }) async {
    final remoteBytes = base64Decode(remotePublicKeyBase64);
    final remotePublicKey = SimplePublicKey(
      remoteBytes,
      type: KeyPairType.x25519,
    );
    final shared = await _x25519.sharedSecretKey(
      keyPair: localKeyPair,
      remotePublicKey: remotePublicKey,
    );
    final derived = await _hkdf.deriveKey(
      secretKey: shared,
      nonce: utf8.encode('lumenflow-pair:$pairingCode'),
      info: utf8.encode('lumenflow-phone-link-v1'),
    );
    final bytes = await derived.extractBytes();
    return base64Encode(bytes);
  }

  /// 从共享主密钥派生专用于局域网整库备份加密传输的高熵口令。
  static Future<String> deriveBackupPassphrase(String sharedSecretBase64) async {
    final secretKey = SecretKey(base64Decode(sharedSecretBase64));
    final derived = await _hkdf.deriveKey(
      secretKey: secretKey,
      nonce: utf8.encode('lumenflow-sync-backup-v1'),
      info: utf8.encode('full-backup-passphrase'),
    );
    final bytes = await derived.extractBytes();
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  /// 大载荷阈值（超过 32 KB 时切入后台 Isolate 执行加解密，避免阻塞主线程与 WebSocket 心跳）。
  static const int _isolateOffloadBytes = 32 * 1024;

  /// 使用 AES-256-GCM 加密 JSON 对象，输出 `{"n": ..., "c": ..., "m": ...}`。
  static Future<Map<String, dynamic>> encryptJson(
    Map<String, dynamic> payload,
    String sharedSecretBase64,
  ) async {
    final jsonText = jsonEncode(payload);
    if (jsonText.length >= _isolateOffloadBytes) {
      return Isolate.run(
        () => _encryptJsonString(jsonText, sharedSecretBase64),
      );
    }
    return _encryptJsonString(jsonText, sharedSecretBase64);
  }

  static Future<Map<String, dynamic>> _encryptJsonString(
    String jsonText,
    String sharedSecretBase64,
  ) async {
    final plaintext = utf8.encode(jsonText);
    final secretKey = SecretKey(base64Decode(sharedSecretBase64));
    final rng = Random.secure();
    final nonce = List<int>.generate(
      12,
      (_) => rng.nextInt(256),
      growable: false,
    );
    final box = await AesGcm.with256bits().encrypt(
      plaintext,
      secretKey: secretKey,
      nonce: nonce,
    );
    return <String, dynamic>{
      'n': base64Encode(box.nonce),
      'c': base64Encode(box.cipherText),
      'm': base64Encode(box.mac.bytes),
    };
  }

  /// 解密 AES-256-GCM 封装的 JSON 对象。
  static Future<Map<String, dynamic>> decryptJson(
    Map<String, dynamic> envelope,
    String sharedSecretBase64,
  ) async {
    final n = envelope['n']?.toString() ?? '';
    final c = envelope['c']?.toString() ?? '';
    final m = envelope['m']?.toString() ?? '';
    if (c.length >= _isolateOffloadBytes) {
      return Isolate.run(
        () => _decryptEnvelopeFields(n, c, m, sharedSecretBase64),
      );
    }
    return _decryptEnvelopeFields(n, c, m, sharedSecretBase64);
  }

  static Future<Map<String, dynamic>> _decryptEnvelopeFields(
    String n,
    String c,
    String m,
    String sharedSecretBase64,
  ) async {
    final nonce = base64Decode(n);
    final cipherText = base64Decode(c);
    final macBytes = base64Decode(m);
    final secretKey = SecretKey(base64Decode(sharedSecretBase64));
    final box = SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes));
    final clearBytes = await AesGcm.with256bits().decrypt(
      box,
      secretKey: secretKey,
    );
    final decoded = jsonDecode(utf8.decode(clearBytes));
    if (decoded is! Map) {
      throw const FormatException(
        'Decrypted Phone Link payload is not a JSON object',
      );
    }
    return decoded.cast<String, dynamic>();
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
