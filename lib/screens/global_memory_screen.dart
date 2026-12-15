import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/global_memory.dart';
import '../services/ai_service.dart';
import '../services/global_memory_service.dart';
import '../utils/platform_utils.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';

/// 跨对话全局记忆管理页面。
///
/// 支持分类筛选、手动新增/编辑/删除、一键调用当前模型语义去重整理，以及清空全部。
class GlobalMemoryScreen extends StatefulWidget {
  const GlobalMemoryScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
    this.service,
  });

  final bool embedded;
  final String? previousPageTitle;
  final GlobalMemoryService? service;

  @override
  State<GlobalMemoryScreen> createState() => _GlobalMemoryScreenState();
}

class _GlobalMemoryScreenState extends State<GlobalMemoryScreen> {
  late final GlobalMemoryService _service =
      widget.service ?? GlobalMemoryService();
  final AIService _aiService = AIService();

  List<GlobalMemoryEntry> _entries = const [];
  GlobalMemoryCategory? _filterCategory;
  bool _isLoading = true;
  bool _isDeduplicating = false;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _aiService.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    final entries = await _service.loadAll();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _isLoading = false;
    });
  }

  List<GlobalMemoryEntry> get _filteredEntries {
    if (_filterCategory == null) return _entries;
    return _entries
        .where((item) => item.category == _filterCategory)
        .toList(growable: false);
  }

  String _categoryLabel(AppLocalizations l10n, GlobalMemoryCategory category) {
    switch (category) {
      case GlobalMemoryCategory.profile:
        return l10n.globalMemoryCategoryProfile;
      case GlobalMemoryCategory.preference:
        return l10n.globalMemoryCategoryPreference;
      case GlobalMemoryCategory.project:
        return l10n.globalMemoryCategoryProject;
      case GlobalMemoryCategory.constraint:
        return l10n.globalMemoryCategoryConstraint;
      case GlobalMemoryCategory.other:
        return l10n.globalMemoryCategoryOther;
    }
  }

  Color _categoryColor(BuildContext context, GlobalMemoryCategory category) {
    switch (category) {
      case GlobalMemoryCategory.profile:
        return CupertinoColors.systemBlue.resolveFrom(context);
      case GlobalMemoryCategory.preference:
        return CupertinoColors.systemPurple.resolveFrom(context);
      case GlobalMemoryCategory.project:
        return CupertinoColors.systemGreen.resolveFrom(context);
      case GlobalMemoryCategory.constraint:
        return CupertinoColors.systemOrange.resolveFrom(context);
      case GlobalMemoryCategory.other:
        return SwiftColors.labelSecondary(context);
    }
  }

  String _formatDate(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  Future<void> _openEditor({GlobalMemoryEntry? existing}) async {
    final l10n = AppLocalizations.of(context)!;
    final isWide =
        widget.embedded || useWideLayout(MediaQuery.sizeOf(context));
    final title = existing == null
        ? l10n.globalMemoryAdd
        : l10n.globalMemoryEdit;
    final controller = TextEditingController(text: existing?.content ?? '');
    var selectedCategory = existing?.category ?? GlobalMemoryCategory.preference;

    Widget buildEditorBody(
      BuildContext modalContext,
      StateSetter setModalState, {
      required bool showHeaderRow,
    }) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeaderRow) ...[
            Row(
              children: [
                SwiftButton(
                  label: l10n.cancel,
                  compact: true,
                  onPressed: () => Navigator.pop(modalContext, false),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: SwiftTypography.headline(modalContext),
                  ),
                ),
                SwiftButton(
                  label: l10n.save,
                  compact: true,
                  style: SwiftButtonStyle.filled,
                  radius: SwiftRadius.pill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  onPressed: () {
                    if (controller.text.trim().isEmpty) return;
                    Navigator.pop(modalContext, true);
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Text(
            l10n.globalMemoryCategoryLabel,
            style: SwiftTypography.footnote(
              modalContext,
              color: SwiftColors.labelSecondary(modalContext),
            ).copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cat in GlobalMemoryCategory.values)
                _CategoryChip(
                  label: _categoryLabel(l10n, cat),
                  selected: selectedCategory == cat,
                  accentColor: _categoryColor(modalContext, cat),
                  onTap: () => setModalState(() => selectedCategory = cat),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SwiftTextField(
            controller: controller,
            placeholder: l10n.globalMemoryContentPlaceholder,
            minLines: 4,
            maxLines: 6,
            autofocus: true,
            radius: 14,
          ),
          if (!showHeaderRow) ...[
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SwiftButton(
                  label: l10n.cancel,
                  style: SwiftButtonStyle.tinted,
                  radius: SwiftRadius.pill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  onPressed: () => Navigator.pop(modalContext, false),
                ),
                const SizedBox(width: 10),
                SwiftButton(
                  label: l10n.save,
                  style: SwiftButtonStyle.filled,
                  radius: SwiftRadius.pill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  onPressed: () {
                    if (controller.text.trim().isEmpty) return;
                    Navigator.pop(modalContext, true);
                  },
                ),
              ],
            ),
          ],
        ],
      );
    }

    bool? saved;
    String text = '';
    try {
      saved = isWide
          ? await showSwiftModalWindow<bool>(
              context: context,
              title: title,
              maxWidth: 480,
              maxHeight: 360,
              showCloseButton: true,
              builder: (modalContext) {
                return StatefulBuilder(
                  builder: (ctx, setModalState) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: buildEditorBody(
                      modalContext,
                      setModalState,
                      showHeaderRow: false,
                    ),
                  ),
                );
              },
            )
          : await showSwiftSheet<bool>(
              context: context,
              builder: (sheetContext) {
                return StatefulBuilder(
                  builder: (ctx, setSheetState) {
                    final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
                      child: buildEditorBody(
                        sheetContext,
                        setSheetState,
                        showHeaderRow: true,
                      ),
                    );
                  },
                );
              },
            );
      text = controller.text.trim();
    } finally {
      Future<void>.delayed(
        const Duration(milliseconds: 300),
        controller.dispose,
      );
    }

    if (!mounted) return;
    if (saved == true && text.isNotEmpty) {
      await _service.saveManual(
        id: existing?.id,
        category: selectedCategory,
        content: text,
      );
      await _loadEntries();
    }
  }

  Future<void> _confirmDelete(GlobalMemoryEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.delete,
      message: l10n.globalMemoryDeleteConfirm,
      actions: [
        SwiftDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        SwiftDialogAction(
          label: l10n.delete,
          isDestructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (confirmed == true) {
      await _service.deleteById(entry.id);
      await _loadEntries();
    }
  }

  Future<void> _confirmClearAll() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.globalMemoryClearAll,
      message: l10n.globalMemoryClearConfirm,
      actions: [
        SwiftDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        SwiftDialogAction(
          label: l10n.delete,
          isDestructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (confirmed == true) {
      await _service.clearAll();
      await _loadEntries();
    }
  }

  Future<void> _runDeduplicate() async {
    if (_isDeduplicating || _entries.length <= 1) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isDeduplicating = true);
    try {
      final result = await _service.deduplicateNow(
        client: AIServiceMemoryUpdateClient(_aiService, l10n),
      );
      await _loadEntries();
      if (!mounted) return;
      final message = result.changed
          ? l10n.globalMemoryDeduplicateDone(result.updated, result.deleted)
          : l10n.globalMemoryDeduplicateNoChange;
      await showSwiftAlertDialog<void>(
        context: context,
        title: l10n.globalMemoryDeduplicate,
        message: message,
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    } catch (error) {
      if (!mounted) return;
      await showSwiftAlertDialog<void>(
        context: context,
        title: l10n.globalMemoryDeduplicate,
        message: l10n.globalMemoryDeduplicateFailed(
          error.toString().replaceFirst('Exception: ', ''),
        ),
        actions: [
          SwiftDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    } finally {
      if (mounted) {
        setState(() => _isDeduplicating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visible = _filteredEntries;

    return SettingsPageScaffold(
      title: l10n.globalMemoryTitle,
      embeddedTitle: l10n.globalMemoryTitle,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: _isLoading
          ? const Center(child: SwiftLoadingIndicator())
          : Builder(
              builder: (innerCtx) => ListView(
                padding:
                    MediaQuery.paddingOf(innerCtx) +
                    const EdgeInsets.only(top: 10, bottom: 32),
                children: [
                // 分类筛选与操作条
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _CategoryChip(
                                label:
                                    '${l10n.globalMemoryCategoryAll} (${_entries.length})',
                                selected: _filterCategory == null,
                                accentColor: SwiftColors.accent(context),
                                onTap: () =>
                                    setState(() => _filterCategory = null),
                              ),
                              for (final cat in GlobalMemoryCategory.values)
                                _CategoryChip(
                                  label: _categoryLabel(l10n, cat),
                                  selected: _filterCategory == cat,
                                  accentColor: _categoryColor(context, cat),
                                  onTap: () =>
                                      setState(() => _filterCategory = cat),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              SwiftButton(
                                label: l10n.globalMemoryAdd,
                                icon: CupertinoIcons.add,
                                iconSize: 14,
                                compact: true,
                                style: SwiftButtonStyle.filled,
                                radius: SwiftRadius.pill,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                onPressed: () => _openEditor(),
                              ),
                              SwiftButton(
                                style: SwiftButtonStyle.tinted,
                                compact: true,
                                radius: SwiftRadius.pill,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                onPressed:
                                    (_isDeduplicating || _entries.length <= 1)
                                    ? null
                                    : _runDeduplicate,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_isDeduplicating)
                                      const SwiftLoadingIndicator(
                                        size: 14,
                                        strokeWidth: 2,
                                      )
                                    else
                                      Icon(
                                        CupertinoIcons.sparkles,
                                        size: 14,
                                        color: _entries.length <= 1
                                            ? SwiftColors.labelTertiary(context)
                                            : SwiftColors.accent(context),
                                      ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _isDeduplicating
                                          ? l10n.globalMemoryDeduplicating
                                          : l10n.globalMemoryDeduplicate,
                                      style: SwiftTypography.subheadline(
                                        context,
                                        color: _entries.length <= 1
                                            ? SwiftColors.labelTertiary(context)
                                            : SwiftColors.accent(context),
                                        weight: FontWeight.w500,
                                      ).copyWith(fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              if (_entries.isNotEmpty)
                                SwiftButton(
                                  label: l10n.globalMemoryClearAll,
                                  icon: CupertinoIcons.trash,
                                  iconSize: 14,
                                  compact: true,
                                  style: SwiftButtonStyle.destructive,
                                  radius: SwiftRadius.pill,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  onPressed: _confirmClearAll,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (visible.isEmpty)
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 48,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              CupertinoIcons.sparkles,
                              size: 40,
                              color: SwiftColors.labelTertiary(context),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.globalMemoryEmptyTitle,
                              style: SwiftTypography.headline(context),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.globalMemoryEmptyDesc,
                              style: SwiftTypography.footnote(
                                context,
                                color: SwiftColors.labelSecondary(context),
                              ).copyWith(height: 1.45),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SettingsSection(
                    title: l10n.globalMemoryCount(visible.length),
                    children: [
                      for (final entry in visible)
                        _GlobalMemoryRow(
                          entry: entry,
                          categoryLabel: _categoryLabel(l10n, entry.category),
                          categoryColor: _categoryColor(
                            context,
                            entry.category,
                          ),
                          sourceLabel: entry.source == GlobalMemorySource.manual
                              ? l10n.globalMemorySourceManual
                              : l10n.globalMemorySourceAuto,
                          dateText: _formatDate(entry.updatedAt),
                          onEdit: () => _openEditor(existing: entry),
                          onDelete: () => _confirmDelete(entry),
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SwiftPressable(
      onPressed: onTap,
      radius: SwiftRadius.pill,
      pressedScale: 0.96,
      backgroundColor: selected
          ? accentColor.withValues(alpha: 0.16)
          : SwiftColors.fillSoft(context),
      borderSide: BorderSide(
        color: selected
            ? accentColor.withValues(alpha: 0.65)
            : SwiftColors.hairline(context),
        width: selected ? 1.0 : 0.6,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        label,
        style: SwiftTypography.caption(
          context,
          color: selected ? accentColor : SwiftColors.labelSecondary(context),
        ).copyWith(
          fontSize: 12.5,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _GlobalMemoryRow extends StatelessWidget {
  const _GlobalMemoryRow({
    required this.entry,
    required this.categoryLabel,
    required this.categoryColor,
    required this.sourceLabel,
    required this.dateText,
    required this.onEdit,
    required this.onDelete,
  });

  final GlobalMemoryEntry entry;
  final String categoryLabel;
  final Color categoryColor;
  final String sourceLabel;
  final String dateText;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SwiftPressable(
      onPressed: onEdit,
      radius: 0,
      pressedScale: 0.994,
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(SwiftRadius.pill),
                      ),
                      child: Text(
                        categoryLabel,
                        style: SwiftTypography.caption(
                          context,
                          color: categoryColor,
                        ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '$sourceLabel · $dateText',
                      style: SwiftTypography.caption(
                        context,
                        color: SwiftColors.labelTertiary(context),
                      ).copyWith(fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  entry.content,
                  style: SwiftTypography.body(context).copyWith(
                    fontSize: 14.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SwiftButton(
            icon: CupertinoIcons.trash,
            iconSize: 16,
            compact: true,
            padding: const EdgeInsets.all(6),
            tintColor: SwiftColors.red(context),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
