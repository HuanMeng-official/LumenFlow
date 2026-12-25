import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;
import 'package:xml/xml.dart';

import '../../models/character_growth.dart';
import '../../models/preset_import_result.dart';
import '../../models/world_info.dart';

/// 从旧版 XML 中剥离 `<worldview_background>` 后的结果。
class LegacyBackgroundExtraction {
  const LegacyBackgroundExtraction({
    required this.background,
    required this.xml,
  });

  final String background;
  final String xml;
}

/// 预设文件与角色卡内容校验、规范化、路径安全过滤与哈希计算工具。
abstract final class PresetValidationHelper {
  /// 角色卡文件大小上限（200 KB）。
  static const int maxPresetFileBytes = 200 * 1024;

  static final RegExp _safePresetIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,128}$');
  static final RegExp _studioStageSlug = RegExp(r'^[a-z][a-z0-9_]{0,31}$');
  static final RegExp _legacyBackgroundPattern = RegExp(
    r'\s*<worldview_background>([\s\S]*?)</worldview_background>',
  );

  static bool isSafePresetId(String id) => _safePresetIdPattern.hasMatch(id);

  static bool isSafeStageSlug(String id) => _studioStageSlug.hasMatch(id);

  /// 规范化相对路径，拒绝绝对路径、Windows 盘符和 `..` 路径穿越段。
  static String? sanitizeRelativePath(String raw) {
    final normalized = raw.replaceAll('\\', '/').trim();
    if (normalized.isEmpty) return null;
    if (path.posix.isAbsolute(normalized)) return null;
    if (RegExp(r'^[A-Za-z]:').hasMatch(normalized)) return null;
    final segments = normalized.split('/');
    if (segments.contains('..')) return null;
    return segments.where((segment) => segment.isNotEmpty).join('/');
  }

  /// 规范化角色卡正文：统一换行并去掉首尾空白。
  static String normalizePresetContent(String content) {
    return content.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
  }

  /// 校验 XML 角色卡文件，返回错误、警告、名称与内容哈希。
  static Future<PresetValidationResult> validateXmlFile(File file) async {
    Uint8List bytes;
    try {
      final length = await file.length();
      if (length == 0) {
        return const PresetValidationResult(
          errors: [PresetValidationError.emptyFile],
          warnings: [],
        );
      }
      if (length > maxPresetFileBytes) {
        return const PresetValidationResult(
          errors: [PresetValidationError.fileTooLarge],
          warnings: [],
        );
      }
      bytes = await file.readAsBytes();
    } catch (_) {
      return const PresetValidationResult(
        errors: [PresetValidationError.emptyFile],
        warnings: [],
      );
    }
    return validateXmlBytes(bytes);
  }

  /// 校验 XML 角色卡原始字节。
  static PresetValidationResult validateXmlBytes(Uint8List bytes) {
    final errors = <PresetValidationError>[];
    if (bytes.isEmpty) {
      return const PresetValidationResult(
        errors: [PresetValidationError.emptyFile],
        warnings: [],
      );
    }
    if (bytes.length > maxPresetFileBytes) {
      return const PresetValidationResult(
        errors: [PresetValidationError.fileTooLarge],
        warnings: [],
      );
    }

    String rawContent;
    try {
      rawContent = utf8.decode(bytes);
    } catch (_) {
      return const PresetValidationResult(
        errors: [PresetValidationError.invalidUtf8],
        warnings: [],
      );
    }

    if (rawContent.startsWith('\uFEFF')) {
      rawContent = rawContent.substring(1);
    }
    final normalized = normalizePresetContent(rawContent);
    final contentHash = sha256.convert(utf8.encode(normalized)).toString();

    XmlDocument document;
    try {
      document = XmlDocument.parse(normalized);
    } catch (_) {
      return PresetValidationResult(
        errors: const [PresetValidationError.invalidXml],
        warnings: const [],
        content: normalized,
        contentHash: contentHash,
      );
    }

    if (document.rootElement.name.local != 'system_instruction') {
      errors.add(PresetValidationError.invalidRoot);
    }

    String? extractedName;
    for (final element in document.findAllElements('role_name')) {
      final text = element.innerText.trim();
      if (text.isNotEmpty) {
        extractedName = text;
        break;
      }
    }

    final warnings = <PresetValidationWarning>[
      if (extractedName == null) PresetValidationWarning.missingRoleName,
    ];

    return PresetValidationResult(
      errors: errors,
      warnings: warnings,
      content: normalized,
      extractedName: extractedName,
      contentHash: contentHash,
    );
  }

  /// 校验纯文本预设（`.txt`）：不要求 XML 结构，只检查编码与大小。
  static Future<PresetValidationResult> validateTextFile(File file) async {
    List<int> bytes;
    try {
      final length = await file.length();
      if (length == 0) {
        return const PresetValidationResult(
          errors: [PresetValidationError.emptyFile],
          warnings: [],
        );
      }
      if (length > maxPresetFileBytes) {
        return const PresetValidationResult(
          errors: [PresetValidationError.fileTooLarge],
          warnings: [],
        );
      }
      bytes = await file.readAsBytes();
    } catch (_) {
      return const PresetValidationResult(
        errors: [PresetValidationError.emptyFile],
        warnings: [],
      );
    }
    if (bytes.isEmpty) {
      return const PresetValidationResult(
        errors: [PresetValidationError.emptyFile],
        warnings: [],
      );
    }
    if (bytes.length > maxPresetFileBytes) {
      return const PresetValidationResult(
        errors: [PresetValidationError.fileTooLarge],
        warnings: [],
      );
    }

    String rawContent;
    try {
      rawContent = utf8.decode(bytes);
    } catch (_) {
      return const PresetValidationResult(
        errors: [PresetValidationError.invalidUtf8],
        warnings: [],
      );
    }
    if (rawContent.startsWith('\uFEFF')) {
      rawContent = rawContent.substring(1);
    }
    final normalized = normalizePresetContent(rawContent);
    if (normalized.isEmpty) {
      return const PresetValidationResult(
        errors: [PresetValidationError.emptyFile],
        warnings: [],
      );
    }

    return PresetValidationResult(
      errors: const [],
      warnings: const [PresetValidationWarning.missingRoleName],
      content: normalized,
      contentHash: sha256.convert(utf8.encode(normalized)).toString(),
    );
  }

  /// 从旧版 XML 中提取内嵌 `<worldview_background>` 区块。
  static LegacyBackgroundExtraction? extractLegacyBackground(String xml) {
    final match = _legacyBackgroundPattern.firstMatch(xml);
    if (match == null) return null;
    return LegacyBackgroundExtraction(
      background: _normalizeLegacyBackground(match.group(1) ?? ''),
      xml: xml.replaceFirst(_legacyBackgroundPattern, ''),
    );
  }

  static String _normalizeLegacyBackground(String raw) {
    final lines = raw
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n');
    while (lines.isNotEmpty && lines.first.trim().isEmpty) {
      lines.removeAt(0);
    }
    while (lines.isNotEmpty && lines.last.trim().isEmpty) {
      lines.removeLast();
    }

    var commonIndent = 1 << 30;
    for (final line in lines) {
      if (line.trim().isEmpty) continue;
      final indent = line.length - line.trimLeft().length;
      if (indent < commonIndent) commonIndent = indent;
    }
    if (commonIndent == 1 << 30) commonIndent = 0;

    final dedented = lines.map((line) {
      final rightTrimmed = line.replaceFirst(RegExp(r'[ \t]+$'), '');
      if (rightTrimmed.isEmpty) return '';
      if (rightTrimmed.length <= commonIndent) {
        return rightTrimmed.trimLeft();
      }
      return rightTrimmed.substring(commonIndent);
    });
    return dedented.join('\n').trim();
  }

  /// 组合 XML、世界书与成长配置计算唯一内容哈希。
  static String combinedContentHash(
    String xml,
    WorldInfo? worldInfo, [
    CharacterGrowthConfig? growthConfig,
  ]) {
    if (worldInfo == null && growthConfig == null) {
      return sha256.convert(utf8.encode(xml)).toString();
    }
    final buffer = StringBuffer(xml);
    if (worldInfo != null) {
      buffer
        ..write('\n')
        ..write(jsonEncode(worldInfo.toJson()));
    }
    if (growthConfig != null) {
      buffer
        ..write('\n')
        ..write(jsonEncode(growthConfig.toJson()));
    }
    return sha256.convert(utf8.encode(buffer.toString())).toString();
  }

  static String? firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return null;
  }

  static String? optionalTrimmed(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
