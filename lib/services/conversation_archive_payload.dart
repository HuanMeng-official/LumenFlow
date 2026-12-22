import 'dart:convert';

import 'lumenflow_archive.dart';

/// 对话归档中的角色卡文件。
class CharacterArchiveFiles {
  const CharacterArchiveFiles({
    this.meta,
    required this.xml,
    this.worldInfo,
    this.growth,
    this.avatar,
    this.illustration,
    this.stageFiles = const {},
  });

  final List<int>? meta;
  final List<int> xml;
  final List<int>? worldInfo;
  final List<int>? growth;
  final List<int>? avatar;
  final List<int>? illustration;

  /// 阶段专属图片（键为 `character/stages/<stage_id>/avatar.png` 或相对路径）。
  final Map<String, List<int>> stageFiles;

  /// 将角色卡文件转为归档条目列表，供对话归档与独立角色卡归档复用。
  List<LumenflowArchiveFile> toArchiveFiles() {
    final stageKeys = stageFiles.keys.toList()..sort();
    return [
      if (meta != null)
        LumenflowArchiveFile(
          path: 'character/meta.json',
          role: 'meta',
          bytes: meta!,
        ),
      LumenflowArchiveFile(
        path: 'character/character.xml',
        role: 'character',
        bytes: xml,
      ),
      if (worldInfo != null)
        LumenflowArchiveFile(
          path: 'character/world_info.json',
          role: 'world_info',
          bytes: worldInfo!,
        ),
      if (growth != null)
        LumenflowArchiveFile(
          path: 'character/growth.json',
          role: 'growth',
          bytes: growth!,
        ),
      if (avatar != null)
        LumenflowArchiveFile(
          path: 'character/avatar.png',
          role: 'avatar',
          bytes: avatar!,
        ),
      if (illustration != null)
        LumenflowArchiveFile(
          path: 'character/illustration.png',
          role: 'illustration',
          bytes: illustration!,
        ),
      for (final rawKey in stageKeys)
        () {
          final archivePath = _stageArchivePath(rawKey);
          return LumenflowArchiveFile(
            path: archivePath,
            role: _stageRole(archivePath),
            bytes: stageFiles[rawKey]!,
          );
        }(),
    ];
  }

  static String _stageArchivePath(String key) {
    final normalized = key.replaceAll('\\', '/');
    if (normalized.startsWith('character/stages/')) {
      return normalized;
    }
    final relative = normalized.startsWith('/')
        ? normalized.substring(1)
        : normalized;
    if (relative.startsWith('stages/')) {
      return 'character/$relative';
    }
    return 'character/stages/$relative';
  }

  static String _stageRole(String archivePath) {
    if (archivePath.endsWith('/avatar.png')) return 'stage_avatar';
    if (archivePath.endsWith('/illustration.png')) return 'stage_illustration';
    return 'stage_asset';
  }
}

/// 对话 `.lumenflow` 归档的纯构建/解析层。
class ConversationArchivePayload {
  const ConversationArchivePayload({
    required this.conversation,
    required this.attachments,
    this.character,
  });

  final Map<String, dynamic> conversation;
  final Map<String, List<int>> attachments;
  final CharacterArchiveFiles? character;

  static ConversationArchivePayload parse(LumenflowArchive archive) {
    if (archive.manifest.type != LumenflowArchiveType.conversation) {
      throw const FormatException('Not a conversation archive');
    }

    final conversationBytes = archive.files['conversation/conversation.json'];
    if (conversationBytes == null) {
      throw const FormatException('Missing conversation/conversation.json');
    }

    final decoded = jsonDecode(utf8.decode(conversationBytes));
    if (decoded is! Map) {
      throw const FormatException('Invalid conversation JSON');
    }

    final attachments = <String, List<int>>{};
    final stageFiles = <String, List<int>>{};
    for (final entry in archive.files.entries) {
      if (entry.key.startsWith('conversation/attachments/')) {
        attachments[entry.key] = entry.value;
      } else if (entry.key.startsWith('character/stages/')) {
        stageFiles[entry.key] = entry.value;
      }
    }

    final xml = archive.files['character/character.xml'];
    CharacterArchiveFiles? character;
    if (xml != null) {
      character = CharacterArchiveFiles(
        meta: archive.files['character/meta.json'],
        xml: xml,
        worldInfo: archive.files['character/world_info.json'],
        growth: archive.files['character/growth.json'],
        avatar: archive.files['character/avatar.png'],
        illustration: archive.files['character/illustration.png'],
        stageFiles: stageFiles,
      );
    } else if (archive.manifest.includesCharacter) {
      throw const FormatException('Missing character/character.xml');
    }

    return ConversationArchivePayload(
      conversation: decoded.cast<String, dynamic>(),
      attachments: attachments,
      character: character,
    );
  }

  static Future<List<int>> buildArchiveAsync({
    required Map<String, dynamic> conversation,
    required Map<String, List<int>> attachments,
    CharacterArchiveFiles? character,
    required String title,
    required String language,
    String appVersion = 'unknown',
  }) {
    final files = <LumenflowArchiveFile>[
      LumenflowArchiveFile(
        path: 'conversation/conversation.json',
        role: 'conversation',
        bytes: utf8.encode(jsonEncode(conversation)),
      ),
      for (final entry in attachments.entries)
        LumenflowArchiveFile(
          path: _attachmentArchivePath(entry.key),
          role: 'attachment',
          bytes: entry.value,
        ),
      if (character != null) ...character.toArchiveFiles(),
    ];

    final manifest = LumenflowManifest(
      type: LumenflowArchiveType.conversation,
      created: DateTime.now().toUtc(),
      appVersion: appVersion,
      title: title,
      language: language,
      includesCharacter: character != null,
      files: const [],
    );

    return LumenflowArchive.writeAsync(manifest, files);
  }

  static List<int> buildArchive({
    required Map<String, dynamic> conversation,
    required Map<String, List<int>> attachments,
    CharacterArchiveFiles? character,
    required String title,
    required String language,
    String appVersion = 'unknown',
  }) {
    final files = <LumenflowArchiveFile>[
      LumenflowArchiveFile(
        path: 'conversation/conversation.json',
        role: 'conversation',
        bytes: utf8.encode(jsonEncode(conversation)),
      ),
      for (final entry in attachments.entries)
        LumenflowArchiveFile(
          path: _attachmentArchivePath(entry.key),
          role: 'attachment',
          bytes: entry.value,
        ),
      if (character != null) ...character.toArchiveFiles(),
    ];

    final manifest = LumenflowManifest(
      type: LumenflowArchiveType.conversation,
      created: DateTime.now().toUtc(),
      appVersion: appVersion,
      title: title,
      language: language,
      includesCharacter: character != null,
      files: const [],
    );

    return LumenflowArchive.write(manifest, files);
  }

  static String _attachmentArchivePath(String key) {
    final normalized = key.replaceAll('\\', '/');
    if (normalized.startsWith('conversation/attachments/')) {
      return normalized;
    }
    final relative = normalized.startsWith('/')
        ? normalized.substring(1)
        : normalized;
    return 'conversation/attachments/$relative';
  }
}
