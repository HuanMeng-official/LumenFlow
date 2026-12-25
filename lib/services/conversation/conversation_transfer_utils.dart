import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;

import '../../models/prompt_preset.dart';
import '../conversation_archive_payload.dart';
import '../lumenflow_archive.dart';
import '../prompt_service.dart';

/// Shared helper functions for conversation export/import archive handling.
class ConversationTransferUtils {
  ConversationTransferUtils._();

  static String presetContentHash(PromptPreset preset) {
    return preset.contentHash ??
        sha256
            .convert(
              utf8.encode(
                PromptService.normalizePresetContent(preset.systemPrompt),
              ),
            )
            .toString();
  }

  static String sanitizeAttachmentName(String raw) {
    var name = raw
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'[\u0000-\u001F]'), '')
        .trim();
    if (name.isEmpty || name == '.' || name == '..') {
      name = 'attachment';
    }
    if (name.length > 120) {
      name = name.substring(0, 120);
    }
    return name;
  }

  static String safeAttachmentName(String raw, int index) {
    return sanitizeAttachmentName(raw);
  }

  static String? findAttachmentEntry(
    Map<String, List<int>> entries,
    Set<String> used,
    String fileName,
  ) {
    final target = sanitizeAttachmentName(fileName);
    for (final name in entries.keys) {
      if (used.contains(name)) continue;
      final archived = path.posix.basename(name);
      final withoutIndex = archived.replaceFirst(RegExp(r'^\d+_'), '');
      if (withoutIndex == target) return name;
      // 兼容旧版归档将默认名写为 `<n>_attachment_<n>` 的情况。
      if (target == 'attachment' &&
          RegExp(r'^attachment_\d+$').hasMatch(withoutIndex)) {
        return name;
      }
    }
    // 匹配失败时宁可让附件缺失，也不要把别的附件错配给这条消息。
    return null;
  }

  static String characterName(CharacterArchiveFiles character, String fallback) {
    final meta = character.meta;
    if (meta != null) {
      try {
        final decoded = jsonDecode(utf8.decode(meta));
        if (decoded is Map) {
          final name = decoded['name'];
          if (name is String && name.trim().isNotEmpty) {
            return name.trim();
          }
        }
      } catch (_) {
        // Fall through to role_name.
      }
    }

    try {
      final xml = utf8.decode(character.xml);
      final match = RegExp(
        r'<role_name>([\s\S]*?)</role_name>',
      ).firstMatch(xml);
      final name = match?.group(1)?.trim();
      if (name != null && name.isNotEmpty) {
        return name;
      }
    } catch (_) {
      // Fall through to the conversation title.
    }
    return fallback;
  }

  static Uint8List buildCharacterArchive(
    CharacterArchiveFiles character,
    String title,
    String language,
  ) {
    final files = character.toArchiveFiles();
    final manifest = LumenflowManifest(
      type: LumenflowArchiveType.characterCard,
      created: DateTime.now().toUtc(),
      appVersion: 'unknown',
      title: title,
      language: language,
      includesCharacter: true,
      files: const [],
    );
    return Uint8List.fromList(LumenflowArchive.write(manifest, files));
  }
}
