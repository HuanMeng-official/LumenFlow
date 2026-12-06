import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../utils/preset_icons.dart';

/// 导入与编辑预设共用的元数据表单（超椭圆输入框 + 物理按压图标/语言芯片）。
class PresetMetadataFields extends StatelessWidget {
  const PresetMetadataFields({
    super.key,
    required this.nameController,
    required this.descriptionController,
    required this.authorController,
    required this.versionController,
    required this.tagsController,
    required this.selectedIcon,
    required this.language,
    required this.onIconChanged,
    required this.onLanguageChanged,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController authorController;
  final TextEditingController versionController;
  final TextEditingController tagsController;
  final String selectedIcon;
  final String? language;
  final ValueChanged<String> onIconChanged;
  final ValueChanged<String?> onLanguageChanged;

  Widget _field(
    BuildContext context, {
    required TextEditingController controller,
    required String placeholder,
  }) {
    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      cursorColor: SwiftColors.accent(context),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      style: SwiftTypography.body(context).copyWith(fontSize: 14.5),
      placeholderStyle: SwiftTypography.body(
        context,
        color: SwiftColors.labelTertiary(context),
      ).copyWith(fontSize: 14.5),
      decoration: BoxDecoration(
        color: SwiftColors.fillSoft(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SwiftColors.hairline(context), width: 0.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = SwiftColors.labelSecondary(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(
          context,
          controller: nameController,
          placeholder: l10n.presetNamePlaceholder,
        ),
        const SizedBox(height: 8),
        _field(
          context,
          controller: descriptionController,
          placeholder: l10n.descriptionPlaceholder,
        ),
        const SizedBox(height: 8),
        _field(
          context,
          controller: authorController,
          placeholder: l10n.authorPlaceholder,
        ),
        const SizedBox(height: 8),
        _field(
          context,
          controller: versionController,
          placeholder: l10n.presetVersionPlaceholder,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.presetIconLabel,
          style: SwiftTypography.footnote(context).copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final iconName in presetIconNames)
              SwiftPressable(
                onPressed: () => onIconChanged(iconName),
                pressedScale: 0.90,
                radius: SwiftRadius.pill,
                enableHaptic: true,
                backgroundColor: selectedIcon == iconName
                    ? SwiftColors.accentFill(context)
                    : SwiftColors.fillSoft(context),
                borderSide: BorderSide(
                  color: selectedIcon == iconName
                      ? SwiftColors.accent(context)
                      : SwiftColors.hairline(context),
                  width: selectedIcon == iconName ? 1.0 : 0.5,
                ),
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: Icon(
                    presetIconForName(iconName),
                    size: 17,
                    color: selectedIcon == iconName
                        ? SwiftColors.accent(context)
                        : muted,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          l10n.presetLanguageLabel,
          style: SwiftTypography.footnote(context).copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final locale in <String?>[
              null,
              'zh',
              'en',
              'ja',
              'ko',
              'es',
              'lzh',
            ])
              SwiftPressable(
                onPressed: () => onLanguageChanged(locale),
                pressedScale: 0.94,
                radius: 10,
                enableHaptic: true,
                backgroundColor: language == locale
                    ? SwiftColors.accentFill(context)
                    : SwiftColors.fillSoft(context),
                borderSide: BorderSide(
                  color: language == locale
                      ? SwiftColors.accent(context)
                      : SwiftColors.hairline(context),
                  width: language == locale ? 1.0 : 0.5,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: Text(
                  locale ?? l10n.presetLanguageAny,
                  style: SwiftTypography.caption(
                    context,
                    color: language == locale
                        ? SwiftColors.accent(context)
                        : muted,
                    tabularFigures: false,
                  ).copyWith(
                    fontSize: 12,
                    fontWeight: language == locale
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _field(
          context,
          controller: tagsController,
          placeholder: l10n.presetTagsPlaceholder,
        ),
      ],
    );
  }
}
