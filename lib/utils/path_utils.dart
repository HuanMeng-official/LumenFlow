import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 路径工具类，提供跨平台的应用数据目录访问
class PathUtils {
  /// 仅供测试注入的应用数据目录提供器，用于隔离测试文件系统。
  @visibleForTesting
  static Future<Directory> Function()? debugAppDataDirectoryProvider;

  /// 获取应用数据目录
  ///
  /// 平台特定行为：
  /// 1. Android: 返回应用文档目录 (getApplicationDocumentsDirectory)
  /// 2. iOS: 返回应用支持目录 (Library/Application Support)
  /// 3. Windows/Linux/macOS: 返回用户主目录下的 .lumenflow 隐藏文件夹
  static Future<Directory> getAppDataDirectory() async {
    final override = debugAppDataDirectoryProvider;
    if (override != null) {
      final dir = await override();
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    }

    if (Platform.isAndroid) {
      // Android 平台使用标准应用文档目录
      return await getApplicationDocumentsDirectory();
    } else if (Platform.isIOS) {
      /*
       * iOS 沙盒不允许在应用容器根目录下创建自定义目录，
       * 必须使用系统提供的可写目录（Library/Application Support）
       */
      return await getApplicationSupportDirectory();
    } else {
      // 桌面平台使用用户主目录下的 .lumenflow 文件夹
      final String? homeDir;

      if (Platform.isWindows) {
        homeDir = Platform.environment['USERPROFILE'];
      } else {
        // Linux, macOS, 其他 Unix 系统
        homeDir = Platform.environment['HOME'];
      }

      if (homeDir == null || homeDir.trim().isEmpty) {
        // 如果无法获取用户主目录，回退到当前工作目录
        return Directory.current;
      }

      final appDataDir = Directory('$homeDir/.lumenflow');
      if (!await appDataDir.exists()) {
        await appDataDir.create(recursive: true);
      }

      return appDataDir;
    }
  }

  /// 校验 [candidatePath] 是否严格位于 [rootDirPath] 之内且不经过符号链接逃逸。
  ///
  /// 即使目标文件尚未创建，也会向上回溯至最近存在的祖先目录并解析真实路径，
  /// 防止通过父目录软链接/联接点越界读写。
  static Future<bool> isPathWithinDirectory(
    String candidatePath,
    String rootDirPath,
  ) async {
    if (candidatePath.trim().isEmpty || rootDirPath.trim().isEmpty) {
      return false;
    }
    final normalizedRoot = p.normalize(p.absolute(rootDirPath));
    final normalizedCandidate = p.normalize(p.absolute(candidatePath));
    if (!p.isWithin(normalizedRoot, normalizedCandidate)) {
      return false;
    }
    try {
      // 检查从候选路径到根目录之间的每一级现有路径均不为符号链接。
      var probe = normalizedCandidate;
      while (p.isWithin(normalizedRoot, probe)) {
        if (await FileSystemEntity.isLink(probe)) {
          return false;
        }
        final parent = p.dirname(probe);
        if (parent == probe) break;
        probe = parent;
      }

      final rootDir = Directory(normalizedRoot);
      if (await rootDir.exists()) {
        final realRoot = await rootDir.resolveSymbolicLinks();
        var existingAncestor = normalizedCandidate;
        while (await FileSystemEntity.type(
              existingAncestor,
              followLinks: false,
            ) ==
            FileSystemEntityType.notFound) {
          final parent = p.dirname(existingAncestor);
          if (parent == existingAncestor) return false;
          existingAncestor = parent;
        }
        final realAncestor = await Directory(
          existingAncestor,
        ).resolveSymbolicLinks();
        if (!p.equals(realRoot, realAncestor) &&
            !p.isWithin(realRoot, realAncestor)) {
          return false;
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// [isPathWithinDirectory] 的同步版本（用于 SQLite 事务等同步路径）。
  static bool isPathWithinDirectorySync(
    String candidatePath,
    String rootDirPath,
  ) {
    if (candidatePath.trim().isEmpty || rootDirPath.trim().isEmpty) {
      return false;
    }
    final normalizedRoot = p.normalize(p.absolute(rootDirPath));
    final normalizedCandidate = p.normalize(p.absolute(candidatePath));
    if (!p.isWithin(normalizedRoot, normalizedCandidate)) {
      return false;
    }
    try {
      var probe = normalizedCandidate;
      while (p.isWithin(normalizedRoot, probe)) {
        if (FileSystemEntity.isLinkSync(probe)) {
          return false;
        }
        final parent = p.dirname(probe);
        if (parent == probe) break;
        probe = parent;
      }

      final rootDir = Directory(normalizedRoot);
      if (rootDir.existsSync()) {
        final realRoot = rootDir.resolveSymbolicLinksSync();
        var existingAncestor = normalizedCandidate;
        while (FileSystemEntity.typeSync(
              existingAncestor,
              followLinks: false,
            ) ==
            FileSystemEntityType.notFound) {
          final parent = p.dirname(existingAncestor);
          if (parent == existingAncestor) return false;
          existingAncestor = parent;
        }
        final realAncestor = Directory(
          existingAncestor,
        ).resolveSymbolicLinksSync();
        if (!p.equals(realRoot, realAncestor) &&
            !p.isWithin(realRoot, realAncestor)) {
          return false;
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 获取数据库文件路径
  static Future<String> getDatabasePath() async {
    final appDir = await getAppDataDirectory();
    return '${appDir.path}/conversations.db';
  }

  /// 获取附件目录路径
  static Future<String> getAttachmentsDirPath() async {
    final appDir = await getAppDataDirectory();
    final attachmentsDir = Directory('${appDir.path}/attachments');
    if (!await attachmentsDir.exists()) {
      await attachmentsDir.create(recursive: true);
    }
    return attachmentsDir.path;
  }

  /// 获取头像目录路径
  static Future<String> getAvatarsDirPath() async {
    final appDir = await getAppDataDirectory();
    final avatarsDir = Directory('${appDir.path}/avatars');
    if (!await avatarsDir.exists()) {
      await avatarsDir.create(recursive: true);
    }
    return avatarsDir.path;
  }

  /// 获取背景图片目录路径
  static Future<String> getBackgroundsDirPath() async {
    final appDir = await getAppDataDirectory();
    final backgroundsDir = Directory('${appDir.path}/backgrounds');
    if (!await backgroundsDir.exists()) {
      await backgroundsDir.create(recursive: true);
    }
    return backgroundsDir.path;
  }

  /// 获取 Computer Use 桌面预览截屏受管目录路径
  static Future<String> getComputerUsePreviewsDirPath() async {
    final appDir = await getAppDataDirectory();
    final previewsDir = Directory('${appDir.path}/computer_use_previews');
    if (!await previewsDir.exists()) {
      await previewsDir.create(recursive: true);
    }
    return previewsDir.path;
  }

  /// 获取用户导入的 AI 技能（Skills）目录路径
  static Future<String> getSkillsDirPath() async {
    final appDir = await getAppDataDirectory();
    final skillsDir = Directory('${appDir.path}/skills');
    if (!await skillsDir.exists()) {
      await skillsDir.create(recursive: true);
    }
    return skillsDir.path;
  }

  /// 获取本地语音模型（sherpa-onnx ASR/TTS/VAD）受管目录路径。
  ///
  /// 刻意不纳入整库备份（FullBackupService），避免数百 MB 模型文件撑爆 .lumenflow 归档。
  static Future<String> getVoiceModelsDirPath() async {
    final appDir = await getAppDataDirectory();
    final modelsDir = Directory('${appDir.path}/voice_models');
    if (!await modelsDir.exists()) {
      await modelsDir.create(recursive: true);
    }
    return modelsDir.path;
  }

  /// 迁移旧数据到新位置（如果需要）
  ///
  /// 检查旧的应用文档目录中是否存在数据文件，如果存在且新位置不存在，
  /// 则将数据迁移到新位置。仅适用于桌面平台。
  static Future<void> migrateOldDataIfNeeded() async {
    // Android 平台不需要迁移（位置不变）
    if (Platform.isAndroid) {
      return;
    }

    final oldAppDir = await getApplicationDocumentsDirectory();
    final newAppDir = await getAppDataDirectory();

    // 如果新旧目录相同，不需要迁移
    if (oldAppDir.path == newAppDir.path) {
      return;
    }

    // 检查旧数据库文件是否存在
    final oldDbFile = File('${oldAppDir.path}/conversations.db');
    final newDbFile = File('${newAppDir.path}/conversations.db');

    if (await oldDbFile.exists() && !await newDbFile.exists()) {
      await oldDbFile.copy(newDbFile.path);
      for (final suffix in const ['-wal', '-shm']) {
        final sidecar = File('${oldDbFile.path}$suffix');
        if (await sidecar.exists()) {
          await sidecar.copy('${newDbFile.path}$suffix');
        }
      }
    }

    // 迁移附件目录
    final oldAttachmentsDir = Directory('${oldAppDir.path}/attachments');
    final newAttachmentsDir = Directory('${newAppDir.path}/attachments');
    if (await oldAttachmentsDir.exists() && !await newAttachmentsDir.exists()) {
      await _copyDirectory(oldAttachmentsDir, newAttachmentsDir);
    }

    // 迁移头像目录
    final oldAvatarsDir = Directory('${oldAppDir.path}/avatars');
    final newAvatarsDir = Directory('${newAppDir.path}/avatars');
    if (await oldAvatarsDir.exists() && !await newAvatarsDir.exists()) {
      await _copyDirectory(oldAvatarsDir, newAvatarsDir);
    }

    // 迁移用户预设目录
    final oldUserPresetsDir = Directory('${oldAppDir.path}/user_prompts');
    final newUserPresetsDir = Directory('${newAppDir.path}/user_prompts');
    if (await oldUserPresetsDir.exists() && !await newUserPresetsDir.exists()) {
      await _copyDirectory(oldUserPresetsDir, newUserPresetsDir);
    }

    // 迁移背景图片目录
    final oldBackgroundsDir = Directory('${oldAppDir.path}/backgrounds');
    final newBackgroundsDir = Directory('${newAppDir.path}/backgrounds');
    if (await oldBackgroundsDir.exists() && !await newBackgroundsDir.exists()) {
      await _copyDirectory(oldBackgroundsDir, newBackgroundsDir);
    }
  }

  // 复制目录及其所有内容
  static Future<void> _copyDirectory(Directory source, Directory destination) async {
    if (!await destination.exists()) {
      await destination.create(recursive: true);
    }

    final files = await source.list(followLinks: false).toList();
    for (final file in files) {
      if (await FileSystemEntity.isLink(file.path)) continue;
      final name = p.basename(file.path);
      if (file is File) {
        final destFile = File(p.join(destination.path, name));
        await file.copy(destFile.path);
      } else if (file is Directory) {
        final destSubDir = Directory(p.join(destination.path, name));
        await _copyDirectory(file, destSubDir);
      }
    }
  }
}
