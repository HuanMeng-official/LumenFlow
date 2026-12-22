import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// 归档已加密但调用方未提供口令。
class LumenflowPassphraseRequiredException extends FormatException {
  const LumenflowPassphraseRequiredException([
    super.message = 'Passphrase required for encrypted lumenflow archive',
  ]);
}

/// 解密口令错误，或密文/元信息已遭篡改导致认证标签校验失败。
class LumenflowInvalidPassphraseException extends FormatException {
  const LumenflowInvalidPassphraseException([
    super.message = 'Invalid passphrase or corrupted encrypted lumenflow archive',
  ]);
}

/// `.lumenflow` v2.1 外层 `manifest.json` 中的 `encryption` 元数据块。
class LumenflowEncryptionMetadata {
  const LumenflowEncryptionMetadata({
    required this.algorithm,
    required this.kdf,
    required this.iterations,
    required this.salt,
    required this.nonce,
  });

  static const String defaultAlgorithm = 'AES-256-GCM';
  static const String defaultKdf = 'PBKDF2-HMAC-SHA256';
  static const int defaultIterations = 210000;
  static const int minIterations = 100000;
  static const int maxIterations = 1000000;
  static const int saltLength = 16;
  static const int maxSaltLength = 64;
  static const int nonceLength = 12;
  static const int macLength = 16;
  static const int keyBits = 256;

  final String algorithm;
  final String kdf;
  final int iterations;
  final Uint8List salt;
  final Uint8List nonce;

  Map<String, dynamic> toJson() {
    return {
      'algorithm': algorithm,
      'kdf': kdf,
      'iterations': iterations,
      'salt': base64Encode(salt),
      'nonce': base64Encode(nonce),
    };
  }

  factory LumenflowEncryptionMetadata.fromJson(Map<String, dynamic> json) {
    final algorithm = json['algorithm'];
    if (algorithm != defaultAlgorithm) {
      throw FormatException('Unsupported encryption algorithm: $algorithm');
    }

    final kdf = json['kdf'];
    if (kdf != defaultKdf) {
      throw FormatException('Unsupported encryption KDF: $kdf');
    }

    final iterations = json['iterations'];
    if (iterations is! int ||
        iterations < minIterations ||
        iterations > maxIterations) {
      throw FormatException('Invalid encryption KDF iterations: $iterations');
    }

    final saltRaw = json['salt'];
    if (saltRaw is! String || saltRaw.isEmpty) {
      throw const FormatException('Missing encryption salt');
    }
    final Uint8List salt;
    try {
      salt = base64Decode(saltRaw);
    } catch (_) {
      throw const FormatException('Invalid encryption salt encoding');
    }
    if (salt.length < saltLength || salt.length > maxSaltLength) {
      throw const FormatException('Invalid encryption salt length');
    }

    final nonceRaw = json['nonce'];
    if (nonceRaw is! String || nonceRaw.isEmpty) {
      throw const FormatException('Missing encryption nonce');
    }
    final Uint8List nonce;
    try {
      nonce = base64Decode(nonceRaw);
    } catch (_) {
      throw const FormatException('Invalid encryption nonce encoding');
    }
    if (nonce.length != nonceLength) {
      throw const FormatException('Invalid encryption nonce length');
    }

    return LumenflowEncryptionMetadata(
      algorithm: algorithm as String,
      kdf: kdf as String,
      iterations: iterations,
      salt: salt,
      nonce: nonce,
    );
  }
}

/// `.lumenflow` v2.1 口令加解密原语（PBKDF2-HMAC-SHA256 + AES-256-GCM）。
///
/// KDF 派生与 AEAD 加解密均在独立 Isolate 中执行，避免阻塞 Flutter 主线程动画。
class LumenflowArchiveCrypto {
  const LumenflowArchiveCrypto._();

  static Uint8List buildAad({
    required String version,
    required String archiveType,
  }) {
    return Uint8List.fromList(utf8.encode('lumenflow:$version:$archiveType'));
  }

  static Uint8List _randomBytes(int length) {
    final random = Random.secure();
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return bytes;
  }

  /// 在当前 Isolate 内直接执行口令加密（供已经处于后台 Isolate 的整包流水线复用，避免嵌套 Isolate）。
  static Future<
    ({LumenflowEncryptionMetadata metadata, Uint8List ciphertextWithTag})
  >
  encryptInline({
    required List<int> plaintext,
    required String passphrase,
    required String version,
    required String archiveType,
    int iterations = LumenflowEncryptionMetadata.defaultIterations,
  }) async {
    if (passphrase.isEmpty) {
      throw const FormatException('Passphrase must not be empty');
    }
    if (iterations < LumenflowEncryptionMetadata.minIterations ||
        iterations > LumenflowEncryptionMetadata.maxIterations) {
      throw FormatException('Invalid encryption KDF iterations: $iterations');
    }

    final salt = _randomBytes(LumenflowEncryptionMetadata.saltLength);
    final nonce = _randomBytes(LumenflowEncryptionMetadata.nonceLength);
    final aad = buildAad(version: version, archiveType: archiveType);
    final plainBytes = plaintext is Uint8List
        ? plaintext
        : Uint8List.fromList(plaintext);
    final passphraseBytes = Uint8List.fromList(utf8.encode(passphrase));

    final ciphertextWithTag = await _encryptWorker(
      plainBytes: plainBytes,
      passphraseBytes: passphraseBytes,
      salt: salt,
      nonce: nonce,
      aad: aad,
      iterations: iterations,
    );

    final metadata = LumenflowEncryptionMetadata(
      algorithm: LumenflowEncryptionMetadata.defaultAlgorithm,
      kdf: LumenflowEncryptionMetadata.defaultKdf,
      iterations: iterations,
      salt: salt,
      nonce: nonce,
    );

    return (metadata: metadata, ciphertextWithTag: ciphertextWithTag);
  }

  /// 使用用户口令加密内层归档字节，返回 `encryption` 元数据与 `ciphertext || tag`。
  static Future<
    ({LumenflowEncryptionMetadata metadata, Uint8List ciphertextWithTag})
  >
  encrypt({
    required List<int> plaintext,
    required String passphrase,
    required String version,
    required String archiveType,
    int iterations = LumenflowEncryptionMetadata.defaultIterations,
  }) async {
    if (passphrase.isEmpty) {
      throw const FormatException('Passphrase must not be empty');
    }
    if (iterations < LumenflowEncryptionMetadata.minIterations ||
        iterations > LumenflowEncryptionMetadata.maxIterations) {
      throw FormatException('Invalid encryption KDF iterations: $iterations');
    }

    final salt = _randomBytes(LumenflowEncryptionMetadata.saltLength);
    final nonce = _randomBytes(LumenflowEncryptionMetadata.nonceLength);
    final aad = buildAad(version: version, archiveType: archiveType);
    final plainBytes = plaintext is Uint8List
        ? plaintext
        : Uint8List.fromList(plaintext);
    final passphraseBytes = Uint8List.fromList(utf8.encode(passphrase));

    final ciphertextWithTag = await Isolate.run(
      () => _encryptWorker(
        plainBytes: plainBytes,
        passphraseBytes: passphraseBytes,
        salt: salt,
        nonce: nonce,
        aad: aad,
        iterations: iterations,
      ),
    );

    final metadata = LumenflowEncryptionMetadata(
      algorithm: LumenflowEncryptionMetadata.defaultAlgorithm,
      kdf: LumenflowEncryptionMetadata.defaultKdf,
      iterations: iterations,
      salt: salt,
      nonce: nonce,
    );

    return (metadata: metadata, ciphertextWithTag: ciphertextWithTag);
  }

  /// 在当前 Isolate 内直接执行口令解密（供已经处于后台 Isolate 的整包流水线复用，避免嵌套 Isolate）。
  static Future<Uint8List> decryptInline({
    required List<int> ciphertextWithTag,
    required LumenflowEncryptionMetadata metadata,
    required String? passphrase,
    required String version,
    required String archiveType,
  }) async {
    if (passphrase == null || passphrase.isEmpty) {
      throw const LumenflowPassphraseRequiredException();
    }
    if (ciphertextWithTag.length < LumenflowEncryptionMetadata.macLength) {
      throw const FormatException('Invalid encrypted lumenflow payload');
    }

    final payloadBytes = ciphertextWithTag is Uint8List
        ? ciphertextWithTag
        : Uint8List.fromList(ciphertextWithTag);
    final passphraseBytes = Uint8List.fromList(utf8.encode(passphrase));
    final aad = buildAad(version: version, archiveType: archiveType);
    final salt = Uint8List.fromList(metadata.salt);
    final nonce = Uint8List.fromList(metadata.nonce);
    final iterations = metadata.iterations;

    return _decryptWorker(
      payloadBytes: payloadBytes,
      passphraseBytes: passphraseBytes,
      salt: salt,
      nonce: nonce,
      aad: aad,
      iterations: iterations,
    );
  }

  /// 使用用户口令解密 `ciphertext || tag` 并验证 GCM 认证标签与 AAD。
  static Future<Uint8List> decrypt({
    required List<int> ciphertextWithTag,
    required LumenflowEncryptionMetadata metadata,
    required String? passphrase,
    required String version,
    required String archiveType,
  }) async {
    if (passphrase == null || passphrase.isEmpty) {
      throw const LumenflowPassphraseRequiredException();
    }
    if (ciphertextWithTag.length < LumenflowEncryptionMetadata.macLength) {
      throw const FormatException('Invalid encrypted lumenflow payload');
    }

    final payloadBytes = ciphertextWithTag is Uint8List
        ? ciphertextWithTag
        : Uint8List.fromList(ciphertextWithTag);
    final passphraseBytes = Uint8List.fromList(utf8.encode(passphrase));
    final aad = buildAad(version: version, archiveType: archiveType);
    final salt = Uint8List.fromList(metadata.salt);
    final nonce = Uint8List.fromList(metadata.nonce);
    final iterations = metadata.iterations;

    return Isolate.run(
      () => _decryptWorker(
        payloadBytes: payloadBytes,
        passphraseBytes: passphraseBytes,
        salt: salt,
        nonce: nonce,
        aad: aad,
        iterations: iterations,
      ),
    );
  }
}

Future<Uint8List> _encryptWorker({
  required Uint8List plainBytes,
  required Uint8List passphraseBytes,
  required Uint8List salt,
  required Uint8List nonce,
  required Uint8List aad,
  required int iterations,
}) async {
  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: iterations,
    bits: LumenflowEncryptionMetadata.keyBits,
  );
  final secretKey = await pbkdf2.deriveKey(
    secretKey: SecretKey(passphraseBytes),
    nonce: salt,
  );
  final algorithm = AesGcm.with256bits();
  final secretBox = await algorithm.encrypt(
    plainBytes,
    secretKey: secretKey,
    nonce: nonce,
    aad: aad,
  );
  final output = Uint8List(
    secretBox.cipherText.length + secretBox.mac.bytes.length,
  );
  output.setRange(0, secretBox.cipherText.length, secretBox.cipherText);
  output.setRange(
    secretBox.cipherText.length,
    output.length,
    secretBox.mac.bytes,
  );
  return output;
}

Future<Uint8List> _decryptWorker({
  required Uint8List payloadBytes,
  required Uint8List passphraseBytes,
  required Uint8List salt,
  required Uint8List nonce,
  required Uint8List aad,
  required int iterations,
}) async {
  final macStart = payloadBytes.length - LumenflowEncryptionMetadata.macLength;
  final cipherText = Uint8List.sublistView(payloadBytes, 0, macStart);
  final macBytes = Uint8List.sublistView(payloadBytes, macStart);

  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: iterations,
    bits: LumenflowEncryptionMetadata.keyBits,
  );
  final secretKey = await pbkdf2.deriveKey(
    secretKey: SecretKey(passphraseBytes),
    nonce: salt,
  );
  final algorithm = AesGcm.with256bits();
  final secretBox = SecretBox(
    cipherText,
    nonce: nonce,
    mac: Mac(macBytes),
  );
  try {
    final clearText = await algorithm.decrypt(
      secretBox,
      secretKey: secretKey,
      aad: aad,
    );
    return Uint8List.fromList(clearText);
  } on SecretBoxAuthenticationError {
    throw const LumenflowInvalidPassphraseException();
  }
}
