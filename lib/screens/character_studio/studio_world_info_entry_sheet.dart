import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/character_growth.dart';
import '../../models/character_studio_draft.dart';
import '../../models/world_info.dart';
import '../../utils/platform_utils.dart';
import '../../widgets/settings/settings_page_scaffold.dart';
import '../../widgets/settings/settings_section.dart';
import '../../widgets/settings/settings_switch_tile.dart';

/// 打开世界书条目的新建/编辑弹窗（桌面端居中模态，移动端全屏页面）。
Future<WorldInfoEntry?> showWorldInfoEntryEditor(
  BuildContext context, {
  WorldInfoEntry? entry,
  List<GrowthStage> availableStages = const [],
}) async {
  if (useWideLayout(MediaQuery.sizeOf(context))) {
    return showSwiftModalWindow<WorldInfoEntry>(
      context: context,
      maxWidth: 680,
      maxHeight: 650,
      showCloseButton: true,
      builder: (_) => _WorldInfoEntryEditorPage(
        entry: entry,
        availableStages: availableStages,
        embedded: true,
      ),
    );
  }
  return Navigator.of(context, rootNavigator: true).push<WorldInfoEntry>(
    CupertinoPageRoute(
      builder: (_) => _WorldInfoEntryEditorPage(
        entry: entry,
        availableStages: availableStages,
        embedded: false,
      ),
    ),
  );
}

class _WorldInfoEntryEditorPage extends StatefulWidget {
  const _WorldInfoEntryEditorPage({
    this.entry,
    required this.availableStages,
    required this.embedded,
  });

  final WorldInfoEntry? entry;
  final List<GrowthStage> availableStages;
  final bool embedded;

  @override
  State<_WorldInfoEntryEditorPage> createState() =>
      _WorldInfoEntryEditorPageState();
}

class _WorldInfoEntryEditorPageState extends State<_WorldInfoEntryEditorPage> {
  late final TextEditingController _titleCtrl = TextEditingController(
    text: widget.entry?.title ?? '',
  );
  late final TextEditingController _tagsCtrl = TextEditingController(
    text: (widget.entry?.tags ?? const <String>[]).join(', '),
  );
  late final TextEditingController _keysCtrl = TextEditingController(
    text: (widget.entry?.keys ?? const <String>[]).join(', '),
  );
  late final TextEditingController _secondaryKeysCtrl = TextEditingController(
    text: (widget.entry?.secondaryKeys ?? const <String>[]).join(', '),
  );
  late final TextEditingController _contentCtrl = TextEditingController(
    text: widget.entry?.content ?? '',
  );
  late final TextEditingController _groupCtrl = TextEditingController(
    text: widget.entry?.group ?? '',
  );
  late final TextEditingController _priorityCtrl = TextEditingController(
    text: '${widget.entry?.priority ?? 10}',
  );
  late final TextEditingController _depthCtrl = TextEditingController(
    text: '${widget.entry?.depth ?? 4}',
  );
  late final TextEditingController _probabilityCtrl = TextEditingController(
    text: '${widget.entry?.probability ?? 100}',
  );
  late final TextEditingController _stickyCtrl = TextEditingController(
    text: '${widget.entry?.sticky ?? 0}',
  );
  late final TextEditingController _cooldownCtrl = TextEditingController(
    text: '${widget.entry?.cooldown ?? 0}',
  );
  late final TextEditingController _unlockStagesCtrl = TextEditingController(
    text: (widget.entry?.unlock?.stageIds ?? const <String>[]).join(', '),
  );
  late final TextEditingController _unlockMinIntimacyCtrl =
      TextEditingController(
        text: widget.entry?.unlock?.minIntimacy?.toString() ?? '',
      );
  late final TextEditingController _unlockMaxIntimacyCtrl =
      TextEditingController(
        text: widget.entry?.unlock?.maxIntimacy?.toString() ?? '',
      );
  late final TextEditingController _unlockMetricsCtrl = TextEditingController(
    text: CharacterStudioDraft.formatConditionLines(
      widget.entry?.unlock?.metricConditions ?? const [],
    ),
  );

  late WorldInfoCategory _category =
      widget.entry?.category ?? WorldInfoCategory.lore;
  late WorldInfoMatchMode _match =
      widget.entry?.match ?? WorldInfoMatchMode.substring;
  late String _position = widget.entry?.position ?? 'system';
  late bool _enabled = widget.entry?.enabled ?? true;
  late bool _caseSensitive = widget.entry?.caseSensitive ?? false;
  late bool _recursive = widget.entry?.recursive ?? false;
  late bool _unlockHidden = widget.entry?.unlock?.hiddenUntilUnlocked ?? false;
  bool _unlockExpanded = false;

  @override
  void initState() {
    super.initState();
    final unlock = widget.entry?.unlock;
    _unlockExpanded =
        unlock != null && (unlock.hasConditions || unlock.hiddenUntilUnlocked);
  }

  @override
  void dispose() {
    for (final c in [
      _titleCtrl,
      _tagsCtrl,
      _keysCtrl,
      _secondaryKeysCtrl,
      _contentCtrl,
      _groupCtrl,
      _priorityCtrl,
      _depthCtrl,
      _probabilityCtrl,
      _stickyCtrl,
      _cooldownCtrl,
      _unlockStagesCtrl,
      _unlockMinIntimacyCtrl,
      _unlockMaxIntimacyCtrl,
      _unlockMetricsCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _splitComma(String raw) {
    return raw
        .split(RegExp(r'[,，\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  void _showValidationError(String title, String message) {
    final l10n = AppLocalizations.of(context)!;
    showSwiftAlertDialog<void>(
      context: context,
      title: title,
      message: message,
      actions: [
        SwiftDialogAction(
          label: l10n.ok,
          isDefault: true,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  void _toggleStageChip(String stageId) {
    final list = _splitComma(_unlockStagesCtrl.text);
    if (list.contains(stageId)) {
      list.remove(stageId);
    } else {
      list.add(stageId);
    }
    setState(() => _unlockStagesCtrl.text = list.join(', '));
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final keys = _splitComma(_keysCtrl.text).take(20).toList();
    final secondaryKeys = _splitComma(_secondaryKeysCtrl.text)
        .take(20)
        .toList();
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();

    if (keys.isEmpty || content.isEmpty) {
      _showValidationError(
        l10n.studioWiEntryInvalidTitle,
        l10n.studioWiEntryInvalidMessage,
      );
      return;
    }

    if (_match == WorldInfoMatchMode.regex) {
      for (final key in [...keys, ...secondaryKeys]) {
        try {
          RegExp(key, caseSensitive: _caseSensitive);
        } on FormatException {
          _showValidationError(
            l10n.studioWiEntryInvalidTitle,
            l10n.studioWiEntryRegexInvalid,
          );
          return;
        }
      }
    }

    final parsedMetrics = CharacterStudioDraft.parseConditionLines(
      _unlockMetricsCtrl.text,
    );
    if (parsedMetrics.errors.isNotEmpty) {
      _showValidationError(
        l10n.studioWiEntryInvalidTitle,
        l10n.studioWiUnlockConditionSyntaxError(
          parsedMetrics.errors.join(', '),
        ),
      );
      return;
    }

    final stageIds = _splitComma(_unlockStagesCtrl.text);
    var minIntimacy = int.tryParse(_unlockMinIntimacyCtrl.text.trim());
    var maxIntimacy = int.tryParse(_unlockMaxIntimacyCtrl.text.trim());
    if (minIntimacy != null) minIntimacy = minIntimacy.clamp(0, 100);
    if (maxIntimacy != null) maxIntimacy = maxIntimacy.clamp(0, 100);
    if (minIntimacy != null &&
        maxIntimacy != null &&
        minIntimacy > maxIntimacy) {
      final tmp = minIntimacy;
      minIntimacy = maxIntimacy;
      maxIntimacy = tmp;
    }

    final unlockCandidate = WorldInfoUnlockCondition(
      stageIds: stageIds,
      minIntimacy: minIntimacy,
      maxIntimacy: maxIntimacy,
      metricConditions: parsedMetrics.conditions,
      hiddenUntilUnlocked: _unlockHidden,
    );

    final id =
        widget.entry?.id ?? 'wi_${DateTime.now().microsecondsSinceEpoch}';
    final result = WorldInfoEntry(
      id: id,
      title: title.isEmpty ? keys.first : title,
      category: _category,
      tags: _splitComma(_tagsCtrl.text),
      keys: keys,
      secondaryKeys: secondaryKeys,
      match: _match,
      caseSensitive: _caseSensitive,
      content: content,
      priority: int.tryParse(_priorityCtrl.text.trim()) ?? 10,
      enabled: _enabled,
      position: _position,
      depth: (int.tryParse(_depthCtrl.text.trim()) ?? 4).clamp(0, 1000),
      group: _groupCtrl.text.trim(),
      probability: (int.tryParse(_probabilityCtrl.text.trim()) ?? 100).clamp(
        0,
        100,
      ),
      recursive: _recursive,
      sticky: (int.tryParse(_stickyCtrl.text.trim()) ?? 0).clamp(0, 1000),
      cooldown: (int.tryParse(_cooldownCtrl.text.trim()) ?? 0).clamp(0, 1000),
      unlock: (unlockCandidate.hasConditions || unlockCandidate.hiddenUntilUnlocked)
          ? unlockCandidate
          : null,
    );
    Navigator.of(context).pop(result);
  }

  Widget _field(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required String placeholder,
    int minLines = 1,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: SwiftTypography.footnote(
              context,
              color: SwiftColors.labelSecondary(context),
            ).copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          SwiftTextField(
            controller: controller,
            placeholder: placeholder,
            minLines: minLines,
            maxLines: maxLines,
            radius: 11,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            style: SwiftTypography.body(context).copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedStageIds = _splitComma(_unlockStagesCtrl.text).toSet();

    return SettingsPageScaffold(
      title: widget.entry == null
          ? l10n.studioWiEntryNewTitle
          : l10n.studioWiEntryEditTitle,
      embedded: widget.embedded,
      trailing: SwiftButton(
        compact: true,
        label: l10n.save,
        style: SwiftButtonStyle.filled,
        radius: SwiftRadius.pill,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        onPressed: _save,
      ),
      child: Builder(
        builder: (innerCtx) => ListView(
          padding: EdgeInsets.fromLTRB(
            0,
            MediaQuery.paddingOf(innerCtx).top + 8,
            0,
            24,
          ),
          children: [
            SettingsSection(
              title: l10n.studioWiEntryTriggerSection,
              children: [
                SettingsSwitchTile(
                  title: l10n.studioWiEntryEnable,
                  value: _enabled,
                  onChanged: (v) => setState(() => _enabled = v),
                ),
                _field(
                  context,
                  label: l10n.studioWiEntryTitleLabel,
                  controller: _titleCtrl,
                  placeholder: l10n.studioWiEntryTitlePlaceholder,
                ),
                _field(
                  context,
                  label: l10n.studioWiEntryTagsLabel,
                  controller: _tagsCtrl,
                  placeholder: l10n.studioWiEntryTagsPlaceholder,
                ),
                _field(
                  context,
                  label: l10n.studioWiEntryKeysLabel,
                  controller: _keysCtrl,
                  placeholder: l10n.studioWiEntryKeysPlaceholder,
                ),
                _field(
                  context,
                  label: l10n.studioWiEntrySecKeysLabel,
                  controller: _secondaryKeysCtrl,
                  placeholder: l10n.studioWiEntrySecKeysPlaceholder,
                ),
                _field(
                  context,
                  label: l10n.studioWiEntryContentLabel,
                  controller: _contentCtrl,
                  placeholder: l10n.studioWiEntryContentPlaceholder,
                  minLines: 4,
                  maxLines: 10,
                ),
              ],
            ),
            SettingsSection(
              title: l10n.studioWiEntryMatchSection,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.studioWiEntryCategory,
                        style: SwiftTypography.footnote(
                          context,
                          color: SwiftColors.labelSecondary(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final cat in WorldInfoCategory.values)
                            _ChoiceChip(
                              label: worldInfoCategoryLabel(cat, l10n),
                              selected: _category == cat,
                              onTap: () => setState(() => _category = cat),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.studioWiEntryMatchMode,
                        style: SwiftTypography.footnote(
                          context,
                          color: SwiftColors.labelSecondary(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SwiftSegmentedControl<WorldInfoMatchMode>(
                        items: [
                          SwiftSegmentItem(
                            value: WorldInfoMatchMode.substring,
                            label: l10n.studioWiMatchSubstring,
                          ),
                          SwiftSegmentItem(
                            value: WorldInfoMatchMode.word,
                            label: l10n.studioWiMatchWord,
                          ),
                          SwiftSegmentItem(
                            value: WorldInfoMatchMode.regex,
                            label: l10n.studioWiMatchRegex,
                          ),
                        ],
                        selected: _match,
                        onChanged: (m) => setState(() => _match = m),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.studioWiEntryPosition,
                        style: SwiftTypography.footnote(
                          context,
                          color: SwiftColors.labelSecondary(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final pos in [
                            ('system', 'System'),
                            ('before_preset', l10n.studioWiPosBeforePreset),
                            ('after_preset', l10n.studioWiPosAfterPreset),
                            ('at_depth', l10n.studioWiPosAtDepth),
                          ])
                            _ChoiceChip(
                              label: pos.$2,
                              selected: _position == pos.$1,
                              onTap: () => setState(() => _position = pos.$1),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SettingsSwitchTile(
                  title: l10n.studioWiEntryCaseSensitive,
                  value: _caseSensitive,
                  onChanged: (v) => setState(() => _caseSensitive = v),
                ),
                SettingsSwitchTile(
                  title: l10n.studioWiEntryRecursive,
                  value: _recursive,
                  onChanged: (v) => setState(() => _recursive = v),
                ),
              ],
            ),
            SettingsSection(
              title: l10n.studioWiUnlockSection,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: SwiftDisclosureGroup(
                    isExpanded: _unlockExpanded,
                    onChanged: (v) => setState(() => _unlockExpanded = v),
                    header: Text(
                      l10n.studioWiUnlockSection,
                      style: SwiftTypography.subheadline(
                        context,
                        color: SwiftColors.accent(context),
                        weight: FontWeight.w500,
                      ),
                    ),
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.availableStages.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final stage in widget.availableStages)
                                  _ChoiceChip(
                                    label: '${stage.name} (${stage.id})',
                                    selected:
                                        selectedStageIds.contains(stage.id),
                                    onTap: () => _toggleStageChip(stage.id),
                                  ),
                              ],
                            ),
                          ),
                        ],
                        _field(
                          context,
                          label: l10n.studioWiUnlockStagesLabel,
                          controller: _unlockStagesCtrl,
                          placeholder: l10n.studioWiUnlockStagesPh,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.studioWiUnlockMinIntimacy,
                                      style: SwiftTypography.caption(
                                        context,
                                        color: SwiftColors.labelSecondary(
                                          context,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    SwiftTextField(
                                      controller: _unlockMinIntimacyCtrl,
                                      placeholder: '0-100',
                                      radius: 10,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.studioWiUnlockMaxIntimacy,
                                      style: SwiftTypography.caption(
                                        context,
                                        color: SwiftColors.labelSecondary(
                                          context,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    SwiftTextField(
                                      controller: _unlockMaxIntimacyCtrl,
                                      placeholder: '0-100',
                                      radius: 10,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        _field(
                          context,
                          label: l10n.studioWiUnlockMetricsLabel,
                          controller: _unlockMetricsCtrl,
                          placeholder: l10n.studioWiUnlockMetricsPh,
                          minLines: 2,
                          maxLines: 5,
                        ),
                        SettingsSwitchTile(
                          title: l10n.studioWiUnlockHidden,
                          value: _unlockHidden,
                          onChanged: (v) => setState(() => _unlockHidden = v),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SettingsSection(
              title: l10n.studioWiEntryAdvancedSection,
              children: [
                _field(
                  context,
                  label: l10n.studioWiEntryPriority,
                  controller: _priorityCtrl,
                  placeholder: '10',
                ),
                if (_position == 'at_depth')
                  _field(
                    context,
                    label: l10n.studioWiEntryDepth,
                    controller: _depthCtrl,
                    placeholder: '4',
                  ),
                _field(
                  context,
                  label: l10n.studioWiEntryGroup,
                  controller: _groupCtrl,
                  placeholder: l10n.studioWiEntryGroupPlaceholder,
                ),
                _field(
                  context,
                  label: l10n.studioWiEntryProbability,
                  controller: _probabilityCtrl,
                  placeholder: '100',
                ),
                _field(
                  context,
                  label: l10n.studioWiEntrySticky,
                  controller: _stickyCtrl,
                  placeholder: '0',
                ),
                _field(
                  context,
                  label: l10n.studioWiEntryCooldown,
                  controller: _cooldownCtrl,
                  placeholder: '0',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String worldInfoCategoryLabel(WorldInfoCategory cat, AppLocalizations l10n) =>
    switch (cat) {
      WorldInfoCategory.character => l10n.studioWiCatCharacter,
      WorldInfoCategory.location => l10n.studioWiCatLocation,
      WorldInfoCategory.item => l10n.studioWiCatItem,
      WorldInfoCategory.rule => l10n.studioWiCatRule,
      WorldInfoCategory.event => l10n.studioWiCatEvent,
      WorldInfoCategory.lore => l10n.studioWiCatLore,
      WorldInfoCategory.other => l10n.studioWiCatOther,
    };

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SwiftPressable(
      onPressed: onTap,
      pressedScale: 0.94,
      radius: SwiftRadius.pill,
      backgroundColor: selected
          ? SwiftColors.accentFill(context)
          : SwiftColors.fillSoft(context),
      borderSide: BorderSide(
        color: selected
            ? SwiftColors.accent(context)
            : SwiftColors.hairline(context),
        width: selected ? 1.0 : 0.5,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        child: Text(
          label,
          style: SwiftTypography.caption(
            context,
            color: selected
                ? SwiftColors.accent(context)
                : SwiftColors.labelSecondary(context),
          ).copyWith(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
