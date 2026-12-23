import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:path/path.dart' as p;

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../utils/file_save_utils.dart';

class ImagePreviewScreen extends StatelessWidget {
  final String imagePath;
  final bool embedded;

  const ImagePreviewScreen({
    super.key,
    required this.imagePath,
    this.embedded = false,
  });

  Future<void> _saveImage(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      final name = p.basename(imagePath);
      final result = await saveExportBytes(
        fileName: name.isNotEmpty ? name : 'lumenflow_image.png',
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewer = Center(
      child: InteractiveViewer(
        boundaryMargin: const EdgeInsets.all(100.0),
        minScale: 0.1,
        maxScale: 4.0,
        child: Image.file(
          File(imagePath),
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    CupertinoIcons.exclamationmark_triangle,
                    size: 48,
                    color: SwiftColors.red(context),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.unableToLoadImage,
                    style: SwiftTypography.body(context),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    if (embedded) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: viewer,
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: SwiftMaterialSurface(
              tier: SwiftMaterialTier.elevated,
              radius: SwiftRadius.pill,
              showBorder: true,
              showShadow: true,
              child: SwiftPressable(
                onPressed: () => _saveImage(context),
                radius: SwiftRadius.pill,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.arrow_down_to_line,
                      size: 14.5,
                      color: SwiftColors.label(context),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.save,
                      style: SwiftTypography.body(
                        context,
                        color: SwiftColors.label(context),
                      ).copyWith(fontSize: 13.5, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return CupertinoPageScaffold(
      backgroundColor: SwiftColors.groupedCanvas(context),
      navigationBar: buildSwiftNavigationBar(
        context,
        middle: Text(l10n.imagePreview),
        leading: SwiftButton(
          icon: CupertinoIcons.xmark,
          iconSize: 16,
          compact: true,
          tintColor: SwiftColors.label(context),
          onPressed: () => Navigator.of(context).pop(),
        ),
        trailing: SwiftButton(
          icon: CupertinoIcons.arrow_down_to_line,
          iconSize: 16,
          compact: true,
          tintColor: SwiftColors.label(context),
          onPressed: () => _saveImage(context),
        ),
      ),
      child: DecoratedBox(
        decoration: SwiftColors.atmosphericDecoration(context),
        child: viewer,
      ),
    );
  }
}
