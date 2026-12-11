import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/character_studio_draft.dart';

/// 原生角色卡工作室的本地草稿持久化服务（支持多草稿与图片缓存）。
class CharacterStudioDraftService {
  CharacterStudioDraftService({
    Future<Directory> Function()? appDataDirectoryProvider,
  }) : _appDataDirectoryProvider =
           appDataDirectoryProvider ?? getApplicationSupportDirectory;

  static final CharacterStudioDraftService instance =
      CharacterStudioDraftService();

  final Future<Directory> Function() _appDataDirectoryProvider;

  Future<Directory> _rootDir() async {
    final base = await _appDataDirectoryProvider();
    final dir = Directory(path.join(base.path, 'character_studio_drafts'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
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

  Future<void> saveDraft(CharacterStudioDraft draft) async {
    final root = await _rootDir();
    final safeId = draft.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final dir = Directory(path.join(root.path, safeId));
    await dir.create(recursive: true);

    final metaFile = File(path.join(dir.path, 'draft.json'));
    await metaFile.writeAsString(jsonEncode(draft.toJson()), flush: true);

    Future<void> syncFile(String rel, Uint8List? bytes) async {
      final file = File(path.join(dir.path, rel));
      if (bytes == null) {
        if (await file.exists()) await file.delete();
        return;
      }
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
    }

    await syncFile('avatar.png', draft.avatarBytes);
    await syncFile('illustration.png', draft.illustrationBytes);

    final stagesDir = Directory(path.join(dir.path, 'stages'));
    if (await stagesDir.exists()) {
      await stagesDir.delete(recursive: true);
    }
    for (final entry in draft.stageAvatarBytes.entries) {
      await syncFile('stages/${entry.key}/avatar.png', entry.value);
    }
    for (final entry in draft.stageIllustrationBytes.entries) {
      await syncFile('stages/${entry.key}/illustration.png', entry.value);
    }
  }

  Future<void> deleteDraft(String id) async {
    final root = await _rootDir();
    final safeId = id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final dir = Directory(path.join(root.path, safeId));
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}
