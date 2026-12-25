import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:path/path.dart' as path;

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
import '../../utils/import_file_picker.dart';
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

/// 原生液态玻璃角色卡工作室：集成了角色卡、世界书、成长系统、元数据/立绘、草稿、直存预设库与 .lumenflow 导出。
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
  final Set<_StudioTab> _mountedTabs = {_StudioTab.character};
  bool _isLoading = true;
  bool _isSaving = false;

  late String _draftId =
      widget.initialDraft?.id ??
      (widget.preset != null
          ? 'preset_${widget.preset!.id}'
          : 'draft_${DateTime.now().microsecondsSinceEpoch}');
  String _draftCustomTitle = '';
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

  bool _suppressMetaListeners = false;
  bool _nameManuallyEdited = false;
  bool _savedAndClosed = false;
  bool _hasUnlocalizedDefaultStage = true;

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
    _nameCtrl.addListener(_onNameChanged);
    _descCtrl.addListener(_onMetaChanged);
    _authorCtrl.addListener(_onMetaChanged);
    _versionCtrl.addListener(_onMetaChanged);
    _tagsCtrl.addListener(_onMetaChanged);
    _initStateData();
  }

  void _onNameChanged() {
    if (_suppressMetaListeners) return;
    _nameManuallyEdited = _nameCtrl.text.trim().isNotEmpty;
    _scheduleAutoSave();
  }

  void _onMetaChanged() {
    if (_suppressMetaListeners) return;
    _scheduleAutoSave();
  }

  void _applyLocalizedDefaultStageIfNeeded(AppLocalizations l10n) {
    if (!_hasUnlocalizedDefaultStage) return;
    _hasUnlocalizedDefaultStage = false;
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = AppLocalizations.of(context);
    if (l10n != null && _hasUnlocalizedDefaultStage && !_growthEnabled) {
      _applyLocalizedDefaultStageIfNeeded(l10n);
    }
  }

  @override
  void dispose() {
    if (_autoSaveTimer?.isActive == true && !_savedAndClosed) {
      _autoSaveTimer?.cancel();
      final snapshot = _buildDraftSnapshot();
      unawaited(_draftService.saveDraft(snapshot).catchError((_) {}));
    } else {
      _autoSaveTimer?.cancel();
    }
    _nameCtrl.removeListener(_onNameChanged);
    _descCtrl.removeListener(_onMetaChanged);
    _authorCtrl.removeListener(_onMetaChanged);
    _versionCtrl.removeListener(_onMetaChanged);
    _tagsCtrl.removeListener(_onMetaChanged);
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _authorCtrl.dispose();
    _versionCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _initStateData() async {
    try {
      if (widget.initialDraft != null) {
        _applyDraft(widget.initialDraft!);
      } else if (widget.preset != null) {
        await _loadFromPreset(widget.preset!);
      }
    } catch (_) {
      // Fall back to editable state instead of trapping on loading spinner.
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _applyDraft(CharacterStudioDraft draft, {AppLocalizations? l10n}) {
    _autoSaveTimer?.cancel();
    _draftId = draft.id;
    _draftCustomTitle = draft.customTitle;
    _existingPresetId = draft.existingPresetId;
    _rawMode = draft.rawMode;
    _rawContent = draft.rawContent;
    _fields = draft.fields;
    _suppressMetaListeners = true;
    _nameCtrl.text = draft.name;
    _descCtrl.text = draft.description;
    _authorCtrl.text = draft.author;
    _versionCtrl.text = draft.version;
    _tagsCtrl.text = draft.tags.join(', ');
    _suppressMetaListeners = false;
    _nameManuallyEdited =
        draft.name.trim().isNotEmpty &&
        draft.name.trim() != draft.fields.roleName.trim();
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
      _hasUnlocalizedDefaultStage = false;
    } else {
      _hasUnlocalizedDefaultStage = l10n == null;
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
    _clearedStageAvatars
      ..clear()
      ..addAll(draft.clearedStageAvatars);
    _stageIllustrationBytes
      ..clear()
      ..addAll(draft.stageIllustrationBytes);
    _clearedStageIllustrations
      ..clear()
      ..addAll(draft.clearedStageIllustrations);
  }

  Future<void> _loadFromPreset(PromptPreset preset) async {
    _existingPresetId = preset.id;
    _suppressMetaListeners = true;
    _nameCtrl.text = preset.name;
    _descCtrl.text = preset.description;
    _authorCtrl.text = preset.author;
    _versionCtrl.text = preset.version;
    _tagsCtrl.text = preset.tags.join(', ');
    _suppressMetaListeners = false;
    _nameManuallyEdited = preset.name.trim().isNotEmpty;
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
      _hasUnlocalizedDefaultStage = false;
    }

    Future<Uint8List?> safeRead(String? p) async {
      if (p == null || p.isEmpty) return null;
      try {
        final f = File(p);
        if (await f.exists()) return await f.readAsBytes();
      } catch (_) {}
      return null;
    }

    _avatarBytes = await safeRead(preset.avatarPath);
    _illustrationBytes = await safeRead(preset.illustrationPath);

    for (final entry in preset.stageAvatarPaths.entries) {
      final bytes = await safeRead(entry.value);
      if (bytes != null) _stageAvatarBytes[entry.key] = bytes;
    }
    for (final entry in preset.stageIllustrationPaths.entries) {
      final bytes = await safeRead(entry.value);
      if (bytes != null) _stageIllustrationBytes[entry.key] = bytes;
    }
  }

  CharacterStudioDraft _buildDraftSnapshot() {
    return CharacterStudioDraft(
      id: _draftId,
      updatedAt: DateTime.now(),
      customTitle: _draftCustomTitle,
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
      clearedStageAvatars: Set.of(_clearedStageAvatars),
      clearedStageIllustrations: Set.of(_clearedStageIllustrations),
    );
  }

  void _scheduleAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted || _savedAndClosed) return;
      unawaited(
        _draftService.saveDraft(_buildDraftSnapshot()).catchError((_) {}),
      );
    });
  }

  Future<void> _flushAutoSave() async {
    if (_autoSaveTimer?.isActive == true && !_savedAndClosed) {
      _autoSaveTimer?.cancel();
      try {
        await _draftService.saveDraft(_buildDraftSnapshot());
      } catch (_) {}
    }
  }

  String get _effectiveContent =>
      _rawMode ? _rawContent : _fields.buildXmlString();

  bool get _isXmlContent =>
      CharacterStudioFields.isValidSystemInstructionXml(_effectiveContent);

  WorldInfo? get _effectiveWorldInfo {
    if (!_worldInfoEnabled) return null;
    if (_worldInfo.background.trim().isEmpty && _worldInfo.entries.isEmpty) {
      return null;
    }
    return _worldInfo;
  }

  Future<void> _saveToLibrary() async {
    if (_isLoading || _isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final content = _effectiveContent.trim();
    if ((!_rawMode && _fields.isEmpty) || content.isEmpty) {
      await _showAlert(
        l10n.studioEmptyContentTitle,
        l10n.studioEmptyContentMessage,
      );
      return;
    }

    // 预校验世界书与成长配置
    final wi = _effectiveWorldInfo;
    if (wi != null) {
      try {
        WorldInfo.fromJson(wi.toJson());
      } catch (e) {
        await _showAlert(
          l10n.saveFailed,
          l10n.studioValidationFailed(e.toString()),
        );
        return;
      }
    }
    if (_growthEnabled) {
      try {
        CharacterGrowthConfig.fromJson(_growthConfig.toJson());
      } catch (e) {
        await _showAlert(
          l10n.saveFailed,
          l10n.studioValidationFailed(e.toString()),
        );
        return;
      }
    }

    _autoSaveTimer?.cancel();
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
        worldInfo: wi,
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
      _savedAndClosed = true;
      await _draftService.deleteDraft(_draftId).catchError((_) {});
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
    if ((!_rawMode && _fields.isEmpty) || !_isXmlContent || content.isEmpty) {
      await _showAlert(
        l10n.studioExportInvalidTitle,
        l10n.studioExportInvalidMessage,
      );
      return;
    }

    if (utf8.encode(content).length > PromptService.maxPresetFileBytes) {
      await _showAlert(
        l10n.studioExportFailedTitle,
        l10n.presetImportErrorTooLarge,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final wi = _effectiveWorldInfo;
      final validatedWi = wi == null ? null : WorldInfo.fromJson(wi.toJson());

      CharacterGrowthConfig? normalizedGrowth;
      final stageAvatars = <LumenflowArchiveFile>[];
      final stageIlls = <LumenflowArchiveFile>[];

      if (_growthEnabled) {
        final validatedGrowth = CharacterGrowthConfig.fromJson(
          _growthConfig.toJson(),
        );
        final updatedStages = <GrowthStage>[];
        for (final stage in validatedGrowth.stages) {
          final av = _stageAvatarBytes[stage.id];
          final ill = _stageIllustrationBytes[stage.id];
          if (av != null) {
            stageAvatars.add(
              LumenflowArchiveFile(
                path: 'character/stages/${stage.id}/avatar.png',
                role: 'stage_avatar',
                bytes: av,
              ),
            );
          }
          if (ill != null) {
            stageIlls.add(
              LumenflowArchiveFile(
                path: 'character/stages/${stage.id}/illustration.png',
                role: 'stage_illustration',
                bytes: ill,
              ),
            );
          }
          updatedStages.add(
            stage.copyWith(
              avatarFile: av != null ? 'stages/${stage.id}/avatar.png' : null,
              clearAvatarFile: av == null,
              illustrationFile: ill != null
                  ? 'stages/${stage.id}/illustration.png'
                  : null,
              clearIllustrationFile: ill == null,
            ),
          );
        }
        normalizedGrowth = validatedGrowth.copyWith(stages: updatedStages);
      }

      final resolvedName = _nameCtrl.text.trim().isNotEmpty
          ? _nameCtrl.text.trim()
          : (_fields.roleName.trim().isNotEmpty
                ? _fields.roleName.trim()
                : l10n.studioUnnamedCharacter);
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

      final bytes = await _promptService.buildCharacterArchiveBytes(
        name: resolvedName,
        xml: content,
        meta: meta,
        worldInfo: validatedWi,
        growthConfig: normalizedGrowth,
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

  Future<void> _downloadXml() async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final content = _effectiveContent.trim();
    if ((!_rawMode && _fields.isEmpty) || !_isXmlContent || content.isEmpty) {
      await _showAlert(
        l10n.studioExportInvalidTitle,
        l10n.studioExportInvalidMessage,
      );
      return;
    }
    try {
      final resolvedName = _nameCtrl.text.trim().isNotEmpty
          ? _nameCtrl.text.trim()
          : (_fields.roleName.trim().isNotEmpty
                ? _fields.roleName.trim()
                : 'character');
      final safeName = resolvedName
          .replaceAll(RegExp(r'[^\w一-鿿-]'), '')
          .replaceAll(RegExp(r'\s+'), '_');
      final result = await saveExportBytes(
        fileName: '${safeName.isEmpty ? 'character' : safeName}.xml',
        bytes: utf8.encode(content),
      );
      if (result.isCancelled || !mounted) return;
      await _showAlert(l10n.presetExportSuccess, result.filePath);
    } catch (e) {
      if (mounted) {
        await _showAlert(l10n.studioExportFailedTitle, e.toString());
      }
    }
  }

  Future<void> _importFileIntoStudio() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final result = await pickImportFile(
        allowedExtensions: const ['xml', 'lumenflow', 'txt'],
      );
      if (result == null || result.path == null) return;
      final filePath = result.path!;
      final lower = filePath.toLowerCase();
      final baseName = path.basenameWithoutExtension(filePath);

      if (lower.endsWith('.lumenflow')) {
        final bytes = await File(filePath).readAsBytes();
        final payload = await _promptService.loadCharacterArchiveForStudio(
          bytes,
          fallbackName: baseName,
        );
        if (!mounted) return;
        final parsed = CharacterStudioFields.tryParseXml(payload.xml);
        final draft = CharacterStudioDraft(
          id: _draftId,
          updatedAt: DateTime.now(),
          customTitle: _draftCustomTitle,
          existingPresetId: _existingPresetId,
          rawMode: parsed == null,
          rawContent: payload.xml,
          fields: parsed ?? const CharacterStudioFields(),
          name: payload.name,
          description: payload.description,
          author: payload.author,
          version: payload.version,
          icon: payload.icon,
          language: payload.language,
          tags: payload.tags,
          worldInfoEnabled: payload.worldInfo != null,
          worldInfo: payload.worldInfo,
          growthEnabled: payload.growthConfig != null,
          growthConfig: payload.growthConfig,
          avatarBytes: payload.avatarBytes,
          illustrationBytes: payload.illustrationBytes,
          stageAvatarBytes: payload.stageAvatarBytes,
          stageIllustrationBytes: payload.stageIllustrationBytes,
        );
        setState(() => _applyDraft(draft, l10n: l10n));
        _scheduleAutoSave();
      } else {
        final text = await File(filePath).readAsString();
        if (!mounted) return;
        final parsed = CharacterStudioFields.tryParseXml(text);
        setState(() {
          _rawContent = text;
          if (parsed != null) {
            _rawMode = false;
            _fields = parsed;
            if (_nameCtrl.text.trim().isEmpty &&
                parsed.roleName.trim().isNotEmpty) {
              _suppressMetaListeners = true;
              _nameCtrl.text = parsed.roleName.trim();
              _suppressMetaListeners = false;
            }
          } else {
            _rawMode = true;
            if (_nameCtrl.text.trim().isEmpty && baseName.isNotEmpty) {
              _suppressMetaListeners = true;
              _nameCtrl.text = baseName;
              _suppressMetaListeners = false;
            }
          }
        });
        _scheduleAutoSave();
      }
    } catch (e) {
      if (mounted) {
        await _showAlert(l10n.error, e.toString());
      }
    }
  }

  Future<void> _confirmClearForm() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.studioClearForm,
      message: l10n.studioClearFormConfirm,
      actions: [
        SwiftDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        SwiftDialogAction(
          label: l10n.studioClearForm,
          isDestructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _applyDraft(
        CharacterStudioDraft(
          id: _draftId,
          updatedAt: DateTime.now(),
          existingPresetId: _existingPresetId,
        ),
        l10n: l10n,
      );
    });
    _scheduleAutoSave();
  }

  void _remapWorldInfoStage(String oldId, String newId) {
    var changed = false;
    final updated = [
      for (final e in _worldInfo.entries)
        if (e.unlock != null && e.unlock!.stageIds.contains(oldId))
          () {
            changed = true;
            return _copyWiUnlock(
              e,
              WorldInfoUnlockCondition(
                stageIds: e.unlock!.stageIds
                    .map((s) => s == oldId ? newId : s)
                    .toSet()
                    .toList(),
                minIntimacy: e.unlock!.minIntimacy,
                maxIntimacy: e.unlock!.maxIntimacy,
                metricConditions: e.unlock!.metricConditions,
                hiddenUntilUnlocked: e.unlock!.hiddenUntilUnlocked,
              ),
            );
          }()
        else
          e,
    ];
    if (changed) {
      _worldInfo = _copyWiWithEntries(updated);
    }
  }

  void _pruneWorldInfoStage(String stageId) {
    var changed = false;
    final updated = [
      for (final e in _worldInfo.entries)
        if (e.unlock != null && e.unlock!.stageIds.contains(stageId))
          () {
            changed = true;
            final next = WorldInfoUnlockCondition(
              stageIds: e.unlock!.stageIds.where((s) => s != stageId).toList(),
              minIntimacy: e.unlock!.minIntimacy,
              maxIntimacy: e.unlock!.maxIntimacy,
              metricConditions: e.unlock!.metricConditions,
              hiddenUntilUnlocked: e.unlock!.hiddenUntilUnlocked,
            );
            return _copyWiUnlock(
              e,
              (next.hasConditions || next.hiddenUntilUnlocked) ? next : null,
            );
          }()
        else
          e,
    ];
    if (changed) {
      _worldInfo = _copyWiWithEntries(updated);
    }
  }

  void _remapWorldInfoMetric(String oldId, String newId) {
    var changed = false;
    final updated = [
      for (final e in _worldInfo.entries)
        if (e.unlock != null &&
            e.unlock!.metricConditions.any((c) => c.metric == oldId))
          () {
            changed = true;
            return _copyWiUnlock(
              e,
              WorldInfoUnlockCondition(
                stageIds: e.unlock!.stageIds,
                minIntimacy: e.unlock!.minIntimacy,
                maxIntimacy: e.unlock!.maxIntimacy,
                metricConditions: [
                  for (final c in e.unlock!.metricConditions)
                    c.metric == oldId
                        ? GrowthMetricCondition(
                            metric: newId,
                            operator: c.operator,
                            value: c.value,
                          )
                        : c,
                ],
                hiddenUntilUnlocked: e.unlock!.hiddenUntilUnlocked,
              ),
            );
          }()
        else
          e,
    ];
    if (changed) {
      _worldInfo = _copyWiWithEntries(updated);
    }
  }

  void _pruneWorldInfoMetric(String metricId) {
    var changed = false;
    final updated = [
      for (final e in _worldInfo.entries)
        if (e.unlock != null &&
            e.unlock!.metricConditions.any((c) => c.metric == metricId))
          () {
            changed = true;
            final next = WorldInfoUnlockCondition(
              stageIds: e.unlock!.stageIds,
              minIntimacy: e.unlock!.minIntimacy,
              maxIntimacy: e.unlock!.maxIntimacy,
              metricConditions: e.unlock!.metricConditions
                  .where((c) => c.metric != metricId)
                  .toList(),
              hiddenUntilUnlocked: e.unlock!.hiddenUntilUnlocked,
            );
            return _copyWiUnlock(
              e,
              (next.hasConditions || next.hiddenUntilUnlocked) ? next : null,
            );
          }()
        else
          e,
    ];
    if (changed) {
      _worldInfo = _copyWiWithEntries(updated);
    }
  }

  WorldInfoEntry _copyWiUnlock(
    WorldInfoEntry e,
    WorldInfoUnlockCondition? unlock,
  ) {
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
      enabled: e.enabled,
      position: e.position,
      depth: e.depth,
      group: e.group,
      probability: e.probability,
      recursive: e.recursive,
      sticky: e.sticky,
      cooldown: e.cooldown,
      unlock: unlock,
    );
  }

  WorldInfo _copyWiWithEntries(List<WorldInfoEntry> entries) {
    return WorldInfo(
      name: _worldInfo.name,
      description: _worldInfo.description,
      background: _worldInfo.background,
      scanDepth: _worldInfo.scanDepth,
      budgetTokens: _worldInfo.budgetTokens,
      entries: entries,
      minActivations: _worldInfo.minActivations,
      recursionDepth: _worldInfo.recursionDepth,
    );
  }

  Future<void> _renameDraft(CharacterStudioDraft draft) async {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = TextEditingController(
      text: draft.customTitle.isNotEmpty
          ? draft.customTitle
          : draft.displayTitle,
    );
    String? newName;
    try {
      newName = await showSwiftAlertDialog<String>(
        context: context,
        title: l10n.studioDraftRename,
        content: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: SwiftTextField(
            controller: ctrl,
            placeholder: l10n.studioDraftRenameHint,
            radius: 10,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          ),
        ),
        actions: [
          SwiftDialogAction(
            label: l10n.cancel,
            onPressed: () => Navigator.pop(context),
          ),
          SwiftDialogAction(
            label: l10n.save,
            isDefault: true,
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
          ),
        ],
      );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 300), ctrl.dispose);
    }
    final trimmedName = newName;
    if (trimmedName == null || !mounted) return;
    final updated = draft.copyWith(
      customTitle: trimmedName,
      updatedAt: DateTime.now(),
    );
    await _draftService.saveDraft(updated);
    if (draft.id == _draftId && mounted) {
      setState(() => _draftCustomTitle = trimmedName);
    }
  }

  Future<void> _openDraftsSheet() async {
    final l10n = AppLocalizations.of(context)!;
    await _flushAutoSave();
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
                            l10n: l10n,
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
                                    setState(() => _applyDraft(d, l10n: l10n));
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
                                icon: CupertinoIcons.doc_on_doc,
                                iconSize: 14,
                                semanticLabel: l10n.studioDraftDuplicate,
                                tintColor: SwiftColors.labelSecondary(sheetCtx),
                                onPressed: () async {
                                  final copy = d.copyWith(
                                    id: 'draft_${DateTime.now().microsecondsSinceEpoch}',
                                    updatedAt: DateTime.now(),
                                    customTitle:
                                        '${d.displayTitle}${l10n.studioCopySuffix}',
                                    clearExistingPresetId: true,
                                  );
                                  await _draftService.saveDraft(copy);
                                  if (sheetCtx.mounted) {
                                    Navigator.pop(sheetCtx);
                                  }
                                  if (mounted) {
                                    setState(
                                      () => _applyDraft(copy, l10n: l10n),
                                    );
                                  }
                                },
                              ),
                              SwiftButton(
                                compact: true,
                                icon: CupertinoIcons.pencil,
                                iconSize: 14,
                                semanticLabel: l10n.studioDraftRename,
                                tintColor: SwiftColors.accent(sheetCtx),
                                onPressed: () {
                                  Navigator.pop(sheetCtx);
                                  _renameDraft(d);
                                },
                              ),
                              SwiftButton(
                                compact: true,
                                icon: CupertinoIcons.trash,
                                iconSize: 15,
                                tintColor: SwiftColors.red(sheetCtx),
                                onPressed: () async {
                                  try {
                                    if (d.id == _draftId) {
                                      _autoSaveTimer?.cancel();
                                      setState(() {
                                        _draftId =
                                            'draft_${DateTime.now().microsecondsSinceEpoch}';
                                        _draftCustomTitle = '';
                                      });
                                    }
                                    await _draftService.deleteDraft(d.id);
                                  } catch (_) {}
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
    final effective = _activeTab == _StudioTab.preview ? _effectiveContent : '';
    final isXml = _activeTab == _StudioTab.preview
        ? CharacterStudioFields.isValidSystemInstructionXml(effective)
        : false;

    return IndexedStack(
      index: _activeTab.index,
      children: [
        RepaintBoundary(
          child: StudioCharacterTab(
            fields: _fields,
            rawMode: _rawMode,
            rawContent: _rawContent,
            onFieldsChanged: (f) {
              final oldRoleName = _fields.roleName.trim();
              _fields = f;
              final nextRoleName = f.roleName.trim();
              if (!_nameManuallyEdited ||
                  _nameCtrl.text.trim().isEmpty ||
                  _nameCtrl.text.trim() == oldRoleName) {
                _suppressMetaListeners = true;
                _nameCtrl.text = nextRoleName;
                _suppressMetaListeners = false;
                _nameManuallyEdited = false;
              }
              _scheduleAutoSave();
            },
            onRawModeChanged: _handleRawModeChanged,
            onRawContentChanged: (val) {
              _rawContent = val;
              _scheduleAutoSave();
            },
          ),
        ),
        if (_mountedTabs.contains(_StudioTab.worldInfo))
          RepaintBoundary(
            child: StudioWorldInfoTab(
              enabled: _worldInfoEnabled,
              worldInfo: _worldInfo,
              availableStages: _growthEnabled ? _growthConfig.stages : const [],
              availableMetrics:
                  _growthEnabled ? _growthConfig.metrics : const [],
              onEnabledChanged: (v) {
                setState(() => _worldInfoEnabled = v);
                _scheduleAutoSave();
              },
              onWorldInfoChanged: (wi) {
                setState(() => _worldInfo = wi);
                _scheduleAutoSave();
              },
            ),
          )
        else
          const SizedBox.shrink(),
        if (_mountedTabs.contains(_StudioTab.growth))
          RepaintBoundary(
            child: StudioGrowthTab(
              enabled: _growthEnabled,
              config: _growthConfig,
              stageAvatarBytes: _stageAvatarBytes,
              stageIllustrationBytes: _stageIllustrationBytes,
              onEnabledChanged: (v) {
                final l10n = AppLocalizations.of(context);
                setState(() {
                  if (v && l10n != null) {
                    _applyLocalizedDefaultStageIfNeeded(l10n);
                  }
                  _growthEnabled = v;
                });
                _scheduleAutoSave();
              },
              onConfigChanged: (cfg) {
                setState(() {
                  _growthConfig = cfg;
                  _hasUnlocalizedDefaultStage = false;
                });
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
              onStageRenamed: (oldId, newId) {
                setState(() => _remapWorldInfoStage(oldId, newId));
                _scheduleAutoSave();
              },
              onStageDeleted: (stageId) {
                setState(() => _pruneWorldInfoStage(stageId));
                _scheduleAutoSave();
              },
              onMetricRenamed: (oldId, newId) {
                setState(() => _remapWorldInfoMetric(oldId, newId));
                _scheduleAutoSave();
              },
              onMetricDeleted: (metricId) {
                setState(() => _pruneWorldInfoMetric(metricId));
                _scheduleAutoSave();
              },
            ),
          )
        else
          const SizedBox.shrink(),
        if (_mountedTabs.contains(_StudioTab.meta))
          RepaintBoundary(
            child: StudioMetaTab(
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
          )
        else
          const SizedBox.shrink(),
        if (_activeTab == _StudioTab.preview)
          RepaintBoundary(
            child: StudioPreviewTab(
              name: _nameCtrl.text.trim().isNotEmpty
                  ? _nameCtrl.text
                  : _fields.roleName,
              description: _descCtrl.text,
              author: _authorCtrl.text,
              version: _versionCtrl.text,
              language: _language,
              tags: parsePresetTags(_tagsCtrl.text),
              effectiveContent: effective,
              isXml: isXml,
              worldInfo: _effectiveWorldInfo,
              growthConfig: _growthEnabled ? _growthConfig : null,
              avatarBytes: _avatarBytes,
              illustrationBytes: _illustrationBytes,
              isSaving: _isSaving,
              isEditingExisting: _existingPresetId != null,
              onSaveToLibrary: _saveToLibrary,
              onExportArchive: _exportArchive,
              onDownloadXml: _downloadXml,
              onImportFile: _importFileIntoStudio,
              onClearForm: _confirmClearForm,
            ),
          )
        else
          const SizedBox.shrink(),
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
                        setState(() {
                          _mountedTabs.add(item.tab);
                          _activeTab = item.tab;
                        });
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
                  onPressed: (_isLoading || _isSaving) ? null : _openDraftsSheet,
                ),
                const SizedBox(height: 8),
                SwiftButton(
                  compact: true,
                  label: _isSaving ? null : l10n.save,
                  style: SwiftButtonStyle.filled,
                  radius: SwiftRadius.pill,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  onPressed: (_isLoading || _isSaving) ? null : _saveToLibrary,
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
      wrapTrailingInGlass: false,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwiftMaterialSurface(
            tier: SwiftMaterialTier.elevated,
            radius: SwiftRadius.pill,
            showBorder: true,
            showShadow: true,
            child: SizedBox(
              width: 38,
              height: 38,
              child: Center(
                child: SwiftButton(
                  compact: true,
                  icon: CupertinoIcons.doc_text,
                  iconSize: 17,
                  semanticLabel: l10n.studioDraftsButton,
                  tintColor: SwiftColors.accent(context),
                  radius: SwiftRadius.pill,
                  padding: const EdgeInsets.all(7),
                  onPressed: (_isLoading || _isSaving) ? null : _openDraftsSheet,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SwiftButton(
            compact: true,
            label: _isSaving ? null : l10n.save,
            style: SwiftButtonStyle.filled,
            radius: SwiftRadius.pill,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            onPressed: (_isLoading || _isSaving) ? null : _saveToLibrary,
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
                              onChanged: (tab) => setState(() {
                                _mountedTabs.add(tab);
                                _activeTab = tab;
                              }),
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
