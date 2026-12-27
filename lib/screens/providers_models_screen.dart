import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/ai_platform.dart';
import '../services/platform_model_fetcher.dart';
import '../services/settings_service.dart';
import '../utils/platform_utils.dart';
import '../widgets/desktop/desktop_popover.dart';
import '../widgets/settings/settings_input_tile.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';
import '../widgets/settings/settings_slider_tile.dart';

/// 统一的「供应商与模型」设置页，合并原平台管理、API 设置与模型参数。
///
/// 桌面与移动端均在原地展开配置表单与模型列表，取消多层 AlertDialog 嵌套。
class ProvidersModelsScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;

  const ProvidersModelsScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
  });

  @override
  State<ProvidersModelsScreen> createState() => _ProvidersModelsScreenState();
}

class _ProvidersModelsScreenState extends State<ProvidersModelsScreen> {
  final SettingsService _settingsService = SettingsService();
  final GlobalKey _defaultModelAnchorKey = GlobalKey();

  List<AIPlatform> _platforms = [];
  String? _currentPlatformId;
  String? _selectedPlatformId;
  bool _isLoading = true;
  bool _obscureApiKey = true;
  bool _isAddingPlatform = false;
  bool _isRefreshingModels = false;
  bool _isCreatingPlatform = false;
  String _newPlatformType = 'openai';

  late final TextEditingController _nameController;
  late final TextEditingController _endpointController;
  late final TextEditingController _apiKeyController;
  late final TextEditingController _customModelController;
  late final TextEditingController _maxTokensController;
  late final TextEditingController _systemPromptController;
  late final TextEditingController _newNameController;
  late final TextEditingController _newEndpointController;
  late final TextEditingController _newApiKeyController;

  final ValueNotifier<double> _temperatureNotifier = ValueNotifier<double>(
    SettingsService.defaultTemperature,
  );
  Timer? _saveDebounce;

  static const List<String> _availablePlatformTypes = [
    'openai',
    'gemini',
    'claude',
    'grok',
    'deepseek',
    'kimi',
    'zhipu',
    'minimax',
    'xiaomimimo',
    'siliconflow',
    'openrouter',
    'lmstudio',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _endpointController = TextEditingController();
    _apiKeyController = TextEditingController();
    _customModelController = TextEditingController();
    _maxTokensController = TextEditingController();
    _systemPromptController = TextEditingController();
    _newNameController = TextEditingController();
    _newEndpointController = TextEditingController();
    _newApiKeyController = TextEditingController();
    _loadData();
  }

  @override
  void dispose() {
    _flushPendingPlatformSave();
    _saveDebounce?.cancel();
    _nameController.dispose();
    _endpointController.dispose();
    _apiKeyController.dispose();
    _customModelController.dispose();
    _maxTokensController.dispose();
    _systemPromptController.dispose();
    _newNameController.dispose();
    _newEndpointController.dispose();
    _newApiKeyController.dispose();
    _temperatureNotifier.dispose();
    super.dispose();
  }

  Future<void> _loadData({bool syncControllers = true}) async {
    await _settingsService.migrateLegacySettings();
    final platforms = await _settingsService.getPlatforms();
    final currentId = await _settingsService.getCurrentPlatformId();
    final temperature = await _settingsService.getTemperature();
    final maxTokens = await _settingsService.getMaxTokens();
    final systemPrompt = await _settingsService.getCustomSystemPrompt();

    if (!mounted) return;
    setState(() {
      _platforms = platforms;
      _currentPlatformId = currentId;
      _selectedPlatformId = (_selectedPlatformId != null &&
              platforms.any((p) => p.id == _selectedPlatformId))
          ? _selectedPlatformId
          : (platforms.any((p) => p.id == currentId)
              ? currentId
              : (platforms.isNotEmpty ? platforms.first.id : null));
      _temperatureNotifier.value = temperature;
      _maxTokensController.text = maxTokens.toString();
      _systemPromptController.text = systemPrompt;
      if (syncControllers) {
        _syncSelectedControllers();
      }
      _isLoading = false;
    });
  }

  AIPlatform? get _selectedPlatform {
    if (_platforms.isEmpty) return null;
    try {
      return _platforms.firstWhere((p) => p.id == _selectedPlatformId);
    } catch (_) {
      return _platforms.first;
    }
  }

  void _syncSelectedControllers() {
    final p = _selectedPlatform;
    if (p == null) return;
    _nameController.text = p.name;
    _endpointController.text = p.endpoint;
    _apiKeyController.text = p.apiKey;
  }

  void _selectPlatform(AIPlatform platform) {
    _flushPendingPlatformSave();
    setState(() {
      _selectedPlatformId = platform.id;
      _isAddingPlatform = false;
      _syncSelectedControllers();
    });
  }

  void _flushPendingPlatformSave() {
    if (_saveDebounce == null || !_saveDebounce!.isActive) return;
    _saveDebounce?.cancel();
    _saveDebounce = null;
    final selected = _selectedPlatform;
    if (selected == null) return;
    final updated = selected.copyWith(
      name: _nameController.text.trim().isEmpty
          ? selected.name
          : _nameController.text.trim(),
      endpoint: _endpointController.text.trim(),
      apiKey: _apiKeyController.text.trim(),
    );
    final idx = _platforms.indexWhere((p) => p.id == updated.id);
    if (idx >= 0) {
      _platforms[idx] = updated;
    }
    unawaited(_persistPlatformDraft(updated));
  }

  Future<void> _persistPlatformDraft(AIPlatform updated) async {
    await _settingsService.savePlatform(updated);
    if (updated.id == _currentPlatformId) {
      await _settingsService.setApiEndpoint(updated.endpoint);
      await _settingsService.setApiKey(updated.apiKey);
    }
    if (!mounted) return;
    setState(() {
      final idx = _platforms.indexWhere((p) => p.id == updated.id);
      if (idx >= 0) _platforms[idx] = updated;
    });
  }

  void _schedulePlatformSave() {
    _saveDebounce?.cancel();
    final targetId = _selectedPlatform?.id;
    if (targetId == null) return;
    _saveDebounce = Timer(const Duration(milliseconds: 250), () {
      _saveDebounce = null;
      if (!mounted || _selectedPlatform?.id != targetId) return;
      // 触发时从最新的 _platforms 读取当前快照，避免覆盖刚完成的模型列表/默认模型变更。
      final latestPlatform = _selectedPlatform;
      if (latestPlatform == null || latestPlatform.id != targetId) return;
      final updated = latestPlatform.copyWith(
        name: _nameController.text.trim().isEmpty
            ? latestPlatform.name
            : _nameController.text.trim(),
        endpoint: _endpointController.text.trim(),
        apiKey: _apiKeyController.text.trim(),
      );
      unawaited(_persistPlatformDraft(updated));
    });
  }

  Future<void> _setActivePlatform(AIPlatform platform) async {
    _flushPendingPlatformSave();
    await _settingsService.setCurrentPlatformId(platform.id);
    if (!mounted) return;
    setState(() {
      _currentPlatformId = platform.id;
    });
  }

  Future<void> _setDefaultModel(AIPlatform platform, String model) async {
    _flushPendingPlatformSave();
    final updatedList = platform.availableModels.contains(model)
        ? platform.availableModels
        : [...platform.availableModels, model];
    await _settingsService.updatePlatformModels(
      platform.id,
      updatedList,
      newDefaultModel: model,
    );
    if (platform.id == _currentPlatformId) {
      await _settingsService.setModel(model);
    }
    await _loadData();
  }

  Future<void> _addCustomModel(AIPlatform platform) async {
    _flushPendingPlatformSave();
    final modelId = _customModelController.text.trim();
    if (modelId.isEmpty) return;
    _customModelController.clear();
    final updated = <String>{...platform.availableModels, modelId}.toList();
    final newDefault =
        platform.defaultModel.isEmpty ? modelId : platform.defaultModel;
    await _settingsService.updatePlatformModels(
      platform.id,
      updated,
      newDefaultModel: newDefault,
    );
    if (platform.id == _currentPlatformId && newDefault == modelId) {
      await _settingsService.setModel(modelId);
    }
    await _loadData();
  }

  Future<void> _removeModel(AIPlatform platform, String model) async {
    _flushPendingPlatformSave();
    final updated =
        platform.availableModels.where((m) => m != model).toList();
    final newDefault = platform.defaultModel == model
        ? (updated.isNotEmpty ? updated.first : '')
        : platform.defaultModel;
    await _settingsService.updatePlatformModels(
      platform.id,
      updated,
      newDefaultModel: newDefault,
    );
    if (platform.id == _currentPlatformId && newDefault.isNotEmpty) {
      await _settingsService.setModel(newDefault);
    }
    await _loadData();
  }

  Future<void> _refreshModels(AIPlatform platform) async {
    _saveDebounce?.cancel();
    _saveDebounce = null;
    final l10n = AppLocalizations.of(context)!;
    if (platform.apiKey.trim().isEmpty && _apiKeyController.text.trim().isEmpty) {
      _showNotice(l10n.error, l10n.configureApiKeyFirst);
      return;
    }

    final livePlatform = platform.copyWith(
      name: _nameController.text.trim().isEmpty
          ? platform.name
          : _nameController.text.trim(),
      endpoint: _endpointController.text.trim(),
      apiKey: _apiKeyController.text.trim(),
    );
    await _settingsService.savePlatform(livePlatform);
    if (!mounted) return;

    setState(() => _isRefreshingModels = true);
    try {
      final models = await fetchPlatformModelsFromApi(livePlatform);
      if (!mounted) return;
      final newDefault = models.contains(livePlatform.defaultModel)
          ? livePlatform.defaultModel
          : (models.isNotEmpty ? models.first : '');
      await _settingsService.updatePlatformModels(
        livePlatform.id,
        models,
        newDefaultModel: newDefault,
      );
      if (livePlatform.id == _currentPlatformId && newDefault.isNotEmpty) {
        await _settingsService.setModel(newDefault);
      }
      // 若用户在等待刷新期间已切换至其他平台，禁止覆写其正在编辑的输入框控制器。
      final stillSelected = _selectedPlatformId == livePlatform.id;
      await _loadData(syncControllers: stillSelected);
      if (mounted) _showNotice(l10n.refreshModels, l10n.modelsRefreshed);
    } catch (e) {
      if (mounted) {
        _showNotice(l10n.error, l10n.refreshModelsError(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _isRefreshingModels = false);
    }
  }

  Future<void> _createNewPlatform() async {
    if (_isCreatingPlatform) return;
    final name = _newNameController.text.trim();
    final endpoint = _newEndpointController.text.trim();
    if (name.isEmpty || endpoint.isEmpty) return;

    setState(() => _isCreatingPlatform = true);
    try {
      final defaults = AIPlatform.createDefaultPlatform(_newPlatformType);
      final created = AIPlatform(
        id: '${_newPlatformType}_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        type: _newPlatformType,
        endpoint: endpoint,
        apiKey: _newApiKeyController.text.trim(),
        availableModels: defaults.availableModels,
        defaultModel: defaults.defaultModel,
        enabled: true,
        icon: _newPlatformType,
      );
      await _settingsService.savePlatform(created);
      await _settingsService.setCurrentPlatformId(created.id);
      if (!mounted) return;
      _newNameController.clear();
      _newEndpointController.clear();
      _newApiKeyController.clear();
      setState(() {
        _selectedPlatformId = created.id;
        _isAddingPlatform = false;
      });
      await _loadData();
    } finally {
      if (mounted) setState(() => _isCreatingPlatform = false);
    }
  }

  Future<void> _deletePlatform(AIPlatform platform) async {
    _saveDebounce?.cancel();
    _saveDebounce = null;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.deletePlatform,
      message: l10n.deletePlatformConfirm(platform.name),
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
    if (confirmed != true) return;
    await _settingsService.deletePlatform(platform.id);
    _selectedPlatformId = null;
    await _loadData();
  }

  Future<void> _pickDefaultModel(AIPlatform platform) async {
    final l10n = AppLocalizations.of(context)!;
    final models = platform.availableModels;
    if (models.isEmpty) return;

    final useWide = useWideLayout(MediaQuery.sizeOf(context));
    if (useWide && _defaultModelAnchorKey.currentContext != null) {
      await showDesktopPopoverMenu(
        anchorContext: _defaultModelAnchorKey.currentContext!,
        width: 280,
        alignRight: true,
        items: [
          for (final model in models)
            DesktopPopoverItem(
              label: model,
              selected: model == platform.defaultModel,
              onTap: () => _setDefaultModel(platform, model),
            ),
        ],
      );
      return;
    }

    await showSwiftActionSheet<void>(
      context: context,
      title: l10n.defaultModelLabel,
      actions: [
        for (final model in models)
          SwiftActionSheetAction(
            isDefault: model == platform.defaultModel,
            onPressed: () {
              Navigator.pop(context);
              _setDefaultModel(platform, model);
            },
            child: Text(
              model,
              style: TextStyle(
                color: model == platform.defaultModel
                    ? SwiftColors.accent(context)
                    : SwiftColors.label(context),
                fontWeight: model == platform.defaultModel
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  void _showNotice(String title, String message) {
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

  String _svgPathForType(String type) {
    final normalized = _availablePlatformTypes.contains(type) ? type : 'other';
    return 'assets/platform/$normalized.svg';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) {
      return SettingsPageScaffold(
        title: l10n.providersAndModels,
        previousPageTitle: widget.previousPageTitle,
        embedded: widget.embedded,
        child: const Center(child: SwiftLoadingIndicator()),
      );
    }

    final selected = _selectedPlatform;
    final useWide = useWideLayout(MediaQuery.sizeOf(context));

    return SettingsPageScaffold(
      title: l10n.providersAndModels,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: ListView(
        children: [
          SettingsSection(
            title: l10n.platformAndModel,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = useWide
                        ? (constraints.maxWidth / 150).floor().clamp(3, 5)
                        : 2;
                    const spacing = 8.0;
                    final tileWidth =
                        (constraints.maxWidth - spacing * (columns - 1)) /
                            columns;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final p in _platforms)
                          _PlatformGridChip(
                            width: tileWidth,
                            platform: p,
                            svgPath: _svgPathForType(p.type),
                            isSelected: !_isAddingPlatform &&
                                selected?.id == p.id,
                            isCurrent: p.id == _currentPlatformId,
                            onTap: () => _selectPlatform(p),
                          ),
                        SizedBox(
                          width: tileWidth,
                          height: 44,
                          child: SwiftPressable(
                            onPressed: () {
                              final defaults = AIPlatform.createDefaultPlatform(
                                _newPlatformType,
                              );
                              _newNameController.text = defaults.name;
                              _newEndpointController.text = defaults.endpoint;
                              setState(() {
                                _isAddingPlatform = !_isAddingPlatform;
                              });
                            },
                            pressedScale: 0.96,
                            radius: 11,
                            enableHaptic: true,
                            backgroundColor: _isAddingPlatform
                                ? SwiftColors.accentFill(context)
                                : SwiftColors.fillSoft(context),
                            borderSide: BorderSide(
                              color: _isAddingPlatform
                                  ? SwiftColors.accent(context)
                                  : SwiftColors.hairline(context),
                              width: _isAddingPlatform ? 1.0 : 0.5,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  CupertinoIcons.add,
                                  size: 16,
                                  color: SwiftColors.accent(context),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    l10n.addPlatform,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SwiftTypography.subheadline(
                                      context,
                                      color: SwiftColors.accent(context),
                                      weight: FontWeight.w500,
                                    ).copyWith(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),

          if (_isAddingPlatform) _buildAddPlatformSection(l10n),

          if (selected != null && !_isAddingPlatform) ...[
            SettingsSection(
              title: '${selected.name} · ${l10n.apiType}',
              children: [
                SwiftPressable(
                  onPressed: selected.id == _currentPlatformId
                      ? null
                      : () => _setActivePlatform(selected),
                  pressedScale: 0.995,
                  radius: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.enablePlatform,
                          style: SwiftTypography.body(context).copyWith(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w500,
                            height: 1.32,
                          ),
                        ),
                      ),
                      SwiftToggle(
                        value: selected.id == _currentPlatformId,
                        onChanged: (value) {
                          if (value) _setActivePlatform(selected);
                        },
                      ),
                    ],
                  ),
                ),
                SettingsInputTile(
                  title: l10n.platformNamePlaceholder,
                  controller: _nameController,
                  placeholder: l10n.platformNamePlaceholder,
                  onChanged: (_) => _schedulePlatformSave(),
                ),
                SettingsInputTile(
                  title: l10n.apiEndpoint,
                  controller: _endpointController,
                  placeholder: l10n.apiEndpointPlaceholder,
                  keyboardType: TextInputType.url,
                  showHelpButton: true,
                  onHelpPressed: () => _showNotice(
                    l10n.commonApiEndpoints,
                    l10n.commonApiEndpointsContent,
                  ),
                  onChanged: (_) => _schedulePlatformSave(),
                ),
                SettingsInputTile(
                  title: l10n.apiKey,
                  controller: _apiKeyController,
                  placeholder: l10n.apiKeyPlaceholder,
                  obscureText: _obscureApiKey,
                  showVisibilityToggle: true,
                  onVisibilityToggle: () =>
                      setState(() => _obscureApiKey = !_obscureApiKey),
                  onChanged: (_) => _schedulePlatformSave(),
                ),
                if (_platforms.length > 1)
                  SwiftPressable(
                    onPressed: () => _deletePlatform(selected),
                    pressedScale: 0.992,
                    radius: 0,
                    enableHaptic: true,
                    hoverColor: SwiftColors.red(context).withValues(alpha: 0.08),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.deletePlatform,
                        style: SwiftTypography.body(
                          context,
                          color: SwiftColors.red(context),
                        ).copyWith(fontSize: 15.5),
                      ),
                    ),
                  ),
              ],
            ),

            SettingsSection(
              title: l10n.availableModels,
              children: [
                SwiftPressable(
                  onPressed: () => _pickDefaultModel(selected),
                  pressedScale: 0.992,
                  radius: 0,
                  enableHaptic: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  child: Row(
                    children: [
                      Text(
                        l10n.defaultModelLabel,
                        style: SwiftTypography.body(context).copyWith(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w500,
                          height: 1.32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Row(
                            key: _defaultModelAnchorKey,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  selected.defaultModel.isEmpty
                                      ? l10n.noModelSelected
                                      : selected.defaultModel,
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SwiftTypography.subheadline(
                                    context,
                                    color: SwiftColors.label(context),
                                    weight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                CupertinoIcons.chevron_up_chevron_down,
                                size: 14,
                                color: SwiftColors.labelSecondary(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final model in selected.availableModels)
                  SwiftPressable(
                    onPressed: () => _setDefaultModel(selected, model),
                    pressedScale: 0.994,
                    radius: 0,
                    enableHaptic: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            model,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwiftTypography.subheadline(
                              context,
                              color: model == selected.defaultModel
                                  ? SwiftColors.accent(context)
                                  : SwiftColors.label(context),
                              weight: model == selected.defaultModel
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ).copyWith(fontSize: 14.5),
                          ),
                        ),
                        if (selected.availableModels.length > 1)
                          SwiftButton(
                            icon: CupertinoIcons.minus_circle,
                            iconSize: 17.5,
                            compact: true,
                            tintColor: SwiftColors.red(context),
                            onPressed: () => _removeModel(selected, model),
                          ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SwiftTextField(
                              controller: _customModelController,
                              placeholder: l10n.modelPlaceholder,
                              radius: SwiftRadius.pill,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              onSubmitted: (_) => _addCustomModel(selected),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SwiftButton(
                            label: l10n.add,
                            style: SwiftButtonStyle.filled,
                            radius: SwiftRadius.pill,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 9,
                            ),
                            onPressed: () => _addCustomModel(selected),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SwiftButton(
                        style: SwiftButtonStyle.tinted,
                        radius: SwiftRadius.pill,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        onPressed: _isRefreshingModels
                            ? null
                            : () => _refreshModels(selected),
                        child: _isRefreshingModels
                            ? const SwiftLoadingIndicator()
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    CupertinoIcons.refresh,
                                    size: 14.5,
                                    color: SwiftColors.accent(context),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.refreshModels,
                                    style: SwiftTypography.subheadline(
                                      context,
                                      color: SwiftColors.accent(context),
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SettingsSection(
              title: l10n.modelSettings,
              children: [
                SettingsInputTile(
                  title: l10n.maxTokens,
                  controller: _maxTokensController,
                  placeholder: l10n.maxTokensPlaceholder,
                  subtitle: l10n.maxTokensDesc,
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final parsed = int.tryParse(value.trim());
                    if (parsed != null && parsed > 0) {
                      _settingsService.setMaxTokens(parsed);
                    }
                  },
                ),
                ValueListenableBuilder<double>(
                  valueListenable: _temperatureNotifier,
                  builder: (context, temperature, _) => SettingsSliderTile(
                    title: l10n.temperature,
                    value: temperature,
                    subtitle: l10n.temperatureDesc,
                    min: 0.0,
                    max: 2.0,
                    divisions: 20,
                    decimalPlaces: 1,
                    showValueInRow: true,
                    onChanged: (value) {
                      _temperatureNotifier.value = value;
                    },
                    onChangeEnd: (value) {
                      _settingsService.setTemperature(value);
                    },
                  ),
                ),
                SettingsInputTile(
                  title: l10n.systemPrompt,
                  controller: _systemPromptController,
                  placeholder: l10n.systemPromptPlaceholder,
                  subtitle: l10n.systemPromptDesc,
                  maxLines: 4,
                  onChanged: (value) {
                    _settingsService.setCustomSystemPrompt(value);
                  },
                ),
              ],
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildAddPlatformSection(AppLocalizations l10n) {
    return SettingsSection(
      title: l10n.addPlatform,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in _availablePlatformTypes)
                SwiftPressable(
                  onPressed: () {
                    final defaults = AIPlatform.createDefaultPlatform(type);
                    setState(() {
                      _newPlatformType = type;
                      _newNameController.text = defaults.name;
                      _newEndpointController.text = defaults.endpoint;
                    });
                  },
                  pressedScale: 0.92,
                  radius: 10,
                  enableHaptic: true,
                  backgroundColor: _newPlatformType == type
                      ? SwiftColors.accentFill(context)
                      : SwiftColors.fillSoft(context),
                  borderSide: BorderSide(
                    color: _newPlatformType == type
                        ? SwiftColors.accent(context)
                        : SwiftColors.hairline(context),
                    width: _newPlatformType == type ? 1.0 : 0.5,
                  ),
                  padding: const EdgeInsets.all(8),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: SvgPicture.asset(
                      _svgPathForType(type),
                      colorFilter: ColorFilter.mode(
                        _newPlatformType == type
                            ? SwiftColors.accent(context)
                            : SwiftColors.label(context),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SettingsInputTile(
          title: l10n.platformNamePlaceholder,
          controller: _newNameController,
          placeholder: l10n.platformNamePlaceholder,
        ),
        SettingsInputTile(
          title: l10n.apiEndpoint,
          controller: _newEndpointController,
          placeholder: l10n.endpointPlaceholder,
          keyboardType: TextInputType.url,
        ),
        SettingsInputTile(
          title: l10n.apiKey,
          controller: _newApiKeyController,
          placeholder: l10n.apiKeyPlaceholder,
          obscureText: true,
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: SwiftButton(
                  label: l10n.cancel,
                  style: SwiftButtonStyle.glass,
                  radius: SwiftRadius.pill,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  onPressed: () => setState(() => _isAddingPlatform = false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SwiftButton(
                  label: l10n.addPlatform,
                  style: SwiftButtonStyle.filled,
                  radius: SwiftRadius.pill,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  onPressed: _createNewPlatform,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlatformGridChip extends StatelessWidget {
  final double width;
  final AIPlatform platform;
  final String svgPath;
  final bool isSelected;
  final bool isCurrent;
  final VoidCallback onTap;

  const _PlatformGridChip({
    required this.width,
    required this.platform,
    required this.svgPath,
    required this.isSelected,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isSelected
        ? SwiftColors.accent(context)
        : SwiftColors.label(context);
    final idleBg = SwiftColors.fillSoft(context);
    final idleBorder = SwiftColors.hairline(context);

    return SizedBox(
      width: width,
      height: 44,
      child: SwiftPressable(
        onPressed: onTap,
        pressedScale: 0.96,
        radius: 11,
        enableHaptic: true,
        backgroundColor: isSelected
            ? SwiftColors.accentFill(context)
            : idleBg,
        borderSide: BorderSide(
          color: isSelected
              ? SwiftColors.accent(context)
              : idleBorder,
          width: isSelected ? 1.1 : 0.5,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: SvgPicture.asset(
                svgPath,
                colorFilter: ColorFilter.mode(fg, BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                platform.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SwiftTypography.subheadline(
                  context,
                  color: fg,
                  weight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ).copyWith(fontSize: 13),
              ),
            ),
            if (isCurrent)
              Icon(
                CupertinoIcons.checkmark_alt_circle_fill,
                size: 14,
                color: SwiftColors.green(context),
              ),
          ],
        ),
      ),
    );
  }
}
