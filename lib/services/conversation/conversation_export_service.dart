import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../l10n/app_localizations.dart';
import '../../models/attachment.dart';
import '../../models/conversation.dart';
import '../../models/conversation_memory.dart';
import '../../models/memory_note.dart';
import '../../models/prompt_preset.dart';
import '../../utils/file_save_utils.dart';
import '../../utils/path_utils.dart';
import '../computer_use_preview_store.dart';
import '../conversation_archive_payload.dart';
import '../lumenflow_archive.dart';
import '../prompt_service.dart';
import '../version_service.dart';
import 'conversation_transfer_utils.dart';

/// Handles exporting conversations to JSON, TXT, PDF, ZIP, and `.lumenflow` archives.
class ConversationExportService {
  ConversationExportService({
    required this._getConversationById,
    required this._getConversationMemory,
    required this._getMemoryNotes,
    required this._promptService,
  });

  final Future<Conversation?> Function(String id) _getConversationById;
  final Future<ConversationMemory?> Function(String id) _getConversationMemory;
  final Future<List<MemoryNote>> Function(String id, {bool onlyPending})
  _getMemoryNotes;
  final PromptService _promptService;

  static pw.Font? _pdfRegularFont;
  static pw.Font? _pdfBoldFont;

  Future<(pw.Font, pw.Font)> _loadPdfFonts() async {
    final regular = _pdfRegularFont ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansSC-Regular.ttf'),
    );
    final bold = _pdfBoldFont ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansSC-Bold.ttf'),
    );
    return (regular, bold);
  }

  // 构建导出快照。内置预设只写 id；用户预设携带正文，便于跨设备恢复。
  Future<Map<String, dynamic>?> _buildPresetSnapshot(
    Conversation conversation,
    bool includePresetSnapshot,
  ) async {
    if (!includePresetSnapshot ||
        !conversation.promptPresetEnabled ||
        conversation.promptPresetId.isEmpty) {
      return null;
    }

    final preset = await _promptService.findPresetById(
      conversation.promptPresetId,
    );
    if (preset == null) {
      return {'id': conversation.promptPresetId};
    }
    if (!preset.id.startsWith('user_')) {
      return {'id': preset.id};
    }
    return {
      'id': preset.id,
      'name': preset.name,
      'author': preset.author,
      'version': preset.version,
      'content_hash': ConversationTransferUtils.presetContentHash(preset),
      'system_prompt': preset.systemPrompt,
    };
  }

  /// 导出对话为JSON格式
  Future<Map<String, dynamic>> exportConversationToJson(
    String conversationId,
    AppLocalizations l10n, {
    bool includePresetSnapshot = false,
  }) async {
    final conversation = await _getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }
    final exportable =
        await ComputerUsePreviewStore.inlineConversationForExport(conversation);
    final json = exportable.toJson();
    // 清除导出 JSON 中每条附件的本机绝对路径，避免外发或跨设备归档泄露宿主机目录与用户名。
    final rawMessages = json['messages'];
    if (rawMessages is List) {
      for (final rawMessage in rawMessages) {
        if (rawMessage is! Map) continue;
        final rawAttachments = rawMessage['attachments'];
        if (rawAttachments is! List) continue;
        for (final rawAttachment in rawAttachments) {
          if (rawAttachment is Map) {
            rawAttachment['filePath'] = null;
          }
        }
      }
    }
    final memory = await _getConversationMemory(conversationId);
    if (memory != null && !memory.isEmpty) {
      json['memory'] = memory.toJson();
    }
    final pendingNotes = await _getMemoryNotes(
      conversationId,
      onlyPending: true,
    );
    if (pendingNotes.isNotEmpty) {
      json['memory_notes'] = pendingNotes.map((note) => note.toJson()).toList();
    }
    final snapshot = await _buildPresetSnapshot(
      conversation,
      includePresetSnapshot,
    );
    if (snapshot != null) {
      json['prompt_preset_snapshot'] = snapshot;
    }
    return json;
  }

  /// 导出 v2 对话 .lumenflow 归档。
  Future<List<int>> exportConversationArchive(
    String conversationId,
    AppLocalizations l10n, {
    bool includeCharacter = false,
  }) async {
    final conversation = await _getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }

    PromptPreset? preset;
    if (includeCharacter &&
        conversation.promptPresetEnabled &&
        conversation.promptPresetId.isNotEmpty) {
      preset = await _promptService.findPresetById(
        conversation.promptPresetId,
      );
    }

    var conversationJson = await exportConversationToJson(
      conversationId,
      l10n,
    );

    final attachmentFiles = await _collectAttachmentFiles(conversation);
    final attachments = <String, List<int>>{};
    final cachedBytesByPath = <String, List<int>>{};
    var attachmentIndex = 1;
    // 按消息附件出现顺序逐条写入归档，避免同一本地文件被多条消息引用时因去重导致导入丢件。
    for (final message in conversation.messages) {
      for (final attachment in message.attachments) {
        final filePath = attachment.filePath;
        if (filePath == null || !attachmentFiles.containsKey(filePath)) {
          continue;
        }
        var bytes = cachedBytesByPath[filePath];
        if (bytes == null) {
          final file = File(filePath);
          if (!await file.exists()) continue;
          try {
            bytes = await file.readAsBytes();
          } on FileSystemException catch (error) {
            debugPrint(
              'Skipping unreadable attachment in archive export: $error',
            );
            continue;
          }
          cachedBytesByPath[filePath] = bytes;
        }
        final base = ConversationTransferUtils.safeAttachmentName(
          attachment.fileName,
          attachmentIndex,
        );
        attachments['conversation/attachments/${attachmentIndex}_$base'] =
            bytes;
        attachmentIndex++;
      }
    }

    CharacterArchiveFiles? character;
    if (includeCharacter && preset != null && !preset.isBroken) {
      final promptFile = preset.promptFile;
      final canExportCharacter = promptFile == null
          ? preset.systemPrompt.trimLeft().startsWith('<system_instruction')
          : !promptFile.toLowerCase().endsWith('.txt');
      if (canExportCharacter) {
        try {
          final characterArchiveBytes = await _promptService
              .exportCharacterCardArchive(preset);
          final characterArchive = await LumenflowArchive.readAsync(
            characterArchiveBytes,
          );
          final xml = characterArchive.files['character/character.xml'];
          if (xml != null) {
            final stageFiles = <String, List<int>>{
              for (final entry in characterArchive.files.entries)
                if (entry.key.startsWith('character/stages/'))
                  entry.key: entry.value,
            };
            character = CharacterArchiveFiles(
              meta: characterArchive.files['character/meta.json'],
              xml: xml,
              worldInfo: characterArchive.files['character/world_info.json'],
              growth: characterArchive.files['character/growth.json'],
              avatar: characterArchive.files['character/avatar.png'],
              illustration: characterArchive.files['character/illustration.png'],
              stageFiles: stageFiles,
            );
          }
        } catch (error) {
          debugPrint('Skipping character archive in conversation export: $error');
        }
      }
    }
    if (includeCharacter && character == null && preset != null) {
      // 非 XML 或无法读取的角色卡改用快照，避免整个对话导出失败。
      conversationJson = await exportConversationToJson(
        conversationId,
        l10n,
        includePresetSnapshot: true,
      );
    }

    final versionInfo = await VersionService().getVersionInfo();
    return ConversationArchivePayload.buildArchiveAsync(
      conversation: conversationJson,
      attachments: attachments,
      character: character,
      title: conversation.title,
      language: l10n.localeName,
      appVersion: versionInfo['version'] ?? 'unknown',
    );
  }

  /// 导出对话为纯文本格式
  Future<String> exportConversationToText(
    String conversationId,
    AppLocalizations l10n,
  ) async {
    final conversation = await _getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }

    final buffer = StringBuffer();
    buffer.writeln('${l10n.exportConversationTitle}${conversation.title}');
    buffer.writeln(
      '${l10n.exportCreatedTime}${conversation.createdAt.toLocal()}',
    );
    buffer.writeln(
      '${l10n.exportUpdatedTime}${conversation.updatedAt.toLocal()}',
    );
    buffer.writeln('${l10n.exportMessageCount}${conversation.messages.length}');
    buffer.writeln('=' * 40);

    for (final message in conversation.messages) {
      final sender = message.isUser ? l10n.user : l10n.aiAssistant;
      final time = message.timestamp.toLocal().toString();
      buffer.writeln('\n[$sender - $time]');
      buffer.writeln(message.content);
      if (message.reasoningContent != null &&
          message.reasoningContent!.isNotEmpty) {
        buffer.writeln('\n${l10n.exportReasoningProcess}');
        buffer.writeln(message.reasoningContent!);
      }
      if (message.attachments.isNotEmpty) {
        buffer.writeln(
          '\n${l10n.exportAttachments(message.attachments.length)}',
        );
        for (final attachment in message.attachments) {
          buffer.writeln('  - ${_formatAttachmentLabel(attachment, l10n)}');
        }
      }
    }

    return buffer.toString();
  }

  /// 导出对话为PDF格式
  Future<List<int>> exportConversationToPdf(
    String conversationId,
    AppLocalizations l10n,
  ) async {
    final conversation = await _getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }
    return _buildPdfBytes(conversation, l10n);
  }

  /// 导出对话为指定格式（包含附件）
  Future<List<int>> exportConversationWithAttachments(
    String conversationId,
    String format,
    AppLocalizations l10n, {
    bool includePresetSnapshot = false,
  }) async {
    final conversation = await _getConversationById(conversationId);
    if (conversation == null) {
      throw Exception(l10n.exportConversationNotFound);
    }

    // .lumenflow 是独立归档格式，不能走普通 ZIP 分支。
    if (format == 'lumenflow') {
      return exportConversationArchive(
        conversationId,
        l10n,
        includeCharacter: includePresetSnapshot,
      );
    }

    final attachmentFiles = await _collectAttachmentFiles(conversation);

    if (format == 'pdf') {
      return _buildPdfBytes(
        conversation,
        l10n,
        attachmentFiles: attachmentFiles,
      );
    }

    return _exportConversationToZip(
      conversation,
      format,
      attachmentFiles,
      l10n,
      includePresetSnapshot: includePresetSnapshot,
    );
  }

  /// 保存文件到设备
  Future<Map<String, String>> saveExportFile(
    String fileName,
    List<int> bytes,
  ) async {
    final result = await saveExportBytes(fileName: fileName, bytes: bytes);
    return {'filePath': result.filePath, 'locationType': result.locationType};
  }

  /// 收集对话中位于应用受管附件目录内的附件文件路径。
  Future<Map<String, Attachment>> _collectAttachmentFiles(
    Conversation conversation,
  ) async {
    final attachmentFiles = <String, Attachment>{};
    final attachmentsDirPath = await PathUtils.getAttachmentsDirPath();

    for (final message in conversation.messages) {
      for (final attachment in message.attachments) {
        if (attachment.filePath != null && attachment.filePath!.isNotEmpty) {
          if (!await PathUtils.isPathWithinDirectory(
            attachment.filePath!,
            attachmentsDirPath,
          )) {
            continue;
          }
          final file = File(attachment.filePath!);
          if (await file.exists()) {
            attachmentFiles[attachment.filePath!] = attachment;
          }
        }
      }
    }

    return attachmentFiles;
  }

  Future<List<int>> _exportConversationToZip(
    Conversation conversation,
    String format,
    Map<String, Attachment> attachmentFiles,
    AppLocalizations l10n, {
    bool includePresetSnapshot = false,
  }) async {
    final archive = Archive();

    String conversationContent;
    String conversationFileName;

    switch (format) {
      case 'txt':
        conversationContent = await exportConversationToText(
          conversation.id,
          l10n,
        );
        conversationFileName = 'conversation.txt';
        break;
      case 'json':
        final jsonData = await exportConversationToJson(
          conversation.id,
          l10n,
          includePresetSnapshot: includePresetSnapshot,
        );
        conversationContent = jsonEncode(jsonData);
        conversationFileName = 'conversation.json';
        break;
      default:
        throw Exception(l10n.exportUnsupportedFormat(format));
    }

    final conversationBytes = utf8.encode(conversationContent);
    archive.addFile(
      ArchiveFile(
        conversationFileName,
        conversationBytes.length,
        conversationBytes,
      ),
    );

    if (attachmentFiles.isNotEmpty) {
      final usedNames = <String>{};

      for (final entry in attachmentFiles.entries) {
        final filePath = entry.key;
        final attachment = entry.value;
        final file = File(filePath);

        if (!await file.exists()) continue;
        final List<int> fileBytes;
        try {
          fileBytes = await file.readAsBytes();
        } on FileSystemException catch (error) {
          debugPrint('Skipping unreadable attachment in zip export: $error');
          continue;
        }

        // 生成唯一且安全的文件名，避免 ZIP 路径遍历
        var baseName = ConversationTransferUtils.sanitizeAttachmentName(
          attachment.fileName,
        );
        if (baseName.isEmpty) {
          baseName = 'attachment_${usedNames.length + 1}';
        }
        var zipPath = 'attachments/$baseName';
        var counter = 1;

        while (usedNames.contains(zipPath)) {
          final ext = baseName.contains('.')
              ? baseName.substring(baseName.lastIndexOf('.'))
              : '';
          final nameWithoutExt = ext.isNotEmpty
              ? baseName.substring(0, baseName.lastIndexOf('.'))
              : baseName;
          zipPath = 'attachments/${nameWithoutExt}_($counter)$ext';
          counter++;
        }

        usedNames.add(zipPath);
        archive.addFile(ArchiveFile(zipPath, fileBytes.length, fileBytes));
      }
    }

    final zipEncoder = ZipEncoder();
    return zipEncoder.encode(archive);
  }

  Future<List<int>> _buildPdfBytes(
    Conversation conversation,
    AppLocalizations l10n, {
    Map<String, Attachment>? attachmentFiles,
  }) async {
    final (regularFont, boldFont) = await _loadPdfFonts();
    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: regularFont,
        bold: boldFont,
        italic: regularFont,
        boldItalic: boldFont,
      ),
    );

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  conversation.title,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                '${l10n.exportCreatedTime}${conversation.createdAt.toLocal()}',
              ),
              pw.Text(
                '${l10n.exportUpdatedTime}${conversation.updatedAt.toLocal()}',
              ),
              pw.Text(
                '${l10n.exportMessageCount}${conversation.messages.length}',
              ),
              pw.Divider(),
              pw.SizedBox(height: 20),
            ],
          );
        },
      ),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(72.0),
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        build: (pw.Context context) {
          final messageWidgets = <pw.Widget>[];

          for (final message in conversation.messages) {
            final sender = message.isUser ? l10n.user : l10n.aiAssistant;
            final time = message.timestamp.toLocal().toString();
            final borderColor = message.isUser
                ? PdfColors.blue
                : PdfColors.green;

            final messageWidget = pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 25),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left: pw.BorderSide(color: borderColor, width: 4),
                ),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          sender,
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: borderColor,
                          ),
                        ),
                      ),
                      pw.Text(
                        time,
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    message.content,
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                  if (message.reasoningContent != null &&
                      message.reasoningContent!.isNotEmpty)
                    pw.Container(
                      margin: const pw.EdgeInsets.only(top: 12),
                      padding: const pw.EdgeInsets.all(8),
                      decoration: const pw.BoxDecoration(
                        borderRadius: pw.BorderRadius.all(
                          pw.Radius.circular(4),
                        ),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            l10n.exportThinkingProcess,
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.grey,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            message.reasoningContent!,
                            style: pw.TextStyle(
                              fontSize: 11,
                              color: PdfColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (message.attachments.isNotEmpty)
                    attachmentFiles != null
                        ? _buildAttachmentsWidget(
                            message.attachments,
                            attachmentFiles,
                            l10n,
                          )
                        : _buildAttachmentListWidget(message.attachments, l10n),
                ],
              ),
            );

            messageWidgets.add(messageWidget);
          }

          return messageWidgets;
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildAttachmentListWidget(
    List<Attachment> attachments,
    AppLocalizations l10n,
  ) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 12),
      padding: const pw.EdgeInsets.all(8),
      decoration: const pw.BoxDecoration(
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            l10n.exportAttachmentsLabel,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey,
            ),
          ),
          pw.SizedBox(height: 5),
          for (final attachment in attachments)
            pw.Text(
              '  • ${_formatAttachmentLabel(attachment, l10n)}',
              style: pw.TextStyle(fontSize: 11, color: PdfColors.grey),
            ),
        ],
      ),
    );
  }

  pw.Widget _buildAttachmentsWidget(
    List<Attachment> attachments,
    Map<String, Attachment> attachmentFiles,
    AppLocalizations l10n,
  ) {
    final attachmentWidgets = <pw.Widget>[];

    for (final attachment in attachments) {
      // 仅使用经 _collectAttachmentFiles 目录边界校验过的受管附件路径。
      String? filePath;
      if (attachment.filePath != null &&
          attachmentFiles.containsKey(attachment.filePath)) {
        filePath = attachment.filePath;
      } else {
        for (final entry in attachmentFiles.entries) {
          if (entry.value.id == attachment.id) {
            filePath = entry.key;
            break;
          }
        }
      }

      if (filePath == null || !File(filePath).existsSync()) {
        // 文件不存在时仅展示安全提示，不泄露本机文件路径。
        attachmentWidgets.add(
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  _formatAttachmentLabel(attachment, l10n),
                  style: pw.TextStyle(fontSize: 11, color: PdfColors.grey),
                ),
                pw.Text(
                  l10n.exportAttachmentNotFound,
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.red),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      final file = File(filePath);
      try {
        if (attachment.type == AttachmentType.image) {
          // 图片附件：限制最大 25MB 后读取缩略图，避免大图 OOM
          const maxPdfImageBytes = 25 * 1024 * 1024;
          if (file.lengthSync() > maxPdfImageBytes) {
            attachmentWidgets.add(
              _buildFileInfoWidget(
                attachment,
                l10n,
                l10n.exportImageTooLargeOmitted,
              ),
            );
            continue;
          }
          final fileBytes = file.readAsBytesSync();
          try {
            final image = pw.MemoryImage(fileBytes);
            attachmentWidgets.add(
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 12),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      _formatAttachmentLabel(attachment, l10n),
                      style: pw.TextStyle(fontSize: 11, color: PdfColors.grey),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Container(
                      constraints: const pw.BoxConstraints(
                        maxWidth: 300,
                        maxHeight: 200,
                      ),
                      child: pw.Image(image),
                    ),
                  ],
                ),
              ),
            );
          } catch (_) {
            attachmentWidgets.add(
              _buildFileInfoWidget(attachment, l10n, l10n.exportImageLoadFailed),
            );
          }
        } else if (attachment.type == AttachmentType.document) {
          // 文档附件：仅读取前 5000 字节，避免整文件读入内存
          if (attachment.mimeType?.startsWith('text/') == true ||
              attachment.fileName.toLowerCase().endsWith('.txt') ||
              attachment.fileName.toLowerCase().endsWith('.md')) {
            try {
              final raf = file.openSync();
              final List<int> previewBytes;
              try {
                previewBytes = raf.readSync(5000);
              } finally {
                raf.closeSync();
              }
              final content = utf8.decode(
                previewBytes,
                allowMalformed: true,
              );
              attachmentWidgets.add(
                pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 12),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        _formatAttachmentLabel(attachment, l10n),
                        style: pw.TextStyle(
                          fontSize: 11,
                          color: PdfColors.grey,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Container(
                        padding: const pw.EdgeInsets.all(8),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(
                            color: PdfColors.grey,
                            width: 0.5,
                          ),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(4),
                          ),
                        ),
                        child: pw.Text(
                          content,
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey,
                          ),
                          maxLines: 20,
                          overflow: pw.TextOverflow.clip,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } catch (_) {
              attachmentWidgets.add(
                _buildFileInfoWidget(
                  attachment,
                  l10n,
                  l10n.exportContentPreviewFailed,
                ),
              );
            }
          } else {
            attachmentWidgets.add(
              _buildFileInfoWidget(attachment, l10n, l10n.exportDocumentFile),
            );
          }
        } else {
          attachmentWidgets.add(
            _buildFileInfoWidget(
              attachment,
              l10n,
              l10n.exportTypedFile(attachment.type.name),
            ),
          );
        }
      } catch (_) {
        attachmentWidgets.add(
          _buildFileInfoWidget(attachment, l10n, l10n.exportFileReadFailed),
        );
      }
    }

    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 12),
      padding: const pw.EdgeInsets.all(8),
      decoration: const pw.BoxDecoration(
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            l10n.exportAttachmentsLabel,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey,
            ),
          ),
          pw.SizedBox(height: 5),
          ...attachmentWidgets,
        ],
      ),
    );
  }

  String _formatAttachmentLabel(
    Attachment attachment,
    AppLocalizations l10n,
  ) {
    final size = attachment.fileSize;
    if (size == null) return attachment.fileName;
    return '${attachment.fileName} ($size${l10n.exportBytes})';
  }

  pw.Widget _buildFileInfoWidget(
    Attachment attachment,
    AppLocalizations l10n,
    String description,
  ) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            _formatAttachmentLabel(attachment, l10n),
            style: pw.TextStyle(fontSize: 11, color: PdfColors.grey),
          ),
          if (description.isNotEmpty)
            pw.Text(
              description,
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
            ),
        ],
      ),
    );
  }
}
