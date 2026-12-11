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
      if (raw.isEmpty) return;
      final normalized = isIllustration
          ? await AvatarService.normalizeIllustration(raw)
          : await AvatarService.normalizePng(raw);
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
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ImageAssetCard(
                      title: l10n.studioAvatarTitle,
                      subtitle: avatarBytes == null
                          ? l10n.studioAssetUnset
                          : l10n.studioAssetSet,
                      pickLabel: avatarBytes == null
                          ? l10n.studioPickImage
                          : l10n.studioReplaceImage,
                      imageBytes: avatarBytes,
                      aspectRatio: 1,
                      circular: true,
                      onPick: () => _pickImage(context, isIllustration: false),
                      onClear: avatarBytes == null
                          ? null
                          : () => onAvatarChanged(null),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _ImageAssetCard(
                      title: l10n.studioIllustrationTitle,
                      subtitle: illustrationBytes == null
                          ? l10n.studioAssetUnset
                          : l10n.studioAssetSet,
                      pickLabel: illustrationBytes == null
                          ? l10n.studioPickImage
                          : l10n.studioReplaceImage,
                      imageBytes: illustrationBytes,
                      aspectRatio: 0.72,
                      circular: false,
                      onPick: () => _pickImage(context, isIllustration: true),
                      onClear: illustrationBytes == null
                          ? null
                          : () => onIllustrationChanged(null),
                    ),
                  ),
                ],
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
    required this.aspectRatio,
    required this.circular,
    required this.onPick,
    this.onClear,
  });

  final String title;
  final String subtitle;
  final String pickLabel;
  final Uint8List? imageBytes;
  final double aspectRatio;
  final bool circular;
  final VoidCallback onPick;
  final VoidCallback? onClear;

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
            style: SwiftTypography.caption(
              context,
              color: SwiftColors.labelSecondary(context),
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
                      ),
                    )
                  : Container(
                      width: circular ? 96 : 80,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: circular ? BoxShape.circle : BoxShape.rectangle,
                        borderRadius: circular
                            ? null
                            : BorderRadius.circular(SwiftRadius.sm),
                        border: Border.all(
                          color: SwiftColors.hairline(context),
                          width: 0.8,
                        ),
                      ),
                      child: Icon(
                        circular
                            ? CupertinoIcons.person_crop_circle
                            : CupertinoIcons.photo,
                        size: 32,
                        color: SwiftColors.labelTertiary(context),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SwiftButton(
                compact: true,
                label: pickLabel,
                style: SwiftButtonStyle.tinted,
                radius: SwiftRadius.pill,
                onPressed: onPick,
              ),
              if (onClear != null) ...[
                const SizedBox(width: 6),
                SwiftButton(
                  compact: true,
                  icon: CupertinoIcons.trash,
                  iconSize: 14,
                  tintColor: SwiftColors.red(context),
                  onPressed: onClear,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
