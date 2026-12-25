import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import 'background_compute_worker.dart';
import 'lumenflow_archive_crypto.dart';

export 'lumenflow_archive_crypto.dart'
    show
        LumenflowEncryptionMetadata,
        LumenflowInvalidPassphraseException,
        LumenflowPassphraseRequiredException;

const String _manifestPath = 'manifest.json';
const int _maxManifestBytes = 1 * 1024 * 1024;
const int _maxArchiveEntries = 5000;
const int _maxFileBytes = 256 * 1024 * 1024;
const int _maxTotalBytes = 512 * 1024 * 1024;

final RegExp _sha256Pattern = RegExp(r'^[a-f0-9]{64}$');

enum LumenflowArchiveType { settings, conversation, characterCard, fullBackup }

String _typeToJson(LumenflowArchiveType type) {
  switch (type) {
    case LumenflowArchiveType.settings:
      return 'settings';
    case LumenflowArchiveType.conversation:
      return 'conversation';
    case LumenflowArchiveType.characterCard:
      return 'character_card';
    case LumenflowArchiveType.fullBackup:
      return 'full_backup';
  }
}

LumenflowArchiveType _typeFromJson(String value) {
  switch (value) {
    case 'settings':
      return LumenflowArchiveType.settings;
    case 'conversation':
      return LumenflowArchiveType.conversation;
    case 'character_card':
      return LumenflowArchiveType.characterCard;
    case 'full_backup':
      return LumenflowArchiveType.fullBackup;
    default:
      throw FormatException('Unsupported lumenflow type: $value');
  }
}

class LumenflowArchiveFile {
  const LumenflowArchiveFile({
    required this.path,
    required this.role,
    required this.bytes,
  });

  final String path;
  final String role;
  final List<int> bytes;
}

class LumenflowManifestEntry {
  const LumenflowManifestEntry({
    required this.path,
    required this.role,
    required this.size,
    required this.sha256,
  });

  final String path;
  final String role;
  final int size;
  final String sha256;

  Map<String, dynamic> toJson() {
    return {
      'path': path,
      'role': role,
      'size': size,
      'sha256': sha256,
    };
  }
}

class LumenflowManifest {
  const LumenflowManifest({
    required this.type,
    required this.created,
    required this.appVersion,
    required this.title,
    required this.language,
    required this.files,
    this.containsSecrets = false,
    this.includesCharacter = false,
    this.archiveVersion = version,
    this.encryption,
  });

  static const String format = 'lumenflow';
  static const String version = '2.0';
  static const String minReaderVersion = '2.0';
  static const String encryptedVersion = '2.1';
  static const String encryptedMinReaderVersion = '2.1';
  static const String encryptedPayloadPath = 'payload.enc';
  static const String encryptedPayloadRole = 'encrypted_payload';

  final LumenflowArchiveType type;
  final DateTime created;
  final String appVersion;
  final String title;
  final String language;
  final bool containsSecrets;
  final bool includesCharacter;
  final String archiveVersion;
  final LumenflowEncryptionMetadata? encryption;
  final List<LumenflowManifestEntry> files;

  bool get isEncrypted => encryption != null;

  String get effectiveMinReaderVersion =>
      isEncrypted ? encryptedMinReaderVersion : minReaderVersion;

  Map<String, dynamic> toJson() {
    return {
      '_format': format,
      '_version': archiveVersion,
      '_type': _typeToJson(type),
      '_created': created.toUtc().toIso8601String(),
      '_app_version': appVersion,
      '_min_reader_version': effectiveMinReaderVersion,
      '_title': title,
      '_language': language,
      '_contains_secrets': containsSecrets,
      'includes_character': includesCharacter,
      if (encryption != null) 'encryption': encryption!.toJson(),
      'files': files.map((entry) => entry.toJson()).toList(),
    };
  }

  factory LumenflowManifest.fromJson(Map<String, dynamic> json) {
    if (json['_format'] != format) {
      throw const FormatException('Invalid lumenflow manifest format');
    }
    final rawVersion = json['_version'];
    if (rawVersion != version && rawVersion != encryptedVersion) {
      throw FormatException('Unsupported lumenflow version: $rawVersion');
    }
    final isV21 = rawVersion == encryptedVersion;
    final expectedMinReader =
        isV21 ? encryptedMinReaderVersion : minReaderVersion;
    if (json['_min_reader_version'] != expectedMinReader) {
      throw FormatException(
        'Unsupported minimum reader version: '
        '${json['_min_reader_version']}',
      );
    }

    final rawEncryption = json['encryption'];
    LumenflowEncryptionMetadata? encryption;
    if (isV21) {
      if (rawEncryption is! Map) {
        throw const FormatException(
          'Missing encryption metadata for lumenflow v2.1',
        );
      }
      encryption = LumenflowEncryptionMetadata.fromJson(
        rawEncryption.cast<String, dynamic>(),
      );
    } else if (rawEncryption != null) {
      throw const FormatException(
        'Encryption metadata is not allowed in lumenflow v2.0',
      );
    }

    final typeValue = json['_type'];
    if (typeValue is! String) {
      throw const FormatException('Missing lumenflow archive type');
    }
    final type = _typeFromJson(typeValue);

    final createdValue = json['_created'];
    if (createdValue is! String) {
      throw const FormatException('Missing lumenflow creation time');
    }
    final created = DateTime.tryParse(createdValue);
    if (created == null) {
      throw FormatException('Invalid lumenflow creation time: $createdValue');
    }

    final appVersion = json['_app_version'];
    if (appVersion is! String) {
      throw const FormatException('Missing lumenflow app version');
    }
    final title = json['_title'];
    if (title is! String) {
      throw const FormatException('Missing lumenflow title');
    }
    final language = json['_language'];
    if (language is! String) {
      throw const FormatException('Missing lumenflow language');
    }

    final containsSecrets = json['_contains_secrets'] ?? false;
    if (containsSecrets is! bool) {
      throw const FormatException('Invalid _contains_secrets');
    }
    final includesCharacter = json['includes_character'] ?? false;
    if (includesCharacter is! bool) {
      throw const FormatException('Invalid includes_character');
    }

    final filesValue = json['files'];
    if (filesValue is! List) {
      throw const FormatException('Missing lumenflow files list');
    }

    final files = <LumenflowManifestEntry>[];
    for (final item in filesValue) {
      if (item is! Map) {
        throw const FormatException('Invalid lumenflow file entry');
      }
      final path = item['path'];
      final role = item['role'];
      final size = item['size'];
      final sha = item['sha256'];
      if (path is! String ||
          role is! String ||
          size is! int ||
          size < 0 ||
          sha is! String) {
        throw const FormatException('Invalid lumenflow file entry');
      }
      files.add(
        LumenflowManifestEntry(
          path: path,
          role: role,
          size: size,
          sha256: sha,
        ),
      );
    }

    if (isV21) {
      if (files.length != 1 ||
          files.single.path != encryptedPayloadPath ||
          files.single.role != encryptedPayloadRole) {
        throw const FormatException(
          'Encrypted lumenflow v2.1 archive must contain only payload.enc',
        );
      }
    }

    return LumenflowManifest(
      type: type,
      created: created,
      appVersion: appVersion,
      title: title,
      language: language,
      containsSecrets: containsSecrets,
      includesCharacter: includesCharacter,
      archiveVersion: rawVersion as String,
      encryption: encryption,
      files: files,
    );
  }
}

class LumenflowArchive {
  const LumenflowArchive({required this.manifest, required this.files});

  final LumenflowManifest manifest;
  final Map<String, List<int>> files;

  /// 仅解析并校验外层 manifest.json，不解压或解密正文载荷。
  ///
  /// 适用于导入前快速判断归档类型（manifest.type）以及是否为 v2.1 口令加密归档
  /// （manifest.isEncrypted）。
  static LumenflowManifest inspectManifest(List<int> bytes) {
    return _decodeContainerHeader(bytes).manifest;
  }

  /// 同步读取未加密的 v2.0 .lumenflow 归档。
  ///
  /// 若归档为 v2.1 口令加密格式，将抛出 [LumenflowPassphraseRequiredException]，
  /// 调用方应改用 [readAsync] 并提供口令。
  static LumenflowArchive read(List<int> bytes) {
    final container = _readRawContainer(bytes);
    if (container.manifest.isEncrypted) {
      throw const LumenflowPassphraseRequiredException();
    }
    return container;
  }

  /// 异步读取 .lumenflow 归档，兼容 v2.0 明文归档与 v2.1 口令加密归档。
  ///
  /// 1. 未提供 [passphrase] 时走常驻后台 Worker Isolate 解压并校验 v2.0 归档（遇到 v2.1 加密归档会抛出 [LumenflowPassphraseRequiredException]）；
  /// 2. 提供 [passphrase] 时在独立后台 Isolate 中完成外层解包、PBKDF2+AES-256-GCM 解密与内层解包校验，不阻塞 UI 线程也不阻塞高频常驻 Worker。
  static Future<LumenflowArchive> readAsync(
    List<int> bytes, {
    String? passphrase,
    bool requireEncrypted = false,
  }) async {
    if (passphrase == null) {
      if (requireEncrypted) {
        throw const LumenflowPassphraseRequiredException(
          'Encrypted lumenflow archive required',
        );
      }
      return BackgroundComputeWorker.instance.readLumenflowArchive(bytes);
    }

    final uint8 = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    final transferable = TransferableTypedData.fromList(<Uint8List>[uint8]);
    final raw = await Isolate.run<List<Object?>>(
      () => _readEncryptedInIsolate(
        transferable,
        passphrase,
        requireEncrypted: requireEncrypted,
      ),
    );
    final manifest = raw[0] as LumenflowManifest;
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
    return LumenflowArchive(manifest: manifest, files: files);
  }

  static Future<List<Object?>> _readEncryptedInIsolate(
    TransferableTypedData transferable,
    String passphrase, {
    required bool requireEncrypted,
  }) async {
    final bytes = transferable.materialize().asUint8List();
    final container = _readRawContainer(bytes);
    final LumenflowArchive resolved;
    if (!container.manifest.isEncrypted) {
      if (requireEncrypted) {
        throw const LumenflowPassphraseRequiredException(
          'Encrypted lumenflow archive required',
        );
      }
      resolved = container;
    } else {
      final encryption = container.manifest.encryption!;
      final encryptedPayload =
          container.files[LumenflowManifest.encryptedPayloadPath];
      if (encryptedPayload == null) {
        throw const FormatException('Missing payload.enc');
      }

      final innerBytes = await LumenflowArchiveCrypto.decryptInline(
        ciphertextWithTag: encryptedPayload,
        metadata: encryption,
        passphrase: passphrase,
        version: container.manifest.archiveVersion,
        archiveType: _typeToJson(container.manifest.type),
      );

      final inner = read(innerBytes);
      if (inner.manifest.type != container.manifest.type) {
        throw const FormatException('Encrypted payload archive type mismatch');
      }

      final mergedManifest = LumenflowManifest(
        type: inner.manifest.type,
        created: inner.manifest.created,
        appVersion: inner.manifest.appVersion,
        title: inner.manifest.title,
        language: inner.manifest.language,
        containsSecrets: inner.manifest.containsSecrets,
        includesCharacter: inner.manifest.includesCharacter,
        archiveVersion: container.manifest.archiveVersion,
        encryption: encryption,
        files: inner.manifest.files,
      );
      resolved = LumenflowArchive(manifest: mergedManifest, files: inner.files);
    }

    final outFiles = <List<Object?>>[
      for (final entry in resolved.files.entries)
        <Object?>[
          entry.key,
          TransferableTypedData.fromList(<Uint8List>[
            entry.value is Uint8List
                ? entry.value as Uint8List
                : Uint8List.fromList(entry.value),
          ]),
        ],
    ];
    return <Object?>[resolved.manifest, outFiles];
  }

  static ({LumenflowManifest manifest, Map<String, ArchiveFile> archiveFiles})
  _decodeContainerHeader(List<int> bytes) {
    if (bytes.length > _maxTotalBytes) {
      throw const FormatException('Lumenflow archive is too large');
    }
    if (bytes.length < 2 || bytes[0] != 0x50 || bytes[1] != 0x4B) {
      _throwNotArchive(bytes);
    }

    _preflightValidateZip(bytes);

    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      return _throwNotArchive(bytes);
    }

    if (archive.files.length > _maxArchiveEntries) {
      throw const FormatException('Too many entries in lumenflow archive');
    }

    ArchiveFile? manifestFile;
    final archiveFiles = <String, ArchiveFile>{};
    final seenEntries = <String>{};
    var declaredTotal = 0;
    for (final file in archive.files) {
      if (!file.isFile) {
        continue;
      }
      if (file.isSymbolicLink) {
        throw const FormatException('Symlink entries are not supported');
      }
      final name = _validatePath(file.name);
      if (!seenEntries.add(name.toLowerCase())) {
        throw FormatException('Duplicate archive entry: $name');
      }

      final limit = _entrySizeLimit(name);
      if (file.size < 0 || file.size > limit) {
        throw FormatException('File too large: $name');
      }
      declaredTotal += file.size;
      if (declaredTotal > _maxTotalBytes) {
        throw const FormatException('Lumenflow archive is too large');
      }

      if (name == _manifestPath) {
        manifestFile = file;
      } else {
        archiveFiles[name] = file;
      }
    }

    if (manifestFile == null) {
      throw const FormatException('Missing manifest.json');
    }

    final Map<String, dynamic> manifestJson;
    try {
      final manifestBytes = _decompressBounded(
        manifestFile,
        _maxManifestBytes,
      );
      if (manifestBytes.length > _maxManifestBytes ||
          manifestBytes.length != manifestFile.size) {
        throw const FormatException('Invalid manifest.json size');
      }
      final decoded = jsonDecode(
        utf8.decode(manifestBytes, allowMalformed: false),
      );
      if (decoded is! Map) {
        throw const FormatException('Invalid manifest.json');
      }
      manifestJson = decoded.cast<String, dynamic>();
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Invalid manifest.json');
    }

    final manifest = LumenflowManifest.fromJson(manifestJson);
    if (manifest.files.length + 1 > _maxArchiveEntries) {
      throw const FormatException('Too many files in lumenflow archive');
    }
    return (manifest: manifest, archiveFiles: archiveFiles);
  }

  static LumenflowArchive _readRawContainer(List<int> bytes) {
    final header = _decodeContainerHeader(bytes);
    final manifest = header.manifest;
    final archiveFiles = header.archiveFiles;

    final files = <String, List<int>>{};
    final seenPaths = <String>{};
    var totalBytes = 0;
    for (final entry in manifest.files) {
      final path = _validatePath(entry.path);
      if (path != entry.path) {
        throw FormatException('Non-normalized path: ${entry.path}');
      }
      if (path.toLowerCase() == _manifestPath) {
        throw const FormatException('manifest.json cannot be a payload file');
      }
      if (!seenPaths.add(path.toLowerCase())) {
        throw FormatException('Duplicate manifest path: $path');
      }
      final entryMax = _entrySizeLimit(path);
      if (entry.size > entryMax) {
        throw FormatException('File too large: $path');
      }
      if (!_sha256Pattern.hasMatch(entry.sha256)) {
        throw FormatException('Invalid sha256 for $path');
      }
      final zipped = archiveFiles[path];
      if (zipped == null) {
        throw FormatException('Missing file: $path');
      }
      if (zipped.size != entry.size) {
        throw FormatException('Declared size mismatch for $path');
      }
      final remaining = _maxTotalBytes - totalBytes;
      if (remaining <= 0) {
        throw const FormatException('Lumenflow archive is too large');
      }
      final limit = remaining < entryMax ? remaining : entryMax;
      final content = _decompressBounded(zipped, limit);
      if (content.length != entry.size) {
        throw FormatException('Size mismatch for $path');
      }
      if (sha256.convert(content).toString() != entry.sha256) {
        throw FormatException('sha256 mismatch for $path');
      }
      totalBytes += content.length;
      if (totalBytes > _maxTotalBytes) {
        throw const FormatException('Lumenflow archive is too large');
      }
      files[path] = content;
    }

    return LumenflowArchive(manifest: manifest, files: files);
  }

  static int _entrySizeLimit(String path) {
    if (path == _manifestPath) return _maxManifestBytes;
    if (path == LumenflowManifest.encryptedPayloadPath) return _maxTotalBytes;
    return _maxFileBytes;
  }

  static List<int> write(
    LumenflowManifest manifest,
    List<LumenflowArchiveFile> files,
  ) {
    if (files.length + 1 > _maxArchiveEntries) {
      throw const FormatException('Too many entries in lumenflow archive');
    }

    final entries = <LumenflowManifestEntry>[];
    final contents = <String, List<int>>{};
    final seenPaths = <String>{};
    var totalBytes = 0;

    for (final file in files) {
      final path = _validatePath(file.path);
      if (path != file.path) {
        throw FormatException('Non-normalized path: ${file.path}');
      }
      if (path.toLowerCase() == _manifestPath) {
        throw const FormatException('manifest.json cannot be a payload file');
      }
      if (!seenPaths.add(path.toLowerCase())) {
        throw FormatException('Duplicate archive path: $path');
      }
      final content = List<int>.from(file.bytes);
      if (content.length > _maxFileBytes) {
        throw FormatException('File too large: $path');
      }
      totalBytes += content.length;
      if (totalBytes > _maxTotalBytes) {
        throw const FormatException('Lumenflow archive is too large');
      }
      entries.add(
        LumenflowManifestEntry(
          path: path,
          role: file.role,
          size: content.length,
          sha256: sha256.convert(content).toString(),
        ),
      );
      contents[path] = content;
    }

    final effectiveManifest = LumenflowManifest(
      type: manifest.type,
      created: manifest.created,
      appVersion: manifest.appVersion,
      title: manifest.title,
      language: manifest.language,
      containsSecrets: manifest.containsSecrets,
      includesCharacter: manifest.includesCharacter,
      files: entries,
    );

    final manifestBytes = utf8.encode(jsonEncode(effectiveManifest.toJson()));
    final archive = Archive()
      ..addFile(
        ArchiveFile(_manifestPath, manifestBytes.length, manifestBytes),
      );
    for (final entry in entries) {
      final content = contents[entry.path]!;
      archive.addFile(ArchiveFile(entry.path, content.length, content));
    }

    return ZipEncoder().encode(archive);
  }

  /// 异步在常驻后台 Worker Isolate 中打包未加密的 v2.0 .lumenflow ZIP 归档。
  static Future<Uint8List> writeAsync(
    LumenflowManifest manifest,
    List<LumenflowArchiveFile> files,
  ) {
    return BackgroundComputeWorker.instance.writeLumenflowArchive(
      manifest,
      files,
    );
  }

  /// 生成口令加密的 .lumenflow v2.1 归档。
  ///
  /// 整条流水线（内层 ZIP 压缩 + SHA-256 + PBKDF2-HMAC-SHA256 + AES-256-GCM + 外层 ZIP 封装）
  /// 全部在独立后台 Isolate 中执行，彻底避免阻塞 Flutter UI 线程。
  static Future<List<int>> writeEncrypted(
    LumenflowManifest manifest,
    List<LumenflowArchiveFile> files, {
    required String passphrase,
    int iterations = LumenflowEncryptionMetadata.defaultIterations,
  }) async {
    if (passphrase.isEmpty) {
      throw const FormatException('Passphrase must not be empty');
    }

    final manifestJson = manifest.toJson();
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

    final transferable = await Isolate.run<TransferableTypedData>(
      () => _writeEncryptedInIsolate(
        manifestJson: manifestJson,
        encodedFiles: encodedFiles,
        passphrase: passphrase,
        iterations: iterations,
      ),
    );
    return transferable.materialize().asUint8List();
  }

  static Future<TransferableTypedData> _writeEncryptedInIsolate({
    required Map<String, dynamic> manifestJson,
    required List<List<Object?>> encodedFiles,
    required String passphrase,
    required int iterations,
  }) async {
    final manifest = LumenflowManifest.fromJson(manifestJson);
    final files = <LumenflowArchiveFile>[
      for (final triple in encodedFiles)
        LumenflowArchiveFile(
          path: triple[0] as String,
          role: triple[1] as String,
          bytes: (triple[2] as TransferableTypedData)
              .materialize()
              .asUint8List(),
        ),
    ];

    final innerBytes = write(manifest, files);
    final encrypted = await LumenflowArchiveCrypto.encryptInline(
      plaintext: innerBytes,
      passphrase: passphrase,
      version: LumenflowManifest.encryptedVersion,
      archiveType: _typeToJson(manifest.type),
      iterations: iterations,
    );

    final ciphertext = encrypted.ciphertextWithTag;
    if (ciphertext.length > _maxTotalBytes) {
      throw const FormatException('Lumenflow archive is too large');
    }

    final payloadEntry = LumenflowManifestEntry(
      path: LumenflowManifest.encryptedPayloadPath,
      role: LumenflowManifest.encryptedPayloadRole,
      size: ciphertext.length,
      sha256: sha256.convert(ciphertext).toString(),
    );

    final outerManifest = LumenflowManifest(
      type: manifest.type,
      created: manifest.created,
      appVersion: manifest.appVersion,
      title: manifest.title,
      language: manifest.language,
      containsSecrets: manifest.containsSecrets,
      includesCharacter: manifest.includesCharacter,
      archiveVersion: LumenflowManifest.encryptedVersion,
      encryption: encrypted.metadata,
      files: [payloadEntry],
    );

    final manifestBytes = utf8.encode(jsonEncode(outerManifest.toJson()));
    final outerArchive = Archive()
      ..addFile(
        ArchiveFile(_manifestPath, manifestBytes.length, manifestBytes),
      )
      ..addFile(
        ArchiveFile.noCompress(
          LumenflowManifest.encryptedPayloadPath,
          ciphertext.length,
          ciphertext,
        ),
      );

    final encoded = ZipEncoder().encode(outerArchive);
    final uint8 = encoded is Uint8List ? encoded : Uint8List.fromList(encoded);
    return TransferableTypedData.fromList(<Uint8List>[uint8]);
  }

  /*
   * 在调用 ZipDecoder.decodeBytes 之前先检查中央目录，阻止符号链接预解压、
   * 负值 Zip64 尺寸绕过、超高条目数以及 LZMA 等大字典解压炸弹。
   */
  static void _preflightValidateZip(List<int> bytes) {
    final directory = ZipDirectory();
    try {
      directory.read(InputMemoryStream(bytes));
    } catch (_) {
      _throwNotArchive(bytes);
    }

    if (directory.fileHeaders.length > _maxArchiveEntries) {
      throw const FormatException('Too many entries in lumenflow archive');
    }

    var declaredTotal = 0;
    for (final header in directory.fileHeaders) {
      final entryMode = header.externalFileAttributes >> 16;
      if (header.versionMadeBy >> 8 == 3 && (entryMode & 0xf000) == 0xa000) {
        throw const FormatException('Symlink entries are not supported');
      }
      final zipFile = header.file;
      if (zipFile == null) continue;

      final method = zipFile.compressionMethod;
      if (method != CompressionType.none && method != CompressionType.deflate) {
        throw FormatException('Unsupported compression method: $method');
      }

      final size = zipFile.uncompressedSize;
      final limit = _entrySizeLimit(zipFile.filename);
      if (size < 0 || size > limit) {
        throw FormatException('Invalid archive entry size: ${zipFile.filename}');
      }
      declaredTotal += size;
      if (declaredTotal > _maxTotalBytes) {
        throw const FormatException('Lumenflow archive is too large');
      }
    }
  }

  static List<int> _decompressBounded(ArchiveFile file, int limit) {
    final raw = file.rawContent;
    if (raw == null) {
      return List<int>.from(file.content);
    }
    final output = _BoundedOutputStream(limit);
    try {
      raw.decompress(output);
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Invalid compressed file');
    }
    return output.getBytes();
  }

  static Never _throwNotArchive(List<int> bytes) {
    var legacy = false;
    if (bytes.isNotEmpty && bytes.length <= _maxManifestBytes) {
      var firstNonWs = 0;
      while (firstNonWs < bytes.length &&
          (bytes[firstNonWs] == 0x20 ||
              bytes[firstNonWs] == 0x09 ||
              bytes[firstNonWs] == 0x0A ||
              bytes[firstNonWs] == 0x0D)) {
        firstNonWs++;
      }
      if (firstNonWs < bytes.length && bytes[firstNonWs] == 0x7B /* '{' */) {
        try {
          final decoded = jsonDecode(utf8.decode(bytes, allowMalformed: true));
          legacy =
              decoded is Map && decoded['_format'] == LumenflowManifest.format;
        } catch (_) {
          // Not JSON: fall through to the generic format error.
        }
      }
    }
    throw FormatException(
      legacy
          ? 'Legacy lumenflow v1 is not supported'
          : 'Not a lumenflow v2 ZIP archive',
    );
  }

  static final RegExp _windowsReservedSegment = RegExp(
    r'^(?:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\..*)?$',
    caseSensitive: false,
  );

  static String _validatePath(String path) {
    if (path.isEmpty) {
      throw const FormatException('Empty path in lumenflow archive');
    }
    if (path.contains('\\')) {
      throw FormatException('Backslash in lumenflow path: $path');
    }
    if (path.startsWith('/') || path.contains(':')) {
      throw FormatException('Absolute path in lumenflow archive: $path');
    }
    final segments = path.split('/');
    for (final segment in segments) {
      if (segment.isEmpty || segment == '.' || segment == '..') {
        throw FormatException('Unsafe path in lumenflow archive: $path');
      }
      if (segment.codeUnits.any((c) => c < 0x20 || c == 0x7F) ||
          segment.endsWith('.') ||
          segment.endsWith(' ') ||
          _windowsReservedSegment.hasMatch(segment)) {
        throw FormatException('Unsafe file name in lumenflow archive: $path');
      }
    }
    return segments.join('/');
  }
}

class _BoundedOutputStream extends OutputStream {
  _BoundedOutputStream(this.limit)
    : _delegate = OutputMemoryStream(),
      super(byteOrder: ByteOrder.littleEndian);

  final int limit;
  final OutputMemoryStream _delegate;

  void _check(int additional) {
    if (additional < 0 || _delegate.length + additional > limit) {
      throw const FormatException('Lumenflow archive entry is too large');
    }
  }

  @override
  int get length => _delegate.length;

  @override
  void writeByte(int value) {
    _check(1);
    _delegate.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    _check(length ?? bytes.length);
    _delegate.writeBytes(bytes, length: length);
  }

  @override
  void writeRange(Uint8List bytes, int start, int end) {
    _check(end - start);
    _delegate.writeRange(bytes, start, end);
  }

  @override
  void writeStream(InputStream stream) {
    _check(stream.length);
    _delegate.writeStream(stream);
  }

  @override
  Uint8List subset(int start, [int? end]) => _delegate.subset(start, end);

  @override
  void reserve(int total) {
    if (total > limit) {
      throw const FormatException('Lumenflow archive entry is too large');
    }
    _delegate.reserve(total);
  }

  @override
  void clear() => _delegate.clear();

  @override
  void flush() => _delegate.flush();

  @override
  bool get isOpen => _delegate.isOpen;

  @override
  void open() => _delegate.open();

  @override
  void closeSync() => _delegate.closeSync();

  @override
  Future<void> close() => _delegate.close();

  @override
  Uint8List getBytes() => _delegate.getBytes();
}
