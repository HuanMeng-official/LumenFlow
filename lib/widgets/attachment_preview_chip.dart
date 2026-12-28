import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../models/attachment.dart';

/// 输入框上方的待发送附件预览（连续超椭圆卡片 + AppButton 关闭交互）。
class AttachmentPreviewChip extends StatelessWidget {
  const AttachmentPreviewChip({
    super.key,
    required this.attachment,
    required this.sizeLabel,
    required this.onRemove,
  });

  final Attachment attachment;
  final String sizeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final secondary = AppColors.labelSecondary(context);
    final border = AppColors.hairline(context);
    final label = AppColors.label(context);

    final isImage = attachment.type == AttachmentType.image;
    final hasLocalFile =
        attachment.filePath != null && attachment.filePath!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(right: 6, bottom: 4),
      child: AppSurface(
        key: const ValueKey('attachment-preview-surface'),
        tier: AppSurfaceTier.elevated,
        radius: AppRadius.md,
        showBorder: true,
        showShadow: true,
        padding: const EdgeInsets.fromLTRB(8, 7, 6, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isImage && hasLocalFile)
              _buildImageThumbnail(attachment.filePath!, border, secondary)
            else
              Container(
                width: 32,
                height: 32,
                decoration: AppShape.decoration(
                  radius: 8,
                  color: AppColors.fillSoft(context),
                ),
                child: Icon(
                  _getAttachmentIcon(attachment.type),
                  size: 16,
                  color: secondary,
                ),
              ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (MediaQuery.sizeOf(context).width * 0.25).clamp(
                  80.0,
                  160.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    attachment.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.footnote(
                      context,
                      color: label,
                    ).copyWith(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    sizeLabel,
                    style: AppTypography.caption(
                      context,
                      color: secondary,
                    ).copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            AppButton(
              icon: CupertinoIcons.xmark,
              iconSize: 12.5,
              compact: true,
              radius: AppRadius.pill,
              padding: const EdgeInsets.all(5),
              tintColor: secondary,
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageThumbnail(
    String filePath,
    Color borderColor,
    Color fallbackColor,
  ) {
    return Container(
      width: 36,
      height: 36,
      decoration: AppShape.decoration(
        radius: 7,
        side: BorderSide(color: borderColor, width: 0.5),
      ),
      child: AppSquircleClip(
        radius: 7,
        child: Image.file(
          File(filePath),
          fit: BoxFit.cover,
          cacheWidth: 80,
          cacheHeight: 80,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              alignment: Alignment.center,
              child: Icon(
                _getAttachmentIcon(AttachmentType.image),
                size: 16,
                color: fallbackColor,
              ),
            );
          },
        ),
      ),
    );
  }

  IconData _getAttachmentIcon(AttachmentType type) {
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
}
