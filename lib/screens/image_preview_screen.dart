import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';

class ImagePreviewScreen extends StatelessWidget {
  final String imagePath;

  const ImagePreviewScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CupertinoPageScaffold(
      backgroundColor: SwiftColors.canvas(context),
      navigationBar: buildSwiftNavigationBar(
        context,
        middle: Text(l10n.imagePreview),
        leading: SwiftButton(
          icon: CupertinoIcons.xmark,
          iconSize: 16,
          compact: true,
          style: SwiftButtonStyle.glass,
          radius: SwiftRadius.pill,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      child: SafeArea(
        child: Center(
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
        ),
      ),
    );
  }
}
