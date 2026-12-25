import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;

import '../models/character_growth.dart';
import '../models/preset_import_result.dart';
import '../models/preset_load_result.dart';
import '../models/prompt_preset.dart';
import '../models/world_info.dart';
import '../utils/path_utils.dart';
import '../utils/preset_illustration.dart';
import 'avatar_service.dart';
import 'lumenflow_archive.dart';
import 'prompt/character_card_archive_codec.dart';
import 'prompt/preset_media_store.dart';
import 'prompt/preset_validation_helper.dart';
import 'prompt/studio_character_saver.dart';
import 'settings_service.dart';
import 'world_info_service.dart';

export 'prompt/character_card_archive_codec.dart'
    show CharacterCardArchivePreview, StudioArchiveImportPayload;

/// 预设提示词与角色卡服务（保持对外 API 兼容，内部按职责拆分至 `lib/services/prompt/`）。
///
/// 子模块结构：
/// - `PresetValidationHelper`：XML/TXT 校验、规范化、路径安全过滤与哈希计算
/// - `PresetMediaStore`：用户预设目录读写、图片规范化、沙盒校验、索引原子写与备份轮转
/// - `CharacterCardArchiveCodec`：v2 `.lumenflow` 角色卡归档解析、预览与打包导出
/// - `StudioCharacterSaver`：原生角色卡工作室保存与阶段差分图同步
class PromptService {
  PromptService({
    SettingsService? settingsService,
    AssetBundle? assetBundle,
    Future<Directory> Function()? appDataDirectoryProvider,
    Future<String?> Function(File)? backupUserPresets,
  }) : _settingsService = settingsService ?? SettingsService(),
       _assetBundle = assetBundle ?? rootBundle,
       _mediaStore = PresetMediaStore(
         appDataDirectoryProvider:
             appDataDirectoryProvider ?? PathUtils.getAppDataDirectory,
         backupOverride: backupUserPresets,
       );

  final SettingsService _settingsService;
  final AssetBundle _assetBundle;
  final PresetMediaStore _mediaStore;

  late final CharacterCardArchiveCodec _archiveCodec =
      CharacterCardArchiveCodec(
        assetBundle: _assetBundle,
        mediaStore: _mediaStore,
      );

  late final StudioCharacterSaver _studioSaver = StudioCharacterSaver(
    mediaStore: _mediaStore,
  );

  /// 角色卡文件大小上限（200 KB）。
  static const int maxPresetFileBytes =
      PresetValidationHelper.maxPresetFileBytes;

  /// 规范化角色卡正文：统一换行并去掉首尾空白。
  static String normalizePresetContent(String content) =>
      PresetValidationHelper.normalizePresetContent(content);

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

  String _getPresetsPath(String locale) => 'assets/prompt/presets-$locale.json';

  // 加载内置文本资产（仅允许相对路径，备用直读严格收口至 assets/prompt 目录内）
  Future<String> _loadFileContent(String filePath) async {
    final safePath = PresetValidationHelper.sanitizeRelativePath(filePath);
    if (safePath == null) return '';
    try {
      return await _assetBundle.loadString('assets/prompt/$safePath');
    } catch (_) {
      try {
        final baseDir = path.join(Directory.current.path, 'assets', 'prompt');
        final directPath = path.join(baseDir, safePath);
        if (!await PathUtils.isPathWithinDirectory(directPath, baseDir)) {
          return '';
        }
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

  // ===========================================================================
  // 世界书与成长配置加载
  // ===========================================================================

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
      content = await _mediaStore.loadUserTextIfExists(rawPath);
    } else {
      final effectiveLocale = locale ?? await _settingsService.getLocale();
      content = await _loadBuiltInAuxiliaryText(rawPath, effectiveLocale);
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
      content = await _mediaStore.loadUserTextIfExists(rawPath);
    } else {
      final effectiveLocale = locale ?? await _settingsService.getLocale();
      content = await _loadBuiltInAuxiliaryText(rawPath, effectiveLocale);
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

  Future<String?> _loadBuiltInAuxiliaryText(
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
      final safePath = PresetValidationHelper.sanitizeRelativePath(candidate);
      if (safePath == null) continue;
      final content = await _loadFileContent(safePath);
      if (content.trim().isNotEmpty) {
        return content;
      }
    }
    return null;
  }

  // ===========================================================================
  // 加载内置与用户预设
  // ===========================================================================

  /// 加载用户预设列表，并在读取旧格式后迁移到 schema v2。
  Future<PresetLoadResult> loadUserPresets() async {
    final issues = <PresetLoadIssue>[];
    File? userPresetsFile;
    try {
      userPresetsFile = await _mediaStore.getUserPresetsFile();
      if (!await userPresetsFile.exists()) {
        return const PresetLoadResult(presets: []);
      }
      final jsonString = await userPresetsFile.readAsString();
      final decoded = jsonDecode(jsonString);

      late final List<dynamic> jsonList;
      var needsMigration = false;
      if (decoded is List) {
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

      final processedPresets = <PromptPreset>[];
      for (final preset in presets) {
        final worldInfoResult = await _loadWorldInfo(preset);
        final growthResult = await _loadGrowthConfig(preset);
        final avatarPath = await _mediaStore.resolveUserImagePath(
          preset.avatarFile,
        );
        final illustrationPath = await _mediaStore.resolveUserImagePath(
          preset.illustrationFile,
        );
        final stageImages = await _mediaStore.resolveUserStageImages(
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
        final safePromptFile = PresetValidationHelper.sanitizeRelativePath(
          rawPromptFile,
        );
        final fileResult = safePromptFile == null
            ? const UserPresetFileLoadResult(content: '', exists: true)
            : await _mediaStore.loadUserFileContent(safePromptFile);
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

        processedPresets.add(
          preset.copyWith(
            systemPrompt: loaded ? fileResult.content : '',
            isBroken: !loaded,
            brokenReason: loaded ? null : rawPromptFile,
            clearBrokenReason: loaded,
            worldInfo: worldInfoResult.info,
            growthConfig: growthResult.config,
            avatarPath: avatarPath,
            illustrationPath: illustrationPath,
            stageAvatarPaths: stageImages.avatars,
            stageIllustrationPaths: stageImages.illustrations,
          ),
        );
      }

      if (needsMigration && !hasInvalidEntries) {
        await PresetMediaStore.runSerializedMutation(() async {
          final liveFile = await _mediaStore.getUserPresetsFile();
          if (!await liveFile.exists()) return;
          final liveRaw = await liveFile.readAsString();
          final liveDecoded = jsonDecode(liveRaw);
          final stillNeedsMigration =
              liveDecoded is List ||
              (liveDecoded is Map &&
                  liveDecoded['presets'] is List &&
                  (liveDecoded['schema_version'] is! int ||
                      (liveDecoded['schema_version'] as int) < 2));
          if (!stillNeedsMigration) return;

          final backupName = await _mediaStore.backupUserPresets(liveFile);
          if (backupName == null) {
            issues.add(
              const PresetLoadIssue(
                type: PresetIssueType.userMigrationBackupFailed,
                message: 'backup failed; migration skipped',
              ),
            );
          } else {
            try {
              await _mediaStore.saveUserPresets(presets);
            } catch (error) {
              issues.add(
                PresetLoadIssue(
                  type: PresetIssueType.userJsonWriteFailed,
                  message: error.toString(),
                ),
              );
            }
          }
        });
      }

      return PresetLoadResult(presets: processedPresets, issues: issues);
    } catch (e) {
      String? backupName;
      if (userPresetsFile != null && await userPresetsFile.exists()) {
        backupName = await _mediaStore.backupUserPresets(userPresetsFile);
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

  Future<PresetLoadResult> _loadBuiltInPresets() async {
    final locale = await _settingsService.getLocale();
    final chain = localeFallbackChain(locale);

    for (final metadataLocale in chain) {
      try {
        final presetsPath = _getPresetsPath(metadataLocale);
        final jsonString = await _assetBundle.loadString(presetsPath);
        final jsonList = jsonDecode(jsonString) as List<dynamic>;
        final presets = jsonList
            .map(
              (item) => PromptPreset.fromJson(
                item as Map<String, dynamic>,
                legacySystemPromptAsFile: true,
              ),
            )
            .toList();

        final cardChain = localeFallbackChain(metadataLocale);
        final issues = <PresetLoadIssue>[];
        final processedPresets = <PromptPreset>[];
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
            processedPresets.add(
              preset.copyWith(
                worldInfo: worldInfoResult.info,
                growthConfig: growthResult.config,
              ),
            );
            continue;
          }

          final rawPromptFile = preset.promptFile!.trim();
          var cardContent = '';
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
              clearBrokenReason: cardContent.isNotEmpty,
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

  /// 加载全部预设（包含内置和用户预设）。
  Future<PresetLoadResult> loadPresets() async {
    final builtIn = await _loadBuiltInPresets();
    final user = await loadUserPresets();
    return PresetLoadResult(
      presets: [...builtIn.presets, ...user.presets],
      issues: [...builtIn.issues, ...user.issues],
    );
  }

  Future<PromptPreset?> findPresetById(String id) async {
    final presets = (await loadPresets()).presets;
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  Future<PromptPreset?> getDefaultPreset() async {
    final presets = (await loadPresets()).presets;
    return presets.isNotEmpty ? presets.first : null;
  }

  /// 查找内容哈希相同的预设。旧预设没有 content_hash 时按正文 + 世界书 + 成长配置联合计算。
  Future<PromptPreset?> findPresetByContentHash(String contentHash) async {
    final presets = (await loadPresets()).presets;
    for (final preset in presets) {
      final hash =
          preset.contentHash ??
          PresetValidationHelper.combinedContentHash(
            normalizePresetContent(preset.systemPrompt),
            preset.worldInfo,
            preset.growthConfig,
          );
      if (hash == contentHash) return preset;
    }
    return null;
  }

  // ===========================================================================
  // 校验、导入、导出与角色卡归档委派
  // ===========================================================================

  Future<PresetValidationResult> validatePresetFile(File file) =>
      PresetValidationHelper.validateXmlFile(file);

  Future<PresetValidationResult> validateTextFile(File file) =>
      PresetValidationHelper.validateTextFile(file);

  Future<CharacterCardArchivePreview> inspectCharacterCardArchive(
    Uint8List bytes,
  ) => _archiveCodec.inspectArchive(bytes);

  Future<StudioArchiveImportPayload> loadCharacterArchiveForStudio(
    Uint8List bytes, {
    String? fallbackName,
  }) => _archiveCodec.loadForStudio(bytes, fallbackName: fallbackName);

  Future<List<int>> exportCharacterCardArchive(PromptPreset preset) =>
      _archiveCodec.exportPresetArchive(
        preset,
        loadBuiltInFileContent: _loadFileContent,
        loadWorldInfo: loadWorldInfoForPreset,
        loadGrowthConfig: loadGrowthConfigForPreset,
      );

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
  }) => _archiveCodec.buildArchiveBytes(
    name: name,
    xml: xml,
    meta: meta,
    worldInfo: worldInfo,
    growthConfig: growthConfig,
    avatarBytes: avatarBytes,
    illustrationBytes: illustrationBytes,
    stageAvatarFiles: stageAvatarFiles,
    stageIllustrationFiles: stageIllustrationFiles,
    language: language,
  );

  /// 导入 XML 文件作为用户预设。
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
      final legacy = PresetValidationHelper.extractLegacyBackground(
        validation.content,
      );
      if (legacy != null) {
        worldInfo = WorldInfo(
          name:
              PresetValidationHelper.firstNonEmpty([
                name,
                validation.extractedName,
              ]) ??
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
          contentHash: PresetValidationHelper.combinedContentHash(
            legacy.xml,
            worldInfo,
          ),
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

  /// 从 v2 角色卡 `.lumenflow` 归档导入角色卡。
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
    final parsed = await _archiveCodec.parseArchive(bytes, fallbackName: name);
    final meta = parsed.meta;
    final resolvedLanguage = language != null
        ? (language.trim().isEmpty ? null : language.trim())
        : meta.language;

    return _persistImportedPreset(
      sourceName: 'character.xml',
      validation: parsed.validation,
      extension: 'xml',
      name:
          PresetValidationHelper.firstNonEmpty([
            name,
            meta.name,
            parsed.validation.extractedName,
          ]) ??
          'Character',
      description: description ?? meta.description ?? '用户导入的预设',
      author: author ?? meta.author ?? '用户',
      version:
          PresetValidationHelper.firstNonEmpty([version, meta.version]) ??
          'v1.0',
      icon:
          PresetValidationHelper.firstNonEmpty([icon, meta.icon]) ??
          'person.fill',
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

    final id = PresetMediaStore.nextUserPresetId();
    final userPresetsDir = await _mediaStore.getUserPresetsDirectory();
    final fileName = useCharacterDirectory
        ? '$id/character.xml'
        : '$id.$extension';
    await _mediaStore.writeUserRelativeText(
      userPresetsDir,
      fileName,
      validation.content,
    );

    String? worldInfoFileName;
    if (worldInfoJson != null) {
      worldInfoFileName = useCharacterDirectory
          ? '$id/world_info.json'
          : '$id.world_info.json';
      await _mediaStore.writeUserRelativeText(
        userPresetsDir,
        worldInfoFileName,
        worldInfoJson,
      );
    }

    String? growthFileName;
    if (growthJson != null) {
      growthFileName = useCharacterDirectory
          ? '$id/growth.json'
          : '$id.growth.json';
      await _mediaStore.writeUserRelativeText(
        userPresetsDir,
        growthFileName,
        growthJson,
      );
    }

    final stageAvatarPaths = <String, String>{};
    for (final entry in stageAvatarBytes.entries) {
      if (!PresetValidationHelper.isSafePresetId(entry.key)) continue;
      final dest = await _mediaStore.writeUserRelativeBytes(
        userPresetsDir,
        '$id/stages/${entry.key}/avatar.png',
        entry.value,
      );
      stageAvatarPaths[entry.key] = dest.path;
    }

    final stageIllustrationPaths = <String, String>{};
    for (final entry in stageIllustrationBytes.entries) {
      if (!PresetValidationHelper.isSafePresetId(entry.key)) continue;
      final dest = await _mediaStore.writeUserRelativeBytes(
        userPresetsDir,
        '$id/stages/${entry.key}/illustration.png',
        entry.value,
      );
      stageIllustrationPaths[entry.key] = dest.path;
    }

    final avatarFileName = avatarBytes == null
        ? null
        : await _mediaStore.storePresetAvatar(
            id: id,
            bytes: avatarBytes,
            userPresetsDir: userPresetsDir,
            useCharacterDirectory: useCharacterDirectory,
          );
    final illustrationFileName = illustrationBytes == null
        ? null
        : await _mediaStore.storePresetIllustration(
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
      systemPrompt: validation.content,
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

    await PresetMediaStore.runSerializedMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      currentPresets.add(preset);
      await _mediaStore.saveUserPresets(currentPresets);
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

    final id = PresetMediaStore.nextUserPresetId();
    final extension = normalized.contains('<system_instruction')
        ? 'xml'
        : 'txt';
    final fileName = '$id.$extension';
    final userPresetsDir = await _mediaStore.getUserPresetsDirectory();
    await _mediaStore.writeUserRelativeText(
      userPresetsDir,
      fileName,
      normalized,
    );

    final now = DateTime.now();
    final preset = PromptPreset(
      id: id,
      name: name,
      description: '',
      author: author ?? '',
      version: version ?? 'v1.0',
      systemPrompt: normalized,
      promptFile: fileName,
      icon: 'person.fill',
      isUserPreset: true,
      // 始终以规范化正文重算 SHA-256，防止外部归档伪造 content_hash 污染去重索引。
      contentHash: sha256.convert(normalizedBytes).toString(),
      createdAt: now,
      updatedAt: now,
    );

    await PresetMediaStore.runSerializedMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      currentPresets.add(preset);
      await _mediaStore.saveUserPresets(currentPresets);
    });
    return preset;
  }

  // ===========================================================================
  // 更新、工作室保存、复制与删除
  // ===========================================================================

  /// 更新用户预设的元数据（正文仍由 promptFile 指向的文件提供）。
  Future<void> updateUserPreset(PromptPreset preset) async {
    await PresetMediaStore.runSerializedMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      final index = currentPresets.indexWhere((item) => item.id == preset.id);
      if (index < 0) {
        throw StateError('Preset not found: ${preset.id}');
      }
      currentPresets[index] = preset.copyWith(updatedAt: DateTime.now());
      await _mediaStore.saveUserPresets(currentPresets);
    });
  }

  /// 从原生角色卡工作室保存或更新用户角色卡。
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
  }) => _studioSaver.save(
    loadUserPresets: loadUserPresets,
    existingPresetId: existingPresetId,
    content: content,
    isXml: isXml,
    name: name,
    description: description,
    author: author,
    version: version,
    icon: icon,
    language: language,
    tags: tags,
    worldInfo: worldInfo,
    growthConfig: growthConfig,
    avatarBytes: avatarBytes,
    clearAvatar: clearAvatar,
    illustrationBytes: illustrationBytes,
    clearIllustration: clearIllustration,
    stageAvatarBytes: stageAvatarBytes,
    clearedStageAvatars: clearedStageAvatars,
    stageIllustrationBytes: stageIllustrationBytes,
    clearedStageIllustrations: clearedStageIllustrations,
  );

  /// 复制任意预设（含内置）为用户预设。
  Future<PromptPreset> duplicatePreset(
    PromptPreset source, {
    required String name,
  }) async {
    var content = source.systemPrompt.trim();
    if (content.isEmpty && source.promptFile != null) {
      if (source.isUserPreset) {
        final loaded = await _mediaStore.loadUserFileContent(
          source.promptFile!,
        );
        content = loaded.content.trim();
      } else {
        content = (await _loadFileContent(source.promptFile!)).trim();
      }
    }
    if (content.isEmpty) {
      throw StateError('Preset has no content: ${source.id}');
    }

    final id = PresetMediaStore.nextUserPresetId();
    final extension = source.promptFile?.toLowerCase().endsWith('.txt') ?? false
        ? 'txt'
        : 'xml';
    final fileName = '$id.$extension';
    final userPresetsDir = await _mediaStore.getUserPresetsDirectory();
    await _mediaStore.writeUserRelativeText(userPresetsDir, fileName, content);

    String? avatarFileName;
    final sourceAvatarPath = source.isUserPreset
        ? await _mediaStore.resolveUserImagePath(source.avatarFile)
        : null;
    if (sourceAvatarPath != null) {
      avatarFileName = '$id.avatar.png';
      await _mediaStore.writeUserRelativeBytes(
        userPresetsDir,
        avatarFileName,
        await File(sourceAvatarPath).readAsBytes(),
      );
    } else if (source.hasAvatarFile && !source.isUserPreset) {
      try {
        final safeAsset = PresetValidationHelper.sanitizeRelativePath(
          source.avatarFile!,
        );
        if (safeAsset != null) {
          final data = await _assetBundle.load('assets/prompt/$safeAsset');
          final bytes = data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
          avatarFileName = await _mediaStore.storePresetAvatar(
            id: id,
            bytes: bytes,
            userPresetsDir: userPresetsDir,
          );
        }
      } catch (_) {}
    }

    String? illustrationFileName;
    var sourceIllustrationBytes = source.isUserPreset
        ? await _mediaStore.readVerifiedUserImageBytes(source.illustrationPath)
        : null;
    if (sourceIllustrationBytes == null && source.isUserPreset) {
      final resolved = await _mediaStore.resolveUserImagePath(
        source.illustrationFile,
      );
      if (resolved != null) {
        sourceIllustrationBytes = await File(resolved).readAsBytes();
      }
    }
    if (sourceIllustrationBytes != null) {
      illustrationFileName = '$id.illustration.png';
      await _mediaStore.writeUserRelativeBytes(
        userPresetsDir,
        illustrationFileName,
        sourceIllustrationBytes,
      );
    } else if (source.hasIllustrationFile && !source.isUserPreset) {
      try {
        final assetPath = builtInIllustrationAssetPath(source);
        final safeAsset = assetPath == null
            ? null
            : PresetValidationHelper.sanitizeRelativePath(assetPath);
        if (safeAsset != null) {
          final data = await _assetBundle.load('assets/prompt/$safeAsset');
          final bytes = data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
          illustrationFileName = await _mediaStore.storePresetIllustration(
            id: id,
            bytes: bytes,
            userPresetsDir: userPresetsDir,
          );
        }
      } catch (_) {}
    }

    var worldInfo = source.worldInfo;
    if (worldInfo == null && source.hasWorldInfoFile) {
      worldInfo = await loadWorldInfoForPreset(source);
    }
    String? worldInfoFileName;
    if (worldInfo != null) {
      worldInfoFileName = '$id.world_info.json';
      await _mediaStore.writeUserRelativeText(
        userPresetsDir,
        worldInfoFileName,
        jsonEncode(worldInfo.toJson()),
      );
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
        String? copiedIllustrationFile;
        if (PresetValidationHelper.isSafePresetId(stage.id)) {
          final verifiedAvatar = await _mediaStore.readVerifiedUserImageBytes(
            source.stageAvatarPaths[stage.id],
          );
          if (verifiedAvatar != null) {
            final dest = await _mediaStore.writeUserRelativeBytes(
              userPresetsDir,
              '$id/stages/${stage.id}/avatar.png',
              verifiedAvatar,
            );
            copiedAvatarFile = 'stages/${stage.id}/avatar.png';
            stageAvatarPaths[stage.id] = dest.path;
          } else if (!source.isUserPreset && stage.hasAvatarFile) {
            try {
              final safeAsset = PresetValidationHelper.sanitizeRelativePath(
                stage.avatarFile!,
              );
              if (safeAsset != null) {
                final data = await _assetBundle.load(
                  'assets/prompt/$safeAsset',
                );
                final bytes = data.buffer.asUint8List(
                  data.offsetInBytes,
                  data.lengthInBytes,
                );
                final normalized = await AvatarService.normalizePng(bytes);
                final dest = await _mediaStore.writeUserRelativeBytes(
                  userPresetsDir,
                  '$id/stages/${stage.id}/avatar.png',
                  normalized,
                );
                copiedAvatarFile = 'stages/${stage.id}/avatar.png';
                stageAvatarPaths[stage.id] = dest.path;
              }
            } catch (_) {}
          }

          final verifiedIll = await _mediaStore.readVerifiedUserImageBytes(
            source.stageIllustrationPaths[stage.id],
          );
          if (verifiedIll != null) {
            final dest = await _mediaStore.writeUserRelativeBytes(
              userPresetsDir,
              '$id/stages/${stage.id}/illustration.png',
              verifiedIll,
            );
            copiedIllustrationFile = 'stages/${stage.id}/illustration.png';
            stageIllustrationPaths[stage.id] = dest.path;
          } else if (!source.isUserPreset && stage.hasIllustrationFile) {
            try {
              final safeAsset = PresetValidationHelper.sanitizeRelativePath(
                stage.illustrationFile!,
              );
              if (safeAsset != null) {
                final data = await _assetBundle.load(
                  'assets/prompt/$safeAsset',
                );
                final bytes = data.buffer.asUint8List(
                  data.offsetInBytes,
                  data.lengthInBytes,
                );
                final normalized = await AvatarService.normalizeIllustration(
                  bytes,
                );
                final dest = await _mediaStore.writeUserRelativeBytes(
                  userPresetsDir,
                  '$id/stages/${stage.id}/illustration.png',
                  normalized,
                );
                copiedIllustrationFile = 'stages/${stage.id}/illustration.png';
                stageIllustrationPaths[stage.id] = dest.path;
              }
            } catch (_) {}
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
      await _mediaStore.writeUserRelativeText(
        userPresetsDir,
        growthFileName,
        jsonEncode(growthConfig.toJson()),
      );
    }

    final now = DateTime.now();
    final preset = PromptPreset(
      id: id,
      name: name,
      description: source.description,
      author: source.author,
      version: source.version,
      systemPrompt: content,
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
          PresetValidationHelper.combinedContentHash(
            normalizePresetContent(content),
            worldInfo,
            growthConfig,
          ),
      language: source.language,
      tags: source.tags,
      createdAt: now,
      updatedAt: now,
    );

    await PresetMediaStore.runSerializedMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      currentPresets.add(preset);
      await _mediaStore.saveUserPresets(currentPresets);
    });
    return preset;
  }

  /// 删除用户预设及其所有关联磁盘文件。
  Future<void> deleteUserPreset(String id) async {
    await PresetMediaStore.runSerializedMutation(() async {
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      final presetToDelete = currentPresets.firstWhere(
        (preset) => preset.id == id,
      );
      await _mediaStore.deleteAllFilesForPreset(presetToDelete);
      currentPresets.removeWhere((preset) => preset.id == id);
      await _mediaStore.saveUserPresets(currentPresets);
    });
  }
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
