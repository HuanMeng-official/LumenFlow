import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../models/attachment.dart';
import '../../models/conversation.dart';
import '../../models/conversation_memory.dart';
import '../../models/memory_note.dart';
import '../../models/message.dart';
import '../../utils/path_utils.dart';
import '../conversation_database.dart';
import '../file_service.dart';
import '../memory_transfer.dart';

/// Handles forking an existing conversation at a given message boundary.
class ConversationForkService {
  ConversationForkService({
    required this._db,
    required this._getConversationById,
    required this._getConversationMemory,
    required this._getMemoryNotes,
    required this._setCurrentConversationId,
    required this._onConversationCreated,
    required this._nextForkConversationId,
  });

  final ConversationDatabase _db;
  final Future<Conversation?> Function(String id) _getConversationById;
  final Future<ConversationMemory?> Function(String id) _getConversationMemory;
  final Future<List<MemoryNote>> Function(String id, {bool onlyPending})
  _getMemoryNotes;
  final Future<void> Function(String id) _setCurrentConversationId;
  final void Function(Conversation fork) _onConversationCreated;
  final String Function() _nextForkConversationId;

  /// 从指定消息处分叉出一个新会话，源会话保持不变。
  ///
  /// 优先按 [messageId] 在完整历史中定位分叉点，避免前端分页切片导致索引偏移。
  Future<Conversation> forkConversation({
    required String sourceConversationId,
    required int messageIndex,
    String? messageId,
    required String title,
  }) async {
    final source = await _getConversationById(sourceConversationId);
    if (source == null || source.messages.isEmpty) {
      throw StateError('Conversation not found');
    }
    final resolvedIndex = (messageId != null && messageId.isNotEmpty)
        ? source.messages.indexWhere((m) => m.id == messageId)
        : messageIndex;
    if (resolvedIndex < 0 || resolvedIndex >= source.messages.length) {
      throw StateError('Message not found');
    }

    final forkId = _nextForkConversationId();
    final messages = <Message>[];
    final messageIdMap = <String, String>{};
    final fileService = FileService();
    String? attachmentsDirPath;

    for (var index = 0; index <= resolvedIndex; index++) {
      final sourceMessage = source.messages[index];
      final forkedMessageId = '${forkId}_m$index';
      messageIdMap[sourceMessage.id] = forkedMessageId;
      final attachments = <Attachment>[];
      for (
        var attachmentIndex = 0;
        attachmentIndex < sourceMessage.attachments.length;
        attachmentIndex++
      ) {
        final attachment = sourceMessage.attachments[attachmentIndex];
        // 复制附件文件，避免源会话删除后分叉会话的附件一起失效。
        String? copiedPath;
        if (attachment.filePath != null && attachment.filePath!.isNotEmpty) {
          try {
            attachmentsDirPath ??= await PathUtils.getAttachmentsDirPath();
            if (await PathUtils.isPathWithinDirectory(
              attachment.filePath!,
              attachmentsDirPath,
            )) {
              final sourceFile = File(attachment.filePath!);
              if (await sourceFile.exists()) {
                copiedPath = await fileService.saveAttachment(sourceFile);
              }
            }
          } catch (error) {
            debugPrint('Could not copy fork attachment: $error');
          }
        }
        attachments.add(
          Attachment(
            id: '${forkedMessageId}_a$attachmentIndex',
            fileName: attachment.fileName,
            filePath: copiedPath,
            url: attachment.url,
            type: attachment.type,
            fileSize: attachment.fileSize,
            mimeType: attachment.mimeType,
            createdAt: attachment.createdAt,
          ),
        );
      }

      messages.add(
        Message(
          id: forkedMessageId,
          content: sourceMessage.content,
          reasoningContent: sourceMessage.reasoningContent,
          reasoningDurationMs: sourceMessage.reasoningDurationMs,
          tokenUsage: sourceMessage.tokenUsage,
          isUser: sourceMessage.isUser,
          timestamp: sourceMessage.timestamp,
          status: sourceMessage.status == MessageStatus.sending
              ? MessageStatus.sent
              : sourceMessage.status,
          attachments: attachments,
          variants: sourceMessage.variants,
          activeVariantIndex: sourceMessage.activeVariantIndex,
          toolCalls: sourceMessage.toolCalls,
        ),
      );
    }

    final now = DateTime.now();
    final fork = Conversation(
      id: forkId,
      title: title,
      createdAt: now,
      updatedAt: now,
      messages: messages,
      thinkingMode: source.thinkingMode,
      promptPresetEnabled: source.promptPresetEnabled,
      promptPresetId: source.promptPresetId,
      platformId: source.platformId,
      model: source.model,
    );

    await _db.importConversation(fork);

    // 记忆与待合并便签也随分叉走，避免长对话首次发送时重新整理。
    try {
      final sourceMemory = await _getConversationMemory(sourceConversationId);
      if (sourceMemory != null &&
          (!sourceMemory.isEmpty ||
              sourceMemory.coveredUntilMessageId != null)) {
        final remapped = remapImportedMemory(
          sourceMemory,
          messageIdMap: messageIdMap,
          importedMessages: messages,
        );
        await _db.saveConversationMemory(forkId, remapped);
      }

      final pendingNotes = await _getMemoryNotes(
        sourceConversationId,
        onlyPending: true,
      );
      var noteIndex = 0;
      for (final note in pendingNotes) {
        final oldSource = note.sourceMessageId;
        if (oldSource != null && !messageIdMap.containsKey(oldSource)) {
          continue;
        }
        await _db.appendMemoryNote(
          MemoryNote(
            id: '${forkId}_note_${noteIndex++}',
            conversationId: forkId,
            kind: note.kind,
            text: note.text,
            quote: note.quote,
            reason: note.reason,
            sourceMessageId: oldSource == null ? null : messageIdMap[oldSource],
            createdAt: note.createdAt,
            status: MemoryNoteStatus.pending,
          ),
        );
      }
    } catch (error) {
      debugPrint('Could not copy fork memory: $error');
    }

    _onConversationCreated(fork);
    await _setCurrentConversationId(fork.id);
    return fork;
  }
}
