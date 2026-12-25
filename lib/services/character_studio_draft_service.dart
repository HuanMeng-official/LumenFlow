import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/character_studio_draft.dart';
import '../utils/path_utils.dart';

/// 原生角色卡工作室的本地草稿持久化服务（支持多草稿、图片缓存与按 ID 串行锁）。
class CharacterStudioDraftService {
  CharacterStudioDraftService({
    Future<Directory> Function()? appDataDirectoryProvider,
  }) : _appDataDirectoryProvider =
           appDataDirectoryProvider ?? PathUtils.getAppDataDirectory,
       _usesDefaultDirectory = appDataDirectoryProvider == null;

  static final CharacterStudioDraftService instance =
      CharacterStudioDraftService();

  static final RegExp _safeSlug = RegExp(r'^[a-zA-Z0-9_-]{1,80}$');
  static final RegExp _stageSlug = RegExp(r'^[a-z][a-z0-9_]{0,31}$');

  final Future<Directory> Function() _appDataDirectoryProvider;
  final bool _usesDefaultDirectory;
  bool _legacyMigrated = false;
  final Map<String, Future<void>> _locks = {};

  Future<T> _serialized<T>(String key, Future<T> Function() action) {
    final prev = _locks[key] ?? Future<void>.value();
    final future = prev.catchError((_) {}).then((_) => action());
    final tail = future.then<void>((_) {}, onError: (_) {});
    _locks[key] = tail;
    tail.whenComplete(() {
      if (identical(_locks[key], tail)) {
        _locks.remove(key);
      }
    });
    return future;
  }

  Future<Directory> _rootDir() async {
    final base = await _appDataDirectoryProvider();
    final dir = Directory(path.join(base.path, 'character_studio_drafts'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    if (_usesDefaultDirectory && !_legacyMigrated) {
      _legacyMigrated = true;
      await _migrateLegacySupportDrafts(dir);
    }
    return dir;
  }

  Future<void> _migrateLegacySupportDrafts(Directory targetDir) async {
    try {
      final supportDir = await getApplicationSupportDirectory();
      final legacyDir = Directory(
        path.join(supportDir.path, 'character_studio_drafts'),
      );
      if (path.equals(legacyDir.path, targetDir.path) ||
          !await legacyDir.exists()) {
        return;
      }
      await for (final entity in legacyDir.list(followLinks: false)) {
        if (await FileSystemEntity.isLink(entity.path)) continue;
        final name = path.basename(entity.path);
        final destPath = path.join(targetDir.path, name);
        if (!path.isWithin(targetDir.path, destPath)) continue;
        if (entity is Directory) {
          final destDir = Directory(destPath);
          if (!await destDir.exists()) {
            await _copyDraftDirectory(entity, destDir);
          }
        } else if (entity is File) {
          final destFile = File(destPath);
          if (!await destFile.exists()) {
            await entity.copy(destFile.path);
          }
        }
      }
    } catch (_) {
      // 迁移旧草稿为 best-effort，不阻断正常使用。
    }
  }

  Future<void> _copyDraftDirectory(Directory source, Directory dest) async {
    await dest.create(recursive: true);
    await for (final entity in source.list(followLinks: false)) {
      if (await FileSystemEntity.isLink(entity.path)) continue;
      final name = path.basename(entity.path);
      final destPath = path.join(dest.path, name);
      if (!path.isWithin(dest.path, destPath)) continue;
      if (entity is File) {
        await entity.copy(destPath);
      } else if (entity is Directory) {
        await _copyDraftDirectory(entity, Directory(destPath));
      }
    }
  }

  String _dirNameForDraftId(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(id, 'id', 'Draft id must not be empty');
    }
    if (_safeSlug.hasMatch(trimmed)) {
      return trimmed;
    }
    final digest = sha256.convert(utf8.encode(trimmed)).toString();
    return 'd_${digest.substring(0, 24)}';
  }

  Directory _resolveDraftDir(Directory root, String id) {
    final dirName = _dirNameForDraftId(id);
    final dir = Directory(path.join(root.path, dirName));
    if (!path.isWithin(root.path, dir.path) || dir.path == root.path) {
      throw ArgumentError.value(id, 'id', 'Unsafe draft id');
    }
    return dir;
  }

  Future<List<CharacterStudioDraft>> listDrafts() async {
    final root = await _rootDir();
    final entities = await root.list().toList();
    final drafts = <CharacterStudioDraft>[];
    for (final entity in entities) {
      if (entity is! Directory) continue;
      final metaFile = File(path.join(entity.path, 'draft.json'));
      if (!await metaFile.exists()) continue;
      try {
        final decoded = jsonDecode(await metaFile.readAsString());
        if (decoded is! Map) continue;
        final draft = await _loadDraftImages(
          entity,
          decoded.cast<String, dynamic>(),
        );
        drafts.add(draft);
      } catch (_) {
        // Skip corrupt draft entries without breaking the list.
      }
    }
    drafts.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return drafts;
  }

  Future<CharacterStudioDraft> _loadDraftImages(
    Directory dir,
    Map<String, dynamic> json,
  ) async {
    Future<Uint8List?> readOpt(String rel) async {
      final file = File(path.join(dir.path, rel));
      if (!await file.exists()) return null;
      return file.readAsBytes();
    }

    final avatarBytes = await readOpt('avatar.png');
    final illustrationBytes = await readOpt('illustration.png');
    final stageAvatarBytes = <String, Uint8List>{};
    final stageIllustrationBytes = <String, Uint8List>{};

    final stagesDir = Directory(path.join(dir.path, 'stages'));
    if (await stagesDir.exists()) {
      await for (final stageEntity in stagesDir.list()) {
        if (stageEntity is! Directory) continue;
        final stageId = path.basename(stageEntity.path);
        if (!_stageSlug.hasMatch(stageId)) continue;
        final av = File(path.join(stageEntity.path, 'avatar.png'));
        if (await av.exists()) {
          stageAvatarBytes[stageId] = await av.readAsBytes();
        }
        final ill = File(path.join(stageEntity.path, 'illustration.png'));
        if (await ill.exists()) {
          stageIllustrationBytes[stageId] = await ill.readAsBytes();
        }
      }
    }

    return CharacterStudioDraft.fromJson(
      json,
      avatarBytes: avatarBytes,
      illustrationBytes: illustrationBytes,
      stageAvatarBytes: stageAvatarBytes,
      stageIllustrationBytes: stageIllustrationBytes,
    );
  }

  Future<void> saveDraft(CharacterStudioDraft draft) {
    final key = _dirNameForDraftId(draft.id);
    return _serialized(key, () async {
      final root = await _rootDir();
      final dir = _resolveDraftDir(root, draft.id);
      await dir.create(recursive: true);

      // 原子替换 draft.json（不先删旧文件），避免写入中断或文件锁冲突导致草稿丢失。
      final metaFile = File(path.join(dir.path, 'draft.json'));
      final tmpFile = File(path.join(dir.path, 'draft.json.tmp'));
      await tmpFile.writeAsString(jsonEncode(draft.toJson()), flush: true);
      await tmpFile.rename(metaFile.path);

      Future<void> syncFile(String rel, Uint8List? bytes) async {
        final file = File(path.join(dir.path, rel));
        if (!path.isWithin(dir.path, file.path)) return;
        if (bytes == null) {
          if (await file.exists()) await file.delete();
          return;
        }
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes, flush: true);
      }

      await syncFile('avatar.png', draft.avatarBytes);
      await syncFile('illustration.png', draft.illustrationBytes);

      // 按差异同步 stages/，避免无谓的整目录删除竞态。
      final stagesDir = Directory(path.join(dir.path, 'stages'));
      final validStageIds = <String>{
        ...draft.stageAvatarBytes.keys.where(_stageSlug.hasMatch),
        ...draft.stageIllustrationBytes.keys.where(_stageSlug.hasMatch),
      };

      if (await stagesDir.exists()) {
        await for (final entity in stagesDir.list()) {
          if (entity is! Directory) continue;
          final stageId = path.basename(entity.path);
          if (!validStageIds.contains(stageId)) {
            await entity.delete(recursive: true);
          }
        }
      }

      for (final stageId in validStageIds) {
        await syncFile(
          'stages/$stageId/avatar.png',
          draft.stageAvatarBytes[stageId],
        );
        await syncFile(
          'stages/$stageId/illustration.png',
          draft.stageIllustrationBytes[stageId],
        );
      }
    });
  }

  Future<void> deleteDraft(String id) {
    final key = _dirNameForDraftId(id);
    return _serialized(key, () async {
      final root = await _rootDir();
      final dir = _resolveDraftDir(root, id);
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });
  }
}
