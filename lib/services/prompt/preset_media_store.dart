import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/painting.dart' show FileImage;
import 'package:path/path.dart' as path;

import '../../models/character_growth.dart';
import '../../models/prompt_preset.dart';
import '../../utils/path_utils.dart';
import '../avatar_service.dart';
import 'preset_validation_helper.dart';

class UserPresetFileLoadResult {
  const UserPresetFileLoadResult({required this.content, required this.exists});

  final String content;
  final bool exists;
}

/// 负责用户预设目录内的文件读写、图片规范化存储、路径沙盒校验、索引原子写与备份轮转。
class PresetMediaStore {
  PresetMediaStore({
    required this.appDataDirectoryProvider,
    this.backupOverride,
  });

  final Future<Directory> Function() appDataDirectoryProvider;
  final Future<String?> Function(File)? backupOverride;

  static Future<void> _userPresetsLockTail = Future<void>.value();
  static final Object _mutationZoneKey = Object();
  static int _tmpFileCounter = 0;
  static int _lastGeneratedIdMicros = 0;

  /// 单调递增的用户预设 ID 生成器，避免 Windows 低精度时钟下短时间连续导入产生 ID 冲突。
  static String nextUserPresetId() {
    var micros = DateTime.now().microsecondsSinceEpoch;
    if (micros <= _lastGeneratedIdMicros) {
      micros = _lastGeneratedIdMicros + 1;
    }
    _lastGeneratedIdMicros = micros;
    return 'user_$micros';
  }

  /// 串行化 `user_presets.json` 的读改写，防止并发导入/保存/删除互相覆盖。
  /// 支持同一异步调用链内的可重入调用，避免嵌套触发迁移时死锁。
  static Future<T> runSerializedMutation<T>(Future<T> Function() action) {
    if (Zone.current[_mutationZoneKey] == true) {
      return action();
    }
    final completer = Completer<T>();
    final prev = _userPresetsLockTail;
    _userPresetsLockTail = prev.catchError((Object _) {}).then((_) async {
      try {
        final result = await runZoned(
          action,
          zoneValues: <Object, Object>{_mutationZoneKey: true},
        );
        completer.complete(result);
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<Directory> getUserPresetsDirectory() async {
    final appDataDir = await appDataDirectoryProvider();
    final userPresetsDir = Directory(
      path.join(appDataDir.path, 'user_prompts'),
    );
    if (!await userPresetsDir.exists()) {
      await userPresetsDir.create(recursive: true);
    }
    return userPresetsDir;
  }

  Future<File> getUserPresetsFile() async {
    final dir = await getUserPresetsDirectory();
    return File(path.join(dir.path, 'user_presets.json'));
  }

  /// 在用户预设目录沙盒内写入文本文件（拒绝路径穿越与符号链接逃逸）。
  Future<File> writeUserRelativeText(
    Directory userPresetsDir,
    String relativePath,
    String content,
  ) async {
    final safePath = PresetValidationHelper.sanitizeRelativePath(relativePath);
    if (safePath == null) {
      throw FormatException('Unsafe preset relative path: $relativePath');
    }
    final dest = File(path.join(userPresetsDir.path, safePath));
    if (!await PathUtils.isPathWithinDirectory(
      dest.path,
      userPresetsDir.path,
    )) {
      throw FormatException('Path escapes user_prompts: $relativePath');
    }
    await dest.parent.create(recursive: true);
    await dest.writeAsString(content);
    return dest;
  }

  /// 在用户预设目录沙盒内写入二进制文件。
  Future<File> writeUserRelativeBytes(
    Directory userPresetsDir,
    String relativePath,
    Uint8List bytes,
  ) async {
    final safePath = PresetValidationHelper.sanitizeRelativePath(relativePath);
    if (safePath == null) {
      throw FormatException('Unsafe preset relative path: $relativePath');
    }
    final dest = File(path.join(userPresetsDir.path, safePath));
    if (!await PathUtils.isPathWithinDirectory(
      dest.path,
      userPresetsDir.path,
    )) {
      throw FormatException('Path escapes user_prompts: $relativePath');
    }
    await dest.parent.create(recursive: true);
    await dest.writeAsBytes(bytes, flush: true);
    return dest;
  }

  /// 读取处于用户预设目录沙盒内的绝对路径图片字节（防止篡改路径造成任意本地文件读取）。
  Future<Uint8List?> readVerifiedUserImageBytes(String? absolutePath) async {
    if (absolutePath == null || absolutePath.trim().isEmpty) return null;
    try {
      final userPresetsDir = await getUserPresetsDirectory();
      if (!await PathUtils.isPathWithinDirectory(
        absolutePath,
        userPresetsDir.path,
      )) {
        return null;
      }
      final file = File(absolutePath);
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  Future<UserPresetFileLoadResult> loadUserFileContent(String filePath) async {
    final safePath = PresetValidationHelper.sanitizeRelativePath(filePath);
    if (safePath == null) {
      return const UserPresetFileLoadResult(content: '', exists: true);
    }
    try {
      final userPresetsDir = await getUserPresetsDirectory();
      final fullPath = path.join(userPresetsDir.path, safePath);
      if (!await PathUtils.isPathWithinDirectory(
        fullPath,
        userPresetsDir.path,
      )) {
        return const UserPresetFileLoadResult(content: '', exists: true);
      }
      final file = File(fullPath);
      if (!await file.exists()) {
        return const UserPresetFileLoadResult(content: '', exists: false);
      }
      return UserPresetFileLoadResult(
        content: await file.readAsString(),
        exists: true,
      );
    } catch (_) {
      return const UserPresetFileLoadResult(content: '', exists: true);
    }
  }

  Future<String?> loadUserTextIfExists(String rawPath) async {
    final loaded = await loadUserFileContent(rawPath);
    return loaded.exists && loaded.content.isNotEmpty ? loaded.content : null;
  }

  Future<String?> resolveUserImagePath(String? rawPath) async {
    if (rawPath == null || rawPath.trim().isEmpty) return null;
    final safePath = PresetValidationHelper.sanitizeRelativePath(rawPath);
    if (safePath == null) return null;
    try {
      final userPresetsDir = await getUserPresetsDirectory();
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

  Future<({Map<String, String> avatars, Map<String, String> illustrations})>
  resolveUserStageImages(
    PromptPreset preset,
    CharacterGrowthConfig? growthConfig,
  ) async {
    if (!preset.isUserPreset || growthConfig == null) {
      return (
        avatars: const <String, String>{},
        illustrations: const <String, String>{},
      );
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
        final resolved = await resolveUserImagePath(candidate);
        if (resolved != null) return resolved;
      }
      return null;
    }

    for (final stage in growthConfig.stages) {
      if (!PresetValidationHelper.isSafePresetId(stage.id)) continue;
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
      if (!PresetValidationHelper.isSafePresetId(id)) {
        return null;
      }
      final normalized = await AvatarService.normalizePng(
        bytes,
        maxDimension: maxDimension,
        maxBytes: maxBytes,
      );
      final relPath = useCharacterDirectory ? '$id/$kind.png' : '$id.$kind.png';
      await writeUserRelativeBytes(userPresetsDir, relPath, normalized);
      return relPath;
    } catch (_) {
      // 损坏的图片不应阻止角色卡导入。
      return null;
    }
  }

  Future<String?> storePresetAvatar({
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

  Future<String?> storePresetIllustration({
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

  void evictFileImage(String? filePath) {
    if (filePath == null || filePath.isEmpty) return;
    try {
      FileImage(File(filePath)).evict();
    } catch (_) {
      // 纯单元测试环境可能未初始化 PaintingBinding。
    }
  }

  Future<void> deleteOldRelativeFile(
    Directory userPresetsDir,
    String? oldRelPath,
    String? newRelPath,
  ) async {
    if (oldRelPath == null || oldRelPath == newRelPath) return;
    final oldSafe = PresetValidationHelper.sanitizeRelativePath(oldRelPath);
    if (oldSafe == null) return;
    final oldFile = File(path.join(userPresetsDir.path, oldSafe));
    if (!await PathUtils.isPathWithinDirectory(
      oldFile.path,
      userPresetsDir.path,
    )) {
      return;
    }
    if (await oldFile.exists()) {
      evictFileImage(oldFile.path);
      await oldFile.delete();
    }
  }

  Future<void> deleteAllFilesForPreset(PromptPreset presetToDelete) async {
    final userPresetsDir = await getUserPresetsDirectory();
    for (final rel in [
      presetToDelete.promptFile,
      presetToDelete.avatarFile,
      presetToDelete.illustrationFile,
      presetToDelete.worldInfoFile,
      presetToDelete.growthFile,
    ]) {
      await deleteOldRelativeFile(userPresetsDir, rel, null);
    }

    try {
      final id = presetToDelete.id;
      final safeId = path.basename(id);
      if (safeId == id && PresetValidationHelper.isSafePresetId(safeId)) {
        final presetDir = Directory(path.join(userPresetsDir.path, safeId));
        if (await PathUtils.isPathWithinDirectory(
              presetDir.path,
              userPresetsDir.path,
            ) &&
            await presetDir.exists()) {
          await for (final entity in presetDir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (entity is File) evictFileImage(entity.path);
          }
          await presetDir.delete(recursive: true);
        }
      }
    } catch (_) {
      // 目录清理失败不应阻止预设删除。
    }
  }

  /// 将用户预设列表以 schema v2 格式原子写入 `user_presets.json`。
  Future<void> saveUserPresets(List<PromptPreset> presets) async {
    final userPresetsFile = await getUserPresetsFile();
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
    final tmpFile = File(
      '${userPresetsFile.path}.${DateTime.now().microsecondsSinceEpoch}_${_tmpFileCounter++}.tmp',
    );
    try {
      await tmpFile.writeAsString(jsonString, flush: true);
      await _renameWithRetry(tmpFile, userPresetsFile.path);
    } catch (_) {
      try {
        if (await tmpFile.exists()) {
          await tmpFile.delete();
        }
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> _renameWithRetry(File tmpFile, String targetPath) async {
    const delaysMs = <int>[25, 60, 120];
    for (var attempt = 0; ; attempt++) {
      try {
        await tmpFile.rename(targetPath);
        return;
      } on FileSystemException {
        if (!Platform.isWindows || attempt >= delaysMs.length) {
          rethrow;
        }
        await Future<void>.delayed(Duration(milliseconds: delaysMs[attempt]));
      }
    }
  }

  /// 复制 `user_presets.json` 为带时间戳的备份，最多保留最近 3 份。
  Future<String?> backupUserPresets(File file) async {
    final override = backupOverride;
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
      // Best-effort pruning.
    }
  }
}
