import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show SelectableText;

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/character_growth.dart';
import '../../models/world_info.dart';
import '../../utils/token_estimator.dart';
import '../../widgets/settings/settings_section.dart';

/// 预览、Token 统计、直接保存到预设库、导出 `.lumenflow`/`.xml` 与导入/清空页签。
class StudioPreviewTab extends StatefulWidget {
  const StudioPreviewTab({
    super.key,
    required this.name,
    required this.description,
    required this.author,
    required this.version,
    required this.language,
    required this.tags,
    required this.effectiveContent,
    required this.isXml,
    required this.worldInfo,
    required this.growthConfig,
    required this.avatarBytes,
    required this.illustrationBytes,
    required this.isSaving,
    required this.isEditingExisting,
    required this.onSaveToLibrary,
    required this.onExportArchive,
    required this.onDownloadXml,
    required this.onImportFile,
    required this.onClearForm,
  });

  final String name;
  final String description;
  final String author;
  final String version;
  final String? language;
  final List<String> tags;
  final String effectiveContent;
  final bool isXml;
  final WorldInfo? worldInfo;
  final CharacterGrowthConfig? growthConfig;
  final Uint8List? avatarBytes;
  final Uint8List? illustrationBytes;
  final bool isSaving;
  final bool isEditingExisting;
  final VoidCallback onSaveToLibrary;
  final VoidCallback onExportArchive;
  final VoidCallback onDownloadXml;
  final VoidCallback onImportFile;
  final VoidCallback onClearForm;

  @override
  State<StudioPreviewTab> createState() => _StudioPreviewTabState();
}

class _StudioPreviewTabState extends State<StudioPreviewTab> {
  bool _showRaw = false;
  bool _copiedFeedback = false;

  Future<void> _copyContent() async {
    await Clipboard.setData(ClipboardData(text: widget.effectiveContent));
    if (!mounted) return;
    setState(() => _copiedFeedback = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiedFeedback = false);
    });
  }

  Widget _avatarPlaceholder(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: SwiftColors.fillSoft(context),
      ),
      child: Icon(
        CupertinoIcons.person_fill,
        size: 28,
        color: SwiftColors.labelTertiary(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final xmlTokens = TokenEstimator.estimate(widget.effectiveContent);
    final wiTokens = widget.worldInfo == null
        ? 0
        : TokenEstimator.estimate(jsonEncode(widget.worldInfo!.toJson()));
    final growthTokens = widget.growthConfig == null
        ? 0
        : TokenEstimator.estimate(jsonEncode(widget.growthConfig!.toJson()));

    return ListView(
      padding: const EdgeInsets.only(top: 10, bottom: 28),
      children: [
        SettingsSection(
          title: l10n.studioPreviewOverviewSection,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.avatarBytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Image.memory(
                        widget.avatarBytes!,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, _, _) => _avatarPlaceholder(ctx),
                      ),
                    )
                  else
                    _avatarPlaceholder(context),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name.trim().isEmpty
                              ? l10n.studioUnnamedCharacter
                              : widget.name.trim(),
                          style: SwiftTypography.headline(context).copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${widget.author.trim().isEmpty ? l10n.studioAnonymousAuthor : widget.author.trim()} · ${widget.version.trim().isEmpty ? 'v1.0' : widget.version.trim()}${widget.language != null ? ' · ${widget.language!.toUpperCase()}' : ''}',
                          style: SwiftTypography.caption(
                            context,
                            color: SwiftColors.labelSecondary(context),
                          ),
                        ),
                        if (widget.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            widget.description.trim(),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: SwiftTypography.footnote(
                              context,
                              color: SwiftColors.labelSecondary(context),
                            ),
                          ),
                        ],
                        if (widget.tags.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final tag in widget.tags)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: SwiftColors.accentFill(context),
                                    borderRadius: BorderRadius.circular(
                                      SwiftRadius.pill,
                                    ),
                                  ),
                                  child: Text(
                                    '#$tag',
                                    style: SwiftTypography.caption(
                                      context,
                                      color: SwiftColors.accent(context),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SettingsSection(
          title: l10n.studioPreviewStatsSection,
          children: [
            _statRow(
              context,
              widget.isXml ? 'XML' : 'TXT',
              '~$xmlTokens tokens',
            ),
            _statRow(
              context,
              l10n.studioTabWorldInfo,
              widget.worldInfo == null
                  ? l10n.studioPreviewStatsNotEnabled
                  : l10n.studioPreviewStatsWorldInfo(
                      widget.worldInfo!.entries.length,
                      wiTokens,
                    ),
            ),
            _statRow(
              context,
              l10n.studioTabGrowth,
              widget.growthConfig == null
                  ? l10n.studioPreviewStatsNotEnabled
                  : l10n.studioPreviewStatsGrowth(
                      widget.growthConfig!.stages.length,
                      widget.growthConfig!.metrics.length,
                      growthTokens,
                    ),
            ),
            _statRow(
              context,
              l10n.studioPreviewVisualAssets,
              '${widget.avatarBytes != null ? l10n.studioPreviewHasAvatar : l10n.studioPreviewNoAvatar} · ${widget.illustrationBytes != null ? l10n.studioPreviewHasIllustration : l10n.studioPreviewNoIllustration}',
            ),
          ],
        ),
        SettingsSection(
          title: l10n.studioPreviewSaveSection,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwiftButton(
                    label: widget.isEditingExisting
                        ? l10n.studioPreviewSaveUpdate
                        : l10n.studioPreviewSaveCreate,
                    icon: CupertinoIcons.checkmark_circle_fill,
                    style: SwiftButtonStyle.filled,
                    radius: SwiftRadius.pill,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onPressed: widget.isSaving ? null : widget.onSaveToLibrary,
                  ),
                  if (widget.isXml) ...[
                    const SizedBox(height: 10),
                    SwiftButton(
                      label: l10n.studioPreviewExportArchive,
                      icon: CupertinoIcons.share,
                      style: SwiftButtonStyle.tinted,
                      radius: SwiftRadius.pill,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      onPressed: widget.isSaving ? null : widget.onExportArchive,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SwiftButton(
                        compact: true,
                        label: l10n.studioImportFileAction,
                        icon: CupertinoIcons.folder_open,
                        style: SwiftButtonStyle.tinted,
                        radius: SwiftRadius.pill,
                        onPressed: widget.isSaving ? null : widget.onImportFile,
                      ),
                      if (widget.isXml)
                        SwiftButton(
                          compact: true,
                          label: l10n.studioDownloadXml,
                          icon: CupertinoIcons.arrow_down_doc,
                          style: SwiftButtonStyle.tinted,
                          radius: SwiftRadius.pill,
                          onPressed:
                              widget.isSaving ? null : widget.onDownloadXml,
                        ),
                      SwiftButton(
                        compact: true,
                        label: _copiedFeedback
                            ? l10n.studioCopied
                            : l10n.studioCopyXml,
                        icon: _copiedFeedback
                            ? CupertinoIcons.checkmark
                            : CupertinoIcons.doc_on_doc,
                        style: SwiftButtonStyle.tinted,
                        radius: SwiftRadius.pill,
                        onPressed: _copyContent,
                      ),
                      SwiftButton(
                        compact: true,
                        label: l10n.studioClearForm,
                        icon: CupertinoIcons.trash,
                        style: SwiftButtonStyle.tinted,
                        tintColor: SwiftColors.red(context),
                        radius: SwiftRadius.pill,
                        onPressed: widget.isSaving ? null : widget.onClearForm,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SettingsSection(
          title: l10n.studioPreviewSourceSection,
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: SwiftDisclosureGroup(
                isExpanded: _showRaw,
                onChanged: (v) => setState(() => _showRaw = v),
                header: Text(
                  _showRaw
                      ? l10n.studioPreviewSourceCollapse
                      : l10n.studioPreviewSourceExpand,
                  style: SwiftTypography.subheadline(
                    context,
                    color: SwiftColors.accent(context),
                    weight: FontWeight.w500,
                  ),
                ),
                content: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SwiftColors.fillSoft(context),
                    borderRadius: BorderRadius.circular(SwiftRadius.sm),
                  ),
                  child: SelectableText(
                    widget.effectiveContent,
                    style: SwiftTypography.caption(context).copyWith(
                      fontFamily: 'monospace',
                      height: 1.45,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: SwiftTypography.subheadline(context),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SwiftTypography.subheadline(
                context,
                color: SwiftColors.labelSecondary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
