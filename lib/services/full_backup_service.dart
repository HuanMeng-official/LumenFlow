import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/painting.dart' show PaintingBinding;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../models/user_profile.dart';
import '../utils/path_utils.dart';
import 'conversation_database.dart';
import 'conversation_database_worker.dart' show isAllowedLumenFlowFts5Trigger;
import 'conversation_service.dart';
import 'lumenflow_archive.dart';
import 'preset_repository.dart';
import 'settings_service.dart';
import 'user_service.dart';
import 'version_service.dart';

/// 整库备份导出结果。
class FullBackupExportResult {
  const FullBackupExportResult({
    required this.bytes,
    required this.conversationCount,
    required this.globalMemoryCount,
    required this.fileCount,
  });

  final List<int> bytes;
  final int conversationCount;
  final int globalMemoryCount;
  final int fileCount;
}

/// 整库备份恢复结果。
class FullBackupRestoreResult {
  const FullBackupRestoreResult({
    required this.conversationCount,
    required this.globalMemoryCount,
    required this.restoredFileCount,
  });

  final int conversationCount;
  final int globalMemoryCount;
  final int restoredFileCount;
}

/// 整库一键备份与恢复服务。
///
/// 打包为口令加密的 .lumenflow v2.1（_type: "full_backup"）归档，包含：
/// 1. database/conversations.db：通过 VACUUM INTO 生成的一致性 SQLite 快照
///   （全部会话、消息、思考用时、工具调用、会话记忆、角色成长状态与跨对话全局记忆）
/// 2. settings/settings.json：应用全部配置及已从系统加密存储回填的 API Key 与 MCP 凭据
/// 3. profile/user_profile.json：用户资料
/// 4. files/{attachments,avatars,backgrounds,user_prompts,character_studio_drafts}/...：
///   全部附件、头像、聊天背景、用户自定义角色卡/世界书/成长图与角色卡工作室草稿
///
/// 恢复时先完成 ZIP/SHA-256 校验与 SQLite PRAGMA integrity_check，再借助临时回滚快照
/// 替换本地数据，并自动重映射跨设备绝对路径（附件、头像、聊天背景），同时将全部密钥重新
/// 存入目标设备的系统级加密存储，不在 SharedPreferences 落盘明文。
class FullBackupService {
  static const String databaseEntryPath = 'database/conversations.db';
  static const String settingsEntryPath = 'settings/settings.json';
  static const String userProfileEntryPath = 'profile/user_profile.json';
  static const String filesPrefix = 'files/';

  static const List<String> managedSubdirectories = <String>[
    'attachments',
    'avatars',
    'backgrounds',
    'computer_use_previews',
    'user_prompts',
    'character_studio_drafts',
    'skills',
  ];

  static const Map<String, String> _roleBySubdir = <String, String>{
    'attachments': 'attachment',
    'avatars': 'avatar',
    'backgrounds': 'background',
    'computer_use_previews': 'computer_use_preview',
    'user_prompts': 'user_prompt',
    'character_studio_drafts': 'studio_draft',
    'skills': 'skill',
  };

  static const Set<String> _ignoredFileNames = <String>{
    '.ds_store',
    'thumbs.db',
    'desktop.ini',
  };

  FullBackupService({
    ConversationDatabase? database,
    SettingsService? settingsService,
    UserService? userService,
    ConversationService? conversationService,
    VersionService? versionService,
    Future<Directory> Function()? appDataDirectoryProvider,
    Future<void> Function()? onPresetsReload,
  }) : _database = database ?? ConversationDatabase(),
       _settingsService = settingsService ?? SettingsService(),
       _userService = userService ?? UserService(),
       _conversationService = conversationService ?? ConversationService(),
       _versionService = versionService ?? VersionService(),
       _appDataDirectoryProvider =
           appDataDirectoryProvider ?? PathUtils.getAppDataDirectory,
       _onPresetsReload =
           onPresetsReload ??
           (() => PresetRepository.instance.ensureLoaded(force: true));

  final ConversationDatabase _database;
  final SettingsService _settingsService;
  final UserService _userService;
  final ConversationService _conversationService;
  final VersionService _versionService;
  final Future<Directory> Function() _appDataDirectoryProvider;
  final Future<void> Function() _onPresetsReload;

  static Future<void> _operationTail = Future<void>.value();

  /// 整库恢复完成版本号：供移动端/桌面端外壳监听并立即刷新会话列表与当前聊天状态。
  static final ValueNotifier<int> restoreRevision = ValueNotifier<int>(0);

  static Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    final prev = _operationTail;
    _operationTail = prev.catchError((Object _) {}).then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  /// 导出完整口令加密的 .lumenflow v2.1 整库备份。
  Future<FullBackupExportResult> exportFullBackup({
    required String passphrase,
  }) {
    return _serialized(() => _exportFullBackupUnlocked(passphrase: passphrase));
  }

  Future<FullBackupExportResult> _exportFullBackupUnlocked({
    required String passphrase,
  }) async {
    final appDataDir = await _appDataDirectoryProvider();
    if (!await appDataDir.exists()) {
      await appDataDir.create(recursive: true);
    }

    final dbBytes = await _database.exportSnapshotBytes();
    final conversationCount = await _database.getConversationCount();
    final globalMemoryCount = await _database.getGlobalMemoryCount();
    final settingsMap = await _settingsService.exportSettingsToJson();
    final profile = await _userService.getUserProfile();
    final versionInfo = await _versionService.getVersionInfo();

    final archiveFiles = <LumenflowArchiveFile>[
      LumenflowArchiveFile(
        path: databaseEntryPath,
        role: 'database',
        bytes: dbBytes,
      ),
      LumenflowArchiveFile(
        path: settingsEntryPath,
        role: 'settings',
        bytes: utf8.encode(jsonEncode(settingsMap)),
      ),
      LumenflowArchiveFile(
        path: userProfileEntryPath,
        role: 'user_profile',
        bytes: utf8.encode(jsonEncode(profile.toJson())),
      ),
    ];

    var userFileCount = 0;
    for (final subdir in managedSubdirectories) {
      final dir = Directory(p.join(appDataDir.path, subdir));
      if (!await dir.exists()) continue;
      final role = _roleBySubdir[subdir] ?? 'asset';
      final collected = await _collectDirectoryFiles(
        rootDir: dir,
        subdirName: subdir,
        role: role,
      );
      userFileCount += collected.length;
      archiveFiles.addAll(collected);
    }

    final manifest = LumenflowManifest(
      type: LumenflowArchiveType.fullBackup,
      created: DateTime.now().toUtc(),
      appVersion: versionInfo['version'] ?? 'unknown',
      title: 'LumenFlow Full Backup',
      language: 'und',
      containsSecrets: true,
      files: const [],
    );

    final bytes = await LumenflowArchive.writeEncrypted(
      manifest,
      archiveFiles,
      passphrase: passphrase,
    );
    return FullBackupExportResult(
      bytes: bytes,
      conversationCount: conversationCount,
      globalMemoryCount: globalMemoryCount,
      fileCount: userFileCount,
    );
  }

  /// 从 .lumenflow 整库备份恢复全部本地数据（支持 v2.1 加密备份，兼容旧版 v2.0 备份）。
  ///
  /// 当 [requireEncrypted] 为 true（例如局域网 Phone Link 同步）时，强制要求归档必须为
  /// 经过 AEAD 加密认证的 v2.1 归档，拒绝未加密的 v2.0 明文回退。
  Future<FullBackupRestoreResult> importFullBackup(
    List<int> bytes, {
    String? passphrase,
    bool requireEncrypted = false,
  }) {
    return _serialized(
      () => _importFullBackupUnlocked(
        bytes,
        passphrase: passphrase,
        requireEncrypted: requireEncrypted,
      ),
    );
  }

  Future<FullBackupRestoreResult> _importFullBackupUnlocked(
    List<int> bytes, {
    String? passphrase,
    required bool requireEncrypted,
  }) async {
    final archive = await LumenflowArchive.readAsync(
      bytes,
      passphrase: passphrase,
      requireEncrypted: requireEncrypted,
    );
    if (archive.manifest.type != LumenflowArchiveType.fullBackup) {
      throw const FormatException('Not a lumenflow full backup archive');
    }

    final dbBytes = archive.files[databaseEntryPath];
    if (dbBytes == null || dbBytes.isEmpty) {
      throw const FormatException('Missing database/conversations.db');
    }

    final settingsBytes = archive.files[settingsEntryPath];
    if (settingsBytes == null || settingsBytes.isEmpty) {
      throw const FormatException('Missing settings/settings.json');
    }

    final Map<String, dynamic> settingsMap;
    try {
      final decoded = jsonDecode(utf8.decode(settingsBytes));
      if (decoded is! Map) {
        throw const FormatException('Invalid settings/settings.json');
      }
      settingsMap = decoded.cast<String, dynamic>();
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Invalid settings/settings.json');
    }

    UserProfile? restoredProfile;
    final profileBytes = archive.files[userProfileEntryPath];
    if (profileBytes != null && profileBytes.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(profileBytes));
        if (decoded is! Map) {
          throw const FormatException('Invalid profile/user_profile.json');
        }
        restoredProfile = UserProfile.fromJson(decoded.cast<String, dynamic>());
      } on FormatException {
        rethrow;
      } catch (_) {
        throw const FormatException('Invalid profile/user_profile.json');
      }
    }

    // 预校验备份中的 SQLite 文件完整性，确保损坏备份不会动到当前本地数据。
    await _validateSqliteSnapshot(dbBytes);

    // 预校验所有托管文件路径。
    final managedFilesBySubdir = <String, List<({String relPath, List<int> bytes})>>{
      for (final subdir in managedSubdirectories) subdir: [],
    };
    var restoredFileCount = 0;
    for (final entry in archive.files.entries) {
      final archivePath = entry.key;
      if (!archivePath.startsWith(filesPrefix)) continue;
      final rest = archivePath.substring(filesPrefix.length);
      final slashIndex = rest.indexOf('/');
      if (slashIndex <= 0 || slashIndex == rest.length - 1) {
        throw FormatException('Invalid backup file path: $archivePath');
      }
      final subdir = rest.substring(0, slashIndex);
      final relPath = rest.substring(slashIndex + 1);
      final bucket = managedFilesBySubdir[subdir];
      if (bucket == null) {
        throw FormatException('Unsupported backup directory: $subdir');
      }
      bucket.add((relPath: relPath, bytes: entry.value));
      restoredFileCount++;
    }

    final appDataDir = await _appDataDirectoryProvider();
    if (!await appDataDir.exists()) {
      await appDataDir.create(recursive: true);
    }
    final dbPath = await _database.resolveDatabasePath();
    final dbFile = File(dbPath);
    if (!await dbFile.parent.exists()) {
      await dbFile.parent.create(recursive: true);
    }

    // 在替换任何本地数据前先拍下当前设置与资料快照，确保后续失败也能完整回滚。
    Map<String, dynamic>? previousSettings;
    UserProfile? previousProfile;
    try {
      previousSettings = await _settingsService.exportSettingsToJson();
    } catch (_) {
      previousSettings = null;
    }
    try {
      previousProfile = await _userService.getUserProfile();
    } catch (_) {
      previousProfile = null;
    }

    final rollbackDir = await Directory.systemTemp.createTemp('lf_rollback_');
    var snapshotCompleted = false;
    var dbOriginallyExisted = false;
    var didMutateLiveData = false;
    try {
      try {
        await _database.runDuringMaintenance(() async {
          dbOriginallyExisted = await dbFile.exists();
          await _snapshotForRollback(
            dbFile: dbFile,
            appDataDir: appDataDir,
            rollbackDir: rollbackDir,
          );
          snapshotCompleted = true;

          // 标记即将变更本地数据；只有 snapshotCompleted 且进入变更阶段后失败才回滚。
          didMutateLiveData = true;

          // 清理可能残留的 WAL/SHM/Journal 文件，避免旧日志覆盖新数据库。
          await _deleteIfExists(File('$dbPath-wal'));
          await _deleteIfExists(File('$dbPath-shm'));
          await _deleteIfExists(File('$dbPath-journal'));

          // 写入新数据库文件。
          await dbFile.writeAsBytes(dbBytes, flush: true);

          // 替换托管数据目录。
          for (final subdir in managedSubdirectories) {
            final targetDir = Directory(p.join(appDataDir.path, subdir));
            if (await targetDir.exists()) {
              await targetDir.delete(recursive: true);
            }
            final files = managedFilesBySubdir[subdir]!;
            if (files.isEmpty) continue;
            await targetDir.create(recursive: true);
            for (final item in files) {
              final relativeSegments = item.relPath
                  .split('/')
                  .where((s) => s.isNotEmpty)
                  .toList();
              final destPath = p.joinAll([targetDir.path, ...relativeSegments]);
              if (!p.isWithin(targetDir.path, destPath)) {
                throw FormatException('Unsafe restored path: ${item.relPath}');
              }
              final destFile = File(destPath);
              if (!await destFile.parent.exists()) {
                await destFile.parent.create(recursive: true);
              }
              await destFile.writeAsBytes(item.bytes, flush: true);
            }
          }
        });

        // 重新打开数据库（自动触发 Schema 迁移）、重建 FTS5 索引并重映射跨设备附件与预览路径。
        await _database.ensureReady();
        await _database.rebuildFtsIndexes();
        final attachmentsDirPath = p.join(appDataDir.path, 'attachments');
        await _database.remapAttachmentPaths(attachmentsDirPath);
        final previewsDirPath = p.join(appDataDir.path, 'computer_use_previews');
        await _database.remapComputerUsePreviewPaths(previewsDirPath);

        // 重映射聊天背景路径并导入设置（API Key 与 MCP 请求头自动进入系统级加密存储）。
        final backgroundsDir = p.join(appDataDir.path, 'backgrounds');
        final remappedSettings = Map<String, dynamic>.from(settingsMap);
        final rawBgPath = remappedSettings['background_image_path'];
        if (rawBgPath is String && rawBgPath.trim().isNotEmpty) {
          final bgName = _crossPlatformBasename(rawBgPath);
          final candidate =
              bgName.isEmpty ? '' : p.join(backgroundsDir, bgName);
          if (candidate.isNotEmpty &&
              await PathUtils.isPathWithinDirectory(candidate, backgroundsDir) &&
              await File(candidate).exists()) {
            remappedSettings['background_image_path'] = candidate;
          } else {
            remappedSettings['background_image_path'] =
                SettingsService.defaultBackgroundImagePath;
          }
        }
        await _settingsService.importSettingsFromJson(
          remappedSettings,
          allowedBackgroundsDir: backgroundsDir,
          clearMissingCollections: true,
        );

        // 重映射用户头像路径并恢复用户资料。
        if (restoredProfile != null) {
          var effectiveProfile = restoredProfile;
          final rawAvatar = effectiveProfile.avatarPath;
          if (rawAvatar != null && rawAvatar.trim().isNotEmpty) {
            final avatarsDir = p.join(appDataDir.path, 'avatars');
            final avatarName = _crossPlatformBasename(rawAvatar);
            final candidate =
                avatarName.isEmpty ? '' : p.join(avatarsDir, avatarName);
            if (candidate.isNotEmpty &&
                await PathUtils.isPathWithinDirectory(candidate, avatarsDir) &&
                await File(candidate).exists()) {
              effectiveProfile = effectiveProfile.copyWith(
                avatarPath: candidate,
              );
            } else {
              effectiveProfile = effectiveProfile.copyWith(clearAvatarPath: true);
            }
          }
          await _userService.saveUserProfile(effectiveProfile);
        }
      } catch (_) {
        if (snapshotCompleted && didMutateLiveData) {
          await _database.runDuringMaintenance(() async {
            await _restoreFromRollback(
              dbFile: dbFile,
              appDataDir: appDataDir,
              rollbackDir: rollbackDir,
              dbOriginallyExisted: dbOriginallyExisted,
            );
          });
          if (previousSettings != null) {
            try {
              await _settingsService.importSettingsFromJson(
                previousSettings,
                allowedBackgroundsDir: p.join(appDataDir.path, 'backgrounds'),
                clearMissingCollections: true,
              );
            } catch (_) {}
          }
          if (previousProfile != null) {
            try {
              await _userService.saveUserProfile(previousProfile);
            } catch (_) {}
          }
          _conversationService.clearCache();
          _evictFlutterImageCache();
        }
        rethrow;
      }

      // 清空内存缓存与 Flutter 图像缓存，避免恢复同名头像/背景文件后继续命中旧纹理。
      _conversationService.clearCache();
      _evictFlutterImageCache();
      restoreRevision.value++;
      try {
        await _onPresetsReload();
      } catch (_) {
        // 预设热重载失败不阻断已完成的整库恢复。
      }

      final conversationCount = await _database.getConversationCount();
      final globalMemoryCount = await _database.getGlobalMemoryCount();
      return FullBackupRestoreResult(
        conversationCount: conversationCount,
        globalMemoryCount: globalMemoryCount,
        restoredFileCount: restoredFileCount,
      );
    } finally {
      if (await rollbackDir.exists()) {
        await rollbackDir.delete(recursive: true);
      }
    }
  }

  void _evictFlutterImageCache() {
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {
      // 纯 Dart 单测环境未初始化 WidgetsBinding 时安全跳过。
    }
  }

  Future<List<LumenflowArchiveFile>> _collectDirectoryFiles({
    required Directory rootDir,
    required String subdirName,
    required String role,
  }) async {
    final result = <LumenflowArchiveFile>[];
    final entities = await rootDir
        .list(recursive: true, followLinks: false)
        .toList();
    entities.sort((a, b) => a.path.compareTo(b.path));

    for (final entity in entities) {
      if (entity is! File) continue;
      if (FileSystemEntity.isLinkSync(entity.path)) continue;
      final baseName = p.basename(entity.path).toLowerCase();
      if (_ignoredFileNames.contains(baseName)) continue;

      final relNative = p.relative(entity.path, from: rootDir.path);
      final relSegments = p.split(relNative);
      final archivePath = p.posix.joinAll([
        'files',
        subdirName,
        ...relSegments,
      ]);
      final bytes = await entity.readAsBytes();
      result.add(
        LumenflowArchiveFile(path: archivePath, role: role, bytes: bytes),
      );
    }
    return result;
  }

  Future<void> _validateSqliteSnapshot(List<int> dbBytes) async {
    // SQLite 文件头固定为 "SQLite format 3\0"（16 字节）。
    const sqliteMagic = 'SQLite format 3\u0000';
    if (dbBytes.length < 16 ||
        utf8.decode(dbBytes.sublist(0, 16), allowMalformed: true) !=
            sqliteMagic) {
      throw const FormatException('Invalid SQLite database header');
    }

    final tempDir = await Directory.systemTemp.createTemp('lf_db_check_');
    final tempFile = File(p.join(tempDir.path, 'check.db'));
    Database? checkDb;
    try {
      await tempFile.writeAsBytes(dbBytes, flush: true);
      checkDb = sqlite3.open(tempFile.path, mode: OpenMode.readOnly);
      checkDb.execute('PRAGMA trusted_schema = OFF');
      checkDb.execute('PRAGMA cell_size_check = ON');
      final integrity = checkDb.select('PRAGMA integrity_check');
      if (integrity.isEmpty || integrity.first.values.first != 'ok') {
        throw const FormatException('SQLite database integrity check failed');
      }
      final userVersion =
          checkDb.select('PRAGMA user_version').first.values.first;
      if (userVersion is! int ||
          userVersion < 0 ||
          userVersion > ConversationDatabase.schemaVersion) {
        throw FormatException(
          'Unsupported SQLite database schema version: $userVersion',
        );
      }
      final unsafeObjects = checkDb.select(
        "SELECT type, name, sql FROM sqlite_master WHERE type IN ('trigger', 'view')",
      );
      for (final row in unsafeObjects) {
        final type = row['type'] as String? ?? '';
        final name = row['name'] as String? ?? '';
        final sql = row['sql'] as String?;
        final isAllowedTrigger =
            type == 'trigger' && isAllowedLumenFlowFts5Trigger(name, sql);
        if (!isAllowedTrigger) {
          throw const FormatException(
            'SQLite database contains unsupported triggers or views',
          );
        }
      }
      const allowedTables = <String>{
        'conversations',
        'messages',
        'attachments',
        'settings',
        'conversation_memory',
        'conversation_memory_notes',
        'global_memories',
        'conversations_fts',
        'conversations_fts_data',
        'conversations_fts_idx',
        'conversations_fts_docsize',
        'conversations_fts_config',
        'messages_fts',
        'messages_fts_data',
        'messages_fts_idx',
        'messages_fts_docsize',
        'messages_fts_config',
        'sqlite_sequence',
        'sqlite_stat1',
        'sqlite_stat4',
      };
      final tableRows = checkDb.select(
        "SELECT name, sql FROM sqlite_master WHERE type = 'table'",
      );
      final tables = <String>{};
      for (final row in tableRows) {
        final tableName = row['name'] as String? ?? '';
        final tableSql = (row['sql'] as String? ?? '').trim().toLowerCase();
        if (!allowedTables.contains(tableName)) {
          throw FormatException(
            'SQLite database contains unsupported table: $tableName',
          );
        }
        final isVirtual = tableSql.startsWith('create virtual table');
        if (isVirtual &&
            tableName != 'conversations_fts' &&
            tableName != 'messages_fts') {
          throw FormatException(
            'SQLite database contains unsupported virtual table: $tableName',
          );
        }
        if (isVirtual &&
            (!tableSql.contains('using fts5(') ||
                !tableSql.contains("tokenize='trigram'"))) {
          throw FormatException(
            'SQLite database contains tampered FTS5 definition: $tableName',
          );
        }
        tables.add(tableName);
      }
      if (!tables.contains('conversations') || !tables.contains('messages')) {
        throw const FormatException(
          'SQLite database missing required LumenFlow tables',
        );
      }
      final conversationCols = checkDb
          .select('PRAGMA table_info(conversations)')
          .map((row) => row['name'] as String)
          .toSet();
      const requiredConversationCols = {'id', 'title', 'created_at', 'updated_at'};
      if (!conversationCols.containsAll(requiredConversationCols)) {
        throw const FormatException(
          'SQLite conversations table missing required columns',
        );
      }
      final messageCols = checkDb
          .select('PRAGMA table_info(messages)')
          .map((row) => row['name'] as String)
          .toSet();
      const requiredMessageCols = {
        'id',
        'conversation_id',
        'content',
        'is_user',
        'timestamp',
      };
      if (!messageCols.containsAll(requiredMessageCols)) {
        throw const FormatException(
          'SQLite messages table missing required columns',
        );
      }
    } on FormatException {
      rethrow;
    } catch (e) {
      throw FormatException('Invalid SQLite database: $e');
    } finally {
      checkDb?.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  }

  Future<void> _snapshotForRollback({
    required File dbFile,
    required Directory appDataDir,
    required Directory rollbackDir,
  }) async {
    if (await dbFile.exists()) {
      await dbFile.copy(p.join(rollbackDir.path, 'conversations.db'));
      for (final suffix in const ['-wal', '-shm', '-journal']) {
        final sidecar = File('${dbFile.path}$suffix');
        if (await sidecar.exists()) {
          await sidecar.copy(p.join(rollbackDir.path, 'conversations.db$suffix'));
        }
      }
    }
    for (final subdir in managedSubdirectories) {
      final src = Directory(p.join(appDataDir.path, subdir));
      if (await src.exists()) {
        await _copyDirectory(src, Directory(p.join(rollbackDir.path, subdir)));
      }
    }
  }

  Future<void> _restoreFromRollback({
    required File dbFile,
    required Directory appDataDir,
    required Directory rollbackDir,
    required bool dbOriginallyExisted,
  }) async {
    await _deleteIfExists(File('${dbFile.path}-wal'));
    await _deleteIfExists(File('${dbFile.path}-shm'));
    await _deleteIfExists(File('${dbFile.path}-journal'));

    final savedDb = File(p.join(rollbackDir.path, 'conversations.db'));
    if (await savedDb.exists()) {
      await savedDb.copy(dbFile.path);
      for (final suffix in const ['-wal', '-shm', '-journal']) {
        final savedSidecar = File(
          p.join(rollbackDir.path, 'conversations.db$suffix'),
        );
        if (await savedSidecar.exists()) {
          await savedSidecar.copy('${dbFile.path}$suffix');
        }
      }
    } else if (!dbOriginallyExisted) {
      await _deleteIfExists(dbFile);
    }

    for (final subdir in managedSubdirectories) {
      final dst = Directory(p.join(appDataDir.path, subdir));
      if (await dst.exists()) {
        await dst.delete(recursive: true);
      }
      final savedSubdir = Directory(p.join(rollbackDir.path, subdir));
      if (await savedSubdir.exists()) {
        await _copyDirectory(savedSubdir, dst);
      }
    }
  }

  Future<void> _copyDirectory(Directory source, Directory destination) async {
    await destination.create(recursive: true);
    await for (final entity in source.list(followLinks: false)) {
      final name = p.basename(entity.path);
      if (entity is File) {
        await entity.copy(p.join(destination.path, name));
      } else if (entity is Directory) {
        await _copyDirectory(entity, Directory(p.join(destination.path, name)));
      }
    }
  }

  Future<void> _deleteIfExists(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
  }

  static String _crossPlatformBasename(String rawPath) {
    final normalized = rawPath.replaceAll('\\', '/').trim();
    if (normalized.isEmpty) return '';
    final segments = normalized.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return '';
    return segments.last;
  }
}
