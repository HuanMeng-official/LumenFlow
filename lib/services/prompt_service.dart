import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/painting.dart' show FileImage;
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:xml/xml.dart';

import '../models/character_growth.dart';
import '../models/preset_import_result.dart';
import '../models/preset_load_result.dart';
import '../models/prompt_preset.dart';
import '../models/world_info.dart';
import 'avatar_service.dart';
import 'lumenflow_archive.dart';
import 'settings_service.dart';
import 'version_service.dart';
import 'world_info_service.dart';
import '../utils/path_utils.dart';
import '../utils/preset_illustration.dart';

/// 角色卡 .lumenflow 导入前的只读预览信息。
class CharacterCardArchivePreview {
  const CharacterCardArchivePreview({
    required this.validation,
    required this.name,
    required this.description,
    required this.author,
    required this.version,
    required this.icon,
    required this.language,
    required this.tags,
    required this.hasWorldInfo,
    this.hasGrowth = false,
    required this.hasAvatar,
    this.hasIllustration = false,
    this.worldInfoInvalid = false,
    this.growthInvalid = false,
    this.avatarInvalid = false,
    this.illustrationInvalid = false,
    this.stageImagesInvalid = false,
  });

  final PresetValidationResult validation;
  final String name;
  final String description;
  final String author;
  final String version;
  final String icon;
  final String? language;
  final List<String> tags;
  final bool hasWorldInfo;
  final bool hasGrowth;
  final bool hasAvatar;
  final bool hasIllustration;

  /// 归档里有世界书，但无法解析；导入时会被跳过。
  final bool worldInfoInvalid;

  /// 归档里有成长配置，但无法解析；导入时会被跳过。
  final bool growthInvalid;

  /// 归档里有头像，但无法解码或归一化；导入时会被跳过。
  final bool avatarInvalid;

  /// 归档里有立绘，但无法解码或归一化；导入时会被跳过。
  final bool illustrationInvalid;

  /// 归档里有阶段差分图无法解码或归一化；损坏的图片会被跳过。
  final bool stageImagesInvalid;
}

/// 预设提示词服务，负责加载和管理预设提示词
class PromptService {
  static final RegExp _safePresetIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,128}$');

  static bool _isSafePresetId(String id) => _safePresetIdPattern.hasMatch(id);

  PromptService({
    SettingsService? settingsService,
    AssetBundle? assetBundle,
    Future<Directory> Function()? appDataDirectoryProvider,
    Future<String?> Function(File)? backupUserPresets,
  }) : _settingsService = settingsService ?? SettingsService(),
       _assetBundle = assetBundle ?? rootBundle,
       _appDataDirectoryProvider =
           appDataDirectoryProvider ?? PathUtils.getAppDataDirectory,
       _backupOverride = backupUserPresets;

  final SettingsService _settingsService;
  final AssetBundle _assetBundle;
  final Future<Directory> Function() _appDataDirectoryProvider;
  final Future<String?> Function(File)? _backupOverride;

  // 当前语言对应的预设文件路径
  String _getPresetsPath(String locale) {
    return 'assets/prompt/presets-$locale.json';
  }

  /// 内置预设的语言回退链。
  ///
  /// 文言没有独立的内置角色卡，回退到简体中文；其他语言先回退到英文，
  /// 再回退到中文，保证任何受支持的语言都至少能看到内置角色。
  static List<String> localeFallbackChain(String locale) {
    final normalized = locale.trim().toLowerCase();
    final primary = normalized.isEmpty ? 'en' : normalized;
    final chain = primary == 'lzh'
        ? <String>['lzh', 'zh', 'en']
        : <String>[primary, 'en', 'zh'];
    return LinkedHashSet<String>.from(chain).toList(growable: false);
  }

  // 加载文件内容（支持XML、TXT等文本文件）
  Future<String> _loadFileContent(String filePath) async {
    try {
      final fullPath = 'assets/prompt/$filePath';

      // 方法1: 使用rootBundle
      final content = await _assetBundle.loadString(fullPath);
      return content;
    } catch (_) {
      // 方法2: 尝试直接文件读取作为备用
      try {
        final directPath = '${Directory.current.path}/$filePath';
        final file = File(directPath);
        if (await file.exists()) {
          return await file.readAsString();
        }
      } catch (_) {
        // Direct file access is a best-effort fallback.
      }

      return '';
    }
  }

  /*
   * 把角色卡路径中的语言段替换为目标语言。
   *
   * 例如 characters/zh/NingXi.xml -> characters/en/NingXi.xml。
   */
  String _cardPathForLocale(String cardPath, String locale) {
    final normalized = cardPath.replaceAll('\\', '/');
    final segments = normalized.split('/');
    final charactersIndex = segments.indexOf('characters');
    if (charactersIndex >= 0 && charactersIndex + 2 < segments.length) {
      segments[charactersIndex + 1] = locale;
      return segments.join('/');
    }
    return normalized;
  }

  /// 加载预置角色卡关联的成长配置；缺失或损坏时返回 null。
  Future<CharacterGrowthConfig?> loadGrowthConfigForPreset(
    PromptPreset preset,
  ) async {
    return (await _loadGrowthConfig(preset)).config;
  }

  Future<_GrowthLoadResult> _loadGrowthConfig(
    PromptPreset preset, {
    String? locale,
  }) async {
    final rawPath = preset.growthFile?.trim();
    if (rawPath == null || rawPath.isEmpty) {
      return const _GrowthLoadResult(config: null, error: null);
    }

    final String? content;
    if (preset.isUserPreset) {
      content = await _loadUserWorldInfoText(rawPath);
    } else {
      final effectiveLocale = locale ?? await _settingsService.getLocale();
      content = await _loadBuiltInWorldInfoText(rawPath, effectiveLocale);
    }

    if (content == null || content.trim().isEmpty) {
      return _GrowthLoadResult(config: null, error: rawPath);
    }

    try {
      final decoded = jsonDecode(content);
      if (decoded is! Map) {
        throw const FormatException('Growth config must be a JSON object');
      }
      return _GrowthLoadResult(
        config: CharacterGrowthConfig.fromJson(decoded.cast<String, dynamic>()),
        error: null,
      );
    } catch (error) {
      return _GrowthLoadResult(config: null, error: '$rawPath: $error');
    }
  }

  Future<({Map<String, String> avatars, Map<String, String> illustrations})>
  _resolveUserStageImages(
    PromptPreset preset,
    CharacterGrowthConfig? growthConfig,
  ) async {
    if (!preset.isUserPreset || growthConfig == null) {
      return (avatars: const <String, String>{}, illustrations: const <String, String>{});
    }
    final avatars = <String, String>{};
    final illustrations = <String, String>{};

    Future<String?> resolveRelative(String? raw, String fallbackRel) async {
      final candidates = <String>[
        if (raw != null && raw.trim().isNotEmpty) ...[
          raw.trim(),
          '${preset.id}/${raw.trim()}',
        ],
        '${preset.id}/$fallbackRel',
      ];
      for (final candidate in candidates) {
        final resolved = await _resolveUserImagePath(candidate);
        if (resolved != null) return resolved;
      }
      return null;
    }

    for (final stage in growthConfig.stages) {
      final avatarPath = await resolveRelative(
        stage.avatarFile,
        'stages/${stage.id}/avatar.png',
      );
      if (avatarPath != null) avatars[stage.id] = avatarPath;

      final illustrationPath = await resolveRelative(
        stage.illustrationFile,
        'stages/${stage.id}/illustration.png',
      );
      if (illustrationPath != null) illustrations[stage.id] = illustrationPath;
    }

    return (avatars: avatars, illustrations: illustrations);
  }

  /// 加载预置角色卡关联的世界书；缺失或损坏时返回 null。
  Future<WorldInfo?> loadWorldInfoForPreset(PromptPreset preset) async {
    return (await _loadWorldInfo(preset)).info;
  }

  Future<_WorldInfoLoadResult> _loadWorldInfo(
    PromptPreset preset, {
    String? locale,
  }) async {
    final rawPath = preset.worldInfoFile?.trim();
    if (rawPath == null || rawPath.isEmpty) {
      return const _WorldInfoLoadResult(info: null, error: null);
    }

    final String? content;
    if (preset.isUserPreset) {
      content = await _loadUserWorldInfoText(rawPath);
    } else {
      final effectiveLocale = locale ?? await _settingsService.getLocale();
      content = await _loadBuiltInWorldInfoText(rawPath, effectiveLocale);
    }

    if (content == null || content.trim().isEmpty) {
      return _WorldInfoLoadResult(info: null, error: rawPath);
    }

    try {
      final decoded = jsonDecode(content);
      if (decoded is! Map) {
        throw const FormatException('World info must be a JSON object');
      }
      return _WorldInfoLoadResult(
        info: WorldInfoService.parse(decoded.cast<String, dynamic>()),
        error: null,
      );
    } catch (error) {
      return _WorldInfoLoadResult(info: null, error: '$rawPath: $error');
    }
  }

  Future<String?> _loadBuiltInWorldInfoText(
    String rawPath,
    String locale,
  ) async {
    final candidates = <String>[rawPath];
    for (final fallbackLocale in localeFallbackChain(locale)) {
      final localized = _cardPathForLocale(rawPath, fallbackLocale);
      if (!candidates.contains(localized)) {
        candidates.add(localized);
      }
    }

    for (final candidate in candidates) {
      final safePath = _sanitizePromptFile(candidate);
      if (safePath == null) continue;
      final content = await _loadFileContent(safePath);
      if (content.trim().isNotEmpty) {
        return content;
      }
    }
    return null;
  }

  Future<String?> _loadUserWorldInfoText(String rawPath) async {
    final safePath = _sanitizePromptFile(rawPath);
    if (safePath == null) return null;
    try {
      final userPresetsDir = await _getUserPresetsDirectory();
      final fullPath = path.join(userPresetsDir.path, safePath);
      if (!await PathUtils.isPathWithinDirectory(
        fullPath,
        userPresetsDir.path,
      )) {
        return null;
      }
      final file = File(fullPath);
      if (!await file.exists()) return null;
      return await file.readAsString();
    } catch (_) {
      return null;
    }
  }

  Future<String?> _storePresetImage({
    required String id,
    required Uint8List bytes,
    required Directory userPresetsDir,
    required String kind,
    required int maxDimension,
    required int maxBytes,
    bool useCharacterDirectory = false,
  }) async {
    try {
      if (!_isSafePresetId(id)) {
        return null;
      }
      final normalized = await AvatarService.normalizePng(
        bytes,
        maxDimension: maxDimension,
        maxBytes: maxBytes,
      );
      if (useCharacterDirectory) {
        final presetDir = Directory(path.join(userPresetsDir.path, id));
        if (!await PathUtils.isPathWithinDirectory(
          presetDir.path,
          userPresetsDir.path,
        )) {
          return null;
        }
        await presetDir.create(recursive: true);
        final file = File(path.join(presetDir.path, '$kind.png'));
        if (!await PathUtils.isPathWithinDirectory(
          file.path,
          userPresetsDir.path,
        )) {
          return null;
        }
        await file.writeAsBytes(normalized, flush: true);
        return '$id/$kind.png';
      }
      final fileName = '$id.$kind.png';
      final file = File(path.join(userPresetsDir.path, fileName));
      if (!await PathUtils.isPathWithinDirectory(
        file.path,
        userPresetsDir.path,
      )) {
        return null;
      }
      await file.writeAsBytes(normalized, flush: true);
      return fileName;
    } catch (_) {
      // 损坏的图片不应阻止角色卡导入。
      return null;
    }
  }

  Future<String?> _storePresetAvatar({
    required String id,
    required Uint8List bytes,
    required Directory userPresetsDir,
    bool useCharacterDirectory = false,
  }) {
    return _storePresetImage(
      id: id,
      bytes: bytes,
      userPresetsDir: userPresetsDir,
      kind: 'avatar',
      maxDimension: 1024,
      maxBytes: 2 * 1024 * 1024,
      useCharacterDirectory: useCharacterDirectory,
    );
  }

  Future<String?> _storePresetIllustration({
    required String id,
    required Uint8List bytes,
    required Directory userPresetsDir,
    bool useCharacterDirectory = false,
  }) {
    return _storePresetImage(
      id: id,
      bytes: bytes,
      userPresetsDir: userPresetsDir,
      kind: 'illustration',
      maxDimension: AvatarService.illustrationMaxDimension,
      maxBytes: AvatarService.illustrationMaxBytes,
      useCharacterDirectory: useCharacterDirectory,
    );
  }

  Future<String?> _resolveUserImagePath(String? rawPath) async {
    if (rawPath == null || rawPath.trim().isEmpty) return null;
    final safePath = _sanitizePromptFile(rawPath);
    if (safePath == null) return null;
    try {
      final userPresetsDir = await _getUserPresetsDirectory();
      final fullPath = path.join(userPresetsDir.path, safePath);
      if (!await PathUtils.isPathWithinDirectory(
        fullPath,
        userPresetsDir.path,
      )) {
        return null;
      }
      final file = File(fullPath);
      return await file.exists() ? fullPath : null;
    } catch (_) {
      return null;
    }
  }

  static final RegExp _legacyBackgroundPattern = RegExp(
    r'\s*<worldview_background>([\s\S]*?)</worldview_background>',
  );

  Future<_ParsedCharacterArchive> _parseCharacterCardArchive(
    Uint8List bytes, {
    String? fallbackName,
  }) async {
    final archive = await LumenflowArchive.readAsync(bytes);
    if (archive.manifest.type != LumenflowArchiveType.characterCard) {
      throw const FormatException('Not a character card archive');
    }

    final xmlBytes = archive.files['character/character.xml'];
    if (xmlBytes == null) {
      throw const FormatException('Missing character/character.xml');
    }

    var validation = _validatePresetBytes(Uint8List.fromList(xmlBytes));
    final meta = _parseCharacterMeta(archive.files['character/meta.json']);

    _LegacyBackground? legacy;
    if (validation.isValid) {
      legacy = _extractLegacyBackground(validation.content);
      if (legacy != null) {
        validation = PresetValidationResult(
          errors: validation.errors,
          warnings: validation.warnings,
          content: legacy.xml,
          extractedName: validation.extractedName,
          contentHash: sha256.convert(utf8.encode(legacy.xml)).toString(),
        );
      }
    }

    WorldInfo? worldInfo;
    var worldInfoInvalid = false;
    final worldInfoBytes = archive.files['character/world_info.json'];
    if (worldInfoBytes != null) {
      try {
        final decoded = jsonDecode(utf8.decode(worldInfoBytes));
        if (decoded is! Map) {
          throw const FormatException('Invalid character world info');
        }
        worldInfo = WorldInfoService.parse(decoded.cast<String, dynamic>());
      } catch (error) {
        debugPrint('Ignoring invalid character world info: $error');
        worldInfoInvalid = true;
        worldInfo = null;
      }
    }
    if (worldInfo == null && legacy != null) {
      worldInfo = WorldInfo(
        name:
            _firstNonEmpty([
              fallbackName,
              meta.name,
              validation.extractedName,
            ]) ??
            'Character',
        description: '',
        background: legacy.background,
        scanDepth: 4,
        budgetTokens: 1000,
        entries: const [],
      );
      worldInfoInvalid = false;
    }

    CharacterGrowthConfig? growthConfig;
    var growthInvalid = false;
    final growthBytes = archive.files['character/growth.json'];
    if (growthBytes != null) {
      try {
        final decoded = jsonDecode(utf8.decode(growthBytes));
        if (decoded is! Map) {
          throw const FormatException('Invalid character growth config');
        }
        growthConfig = CharacterGrowthConfig.fromJson(
          decoded.cast<String, dynamic>(),
        );
      } catch (error) {
        debugPrint('Ignoring invalid character growth config: $error');
        growthInvalid = true;
        growthConfig = null;
      }
    }

    final combinedHash = _combinedContentHash(
      validation.content,
      worldInfo,
      growthConfig,
    );
    validation = PresetValidationResult(
      errors: validation.errors,
      warnings: validation.warnings,
      content: validation.content,
      extractedName: validation.extractedName,
      contentHash: combinedHash,
    );

    Uint8List? avatarBytes;
    var avatarInvalid = false;
    final avatar = archive.files['character/avatar.png'];
    if (avatar != null) {
      try {
        avatarBytes = await AvatarService.normalizePng(
          Uint8List.fromList(avatar),
        );
      } catch (error) {
        debugPrint('Ignoring invalid character avatar: $error');
        avatarInvalid = true;
      }
    }

    Uint8List? illustrationBytes;
    var illustrationInvalid = false;
    final illustration = archive.files['character/illustration.png'];
    if (illustration != null) {
      try {
        illustrationBytes = await AvatarService.normalizeIllustration(
          Uint8List.fromList(illustration),
        );
      } catch (error) {
        debugPrint('Ignoring invalid character illustration: $error');
        illustrationInvalid = true;
      }
    }

    final stageAvatarBytes = <String, Uint8List>{};
    final stageIllustrationBytes = <String, Uint8List>{};
    var stageImagesInvalid = false;
    if (growthConfig != null) {
      final updatedStages = <GrowthStage>[];
      for (final stage in growthConfig.stages) {
        String? normalizedAvatarFile;
        String? normalizedIllustrationFile;

        final avatarCandidates = <String>[
          if (stage.hasAvatarFile) 'character/${stage.avatarFile!}',
          'character/stages/${stage.id}/avatar.png',
        ];
        for (final key in avatarCandidates) {
          final raw = archive.files[key];
          if (raw == null) continue;
          try {
            stageAvatarBytes[stage.id] = await AvatarService.normalizePng(
              Uint8List.fromList(raw),
            );
            normalizedAvatarFile = 'stages/${stage.id}/avatar.png';
          } catch (error) {
            debugPrint('Ignoring invalid stage avatar ($key): $error');
            stageImagesInvalid = true;
          }
          break;
        }

        final illustrationCandidates = <String>[
          if (stage.hasIllustrationFile) 'character/${stage.illustrationFile!}',
          'character/stages/${stage.id}/illustration.png',
        ];
        for (final key in illustrationCandidates) {
          final raw = archive.files[key];
          if (raw == null) continue;
          try {
            stageIllustrationBytes[stage.id] =
                await AvatarService.normalizeIllustration(
                  Uint8List.fromList(raw),
                );
            normalizedIllustrationFile = 'stages/${stage.id}/illustration.png';
          } catch (error) {
            debugPrint('Ignoring invalid stage illustration ($key): $error');
            stageImagesInvalid = true;
          }
          break;
        }

        updatedStages.add(
          stage.copyWith(
            avatarFile: normalizedAvatarFile,
            clearAvatarFile: normalizedAvatarFile == null,
            illustrationFile: normalizedIllustrationFile,
            clearIllustrationFile: normalizedIllustrationFile == null,
          ),
        );
      }
      growthConfig = growthConfig.copyWith(stages: updatedStages);
    }

    return _ParsedCharacterArchive(
      validation: validation,
      meta: meta,
      worldInfo: worldInfo,
      worldInfoJson: worldInfo == null ? null : jsonEncode(worldInfo.toJson()),
      growthConfig: growthConfig,
      growthJson:
          growthConfig == null ? null : jsonEncode(growthConfig.toJson()),
      avatarBytes: avatarBytes,
      illustrationBytes: illustrationBytes,
      stageAvatarBytes: stageAvatarBytes,
      stageIllustrationBytes: stageIllustrationBytes,
      worldInfoInvalid: worldInfoInvalid,
      growthInvalid: growthInvalid,
      avatarInvalid: avatarInvalid,
      illustrationInvalid: illustrationInvalid,
      stageImagesInvalid: stageImagesInvalid,
    );
  }

  _CharacterMeta _parseCharacterMeta(List<int>? bytes) {
    if (bytes == null) {
      return const _CharacterMeta();
    }
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map) return const _CharacterMeta();
      final map = decoded.cast<String, dynamic>();
      if (map['_format'] != 'lumenflow_character_meta') {
        return const _CharacterMeta();
      }
      if (map['_version'] != null && map['_version'] != 1) {
        return const _CharacterMeta();
      }
      final rawTags = map['tags'];
      final tags = rawTags is List
          ? rawTags
                .whereType<String>()
                .where((tag) => tag.trim().isNotEmpty)
                .map((tag) => tag.trim())
                .toList(growable: false)
          : const <String>[];
      return _CharacterMeta(
        name: _optionalTrimmed(map['name']),
        description: _optionalTrimmed(map['description']),
        author: _optionalTrimmed(map['author']),
        version: _optionalTrimmed(map['version']),
        language: _optionalTrimmed(map['language']),
        tags: tags,
        icon: _optionalTrimmed(map['icon']),
      );
    } catch (_) {
      return const _CharacterMeta();
    }
  }

  _LegacyBackground? _extractLegacyBackground(String xml) {
    final match = _legacyBackgroundPattern.firstMatch(xml);
    if (match == null) return null;
    return _LegacyBackground(
      background: _normalizeLegacyBackground(match.group(1) ?? ''),
      xml: xml.replaceFirst(_legacyBackgroundPattern, ''),
    );
  }

  String _normalizeLegacyBackground(String raw) {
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

  String _combinedContentHash(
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

  String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return null;
  }

  // 获取用户预设存储目录
  Future<Directory> _getUserPresetsDirectory() async {
    final appDataDir = await _appDataDirectoryProvider();
    final userPresetsDir = Directory(
      path.join(appDataDir.path, 'user_prompts'),
    );
    if (!await userPresetsDir.exists()) {
      await userPresetsDir.create(recursive: true);
    }
    return userPresetsDir;
  }

  // 获取用户预设JSON文件路径
  Future<File> _getUserPresetsFile() async {
    final dir = await _getUserPresetsDirectory();
    return File(path.join(dir.path, 'user_presets.json'));
  }

  /// 加载用户预设列表，并在读取旧格式后迁移到 schema v2。
  Future<PresetLoadResult> loadUserPresets() async {
    final issues = <PresetLoadIssue>[];
    File? userPresetsFile;
    try {
      userPresetsFile = await _getUserPresetsFile();
      if (!await userPresetsFile.exists()) {
        return const PresetLoadResult(presets: []);
      }
      final String jsonString = await userPresetsFile.readAsString();
      final decoded = jsonDecode(jsonString);

      late final List<dynamic> jsonList;
      var needsMigration = false;
      if (decoded is List) {
        // 旧格式：顶层数组。
        jsonList = decoded;
        needsMigration = true;
      } else if (decoded is Map && decoded['presets'] is List) {
        jsonList = decoded['presets'] as List<dynamic>;
        final schemaVersion = decoded['schema_version'];
        needsMigration = schemaVersion is! int || schemaVersion < 2;
      } else {
        throw const FormatException('Invalid user preset document');
      }

      final presets = <PromptPreset>[];
      var hasInvalidEntries = false;
      for (var index = 0; index < jsonList.length; index++) {
        final item = jsonList[index];
        if (item is! Map) {
          hasInvalidEntries = true;
          issues.add(
            PresetLoadIssue(
              type: PresetIssueType.userEntryInvalid,
              message: '#$index: not an object',
            ),
          );
          continue;
        }
        final entry = item.cast<String, dynamic>();
        try {
          presets.add(
            PromptPreset.fromJson(
              entry,
              legacySystemPromptAsFile: needsMigration,
            ).copyWith(isUserPreset: true),
          );
        } catch (error) {
          hasInvalidEntries = true;
          issues.add(
            PresetLoadIssue(
              type: PresetIssueType.userEntryInvalid,
              presetId: entry['id']?.toString(),
              message: '#$index: $error',
            ),
          );
        }
      }

      final List<PromptPreset> processedPresets = [];
      for (final preset in presets) {
        final worldInfoResult = await _loadWorldInfo(preset);
        final growthResult = await _loadGrowthConfig(preset);
        final avatarPath = await _resolveUserImagePath(preset.avatarFile);
        final illustrationPath = await _resolveUserImagePath(
          preset.illustrationFile,
        );
        final stageImages = await _resolveUserStageImages(
          preset,
          growthResult.config,
        );
        if (preset.hasWorldInfoFile && worldInfoResult.info == null) {
          issues.add(
            PresetLoadIssue(
              type: PresetIssueType.worldInfoInvalid,
              presetId: preset.id,
              message: worldInfoResult.error ?? preset.worldInfoFile!,
            ),
          );
        }
        if (preset.hasGrowthFile && growthResult.config == null) {
          issues.add(
            PresetLoadIssue(
              type: PresetIssueType.growthInvalid,
              presetId: preset.id,
              message: growthResult.error ?? preset.growthFile!,
            ),
          );
        }

        if (!preset.hasPromptFile) {
          // 内联正文：绝不把 systemPrompt 当路径解析。
          processedPresets.add(
            preset.copyWith(
              worldInfo: worldInfoResult.info,
              growthConfig: growthResult.config,
              avatarPath: avatarPath,
              illustrationPath: illustrationPath,
              stageAvatarPaths: stageImages.avatars,
              stageIllustrationPaths: stageImages.illustrations,
            ),
          );
          continue;
        }

        final rawPromptFile = preset.promptFile!.trim();
        final safePromptFile = _sanitizePromptFile(rawPromptFile);
        final fileResult = safePromptFile == null
            ? const _UserFileLoadResult(content: '', exists: true)
            : await _loadUserFileContent(safePromptFile);
        final loaded = fileResult.content.isNotEmpty;

        if (!loaded) {
          issues.add(
            PresetLoadIssue(
              type: fileResult.exists
                  ? PresetIssueType.cardFileUnreadable
                  : PresetIssueType.cardFileMissing,
              presetId: preset.id,
              message: rawPromptFile,
            ),
          );
        }

        /*
         * 用 copyWith 保留 language/tags/createdAt/updatedAt 等元数据；
         * 否则任何一次写回都会把这些字段从所有用户预设中抹掉。
         */
        processedPresets.add(
          preset.copyWith(
            systemPrompt: loaded ? fileResult.content : '',
            isBroken: !loaded,
            brokenReason: loaded ? null : rawPromptFile,
            worldInfo: worldInfoResult.info,
            growthConfig: growthResult.config,
            avatarPath: avatarPath,
            illustrationPath: illustrationPath,
            stageAvatarPaths: stageImages.avatars,
            stageIllustrationPaths: stageImages.illustrations,
          ),
        );
      }

      // 有坏条目时保留原文件，避免迁移把坏条目永久丢弃。
      if (needsMigration && !hasInvalidEntries) {
        final backupName = await _backupUserPresets(userPresetsFile);
        if (backupName == null) {
          issues.add(
            const PresetLoadIssue(
              type: PresetIssueType.userMigrationBackupFailed,
              message: 'backup failed; migration skipped',
            ),
          );
        } else {
          try {
            // 保存解析后的元数据，而不是把文件正文回写进 system_prompt。
            await _saveUserPresets(presets);
          } catch (error) {
            issues.add(
              PresetLoadIssue(
                type: PresetIssueType.userJsonWriteFailed,
                message: error.toString(),
              ),
            );
          }
        }
      }

      return PresetLoadResult(presets: processedPresets, issues: issues);
    } catch (e) {
      String? backupName;
      if (userPresetsFile != null && await userPresetsFile.exists()) {
        backupName = await _backupUserPresets(userPresetsFile);
      }
      issues.add(
        PresetLoadIssue(
          type: PresetIssueType.userJsonCorrupt,
          message: e.toString(),
          backupName: backupName,
        ),
      );
      return PresetLoadResult(presets: const [], issues: issues);
    }
  }

  // 规范化用户预设文件路径。拒绝绝对路径、盘符和 ..。
  String? _sanitizePromptFile(String raw) {
    final normalized = raw.replaceAll('\\', '/').trim();
    if (normalized.isEmpty) return null;
    if (path.posix.isAbsolute(normalized)) return null;
    if (RegExp(r'^[A-Za-z]:').hasMatch(normalized)) return null;
    final segments = normalized.split('/');
    if (segments.contains('..')) return null;
    return segments.where((segment) => segment.isNotEmpty).join('/');
  }

  // 加载用户文件内容（从用户预设目录）
  Future<_UserFileLoadResult> _loadUserFileContent(String filePath) async {
    final safePath = _sanitizePromptFile(filePath);
    if (safePath == null) {
      return const _UserFileLoadResult(content: '', exists: true);
    }
    try {
      final userPresetsDir = await _getUserPresetsDirectory();
      final fullPath = path.join(userPresetsDir.path, safePath);
      if (!await PathUtils.isPathWithinDirectory(
        fullPath,
        userPresetsDir.path,
      )) {
        return const _UserFileLoadResult(content: '', exists: true);
      }
      final file = File(fullPath);
      if (!await file.exists()) {
        return const _UserFileLoadResult(content: '', exists: false);
      }
      return _UserFileLoadResult(
        content: await file.readAsString(),
        exists: true,
      );
    } catch (_) {
      return const _UserFileLoadResult(content: '', exists: true);
    }
  }

  // 把用户预设 JSON 复制为带时间戳的备份，只保留最近 3 份。
  Future<String?> _backupUserPresets(File file) async {
    final override = _backupOverride;
    if (override != null) return override(file);
    try {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      var backup = File('${file.path}.bak.$stamp');
      var suffix = 1;
      while (await backup.exists()) {
        backup = File('${file.path}.bak.${stamp}_${suffix++}');
      }
      await file.copy(backup.path);
      await _pruneUserPresetBackups(file);
      return path.basename(backup.path);
    } catch (_) {
      return null;
    }
  }

  Future<void> _pruneUserPresetBackups(File source) async {
    try {
      final dir = source.parent;
      final prefix = '${path.basename(source.path)}.bak.';
      final backups =
          (await dir.list().toList())
              .whereType<File>()
              .where((file) => path.basename(file.path).startsWith(prefix))
              .toList()
            ..sort(
              (a, b) => path.basename(b.path).compareTo(path.basename(a.path)),
            );
      for (final stale in backups.skip(3)) {
        await stale.delete();
      }
    } catch (_) {
      // Pruning is best-effort.
    }
  }

  static Future<void> _userPresetsLockTail = Future<void>.value();
  static int _tmpFileCounter = 0;

  static Future<T> _serializedUserPresetsMutation<T>(
    Future<T> Function() action,
  ) {
    final completer = Completer<T>();
    final prev = _userPresetsLockTail;
    _userPresetsLockTail = prev.catchError((Object _) {}).then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  // 保存用户预设列表到 JSON 文件（schema v2）。
  Future<void> _saveUserPresets(List<PromptPreset> presets) async {
    final userPresetsFile = await _getUserPresetsFile();
    final jsonString = jsonEncode({
      'schema_version': 2,
      'presets': presets
          .map(
            (preset) =>
                (preset.hasPromptFile
                        ? preset.copyWith(systemPrompt: '')
                        : preset)
                    .toJson(),
          )
          .toList(),
    });
    // 使用唯一临时文件名原子写入 user_presets.json，避免并发写冲突或写入中断截断索引文件。
    final tmpFile = File(
      '${userPresetsFile.path}.${DateTime.now().microsecondsSinceEpoch}_${_tmpFileCounter++}.tmp',
    );
    try {
      await tmpFile.writeAsString(jsonString, flush: true);
      await tmpFile.rename(userPresetsFile.path);
    } catch (_) {
      try {
        if (await tmpFile.exists()) {
          await tmpFile.delete();
        }
      } catch (_) {}
      rethrow;
    }
  }

  /// 角色卡文件大小上限（200 KB）。
  static const int maxPresetFileBytes = 200 * 1024;

  /// 规范化角色卡正文：统一换行并去掉首尾空白。
  static String normalizePresetContent(String content) {
    return content.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
  }

  /// 校验 XML 角色卡文件，返回错误、警告、名称与内容哈希。
  Future<PresetValidationResult> validatePresetFile(File file) async {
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
    return _validatePresetBytes(bytes);
  }

  PresetValidationResult _validatePresetBytes(Uint8List bytes) {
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

    if (rawContent.startsWith('﻿')) {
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

  /// 查找内容哈希相同的预设。旧预设没有 content_hash 时按当前正文计算。
  Future<PromptPreset?> findPresetByContentHash(String contentHash) async {
    final presets = (await loadPresets()).presets;
    for (final preset in presets) {
      final hash =
          preset.contentHash ??
          sha256
              .convert(utf8.encode(normalizePresetContent(preset.systemPrompt)))
              .toString();
      if (hash == contentHash) return preset;
    }
    return null;
  }

  /// 导入XML文件作为用户预设。
  ///
  /// 校验失败抛出 [PresetValidationException]；内容重复且未允许时抛出
  /// [PresetDuplicateException]。
  Future<PromptPreset> importPresetFromXml(
    File xmlFile, {
    String? name,
    String? description,
    String? author,
    String? version,
    String? icon,
    String? language,
    List<String>? tags,
    bool allowDuplicate = false,
    Uint8List? avatarBytes,
  }) async {
    var validation = await validatePresetFile(xmlFile);
    WorldInfo? worldInfo;
    String? worldInfoJson;

    if (validation.isValid) {
      final legacy = _extractLegacyBackground(validation.content);
      if (legacy != null) {
        worldInfo = WorldInfo(
          name:
              _firstNonEmpty([name, validation.extractedName]) ??
              path.basenameWithoutExtension(xmlFile.path),
          description: '',
          background: legacy.background,
          scanDepth: 4,
          budgetTokens: 1000,
          entries: const [],
        );
        worldInfoJson = jsonEncode(worldInfo.toJson());
        validation = PresetValidationResult(
          errors: validation.errors,
          warnings: validation.warnings,
          content: legacy.xml,
          extractedName: validation.extractedName,
          contentHash: _combinedContentHash(legacy.xml, worldInfo),
        );
      }
    }

    return _persistImportedPreset(
      sourceFile: xmlFile,
      validation: validation,
      extension: 'xml',
      name: name,
      description: description,
      author: author,
      version: version,
      icon: icon,
      language: language,
      tags: tags,
      allowDuplicate: allowDuplicate,
      avatarBytes: avatarBytes,
      worldInfo: worldInfo,
      worldInfoJson: worldInfoJson,
    );
  }

  /// 校验纯文本预设（.txt）：不要求 XML 结构，只检查编码与大小。
  Future<PresetValidationResult> validateTextFile(File file) async {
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
    if (rawContent.startsWith('﻿')) {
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

  /// 读取角色卡归档的元数据与校验结果，供导入对话框预填。
  Future<CharacterCardArchivePreview> inspectCharacterCardArchive(
    Uint8List bytes,
  ) async {
    final parsed = await _parseCharacterCardArchive(bytes);
    final meta = parsed.meta;
    return CharacterCardArchivePreview(
      validation: parsed.validation,
      name:
          _firstNonEmpty([meta.name, parsed.validation.extractedName]) ??
          'Character',
      description: meta.description ?? '',
      author: meta.author ?? '',
      version: meta.version ?? 'v1.0',
      icon: meta.icon ?? 'person.fill',
      language: meta.language,
      tags: meta.tags,
      hasWorldInfo: parsed.worldInfo != null,
      hasGrowth: parsed.growthConfig != null,
      hasAvatar: parsed.avatarBytes != null,
      hasIllustration: parsed.illustrationBytes != null,
      worldInfoInvalid: parsed.worldInfoInvalid,
      growthInvalid: parsed.growthInvalid,
      avatarInvalid: parsed.avatarInvalid,
      illustrationInvalid: parsed.illustrationInvalid,
      stageImagesInvalid: parsed.stageImagesInvalid,
    );
  }

  /// 解析 v2 角色卡 .lumenflow 归档，供原生角色卡工作室直接载入编辑。
  Future<StudioArchiveImportPayload> loadCharacterArchiveForStudio(
    Uint8List bytes, {
    String? fallbackName,
  }) async {
    final parsed = await _parseCharacterCardArchive(
      bytes,
      fallbackName: fallbackName,
    );
    if (!parsed.validation.isValid) {
      throw PresetValidationException(parsed.validation);
    }
    return StudioArchiveImportPayload(
      xml: parsed.validation.content,
      name:
          _firstNonEmpty([
            parsed.meta.name,
            parsed.validation.extractedName,
            fallbackName,
          ]) ??
          '',
      description: parsed.meta.description ?? '',
      author: parsed.meta.author ?? '',
      version: parsed.meta.version ?? 'v1.0',
      icon: parsed.meta.icon ?? 'person.fill',
      language: parsed.meta.language,
      tags: parsed.meta.tags,
      worldInfo: parsed.worldInfo,
      growthConfig: parsed.growthConfig,
      avatarBytes: parsed.avatarBytes,
      illustrationBytes: parsed.illustrationBytes,
      stageAvatarBytes: parsed.stageAvatarBytes,
      stageIllustrationBytes: parsed.stageIllustrationBytes,
    );
  }

  /// 从 v2 角色卡 .lumenflow 归档导入角色卡。
  Future<PromptPreset> importCharacterCardArchive(
    Uint8List bytes, {
    String? name,
    String? description,
    String? author,
    String? version,
    String? icon,
    String? language,
    List<String>? tags,
    bool allowDuplicate = false,
  }) async {
    final parsed = await _parseCharacterCardArchive(bytes, fallbackName: name);
    final meta = parsed.meta;
    final resolvedLanguage = language != null
        ? (language.trim().isEmpty ? null : language.trim())
        : meta.language;

    return _persistImportedPreset(
      sourceName: 'character.xml',
      validation: parsed.validation,
      extension: 'xml',
      name:
          _firstNonEmpty([name, meta.name, parsed.validation.extractedName]) ??
          'Character',
      description: description ?? meta.description ?? '用户导入的预设',
      author: author ?? meta.author ?? '用户',
      version: _firstNonEmpty([version, meta.version]) ?? 'v1.0',
      icon: _firstNonEmpty([icon, meta.icon]) ?? 'person.fill',
      language: resolvedLanguage,
      tags: tags ?? meta.tags,
      allowDuplicate: allowDuplicate,
      avatarBytes: parsed.avatarBytes,
      illustrationBytes: parsed.illustrationBytes,
      stageAvatarBytes: parsed.stageAvatarBytes,
      stageIllustrationBytes: parsed.stageIllustrationBytes,
      useCharacterDirectory: true,
      worldInfo: parsed.worldInfo,
      worldInfoJson: parsed.worldInfoJson,
      growthConfig: parsed.growthConfig,
      growthJson: parsed.growthJson,
    );
  }

  /// 导出角色卡为 v2 .lumenflow 归档。
  Future<List<int>> exportCharacterCardArchive(PromptPreset preset) async {
    final promptFile = preset.promptFile;
    if (promptFile != null && promptFile.toLowerCase().endsWith('.txt')) {
      throw const FormatException('Not an XML character card');
    }

    var xml = preset.systemPrompt.trim();
    if (xml.isEmpty && promptFile != null) {
      if (preset.isUserPreset) {
        final loaded = await _loadUserFileContent(promptFile);
        xml = loaded.content.trim();
      } else {
        xml = (await _loadFileContent(promptFile)).trim();
      }
    }
    if (xml.isEmpty || !xml.trimLeft().startsWith('<system_instruction')) {
      throw const FormatException('Character XML is missing');
    }

    WorldInfo? worldInfo = preset.worldInfo;
    if (worldInfo == null && preset.hasWorldInfoFile) {
      worldInfo = await loadWorldInfoForPreset(preset);
    }

    CharacterGrowthConfig? growthConfig = preset.growthConfig;
    if (growthConfig == null && preset.hasGrowthFile) {
      growthConfig = await loadGrowthConfigForPreset(preset);
    }

    final stageAvatarFiles = <LumenflowArchiveFile>[];
    final stageIllustrationFiles = <LumenflowArchiveFile>[];
    if (growthConfig != null) {
      final normalizedStages = <GrowthStage>[];
      for (final stage in growthConfig.stages) {
        Uint8List? stageAvatarBytes;
        final knownAvatarPath = preset.stageAvatarPaths[stage.id];
        if (knownAvatarPath != null && knownAvatarPath.isNotEmpty) {
          final file = File(knownAvatarPath);
          if (await file.exists()) {
            stageAvatarBytes = await file.readAsBytes();
          }
        }
        if (stageAvatarBytes == null && preset.isUserPreset) {
          final candidates = <String>[
            if (stage.hasAvatarFile) ...[
              stage.avatarFile!,
              '${preset.id}/${stage.avatarFile!}',
            ],
            '${preset.id}/stages/${stage.id}/avatar.png',
          ];
          for (final candidate in candidates) {
            final resolved = await _resolveUserImagePath(candidate);
            if (resolved != null) {
              stageAvatarBytes = await File(resolved).readAsBytes();
              break;
            }
          }
        } else if (stageAvatarBytes == null &&
            !preset.isUserPreset &&
            stage.hasAvatarFile) {
          try {
            final data = await _assetBundle.load(
              'assets/prompt/${stage.avatarFile}',
            );
            stageAvatarBytes = data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
          } catch (_) {
            // Optional built-in stage avatar missing.
          }
        }

        Uint8List? stageIllustrationBytes;
        final knownIllustrationPath = preset.stageIllustrationPaths[stage.id];
        if (knownIllustrationPath != null && knownIllustrationPath.isNotEmpty) {
          final file = File(knownIllustrationPath);
          if (await file.exists()) {
            stageIllustrationBytes = await file.readAsBytes();
          }
        }
        if (stageIllustrationBytes == null && preset.isUserPreset) {
          final candidates = <String>[
            if (stage.hasIllustrationFile) ...[
              stage.illustrationFile!,
              '${preset.id}/${stage.illustrationFile!}',
            ],
            '${preset.id}/stages/${stage.id}/illustration.png',
          ];
          for (final candidate in candidates) {
            final resolved = await _resolveUserImagePath(candidate);
            if (resolved != null) {
              stageIllustrationBytes = await File(resolved).readAsBytes();
              break;
            }
          }
        } else if (stageIllustrationBytes == null &&
            !preset.isUserPreset &&
            stage.hasIllustrationFile) {
          try {
            final data = await _assetBundle.load(
              'assets/prompt/${stage.illustrationFile}',
            );
            stageIllustrationBytes = data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
          } catch (_) {
            // Optional built-in stage illustration missing.
          }
        }

        if (stageAvatarBytes != null) {
          stageAvatarFiles.add(
            LumenflowArchiveFile(
              path: 'character/stages/${stage.id}/avatar.png',
              role: 'stage_avatar',
              bytes: stageAvatarBytes,
            ),
          );
        }
        if (stageIllustrationBytes != null) {
          stageIllustrationFiles.add(
            LumenflowArchiveFile(
              path: 'character/stages/${stage.id}/illustration.png',
              role: 'stage_illustration',
              bytes: stageIllustrationBytes,
            ),
          );
        }

        normalizedStages.add(
          stage.copyWith(
            avatarFile: stageAvatarBytes != null
                ? 'stages/${stage.id}/avatar.png'
                : null,
            clearAvatarFile: stageAvatarBytes == null,
            illustrationFile: stageIllustrationBytes != null
                ? 'stages/${stage.id}/illustration.png'
                : null,
            clearIllustrationFile: stageIllustrationBytes == null,
          ),
        );
      }
      growthConfig = growthConfig.copyWith(stages: normalizedStages);
    }

    Uint8List? avatarBytes;
    final avatarPath = preset.avatarPath;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      final file = File(avatarPath);
      if (await file.exists()) {
        avatarBytes = await file.readAsBytes();
      }
    }
    if (avatarBytes == null && preset.hasAvatarFile) {
      if (preset.isUserPreset) {
        final resolved = await _resolveUserImagePath(preset.avatarFile);
        if (resolved != null) {
          avatarBytes = await File(resolved).readAsBytes();
        }
      } else {
        try {
          final data = await _assetBundle.load(
            'assets/prompt/${preset.avatarFile}',
          );
          avatarBytes = data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
        } catch (_) {
          // Built-in cards currently have no avatar; export without one.
        }
      }
    }

    Uint8List? illustrationBytes;
    final illustrationPath = preset.illustrationPath;
    if (illustrationPath != null && illustrationPath.isNotEmpty) {
      final file = File(illustrationPath);
      if (await file.exists()) {
        illustrationBytes = await file.readAsBytes();
      }
    }
    if (illustrationBytes == null && preset.hasIllustrationFile) {
      if (preset.isUserPreset) {
        final resolved = await _resolveUserImagePath(preset.illustrationFile);
        if (resolved != null) {
          illustrationBytes = await File(resolved).readAsBytes();
        }
      } else {
        final assetPath = builtInIllustrationAssetPath(preset);
        if (assetPath != null) {
          try {
            final data = await _assetBundle.load('assets/prompt/$assetPath');
            illustrationBytes = data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
          } catch (_) {
            // Built-in cards without an illustration export without one.
          }
        }
      }
    }

    final meta = <String, dynamic>{
      '_format': 'lumenflow_character_meta',
      '_version': 1,
      'name': preset.name,
      'description': preset.description,
      'author': preset.author,
      'version': preset.version,
      'language': ?preset.language,
      'tags': preset.tags,
      'icon': preset.icon,
    };

    return buildCharacterArchiveBytes(
      name: preset.name,
      xml: xml,
      meta: meta,
      worldInfo: worldInfo,
      growthConfig: growthConfig,
      avatarBytes: avatarBytes,
      illustrationBytes: illustrationBytes,
      stageAvatarFiles: stageAvatarFiles,
      stageIllustrationFiles: stageIllustrationFiles,
      language: preset.language,
    );
  }

  /// 直接从工作室内存状态打包 v2 .lumenflow 归档（无需先保存到预设库）。
  Future<List<int>> buildCharacterArchiveBytes({
    required String name,
    required String xml,
    required Map<String, dynamic> meta,
    WorldInfo? worldInfo,
    CharacterGrowthConfig? growthConfig,
    Uint8List? avatarBytes,
    Uint8List? illustrationBytes,
    List<LumenflowArchiveFile> stageAvatarFiles = const [],
    List<LumenflowArchiveFile> stageIllustrationFiles = const [],
    String? language,
  }) async {
    final versionInfo = await VersionService().getVersionInfo();
    final manifest = LumenflowManifest(
      type: LumenflowArchiveType.characterCard,
      created: DateTime.now().toUtc(),
      appVersion: versionInfo['version'] ?? 'unknown',
      title: name,
      language: language ?? 'und',
      includesCharacter: true,
      files: const [],
    );

    return LumenflowArchive.writeAsync(manifest, [
      LumenflowArchiveFile(
        path: 'character/meta.json',
        role: 'meta',
        bytes: utf8.encode(jsonEncode(meta)),
      ),
      LumenflowArchiveFile(
        path: 'character/character.xml',
        role: 'character',
        bytes: utf8.encode(xml),
      ),
      if (worldInfo != null)
        LumenflowArchiveFile(
          path: 'character/world_info.json',
          role: 'world_info',
          bytes: utf8.encode(jsonEncode(worldInfo.toJson())),
        ),
      if (growthConfig != null)
        LumenflowArchiveFile(
          path: 'character/growth.json',
          role: 'growth',
          bytes: utf8.encode(jsonEncode(growthConfig.toJson())),
        ),
      if (avatarBytes != null)
        LumenflowArchiveFile(
          path: 'character/avatar.png',
          role: 'avatar',
          bytes: avatarBytes,
        ),
      if (illustrationBytes != null)
        LumenflowArchiveFile(
          path: 'character/illustration.png',
          role: 'illustration',
          bytes: illustrationBytes,
        ),
      ...stageAvatarFiles,
      ...stageIllustrationFiles,
    ]);
  }

  /// 导入纯文本预设。名称优先使用文件名。
  Future<PromptPreset> importPresetFromText(
    File textFile, {
    String? name,
    String? description,
    String? author,
    String? version,
    String? icon,
    String? language,
    List<String>? tags,
    bool allowDuplicate = false,
  }) async {
    final validation = await validateTextFile(textFile);
    return _persistImportedPreset(
      sourceFile: textFile,
      validation: validation,
      extension: 'txt',
      name: name,
      description: description,
      author: author,
      version: version,
      icon: icon,
      language: language,
      tags: tags,
      allowDuplicate: allowDuplicate,
    );
  }

  Future<PromptPreset> _persistImportedPreset({
    File? sourceFile,
    String? sourceName,
    required PresetValidationResult validation,
    required String extension,
    String? name,
    String? description,
    String? author,
    String? version,
    String? icon,
    String? language,
    List<String>? tags,
    bool allowDuplicate = false,
    Uint8List? avatarBytes,
    Uint8List? illustrationBytes,
    Map<String, Uint8List> stageAvatarBytes = const {},
    Map<String, Uint8List> stageIllustrationBytes = const {},
    bool useCharacterDirectory = false,
    WorldInfo? worldInfo,
    String? worldInfoJson,
    CharacterGrowthConfig? growthConfig,
    String? growthJson,
  }) async {
    if (!validation.isValid) {
      throw PresetValidationException(validation);
    }

    if (!allowDuplicate) {
      final existing = await findPresetByContentHash(validation.contentHash!);
      if (existing != null) {
        throw PresetDuplicateException(
          existing: existing,
          validation: validation,
        );
      }
    }

    var extractedName = name?.trim() ?? '';
    if (extractedName.isEmpty) {
      extractedName = validation.extractedName ?? '';
    }
    if (extractedName.isEmpty) {
      extractedName =
          sourceName ??
          (sourceFile == null
              ? ''
              : path.basenameWithoutExtension(sourceFile.path));
    }

    // 生成唯一ID
    final id = 'user_${DateTime.now().microsecondsSinceEpoch}';
    final userPresetsDir = await _getUserPresetsDirectory();
    final fileName = useCharacterDirectory
        ? '$id/character.xml'
        : '$id.$extension';
    final destFile = File(path.join(userPresetsDir.path, fileName));
    await destFile.parent.create(recursive: true);
    await destFile.writeAsString(validation.content);

    String? worldInfoFileName;
    if (worldInfoJson != null) {
      worldInfoFileName = useCharacterDirectory
          ? '$id/world_info.json'
          : '$id.world_info.json';
      final worldInfoFile = File(
        path.join(userPresetsDir.path, worldInfoFileName),
      );
      await worldInfoFile.parent.create(recursive: true);
      await worldInfoFile.writeAsString(worldInfoJson);
    }

    String? growthFileName;
    if (growthJson != null) {
      growthFileName = useCharacterDirectory
          ? '$id/growth.json'
          : '$id.growth.json';
      final growthFile = File(path.join(userPresetsDir.path, growthFileName));
      await growthFile.parent.create(recursive: true);
      await growthFile.writeAsString(growthJson);
    }

    final stageAvatarPaths = <String, String>{};
    for (final entry in stageAvatarBytes.entries) {
      final relPath = '$id/stages/${entry.key}/avatar.png';
      final dest = File(path.join(userPresetsDir.path, relPath));
      await dest.parent.create(recursive: true);
      await dest.writeAsBytes(entry.value, flush: true);
      stageAvatarPaths[entry.key] = dest.path;
    }

    final stageIllustrationPaths = <String, String>{};
    for (final entry in stageIllustrationBytes.entries) {
      final relPath = '$id/stages/${entry.key}/illustration.png';
      final dest = File(path.join(userPresetsDir.path, relPath));
      await dest.parent.create(recursive: true);
      await dest.writeAsBytes(entry.value, flush: true);
      stageIllustrationPaths[entry.key] = dest.path;
    }

    final avatarFileName = avatarBytes == null
        ? null
        : await _storePresetAvatar(
            id: id,
            bytes: avatarBytes,
            userPresetsDir: userPresetsDir,
            useCharacterDirectory: useCharacterDirectory,
          );
    final illustrationFileName = illustrationBytes == null
        ? null
        : await _storePresetIllustration(
            id: id,
            bytes: illustrationBytes,
            userPresetsDir: userPresetsDir,
            useCharacterDirectory: useCharacterDirectory,
          );

    final now = DateTime.now();
    final preset = PromptPreset(
      id: id,
      name: extractedName,
      description: description ?? '用户导入的预设',
      author: author ?? '用户',
      version: version ?? 'v1.0',
      promptFile: fileName,
      icon: icon ?? 'person.fill',
      worldInfoFile: worldInfoFileName,
      worldInfo: worldInfo,
      growthFile: growthFileName,
      growthConfig: growthConfig,
      avatarFile: avatarFileName,
      avatarPath: avatarFileName == null
          ? null
          : path.join(userPresetsDir.path, avatarFileName),
      illustrationFile: illustrationFileName,
      illustrationPath: illustrationFileName == null
          ? null
          : path.join(userPresetsDir.path, illustrationFileName),
      stageAvatarPaths: stageAvatarPaths,
      stageIllustrationPaths: stageIllustrationPaths,
      isUserPreset: true,
      contentHash: validation.contentHash,
      language: language,
      tags: tags ?? const [],
      createdAt: now,
      updatedAt: now,
    );

    await _serializedUserPresetsMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      currentPresets.add(preset);
      await _saveUserPresets(currentPresets);
    });

    return preset;
  }

  /// 从会话导出快照创建用户预设（不参与重复检测）。
  Future<PromptPreset> importPresetFromSnapshot({
    required String name,
    required String content,
    String? author,
    String? version,
    String? contentHash,
  }) async {
    final normalized = normalizePresetContent(content);
    final normalizedBytes = utf8.encode(normalized);
    if (normalized.isEmpty) {
      throw const PresetValidationException(
        PresetValidationResult(
          errors: [PresetValidationError.emptyFile],
          warnings: [],
        ),
      );
    }
    if (normalizedBytes.length > maxPresetFileBytes) {
      throw const PresetValidationException(
        PresetValidationResult(
          errors: [PresetValidationError.fileTooLarge],
          warnings: [],
        ),
      );
    }

    final id = 'user_${DateTime.now().microsecondsSinceEpoch}';
    final extension = normalized.contains('<system_instruction')
        ? 'xml'
        : 'txt';
    final fileName = '$id.$extension';
    final userPresetsDir = await _getUserPresetsDirectory();
    await File(path.join(userPresetsDir.path, fileName))
        .writeAsString(normalized);

    final now = DateTime.now();
    final preset = PromptPreset(
      id: id,
      name: name,
      description: '',
      author: author ?? '',
      version: version ?? 'v1.0',
      promptFile: fileName,
      icon: 'person.fill',
      isUserPreset: true,
      contentHash: contentHash ?? sha256.convert(normalizedBytes).toString(),
      createdAt: now,
      updatedAt: now,
    );

    await _serializedUserPresetsMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      currentPresets.add(preset);
      await _saveUserPresets(currentPresets);
    });
    return preset;
  }

  /// 更新用户预设的元数据（正文仍由 promptFile 指向的文件提供）。
  Future<void> updateUserPreset(PromptPreset preset) async {
    await _serializedUserPresetsMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      final index = currentPresets.indexWhere((item) => item.id == preset.id);
      if (index < 0) {
        throw StateError('Preset not found: ${preset.id}');
      }
      currentPresets[index] = preset.copyWith(updatedAt: DateTime.now());
      await _saveUserPresets(currentPresets);
    });
  }

  static final RegExp _studioStageSlug = RegExp(r'^[a-z][a-z0-9_]{0,31}$');

  void _evictFileImage(String? filePath) {
    if (filePath == null || filePath.isEmpty) return;
    try {
      FileImage(File(filePath)).evict();
    } catch (_) {
      // Pure unit tests may run without PaintingBinding initialized.
    }
  }

  Future<void> _deleteOldRelativeFile(
    Directory userPresetsDir,
    String? oldRelPath,
    String? newRelPath,
  ) async {
    if (oldRelPath == null || oldRelPath == newRelPath) return;
    final oldSafe = _sanitizePromptFile(oldRelPath);
    if (oldSafe == null) return;
    final oldFile = File(path.join(userPresetsDir.path, oldSafe));
    if (!await PathUtils.isPathWithinDirectory(
      oldFile.path,
      userPresetsDir.path,
    )) {
      return;
    }
    if (await oldFile.exists()) {
      _evictFileImage(oldFile.path);
      await oldFile.delete();
    }
  }

  /// 从原生角色卡工作室保存或更新用户角色卡（含 XML/TXT、世界书、成长系统、头像、立绘与阶段图）。
  Future<PromptPreset> saveStudioCharacterCard({
    String? existingPresetId,
    required String content,
    required bool isXml,
    required String name,
    required String description,
    required String author,
    required String version,
    required String icon,
    String? language,
    List<String> tags = const [],
    WorldInfo? worldInfo,
    CharacterGrowthConfig? growthConfig,
    Uint8List? avatarBytes,
    bool clearAvatar = false,
    Uint8List? illustrationBytes,
    bool clearIllustration = false,
    Map<String, Uint8List> stageAvatarBytes = const {},
    Set<String> clearedStageAvatars = const {},
    Map<String, Uint8List> stageIllustrationBytes = const {},
    Set<String> clearedStageIllustrations = const {},
  }) async {
    final contentBytes = Uint8List.fromList(utf8.encode(content));
    final PresetValidationResult validation;
    if (isXml) {
      validation = _validatePresetBytes(contentBytes);
    } else {
      final errors = <PresetValidationError>[
        if (content.trim().isEmpty) PresetValidationError.emptyFile,
        if (contentBytes.length > maxPresetFileBytes)
          PresetValidationError.fileTooLarge,
      ];
      final normalizedText = normalizePresetContent(content);
      validation = PresetValidationResult(
        errors: errors,
        warnings: const [],
        content: normalizedText,
        contentHash: sha256.convert(utf8.encode(normalizedText)).toString(),
      );
    }
    if (!validation.isValid) {
      throw PresetValidationException(validation);
    }

    // 写盘前严格校验 WorldInfo 与 GrowthConfig，防止写出无法重新加载的损坏配置。
    WorldInfo? effectiveWorldInfo;
    if (worldInfo != null &&
        (worldInfo.background.trim().isNotEmpty ||
            worldInfo.entries.isNotEmpty)) {
      effectiveWorldInfo = WorldInfo.fromJson(worldInfo.toJson());
    }

    CharacterGrowthConfig? validatedGrowth;
    if (growthConfig != null) {
      validatedGrowth = CharacterGrowthConfig.fromJson(growthConfig.toJson());
    }

    // 磁盘变更前预规范化全部待写入图片，避免中途抛错导致磁盘半写状态。
    final normalizedStageAvatars = <String, Uint8List>{};
    final normalizedStageIllustrations = <String, Uint8List>{};
    if (validatedGrowth != null) {
      final activeStageIds = validatedGrowth.stages.map((s) => s.id).toSet();
      for (final entry in stageAvatarBytes.entries) {
        if (!activeStageIds.contains(entry.key) ||
            !_studioStageSlug.hasMatch(entry.key)) {
          continue;
        }
        normalizedStageAvatars[entry.key] = await AvatarService.normalizePng(
          entry.value,
        );
      }
      for (final entry in stageIllustrationBytes.entries) {
        if (!activeStageIds.contains(entry.key) ||
            !_studioStageSlug.hasMatch(entry.key)) {
          continue;
        }
        normalizedStageIllustrations[entry.key] =
            await AvatarService.normalizeIllustration(entry.value);
      }
    }

    return _serializedUserPresetsMutation(() async {
      final worldInfoToSave = effectiveWorldInfo;
      final growthToSave = validatedGrowth;
      final userPresetsDir = await _getUserPresetsDirectory();
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      final existingIndex = existingPresetId == null
          ? -1
          : currentPresets.indexWhere((item) => item.id == existingPresetId);
      final existing = existingIndex >= 0
          ? currentPresets[existingIndex]
          : null;

      final id = existing?.id ?? 'user_${DateTime.now().microsecondsSinceEpoch}';
      if (!_isSafePresetId(id)) {
        throw FormatException('Unsafe preset id: $id');
      }
      final extension = isXml ? 'xml' : 'txt';
      final promptRelPath = '$id/character.$extension';
      final promptDest = File(path.join(userPresetsDir.path, promptRelPath));
      if (!await PathUtils.isPathWithinDirectory(
        promptDest.path,
        userPresetsDir.path,
      )) {
        throw FormatException('Unsafe preset prompt path: $promptRelPath');
      }
      await promptDest.parent.create(recursive: true);
      await promptDest.writeAsString(validation.content);

      // 若旧版使用的是扁平文件或不同扩展名，清理旧路径避免残留。
      await _deleteOldRelativeFile(
        userPresetsDir,
        existing?.promptFile,
        promptRelPath,
      );

      // 世界书
      String? worldInfoFileName;
      if (worldInfoToSave != null) {
        worldInfoFileName = '$id/world_info.json';
        final wiFile = File(path.join(userPresetsDir.path, worldInfoFileName));
        if (!await PathUtils.isPathWithinDirectory(
          wiFile.path,
          userPresetsDir.path,
        )) {
          throw FormatException('Unsafe world info path: $worldInfoFileName');
        }
        await wiFile.parent.create(recursive: true);
        await wiFile.writeAsString(jsonEncode(worldInfoToSave.toJson()));
      }
      await _deleteOldRelativeFile(
        userPresetsDir,
        existing?.worldInfoFile,
        worldInfoFileName,
      );

      // 头像与立绘
      String? avatarFileName = existing?.avatarFile;
      if (clearAvatar) {
        await _deleteOldRelativeFile(userPresetsDir, avatarFileName, null);
        avatarFileName = null;
      } else if (avatarBytes != null) {
        final stored = await _storePresetAvatar(
          id: id,
          bytes: avatarBytes,
          userPresetsDir: userPresetsDir,
          useCharacterDirectory: true,
        );
        if (stored == null) {
          throw const FormatException('Failed to normalize avatar image');
        }
        await _deleteOldRelativeFile(
          userPresetsDir,
          existing?.avatarFile,
          stored,
        );
        avatarFileName = stored;
        _evictFileImage(path.join(userPresetsDir.path, stored));
      }

      String? illustrationFileName = existing?.illustrationFile;
      if (clearIllustration) {
        await _deleteOldRelativeFile(
          userPresetsDir,
          illustrationFileName,
          null,
        );
        illustrationFileName = null;
      } else if (illustrationBytes != null) {
        final stored = await _storePresetIllustration(
          id: id,
          bytes: illustrationBytes,
          userPresetsDir: userPresetsDir,
          useCharacterDirectory: true,
        );
        if (stored == null) {
          throw const FormatException('Failed to normalize illustration image');
        }
        await _deleteOldRelativeFile(
          userPresetsDir,
          existing?.illustrationFile,
          stored,
        );
        illustrationFileName = stored;
        _evictFileImage(path.join(userPresetsDir.path, stored));
      }

      // 成长配置与阶段图
      String? growthFileName;
      CharacterGrowthConfig? normalizedGrowth = validatedGrowth;
      final stageAvatarPaths = <String, String>{};
      final stageIllustrationPaths = <String, String>{};
      final stagesRootDir = Directory(
        path.join(userPresetsDir.path, '$id/stages'),
      );
      if (!await PathUtils.isPathWithinDirectory(
        stagesRootDir.path,
        userPresetsDir.path,
      )) {
        throw FormatException('Unsafe preset stages directory for id: $id');
      }

      if (growthToSave != null) {
        final activeStageIds = growthToSave.stages.map((s) => s.id).toSet();

        // 清理不再存在的旧阶段目录。
        if (await stagesRootDir.exists()) {
          await for (final entity in stagesRootDir.list()) {
            if (entity is! Directory) continue;
            final dirStageId = path.basename(entity.path);
            if (!activeStageIds.contains(dirStageId)) {
              _evictFileImage(path.join(entity.path, 'avatar.png'));
              _evictFileImage(path.join(entity.path, 'illustration.png'));
              await entity.delete(recursive: true);
            }
          }
        }

        for (final stageId in clearedStageAvatars) {
          if (!_studioStageSlug.hasMatch(stageId)) continue;
          final target = File(
            path.join(userPresetsDir.path, '$id/stages/$stageId/avatar.png'),
          );
          if (await target.exists()) {
            _evictFileImage(target.path);
            await target.delete();
          }
        }
        for (final stageId in clearedStageIllustrations) {
          if (!_studioStageSlug.hasMatch(stageId)) continue;
          final target = File(
            path.join(
              userPresetsDir.path,
              '$id/stages/$stageId/illustration.png',
            ),
          );
          if (await target.exists()) {
            _evictFileImage(target.path);
            await target.delete();
          }
        }

        for (final entry in normalizedStageAvatars.entries) {
          final dest = File(
            path.join(
              userPresetsDir.path,
              '$id/stages/${entry.key}/avatar.png',
            ),
          );
          await dest.parent.create(recursive: true);
          await dest.writeAsBytes(entry.value, flush: true);
          _evictFileImage(dest.path);
          stageAvatarPaths[entry.key] = dest.path;
        }

        for (final entry in normalizedStageIllustrations.entries) {
          final dest = File(
            path.join(
              userPresetsDir.path,
              '$id/stages/${entry.key}/illustration.png',
            ),
          );
          await dest.parent.create(recursive: true);
          await dest.writeAsBytes(entry.value, flush: true);
          _evictFileImage(dest.path);
          stageIllustrationPaths[entry.key] = dest.path;
        }

        final updatedStages = <GrowthStage>[];
        for (final stage in growthToSave.stages) {
          final stageDir = Directory(
            path.join(userPresetsDir.path, '$id/stages/${stage.id}'),
          );
          final avatarDisk = File(path.join(stageDir.path, 'avatar.png'));
          final hasAvatar =
              stageAvatarPaths.containsKey(stage.id) ||
              await avatarDisk.exists();
          if (hasAvatar) {
            stageAvatarPaths.putIfAbsent(stage.id, () => avatarDisk.path);
          }

          final illDisk = File(path.join(stageDir.path, 'illustration.png'));
          final hasIllustration =
              stageIllustrationPaths.containsKey(stage.id) ||
              await illDisk.exists();
          if (hasIllustration) {
            stageIllustrationPaths.putIfAbsent(stage.id, () => illDisk.path);
          }

          if (!hasAvatar && !hasIllustration && await stageDir.exists()) {
            await stageDir.delete(recursive: true);
          }

          updatedStages.add(
            stage.copyWith(
              avatarFile: hasAvatar ? 'stages/${stage.id}/avatar.png' : null,
              clearAvatarFile: !hasAvatar,
              illustrationFile: hasIllustration
                  ? 'stages/${stage.id}/illustration.png'
                  : null,
              clearIllustrationFile: !hasIllustration,
            ),
          );
        }

        normalizedGrowth = growthToSave.copyWith(stages: updatedStages);
        growthFileName = '$id/growth.json';
        final growthFile = File(path.join(userPresetsDir.path, growthFileName));
        if (!await PathUtils.isPathWithinDirectory(
          growthFile.path,
          userPresetsDir.path,
        )) {
          throw FormatException('Unsafe growth config path: $growthFileName');
        }
        await growthFile.parent.create(recursive: true);
        await growthFile.writeAsString(jsonEncode(normalizedGrowth.toJson()));
      } else if (await stagesRootDir.exists()) {
        await for (final entity in stagesRootDir.list(recursive: true)) {
          if (entity is File) _evictFileImage(entity.path);
        }
        await stagesRootDir.delete(recursive: true);
      }
      await _deleteOldRelativeFile(
        userPresetsDir,
        existing?.growthFile,
        growthFileName,
      );

      final resolvedAvatarPath = avatarFileName == null
          ? null
          : await _resolveUserImagePath(avatarFileName);
      final resolvedIllustrationPath = illustrationFileName == null
          ? null
          : await _resolveUserImagePath(illustrationFileName);

      final now = DateTime.now();
      final trimmedName = name.trim();
      final finalName = trimmedName.isNotEmpty
          ? trimmedName
          : (validation.extractedName ?? '未命名角色');
      final saved = PromptPreset(
        id: id,
        name: finalName,
        description: description.trim(),
        author: author.trim(),
        version: version.trim().isEmpty ? 'v1.0' : version.trim(),
        systemPrompt: validation.content,
        promptFile: promptRelPath,
        icon: icon,
        worldInfoFile: worldInfoFileName,
        worldInfo: effectiveWorldInfo,
        growthFile: growthFileName,
        growthConfig: normalizedGrowth,
        avatarFile: avatarFileName,
        avatarPath: resolvedAvatarPath,
        illustrationFile: illustrationFileName,
        illustrationPath: resolvedIllustrationPath,
        stageAvatarPaths: stageAvatarPaths,
        stageIllustrationPaths: stageIllustrationPaths,
        isUserPreset: true,
        contentHash: _combinedContentHash(
          validation.content,
          effectiveWorldInfo,
          normalizedGrowth,
        ),
        language: language,
        tags: tags,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      if (existingIndex >= 0) {
        currentPresets[existingIndex] = saved;
      } else {
        currentPresets.add(saved);
      }
      await _saveUserPresets(currentPresets);
      return saved;
    });
  }

  /// 复制任意预设（含内置）为用户预设。
  Future<PromptPreset> duplicatePreset(
    PromptPreset source, {
    required String name,
  }) async {
    var content = source.systemPrompt.trim();
    if (content.isEmpty && source.promptFile != null) {
      final loaded = await _loadUserFileContent(source.promptFile!);
      content = loaded.content.trim();
    }
    if (content.isEmpty) {
      throw StateError('Preset has no content: ${source.id}');
    }

    final id = 'user_${DateTime.now().microsecondsSinceEpoch}';
    final extension = source.promptFile?.toLowerCase().endsWith('.txt') ?? false
        ? 'txt'
        : 'xml';
    final fileName = '$id.$extension';
    final userPresetsDir = await _getUserPresetsDirectory();
    await File(path.join(userPresetsDir.path, fileName)).writeAsString(content);

    String? avatarFileName;
    final sourceAvatarPath = await _resolveUserImagePath(source.avatarFile);
    if (sourceAvatarPath != null) {
      avatarFileName = '$id.avatar.png';
      await File(sourceAvatarPath)
          .copy(path.join(userPresetsDir.path, avatarFileName));
    } else if (source.hasAvatarFile && !source.isUserPreset) {
      try {
        final data = await _assetBundle.load(
          'assets/prompt/${source.avatarFile}',
        );
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        avatarFileName = await _storePresetAvatar(
          id: id,
          bytes: bytes,
          userPresetsDir: userPresetsDir,
        );
      } catch (_) {
        // A missing built-in avatar should not block duplication.
      }
    }

    String? illustrationFileName;
    final sourceIllustrationPath =
        source.illustrationPath != null &&
            source.illustrationPath!.isNotEmpty &&
            await File(source.illustrationPath!).exists()
        ? source.illustrationPath
        : await _resolveUserImagePath(source.illustrationFile);
    if (sourceIllustrationPath != null) {
      illustrationFileName = '$id.illustration.png';
      await File(sourceIllustrationPath)
          .copy(path.join(userPresetsDir.path, illustrationFileName));
    } else if (source.hasIllustrationFile && !source.isUserPreset) {
      try {
        final assetPath = builtInIllustrationAssetPath(source);
        if (assetPath != null) {
          final data = await _assetBundle.load('assets/prompt/$assetPath');
          final bytes = data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
          illustrationFileName = await _storePresetIllustration(
            id: id,
            bytes: bytes,
            userPresetsDir: userPresetsDir,
          );
        }
      } catch (_) {
        // A missing built-in illustration should not block duplication.
      }
    }

    var worldInfo = source.worldInfo;
    if (worldInfo == null && source.hasWorldInfoFile) {
      worldInfo = await loadWorldInfoForPreset(source);
    }
    String? worldInfoFileName;
    if (worldInfo != null) {
      worldInfoFileName = '$id.world_info.json';
      await File(path.join(userPresetsDir.path, worldInfoFileName))
          .writeAsString(jsonEncode(worldInfo.toJson()));
    }

    var growthConfig = source.growthConfig;
    if (growthConfig == null && source.hasGrowthFile) {
      growthConfig = await loadGrowthConfigForPreset(source);
    }
    String? growthFileName;
    final stageAvatarPaths = <String, String>{};
    final stageIllustrationPaths = <String, String>{};
    if (growthConfig != null) {
      final copiedStages = <GrowthStage>[];
      for (final stage in growthConfig.stages) {
        String? copiedAvatarFile;
        final knownAvatarPath = source.stageAvatarPaths[stage.id];
        if (knownAvatarPath != null &&
            knownAvatarPath.isNotEmpty &&
            await File(knownAvatarPath).exists()) {
          final relPath = '$id/stages/${stage.id}/avatar.png';
          final dest = File(path.join(userPresetsDir.path, relPath));
          await dest.parent.create(recursive: true);
          await File(knownAvatarPath).copy(dest.path);
          copiedAvatarFile = 'stages/${stage.id}/avatar.png';
          stageAvatarPaths[stage.id] = dest.path;
        } else if (!source.isUserPreset && stage.hasAvatarFile) {
          try {
            final data = await _assetBundle.load(
              'assets/prompt/${stage.avatarFile}',
            );
            final bytes = data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
            final normalized = await AvatarService.normalizePng(bytes);
            final relPath = '$id/stages/${stage.id}/avatar.png';
            final dest = File(path.join(userPresetsDir.path, relPath));
            await dest.parent.create(recursive: true);
            await dest.writeAsBytes(normalized, flush: true);
            copiedAvatarFile = 'stages/${stage.id}/avatar.png';
            stageAvatarPaths[stage.id] = dest.path;
          } catch (_) {
            // Optional built-in stage avatar missing.
          }
        }

        String? copiedIllustrationFile;
        final knownIllustrationPath = source.stageIllustrationPaths[stage.id];
        if (knownIllustrationPath != null &&
            knownIllustrationPath.isNotEmpty &&
            await File(knownIllustrationPath).exists()) {
          final relPath = '$id/stages/${stage.id}/illustration.png';
          final dest = File(path.join(userPresetsDir.path, relPath));
          await dest.parent.create(recursive: true);
          await File(knownIllustrationPath).copy(dest.path);
          copiedIllustrationFile = 'stages/${stage.id}/illustration.png';
          stageIllustrationPaths[stage.id] = dest.path;
        } else if (!source.isUserPreset && stage.hasIllustrationFile) {
          try {
            final data = await _assetBundle.load(
              'assets/prompt/${stage.illustrationFile}',
            );
            final bytes = data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
            final normalized = await AvatarService.normalizeIllustration(bytes);
            final relPath = '$id/stages/${stage.id}/illustration.png';
            final dest = File(path.join(userPresetsDir.path, relPath));
            await dest.parent.create(recursive: true);
            await dest.writeAsBytes(normalized, flush: true);
            copiedIllustrationFile = 'stages/${stage.id}/illustration.png';
            stageIllustrationPaths[stage.id] = dest.path;
          } catch (_) {
            // Optional built-in stage illustration missing.
          }
        }

        copiedStages.add(
          stage.copyWith(
            avatarFile: copiedAvatarFile,
            clearAvatarFile: copiedAvatarFile == null,
            illustrationFile: copiedIllustrationFile,
            clearIllustrationFile: copiedIllustrationFile == null,
          ),
        );
      }
      growthConfig = growthConfig.copyWith(stages: copiedStages);
      growthFileName = '$id.growth.json';
      await File(path.join(userPresetsDir.path, growthFileName))
          .writeAsString(jsonEncode(growthConfig.toJson()));
    }

    final now = DateTime.now();
    final preset = PromptPreset(
      id: id,
      name: name,
      description: source.description,
      author: source.author,
      version: source.version,
      promptFile: fileName,
      icon: source.icon,
      worldInfoFile: worldInfoFileName,
      worldInfo: worldInfo,
      growthFile: growthFileName,
      growthConfig: growthConfig,
      avatarFile: avatarFileName,
      avatarPath: avatarFileName == null
          ? null
          : path.join(userPresetsDir.path, avatarFileName),
      illustrationFile: illustrationFileName,
      illustrationPath: illustrationFileName == null
          ? null
          : path.join(userPresetsDir.path, illustrationFileName),
      stageAvatarPaths: stageAvatarPaths,
      stageIllustrationPaths: stageIllustrationPaths,
      isUserPreset: true,
      contentHash:
          source.contentHash ??
          _combinedContentHash(
            normalizePresetContent(content),
            worldInfo,
            growthConfig,
          ),
      language: source.language,
      tags: source.tags,
      createdAt: now,
      updatedAt: now,
    );

    await _serializedUserPresetsMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      currentPresets.add(preset);
      await _saveUserPresets(currentPresets);
    });
    return preset;
  }

  /// 删除用户预设
  Future<void> deleteUserPreset(String id) async {
    await _serializedUserPresetsMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      final presetToDelete = currentPresets.firstWhere(
        (preset) => preset.id == id,
      );

      // 删除关联的XML文件
      final fileName = presetToDelete.promptFile;
      if (fileName != null && fileName.isNotEmpty) {
        final safePath = _sanitizePromptFile(fileName);
        if (safePath != null) {
          final userPresetsDir = await _getUserPresetsDirectory();
          final fullPath = path.join(userPresetsDir.path, safePath);
          if (await PathUtils.isPathWithinDirectory(
            fullPath,
            userPresetsDir.path,
          )) {
            final xmlFile = File(fullPath);
            if (await xmlFile.exists()) {
              await xmlFile.delete();
            }
          }
        }
      }

      // 删除关联的头像文件
      final avatarFileName = presetToDelete.avatarFile;
      if (avatarFileName != null && avatarFileName.isNotEmpty) {
        final safePath = _sanitizePromptFile(avatarFileName);
        if (safePath != null) {
          final userPresetsDir = await _getUserPresetsDirectory();
          final fullPath = path.join(userPresetsDir.path, safePath);
          if (await PathUtils.isPathWithinDirectory(
            fullPath,
            userPresetsDir.path,
          )) {
            final avatarFile = File(fullPath);
            if (await avatarFile.exists()) {
              await avatarFile.delete();
            }
          }
        }
      }

      // 删除关联的立绘文件
      final illustrationFileName = presetToDelete.illustrationFile;
      if (illustrationFileName != null && illustrationFileName.isNotEmpty) {
        final safePath = _sanitizePromptFile(illustrationFileName);
        if (safePath != null) {
          final userPresetsDir = await _getUserPresetsDirectory();
          final fullPath = path.join(userPresetsDir.path, safePath);
          if (await PathUtils.isPathWithinDirectory(
            fullPath,
            userPresetsDir.path,
          )) {
            final illustrationFile = File(fullPath);
            if (await illustrationFile.exists()) {
              await illustrationFile.delete();
            }
          }
        }
      }

      // 删除扁平布局的世界书文件。
      final worldInfoFileName = presetToDelete.worldInfoFile;
      if (worldInfoFileName != null && worldInfoFileName.isNotEmpty) {
        final safePath = _sanitizePromptFile(worldInfoFileName);
        if (safePath != null) {
          final userPresetsDir = await _getUserPresetsDirectory();
          final fullPath = path.join(userPresetsDir.path, safePath);
          if (await PathUtils.isPathWithinDirectory(
            fullPath,
            userPresetsDir.path,
          )) {
            final worldInfoFile = File(fullPath);
            if (await worldInfoFile.exists()) {
              await worldInfoFile.delete();
            }
          }
        }
      }

      // 删除扁平布局的成长配置文件。
      final growthFileName = presetToDelete.growthFile;
      if (growthFileName != null && growthFileName.isNotEmpty) {
        final safePath = _sanitizePromptFile(growthFileName);
        if (safePath != null) {
          final userPresetsDir = await _getUserPresetsDirectory();
          final fullPath = path.join(userPresetsDir.path, safePath);
          if (await PathUtils.isPathWithinDirectory(
            fullPath,
            userPresetsDir.path,
          )) {
            final growthFile = File(fullPath);
            if (await growthFile.exists()) {
              await growthFile.delete();
            }
          }
        }
      }

      // 删除角色卡归档使用的子目录（XML、世界书、头像等）。
      try {
        final safeId = path.basename(id);
        if (safeId == id && RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(safeId)) {
          final userPresetsDir = await _getUserPresetsDirectory();
          final presetDir = Directory(path.join(userPresetsDir.path, safeId));
          if (await PathUtils.isPathWithinDirectory(
                presetDir.path,
                userPresetsDir.path,
              ) &&
              await presetDir.exists()) {
            await presetDir.delete(recursive: true);
          }
        }
      } catch (_) {
        // 目录清理失败不应阻止预设删除。
      }

      // 从列表中移除
      currentPresets.removeWhere((preset) => preset.id == id);
      await _saveUserPresets(currentPresets);
    });
  }

  /*
   * 从JSON文件加载内置预设提示词列表。
   *
   * 先沿语言回退链找元数据文件，再用同一个语言解析角色卡正文；
   * 正文缺失时继续沿链回退，避免文言或小语种界面完全没有内置角色。
   */
  Future<PresetLoadResult> _loadBuiltInPresets() async {
    final locale = await _settingsService.getLocale();
    final chain = localeFallbackChain(locale);

    for (final metadataLocale in chain) {
      try {
        final presetsPath = _getPresetsPath(metadataLocale);
        final String jsonString = await _assetBundle.loadString(presetsPath);
        final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
        final List<PromptPreset> presets = jsonList
            .map(
              (item) => PromptPreset.fromJson(
                item as Map<String, dynamic>,
                legacySystemPromptAsFile: true,
              ),
            )
            .toList();

        final cardChain = localeFallbackChain(metadataLocale);
        final issues = <PresetLoadIssue>[];
        final List<PromptPreset> processedPresets = [];
        for (final preset in presets) {
          final worldInfoResult = await _loadWorldInfo(
            preset,
            locale: metadataLocale,
          );
          if (preset.hasWorldInfoFile && worldInfoResult.info == null) {
            issues.add(
              PresetLoadIssue(
                type: PresetIssueType.worldInfoInvalid,
                presetId: preset.id,
                message: worldInfoResult.error ?? preset.worldInfoFile!,
              ),
            );
          }

          final growthResult = await _loadGrowthConfig(
            preset,
            locale: metadataLocale,
          );
          if (preset.hasGrowthFile && growthResult.config == null) {
            issues.add(
              PresetLoadIssue(
                type: PresetIssueType.growthInvalid,
                presetId: preset.id,
                message: growthResult.error ?? preset.growthFile!,
              ),
            );
          }

          if (!preset.hasPromptFile) {
            // 内联正文：直接使用，不再尝试按路径加载。
            processedPresets.add(
              preset.copyWith(
                worldInfo: worldInfoResult.info,
                growthConfig: growthResult.config,
              ),
            );
            continue;
          }

          final rawPromptFile = preset.promptFile!.trim();
          String cardContent = '';
          for (final cardLocale in cardChain) {
            cardContent = await _loadFileContent(
              _cardPathForLocale(rawPromptFile, cardLocale),
            );
            if (cardContent.isNotEmpty) break;
          }
          if (cardContent.isEmpty && rawPromptFile.isNotEmpty) {
            issues.add(
              PresetLoadIssue(
                type: PresetIssueType.cardFileMissing,
                presetId: preset.id,
                message: rawPromptFile,
              ),
            );
          }

          processedPresets.add(
            preset.copyWith(
              systemPrompt: cardContent,
              promptFile: rawPromptFile,
              isBroken: cardContent.isEmpty,
              brokenReason: cardContent.isEmpty ? rawPromptFile : null,
              worldInfo: worldInfoResult.info,
              growthConfig: growthResult.config,
            ),
          );
        }

        return PresetLoadResult(presets: processedPresets, issues: issues);
      } catch (_) {
        // 元数据文件缺失或损坏，继续尝试回退链中的下一个语言。
      }
    }

    return PresetLoadResult(
      presets: const [],
      issues: [
        PresetLoadIssue(
          type: PresetIssueType.builtInMetaMissing,
          message: chain.join(', '),
        ),
      ],
    );
  }

  /// 从JSON文件加载预设提示词列表（包含内置和用户预设）
  Future<PresetLoadResult> loadPresets() async {
    final builtIn = await _loadBuiltInPresets();
    final user = await loadUserPresets();
    return PresetLoadResult(
      presets: [...builtIn.presets, ...user.presets],
      issues: [...builtIn.issues, ...user.issues],
    );
  }

  /// 根据ID查找预设提示词
  Future<PromptPreset?> findPresetById(String id) async {
    final presets = (await loadPresets()).presets;
    try {
      return presets.firstWhere((preset) => preset.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 获取默认预设提示词（第一个）
  Future<PromptPreset?> getDefaultPreset() async {
    final presets = (await loadPresets()).presets;
    return presets.isNotEmpty ? presets.first : null;
  }
}

class _UserFileLoadResult {
  const _UserFileLoadResult({required this.content, required this.exists});

  final String content;
  final bool exists;
}

class _WorldInfoLoadResult {
  const _WorldInfoLoadResult({required this.info, required this.error});

  final WorldInfo? info;
  final String? error;
}

class _GrowthLoadResult {
  const _GrowthLoadResult({required this.config, required this.error});

  final CharacterGrowthConfig? config;
  final String? error;
}

class _CharacterMeta {
  const _CharacterMeta({
    this.name,
    this.description,
    this.author,
    this.version,
    this.language,
    this.tags = const [],
    this.icon,
  });

  final String? name;
  final String? description;
  final String? author;
  final String? version;
  final String? language;
  final List<String> tags;
  final String? icon;
}

class _LegacyBackground {
  const _LegacyBackground({required this.background, required this.xml});

  final String background;
  final String xml;
}

class _ParsedCharacterArchive {
  const _ParsedCharacterArchive({
    required this.validation,
    required this.meta,
    required this.worldInfo,
    required this.worldInfoJson,
    required this.growthConfig,
    required this.growthJson,
    required this.avatarBytes,
    required this.illustrationBytes,
    required this.stageAvatarBytes,
    required this.stageIllustrationBytes,
    required this.worldInfoInvalid,
    required this.growthInvalid,
    required this.avatarInvalid,
    required this.illustrationInvalid,
    required this.stageImagesInvalid,
  });

  final PresetValidationResult validation;
  final _CharacterMeta meta;
  final WorldInfo? worldInfo;
  final String? worldInfoJson;
  final CharacterGrowthConfig? growthConfig;
  final String? growthJson;
  final Uint8List? avatarBytes;
  final Uint8List? illustrationBytes;
  final Map<String, Uint8List> stageAvatarBytes;
  final Map<String, Uint8List> stageIllustrationBytes;
  final bool worldInfoInvalid;
  final bool growthInvalid;
  final bool avatarInvalid;
  final bool illustrationInvalid;
  final bool stageImagesInvalid;
}

String? _optionalTrimmed(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// 供原生角色卡工作室直接载入编辑的 .lumenflow 解析载荷。
class StudioArchiveImportPayload {
  const StudioArchiveImportPayload({
    required this.xml,
    required this.name,
    required this.description,
    required this.author,
    required this.version,
    required this.icon,
    this.language,
    this.tags = const [],
    this.worldInfo,
    this.growthConfig,
    this.avatarBytes,
    this.illustrationBytes,
    this.stageAvatarBytes = const {},
    this.stageIllustrationBytes = const {},
  });

  final String xml;
  final String name;
  final String description;
  final String author;
  final String version;
  final String icon;
  final String? language;
  final List<String> tags;
  final WorldInfo? worldInfo;
  final CharacterGrowthConfig? growthConfig;
  final Uint8List? avatarBytes;
  final Uint8List? illustrationBytes;
  final Map<String, Uint8List> stageAvatarBytes;
  final Map<String, Uint8List> stageIllustrationBytes;
}
