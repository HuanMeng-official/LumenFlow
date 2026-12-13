import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/character_growth.dart';
import '../../models/world_info.dart';
import '../../services/world_info_service.dart';
import '../../utils/file_save_utils.dart';
import '../../utils/import_file_picker.dart';
import '../../widgets/settings/settings_section.dart';
import '../../widgets/settings/settings_switch_tile.dart';
import 'studio_world_info_entry_sheet.dart';

/// 世界书编辑与触发模拟页签。
class StudioWorldInfoTab extends StatefulWidget {
  const StudioWorldInfoTab({
    super.key,
    required this.enabled,
    required this.worldInfo,
    this.availableStages = const [],
    this.availableMetrics = const [],
    required this.onEnabledChanged,
    required this.onWorldInfoChanged,
  });

  final bool enabled;
  final WorldInfo worldInfo;
  final List<GrowthStage> availableStages;
  final List<GrowthMetricDefinition> availableMetrics;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<WorldInfo> onWorldInfoChanged;

  @override
  State<StudioWorldInfoTab> createState() => _StudioWorldInfoTabState();
}

class _StudioWorldInfoTabState extends State<StudioWorldInfoTab> {
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.worldInfo.name,
  );
  late final TextEditingController _descCtrl = TextEditingController(
    text: widget.worldInfo.description,
  );
  late final TextEditingController _backgroundCtrl = TextEditingController(
    text: widget.worldInfo.background,
  );
  late final TextEditingController _scanDepthCtrl = TextEditingController(
    text: '${widget.worldInfo.scanDepth}',
  );
  late final TextEditingController _budgetCtrl = TextEditingController(
    text: '${widget.worldInfo.budgetTokens}',
  );
  late final TextEditingController _minActivationsCtrl = TextEditingController(
    text: '${widget.worldInfo.minActivations}',
  );
  late final TextEditingController _recursionDepthCtrl = TextEditingController(
    text: '${widget.worldInfo.recursionDepth}',
  );
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _testInputCtrl = TextEditingController();
  final TextEditingController _testIntimacyCtrl = TextEditingController(
    text: '50',
  );

  WorldInfoCategory? _categoryFilter;
  final Set<String> _selectedIds = {};
  String? _testStageId;
  WorldInfoActivation? _lastTestResult;
  bool _suppressSync = false;
  WorldInfo? _lastEmittedWorldInfo;

  @override
  void didUpdateWidget(covariant StudioWorldInfoTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.worldInfo != widget.worldInfo) {
      _lastTestResult = null;
      final validIds = widget.worldInfo.entries.map((e) => e.id).toSet();
      _selectedIds.removeWhere((id) => !validIds.contains(id));
      if (!identical(widget.worldInfo, _lastEmittedWorldInfo)) {
        _suppressSync = true;
        void sync(TextEditingController c, String v) {
          if (c.text != v) c.text = v;
        }

        sync(_nameCtrl, widget.worldInfo.name);
        sync(_descCtrl, widget.worldInfo.description);
        sync(_backgroundCtrl, widget.worldInfo.background);
        sync(_scanDepthCtrl, '${widget.worldInfo.scanDepth}');
        sync(_budgetCtrl, '${widget.worldInfo.budgetTokens}');
        sync(_minActivationsCtrl, '${widget.worldInfo.minActivations}');
        sync(_recursionDepthCtrl, '${widget.worldInfo.recursionDepth}');
        _suppressSync = false;
      }
    }
    if (_testStageId != null &&
        !widget.availableStages.any((s) => s.id == _testStageId)) {
      _testStageId = null;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _backgroundCtrl.dispose();
    _scanDepthCtrl.dispose();
    _budgetCtrl.dispose();
    _minActivationsCtrl.dispose();
    _recursionDepthCtrl.dispose();
    _searchCtrl.dispose();
    _testInputCtrl.dispose();
    _testIntimacyCtrl.dispose();
    super.dispose();
  }

  void _emitSettings() {
    if (_suppressSync) return;
    final next = WorldInfo(
      name: _nameCtrl.text,
      description: _descCtrl.text,
      background: _backgroundCtrl.text,
      scanDepth: (int.tryParse(_scanDepthCtrl.text.trim()) ??
              widget.worldInfo.scanDepth)
          .clamp(0, 100),
      budgetTokens: (int.tryParse(_budgetCtrl.text.trim()) ??
              widget.worldInfo.budgetTokens)
          .clamp(0, 100000),
      entries: widget.worldInfo.entries,
      minActivations: (int.tryParse(_minActivationsCtrl.text.trim()) ??
              widget.worldInfo.minActivations)
          .clamp(0, 50),
      recursionDepth: (int.tryParse(_recursionDepthCtrl.text.trim()) ??
              widget.worldInfo.recursionDepth)
          .clamp(0, 10),
    );
    _lastEmittedWorldInfo = next;
    widget.onWorldInfoChanged(next);
  }

  void _updateEntries(List<WorldInfoEntry> entries) {
    final next = WorldInfo(
      name: widget.worldInfo.name,
      description: widget.worldInfo.description,
      background: widget.worldInfo.background,
      scanDepth: widget.worldInfo.scanDepth,
      budgetTokens: widget.worldInfo.budgetTokens,
      entries: entries,
      minActivations: widget.worldInfo.minActivations,
      recursionDepth: widget.worldInfo.recursionDepth,
    );
    _lastEmittedWorldInfo = next;
    widget.onWorldInfoChanged(next);
  }

  String _uniqueEntryId(Set<String> used, [String? preferred]) {
    if (preferred != null && preferred.isNotEmpty && !used.contains(preferred)) {
      return preferred;
    }
    var stamp = DateTime.now().microsecondsSinceEpoch;
    var candidate = 'wi_$stamp';
    while (used.contains(candidate)) {
      stamp++;
      candidate = 'wi_$stamp';
    }
    return candidate;
  }

  Future<void> _addOrEditEntry([WorldInfoEntry? existing, int? index]) async {
    final l10n = AppLocalizations.of(context)!;
    if (existing == null && widget.worldInfo.entries.length >= 500) {
      await _showDialog(l10n.error, l10n.studioWiLimitError);
      return;
    }
    final existingIds = widget.worldInfo.entries.map((e) => e.id).toSet();
    if (existing != null) existingIds.remove(existing.id);
    final validMetrics = widget.availableStages.isEmpty
        ? null
        : <String>{'intimacy', ...widget.availableMetrics.map((m) => m.id)};
    final saved = await showWorldInfoEntryEditor(
      context,
      entry: existing,
      availableStages: widget.availableStages,
      existingEntryIds: existingIds,
      validMetricIds: validMetrics,
    );
    if (saved == null || !mounted) return;
    final list = List<WorldInfoEntry>.from(widget.worldInfo.entries);
    if (index != null && index >= 0 && index < list.length) {
      list[index] = saved;
    } else {
      list.add(saved);
    }
    _updateEntries(list);
  }

  void _duplicateEntry(int index) {
    final l10n = AppLocalizations.of(context)!;
    if (widget.worldInfo.entries.length >= 500) {
      _showDialog(l10n.error, l10n.studioWiLimitError);
      return;
    }
    final source = widget.worldInfo.entries[index];
    final usedIds = widget.worldInfo.entries.map((e) => e.id).toSet();
    final copy = WorldInfoEntry(
      id: _uniqueEntryId(usedIds),
      title: '${source.title}${l10n.studioCopySuffix}',
      category: source.category,
      tags: List.of(source.tags),
      keys: List.of(source.keys),
      secondaryKeys: List.of(source.secondaryKeys),
      match: source.match,
      caseSensitive: source.caseSensitive,
      content: source.content,
      priority: source.priority,
      enabled: source.enabled,
      position: source.position,
      depth: source.depth,
      group: source.group,
      probability: source.probability,
      recursive: source.recursive,
      sticky: source.sticky,
      cooldown: source.cooldown,
      unlock: source.unlock,
    );
    final list = List<WorldInfoEntry>.from(widget.worldInfo.entries)
      ..insert(index + 1, copy);
    _updateEntries(list);
  }

  WorldInfoEntry _copyEntryEnabled(WorldInfoEntry e, bool enabled) {
    return WorldInfoEntry(
      id: e.id,
      title: e.title,
      category: e.category,
      tags: e.tags,
      keys: e.keys,
      secondaryKeys: e.secondaryKeys,
      match: e.match,
      caseSensitive: e.caseSensitive,
      content: e.content,
      priority: e.priority,
      enabled: enabled,
      position: e.position,
      depth: e.depth,
      group: e.group,
      probability: e.probability,
      recursive: e.recursive,
      sticky: e.sticky,
      cooldown: e.cooldown,
      unlock: e.unlock,
    );
  }

  void _setAllEntriesEnabled(bool enabled) {
    _updateEntries([
      for (final e in widget.worldInfo.entries) _copyEntryEnabled(e, enabled),
    ]);
  }

  void _setSelectedEntriesEnabled(bool enabled) {
    if (_selectedIds.isEmpty) return;
    _updateEntries([
      for (final e in widget.worldInfo.entries)
        _selectedIds.contains(e.id) ? _copyEntryEnabled(e, enabled) : e,
    ]);
  }

  void _deleteSelectedEntries() {
    if (_selectedIds.isEmpty) return;
    final list = widget.worldInfo.entries
        .where((e) => !_selectedIds.contains(e.id))
        .toList();
    setState(() => _selectedIds.clear());
    _updateEntries(list);
  }

  void _toggleEntry(int index, bool value) {
    final list = List<WorldInfoEntry>.from(widget.worldInfo.entries);
    list[index] = _copyEntryEnabled(list[index], value);
    _updateEntries(list);
  }

  Future<void> _showDialog(String title, String message) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showSwiftAlertDialog<void>(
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

  Future<void> _importWorldInfoJson({bool merge = false}) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final result = await pickImportFile(allowedExtensions: const ['json']);
      if (result == null || result.path == null) return;
      final text = await File(result.path!).readAsString();
      final decoded = jsonDecode(text);
      if (decoded is! Map) throw const FormatException('Invalid JSON object');
      final parsed = WorldInfo.fromJson(decoded.cast<String, dynamic>());
      if (!mounted) return;
      widget.onEnabledChanged(true);
      if (!merge) {
        widget.onWorldInfoChanged(parsed);
        return;
      }

      final merged = List<WorldInfoEntry>.from(widget.worldInfo.entries);
      final usedIds = merged.map((e) => e.id).toSet();
      var addedCount = 0;
      for (final entry in parsed.entries) {
        if (merged.length >= 500) break;
        final id = _uniqueEntryId(usedIds, entry.id);
        usedIds.add(id);
        merged.add(
          id == entry.id
              ? entry
              : WorldInfoEntry(
                  id: id,
                  title: entry.title,
                  category: entry.category,
                  tags: entry.tags,
                  keys: entry.keys,
                  secondaryKeys: entry.secondaryKeys,
                  match: entry.match,
                  caseSensitive: entry.caseSensitive,
                  content: entry.content,
                  priority: entry.priority,
                  enabled: entry.enabled,
                  position: entry.position,
                  depth: entry.depth,
                  group: entry.group,
                  probability: entry.probability,
                  recursive: entry.recursive,
                  sticky: entry.sticky,
                  cooldown: entry.cooldown,
                  unlock: entry.unlock,
                ),
        );
        addedCount++;
      }
      widget.onWorldInfoChanged(
        WorldInfo(
          name: widget.worldInfo.name.isEmpty
              ? parsed.name
              : widget.worldInfo.name,
          description: widget.worldInfo.description.isEmpty
              ? parsed.description
              : widget.worldInfo.description,
          background: widget.worldInfo.background.isEmpty
              ? parsed.background
              : widget.worldInfo.background,
          scanDepth: widget.worldInfo.scanDepth,
          budgetTokens: widget.worldInfo.budgetTokens,
          entries: merged,
          minActivations: widget.worldInfo.minActivations,
          recursionDepth: widget.worldInfo.recursionDepth,
        ),
      );
      await _showDialog(
        l10n.studioWiMerge,
        l10n.studioWiMergeSuccess(addedCount),
      );
    } catch (e) {
      await _showDialog(l10n.error, e.toString());
    }
  }

  Future<void> _exportWorldInfoJson() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final validated = WorldInfo.fromJson(widget.worldInfo.toJson());
      final jsonText = const JsonEncoder.withIndent(
        '  ',
      ).convert(validated.toJson());
      final result = await saveExportBytes(
        fileName: 'world_info.json',
        bytes: utf8.encode(jsonText),
      );
      if (result.isCancelled || !mounted) return;
      await _showDialog(l10n.presetExportSuccess, result.filePath);
    } catch (e) {
      await _showDialog(l10n.error, e.toString());
    }
  }

  void _runActivationTest() {
    final lines = _testInputCtrl.text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final scanMessages = lines.isEmpty ? <String>[_testInputCtrl.text] : lines;
    final currentText = scanMessages.last;
    WorldInfoGrowthContext? growthCtx;
    if (widget.availableStages.isNotEmpty) {
      final stageId =
          _testStageId ??
          widget.availableStages
              .firstWhere(
                (s) => s.isInitial,
                orElse: () => widget.availableStages.first,
              )
              .id;
      final intimacy = (int.tryParse(_testIntimacyCtrl.text.trim()) ?? 50)
          .clamp(0, 100);
      growthCtx = WorldInfoGrowthContext(
        currentStageId: stageId,
        intimacy: intimacy,
        customMetrics: {
          for (final m in widget.availableMetrics) m.id: m.initial,
        },
      );
    }
    final result = WorldInfoService.activate(
      widget.worldInfo,
      currentText,
      scanMessages: scanMessages,
      growthContext: growthCtx,
    );
    setState(() => _lastTestResult = result);
  }

  String _skipReasonLabel(WorldInfoSkipReason reason, AppLocalizations l10n) {
    return switch (reason) {
      WorldInfoSkipReason.disabled => l10n.studioWiSkipDisabled,
      WorldInfoSkipReason.stageLocked => l10n.studioWiSkipStageLocked,
      WorldInfoSkipReason.metricLocked => l10n.studioWiSkipMetricLocked,
      WorldInfoSkipReason.noPrimaryKey => l10n.studioWiSkipNoPrimaryKey,
      WorldInfoSkipReason.missingSecondaryKey =>
        l10n.studioWiSkipMissingSecondaryKey,
      WorldInfoSkipReason.cooldown => l10n.studioWiSkipCooldown,
      WorldInfoSkipReason.probability => l10n.studioWiSkipProbability,
      WorldInfoSkipReason.group => l10n.studioWiSkipGroup,
      WorldInfoSkipReason.budget => l10n.studioWiSkipBudget,
    };
  }

  Widget _miniNumberField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SwiftTypography.caption(
            context,
            color: SwiftColors.labelSecondary(context),
          ),
        ),
        const SizedBox(height: 4),
        SwiftTextField(
          controller: controller,
          keyboardType: TextInputType.number,
          radius: 10,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          style: SwiftTypography.body(context).copyWith(fontSize: 13.5),
          onChanged: (_) => _emitSettings(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = _searchCtrl.text.trim().toLowerCase();
    final indexedEntries = <(int, WorldInfoEntry)>[];
    for (var i = 0; i < widget.worldInfo.entries.length; i++) {
      final entry = widget.worldInfo.entries[i];
      if (_categoryFilter != null && entry.category != _categoryFilter) {
        continue;
      }
      if (query.isEmpty ||
          entry.title.toLowerCase().contains(query) ||
          entry.keys.any((k) => k.toLowerCase().contains(query)) ||
          entry.tags.any((t) => t.toLowerCase().contains(query)) ||
          entry.content.toLowerCase().contains(query)) {
        indexedEntries.add((i, entry));
      }
    }

    return ListView(
      padding: const EdgeInsets.only(top: 10, bottom: 28),
      children: [
        SettingsSection(
          title: l10n.studioWorldInfoSwitchSection,
          footer: l10n.studioWorldInfoSwitchFooter,
          children: [
            SettingsSwitchTile(
              title: l10n.studioWorldInfoEnable,
              value: widget.enabled,
              onChanged: widget.onEnabledChanged,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SwiftButton(
                    compact: true,
                    label: l10n.studioWorldInfoImportJson,
                    icon: CupertinoIcons.folder_open,
                    style: SwiftButtonStyle.tinted,
                    radius: SwiftRadius.pill,
                    onPressed: () => _importWorldInfoJson(merge: false),
                  ),
                  if (widget.enabled) ...[
                    SwiftButton(
                      compact: true,
                      label: l10n.studioWiMerge,
                      icon: CupertinoIcons.plus_square_on_square,
                      style: SwiftButtonStyle.tinted,
                      radius: SwiftRadius.pill,
                      onPressed: () => _importWorldInfoJson(merge: true),
                    ),
                    SwiftButton(
                      compact: true,
                      label: l10n.studioWorldInfoExportJson,
                      icon: CupertinoIcons.share,
                      style: SwiftButtonStyle.tinted,
                      radius: SwiftRadius.pill,
                      onPressed: _exportWorldInfoJson,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (widget.enabled) ...[
          SettingsSection(
            title: l10n.studioWorldInfoGlobalSection,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.studioWorldInfoNameLabel,
                      style: SwiftTypography.footnote(
                        context,
                        color: SwiftColors.labelSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwiftTextField(
                      controller: _nameCtrl,
                      placeholder: l10n.studioWorldInfoNamePlaceholder,
                      radius: 11,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      onChanged: (_) => _emitSettings(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.studioWorldInfoDescLabel,
                      style: SwiftTypography.footnote(
                        context,
                        color: SwiftColors.labelSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwiftTextField(
                      controller: _descCtrl,
                      placeholder: l10n.studioWorldInfoDescPlaceholder,
                      radius: 11,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      onChanged: (_) => _emitSettings(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.studioWorldInfoBgLabel,
                      style: SwiftTypography.footnote(
                        context,
                        color: SwiftColors.labelSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwiftTextField(
                      controller: _backgroundCtrl,
                      placeholder: l10n.studioWorldInfoBgPlaceholder,
                      minLines: 3,
                      maxLines: 7,
                      radius: 11,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      onChanged: (_) => _emitSettings(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 460) {
                      return Row(
                        children: [
                          Expanded(
                            child: _miniNumberField(
                              context,
                              label: l10n.studioWorldInfoScanDepth,
                              controller: _scanDepthCtrl,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _miniNumberField(
                              context,
                              label: l10n.studioWorldInfoBudget,
                              controller: _budgetCtrl,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _miniNumberField(
                              context,
                              label: l10n.studioWorldInfoMinAct,
                              controller: _minActivationsCtrl,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _miniNumberField(
                              context,
                              label: l10n.studioWorldInfoRecDepth,
                              controller: _recursionDepthCtrl,
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _miniNumberField(
                                context,
                                label: l10n.studioWorldInfoScanDepth,
                                controller: _scanDepthCtrl,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _miniNumberField(
                                context,
                                label: l10n.studioWorldInfoBudget,
                                controller: _budgetCtrl,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _miniNumberField(
                                context,
                                label: l10n.studioWorldInfoMinAct,
                                controller: _minActivationsCtrl,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _miniNumberField(
                                context,
                                label: l10n.studioWorldInfoRecDepth,
                                controller: _recursionDepthCtrl,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.studioWorldInfoEntriesSection(
              widget.worldInfo.entries.length,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: SwiftTextField(
                        controller: _searchCtrl,
                        placeholder: l10n.studioWorldInfoSearchPlaceholder,
                        radius: 10,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SwiftButton(
                      compact: true,
                      label: l10n.studioWorldInfoAddEntry,
                      icon: CupertinoIcons.plus,
                      style: SwiftButtonStyle.filled,
                      radius: SwiftRadius.pill,
                      onPressed: () => _addOrEditEntry(),
                    ),
                  ],
                ),
              ),
              if (widget.worldInfo.entries.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
                  child: Wrap(
                    spacing: 0,
                    runSpacing: 6,
                    children: [
                      _FilterChip(
                        label: l10n.studioWorldInfoFilterAll,
                        selected: _categoryFilter == null,
                        onTap: () => setState(() => _categoryFilter = null),
                      ),
                      for (final cat in WorldInfoCategory.values)
                        _FilterChip(
                          label: worldInfoCategoryLabel(cat, l10n),
                          selected: _categoryFilter == cat,
                          onTap: () => setState(() => _categoryFilter = cat),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SwiftButton(
                        compact: true,
                        label: l10n.studioWiSelectVisible,
                        style: SwiftButtonStyle.tinted,
                        radius: SwiftRadius.pill,
                        onPressed: () => setState(() {
                          for (final (_, entry) in indexedEntries) {
                            _selectedIds.add(entry.id);
                          }
                        }),
                      ),
                      if (_selectedIds.isNotEmpty)
                        SwiftButton(
                          compact: true,
                          label: l10n.studioWiClearSelection,
                          style: SwiftButtonStyle.tinted,
                          radius: SwiftRadius.pill,
                          onPressed: () =>
                              setState(() => _selectedIds.clear()),
                        ),
                      SwiftButton(
                        compact: true,
                        label: _selectedIds.isEmpty
                            ? l10n.studioWorldInfoEnableAll
                            : l10n.studioWiEnableSelected,
                        style: SwiftButtonStyle.tinted,
                        radius: SwiftRadius.pill,
                        onPressed: () => _selectedIds.isEmpty
                            ? _setAllEntriesEnabled(true)
                            : _setSelectedEntriesEnabled(true),
                      ),
                      SwiftButton(
                        compact: true,
                        label: _selectedIds.isEmpty
                            ? l10n.studioWorldInfoDisableAll
                            : l10n.studioWiDisableSelected,
                        style: SwiftButtonStyle.tinted,
                        radius: SwiftRadius.pill,
                        onPressed: () => _selectedIds.isEmpty
                            ? _setAllEntriesEnabled(false)
                            : _setSelectedEntriesEnabled(false),
                      ),
                      if (_selectedIds.isNotEmpty) ...[
                        SwiftButton(
                          compact: true,
                          label: l10n.studioWiDeleteSelected,
                          style: SwiftButtonStyle.tinted,
                          tintColor: SwiftColors.red(context),
                          radius: SwiftRadius.pill,
                          onPressed: _deleteSelectedEntries,
                        ),
                        Text(
                          l10n.studioWiSelectedCount(_selectedIds.length),
                          style: SwiftTypography.caption(
                            context,
                            color: SwiftColors.labelSecondary(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (indexedEntries.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    widget.worldInfo.entries.isEmpty
                        ? l10n.studioWorldInfoEmptyEntries
                        : l10n.studioWorldInfoNoMatch,
                    textAlign: TextAlign.center,
                    style: SwiftTypography.footnote(
                      context,
                      color: SwiftColors.labelSecondary(context),
                    ),
                  ),
                )
              else
                for (final (idx, entry) in indexedEntries)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwiftPressable(
                          onPressed: () => setState(() {
                            if (_selectedIds.contains(entry.id)) {
                              _selectedIds.remove(entry.id);
                            } else {
                              _selectedIds.add(entry.id);
                            }
                          }),
                          radius: SwiftRadius.pill,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 5, right: 6),
                            child: Icon(
                              _selectedIds.contains(entry.id)
                                  ? CupertinoIcons.checkmark_circle_fill
                                  : CupertinoIcons.circle,
                              size: 18,
                              color: _selectedIds.contains(entry.id)
                                  ? SwiftColors.accent(context)
                                  : SwiftColors.labelTertiary(context),
                            ),
                          ),
                        ),
                        SwiftToggle(
                          value: entry.enabled,
                          onChanged: (v) => _toggleEntry(idx, v),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SwiftPressable(
                            onPressed: () => _addOrEditEntry(entry, idx),
                            radius: SwiftRadius.sm,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        entry.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: SwiftTypography.subheadline(
                                          context,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: SwiftColors.fillSoft(context),
                                        borderRadius: BorderRadius.circular(
                                          SwiftRadius.pill,
                                        ),
                                      ),
                                      child: Text(
                                        worldInfoCategoryLabel(
                                          entry.category,
                                          l10n,
                                        ),
                                        style: SwiftTypography.caption(
                                          context,
                                          color: SwiftColors.labelSecondary(
                                            context,
                                          ),
                                        ).copyWith(fontSize: 10.5),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.studioWorldInfoEntrySummary(
                                    entry.keys.join(', '),
                                    entry.priority,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SwiftTypography.caption(
                                    context,
                                    color: SwiftColors.labelSecondary(context),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  entry.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: SwiftTypography.caption(
                                    context,
                                    color: SwiftColors.labelTertiary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SwiftButton(
                          compact: true,
                          icon: CupertinoIcons.doc_on_doc,
                          iconSize: 15,
                          semanticLabel: l10n.studioWorldInfoDuplicate,
                          tintColor: SwiftColors.labelSecondary(context),
                          onPressed: () => _duplicateEntry(idx),
                        ),
                        SwiftButton(
                          compact: true,
                          icon: CupertinoIcons.pencil,
                          iconSize: 15,
                          tintColor: SwiftColors.accent(context),
                          onPressed: () => _addOrEditEntry(entry, idx),
                        ),
                        SwiftButton(
                          compact: true,
                          icon: CupertinoIcons.trash,
                          iconSize: 15,
                          tintColor: SwiftColors.red(context),
                          onPressed: () {
                            final list = List<WorldInfoEntry>.from(
                              widget.worldInfo.entries,
                            )..removeAt(idx);
                            _updateEntries(list);
                          },
                        ),
                      ],
                    ),
                  ),
            ],
          ),
          SettingsSection(
            title: l10n.studioWorldInfoTestSection,
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.studioWiTestHint,
                      style: SwiftTypography.caption(
                        context,
                        color: SwiftColors.labelSecondary(context),
                      ),
                    ),
                    if (widget.availableStages.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 0,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Text(
                              l10n.studioWiTestStageLabel,
                              style: SwiftTypography.caption(
                                context,
                                color: SwiftColors.labelSecondary(context),
                              ),
                            ),
                          ),
                          for (final st in widget.availableStages)
                            _FilterChip(
                              label: st.name,
                              selected:
                                  (_testStageId ??
                                      widget.availableStages
                                          .firstWhere(
                                            (s) => s.isInitial,
                                            orElse: () =>
                                                widget.availableStages.first,
                                          )
                                          .id) ==
                                  st.id,
                              onTap: () => setState(() => _testStageId = st.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            l10n.studioWiTestIntimacyLabel,
                            style: SwiftTypography.caption(
                              context,
                              color: SwiftColors.labelSecondary(context),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 72,
                            child: SwiftTextField(
                              controller: _testIntimacyCtrl,
                              keyboardType: TextInputType.number,
                              radius: 8,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              style: SwiftTypography.caption(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: SwiftTextField(
                            controller: _testInputCtrl,
                            placeholder: l10n.studioWorldInfoTestPlaceholder,
                            minLines: 2,
                            maxLines: 5,
                            radius: 10,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SwiftButton(
                          compact: true,
                          label: l10n.studioWorldInfoTestRun,
                          style: SwiftButtonStyle.tinted,
                          radius: SwiftRadius.pill,
                          onPressed: _runActivationTest,
                        ),
                      ],
                    ),
                    if (_lastTestResult != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        l10n.studioWorldInfoTestResult(
                          _lastTestResult!.matched.length,
                          _lastTestResult!.totalTokens,
                        ),
                        style: SwiftTypography.footnote(
                          context,
                          color: SwiftColors.accent(context),
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.studioWorldInfoTestTokensDetail(
                          _lastTestResult!.backgroundTokens,
                          _lastTestResult!.entryTokens,
                          _lastTestResult!.totalTokens,
                        ),
                        style: SwiftTypography.caption(
                          context,
                          color: SwiftColors.labelSecondary(context),
                        ),
                      ),
                      if (_lastTestResult!.matched.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final hit in _lastTestResult!.matched)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: SwiftColors.accentFill(context),
                                  borderRadius: BorderRadius.circular(
                                    SwiftRadius.pill,
                                  ),
                                ),
                                child: Text(
                                  '${hit.entry.title} (~${hit.tokens}t)',
                                  style: SwiftTypography.caption(
                                    context,
                                    color: SwiftColors.accent(context),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      if (_lastTestResult!.skipDetails.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          l10n.studioWorldInfoTestSkipped(
                            _lastTestResult!.skipDetails.length,
                            _lastTestResult!.skipDetails
                                .take(3)
                                .map(
                                  (d) =>
                                      '${d.entry.title}: ${_skipReasonLabel(d.reason, l10n)}',
                                )
                                .join('; '),
                          ),
                          style: SwiftTypography.caption(
                            context,
                            color: SwiftColors.labelTertiary(context),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: SwiftPressable(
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            style: SwiftTypography.caption(
              context,
              color: selected
                  ? SwiftColors.accent(context)
                  : SwiftColors.labelSecondary(context),
            ).copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w400),
          ),
        ),
      ),
    );
  }
}
