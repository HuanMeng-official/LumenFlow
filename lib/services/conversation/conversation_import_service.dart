import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';
import '../../models/attachment.dart';
import '../../models/conversation.dart';
import '../../models/conversation_memory.dart';
import '../../models/memory_note.dart';
import '../../models/message.dart';
import '../../models/preset_import_result.dart';
import '../../utils/path_utils.dart';
import '../computer_use_preview_store.dart';
import '../conversation_archive_payload.dart';
import '../conversation_database.dart';
import '../file_service.dart';
import '../lumenflow_archive.dart';
import '../memory_transfer.dart';
import '../prompt_service.dart';
import '../settings_service.dart';
import 'conversation_transfer_utils.dart';

/// Handles importing conversations from JSON / `.lumenflow` archives and LAN sync upserts.
class ConversationImportService {
  ConversationImportService({
    required this._db,
    required this._promptService,
    required this._runWithoutSyncBroadcast,
    required this._onConversationUpserted,
    required this._nextImportedConversationId,
  });

  final ConversationDatabase _db;
  final PromptService _promptService;
  final Future<T> Function<T>(Future<T> Function() action)
  _runWithoutSyncBroadcast;
  final void Function(Conversation conversation) _onConversationUpserted;
  final String Function() _nextImportedConversationId;

  /// 导入 v2 .lumenflow 对话归档。
  Future<Conversation> importConversationArchive({
    required List<int> bytes,
    required AppLocalizations l10n,
    Future<bool> Function(String name)? confirmPresetImport,
  }) async {
    final ConversationArchivePayload payload;
    try {
      payload = ConversationArchivePayload.parse(
        await LumenflowArchive.readAsync(bytes),
      );
    } on FormatException catch (error) {
      if (error.message.contains('Legacy lumenflow v1') ||
          error.message.contains('Missing character')) {
        rethrow;
      }
      throw FormatException(l10n.conversationImportInvalid);
    } catch (_) {
      throw FormatException(l10n.conversationImportInvalid);
    }
    return _importConversationPayload(
      payload,
      l10n: l10n,
      confirmPresetImport: confirmPresetImport,
    );
  }

  /// 跨设备无缝流转：按原会话 ID 与原消息 ID 原地合并/更新 .lumenflow 对话归档，
  /// 不产生重复的 imported_* 副本，并保留本机已配置的模型绑定。
  Future<({Conversation conversation, bool applied})>
  upsertSyncedConversationArchive({
    required List<int> bytes,
    required AppLocalizations l10n,
    SettingsService? settingsService,
    bool preserveExistingModelBinding = true,
    bool forceOverwrite = false,
  }) async {
    final ConversationArchivePayload payload;
    try {
      payload = ConversationArchivePayload.parse(
        await LumenflowArchive.readAsync(bytes),
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw FormatException(l10n.conversationImportInvalid);
    }

    return _runWithoutSyncBroadcast(() async {
      final rawMap = payload.conversation;
      final Conversation incoming;
      try {
        incoming = Conversation.fromJson(rawMap);
      } catch (_) {
        throw FormatException(l10n.conversationImportInvalid);
      }
      if (incoming.id.trim().isEmpty) {
        throw FormatException(l10n.conversationImportInvalid);
      }

      final existing = await _db.getConversationById(incoming.id);
      if (existing != null && !forceOverwrite) {
        if (incoming.updatedAt.isBefore(existing.updatedAt)) {
          return (conversation: existing, applied: false);
        }
        if (incoming.updatedAt.isAtSameMomentAs(existing.updatedAt) &&
            incoming.messages.length <= existing.messages.length &&
            _hasIdenticalConversationSnapshot(existing, incoming)) {
          return (conversation: existing, applied: false);
        }
      }

      final syncedPresetId = await _resolveImportedPreset(
        rawMap: rawMap,
        character: payload.character,
        initialPresetId: incoming.promptPresetId,
        fallbackTitle: incoming.title,
        localeName: l10n.localeName,
        autoConfirm: true,
      );

      // 复用已有本地受管附件路径，避免重复落盘；仅新出现的附件才写入磁盘。
      final existingAttachmentsById = <String, Attachment>{};
      if (existing != null) {
        for (final msg in existing.messages) {
          for (final att in msg.attachments) {
            existingAttachmentsById[att.id] = att;
          }
        }
      }

      String? attachmentsDirPath;
      final fileService = FileService();
      final attachmentEntries = payload.attachments;
      final usedAttachmentEntries = <String>{};
      final messages = <Message>[];

      for (final message in incoming.messages) {
        final attachments = <Attachment>[];
        for (final attachment in message.attachments) {
          final entryName = ConversationTransferUtils.findAttachmentEntry(
            attachmentEntries,
            usedAttachmentEntries,
            attachment.fileName,
          );
          String? savedPath;
          int? importedSize;

          final localAtt = existingAttachmentsById[attachment.id];
          var canReuseLocal = false;
          if (localAtt != null &&
              localAtt.filePath != null &&
              localAtt.filePath!.isNotEmpty) {
            attachmentsDirPath ??= await PathUtils.getAttachmentsDirPath();
            canReuseLocal =
                await PathUtils.isPathWithinDirectory(
                  localAtt.filePath!,
                  attachmentsDirPath,
                ) &&
                await File(localAtt.filePath!).exists();
          }

          if (canReuseLocal) {
            savedPath = localAtt!.filePath;
            importedSize = localAtt.fileSize;
            if (entryName != null) {
              usedAttachmentEntries.add(entryName);
            }
          } else if (entryName != null) {
            usedAttachmentEntries.add(entryName);
            final data = attachmentEntries[entryName]!;
            savedPath = await fileService.saveAttachmentBytes(
              data,
              attachment.fileName,
            );
            importedSize = data.length;
          }

          attachments.add(
            Attachment(
              id: attachment.id,
              fileName: attachment.fileName,
              filePath: savedPath,
              url: attachment.url,
              type: attachment.type,
              fileSize: importedSize ?? attachment.fileSize,
              mimeType: attachment.mimeType,
              createdAt: attachment.createdAt,
            ),
          );
        }

        messages.add(
          Message(
            id: message.id,
            content: message.content,
            reasoningContent: message.reasoningContent,
            reasoningDurationMs: message.reasoningDurationMs,
            tokenUsage: message.tokenUsage,
            isUser: message.isUser,
            timestamp: message.timestamp,
            status: message.status == MessageStatus.sending
                ? MessageStatus.sent
                : message.status,
            attachments: attachments,
            variants: message.variants,
            activeVariantIndex: message.activeVariantIndex,
            toolCalls: message.toolCalls,
          ),
        );
      }

      String resolvedPlatformId;
      String resolvedModel;
      if (existing != null && preserveExistingModelBinding) {
        resolvedPlatformId = existing.platformId;
        resolvedModel = existing.model;
      } else {
        final sanitized = await (settingsService ?? SettingsService())
            .sanitizeConversationModelBinding(
              platformId: incoming.platformId,
              model: incoming.model,
            );
        resolvedPlatformId = sanitized.platformId;
        resolvedModel = sanitized.model;
      }

      final merged = Conversation(
        id: incoming.id,
        title: incoming.title.trim().isEmpty
            ? l10n.newConversation
            : incoming.title,
        createdAt: existing?.createdAt ?? incoming.createdAt,
        updatedAt: incoming.updatedAt,
        messages: messages,
        thinkingMode: incoming.thinkingMode,
        promptPresetEnabled: incoming.promptPresetEnabled,
        promptPresetId: syncedPresetId,
        isPinned: incoming.isPinned,
        platformId: resolvedPlatformId,
        model: resolvedModel,
      );

      final sanitizedMerged =
          ComputerUsePreviewStore.stripUntrustedPreviewPaths(merged);
      final externalizedMerged =
          await ComputerUsePreviewStore.externalizeConversation(
            sanitizedMerged,
          );
      await _db.updateConversation(externalizedMerged);

      final rawMemory = rawMap['memory'];
      if (rawMemory is Map) {
        try {
          final memory = ConversationMemory.fromJson(
            rawMemory.cast<String, dynamic>(),
          );
          if (!memory.isEmpty || memory.coveredUntilMessageId != null) {
            await _db.saveConversationMemory(merged.id, memory);
          } else {
            await _db.deleteConversationMemory(
              merged.id,
              touchUpdatedAt: false,
            );
          }
        } catch (_) {}
      } else {
        // 对端已清空或移除会话记忆时，同步清理本机陈旧记忆（不篡改对端时间戳）。
        await _db.deleteConversationMemory(merged.id, touchUpdatedAt: false);
      }

      final rawNotes = rawMap['memory_notes'];
      if (rawNotes is List) {
        final existingNotes = await _db.getMemoryNotes(merged.id);
        final existingNoteIds = existingNotes.map((n) => n.id).toSet();
        for (final rawNote in rawNotes) {
          if (rawNote is! Map) continue;
          try {
            final note = MemoryNote.fromJson(rawNote.cast<String, dynamic>());
            if (note.id.trim().isEmpty ||
                note.text.trim().isEmpty ||
                existingNoteIds.contains(note.id)) {
              continue;
            }
            await _db.appendMemoryNote(
              MemoryNote(
                id: note.id,
                conversationId: merged.id,
                kind: note.kind,
                text: note.text,
                quote: note.quote,
                reason: note.reason,
                sourceMessageId: note.sourceMessageId,
                createdAt: note.createdAt,
                status: MemoryNoteStatus.pending,
              ),
            );
            existingNoteIds.add(note.id);
          } catch (_) {}
        }
      }

      _onConversationUpserted(externalizedMerged);
      return (conversation: externalizedMerged, applied: true);
    });
  }

  /// 导入裸 JSON 对话文件（不带附件）。
  Future<Conversation> importConversationFromJson({
    required List<int> bytes,
    required AppLocalizations l10n,
    Future<bool> Function(String name)? confirmPresetImport,
  }) async {
    final Map<String, dynamic> rawMap;
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map) {
        throw const FormatException('not an object');
      }
      final map = decoded.cast<String, dynamic>();
      if (map['_format'] == 'lumenflow' || map['_type'] == 'conversation') {
        throw const FormatException('legacy lumenflow');
      }
      if (map['messages'] is! List || map['id'] is! String) {
        throw const FormatException('not a conversation');
      }
      rawMap = map;
    } catch (_) {
      throw FormatException(l10n.conversationImportInvalid);
    }

    return _importConversationPayload(
      ConversationArchivePayload(
        conversation: rawMap,
        attachments: const {},
      ),
      l10n: l10n,
      confirmPresetImport: confirmPresetImport,
    );
  }

  Future<Conversation> _importConversationPayload(
    ConversationArchivePayload payload, {
    required AppLocalizations l10n,
    Future<bool> Function(String name)? confirmPresetImport,
  }) async {
    final rawMap = payload.conversation;
    final Conversation imported;
    try {
      imported = Conversation.fromJson(rawMap);
    } catch (_) {
      throw FormatException(l10n.conversationImportInvalid);
    }

    final importedPresetId = await _resolveImportedPreset(
      rawMap: rawMap,
      character: payload.character,
      initialPresetId: imported.promptPresetId,
      fallbackTitle: imported.title,
      localeName: l10n.localeName,
      autoConfirm: false,
      confirmPresetImport: confirmPresetImport,
    );

    final conversationId = _nextImportedConversationId();
    final attachmentEntries = payload.attachments;

    final fileService = FileService();
    final usedAttachmentEntries = <String>{};
    final messages = <Message>[];
    final messageIdMap = <String, String>{};
    var messageIndex = 0;

    for (final message in imported.messages) {
      final messageId = '${conversationId}_m${messageIndex++}';
      messageIdMap[message.id] = messageId;
      final attachments = <Attachment>[];
      var attachmentIndex = 0;

      for (final attachment in message.attachments) {
        final entryName = ConversationTransferUtils.findAttachmentEntry(
          attachmentEntries,
          usedAttachmentEntries,
          attachment.fileName,
        );
        String? savedPath;
        int? importedSize;
        if (entryName != null) {
          usedAttachmentEntries.add(entryName);
          final data = attachmentEntries[entryName]!;
          savedPath = await fileService.saveAttachmentBytes(
            data,
            attachment.fileName,
          );
          importedSize = data.length;
        }

        attachments.add(
          Attachment(
            id: '${messageId}_a${attachmentIndex++}',
            fileName: attachment.fileName,
            filePath: savedPath,
            url: attachment.url,
            type: attachment.type,
            fileSize: importedSize ?? attachment.fileSize,
            mimeType: attachment.mimeType,
            createdAt: attachment.createdAt,
          ),
        );
      }

      messages.add(
        Message(
          id: messageId,
          content: message.content,
          reasoningContent: message.reasoningContent,
          reasoningDurationMs: message.reasoningDurationMs,
          tokenUsage: message.tokenUsage,
          isUser: message.isUser,
          timestamp: message.timestamp,
          status: message.status == MessageStatus.sending
              ? MessageStatus.sent
              : message.status,
          attachments: attachments,
          variants: message.variants,
          activeVariantIndex: message.activeVariantIndex,
          toolCalls: message.toolCalls,
        ),
      );
    }

    final conversation = Conversation(
      id: conversationId,
      title: imported.title.trim().isEmpty
          ? l10n.newConversation
          : imported.title,
      createdAt: imported.createdAt,
      updatedAt: DateTime.now(),
      messages: messages,
      thinkingMode: imported.thinkingMode,
      promptPresetEnabled: imported.promptPresetEnabled,
      promptPresetId: importedPresetId,
      isPinned: imported.isPinned,
      platformId: imported.platformId,
      model: imported.model,
    );

    final sanitizedConversation =
        ComputerUsePreviewStore.stripUntrustedPreviewPaths(conversation);
    final externalizedConversation =
        await ComputerUsePreviewStore.externalizeConversation(
          sanitizedConversation,
        );
    await _db.importConversation(externalizedConversation);

    /*
     * 记忆跟着对话走：消息 ID 已重新生成，需要重映射边界和来源 ID，
     * 并按新 ID 重算指纹，否则下一次发送会误判记忆失效。
     */
    final rawMemory = rawMap['memory'];
    if (rawMemory is Map) {
      try {
        final memory = ConversationMemory.fromJson(
          rawMemory.cast<String, dynamic>(),
        );
        if (!memory.isEmpty || memory.coveredUntilMessageId != null) {
          final remapped = remapImportedMemory(
            memory,
            messageIdMap: messageIdMap,
            importedMessages: messages,
          );
          await _db.saveConversationMemory(conversation.id, remapped);
        }
      } catch (_) {
        // 记忆损坏不应阻止对话导入；下次发送会按消息重建。
      }
    }

    /*
     * 主动便签也要跟着对话走：保留待合并便签，重映射来源消息并重新生成 ID，
     * 避免不同导入会话之间主键冲突。
     */
    final rawNotes = rawMap['memory_notes'];
    if (rawNotes is List) {
      var noteIndex = 0;
      for (final rawNote in rawNotes) {
        if (rawNote is! Map) continue;
        try {
          final note = MemoryNote.fromJson(rawNote.cast<String, dynamic>());
          if (note.text.trim().isEmpty) continue;

          final oldSource = note.sourceMessageId;
          final source = oldSource == null ? null : messageIdMap[oldSource];
          await _db.appendMemoryNote(
            MemoryNote(
              id: '${conversation.id}_note_${noteIndex++}',
              conversationId: conversation.id,
              kind: note.kind,
              text: note.text,
              quote: note.quote,
              reason: note.reason,
              sourceMessageId: source,
              createdAt: note.createdAt,
              status: MemoryNoteStatus.pending,
            ),
          );
        } catch (_) {
          // 单条便签损坏不影响对话导入。
        }
      }
    }

    _onConversationUpserted(externalizedConversation);
    return externalizedConversation;
  }

  /// Resolves prompt preset snapshots and embedded character cards on import/sync.
  Future<String> _resolveImportedPreset({
    required Map<String, dynamic> rawMap,
    required CharacterArchiveFiles? character,
    required String initialPresetId,
    required String fallbackTitle,
    required String localeName,
    required bool autoConfirm,
    Future<bool> Function(String name)? confirmPresetImport,
  }) async {
    var resolvedPresetId = initialPresetId;
    final rawSnapshot = rawMap['prompt_preset_snapshot'];
    if (rawSnapshot is Map) {
      final snapshot = rawSnapshot.cast<String, dynamic>();
      String? stringField(String key) {
        final value = snapshot[key];
        return value is String ? value : null;
      }

      final snapshotId = stringField('id') ?? resolvedPresetId;
      final targetId = resolvedPresetId.isNotEmpty
          ? resolvedPresetId
          : snapshotId;
      final snapshotContent = (stringField('system_prompt') ?? '').trim();
      final computedSnapshotHash = snapshotContent.isEmpty
          ? null
          : sha256
                .convert(
                  utf8.encode(
                    PromptService.normalizePresetContent(snapshotContent),
                  ),
                )
                .toString();
      final local = targetId.isEmpty
          ? null
          : await _promptService.findPresetById(targetId);

      if (local == null && snapshotContent.isNotEmpty) {
        final name = stringField('name') ?? targetId;
        final confirmed =
            autoConfirm || (await confirmPresetImport?.call(name) ?? false);
        if (confirmed) {
          final created = await _promptService.importPresetFromSnapshot(
            name: name,
            content: snapshotContent,
            author: stringField('author'),
            version: stringField('version'),
            contentHash: computedSnapshotHash,
          );
          resolvedPresetId = created.id;
        }
      } else if (local != null &&
          computedSnapshotHash != null &&
          snapshotContent.isNotEmpty) {
        final localHash = ConversationTransferUtils.presetContentHash(local);
        if (localHash != computedSnapshotHash) {
          final name = stringField('name') ?? local.name;
          final confirmed =
              autoConfirm || (await confirmPresetImport?.call(name) ?? false);
          if (confirmed) {
            final created = await _promptService.importPresetFromSnapshot(
              name: name,
              content: snapshotContent,
              author: stringField('author'),
              version: stringField('version'),
              contentHash: computedSnapshotHash,
            );
            resolvedPresetId = created.id;
          }
        }
      }
    }

    if (character != null) {
      final characterName = ConversationTransferUtils.characterName(
        character,
        fallbackTitle,
      );
      final local = resolvedPresetId.isEmpty
          ? null
          : await _promptService.findPresetById(resolvedPresetId);
      if (local == null) {
        final confirmed =
            autoConfirm ||
            confirmPresetImport == null ||
            await confirmPresetImport(characterName);
        if (confirmed) {
          final characterBytes =
              ConversationTransferUtils.buildCharacterArchive(
                character,
                characterName,
                localeName,
              );
          try {
            final created = await _promptService.importCharacterCardArchive(
              characterBytes,
            );
            resolvedPresetId = created.id;
          } on PresetDuplicateException catch (duplicate) {
            resolvedPresetId = duplicate.existing.id;
          } catch (error) {
            debugPrint(
              autoConfirm
                  ? 'Skipping embedded character card during sync: $error'
                  : 'Skipping embedded character card: $error',
            );
          }
        }
      } else {
        resolvedPresetId = local.id;
      }
    }

    return resolvedPresetId;
  }

  static bool _hasIdenticalConversationSnapshot(
    Conversation local,
    Conversation incoming,
  ) {
    if (local.title != incoming.title ||
        local.isPinned != incoming.isPinned ||
        local.thinkingMode != incoming.thinkingMode ||
        local.promptPresetEnabled != incoming.promptPresetEnabled ||
        local.promptPresetId != incoming.promptPresetId ||
        local.messages.length != incoming.messages.length) {
      return false;
    }
    for (var i = 0; i < local.messages.length; i++) {
      final a = local.messages[i];
      final b = incoming.messages[i];
      if (a.id != b.id ||
          a.content != b.content ||
          a.reasoningContent != b.reasoningContent ||
          a.status != b.status ||
          a.variants.length != b.variants.length ||
          a.toolCalls.length != b.toolCalls.length) {
        return false;
      }
    }
    return true;
  }
}
