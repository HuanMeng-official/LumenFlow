import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;

import '../../models/character_growth.dart';
import '../../models/preset_import_result.dart';
import '../../models/preset_load_result.dart';
import '../../models/prompt_preset.dart';
import '../../models/world_info.dart';
import '../../utils/path_utils.dart';
import '../avatar_service.dart';
import 'preset_media_store.dart';
import 'preset_validation_helper.dart';

/// 负责原生角色卡工作室的保存/更新落盘逻辑（XML/TXT、世界书、成长系统、头像、立绘与阶段差分图）。
class StudioCharacterSaver {
  const StudioCharacterSaver({required this.mediaStore});

  final PresetMediaStore mediaStore;

  Future<PromptPreset> save({
    required Future<PresetLoadResult> Function() loadUserPresets,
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
      validation = PresetValidationHelper.validateXmlBytes(contentBytes);
    } else {
      final errors = <PresetValidationError>[
        if (content.trim().isEmpty) PresetValidationError.emptyFile,
        if (contentBytes.length > PresetValidationHelper.maxPresetFileBytes)
          PresetValidationError.fileTooLarge,
      ];
      final normalizedText = PresetValidationHelper.normalizePresetContent(
        content,
      );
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

    // 磁盘变更前预规范化全部待写入图片（含主头像、主立绘与阶段图），避免中途抛错导致磁盘半写状态。
    Uint8List? normalizedAvatarBytes;
    if (!clearAvatar && avatarBytes != null) {
      normalizedAvatarBytes = await AvatarService.normalizePng(
        avatarBytes,
        maxDimension: 1024,
        maxBytes: 2 * 1024 * 1024,
      );
    }

    Uint8List? normalizedIllustrationBytes;
    if (!clearIllustration && illustrationBytes != null) {
      normalizedIllustrationBytes = await AvatarService.normalizeIllustration(
        illustrationBytes,
      );
    }

    final normalizedStageAvatars = <String, Uint8List>{};
    final normalizedStageIllustrations = <String, Uint8List>{};
    if (validatedGrowth != null) {
      final activeStageIds = validatedGrowth.stages.map((s) => s.id).toSet();
      for (final entry in stageAvatarBytes.entries) {
        if (!activeStageIds.contains(entry.key) ||
            !PresetValidationHelper.isSafePresetId(entry.key)) {
          continue;
        }
        normalizedStageAvatars[entry.key] = await AvatarService.normalizePng(
          entry.value,
        );
      }
      for (final entry in stageIllustrationBytes.entries) {
        if (!activeStageIds.contains(entry.key) ||
            !PresetValidationHelper.isSafePresetId(entry.key)) {
          continue;
        }
        normalizedStageIllustrations[entry.key] =
            await AvatarService.normalizeIllustration(entry.value);
      }
    }

    return PresetMediaStore.runSerializedMutation(() async {
      final worldInfoToSave = effectiveWorldInfo;
      final growthToSave = validatedGrowth;
      final userPresetsDir = await mediaStore.getUserPresetsDirectory();
      final currentPresets = List<PromptPreset>.from(
        (await loadUserPresets()).presets,
      );
      final existingIndex = existingPresetId == null
          ? -1
          : currentPresets.indexWhere((item) => item.id == existingPresetId);
      final existing = existingIndex >= 0
          ? currentPresets[existingIndex]
          : null;

      final id = existing?.id ?? PresetMediaStore.nextUserPresetId();
      if (!PresetValidationHelper.isSafePresetId(id)) {
        throw FormatException('Unsafe preset id: $id');
      }
      final extension = isXml ? 'xml' : 'txt';
      final promptRelPath = '$id/character.$extension';
      await mediaStore.writeUserRelativeText(
        userPresetsDir,
        promptRelPath,
        validation.content,
      );

      // 若旧版使用的是扁平文件或不同扩展名，清理旧路径避免残留。
      await mediaStore.deleteOldRelativeFile(
        userPresetsDir,
        existing?.promptFile,
        promptRelPath,
      );

      // 世界书
      String? worldInfoFileName;
      if (worldInfoToSave != null) {
        worldInfoFileName = '$id/world_info.json';
        await mediaStore.writeUserRelativeText(
          userPresetsDir,
          worldInfoFileName,
          jsonEncode(worldInfoToSave.toJson()),
        );
      }
      await mediaStore.deleteOldRelativeFile(
        userPresetsDir,
        existing?.worldInfoFile,
        worldInfoFileName,
      );

      // 头像与立绘
      String? avatarFileName = existing?.avatarFile;
      if (clearAvatar) {
        await mediaStore.deleteOldRelativeFile(
          userPresetsDir,
          avatarFileName,
          null,
        );
        avatarFileName = null;
      } else if (normalizedAvatarBytes != null) {
        final stored = '$id/avatar.png';
        final dest = await mediaStore.writeUserRelativeBytes(
          userPresetsDir,
          stored,
          normalizedAvatarBytes,
        );
        await mediaStore.deleteOldRelativeFile(
          userPresetsDir,
          existing?.avatarFile,
          stored,
        );
        avatarFileName = stored;
        mediaStore.evictFileImage(dest.path);
      }

      String? illustrationFileName = existing?.illustrationFile;
      if (clearIllustration) {
        await mediaStore.deleteOldRelativeFile(
          userPresetsDir,
          illustrationFileName,
          null,
        );
        illustrationFileName = null;
      } else if (normalizedIllustrationBytes != null) {
        final stored = '$id/illustration.png';
        final dest = await mediaStore.writeUserRelativeBytes(
          userPresetsDir,
          stored,
          normalizedIllustrationBytes,
        );
        await mediaStore.deleteOldRelativeFile(
          userPresetsDir,
          existing?.illustrationFile,
          stored,
        );
        illustrationFileName = stored;
        mediaStore.evictFileImage(dest.path);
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

        if (await stagesRootDir.exists()) {
          await for (final entity in stagesRootDir.list(followLinks: false)) {
            if (entity is! Directory) continue;
            final dirStageId = path.basename(entity.path);
            if (!activeStageIds.contains(dirStageId) &&
                await PathUtils.isPathWithinDirectory(
                  entity.path,
                  stagesRootDir.path,
                )) {
              mediaStore.evictFileImage(path.join(entity.path, 'avatar.png'));
              mediaStore.evictFileImage(
                path.join(entity.path, 'illustration.png'),
              );
              await entity.delete(recursive: true);
            }
          }
        }

        for (final stageId in clearedStageAvatars) {
          if (!PresetValidationHelper.isSafePresetId(stageId)) continue;
          final target = File(
            path.join(userPresetsDir.path, '$id/stages/$stageId/avatar.png'),
          );
          if (await PathUtils.isPathWithinDirectory(
                target.path,
                stagesRootDir.path,
              ) &&
              await target.exists()) {
            mediaStore.evictFileImage(target.path);
            await target.delete();
          }
        }
        for (final stageId in clearedStageIllustrations) {
          if (!PresetValidationHelper.isSafePresetId(stageId)) continue;
          final target = File(
            path.join(
              userPresetsDir.path,
              '$id/stages/$stageId/illustration.png',
            ),
          );
          if (await PathUtils.isPathWithinDirectory(
                target.path,
                stagesRootDir.path,
              ) &&
              await target.exists()) {
            mediaStore.evictFileImage(target.path);
            await target.delete();
          }
        }

        for (final entry in normalizedStageAvatars.entries) {
          final dest = await mediaStore.writeUserRelativeBytes(
            userPresetsDir,
            '$id/stages/${entry.key}/avatar.png',
            entry.value,
          );
          mediaStore.evictFileImage(dest.path);
          stageAvatarPaths[entry.key] = dest.path;
        }

        for (final entry in normalizedStageIllustrations.entries) {
          final dest = await mediaStore.writeUserRelativeBytes(
            userPresetsDir,
            '$id/stages/${entry.key}/illustration.png',
            entry.value,
          );
          mediaStore.evictFileImage(dest.path);
          stageIllustrationPaths[entry.key] = dest.path;
        }

        final updatedStages = <GrowthStage>[];
        for (final stage in growthToSave.stages) {
          var hasAvatar = false;
          var hasIllustration = false;
          if (PresetValidationHelper.isSafePresetId(stage.id)) {
            final stageDir = Directory(
              path.join(userPresetsDir.path, '$id/stages/${stage.id}'),
            );
            if (await PathUtils.isPathWithinDirectory(
              stageDir.path,
              stagesRootDir.path,
            )) {
              final avatarDisk = File(path.join(stageDir.path, 'avatar.png'));
              hasAvatar =
                  stageAvatarPaths.containsKey(stage.id) ||
                  await avatarDisk.exists();
              if (hasAvatar) {
                stageAvatarPaths.putIfAbsent(stage.id, () => avatarDisk.path);
              }

              final illDisk = File(
                path.join(stageDir.path, 'illustration.png'),
              );
              hasIllustration =
                  stageIllustrationPaths.containsKey(stage.id) ||
                  await illDisk.exists();
              if (hasIllustration) {
                stageIllustrationPaths.putIfAbsent(
                  stage.id,
                  () => illDisk.path,
                );
              }

              if (!hasAvatar && !hasIllustration && await stageDir.exists()) {
                await stageDir.delete(recursive: true);
              }
            }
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
        await mediaStore.writeUserRelativeText(
          userPresetsDir,
          growthFileName,
          jsonEncode(normalizedGrowth.toJson()),
        );
      } else if (await stagesRootDir.exists()) {
        await for (final entity in stagesRootDir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is File) mediaStore.evictFileImage(entity.path);
        }
        await stagesRootDir.delete(recursive: true);
      }
      await mediaStore.deleteOldRelativeFile(
        userPresetsDir,
        existing?.growthFile,
        growthFileName,
      );

      final resolvedAvatarPath = avatarFileName == null
          ? null
          : await mediaStore.resolveUserImagePath(avatarFileName);
      final resolvedIllustrationPath = illustrationFileName == null
          ? null
          : await mediaStore.resolveUserImagePath(illustrationFileName);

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
        contentHash: PresetValidationHelper.combinedContentHash(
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
      await mediaStore.saveUserPresets(currentPresets);
      return saved;
    });
  }
}
