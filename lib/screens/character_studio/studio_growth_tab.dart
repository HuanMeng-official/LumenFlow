import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/character_growth.dart';
import '../../models/character_studio_draft.dart';
import '../../services/avatar_service.dart';
import '../../utils/file_save_utils.dart';
import '../../utils/import_file_picker.dart';
import '../../utils/platform_utils.dart';
import '../../widgets/settings/settings_page_scaffold.dart';
import '../../widgets/settings/settings_section.dart';
import '../../widgets/settings/settings_switch_tile.dart';

/// 成长系统编辑页签：内置亲密度轴、自定义属性（最多 4 个）与阶段图（1~20 个，支持分支跃迁、阶段图与导入导出）。
class StudioGrowthTab extends StatefulWidget {
  const StudioGrowthTab({
    super.key,
    required this.enabled,
    required this.config,
    required this.stageAvatarBytes,
    required this.stageIllustrationBytes,
    required this.onEnabledChanged,
    required this.onConfigChanged,
    required this.onStageAvatarChanged,
    required this.onStageIllustrationChanged,
    this.onStageRenamed,
    this.onStageDeleted,
    this.onMetricRenamed,
    this.onMetricDeleted,
  });

  final bool enabled;
  final CharacterGrowthConfig config;
  final Map<String, Uint8List> stageAvatarBytes;
  final Map<String, Uint8List> stageIllustrationBytes;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<CharacterGrowthConfig> onConfigChanged;
  final void Function(String stageId, Uint8List? bytes) onStageAvatarChanged;
  final void Function(String stageId, Uint8List? bytes)
  onStageIllustrationChanged;
  final void Function(String oldId, String newId)? onStageRenamed;
  final ValueChanged<String>? onStageDeleted;
  final void Function(String oldId, String newId)? onMetricRenamed;
  final ValueChanged<String>? onMetricDeleted;

  @override
  State<StudioGrowthTab> createState() => _StudioGrowthTabState();
}

class _StudioGrowthTabState extends State<StudioGrowthTab> {
  late final TextEditingController _labelCtrl = TextEditingController(
    text: widget.config.intimacyLabel,
  );
  late final TextEditingController _descCtrl = TextEditingController(
    text: widget.config.intimacyDescription,
  );
  late final TextEditingController _initIntimacyCtrl = TextEditingController(
    text: '${widget.config.initialIntimacy}',
  );
  late final TextEditingController _maxGainCtrl = TextEditingController(
    text: '${widget.config.maxIntimacyGain}',
  );
  late final TextEditingController _maxLossCtrl = TextEditingController(
    text: '${widget.config.maxIntimacyLoss}',
  );

  bool _suppressSync = false;
  CharacterGrowthConfig? _lastEmittedConfig;

  @override
  void didUpdateWidget(covariant StudioGrowthTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config != widget.config &&
        !identical(widget.config, _lastEmittedConfig)) {
      _suppressSync = true;
      void sync(TextEditingController c, String v) {
        if (c.text != v) c.text = v;
      }

      sync(_labelCtrl, widget.config.intimacyLabel);
      sync(_descCtrl, widget.config.intimacyDescription);
      sync(_initIntimacyCtrl, '${widget.config.initialIntimacy}');
      sync(_maxGainCtrl, '${widget.config.maxIntimacyGain}');
      sync(_maxLossCtrl, '${widget.config.maxIntimacyLoss}');
      _suppressSync = false;
    }
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _descCtrl.dispose();
    _initIntimacyCtrl.dispose();
    _maxGainCtrl.dispose();
    _maxLossCtrl.dispose();
    super.dispose();
  }

  String? _validateConfig(CharacterGrowthConfig config) {
    try {
      CharacterGrowthConfig.fromJson(config.toJson());
      return null;
    } on FormatException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  String _truncateRunes(String text, int maxRunes) {
    final runes = text.runes;
    if (runes.length <= maxRunes) return text;
    return String.fromCharCodes(runes.take(maxRunes));
  }

  void _emitIntimacy() {
    if (_suppressSync) return;
    final next = widget.config.copyWith(
      intimacyLabel: _truncateRunes(_labelCtrl.text.trim(), 40),
      intimacyDescription: _truncateRunes(
        _descCtrl.text.trim(),
        maxGrowthTextRunes,
      ),
      initialIntimacy: (int.tryParse(_initIntimacyCtrl.text.trim()) ??
              widget.config.initialIntimacy)
          .clamp(0, 100),
      maxIntimacyGain: (int.tryParse(_maxGainCtrl.text.trim()) ??
              widget.config.maxIntimacyGain)
          .clamp(1, maxGrowthIntimacyCap),
      maxIntimacyLoss: (int.tryParse(_maxLossCtrl.text.trim()) ??
              widget.config.maxIntimacyLoss)
          .clamp(1, maxGrowthIntimacyCap),
    );
    _lastEmittedConfig = next;
    widget.onConfigChanged(next);
  }

  Future<void> _importGrowthJson() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final result = await pickImportFile(allowedExtensions: const ['json']);
      if (result == null || result.path == null) return;
      final text = await File(result.path!).readAsString();
      final decoded = jsonDecode(text);
      if (decoded is! Map) throw const FormatException('Invalid JSON object');
      final parsed = CharacterGrowthConfig.fromJson(
        decoded.cast<String, dynamic>(),
      );
      if (!mounted) return;
      final newStageIds = parsed.stages.map((s) => s.id).toSet();
      for (final oldStageId in widget.stageAvatarBytes.keys.toList()) {
        if (!newStageIds.contains(oldStageId)) {
          widget.onStageAvatarChanged(oldStageId, null);
        }
      }
      for (final oldStageId in widget.stageIllustrationBytes.keys.toList()) {
        if (!newStageIds.contains(oldStageId)) {
          widget.onStageIllustrationChanged(oldStageId, null);
        }
      }
      widget.onEnabledChanged(true);
      widget.onConfigChanged(parsed);
    } catch (e) {
      if (!mounted) return;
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

  Future<void> _exportGrowthJson() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final validated = CharacterGrowthConfig.fromJson(widget.config.toJson());
      final jsonText = const JsonEncoder.withIndent(
        '  ',
      ).convert(validated.toJson());
      final result = await saveExportBytes(
        fileName: 'growth.json',
        bytes: utf8.encode(jsonText),
      );
      if (result.isCancelled || !mounted) return;
      await showSwiftAlertDialog<void>(
        context: context,
        title: l10n.presetExportSuccess,
        message: result.filePath,
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    } catch (e) {
      if (!mounted) return;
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

  Future<void> _editMetric([GrowthMetricDefinition? existing, int? index]) async {
    final oldId = existing?.id;
    final existingIds = <String>{
      for (var i = 0; i < widget.config.metrics.length; i++)
        if (i != index) widget.config.metrics[i].id,
    };
    final saved = await _showMetricEditor(
      context,
      metric: existing,
      existingMetricIds: existingIds,
    );
    if (saved == null || !mounted) return;
    final list = List<GrowthMetricDefinition>.from(widget.config.metrics);
    if (index != null && index >= 0 && index < list.length) {
      list[index] = saved;
    } else if (list.length < maxGrowthMetrics) {
      list.add(saved);
    }
    var updatedStages = widget.config.stages;
    if (oldId != null && oldId != saved.id) {
      updatedStages = [
        for (final s in updatedStages)
          s.copyWith(
            transitions: [
              for (final t in s.transitions)
                GrowthTransition(
                  id: t.id,
                  toStageId: t.toStageId,
                  priority: t.priority,
                  reversible: t.reversible,
                  conditions: [
                    for (final c in t.conditions)
                      c.metric == oldId
                          ? GrowthMetricCondition(
                              metric: saved.id,
                              operator: c.operator,
                              value: c.value,
                            )
                          : c,
                  ],
                  narrativeTrigger: t.narrativeTrigger,
                  transitionBeat: t.transitionBeat,
                  milestoneTitle: t.milestoneTitle,
                ),
            ],
          ),
      ];
      widget.onMetricRenamed?.call(oldId, saved.id);
    }
    widget.onConfigChanged(
      widget.config.copyWith(metrics: list, stages: updatedStages),
    );
  }

  void _deleteMetric(int index) {
    final removed = widget.config.metrics[index];
    final list = List<GrowthMetricDefinition>.from(widget.config.metrics)
      ..removeAt(index);
    final updatedStages = [
      for (final s in widget.config.stages)
        s.copyWith(
          transitions: [
            for (final t in s.transitions)
              () {
                final kept = t.conditions
                    .where((c) => c.metric != removed.id)
                    .toList();
                if (kept.isEmpty && t.narrativeTrigger.isEmpty) {
                  return null;
                }
                return GrowthTransition(
                  id: t.id,
                  toStageId: t.toStageId,
                  priority: t.priority,
                  reversible: t.reversible,
                  conditions: kept,
                  narrativeTrigger: t.narrativeTrigger,
                  transitionBeat: t.transitionBeat,
                  milestoneTitle: t.milestoneTitle,
                );
              }(),
          ].whereType<GrowthTransition>().toList(),
        ),
    ];
    widget.onConfigChanged(
      widget.config.copyWith(metrics: list, stages: updatedStages),
    );
    widget.onMetricDeleted?.call(removed.id);
  }

  String _nextUniqueStageId() {
    final existing = {for (final s in widget.config.stages) s.id};
    var idx = widget.config.stages.length + 1;
    while (existing.contains('stage_$idx')) {
      idx++;
    }
    return 'stage_$idx';
  }

  Future<void> _editStage([GrowthStage? existing, int? index]) async {
    final oldId = existing?.id;
    final stageId = oldId ?? _nextUniqueStageId();
    final otherStageIds = <String>{
      for (var i = 0; i < widget.config.stages.length; i++)
        if (i != index) widget.config.stages[i].id,
    };
    final usedTransitionIds = <String>{
      for (var i = 0; i < widget.config.stages.length; i++)
        if (i != index)
          for (final t in widget.config.stages[i].transitions) t.id,
    };

    final validMetricIds = <String>{
      'intimacy',
      ...widget.config.metrics.map((m) => m.id),
    };

    final result = await _showStageEditor(
      context,
      stage: existing,
      defaultId: stageId,
      otherStageIds: otherStageIds,
      usedTransitionIds: usedTransitionIds,
      allStages: widget.config.stages,
      validMetricIds: validMetricIds,
      initialAvatar: widget.stageAvatarBytes[stageId],
      initialIllustration: widget.stageIllustrationBytes[stageId],
    );
    if (result == null || !mounted) return;

    var list = List<GrowthStage>.from(widget.config.stages);
    var savedStage = result.stage;

    // 保证系统中有且仅有一个初始阶段
    if (savedStage.isInitial) {
      for (var i = 0; i < list.length; i++) {
        if (i != index && list[i].isInitial) {
          list[i] = list[i].copyWith(isInitial: false);
        }
      }
    }

    if (index != null && index >= 0 && index < list.length) {
      list[index] = savedStage;
      if (!list.any((s) => s.isInitial)) {
        list[index] = list[index].copyWith(isInitial: true);
      }
    } else if (list.length < maxGrowthStages) {
      if (!list.any((s) => s.isInitial)) {
        savedStage = savedStage.copyWith(isInitial: true);
      }
      list.add(savedStage);
    }

    // 若阶段 ID 改名，联动更新所有指向旧 ID 的跃迁并迁移阶段图片
    if (oldId != null && oldId != savedStage.id) {
      list = [
        for (final s in list)
          s.copyWith(
            transitions: [
              for (final t in s.transitions)
                t.toStageId == oldId
                    ? GrowthTransition(
                        id: t.id,
                        toStageId: savedStage.id,
                        priority: t.priority,
                        reversible: t.reversible,
                        conditions: t.conditions,
                        narrativeTrigger: t.narrativeTrigger,
                        transitionBeat: t.transitionBeat,
                        milestoneTitle: t.milestoneTitle,
                      )
                    : t,
            ],
          ),
      ];
      widget.onStageAvatarChanged(oldId, null);
      widget.onStageIllustrationChanged(oldId, null);
      widget.onStageRenamed?.call(oldId, savedStage.id);
    }

    widget.onConfigChanged(widget.config.copyWith(stages: list));
    widget.onStageAvatarChanged(savedStage.id, result.avatarBytes);
    widget.onStageIllustrationChanged(savedStage.id, result.illustrationBytes);
  }

  void _deleteStage(int index) {
    final removed = widget.config.stages[index];
    final remaining = List<GrowthStage>.from(widget.config.stages)
      ..removeAt(index);
    if (removed.isInitial && remaining.isNotEmpty) {
      remaining[0] = remaining[0].copyWith(isInitial: true);
    }
    // 清理指向已删除阶段的出边跃迁，避免无效引用
    final cleaned = [
      for (final s in remaining)
        s.copyWith(
          transitions: s.transitions
              .where((t) => t.toStageId != removed.id)
              .toList(),
        ),
    ];
    widget.onConfigChanged(widget.config.copyWith(stages: cleaned));
    widget.onStageAvatarChanged(removed.id, null);
    widget.onStageIllustrationChanged(removed.id, null);
    widget.onStageDeleted?.call(removed.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final validationError = widget.enabled
        ? _validateConfig(widget.config)
        : null;

    return ListView(
      padding: const EdgeInsets.only(top: 10, bottom: 28),
      children: [
        SettingsSection(
          title: l10n.studioGrowthSwitchSection,
          footer: l10n.studioGrowthSwitchFooter,
          children: [
            SettingsSwitchTile(
              title: l10n.studioGrowthEnable,
              value: widget.enabled,
              onChanged: widget.onEnabledChanged,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: SwiftButton(
                      compact: true,
                      label: l10n.studioGrowthImportJson,
                      icon: CupertinoIcons.folder_open,
                      style: SwiftButtonStyle.tinted,
                      radius: SwiftRadius.pill,
                      onPressed: _importGrowthJson,
                    ),
                  ),
                  if (widget.enabled) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: SwiftButton(
                        compact: true,
                        label: l10n.studioGrowthExportJson,
                        icon: CupertinoIcons.share,
                        style: SwiftButtonStyle.tinted,
                        radius: SwiftRadius.pill,
                        onPressed: _exportGrowthJson,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (widget.enabled && validationError != null)
          SettingsSection(
            title: l10n.studioGrowthValidationErrorTitle,
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      CupertinoIcons.exclamationmark_triangle_fill,
                      size: 17,
                      color: SwiftColors.red(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        validationError,
                        style: SwiftTypography.footnote(
                          context,
                          color: SwiftColors.red(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        if (widget.enabled) ...[
          SettingsSection(
            title: l10n.studioGrowthIntimacySection,
            children: [
              _textField(
                context,
                label: l10n.studioGrowthIntimacyLabel,
                controller: _labelCtrl,
                placeholder: l10n.studioGrowthIntimacyLabelPh,
                onChanged: (_) => _emitIntimacy(),
              ),
              _textField(
                context,
                label: l10n.studioGrowthIntimacyDesc,
                controller: _descCtrl,
                placeholder: l10n.studioGrowthIntimacyDescPh,
                maxLines: 3,
                onChanged: (_) => _emitIntimacy(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: _miniNum(
                        context,
                        label: l10n.studioGrowthInitVal,
                        controller: _initIntimacyCtrl,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniNum(
                        context,
                        label: l10n.studioGrowthMaxGain,
                        controller: _maxGainCtrl,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniNum(
                        context,
                        label: l10n.studioGrowthMaxLoss,
                        controller: _maxLossCtrl,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.studioGrowthMetricsSection(
              widget.config.metrics.length,
              maxGrowthMetrics,
            ),
            children: [
              for (var i = 0; i < widget.config.metrics.length; i++)
                _MetricRow(
                  metric: widget.config.metrics[i],
                  onEdit: () => _editMetric(widget.config.metrics[i], i),
                  onDelete: () => _deleteMetric(i),
                ),
              if (widget.config.metrics.length < maxGrowthMetrics)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SwiftButton(
                    label: l10n.studioGrowthAddMetric,
                    icon: CupertinoIcons.plus,
                    style: SwiftButtonStyle.tinted,
                    radius: SwiftRadius.pill,
                    onPressed: () => _editMetric(),
                  ),
                ),
            ],
          ),
          SettingsSection(
            title: l10n.studioGrowthStagesSection(
              widget.config.stages.length,
              maxGrowthStages,
            ),
            children: [
              for (var i = 0; i < widget.config.stages.length; i++)
                _StageRow(
                  stage: widget.config.stages[i],
                  hasAvatar: widget.stageAvatarBytes.containsKey(
                    widget.config.stages[i].id,
                  ),
                  hasIllustration: widget.stageIllustrationBytes.containsKey(
                    widget.config.stages[i].id,
                  ),
                  onEdit: () => _editStage(widget.config.stages[i], i),
                  onDelete: widget.config.stages.length <= 1
                      ? null
                      : () => _deleteStage(i),
                ),
              if (widget.config.stages.length < maxGrowthStages)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SwiftButton(
                    label: l10n.studioGrowthAddStage,
                    icon: CupertinoIcons.plus,
                    style: SwiftButtonStyle.filled,
                    radius: SwiftRadius.pill,
                    onPressed: () => _editStage(),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _textField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required String placeholder,
    int maxLines = 1,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: SwiftTypography.footnote(
              context,
              color: SwiftColors.labelSecondary(context),
            ),
          ),
          const SizedBox(height: 6),
          SwiftTextField(
            controller: controller,
            placeholder: placeholder,
            maxLines: maxLines,
            radius: 11,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _miniNum(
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
          radius: 10,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          onChanged: (_) => _emitIntimacy(),
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.metric,
    required this.onEdit,
    required this.onDelete,
  });

  final GrowthMetricDefinition metric;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: SwiftPressable(
              onPressed: onEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${metric.name} (${metric.id})',
                    style: SwiftTypography.subheadline(
                      context,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.studioGrowthMetricSummary(
                      metric.min,
                      metric.max,
                      metric.initial,
                      metric.hidden ? l10n.studioGrowthMetricHiddenTag : '',
                    ),
                    style: SwiftTypography.caption(
                      context,
                      color: SwiftColors.labelSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SwiftButton(
            compact: true,
            icon: CupertinoIcons.pencil,
            iconSize: 15,
            tintColor: SwiftColors.accent(context),
            onPressed: onEdit,
          ),
          SwiftButton(
            compact: true,
            icon: CupertinoIcons.trash,
            iconSize: 15,
            tintColor: SwiftColors.red(context),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.stage,
    required this.hasAvatar,
    required this.hasIllustration,
    required this.onEdit,
    this.onDelete,
  });

  final GrowthStage stage;
  final bool hasAvatar;
  final bool hasIllustration;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: SwiftPressable(
              onPressed: onEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          stage.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SwiftTypography.subheadline(
                            context,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (stage.isInitial) ...[
                        const SizedBox(width: 6),
                        _tag(context, l10n.studioGrowthStageInitialTag),
                      ],
                      if (stage.isEnding) ...[
                        const SizedBox(width: 6),
                        _tag(context, l10n.studioGrowthStageEndingTag),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.studioGrowthStageSummary(
                      stage.id,
                      stage.transitions.length,
                      hasAvatar ? l10n.studioGrowthStageAvatarTag : '',
                      hasIllustration
                          ? l10n.studioGrowthStageIllustrationTag
                          : '',
                    ),
                    style: SwiftTypography.caption(
                      context,
                      color: SwiftColors.labelSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SwiftButton(
            compact: true,
            icon: CupertinoIcons.pencil,
            iconSize: 15,
            tintColor: SwiftColors.accent(context),
            onPressed: onEdit,
          ),
          if (onDelete != null)
            SwiftButton(
              compact: true,
              icon: CupertinoIcons.trash,
              iconSize: 15,
              tintColor: SwiftColors.red(context),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }

  Widget _tag(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: SwiftColors.accentFill(context),
        borderRadius: BorderRadius.circular(SwiftRadius.pill),
      ),
      child: Text(
        text,
        style: SwiftTypography.caption(
          context,
          color: SwiftColors.accent(context),
        ).copyWith(fontSize: 10.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

Future<GrowthMetricDefinition?> _showMetricEditor(
  BuildContext context, {
  GrowthMetricDefinition? metric,
  required Set<String> existingMetricIds,
}) {
  if (useWideLayout(MediaQuery.sizeOf(context))) {
    return showSwiftModalWindow<GrowthMetricDefinition>(
      context: context,
      maxWidth: 560,
      maxHeight: 580,
      showCloseButton: true,
      builder: (_) => _MetricEditorPage(
        metric: metric,
        existingMetricIds: existingMetricIds,
        embedded: true,
      ),
    );
  }
  return Navigator.of(context, rootNavigator: true)
      .push<GrowthMetricDefinition>(
        CupertinoPageRoute(
          builder: (_) => _MetricEditorPage(
            metric: metric,
            existingMetricIds: existingMetricIds,
            embedded: false,
          ),
        ),
      );
}

class _MetricEditorPage extends StatefulWidget {
  const _MetricEditorPage({
    this.metric,
    required this.existingMetricIds,
    required this.embedded,
  });

  final GrowthMetricDefinition? metric;
  final Set<String> existingMetricIds;
  final bool embedded;

  @override
  State<_MetricEditorPage> createState() => _MetricEditorPageState();
}

class _MetricEditorPageState extends State<_MetricEditorPage> {
  late final TextEditingController _idCtrl = TextEditingController(
    text: widget.metric?.id ?? 'trust',
  );
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.metric?.name ?? '',
  );
  late final TextEditingController _descCtrl = TextEditingController(
    text: widget.metric?.description ?? '',
  );
  late final TextEditingController _minCtrl = TextEditingController(
    text: '${widget.metric?.min ?? 0}',
  );
  late final TextEditingController _maxCtrl = TextEditingController(
    text: '${widget.metric?.max ?? 100}',
  );
  late final TextEditingController _initCtrl = TextEditingController(
    text: '${widget.metric?.initial ?? 20}',
  );
  late final TextEditingController _maxGainCtrl = TextEditingController(
    text: '${widget.metric?.maxGain ?? 10}',
  );
  late final TextEditingController _maxLossCtrl = TextEditingController(
    text: '${widget.metric?.maxLoss ?? 10}',
  );
  late bool _hidden = widget.metric?.hidden ?? false;

  @override
  void dispose() {
    for (final c in [
      _idCtrl,
      _nameCtrl,
      _descCtrl,
      _minCtrl,
      _maxCtrl,
      _initCtrl,
      _maxGainCtrl,
      _maxLossCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _showError(String message) {
    final l10n = AppLocalizations.of(context)!;
    showSwiftAlertDialog<void>(
      context: context,
      title: l10n.studioInvalidFormatTitle,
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

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final id = _idCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    if (!RegExp(r'^[a-z][a-z0-9_]{0,31}$').hasMatch(id) ||
        id == 'intimacy' ||
        widget.existingMetricIds.contains(id) ||
        name.isEmpty) {
      _showError(l10n.studioGrowthMetricInvalid);
      return;
    }

    final desc = _descCtrl.text.trim();
    if (name.runes.length > 80 || desc.runes.length > maxGrowthTextRunes) {
      _showError(l10n.studioGrowthTextTooLong);
      return;
    }

    final min = (int.tryParse(_minCtrl.text.trim()) ?? 0).clamp(-9999, 9998);
    final max = (int.tryParse(_maxCtrl.text.trim()) ?? 100).clamp(
      min + 1,
      9999,
    );
    final span = max - min;
    final init = (int.tryParse(_initCtrl.text.trim()) ?? min).clamp(min, max);
    final maxGain = (int.tryParse(_maxGainCtrl.text.trim()) ?? 10).clamp(
      1,
      span,
    );
    final maxLoss = (int.tryParse(_maxLossCtrl.text.trim()) ?? 10).clamp(
      1,
      span,
    );

    Navigator.pop(
      context,
      GrowthMetricDefinition(
        id: id,
        name: name,
        description: _descCtrl.text.trim(),
        min: min,
        max: max,
        initial: init,
        maxGain: maxGain,
        maxLoss: maxLoss,
        hidden: _hidden,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsPageScaffold(
      title: widget.metric == null
          ? l10n.studioGrowthMetricNewTitle
          : l10n.studioGrowthMetricEditTitle,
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
              title: l10n.studioGrowthMetricDefSection,
              children: [
                _row(l10n.studioGrowthMetricIdLabel, _idCtrl, 'trust'),
                _row(
                  l10n.studioGrowthMetricNameLabel,
                  _nameCtrl,
                  l10n.studioGrowthMetricNamePh,
                ),
                _row(
                  l10n.studioGrowthMetricDescLabel,
                  _descCtrl,
                  l10n.studioGrowthMetricDescPh,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _compactField(
                          l10n.studioGrowthMetricMinLabel,
                          _minCtrl,
                          '0',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _compactField(
                          l10n.studioGrowthMetricMaxLabel,
                          _maxCtrl,
                          '100',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _compactField(
                          l10n.studioGrowthMetricInitLabel,
                          _initCtrl,
                          '20',
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _compactField(
                          l10n.studioGrowthMetricMaxGainLabel,
                          _maxGainCtrl,
                          '10',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _compactField(
                          l10n.studioGrowthMetricMaxLossLabel,
                          _maxLossCtrl,
                          '10',
                        ),
                      ),
                    ],
                  ),
                ),
                SettingsSwitchTile(
                  title: l10n.studioGrowthMetricHideSwitch,
                  value: _hidden,
                  onChanged: (v) => setState(() => _hidden = v),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _compactField(String label, TextEditingController ctrl, String ph) {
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
          controller: ctrl,
          placeholder: ph,
          radius: 10,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        ),
      ],
    );
  }

  Widget _row(String label, TextEditingController ctrl, String ph) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: SwiftTypography.footnote(
              context,
              color: SwiftColors.labelSecondary(context),
            ),
          ),
          const SizedBox(height: 5),
          SwiftTextField(
            controller: ctrl,
            placeholder: ph,
            radius: 10,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          ),
        ],
      ),
    );
  }
}

class _StageEditorResult {
  const _StageEditorResult({
    required this.stage,
    required this.avatarBytes,
    required this.illustrationBytes,
  });

  final GrowthStage stage;
  final Uint8List? avatarBytes;
  final Uint8List? illustrationBytes;
}

Future<_StageEditorResult?> _showStageEditor(
  BuildContext context, {
  GrowthStage? stage,
  required String defaultId,
  required Set<String> otherStageIds,
  required Set<String> usedTransitionIds,
  required List<GrowthStage> allStages,
  required Set<String> validMetricIds,
  Uint8List? initialAvatar,
  Uint8List? initialIllustration,
}) {
  if (useWideLayout(MediaQuery.sizeOf(context))) {
    return showSwiftModalWindow<_StageEditorResult>(
      context: context,
      maxWidth: 640,
      maxHeight: 640,
      showCloseButton: true,
      builder: (_) => _StageEditorPage(
        stage: stage,
        defaultId: defaultId,
        otherStageIds: otherStageIds,
        usedTransitionIds: usedTransitionIds,
        allStages: allStages,
        validMetricIds: validMetricIds,
        initialAvatar: initialAvatar,
        initialIllustration: initialIllustration,
        embedded: true,
      ),
    );
  }
  return Navigator.of(context, rootNavigator: true).push<_StageEditorResult>(
    CupertinoPageRoute(
      builder: (_) => _StageEditorPage(
        stage: stage,
        defaultId: defaultId,
        otherStageIds: otherStageIds,
        usedTransitionIds: usedTransitionIds,
        allStages: allStages,
        validMetricIds: validMetricIds,
        initialAvatar: initialAvatar,
        initialIllustration: initialIllustration,
        embedded: false,
      ),
    ),
  );
}

class _StageEditorPage extends StatefulWidget {
  const _StageEditorPage({
    this.stage,
    required this.defaultId,
    required this.otherStageIds,
    required this.usedTransitionIds,
    required this.allStages,
    required this.validMetricIds,
    this.initialAvatar,
    this.initialIllustration,
    required this.embedded,
  });

  final GrowthStage? stage;
  final String defaultId;
  final Set<String> otherStageIds;
  final Set<String> usedTransitionIds;
  final List<GrowthStage> allStages;
  final Set<String> validMetricIds;
  final Uint8List? initialAvatar;
  final Uint8List? initialIllustration;
  final bool embedded;

  @override
  State<_StageEditorPage> createState() => _StageEditorPageState();
}

class _StageEditorPageState extends State<_StageEditorPage> {
  late final TextEditingController _idCtrl = TextEditingController(
    text: widget.stage?.id ?? widget.defaultId,
  );
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.stage?.name ?? '',
  );
  late final TextEditingController _summaryCtrl = TextEditingController(
    text: widget.stage?.summary ?? '',
  );
  late final TextEditingController _overlayCtrl = TextEditingController(
    text: widget.stage?.promptOverlay ?? '',
  );

  late bool _isInitial = widget.stage?.isInitial ?? false;
  late bool _isEnding = widget.stage?.isEnding ?? false;
  late final List<GrowthTransition> _transitions = List.of(
    widget.stage?.transitions ?? const [],
  );
  late Uint8List? _avatarBytes = widget.initialAvatar;
  late Uint8List? _illustrationBytes = widget.initialIllustration;

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    _summaryCtrl.dispose();
    _overlayCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickStageImage({required bool isIllustration}) async {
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
      if (!mounted) return;
      setState(() {
        if (isIllustration) {
          _illustrationBytes = normalized;
        } else {
          _avatarBytes = normalized;
        }
      });
    } catch (e) {
      if (!mounted) return;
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

  Future<void> _addOrEditTransition([
    GrowthTransition? existing,
    int? index,
  ]) async {
    final l10n = AppLocalizations.of(context)!;
    final selfId = _idCtrl.text.trim();
    final targetStages = widget.allStages
        .where((s) => s.id != selfId && s.id != widget.stage?.id)
        .toList();
    if (targetStages.isEmpty) {
      await showSwiftAlertDialog<void>(
        context: context,
        title: l10n.studioInvalidFormatTitle,
        message: l10n.studioGrowthTransitionNoTarget,
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      return;
    }

    final forbiddenTransitionIds = <String>{
      ...widget.usedTransitionIds,
      for (var i = 0; i < _transitions.length; i++)
        if (i != index) _transitions[i].id,
    };

    var nextSeq = _transitions.length + 1;
    while (forbiddenTransitionIds.contains('${selfId}_to_$nextSeq')) {
      nextSeq++;
    }

    final saved = await _showTransitionEditor(
      context,
      transition: existing,
      defaultId: '${selfId}_to_$nextSeq',
      targetStages: targetStages,
      forbiddenIds: forbiddenTransitionIds,
      validMetricIds: widget.validMetricIds,
    );
    if (saved == null || !mounted) return;

    setState(() {
      if (index != null && index >= 0 && index < _transitions.length) {
        _transitions[index] = saved;
      } else if (_transitions.length < maxGrowthTransitionsPerStage) {
        _transitions.add(saved);
      }
    });
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final id = _idCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    if (!RegExp(r'^[a-z][a-z0-9_]{0,31}$').hasMatch(id) ||
        widget.otherStageIds.contains(id) ||
        name.isEmpty) {
      showSwiftAlertDialog<void>(
        context: context,
        title: l10n.studioInvalidFormatTitle,
        message: l10n.studioGrowthStageInvalid,
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      return;
    }

    final summary = _summaryCtrl.text.trim();
    final overlay = _overlayCtrl.text.trim();
    if (name.runes.length > 80 ||
        summary.runes.length > maxGrowthTextRunes ||
        overlay.runes.length > maxGrowthOverlayRunes) {
      showSwiftAlertDialog<void>(
        context: context,
        title: l10n.studioInvalidFormatTitle,
        message: l10n.studioGrowthTextTooLong,
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      return;
    }

    Navigator.pop(
      context,
      _StageEditorResult(
        stage: GrowthStage(
          id: id,
          name: name,
          summary: summary,
          isInitial: _isInitial,
          isEnding: _isEnding,
          promptOverlay: overlay,
          transitions: _transitions,
        ),
        avatarBytes: _avatarBytes,
        illustrationBytes: _illustrationBytes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsPageScaffold(
      title: widget.stage == null
          ? l10n.studioGrowthStageNewTitle
          : l10n.studioGrowthStageEditTitle,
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
              title: l10n.studioGrowthStageBasicSection,
              children: [
                _row(l10n.studioGrowthStageIdLabel, _idCtrl, 'stage_1'),
                _row(
                  l10n.studioGrowthStageNameLabel,
                  _nameCtrl,
                  l10n.studioGrowthStageNamePh,
                ),
                _row(
                  l10n.studioGrowthStageSummaryLabel,
                  _summaryCtrl,
                  l10n.studioGrowthStageSummaryPh,
                  maxLines: 3,
                ),
                _row(
                  l10n.studioGrowthStageOverlayLabel,
                  _overlayCtrl,
                  l10n.studioGrowthStageOverlayPh,
                  maxLines: 6,
                ),
                SettingsSwitchTile(
                  title: l10n.studioGrowthStageSetInitial,
                  value: _isInitial,
                  onChanged: (v) {
                    if (!v && (widget.stage?.isInitial ?? false)) {
                      // 避免当前唯一初始阶段被取消后无初始节点
                      final hasOtherInitial = widget.allStages.any(
                        (s) => s.id != widget.stage?.id && s.isInitial,
                      );
                      if (!hasOtherInitial) {
                        showSwiftAlertDialog<void>(
                          context: context,
                          title: l10n.studioInvalidFormatTitle,
                          message: l10n.studioGrowthStageInitialRequired,
                          actions: [
                            SwiftDialogAction(
                              label: l10n.ok,
                              isDefault: true,
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        );
                        return;
                      }
                    }
                    setState(() => _isInitial = v);
                  },
                ),
                SettingsSwitchTile(
                  title: l10n.studioGrowthStageSetEnding,
                  value: _isEnding,
                  onChanged: (v) => setState(() => _isEnding = v),
                ),
              ],
            ),
            SettingsSection(
              title: l10n.studioGrowthStageAssetsSection,
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      if (_avatarBytes != null || _illustrationBytes != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              if (_avatarBytes != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(36),
                                  child: Image.memory(
                                    _avatarBytes!,
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              if (_illustrationBytes != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    SwiftRadius.sm,
                                  ),
                                  child: Image.memory(
                                    _illustrationBytes!,
                                    width: 64,
                                    height: 88,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: SwiftButton(
                              label: _avatarBytes == null
                                  ? l10n.studioGrowthStagePickAvatar
                                  : l10n.studioGrowthStageChangeAvatar,
                              style: SwiftButtonStyle.tinted,
                              radius: SwiftRadius.pill,
                              onPressed: () =>
                                  _pickStageImage(isIllustration: false),
                            ),
                          ),
                          if (_avatarBytes != null) ...[
                            const SizedBox(width: 6),
                            SwiftButton(
                              compact: true,
                              icon: CupertinoIcons.trash,
                              tintColor: SwiftColors.red(context),
                              onPressed: () =>
                                  setState(() => _avatarBytes = null),
                            ),
                          ],
                          const SizedBox(width: 10),
                          Expanded(
                            child: SwiftButton(
                              label: _illustrationBytes == null
                                  ? l10n.studioGrowthStagePickIllustration
                                  : l10n.studioGrowthStageChangeIllustration,
                              style: SwiftButtonStyle.tinted,
                              radius: SwiftRadius.pill,
                              onPressed: () =>
                                  _pickStageImage(isIllustration: true),
                            ),
                          ),
                          if (_illustrationBytes != null) ...[
                            const SizedBox(width: 6),
                            SwiftButton(
                              compact: true,
                              icon: CupertinoIcons.trash,
                              tintColor: SwiftColors.red(context),
                              onPressed: () =>
                                  setState(() => _illustrationBytes = null),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SettingsSection(
              title: l10n.studioGrowthStageTransitionsSection(
                _transitions.length,
              ),
              children: [
                for (var i = 0; i < _transitions.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SwiftPressable(
                            onPressed: () =>
                                _addOrEditTransition(_transitions[i], i),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '→ ${_transitions[i].toStageId}'
                                  '${_transitions[i].milestoneTitle.isNotEmpty ? ' · ${_transitions[i].milestoneTitle}' : ''}',
                                  style: SwiftTypography.subheadline(
                                    context,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _transitions[i].conditions.isNotEmpty
                                      ? CharacterStudioDraft.formatConditionLines(
                                          _transitions[i].conditions,
                                        ).replaceAll('\n', ', ')
                                      : (_transitions[i]
                                                .narrativeTrigger
                                                .isNotEmpty
                                            ? _transitions[i].narrativeTrigger
                                            : l10n.studioGrowthStageTransitionDefault),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: SwiftTypography.caption(
                                    context,
                                    color: SwiftColors.labelSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SwiftButton(
                          compact: true,
                          icon: CupertinoIcons.pencil,
                          iconSize: 15,
                          tintColor: SwiftColors.accent(context),
                          onPressed: () =>
                              _addOrEditTransition(_transitions[i], i),
                        ),
                        SwiftButton(
                          compact: true,
                          icon: CupertinoIcons.trash,
                          iconSize: 15,
                          tintColor: SwiftColors.red(context),
                          onPressed: () =>
                              setState(() => _transitions.removeAt(i)),
                        ),
                      ],
                    ),
                  ),
                if (_transitions.length < maxGrowthTransitionsPerStage)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: SwiftButton(
                      label: l10n.studioGrowthStageAddTransition,
                      icon: CupertinoIcons.arrow_branch,
                      style: SwiftButtonStyle.tinted,
                      radius: SwiftRadius.pill,
                      onPressed: () => _addOrEditTransition(),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    String label,
    TextEditingController ctrl,
    String ph, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: SwiftTypography.footnote(
              context,
              color: SwiftColors.labelSecondary(context),
            ),
          ),
          const SizedBox(height: 5),
          SwiftTextField(
            controller: ctrl,
            placeholder: ph,
            maxLines: maxLines,
            radius: 10,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          ),
        ],
      ),
    );
  }
}

Future<GrowthTransition?> _showTransitionEditor(
  BuildContext context, {
  GrowthTransition? transition,
  required String defaultId,
  required List<GrowthStage> targetStages,
  required Set<String> forbiddenIds,
  required Set<String> validMetricIds,
}) {
  if (useWideLayout(MediaQuery.sizeOf(context))) {
    return showSwiftModalWindow<GrowthTransition>(
      context: context,
      maxWidth: 560,
      maxHeight: 600,
      showCloseButton: true,
      builder: (_) => _TransitionEditorPage(
        transition: transition,
        defaultId: defaultId,
        targetStages: targetStages,
        forbiddenIds: forbiddenIds,
        validMetricIds: validMetricIds,
        embedded: true,
      ),
    );
  }
  return Navigator.of(context, rootNavigator: true).push<GrowthTransition>(
    CupertinoPageRoute(
      builder: (_) => _TransitionEditorPage(
        transition: transition,
        defaultId: defaultId,
        targetStages: targetStages,
        forbiddenIds: forbiddenIds,
        validMetricIds: validMetricIds,
        embedded: false,
      ),
    ),
  );
}

class _TransitionEditorPage extends StatefulWidget {
  const _TransitionEditorPage({
    this.transition,
    required this.defaultId,
    required this.targetStages,
    required this.forbiddenIds,
    required this.validMetricIds,
    required this.embedded,
  });

  final GrowthTransition? transition;
  final String defaultId;
  final List<GrowthStage> targetStages;
  final Set<String> forbiddenIds;
  final Set<String> validMetricIds;
  final bool embedded;

  @override
  State<_TransitionEditorPage> createState() => _TransitionEditorPageState();
}

class _TransitionEditorPageState extends State<_TransitionEditorPage> {
  late final TextEditingController _idCtrl = TextEditingController(
    text: widget.transition?.id ?? widget.defaultId,
  );
  late final TextEditingController _milestoneCtrl = TextEditingController(
    text: widget.transition?.milestoneTitle ?? '',
  );
  late final TextEditingController _priorityCtrl = TextEditingController(
    text: '${widget.transition?.priority ?? 100}',
  );
  late final TextEditingController _conditionsCtrl = TextEditingController(
    text: widget.transition != null
        ? CharacterStudioDraft.formatConditionLines(
            widget.transition!.conditions,
          )
        : 'intimacy >= 40',
  );
  late final TextEditingController _narrativeCtrl = TextEditingController(
    text: widget.transition?.narrativeTrigger ?? '',
  );
  late final TextEditingController _beatCtrl = TextEditingController(
    text: widget.transition?.transitionBeat ?? '',
  );

  late String _toStageId =
      (widget.transition != null &&
          widget.targetStages.any((s) => s.id == widget.transition!.toStageId))
      ? widget.transition!.toStageId
      : widget.targetStages.first.id;
  late bool _reversible = widget.transition?.reversible ?? false;

  @override
  void dispose() {
    _idCtrl.dispose();
    _milestoneCtrl.dispose();
    _priorityCtrl.dispose();
    _conditionsCtrl.dispose();
    _narrativeCtrl.dispose();
    _beatCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final id = _idCtrl.text.trim();
    final parsed = CharacterStudioDraft.parseConditionLines(
      _conditionsCtrl.text,
      validMetricIds: widget.validMetricIds,
    );
    final narrative = _narrativeCtrl.text.trim();
    final beat = _beatCtrl.text.trim();
    final milestone = _milestoneCtrl.text.trim();

    if (narrative.runes.length > maxGrowthTextRunes ||
        beat.runes.length > maxGrowthTextRunes ||
        milestone.runes.length > 80) {
      showSwiftAlertDialog<void>(
        context: context,
        title: l10n.studioInvalidFormatTitle,
        message: l10n.studioGrowthTextTooLong,
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      return;
    }

    if (parsed.errors.isNotEmpty) {
      showSwiftAlertDialog<void>(
        context: context,
        title: l10n.studioInvalidFormatTitle,
        message: l10n.studioWiUnlockConditionSyntaxError(
          parsed.errors.join(', '),
        ),
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      return;
    }

    if (!RegExp(r'^[a-z][a-z0-9_]{0,31}$').hasMatch(id) ||
        widget.forbiddenIds.contains(id) ||
        (parsed.conditions.isEmpty && narrative.isEmpty)) {
      showSwiftAlertDialog<void>(
        context: context,
        title: l10n.studioInvalidFormatTitle,
        message: l10n.studioGrowthTransitionInvalid,
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      return;
    }

    Navigator.pop(
      context,
      GrowthTransition(
        id: id,
        toStageId: _toStageId,
        priority: int.tryParse(_priorityCtrl.text.trim()) ?? 100,
        reversible: _reversible,
        conditions: parsed.conditions,
        narrativeTrigger: narrative,
        transitionBeat: _beatCtrl.text.trim(),
        milestoneTitle: _milestoneCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsPageScaffold(
      title: widget.transition == null
          ? l10n.studioGrowthTransitionNewTitle
          : l10n.studioGrowthTransitionEditTitle,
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
              title: l10n.studioGrowthTransitionTargetLabel,
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final stage in widget.targetStages)
                        SwiftPressable(
                          onPressed: () =>
                              setState(() => _toStageId = stage.id),
                          pressedScale: 0.94,
                          radius: SwiftRadius.pill,
                          backgroundColor: _toStageId == stage.id
                              ? SwiftColors.accentFill(context)
                              : SwiftColors.fillSoft(context),
                          borderSide: BorderSide(
                            color: _toStageId == stage.id
                                ? SwiftColors.accent(context)
                                : SwiftColors.hairline(context),
                            width: _toStageId == stage.id ? 1.0 : 0.5,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Text(
                              '${stage.name} (${stage.id})',
                              style: SwiftTypography.caption(
                                context,
                                color: _toStageId == stage.id
                                    ? SwiftColors.accent(context)
                                    : SwiftColors.labelSecondary(context),
                              ).copyWith(
                                fontWeight: _toStageId == stage.id
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            SettingsSection(
              title: l10n.studioGrowthTransitionTitleLabel,
              children: [
                _field(
                  l10n.studioGrowthTransitionIdLabel,
                  _idCtrl,
                  widget.defaultId,
                ),
                _field(
                  l10n.studioGrowthTransitionTitleLabel,
                  _milestoneCtrl,
                  l10n.studioGrowthTransitionTitlePh,
                ),
                _field(
                  l10n.studioGrowthTransitionPriorityLabel,
                  _priorityCtrl,
                  '100',
                ),
                SettingsSwitchTile(
                  title: l10n.studioGrowthTransitionReversible,
                  value: _reversible,
                  onChanged: (v) => setState(() => _reversible = v),
                ),
                _field(
                  l10n.studioGrowthTransitionConditionsLabel,
                  _conditionsCtrl,
                  l10n.studioGrowthTransitionConditionsPh,
                  maxLines: 5,
                ),
                _field(
                  l10n.studioGrowthTransitionNarrativeLabel,
                  _narrativeCtrl,
                  l10n.studioGrowthTransitionNarrativePh,
                  maxLines: 3,
                ),
                _field(
                  l10n.studioGrowthTransitionBeatLabel,
                  _beatCtrl,
                  l10n.studioGrowthTransitionBeatPh,
                  maxLines: 3,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl,
    String ph, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: SwiftTypography.footnote(
              context,
              color: SwiftColors.labelSecondary(context),
            ),
          ),
          const SizedBox(height: 5),
          SwiftTextField(
            controller: ctrl,
            placeholder: ph,
            maxLines: maxLines,
            radius: 10,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          ),
        ],
      ),
    );
  }
}
