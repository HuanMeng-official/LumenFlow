import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';

import '../../models/character_growth.dart';
import '../../models/preset_import_result.dart';
import '../../models/prompt_preset.dart';
import '../../models/world_info.dart';
import '../../utils/preset_illustration.dart';
import '../avatar_service.dart';
import '../lumenflow_archive.dart';
import '../version_service.dart';
import '../world_info_service.dart';
import 'preset_media_store.dart';
import 'preset_validation_helper.dart';

/// 角色卡 `.lumenflow` 导入前的只读预览信息。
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
  final bool worldInfoInvalid;
  final bool growthInvalid;
  final bool avatarInvalid;
  final bool illustrationInvalid;
  final bool stageImagesInvalid;
}

/// 供原生角色卡工作室直接载入编辑的 `.lumenflow` 解析载荷。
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

class CharacterArchiveMeta {
  const CharacterArchiveMeta({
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

class ParsedCharacterArchive {
  const ParsedCharacterArchive({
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
  final CharacterArchiveMeta meta;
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

/// 负责 v2 角色卡 `.lumenflow` 归档的解析、预览与打包导出。
class CharacterCardArchiveCodec {
  const CharacterCardArchiveCodec({
    required this.assetBundle,
    required this.mediaStore,
  });

  final AssetBundle assetBundle;
  final PresetMediaStore mediaStore;

  Future<ParsedCharacterArchive> parseArchive(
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

    var validation = PresetValidationHelper.validateXmlBytes(
      Uint8List.fromList(xmlBytes),
    );
    final meta = _parseCharacterMeta(archive.files['character/meta.json']);

    LegacyBackgroundExtraction? legacy;
    if (validation.isValid) {
      legacy = PresetValidationHelper.extractLegacyBackground(
        validation.content,
      );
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
            PresetValidationHelper.firstNonEmpty([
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

    final combinedHash = PresetValidationHelper.combinedContentHash(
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
        final safeStageId = PresetValidationHelper.isSafePresetId(stage.id);

        if (safeStageId) {
          final safeStageAvatarRel = stage.hasAvatarFile
              ? PresetValidationHelper.sanitizeRelativePath(stage.avatarFile!)
              : null;
          final avatarCandidates = <String>[
            if (safeStageAvatarRel != null) 'character/$safeStageAvatarRel',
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

          final safeStageIllRel = stage.hasIllustrationFile
              ? PresetValidationHelper.sanitizeRelativePath(
                  stage.illustrationFile!,
                )
              : null;
          final illustrationCandidates = <String>[
            if (safeStageIllRel != null) 'character/$safeStageIllRel',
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
              normalizedIllustrationFile =
                  'stages/${stage.id}/illustration.png';
            } catch (error) {
              debugPrint('Ignoring invalid stage illustration ($key): $error');
              stageImagesInvalid = true;
            }
            break;
          }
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

    return ParsedCharacterArchive(
      validation: validation,
      meta: meta,
      worldInfo: worldInfo,
      worldInfoJson: worldInfo == null ? null : jsonEncode(worldInfo.toJson()),
      growthConfig: growthConfig,
      growthJson: growthConfig == null
          ? null
          : jsonEncode(growthConfig.toJson()),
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

  Future<CharacterCardArchivePreview> inspectArchive(Uint8List bytes) async {
    final parsed = await parseArchive(bytes);
    final meta = parsed.meta;
    return CharacterCardArchivePreview(
      validation: parsed.validation,
      name:
          PresetValidationHelper.firstNonEmpty([
            meta.name,
            parsed.validation.extractedName,
          ]) ??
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

  Future<StudioArchiveImportPayload> loadForStudio(
    Uint8List bytes, {
    String? fallbackName,
  }) async {
    final parsed = await parseArchive(bytes, fallbackName: fallbackName);
    if (!parsed.validation.isValid) {
      throw PresetValidationException(parsed.validation);
    }
    return StudioArchiveImportPayload(
      xml: parsed.validation.content,
      name:
          PresetValidationHelper.firstNonEmpty([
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

  Future<List<int>> exportPresetArchive(
    PromptPreset preset, {
    required Future<String> Function(String filePath) loadBuiltInFileContent,
    required Future<WorldInfo?> Function(PromptPreset preset) loadWorldInfo,
    required Future<CharacterGrowthConfig?> Function(PromptPreset preset)
    loadGrowthConfig,
  }) async {
    final promptFile = preset.promptFile;
    if (promptFile != null && promptFile.toLowerCase().endsWith('.txt')) {
      throw const FormatException('Not an XML character card');
    }

    var xml = preset.systemPrompt.trim();
    if (xml.isEmpty && promptFile != null) {
      if (preset.isUserPreset) {
        final loaded = await mediaStore.loadUserFileContent(promptFile);
        xml = loaded.content.trim();
      } else {
        xml = (await loadBuiltInFileContent(promptFile)).trim();
      }
    }
    if (xml.isEmpty || !xml.trimLeft().startsWith('<system_instruction')) {
      throw const FormatException('Character XML is missing');
    }

    var worldInfo = preset.worldInfo;
    if (worldInfo == null && preset.hasWorldInfoFile) {
      worldInfo = await loadWorldInfo(preset);
    }

    var growthConfig = preset.growthConfig;
    if (growthConfig == null && preset.hasGrowthFile) {
      growthConfig = await loadGrowthConfig(preset);
    }

    final stageAvatarFiles = <LumenflowArchiveFile>[];
    final stageIllustrationFiles = <LumenflowArchiveFile>[];
    if (growthConfig != null) {
      final normalizedStages = <GrowthStage>[];
      for (final stage in growthConfig.stages) {
        Uint8List? stageAvatarBytes;
        Uint8List? stageIllustrationBytes;
        if (PresetValidationHelper.isSafePresetId(stage.id)) {
          stageAvatarBytes = preset.isUserPreset
              ? await mediaStore.readVerifiedUserImageBytes(
                  preset.stageAvatarPaths[stage.id],
                )
              : null;
          if (stageAvatarBytes == null && preset.isUserPreset) {
            final candidates = <String>[
              if (stage.hasAvatarFile) ...[
                stage.avatarFile!,
                '${preset.id}/${stage.avatarFile!}',
              ],
              '${preset.id}/stages/${stage.id}/avatar.png',
            ];
            for (final candidate in candidates) {
              final resolved = await mediaStore.resolveUserImagePath(candidate);
              if (resolved != null) {
                stageAvatarBytes = await File(resolved).readAsBytes();
                break;
              }
            }
          } else if (stageAvatarBytes == null &&
              !preset.isUserPreset &&
              stage.hasAvatarFile) {
            stageAvatarBytes = await _loadBuiltInAssetBytes(stage.avatarFile!);
          }

          stageIllustrationBytes = preset.isUserPreset
              ? await mediaStore.readVerifiedUserImageBytes(
                  preset.stageIllustrationPaths[stage.id],
                )
              : null;
          if (stageIllustrationBytes == null && preset.isUserPreset) {
            final candidates = <String>[
              if (stage.hasIllustrationFile) ...[
                stage.illustrationFile!,
                '${preset.id}/${stage.illustrationFile!}',
              ],
              '${preset.id}/stages/${stage.id}/illustration.png',
            ];
            for (final candidate in candidates) {
              final resolved = await mediaStore.resolveUserImagePath(candidate);
              if (resolved != null) {
                stageIllustrationBytes = await File(resolved).readAsBytes();
                break;
              }
            }
          } else if (stageIllustrationBytes == null &&
              !preset.isUserPreset &&
              stage.hasIllustrationFile) {
            stageIllustrationBytes = await _loadBuiltInAssetBytes(
              stage.illustrationFile!,
            );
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

    var avatarBytes = preset.isUserPreset
        ? await mediaStore.readVerifiedUserImageBytes(preset.avatarPath)
        : null;
    if (avatarBytes == null && preset.hasAvatarFile) {
      if (preset.isUserPreset) {
        final resolved = await mediaStore.resolveUserImagePath(
          preset.avatarFile,
        );
        if (resolved != null) {
          avatarBytes = await File(resolved).readAsBytes();
        }
      } else {
        avatarBytes = await _loadBuiltInAssetBytes(preset.avatarFile!);
      }
    }

    var illustrationBytes = preset.isUserPreset
        ? await mediaStore.readVerifiedUserImageBytes(preset.illustrationPath)
        : null;
    if (illustrationBytes == null && preset.hasIllustrationFile) {
      if (preset.isUserPreset) {
        final resolved = await mediaStore.resolveUserImagePath(
          preset.illustrationFile,
        );
        if (resolved != null) {
          illustrationBytes = await File(resolved).readAsBytes();
        }
      } else {
        final assetPath = builtInIllustrationAssetPath(preset);
        if (assetPath != null) {
          illustrationBytes = await _loadBuiltInAssetBytes(assetPath);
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

    return buildArchiveBytes(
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

  /// 直接从工作室内存状态打包 v2 `.lumenflow` 归档（无需先保存到预设库）。
  Future<List<int>> buildArchiveBytes({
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

  Future<Uint8List?> _loadBuiltInAssetBytes(String relAssetPath) async {
    final safePath = PresetValidationHelper.sanitizeRelativePath(relAssetPath);
    if (safePath == null) return null;
    try {
      final data = await assetBundle.load('assets/prompt/$safePath');
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (_) {
      return null;
    }
  }

  CharacterArchiveMeta _parseCharacterMeta(List<int>? bytes) {
    if (bytes == null) return const CharacterArchiveMeta();
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map) return const CharacterArchiveMeta();
      final map = decoded.cast<String, dynamic>();
      if (map['_format'] != 'lumenflow_character_meta') {
        return const CharacterArchiveMeta();
      }
      if (map['_version'] != null && map['_version'] != 1) {
        return const CharacterArchiveMeta();
      }
      final rawTags = map['tags'];
      final tags = rawTags is List
          ? rawTags
                .whereType<String>()
                .where((tag) => tag.trim().isNotEmpty)
                .map((tag) => tag.trim())
                .toList(growable: false)
          : const <String>[];
      return CharacterArchiveMeta(
        name: PresetValidationHelper.optionalTrimmed(map['name']),
        description: PresetValidationHelper.optionalTrimmed(map['description']),
        author: PresetValidationHelper.optionalTrimmed(map['author']),
        version: PresetValidationHelper.optionalTrimmed(map['version']),
        language: PresetValidationHelper.optionalTrimmed(map['language']),
        tags: tags,
        icon: PresetValidationHelper.optionalTrimmed(map['icon']),
      );
    } catch (_) {
      return const CharacterArchiveMeta();
    }
  }
}
