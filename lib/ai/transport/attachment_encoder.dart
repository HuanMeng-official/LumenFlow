import 'dart:io';

import '../../l10n/app_localizations.dart';
import '../../models/attachment.dart';
import '../../services/file_service.dart';
import '../../utils/path_utils.dart';
import '../contracts/ai_content_part.dart';
import '../tools/attachment_tool_context.dart';

/// Result of encoding a user message + its attachments for the unified AI layer.
class EncodedUserMessage {
  const EncodedUserMessage({
    required this.text,
    required this.parts,
    this.textToolContext,
  });

  /// Primary text representation (used when there are no media parts).
  final String text;

  /// Structured multimodal parts (empty if pure text).
  final List<AIContentPart> parts;

  /// Non-null when text attachments were routed to `builtin__read_attachment`.
  final AttachmentToolContext? textToolContext;
}

/// Encodes local/remote [Attachment]s into provider-neutral [AIContentPart]s
/// while routing text files to [AttachmentToolContext] whenever tool calling is
/// enabled.
class AttachmentEncoder {
  AttachmentEncoder({FileService? fileService})
      : _fileService = fileService ?? FileService();

  static const int maxFileSizeForBase64 = 25 * 1024 * 1024;
  static const int maxFileSizeForTextExtraction = 10 * 1024 * 1024;
  static const int maxTotalAttachmentsSize = 50 * 1024 * 1024;

  final FileService _fileService;

  Future<EncodedUserMessage> encode({
    required String message,
    required List<Attachment> attachments,
    required AppLocalizations l10n,
    required bool useTextAttachmentTool,
  }) async {
    if (attachments.isEmpty) {
      return EncodedUserMessage(text: message, parts: const []);
    }

    final attachmentsDirPath = await PathUtils.getAttachmentsDirPath();
    var totalSize = 0;
    for (final attachment in attachments) {
      if (attachment.filePath != null &&
          await PathUtils.isPathWithinDirectory(
            attachment.filePath!,
            attachmentsDirPath,
          ) &&
          await _fileService.fileExists(attachment.filePath!)) {
        totalSize += await _fileService.getFileSize(attachment.filePath!);
      } else {
        totalSize += attachment.fileSize ?? 0;
      }
    }
    if (totalSize > maxTotalAttachmentsSize) {
      throw Exception(
        l10n.providerTotalSizeExceeded(maxTotalAttachmentsSize ~/ (1024 * 1024)),
      );
    }

    final textEntries = <AttachmentToolEntry>[];
    final nonToolAttachments = <Attachment>[];

    if (useTextAttachmentTool) {
      for (final attachment in attachments) {
        if (AttachmentToolContext.isTextAttachment(attachment)) {
          textEntries.add(
            AttachmentToolEntry(
              id: 'att${textEntries.length + 1}',
              attachment: attachment,
            ),
          );
        } else {
          nonToolAttachments.add(attachment);
        }
      }
    } else {
      nonToolAttachments.addAll(attachments);
    }

    final textToolContext = textEntries.isEmpty
        ? null
        : AttachmentToolContext.fromEntries(textEntries);

    final effectiveText = textToolContext == null
        ? message
        : message.trim().isEmpty
        ? textToolContext.manifest
        : '$message\n\n${textToolContext.manifest}';

    if (nonToolAttachments.isEmpty) {
      return EncodedUserMessage(
        text: effectiveText,
        parts: const [],
        textToolContext: textToolContext,
      );
    }

    final parts = <AIContentPart>[];
    if (effectiveText.isNotEmpty) {
      parts.add(AITextPart(effectiveText));
    }

    var hasMedia = false;
    for (final attachment in nonToolAttachments) {
      final encoded = await _encodeSingleAttachment(attachment, l10n);
      if (encoded is AIMediaPart) {
        hasMedia = true;
      }
      parts.add(encoded);
    }

    if (!hasMedia) {
      final combinedText = parts
          .whereType<AITextPart>()
          .map((part) => part.text)
          .where((text) => text.isNotEmpty)
          .join('\n\n');
      return EncodedUserMessage(
        text: combinedText,
        parts: const [],
        textToolContext: textToolContext,
      );
    }

    return EncodedUserMessage(
      text: effectiveText,
      parts: parts,
      textToolContext: textToolContext,
    );
  }

  Future<AIContentPart> _encodeSingleAttachment(
    Attachment attachment,
    AppLocalizations l10n,
  ) async {
    try {
      final hasHttpUrl = attachment.url != null &&
          (attachment.url!.startsWith('http://') ||
              attachment.url!.startsWith('https://'));

      final mimeType = _effectiveMimeType(attachment);
      final mediaType = _mediaTypeFor(mimeType, attachment.fileName);

      final attachmentsDirPath = await PathUtils.getAttachmentsDirPath();
      final isAllowedPath =
          attachment.filePath != null &&
          await PathUtils.isPathWithinDirectory(
            attachment.filePath!,
            attachmentsDirPath,
          );
      if (!isAllowedPath ||
          !await _fileService.fileExists(attachment.filePath!)) {
        if (hasHttpUrl && mediaType != null) {
          return AIMediaPart(
            mediaType: mediaType,
            mimeType: mimeType,
            base64Data: '',
            url: attachment.url,
            fileName: attachment.fileName,
          );
        }
        return AITextPart(l10n.providerFileNotFound(attachment.fileName));
      }

      final file = File(attachment.filePath!);
      // 始终以磁盘真实文件大小为准，防止伪造或缺失元数据绕过体积上限。
      final fileSize = await _fileService.getFileSize(attachment.filePath!);

      if (fileSize > maxFileSizeForBase64) {
        return AITextPart(
          l10n.providerFileTooLarge(
            attachment.fileName,
            _formatFileSize(fileSize),
          ),
        );
      }

      if (mediaType != null) {
        final rawBase64 = await _fileService.getFileBase64(file);
        final cleanBase64 =
            rawBase64.contains(',') ? rawBase64.split(',').last : rawBase64;
        return AIMediaPart(
          mediaType: mediaType,
          mimeType: mimeType,
          base64Data: cleanBase64,
          url: hasHttpUrl ? attachment.url : null,
          fileName: attachment.fileName,
        );
      }

      if (fileSize <= maxFileSizeForTextExtraction) {
        try {
          final text = await _fileService.readTextFile(file);
          return AITextPart(
            l10n.providerFileContent(
              attachment.fileName,
              _formatFileSize(fileSize),
              text,
            ),
          );
        } catch (_) {
          return AITextPart(
            l10n.providerAttachmentCannotRead(
              attachment.fileName,
              _formatFileSize(fileSize),
              attachment.mimeType ?? l10n.unknownMimeType,
            ),
          );
        }
      }

      return AITextPart(
        l10n.providerAttachmentInfo(
          attachment.fileName,
          _formatFileSize(fileSize),
          attachment.mimeType ?? l10n.unknownMimeType,
        ),
      );
    } catch (error) {
      return AITextPart(
        l10n.providerFileProcessError(attachment.fileName, error.toString()),
      );
    }
  }

  static String _effectiveMimeType(Attachment attachment) {
    final raw = attachment.mimeType?.trim().toLowerCase() ?? '';
    if (raw.isNotEmpty) return raw;
    final lower = attachment.fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.mp4')) return 'video/mp4';
    if (lower.endsWith('.mov')) return 'video/quicktime';
    if (lower.endsWith('.webm')) return 'video/webm';
    if (lower.endsWith('.mp3')) return 'audio/mpeg';
    if (lower.endsWith('.wav')) return 'audio/wav';
    if (lower.endsWith('.ogg')) return 'audio/ogg';
    if (lower.endsWith('.m4a')) return 'audio/mp4';
    return 'application/octet-stream';
  }

  static AIMediaType? _mediaTypeFor(String mimeType, String fileName) {
    if (mimeType.startsWith('image/')) return AIMediaType.image;
    if (mimeType == 'application/pdf' ||
        fileName.toLowerCase().endsWith('.pdf')) {
      return AIMediaType.pdf;
    }
    if (mimeType.startsWith('video/')) return AIMediaType.video;
    if (mimeType.startsWith('audio/')) return AIMediaType.audio;
    return null;
  }

  static String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
