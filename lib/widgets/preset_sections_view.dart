import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_theme.dart';
import '../utils/preset_sections.dart';
import 'read_only_markdown.dart';

/// 只读的角色卡段落列表：按标签分组，超椭圆分组卡片 + Markdown 渲染。
class PresetSectionsView extends StatelessWidget {
  const PresetSectionsView({
    super.key,
    required this.sections,
    this.showLabels = true,
    this.emptyText = '—',
  });

  final List<PresetSection> sections;
  final bool showLabels;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );
    final labelColor = SwiftColors.label(context);

    if (sections.isEmpty) {
      return SwiftCard(
        radius: SwiftRadius.sm,
        color: SwiftColors.fillSoft(context),
        showBorder: false,
        padding: const EdgeInsets.all(12),
        child: Text(emptyText),
      );
    }

    return Column(
      children: [
        for (final section in sections)
          SwiftCard(
            radius: SwiftRadius.sm,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showLabels &&
                    presetSectionLabel(section.tag, l10n) != null) ...[
                  Text(
                    presetSectionLabel(section.tag, l10n)!,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                      fontFamilyFallback: fallback,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                ReadOnlyMarkdown(data: section.text),
              ],
            ),
          ),
      ],
    );
  }
}
