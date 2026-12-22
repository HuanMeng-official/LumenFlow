import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../background_compute_worker.dart';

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

  /// 使用 AES-256-GCM 加密 JSON 对象，全程在常驻后台 Worker Isolate 中执行，
  /// 输出 `{"n": ..., "c": ..., "m": ...}`。
  static Future<Map<String, dynamic>> encryptJson(
    Map<String, dynamic> payload,
    String sharedSecretBase64,
  ) {
    return BackgroundComputeWorker.instance.encryptPhoneLinkJson(
      payload,
      sharedSecretBase64,
    );
  }

  /// 在常驻后台 Worker Isolate 中解密 AES-256-GCM 封装的 JSON 对象。
  static Future<Map<String, dynamic>> decryptJson(
    Map<String, dynamic> envelope,
    String sharedSecretBase64,
  ) {
    final n = envelope['n']?.toString() ?? '';
    final c = envelope['c']?.toString() ?? '';
    final m = envelope['m']?.toString() ?? '';
    return BackgroundComputeWorker.instance.decryptPhoneLinkJson(
      n,
      c,
      m,
      sharedSecretBase64,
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
