import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/character_growth.dart';
import '../../models/character_studio_draft.dart';
import '../../models/prompt_preset.dart';
import '../../models/world_info.dart';
import '../../services/character_studio_draft_service.dart';
import '../../services/lumenflow_archive.dart';
import '../../services/preset_repository.dart';
import '../../services/prompt_service.dart';
import '../../utils/file_save_utils.dart';
import '../../utils/platform_utils.dart';
import '../../utils/preset_tags.dart';
import '../../widgets/settings/settings_page_scaffold.dart';
import 'studio_character_tab.dart';
import 'studio_growth_tab.dart';
import 'studio_meta_tab.dart';
import 'studio_preview_tab.dart';
import 'studio_world_info_tab.dart';

enum _StudioTab { character, worldInfo, growth, meta, preview }

class _StudioNavItem {
  const _StudioNavItem({
    required this.tab,
    required this.icon,
    required this.badgeColor,
    required this.label,
  });

  final _StudioTab tab;
  final IconData icon;
  final Color badgeColor;
  final String label;
}

/// 原生液态玻璃角色卡工作室：集成了角色卡、世界书、成长系统、元数据/立绘、草稿、直存预设库与 `.lumenflow` 导出。
class CharacterStudioScreen extends StatefulWidget {
  const CharacterStudioScreen({
    super.key,
    this.preset,
    this.initialDraft,
    this.embedded = false,
  });

  final PromptPreset? preset;
  final CharacterStudioDraft? initialDraft;
  final bool embedded;

  @override
  State<CharacterStudioScreen> createState() => _CharacterStudioScreenState();
}

class _CharacterStudioScreenState extends State<CharacterStudioScreen> {
  final PromptService _promptService = PromptService();
  final PresetRepository _repository = PresetRepository.instance;
  final CharacterStudioDraftService _draftService =
      CharacterStudioDraftService.instance;

  _StudioTab _activeTab = _StudioTab.character;
  bool _isLoading = true;
  bool _isSaving = false;

  late String _draftId =
      widget.initialDraft?.id ??
      (widget.preset != null
          ? 'preset_${widget.preset!.id}'
          : 'draft_${DateTime.now().microsecondsSinceEpoch}');
  String? _existingPresetId;

  bool _rawMode = false;
  String _rawContent = '';
  CharacterStudioFields _fields = const CharacterStudioFields();

  late final TextEditingController _nameCtrl = TextEditingController();
  late final TextEditingController _descCtrl = TextEditingController();
  late final TextEditingController _authorCtrl = TextEditingController();
  late final TextEditingController _versionCtrl = TextEditingController(
    text: 'v1.0',
  );
  late final TextEditingController _tagsCtrl = TextEditingController();
  String _selectedIcon = 'person.fill';
  String? _language = 'zh';

  bool _worldInfoEnabled = false;
  WorldInfo _worldInfo = const WorldInfo(
    name: '',
    description: '',
    background: '',
    scanDepth: 4,
    budgetTokens: 1000,
    entries: [],
  );

  bool _growthEnabled = false;
  late CharacterGrowthConfig _growthConfig = const CharacterGrowthConfig(
    stages: [
      GrowthStage(
        id: 'stage_1',
        name: 'First Meeting',
        summary: '',
        isInitial: true,
      ),
    ],
  );

  Uint8List? _avatarBytes;
  bool _clearAvatar = false;
  Uint8List? _illustrationBytes;
  bool _clearIllustration = false;

  final Map<String, Uint8List> _stageAvatarBytes = {};
  final Set<String> _clearedStageAvatars = {};
  final Map<String, Uint8List> _stageIllustrationBytes = {};
  final Set<String> _clearedStageIllustrations = {};

  Timer? _autoSaveTimer;

  @override
  void initState() {
    super.initState();
    _initStateData();
  }

  bool _localizedDefaultsApplied = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_localizedDefaultsApplied &&
        widget.preset == null &&
        widget.initialDraft == null) {
      _localizedDefaultsApplied = true;
      final l10n = AppLocalizations.of(context)!;
      _growthConfig = CharacterGrowthConfig(
        stages: [
          GrowthStage(
            id: 'stage_1',
            name: l10n.studioGrowthDefaultStageName,
            summary: l10n.studioGrowthDefaultStageSummary,
            isInitial: true,
          ),
        ],
      );
    }
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _authorCtrl.dispose();
    _versionCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _initStateData() async {
    if (widget.initialDraft != null) {
      _applyDraft(widget.initialDraft!);
    } else if (widget.preset != null) {
      await _loadFromPreset(widget.preset!);
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _applyDraft(CharacterStudioDraft draft) {
    _draftId = draft.id;
    _existingPresetId = draft.existingPresetId;
    _rawMode = draft.rawMode;
    _rawContent = draft.rawContent;
    _fields = draft.fields;
    _nameCtrl.text = draft.name;
    _descCtrl.text = draft.description;
    _authorCtrl.text = draft.author;
    _versionCtrl.text = draft.version;
    _tagsCtrl.text = draft.tags.join(', ');
    _selectedIcon = draft.icon;
    _language = draft.language;

    _worldInfoEnabled = draft.worldInfoEnabled;
    _worldInfo =
        draft.worldInfo ??
        const WorldInfo(
          name: '',
          description: '',
          background: '',
          scanDepth: 4,
          budgetTokens: 1000,
          entries: [],
        );

    _growthEnabled = draft.growthEnabled;
    if (draft.growthConfig != null) {
      _growthConfig = draft.growthConfig!;
    } else {
      final l10n = mounted ? AppLocalizations.of(context) : null;
      _growthConfig = CharacterGrowthConfig(
        stages: [
          GrowthStage(
            id: 'stage_1',
            name: l10n?.studioGrowthDefaultStageName ?? 'First Meeting',
            summary: l10n?.studioGrowthDefaultStageSummary ?? '',
            isInitial: true,
          ),
        ],
      );
    }

    _avatarBytes = draft.avatarBytes;
    _clearAvatar = draft.avatarBytes == null;
    _illustrationBytes = draft.illustrationBytes;
    _clearIllustration = draft.illustrationBytes == null;

    _stageAvatarBytes
      ..clear()
      ..addAll(draft.stageAvatarBytes);
    _clearedStageAvatars.clear();
    _stageIllustrationBytes
      ..clear()
      ..addAll(draft.stageIllustrationBytes);
    _clearedStageIllustrations.clear();
  }

  Future<void> _loadFromPreset(PromptPreset preset) async {
    _existingPresetId = preset.id;
    _nameCtrl.text = preset.name;
    _descCtrl.text = preset.description;
    _authorCtrl.text = preset.author;
    _versionCtrl.text = preset.version;
    _tagsCtrl.text = preset.tags.join(', ');
    _selectedIcon = preset.icon;
    _language = preset.language;

    final promptText = preset.systemPrompt;
    final parsed = CharacterStudioFields.tryParseXml(promptText);
    if (parsed != null) {
      _rawMode = false;
      _fields = parsed;
      _rawContent = promptText;
    } else {
      _rawMode = true;
      _rawContent = promptText;
    }

    final wi =
        preset.worldInfo ?? await _promptService.loadWorldInfoForPreset(preset);
    if (wi != null) {
      _worldInfoEnabled = true;
      _worldInfo = wi;
    }

    final growth =
        preset.growthConfig ??
        await _promptService.loadGrowthConfigForPreset(preset);
    if (growth != null) {
      _growthEnabled = true;
      _growthConfig = growth;
    }

    if (preset.avatarPath != null && await File(preset.avatarPath!).exists()) {
      _avatarBytes = await File(preset.avatarPath!).readAsBytes();
    }
    if (preset.illustrationPath != null &&
        await File(preset.illustrationPath!).exists()) {
      _illustrationBytes = await File(preset.illustrationPath!).readAsBytes();
    }

    for (final entry in preset.stageAvatarPaths.entries) {
      final f = File(entry.value);
      if (await f.exists()) {
        _stageAvatarBytes[entry.key] = await f.readAsBytes();
      }
    }
    for (final entry in preset.stageIllustrationPaths.entries) {
      final f = File(entry.value);
      if (await f.exists()) {
        _stageIllustrationBytes[entry.key] = await f.readAsBytes();
      }
    }
  }

  CharacterStudioDraft _buildDraftSnapshot() {
    return CharacterStudioDraft(
      id: _draftId,
      updatedAt: DateTime.now(),
      existingPresetId: _existingPresetId,
      rawMode: _rawMode,
      rawContent: _rawContent,
      fields: _fields,
      name: _nameCtrl.text,
      description: _descCtrl.text,
      author: _authorCtrl.text,
      version: _versionCtrl.text,
      icon: _selectedIcon,
      language: _language,
      tags: parsePresetTags(_tagsCtrl.text),
      worldInfoEnabled: _worldInfoEnabled,
      worldInfo: _worldInfoEnabled ? _worldInfo : null,
      growthEnabled: _growthEnabled,
      growthConfig: _growthEnabled ? _growthConfig : null,
      avatarBytes: _avatarBytes,
      illustrationBytes: _illustrationBytes,
      stageAvatarBytes: Map.of(_stageAvatarBytes),
      stageIllustrationBytes: Map.of(_stageIllustrationBytes),
    );
  }

  void _scheduleAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(milliseconds: 700), () {
      _draftService.saveDraft(_buildDraftSnapshot());
    });
  }

  String get _effectiveContent =>
      _rawMode ? _rawContent : _fields.buildXmlString();

  bool get _isXmlContent =>
      _effectiveContent.trimLeft().startsWith('<system_instruction');

  Future<void> _saveToLibrary() async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final content = _effectiveContent.trim();
    if (content.isEmpty) {
      await _showAlert(
        l10n.studioEmptyContentTitle,
        l10n.studioEmptyContentMessage,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final resolvedName = _nameCtrl.text.trim().isNotEmpty
          ? _nameCtrl.text.trim()
          : (_fields.roleName.trim().isNotEmpty
                ? _fields.roleName.trim()
                : l10n.studioUnnamedCharacter);
      final saved = await _repository.saveStudioCharacterCard(
        existingPresetId: _existingPresetId,
        content: content,
        isXml: _isXmlContent,
        name: resolvedName,
        description: _descCtrl.text.trim(),
        author: _authorCtrl.text.trim(),
        version: _versionCtrl.text.trim().isEmpty
            ? 'v1.0'
            : _versionCtrl.text.trim(),
        icon: _selectedIcon,
        language: _language,
        tags: parsePresetTags(_tagsCtrl.text),
        worldInfo: _worldInfoEnabled ? _worldInfo : null,
        growthConfig: _growthEnabled ? _growthConfig : null,
        avatarBytes: _avatarBytes,
        clearAvatar: _clearAvatar,
        illustrationBytes: _illustrationBytes,
        clearIllustration: _clearIllustration,
        stageAvatarBytes: _stageAvatarBytes,
        clearedStageAvatars: _clearedStageAvatars,
        stageIllustrationBytes: _stageIllustrationBytes,
        clearedStageIllustrations: _clearedStageIllustrations,
      );
      await _draftService.deleteDraft(_draftId);
      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    } catch (e) {
      if (mounted) {
        await _showAlert(l10n.saveFailed, e.toString());
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _exportArchive() async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final content = _effectiveContent.trim();
    if (!_isXmlContent || content.isEmpty) {
      await _showAlert(
        l10n.studioExportInvalidTitle,
        l10n.studioExportInvalidMessage,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final resolvedName = _nameCtrl.text.trim().isNotEmpty
          ? _nameCtrl.text.trim()
          : (_fields.roleName.trim().isNotEmpty
                ? _fields.roleName.trim()
                : 'character');
      final meta = <String, dynamic>{
        '_format': 'lumenflow_character_meta',
        '_version': 1,
        'name': resolvedName,
        'description': _descCtrl.text.trim(),
        'author': _authorCtrl.text.trim(),
        'version': _versionCtrl.text.trim().isEmpty
            ? 'v1.0'
            : _versionCtrl.text.trim(),
        'language': ?_language,
        'tags': parsePresetTags(_tagsCtrl.text),
        'icon': _selectedIcon,
      };

      final stageAvatars = <LumenflowArchiveFile>[
        for (final e in _stageAvatarBytes.entries)
          LumenflowArchiveFile(
            path: 'character/stages/${e.key}/avatar.png',
            role: 'stage_avatar',
            bytes: e.value,
          ),
      ];
      final stageIlls = <LumenflowArchiveFile>[
        for (final e in _stageIllustrationBytes.entries)
          LumenflowArchiveFile(
            path: 'character/stages/${e.key}/illustration.png',
            role: 'stage_illustration',
            bytes: e.value,
          ),
      ];

      final bytes = await _promptService.buildCharacterArchiveBytes(
        name: resolvedName,
        xml: content,
        meta: meta,
        worldInfo: _worldInfoEnabled ? _worldInfo : null,
        growthConfig: _growthEnabled ? _growthConfig : null,
        avatarBytes: _avatarBytes,
        illustrationBytes: _illustrationBytes,
        stageAvatarFiles: stageAvatars,
        stageIllustrationFiles: stageIlls,
        language: _language,
      );

      final safeName = resolvedName
          .replaceAll(RegExp(r'[^\w一-鿿-]'), '')
          .replaceAll(RegExp(r'\s+'), '_');
      final result = await saveExportBytes(
        fileName: '${safeName.isEmpty ? 'character' : safeName}.lumenflow',
        bytes: bytes,
      );
      if (result.isCancelled || !mounted) return;
      await _showAlert(l10n.presetExportSuccess, result.filePath);
    } catch (e) {
      if (mounted) {
        await _showAlert(l10n.studioExportFailedTitle, e.toString());
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _openDraftsSheet() async {
    final l10n = AppLocalizations.of(context)!;
    final drafts = await _draftService.listDrafts();
    if (!mounted) return;
    await showSwiftSheet<void>(
      context: context,
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.studioDraftsTitle(drafts.length),
                      style: SwiftTypography.headline(sheetCtx),
                    ),
                    SwiftButton(
                      compact: true,
                      label: l10n.studioNewBlankCard,
                      icon: CupertinoIcons.plus,
                      style: SwiftButtonStyle.tinted,
                      radius: SwiftRadius.pill,
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        setState(() {
                          _applyDraft(
                            CharacterStudioDraft(
                              id: 'draft_${DateTime.now().microsecondsSinceEpoch}',
                              updatedAt: DateTime.now(),
                            ),
                          );
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (drafts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      l10n.studioNoDrafts,
                      textAlign: TextAlign.center,
                      style: SwiftTypography.footnote(
                        sheetCtx,
                        color: SwiftColors.labelSecondary(sheetCtx),
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: drafts.length,
                      separatorBuilder: (_, _) => Container(
                        height: 0.5,
                        color: SwiftColors.hairline(sheetCtx),
                      ),
                      itemBuilder: (_, i) {
                        final d = drafts[i];
                        final isCurrent = d.id == _draftId;
                        final time =
                            '${d.updatedAt.hour.toString().padLeft(2, '0')}:${d.updatedAt.minute.toString().padLeft(2, '0')}';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: SwiftPressable(
                                  onPressed: () {
                                    Navigator.pop(sheetCtx);
                                    setState(() => _applyDraft(d));
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        d.displayTitle +
                                            (isCurrent
                                                ? l10n.studioCurrentDraftSuffix
                                                : ''),
                                        style: SwiftTypography.subheadline(
                                          sheetCtx,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        l10n.studioDraftUpdatedAt(
                                          d.updatedAt.month,
                                          d.updatedAt.day,
                                          time,
                                        ),
                                        style: SwiftTypography.caption(
                                          sheetCtx,
                                          color: SwiftColors.labelSecondary(
                                            sheetCtx,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SwiftButton(
                                compact: true,
                                icon: CupertinoIcons.trash,
                                iconSize: 15,
                                tintColor: SwiftColors.red(sheetCtx),
                                onPressed: () async {
                                  await _draftService.deleteDraft(d.id);
                                  if (sheetCtx.mounted) {
                                    Navigator.pop(sheetCtx);
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAlert(String title, String message) {
    final l10n = AppLocalizations.of(context)!;
    return showSwiftAlertDialog<void>(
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

  List<_StudioNavItem> _navItems(AppLocalizations l10n) => [
    _StudioNavItem(
      tab: _StudioTab.character,
      icon: CupertinoIcons.person_crop_rectangle,
      badgeColor: const Color(0xFF007AFF),
      label: l10n.studioTabCharacter,
    ),
    _StudioNavItem(
      tab: _StudioTab.worldInfo,
      icon: CupertinoIcons.book,
      badgeColor: const Color(0xFF34C759),
      label: l10n.studioTabWorldInfo,
    ),
    _StudioNavItem(
      tab: _StudioTab.growth,
      icon: CupertinoIcons.sparkles,
      badgeColor: const Color(0xFFFF9500),
      label: l10n.studioTabGrowth,
    ),
    _StudioNavItem(
      tab: _StudioTab.meta,
      icon: CupertinoIcons.photo,
      badgeColor: const Color(0xFF5856D6),
      label: l10n.studioTabMeta,
    ),
    _StudioNavItem(
      tab: _StudioTab.preview,
      icon: CupertinoIcons.checkmark_seal,
      badgeColor: const Color(0xFF5AC8FA),
      label: l10n.studioTabPreview,
    ),
  ];

  Future<void> _handleRawModeChanged(bool raw) async {
    if (raw == _rawMode) return;
    if (raw) {
      setState(() {
        _rawContent = _fields.buildXmlString();
        _rawMode = true;
      });
      _scheduleAutoSave();
      return;
    }

    final parsed = CharacterStudioFields.tryParseXml(_rawContent);
    if (parsed != null) {
      setState(() {
        _fields = parsed;
        _rawMode = false;
      });
      _scheduleAutoSave();
      return;
    }

    if (_rawContent.trim().isNotEmpty) {
      final l10n = AppLocalizations.of(context)!;
      final confirmed = await showSwiftAlertDialog<bool>(
        context: context,
        title: l10n.studioRawToStructuredConfirmTitle,
        message: l10n.studioRawToStructuredConfirmMessage,
        actions: [
          SwiftDialogAction(
            label: l10n.cancel,
            onPressed: () => Navigator.pop(context, false),
          ),
          SwiftDialogAction(
            label: l10n.studioRawToStructuredConfirmAction,
            isDestructive: true,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _rawMode = false);
    _scheduleAutoSave();
  }

  Widget _buildTabStack() {
    return IndexedStack(
      index: _activeTab.index,
      children: [
        StudioCharacterTab(
          fields: _fields,
          rawMode: _rawMode,
          rawContent: _rawContent,
          onFieldsChanged: (f) {
            setState(() {
              _fields = f;
              if (_nameCtrl.text.trim().isEmpty &&
                  f.roleName.trim().isNotEmpty) {
                _nameCtrl.text = f.roleName.trim();
              }
            });
            _scheduleAutoSave();
          },
          onRawModeChanged: _handleRawModeChanged,
          onRawContentChanged: (val) {
            setState(() => _rawContent = val);
            _scheduleAutoSave();
          },
        ),
        StudioWorldInfoTab(
          enabled: _worldInfoEnabled,
          worldInfo: _worldInfo,
          availableStages: _growthEnabled ? _growthConfig.stages : const [],
          onEnabledChanged: (v) {
            setState(() => _worldInfoEnabled = v);
            _scheduleAutoSave();
          },
          onWorldInfoChanged: (wi) {
            setState(() => _worldInfo = wi);
            _scheduleAutoSave();
          },
        ),
        StudioGrowthTab(
          enabled: _growthEnabled,
          config: _growthConfig,
          stageAvatarBytes: _stageAvatarBytes,
          stageIllustrationBytes: _stageIllustrationBytes,
          onEnabledChanged: (v) {
            setState(() => _growthEnabled = v);
            _scheduleAutoSave();
          },
          onConfigChanged: (cfg) {
            setState(() => _growthConfig = cfg);
            _scheduleAutoSave();
          },
          onStageAvatarChanged: (stageId, bytes) {
            setState(() {
              if (bytes == null) {
                _stageAvatarBytes.remove(stageId);
                _clearedStageAvatars.add(stageId);
              } else {
                _stageAvatarBytes[stageId] = bytes;
                _clearedStageAvatars.remove(stageId);
              }
            });
            _scheduleAutoSave();
          },
          onStageIllustrationChanged: (stageId, bytes) {
            setState(() {
              if (bytes == null) {
                _stageIllustrationBytes.remove(stageId);
                _clearedStageIllustrations.add(stageId);
              } else {
                _stageIllustrationBytes[stageId] = bytes;
                _clearedStageIllustrations.remove(stageId);
              }
            });
            _scheduleAutoSave();
          },
        ),
        StudioMetaTab(
          nameController: _nameCtrl,
          descriptionController: _descCtrl,
          authorController: _authorCtrl,
          versionController: _versionCtrl,
          tagsController: _tagsCtrl,
          selectedIcon: _selectedIcon,
          language: _language,
          avatarBytes: _avatarBytes,
          illustrationBytes: _illustrationBytes,
          onIconChanged: (icon) {
            setState(() => _selectedIcon = icon);
            _scheduleAutoSave();
          },
          onLanguageChanged: (lang) {
            setState(() => _language = lang);
            _scheduleAutoSave();
          },
          onAvatarChanged: (bytes) {
            setState(() {
              _avatarBytes = bytes;
              _clearAvatar = bytes == null;
            });
            _scheduleAutoSave();
          },
          onIllustrationChanged: (bytes) {
            setState(() {
              _illustrationBytes = bytes;
              _clearIllustration = bytes == null;
            });
            _scheduleAutoSave();
          },
        ),
        StudioPreviewTab(
          name: _nameCtrl.text.trim().isNotEmpty
              ? _nameCtrl.text
              : _fields.roleName,
          description: _descCtrl.text,
          author: _authorCtrl.text,
          version: _versionCtrl.text,
          language: _language,
          tags: parsePresetTags(_tagsCtrl.text),
          effectiveContent: _effectiveContent,
          isXml: _isXmlContent,
          worldInfo: _worldInfoEnabled ? _worldInfo : null,
          growthConfig: _growthEnabled ? _growthConfig : null,
          avatarBytes: _avatarBytes,
          illustrationBytes: _illustrationBytes,
          isSaving: _isSaving,
          isEditingExisting: _existingPresetId != null,
          onSaveToLibrary: _saveToLibrary,
          onExportArchive: _exportArchive,
        ),
      ],
    );
  }

  Widget _buildWideLayout(
    BuildContext context,
    AppLocalizations l10n,
    String title,
  ) {
    final items = _navItems(l10n);
    final isDark = SwiftColors.isDark(context);
    final inModal = ModalRoute.of(context) is PopupRoute;
    final activeItem = items.firstWhere((item) => item.tab == _activeTab);

    final sidebarInner = SafeArea(
      right: false,
      top: !widget.embedded,
      bottom: !widget.embedded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              widget.embedded ? 16 : 12,
              widget.embedded ? 16 : 12,
              14,
              10,
            ),
            child: Row(
              children: [
                if (!widget.embedded) ...[
                  SwiftButton(
                    icon: CupertinoIcons.back,
                    iconSize: 18,
                    compact: true,
                    tintColor: SwiftColors.accent(context),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SwiftTypography.title2(context).copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final selected = item.tab == _activeTab;
                final selectedBg = isDark
                    ? SwiftColors.accent(context).withValues(alpha: 0.24)
                    : SwiftColors.accent(context).withValues(alpha: 0.14);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: SwiftPressable(
                    onPressed: () {
                      if (_activeTab != item.tab) {
                        setState(() => _activeTab = item.tab);
                      }
                    },
                    radius: 11,
                    pressedScale: 0.98,
                    backgroundColor:
                        selected ? selectedBg : CupertinoColors.transparent,
                    hoverColor:
                        selected ? selectedBg : SwiftColors.hoverFill(context),
                    borderSide: selected
                        ? BorderSide(
                            color: SwiftColors.accent(context).withValues(
                              alpha: isDark ? 0.36 : 0.22,
                            ),
                            width: 0.5,
                          )
                        : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: SwiftShape.decoration(
                            radius: 7.5,
                            color: item.badgeColor,
                            shadows: [
                              BoxShadow(
                                color: item.badgeColor.withValues(alpha: 0.28),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            item.icon,
                            size: 14,
                            color: CupertinoColors.white,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwiftTypography.subheadline(
                              context,
                              color: selected
                                  ? SwiftColors.accent(context)
                                  : SwiftColors.label(context),
                              weight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: SwiftColors.hairline(context),
                  width: 0.5,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwiftButton(
                  compact: true,
                  label: l10n.studioDraftsButton,
                  icon: CupertinoIcons.doc_text,
                  style: SwiftButtonStyle.tinted,
                  radius: SwiftRadius.pill,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  onPressed: _openDraftsSheet,
                ),
                const SizedBox(height: 8),
                SwiftButton(
                  compact: true,
                  label: _isSaving ? null : l10n.save,
                  style: SwiftButtonStyle.filled,
                  radius: SwiftRadius.pill,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  onPressed: _isSaving ? null : _saveToLibrary,
                  child: _isSaving
                      ? const SwiftLoadingIndicator(
                          size: 16,
                          strokeWidth: 2,
                          color: CupertinoColors.white,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final body = Row(
      children: [
        if (widget.embedded)
          SizedBox(
            width: 232,
            child: ColoredBox(
              color: isDark
                  ? const Color(0xFF14151B).withValues(alpha: 0.28)
                  : const Color(0xFFFFFFFF).withValues(alpha: 0.22),
              child: sidebarInner,
            ),
          )
        else
          Container(
            width: 228,
            color: SwiftColors.sidebarOpaque(context),
            child: sidebarInner,
          ),
        Container(
          width: 0.5,
          color: SwiftColors.hairline(context),
        ),
        Expanded(
          child: SwiftGlassScope(
            enabled: false,
            child: ColoredBox(
              color: SwiftColors.groupedCanvas(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 52,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      0,
                      inModal ? 54 : 16,
                      0,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: SwiftColors.hairline(context),
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        activeItem.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SwiftTypography.headline(context).copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: SwiftLoadingIndicator())
                        : _buildTabStack(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return body;
    }

    return CupertinoPageScaffold(
      backgroundColor: SwiftColors.groupedCanvas(context),
      child: body,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _existingPresetId != null
        ? l10n.studioTitleEdit
        : l10n.studioTitleNew;

    if (useWideLayout(MediaQuery.sizeOf(context)) || widget.embedded) {
      return _buildWideLayout(context, l10n, title);
    }

    return SettingsPageScaffold(
      title: title,
      embedded: false,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwiftButton(
            compact: true,
            icon: CupertinoIcons.doc_text,
            semanticLabel: l10n.studioDraftsButton,
            style: SwiftButtonStyle.tinted,
            radius: SwiftRadius.pill,
            padding: const EdgeInsets.all(7),
            onPressed: _openDraftsSheet,
          ),
          const SizedBox(width: 6),
          SwiftButton(
            compact: true,
            label: _isSaving ? null : l10n.save,
            style: SwiftButtonStyle.filled,
            radius: SwiftRadius.pill,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            onPressed: _isSaving ? null : _saveToLibrary,
            child: _isSaving
                ? const SwiftLoadingIndicator(
                    size: 16,
                    strokeWidth: 2,
                    color: CupertinoColors.white,
                  )
                : null,
          ),
        ],
      ),
      child: _isLoading
          ? const Center(child: SwiftLoadingIndicator())
          : SwiftGlassScope(
              enabled: false,
              child: ColoredBox(
                color: SwiftColors.groupedCanvas(context),
                child: Builder(
                  builder: (innerCtx) => Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          12,
                          MediaQuery.paddingOf(innerCtx).top + 8,
                          12,
                          6,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: SwiftSegmentedControl<_StudioTab>(
                              items: [
                                for (final item in _navItems(l10n))
                                  SwiftSegmentItem(
                                    value: item.tab,
                                    label: item.label,
                                  ),
                              ],
                              selected: _activeTab,
                              onChanged: (tab) =>
                                  setState(() => _activeTab = tab),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: MediaQuery.removePadding(
                          context: innerCtx,
                          removeTop: true,
                          child: _buildTabStack(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
