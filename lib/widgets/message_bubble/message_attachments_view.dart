import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/attachment.dart';
import '../../screens/image_preview_screen.dart';
import '../../utils/file_save_utils.dart';
import '../../utils/platform_utils.dart';

/// Renders an attachment row or assistant-generated image card inside a message bubble.
class MessageAttachmentCard extends StatelessWidget {
  const MessageAttachmentCard({
    super.key,
    required this.attachment,
    required this.isUser,
    required this.brightness,
  });

  final Attachment attachment;
  final bool isUser;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final isImage = attachment.type == AttachmentType.image;
    final hasLocalFile =
        attachment.filePath != null && attachment.filePath!.isNotEmpty;
    final isDark = brightness == Brightness.dark;

    if (!isUser && isImage && hasLocalFile) {
      return _buildGeneratedImageCard(context, isDark);
    }

    final card = Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: SwiftShape.decoration(
        radius: SwiftRadius.md,
        color: isUser
            ? CupertinoColors.white.withValues(alpha: 0.18)
            : (isDark
                  ? const Color(0xFFFFFFFF).withValues(alpha: 0.08)
                  : const Color(0xFFFFFFFF).withValues(alpha: 0.64)),
        side: BorderSide(
          color: isUser
              ? CupertinoColors.white.withValues(alpha: 0.32)
              : (isDark
                    ? const Color(0xFFFFFFFF).withValues(alpha: 0.14)
                    : const Color(0xFFFFFFFF).withValues(alpha: 0.85)),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          if (isImage && hasLocalFile)
            _buildImageThumbnail(context, attachment.filePath!)
          else
            Container(
              width: 36,
              height: 36,
              decoration: SwiftShape.decoration(
                radius: 9,
                color: isUser
                    ? CupertinoColors.white.withValues(alpha: 0.16)
                    : SwiftColors.fillSoft(context),
              ),
              child: Icon(
                _getAttachmentIcon(attachment.type),
                size: 18,
                color: isUser
                    ? CupertinoColors.white
                    : SwiftColors.labelSecondary(context),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.fileName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isUser
                        ? CupertinoColors.white
                        : SwiftColors.label(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (attachment.fileSize != null)
                  Text(
                    _formatFileSize(attachment.fileSize!),
                    style: TextStyle(
                      fontSize: 12,
                      color: isUser
                          ? CupertinoColors.white.withValues(alpha: 0.78)
                          : SwiftColors.labelSecondary(context),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    if (isImage && hasLocalFile) {
      return SwiftPressable(
        onPressed: () => _showImagePreview(context, attachment.filePath!),
        radius: SwiftRadius.md,
        pressedScale: 0.98,
        child: card,
      );
    }
    return card;
  }

  Widget _buildGeneratedImageCard(BuildContext context, bool isDark) {
    final filePath = attachment.filePath!;
    final pixelWidth = (380 * MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(512, 1280);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 420),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SwiftRadius.lg),
            border: Border.all(
              color: isDark
                  ? CupertinoColors.white.withValues(alpha: 0.14)
                  : CupertinoColors.black.withValues(alpha: 0.08),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: CupertinoColors.black.withValues(
                  alpha: isDark ? 0.32 : 0.10,
                ),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: SwiftSquircleClip(
            radius: SwiftRadius.lg,
            child: Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showImagePreview(context, filePath),
                  child: Image.file(
                    File(filePath),
                    fit: BoxFit.contain,
                    cacheWidth: pixelWidth,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 240,
                        height: 160,
                        alignment: Alignment.center,
                        color: SwiftColors.fillSoft(context),
                        child: Icon(
                          CupertinoIcons.photo,
                          size: 28,
                          color: SwiftColors.labelSecondary(context),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: SwiftMaterialSurface(
                    tier: SwiftMaterialTier.elevated,
                    radius: SwiftRadius.pill,
                    showBorder: true,
                    showShadow: true,
                    child: SwiftPressable(
                      onPressed: () => _saveGeneratedImage(context),
                      radius: SwiftRadius.pill,
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        CupertinoIcons.arrow_down_to_line,
                        size: 14.5,
                        color: SwiftColors.label(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveGeneratedImage(BuildContext context) async {
    final filePath = attachment.filePath;
    if (filePath == null || filePath.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      final bytes = await File(filePath).readAsBytes();
      final result = await saveExportBytes(
        fileName: _sanitizeExportFileName(attachment.fileName),
        bytes: bytes,
      );
      if (!context.mounted || result.isCancelled) return;
      showSwiftToast(
        context,
        message: l10n.exportSaved,
        tone: SwiftToastTone.success,
      );
    } catch (_) {
      if (!context.mounted) return;
      showSwiftToast(
        context,
        message: l10n.saveFailed,
        tone: SwiftToastTone.error,
      );
    }
  }

  Widget _buildImageThumbnail(BuildContext context, String filePath) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUser
              ? SwiftColors.accent(context).withValues(alpha: 0.3)
              : (brightness == Brightness.dark
                    ? CupertinoColors.systemGrey4.darkColor
                    : CupertinoColors.systemGrey4.color),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(filePath),
          fit: BoxFit.cover,
          cacheWidth: 96, // 2x for retina displays
          cacheHeight: 96,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              alignment: Alignment.center,
              child: Icon(
                _getAttachmentIcon(AttachmentType.image),
                size: 20,
                color: isUser
                    ? SwiftColors.accent(context)
                    : (brightness == Brightness.dark
                          ? CupertinoColors.systemGrey.darkColor
                          : CupertinoColors.systemGrey.color),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showImagePreview(BuildContext context, String filePath) {
    if (useWideLayout(MediaQuery.sizeOf(context))) {
      final l10n = AppLocalizations.of(context)!;
      showSwiftModalWindow<void>(
        context: context,
        title: l10n.imagePreview,
        maxWidth: 860,
        maxHeight: 660,
        builder: (_) => ImagePreviewScreen(
          imagePath: filePath,
          embedded: true,
        ),
      );
      return;
    }
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (context) => ImagePreviewScreen(imagePath: filePath),
      ),
    );
  }

  static String _sanitizeExportFileName(String raw) {
    var name = raw
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'[\u0000-\u001F]'), '')
        .trim();
    if (name.isEmpty || name == '.' || name == '..') {
      return 'image.png';
    }
    if (name.length > 120) {
      name = name.substring(0, 120);
    }
    return name;
  }

  static IconData _getAttachmentIcon(AttachmentType type) {
    switch (type) {
      case AttachmentType.image:
        return CupertinoIcons.photo;
      case AttachmentType.document:
        return CupertinoIcons.doc;
      case AttachmentType.audio:
        return CupertinoIcons.music_note;
      case AttachmentType.video:
        return CupertinoIcons.videocam;
      case AttachmentType.other:
        return CupertinoIcons.paperclip;
    }
  }

  static String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}
