import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

/// 技能导入失败时的语义化异常。
class SkillImportException extends FormatException {
  const SkillImportException(super.message, {this.code = SkillImportErrorCode.invalidFormat});

  final SkillImportErrorCode code;
}

enum SkillImportErrorCode {
  invalidFormat,
  missingSkillFile,
  ambiguousSkillFile,
  tooLarge,
  unsafePath,
  duplicateSkill,
}

/// 同名技能已存在异常（供 UI 弹窗询问是否覆盖更新）。
class SkillAlreadyExistsException extends SkillImportException {
  const SkillAlreadyExistsException({
    required this.existingId,
    required this.skillName,
  }) : super(
         'Skill "$skillName" already exists',
         code: SkillImportErrorCode.duplicateSkill,
       );

  final String existingId;
  final String skillName;
}

/// 解析后的待落盘技能包。
class ParsedSkillPackage {
  const ParsedSkillPackage({
    required this.id,
    required this.name,
    required this.description,
    required this.skillMarkdown,
    required this.resources,
    required this.metadata,
  });

  final String id;
  final String name;
  final String description;
  final String skillMarkdown;
  final Map<String, String> resources;
  final Map<String, String> metadata;
}

/// 解析单文件 SKILL.md 与标准 ZIP 技能包（兼容 Claude / Cursor / Antigravity 生态）。
///
/// 安全策略：
/// 1. 仅保留可读 UTF-8 文本文件，不执行任何脚本；
/// 2. ZIP 解包前先校验中央目录，阻断符号链接、路径穿越、非 DEFLATE/STORE 算法及解压炸弹。
class SkillParser {
  const SkillParser._();

  static const String skillFileName = 'SKILL.md';
  static const int maxImportBytes = 10 * 1024 * 1024;
  static const int maxSingleFileBytes = 1 * 1024 * 1024;
  static const int maxTotalExtractedBytes = 10 * 1024 * 1024;
  static const int maxArchiveEntries = 200;
  static const int maxNameLength = 80;
  static const int maxDescriptionLength = 1000;

  static final RegExp _validSlugPattern = RegExp(r'^[a-z0-9][a-z0-9_-]{0,63}$');
  static const Set<String> _ignoredFileNames = <String>{
    '.ds_store',
    'thumbs.db',
    'desktop.ini',
  };

  /// 根据文件字节与文件名自动识别单文件 .md 或 .zip 技能包并解析。
  static ParsedSkillPackage parseBytes(
    List<int> bytes, {
    required String fileName,
  }) {
    if (bytes.isEmpty) {
      throw const SkillImportException('Empty skill file');
    }
    if (bytes.length > maxImportBytes) {
      throw const SkillImportException(
        'Skill package is too large (limit 10 MB)',
        code: SkillImportErrorCode.tooLarge,
      );
    }

    final isZipMagic = bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B;
    final lowerName = fileName.toLowerCase();
    if (isZipMagic || lowerName.endsWith('.zip') || lowerName.endsWith('.skill')) {
      return parseZipBytes(bytes, fallbackName: _baseNameWithoutExt(fileName));
    }
    return parseMarkdownBytes(bytes, fallbackName: _baseNameWithoutExt(fileName));
  }

  /// 解析单个 SKILL.md（或其他 .md）文件。
  static ParsedSkillPackage parseMarkdownBytes(
    List<int> bytes, {
    String fallbackName = '',
  }) {
    if (bytes.isEmpty) {
      throw const SkillImportException('Empty SKILL.md file');
    }
    if (bytes.length > maxSingleFileBytes) {
      throw const SkillImportException(
        'SKILL.md is too large (limit 1 MB)',
        code: SkillImportErrorCode.tooLarge,
      );
    }
    final content = _decodeUtf8Text(bytes);
    if (content == null || content.trim().isEmpty) {
      throw const SkillImportException('SKILL.md must be valid UTF-8 text');
    }

    return _buildParsedPackage(
      skillMarkdown: content,
      fallbackName: fallbackName,
      resources: const {},
    );
  }

  /// 解析标准 ZIP 技能包（支持根目录直接含 SKILL.md 或外包单层文件夹 {dir}/SKILL.md）。
  static ParsedSkillPackage parseZipBytes(
    List<int> bytes, {
    String fallbackName = '',
  }) {
    if (bytes.length < 2 || bytes[0] != 0x50 || bytes[1] != 0x4B) {
      throw const SkillImportException('Not a valid ZIP skill package');
    }
    if (bytes.length > maxImportBytes) {
      throw const SkillImportException(
        'Skill package is too large (limit 10 MB)',
        code: SkillImportErrorCode.tooLarge,
      );
    }

    _preflightValidateZip(bytes);

    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const SkillImportException('Invalid ZIP skill package');
    }

    final rawFiles = <String, ArchiveFile>{};
    final seenLower = <String>{};
    var declaredTotal = 0;

    for (final file in archive.files) {
      if (!file.isFile) continue;
      if (file.isSymbolicLink) {
        throw const SkillImportException(
          'Symlink entries are not supported in skill packages',
          code: SkillImportErrorCode.unsafePath,
        );
      }

      final normalized = _normalizeAndValidateZipPath(file.name);
      if (_shouldIgnoreZipEntry(normalized)) continue;

      if (!seenLower.add(normalized.toLowerCase())) {
        throw SkillImportException(
          'Duplicate entry in skill package: $normalized',
          code: SkillImportErrorCode.unsafePath,
        );
      }

      if (file.size < 0 || file.size > maxSingleFileBytes) {
        throw SkillImportException(
          'File too large in skill package: $normalized',
          code: SkillImportErrorCode.tooLarge,
        );
      }
      declaredTotal += file.size;
      if (declaredTotal > maxTotalExtractedBytes) {
        throw const SkillImportException(
          'Skill package uncompressed size exceeds 10 MB',
          code: SkillImportErrorCode.tooLarge,
        );
      }

      rawFiles[normalized] = file;
    }

    if (rawFiles.isEmpty) {
      throw const SkillImportException(
        'Skill package contains no files',
        code: SkillImportErrorCode.missingSkillFile,
      );
    }

    // 定位 SKILL.md，兼容根目录直接存放与单层包裹目录（例如 my-skill/SKILL.md）。
    final strippedFiles = _stripCommonRootAndLocateSkill(rawFiles);
    String? skillEntryKey;
    for (final key in strippedFiles.keys) {
      if (key == skillFileName) {
        skillEntryKey = key;
        break;
      }
      if (key.toLowerCase() == skillFileName.toLowerCase()) {
        skillEntryKey ??= key;
      }
    }

    if (skillEntryKey == null) {
      throw const SkillImportException(
        'SKILL.md not found at the root of the skill package',
        code: SkillImportErrorCode.missingSkillFile,
      );
    }

    var totalExtracted = 0;
    final skillFile = strippedFiles[skillEntryKey]!;
    final skillBytes = _decompressBounded(skillFile, maxSingleFileBytes);
    totalExtracted += skillBytes.length;
    final skillMarkdown = _decodeUtf8Text(skillBytes);
    if (skillMarkdown == null || skillMarkdown.trim().isEmpty) {
      throw const SkillImportException('SKILL.md must be valid UTF-8 text');
    }

    final resources = <String, String>{};
    final sortedKeys = strippedFiles.keys.toList()..sort();
    for (final relPath in sortedKeys) {
      if (relPath == skillEntryKey) continue;
      final remaining = maxTotalExtractedBytes - totalExtracted;
      if (remaining <= 0) {
        throw const SkillImportException(
          'Skill package uncompressed size exceeds 10 MB',
          code: SkillImportErrorCode.tooLarge,
        );
      }
      final limit =
          remaining < maxSingleFileBytes ? remaining : maxSingleFileBytes;
      final contentBytes = _decompressBounded(strippedFiles[relPath]!, limit);
      totalExtracted += contentBytes.length;

      // 仅收集合法 UTF-8 纯文本资源（忽略图片、音频、二进制文件等），确保安全只读。
      final decoded = _decodeUtf8Text(contentBytes);
      if (decoded != null) {
        resources[relPath] = decoded;
      }
    }

    final inferredFallback = _inferPackageFallbackName(rawFiles, fallbackName);
    return _buildParsedPackage(
      skillMarkdown: skillMarkdown,
      fallbackName: inferredFallback,
      resources: resources,
    );
  }

  /// 解析已有 SKILL.md 内容并生成规范元数据（用于缺失 index.json 时的重建）。
  static ParsedSkillPackage parseExistingMarkdown({
    required String id,
    required String skillMarkdown,
    Map<String, String> resources = const {},
  }) {
    final parsed = _buildParsedPackage(
      skillMarkdown: skillMarkdown,
      fallbackName: id,
      resources: resources,
    );
    return ParsedSkillPackage(
      id: isValidSkillId(id) ? id : parsed.id,
      name: parsed.name,
      description: parsed.description,
      skillMarkdown: parsed.skillMarkdown,
      resources: parsed.resources,
      metadata: parsed.metadata,
    );
  }

  static bool isValidSkillId(String id) =>
      _validSlugPattern.hasMatch(id) && !_windowsReservedSegment.hasMatch(id);

  /// 将任意技能名称转换为跨平台安全目录名。
  static String buildSkillId(String name) {
    final lower = name.trim().toLowerCase();
    final sanitized = lower
        .replaceAll(RegExp(r'[^a-z0-9_-]+'), '-')
        .replaceAll(RegExp(r'-{2,}'), '-')
        .replaceAll(RegExp(r'^[-_]+|[-_]+$'), '');
    if (sanitized.isNotEmpty) {
      final truncated =
          sanitized.length > 48 ? sanitized.substring(0, 48) : sanitized;
      final cleaned = truncated.replaceAll(RegExp(r'[-_]+$'), '');
      if (cleaned.isNotEmpty && isValidSkillId(cleaned)) {
        return cleaned;
      }
    }
    final hash = sha256.convert(utf8.encode(name.trim())).toString();
    return 'skill_${hash.substring(0, 12)}';
  }

  static ParsedSkillPackage _buildParsedPackage({
    required String skillMarkdown,
    required String fallbackName,
    required Map<String, String> resources,
  }) {
    final normalizedText =
        skillMarkdown.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final extracted = _parseFrontmatter(normalizedText);

    var name = _sanitizeSingleLine(extracted.fields['name'] ?? '');
    if (name.isEmpty) {
      name = _sanitizeSingleLine(_extractFirstHeading(extracted.body) ?? '');
    }
    if (name.isEmpty) {
      name = _sanitizeSingleLine(fallbackName);
    }
    if (name.isEmpty) {
      throw const SkillImportException(
        'Skill name is missing in SKILL.md frontmatter',
      );
    }
    if (name.length > maxNameLength) {
      name = name.substring(0, maxNameLength).trim();
    }

    var description = _sanitizeDescription(extracted.fields['description'] ?? '');
    if (description.isEmpty) {
      description = _sanitizeDescription(
        _extractFirstParagraph(extracted.body) ?? '',
      );
    }
    if (description.isEmpty) {
      description = name;
    }
    if (description.length > maxDescriptionLength) {
      description = '${description.substring(0, maxDescriptionLength - 1).trimRight()}…';
    }

    final metadata = <String, String>{};
    for (final key in const ['version', 'author', 'license']) {
      final value = _sanitizeSingleLine(extracted.fields[key] ?? '');
      if (value.isNotEmpty) {
        metadata[key] = value;
      }
    }

    return ParsedSkillPackage(
      id: buildSkillId(name),
      name: name,
      description: description,
      skillMarkdown: normalizedText,
      resources: Map<String, String>.unmodifiable(resources),
      metadata: Map<String, String>.unmodifiable(metadata),
    );
  }

  // 轻量解析 YAML Frontmatter（支持单行标量、引号字符串与 | / > 多行块）。
  static ({Map<String, String> fields, String body}) _parseFrontmatter(
    String text,
  ) {
    final trimmedStart = text.startsWith('\uFEFF') ? text.substring(1) : text;
    final lines = trimmedStart.split('\n');
    if (lines.isEmpty || lines.first.trim() != '---') {
      return (fields: const {}, body: trimmedStart);
    }
    var endIndex = -1;
    for (var i = 1; i < lines.length; i++) {
      final trimmed = lines[i].trim();
      if (trimmed == '---' || trimmed == '...') {
        endIndex = i;
        break;
      }
    }
    if (endIndex < 0) {
      return (fields: const {}, body: trimmedStart);
    }

    final fields = <String, String>{};
    final fmLines = lines.sublist(1, endIndex);
    var i = 0;
    while (i < fmLines.length) {
      final line = fmLines[i];
      if (line.trim().isEmpty || line.trimLeft().startsWith('#')) {
        i++;
        continue;
      }
      // 仅解析顶层字段（无前导缩进），忽略嵌套映射（如 metadata: 下的缩进项可按需提取）。
      if (line.startsWith(' ') || line.startsWith('\t')) {
        i++;
        continue;
      }
      final colonIdx = line.indexOf(':');
      if (colonIdx <= 0) {
        i++;
        continue;
      }
      final key = line.substring(0, colonIdx).trim().toLowerCase();
      var rawValue = line.substring(colonIdx + 1).trim();

      if (rawValue == '|' ||
          rawValue == '|-' ||
          rawValue == '|+' ||
          rawValue == '>' ||
          rawValue == '>-' ||
          rawValue == '>+') {
        final folded = rawValue.startsWith('>');
        final blockLines = <String>[];
        var indent = -1;
        i++;
        while (i < fmLines.length) {
          final next = fmLines[i];
          if (next.trim().isEmpty) {
            blockLines.add('');
            i++;
            continue;
          }
          final leadingSpaces = next.length - next.trimLeft().length;
          if (leadingSpaces == 0) {
            break;
          }
          if (indent < 0 || leadingSpaces < indent) {
            indent = leadingSpaces;
          }
          blockLines.add(
            next.length >= indent ? next.substring(indent) : next.trimLeft(),
          );
          i++;
        }
        final joined = folded
            ? blockLines
                .map((l) => l.trim())
                .where((l) => l.isNotEmpty)
                .join(' ')
            : blockLines.join('\n').trim();
        if (key.isNotEmpty && joined.isNotEmpty) {
          fields[key] = joined;
        }
        continue;
      }

      if (rawValue.isEmpty) {
        // 可能是 metadata: 嵌套块，向下扫描两层提取常见 author/version。
        i++;
        if (key == 'metadata') {
          while (i < fmLines.length) {
            final nested = fmLines[i];
            if (nested.trim().isEmpty) {
              i++;
              continue;
            }
            if (!nested.startsWith(' ') && !nested.startsWith('\t')) {
              break;
            }
            final trimmedNested = nested.trim();
            final nestedColon = trimmedNested.indexOf(':');
            if (nestedColon > 0) {
              final nk = trimmedNested.substring(0, nestedColon).trim().toLowerCase();
              final nv = _unquoteYamlScalar(
                trimmedNested.substring(nestedColon + 1).trim(),
              );
              if (nv.isNotEmpty) {
                fields.putIfAbsent(nk, () => nv);
              }
            }
            i++;
          }
        }
        continue;
      }

      fields[key] = _unquoteYamlScalar(rawValue);
      i++;
    }

    final body = lines.sublist(endIndex + 1).join('\n');
    return (fields: fields, body: body);
  }

  static String _unquoteYamlScalar(String value) {
    if (value.length >= 2) {
      if ((value.startsWith('"') && value.endsWith('"')) ||
          (value.startsWith("'") && value.endsWith("'"))) {
        final inner = value.substring(1, value.length - 1);
        if (value.startsWith('"')) {
          return inner.replaceAllMapped(
            RegExp(r'\\(["\\nt])'),
            (match) => switch (match.group(1)) {
              '"' => '"',
              r'\' => r'\',
              'n' => '\n',
              't' => '\t',
              _ => match.group(0)!,
            },
          );
        }
        return inner.replaceAll("''", "'");
      }
    }
    return value;
  }

  static String? _extractFirstHeading(String body) {
    for (final line in body.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('#')) {
        final heading = trimmed.replaceFirst(RegExp(r'^#+\s*'), '').trim();
        if (heading.isNotEmpty) return heading;
      }
    }
    return null;
  }

  static String? _extractFirstParagraph(String body) {
    final buffer = <String>[];
    for (final line in body.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        if (buffer.isNotEmpty) break;
        continue;
      }
      if (trimmed.startsWith('#') || trimmed.startsWith('```')) {
        if (buffer.isNotEmpty) break;
        continue;
      }
      buffer.add(trimmed);
      if (buffer.join(' ').length >= 240) break;
    }
    return buffer.isEmpty ? null : buffer.join(' ');
  }

  static String _sanitizeSingleLine(String input) {
    return input
        .replaceAll(RegExp(r'[\r\n\t]+'), ' ')
        .replaceAll(RegExp(r' {2,}'), ' ')
        .trim();
  }

  static String _sanitizeDescription(String input) {
    return input
        .replaceAll(RegExp(r'[\r\n\t]+'), ' ')
        .replaceAll(RegExp(r' {2,}'), ' ')
        .trim();
  }

  static String _baseNameWithoutExt(String fileName) {
    final base = p.basename(fileName).trim();
    if (base.isEmpty) return '';
    final lower = base.toLowerCase();
    if (lower == 'skill.md') return '';
    final dot = base.lastIndexOf('.');
    return dot > 0 ? base.substring(0, dot) : base;
  }

  static String _inferPackageFallbackName(
    Map<String, ArchiveFile> rawFiles,
    String fallbackName,
  ) {
    final topDirs = rawFiles.keys
        .map((path) => path.split('/').first)
        .where((segment) => segment.isNotEmpty)
        .toSet();
    if (topDirs.length == 1 && rawFiles.keys.every((k) => k.contains('/'))) {
      return topDirs.single;
    }
    return fallbackName;
  }

  static Map<String, ArchiveFile> _stripCommonRootAndLocateSkill(
    Map<String, ArchiveFile> rawFiles,
  ) {
    // 1. 根目录直接包含 SKILL.md
    final hasRootSkill = rawFiles.keys.any(
      (k) => !k.contains('/') && k.toLowerCase() == skillFileName.toLowerCase(),
    );
    if (hasRootSkill) {
      return rawFiles;
    }

    // 2. 所有文件都在唯一顶层目录下（例如 my-skill/SKILL.md）
    final skillDirs = <String>{};
    for (final key in rawFiles.keys) {
      final segments = key.split('/');
      if (segments.length == 2 &&
          segments[1].toLowerCase() == skillFileName.toLowerCase()) {
        skillDirs.add(segments[0]);
      }
    }
    if (skillDirs.length > 1) {
      throw const SkillImportException(
        'Multiple SKILL.md folders found in ZIP; please package one skill per ZIP',
        code: SkillImportErrorCode.ambiguousSkillFile,
      );
    }
    if (skillDirs.length == 1) {
      final prefix = '${skillDirs.single}/';
      final stripped = <String, ArchiveFile>{};
      for (final entry in rawFiles.entries) {
        if (!entry.key.startsWith(prefix)) continue;
        final relative = entry.key.substring(prefix.length);
        if (relative.isEmpty) continue;
        stripped[relative] = entry.value;
      }
      return stripped;
    }

    throw const SkillImportException(
      'SKILL.md not found in skill package',
      code: SkillImportErrorCode.missingSkillFile,
    );
  }

  static bool _shouldIgnoreZipEntry(String normalizedPath) {
    final segments = normalizedPath.split('/');
    for (final segment in segments) {
      if (segment == '__MACOSX') return true;
      if (_ignoredFileNames.contains(segment.toLowerCase())) return true;
      if (segment.startsWith('._')) return true;
    }
    return false;
  }

  static final RegExp _windowsReservedSegment = RegExp(
    r'^(?:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\..*)?$',
    caseSensitive: false,
  );

  static String _normalizeAndValidateZipPath(String rawPath) {
    final path = rawPath.replaceAll('\\', '/');
    if (path.isEmpty) {
      throw const SkillImportException(
        'Empty path in skill package',
        code: SkillImportErrorCode.unsafePath,
      );
    }
    if (path.startsWith('/') || path.contains(':')) {
      throw SkillImportException(
        'Absolute path in skill package: $rawPath',
        code: SkillImportErrorCode.unsafePath,
      );
    }
    final segments = path.split('/');
    for (final segment in segments) {
      if (segment.isEmpty || segment == '.' || segment == '..') {
        throw SkillImportException(
          'Unsafe path in skill package: $rawPath',
          code: SkillImportErrorCode.unsafePath,
        );
      }
      // 拦截控制字符、尾部点/空格（Windows 归一化碰撞如 SKILL.md.）及 Windows 保留设备名。
      if (segment.codeUnits.any((c) => c < 0x20 || c == 0x7F) ||
          segment.endsWith('.') ||
          segment.endsWith(' ') ||
          _windowsReservedSegment.hasMatch(segment)) {
        throw SkillImportException(
          'Unsafe file name in skill package: $rawPath',
          code: SkillImportErrorCode.unsafePath,
        );
      }
    }
    return segments.join('/');
  }

  static void _preflightValidateZip(List<int> bytes) {
    final directory = ZipDirectory();
    try {
      directory.read(InputMemoryStream(bytes));
    } catch (_) {
      throw const SkillImportException('Invalid ZIP skill package');
    }

    if (directory.fileHeaders.length > maxArchiveEntries) {
      throw const SkillImportException(
        'Too many entries in skill package (limit 200)',
        code: SkillImportErrorCode.tooLarge,
      );
    }

    var declaredTotal = 0;
    for (final header in directory.fileHeaders) {
      final entryMode = header.externalFileAttributes >> 16;
      if (header.versionMadeBy >> 8 == 3 && (entryMode & 0xf000) == 0xa000) {
        throw const SkillImportException(
          'Symlink entries are not supported in skill packages',
          code: SkillImportErrorCode.unsafePath,
        );
      }
      final zipFile = header.file;
      if (zipFile == null) continue;

      final method = zipFile.compressionMethod;
      if (method != CompressionType.none && method != CompressionType.deflate) {
        throw SkillImportException(
          'Unsupported compression method in skill package: $method',
        );
      }

      final size = zipFile.uncompressedSize;
      if (size < 0 || size > maxSingleFileBytes) {
        throw SkillImportException(
          'File too large in skill package: ${zipFile.filename}',
          code: SkillImportErrorCode.tooLarge,
        );
      }
      declaredTotal += size;
      if (declaredTotal > maxTotalExtractedBytes) {
        throw const SkillImportException(
          'Skill package uncompressed size exceeds 10 MB',
          code: SkillImportErrorCode.tooLarge,
        );
      }
    }
  }

  static List<int> _decompressBounded(ArchiveFile file, int limit) {
    final raw = file.rawContent;
    if (raw == null) {
      final data = List<int>.from(file.content);
      if (data.length > limit) {
        throw const SkillImportException(
          'Skill file exceeds size limit',
          code: SkillImportErrorCode.tooLarge,
        );
      }
      return data;
    }
    final output = _BoundedOutputStream(limit);
    try {
      raw.decompress(output);
    } on SkillImportException {
      rethrow;
    } catch (_) {
      throw const SkillImportException('Corrupt compressed entry in skill package');
    }
    return output.getBytes();
  }

  static String? _decodeUtf8Text(List<int> bytes) {
    for (final b in bytes) {
      if (b == 0) return null;
    }
    try {
      return utf8.decode(bytes, allowMalformed: false);
    } catch (_) {
      return null;
    }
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
      throw const SkillImportException(
        'Skill file exceeds size limit',
        code: SkillImportErrorCode.tooLarge,
      );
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
      throw const SkillImportException(
        'Skill file exceeds size limit',
        code: SkillImportErrorCode.tooLarge,
      );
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
