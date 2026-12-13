import 'dart:io';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../services/avatar_service.dart';
import '../../utils/import_file_picker.dart';
import '../../widgets/preset_metadata_fields.dart';
import '../../widgets/settings/settings_section.dart';

/// 元数据、头像与全身立绘编辑页签。
class StudioMetaTab extends StatelessWidget {
  const StudioMetaTab({
    super.key,
    required this.nameController,
    required this.descriptionController,
    required this.authorController,
    required this.versionController,
    required this.tagsController,
    required this.selectedIcon,
    required this.language,
    required this.avatarBytes,
    required this.illustrationBytes,
    required this.onIconChanged,
    required this.onLanguageChanged,
    required this.onAvatarChanged,
    required this.onIllustrationChanged,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController authorController;
  final TextEditingController versionController;
  final TextEditingController tagsController;
  final String selectedIcon;
  final String? language;
  final Uint8List? avatarBytes;
  final Uint8List? illustrationBytes;
  final ValueChanged<String> onIconChanged;
  final ValueChanged<String?> onLanguageChanged;
  final ValueChanged<Uint8List?> onAvatarChanged;
  final ValueChanged<Uint8List?> onIllustrationChanged;

  Future<void> _pickImage(
    BuildContext context, {
    required bool isIllustration,
  }) async {
    try {
      final result = await pickImportFile(
        allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
      );
      if (result == null || result.path == null) return;
      final raw = await File(result.path!).readAsBytes();
      if (raw.isEmpty) {
        throw const FormatException('Empty image file');
      }
      final normalized = isIllustration
          ? await AvatarService.normalizeAnyIllustrationToPng(raw)
          : await AvatarService.normalizeAnyImageToPng(raw);
      if (!context.mounted) return;
      if (isIllustration) {
        onIllustrationChanged(normalized);
      } else {
        onAvatarChanged(normalized);
      }
    } catch (e) {
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context)!;
      await showSwiftAlertDialog<void>(
        context: context,
        title: l10n.error,
        message: e.toString(),
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    }
  }

  String _formatImageMeta(AppLocalizations l10n, Uint8List? bytes) {
    if (bytes == null) return l10n.studioAssetUnset;
    final dims = AvatarService.readPngDimensions(bytes);
    final kb = (bytes.length / 1024).toStringAsFixed(1);
    if (dims == null) return '${l10n.studioAssetSet} · $kb KB';
    return '${dims.$1}×${dims.$2} · $kb KB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.only(top: 10, bottom: 28),
      children: [
        SettingsSection(
          title: l10n.studioMetaProfileSection,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: PresetMetadataFields(
                nameController: nameController,
                descriptionController: descriptionController,
                authorController: authorController,
                versionController: versionController,
                tagsController: tagsController,
                selectedIcon: selectedIcon,
                language: language,
                onIconChanged: onIconChanged,
                onLanguageChanged: onLanguageChanged,
              ),
            ),
          ],
        ),
        SettingsSection(
          title: l10n.studioVisualAssetsSection,
          footer: l10n.studioVisualAssetsFooter,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final avatarCard = _ImageAssetCard(
                    title: l10n.studioAvatarTitle,
                    subtitle: _formatImageMeta(l10n, avatarBytes),
                    pickLabel: avatarBytes == null
                        ? l10n.studioPickImage
                        : l10n.studioReplaceImage,
                    imageBytes: avatarBytes,
                    circular: true,
                    onPick: () => _pickImage(context, isIllustration: false),
                    onClear: avatarBytes == null
                        ? null
                        : () => onAvatarChanged(null),
                  );
                  final illustrationCard = _ImageAssetCard(
                    title: l10n.studioIllustrationTitle,
                    subtitle: _formatImageMeta(l10n, illustrationBytes),
                    pickLabel: illustrationBytes == null
                        ? l10n.studioPickImage
                        : l10n.studioReplaceImage,
                    imageBytes: illustrationBytes,
                    circular: false,
                    onPick: () => _pickImage(context, isIllustration: true),
                    onClear: illustrationBytes == null
                        ? null
                        : () => onIllustrationChanged(null),
                  );
                  if (constraints.maxWidth < 360) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        avatarCard,
                        const SizedBox(height: 12),
                        illustrationCard,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: avatarCard),
                      const SizedBox(width: 14),
                      Expanded(child: illustrationCard),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ImageAssetCard extends StatelessWidget {
  const _ImageAssetCard({
    required this.title,
    required this.subtitle,
    required this.pickLabel,
    required this.imageBytes,
    required this.circular,
    required this.onPick,
    this.onClear,
  });

  final String title;
  final String subtitle;
  final String pickLabel;
  final Uint8List? imageBytes;
  final bool circular;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  Widget _placeholder(BuildContext context) {
    return Container(
      width: circular ? 96 : 80,
      height: 96,
      decoration: BoxDecoration(
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : BorderRadius.circular(SwiftRadius.sm),
        border: Border.all(
          color: SwiftColors.hairline(context),
          width: 0.8,
        ),
      ),
      child: Icon(
        circular ? CupertinoIcons.person_crop_circle : CupertinoIcons.photo,
        size: 32,
        color: SwiftColors.labelTertiary(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SwiftColors.fillSoft(context),
        borderRadius: BorderRadius.circular(SwiftRadius.md),
        border: Border.all(color: SwiftColors.hairline(context), width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: SwiftTypography.subheadline(context, weight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SwiftTypography.caption(
              context,
              color: SwiftColors.labelSecondary(context),
              tabularFigures: true,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: Center(
              child: imageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(
                        circular ? 60 : SwiftRadius.sm,
                      ),
                      child: Image.memory(
                        imageBytes!,
                        width: circular ? 110 : 90,
                        height: 110,
                        fit: circular ? BoxFit.cover : BoxFit.contain,
                        errorBuilder: (ctx, _, _) => _placeholder(ctx),
                      ),
                    )
                  : _placeholder(context),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              SwiftButton(
                compact: true,
                label: pickLabel,
                style: SwiftButtonStyle.tinted,
                radius: SwiftRadius.pill,
                onPressed: onPick,
              ),
              if (onClear != null)
                SwiftButton(
                  compact: true,
                  icon: CupertinoIcons.trash,
                  iconSize: 14,
                  tintColor: SwiftColors.red(context),
                  onPressed: onClear,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
