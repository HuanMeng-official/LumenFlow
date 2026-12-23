import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:path/path.dart' as p;

import '../ai/mcp/mcp_client.dart';
import '../ai/mcp/mcp_models.dart';
import '../ai/providers/ai_provider_factory.dart';
import '../ai/providers/image_generation_support.dart';
import '../ai/tools/computer_use_environment.dart';
import '../ai/tools/shell_environment.dart';
import '../ai/tools/web_search_config.dart';
import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/agent_skill.dart';
import '../models/ai_platform.dart';
import '../services/settings_service.dart';
import '../services/skill_parser.dart';
import '../services/skill_service.dart';
import '../services/version_service.dart';
import '../utils/app_theme.dart';
import '../utils/import_file_picker.dart';
import '../utils/platform_utils.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';
import '../widgets/settings/settings_switch_tile.dart';
import '../widgets/settings/web_search_config_sheet.dart';

/// 工具与 MCP 管理页面（含自动记忆工具、7 项内置工具与结构化 MCP 服务器表单）。
class ToolManagementScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;
  final ShellEnvironment? shellEnvironmentOverride;
  final ComputerUseEnvironment? computerUseEnvironmentOverride;

  const ToolManagementScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
    this.shellEnvironmentOverride,
    this.computerUseEnvironmentOverride,
  });

  @override
  State<ToolManagementScreen> createState() => _ToolManagementScreenState();
}

class _ToolManagementScreenState extends State<ToolManagementScreen> {
  final SettingsService _settingsService = SettingsService();
  final SkillService _skillService = SkillService();
  bool _isLoading = true;
  bool _isImportingSkill = false;
  List<AgentSkill> _skills = const [];
  bool _addTimeToPrompt = SettingsService.defaultAddTimeToPrompt;
  bool _builtinCalculator = SettingsService.defaultBuiltinCalculatorEnabled;
  bool _builtinTextTools = SettingsService.defaultBuiltinTextToolsEnabled;
  bool _builtinDateMath = SettingsService.defaultBuiltinDateMathEnabled;
  bool _builtinUnitConvert = SettingsService.defaultBuiltinUnitConvertEnabled;
  bool _builtinCurrencyConvert =
      SettingsService.defaultBuiltinCurrencyConvertEnabled;
  bool _builtinLunarCalendar =
      SettingsService.defaultBuiltinLunarCalendarEnabled;
  bool _builtinUserProfile = SettingsService.defaultBuiltinUserProfileEnabled;
  bool _builtinWebSearch = SettingsService.defaultBuiltinWebSearchEnabled;
  WebSearchConfig _webSearchConfig = WebSearchConfig.defaults;
  bool _builtinImageGeneration =
      SettingsService.defaultBuiltinImageGenerationEnabled;
  String _imageGenerationPlatformId =
      SettingsService.defaultImageGenerationPlatformId;
  String _imageGenerationModel = SettingsService.defaultImageGenerationModel;
  bool _gptImageLowModeration =
      SettingsService.defaultImageModeration == 'low';
  List<AIPlatform> _configuredPlatforms = const [];
  bool _builtinShell = SettingsService.defaultBuiltinShellEnabled;
  bool _builtinComputerUse = SettingsService.defaultBuiltinComputerUseEnabled;

  List<McpServerConfig> _servers = const [];
  String _activePlatformType = '';
  String? _editingServerId;
  bool _isCreatingNew = false;

  final TextEditingController _mcpNameController = TextEditingController();
  final TextEditingController _mcpUrlController = TextEditingController();
  final List<_HeaderDraft> _headerDrafts = [];
  String? _mcpStatusMessage;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadSkills();
  }

  @override
  void dispose() {
    _mcpNameController.dispose();
    _mcpUrlController.dispose();
    _disposeHeaderDrafts(defer: false);
    super.dispose();
  }

  void _disposeHeaderDrafts({bool defer = true}) {
    final removed = List<_HeaderDraft>.of(_headerDrafts);
    _headerDrafts.clear();
    if (removed.isEmpty) return;
    if (!defer) {
      for (final draft in removed) {
        draft.dispose();
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final draft in removed) {
        draft.dispose();
      }
    });
  }

  Future<void> _loadSettings() async {
    final addTimeToPrompt = await _settingsService.getAddTimeToPrompt();
    final builtinCalculator =
        await _settingsService.getBuiltinCalculatorEnabled();
    final builtinTextTools =
        await _settingsService.getBuiltinTextToolsEnabled();
    final builtinDateMath = await _settingsService.getBuiltinDateMathEnabled();
    final builtinUnitConvert =
        await _settingsService.getBuiltinUnitConvertEnabled();
    final builtinCurrencyConvert =
        await _settingsService.getBuiltinCurrencyConvertEnabled();
    final builtinLunarCalendar =
        await _settingsService.getBuiltinLunarCalendarEnabled();
    final builtinUserProfile =
        await _settingsService.getBuiltinUserProfileEnabled();
    final builtinWebSearch =
        await _settingsService.getBuiltinWebSearchEnabled();
    final webSearchConfig = await _settingsService.getWebSearchConfig();
    final builtinImageGeneration =
        await _settingsService.getBuiltinImageGenerationEnabled();
    final imageGenPlatformId =
        await _settingsService.getImageGenerationPlatformId();
    final imageGenModel = await _settingsService.getImageGenerationModel();
    final imageModeration = await _settingsService.getImageModeration();
    final allPlatforms = await _settingsService.getPlatforms();
    final builtinShell = await _settingsService.getBuiltinShellEnabled();
    final builtinComputerUse = await _settingsService
        .getBuiltinComputerUseEnabled();
    final servers = await _settingsService.getMcpServers();
    final config = await _settingsService.getActivePlatformConfig();

    if (!mounted) return;
    setState(() {
      _addTimeToPrompt = addTimeToPrompt;
      _builtinCalculator = builtinCalculator;
      _builtinTextTools = builtinTextTools;
      _builtinDateMath = builtinDateMath;
      _builtinUnitConvert = builtinUnitConvert;
      _builtinCurrencyConvert = builtinCurrencyConvert;
      _builtinLunarCalendar = builtinLunarCalendar;
      _builtinUserProfile = builtinUserProfile;
      _builtinWebSearch = builtinWebSearch;
      _webSearchConfig = webSearchConfig;
      _builtinImageGeneration = builtinImageGeneration;
      _imageGenerationPlatformId = imageGenPlatformId;
      _imageGenerationModel = imageGenModel;
      _gptImageLowModeration = imageModeration == 'low';
      _configuredPlatforms = allPlatforms
          .where((p) => p.isConfigured)
          .toList(growable: false);
      _builtinShell = builtinShell;
      _builtinComputerUse = builtinComputerUse;
      _servers = servers;
      _activePlatformType = config.apiType;
      _isLoading = false;
    });
  }

  Future<void> _loadSkills() async {
    try {
      final skills = await _skillService.listSkills();
      if (!mounted) return;
      setState(() => _skills = skills);
    } catch (_) {
      // Ignore transient disk read errors when loading skills list.
    }
  }

  void _beginEditServer(McpServerConfig? server) {
    _disposeHeaderDrafts();
    if (server == null) {
      _isCreatingNew = true;
      _editingServerId = null;
      _mcpNameController.clear();
      _mcpUrlController.clear();
    } else {
      _isCreatingNew = false;
      _editingServerId = server.id;
      _mcpNameController.text = server.name;
      _mcpUrlController.text = server.url;
      for (final entry in server.headers.entries) {
        _headerDrafts.add(_HeaderDraft(entry.key, entry.value));
      }
    }
    setState(() {});
  }

  void _cancelEditServer() {
    _disposeHeaderDrafts();
    setState(() {
      _isCreatingNew = false;
      _editingServerId = null;
    });
  }

  McpServerConfig? _buildConfigFromDraft({String? existingId, bool enabled = true}) {
    final name = _mcpNameController.text.trim();
    final url = _mcpUrlController.text.trim();
    if (name.isEmpty || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }

    final headers = <String, String>{};
    for (final draft in _headerDrafts) {
      final k = draft.keyController.text.trim();
      final v = draft.valueController.text.trim();
      if (k.isNotEmpty) {
        headers[k] = v;
      }
    }

    return McpServerConfig(
      id: existingId ?? 'mcp_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      url: url,
      headers: headers,
      enabled: enabled,
    );
  }

  Future<void> _saveDraftServer({McpServerConfig? original}) async {
    final l10n = AppLocalizations.of(context)!;
    final built = _buildConfigFromDraft(
      existingId: original?.id,
      enabled: original?.enabled ?? true,
    );
    if (built == null) {
      _showNotice(l10n.error, l10n.mcpInvalidConfig);
      return;
    }

    final updated = List<McpServerConfig>.from(_servers);
    final idx = updated.indexWhere((s) => s.id == built.id);
    if (idx >= 0) {
      updated[idx] = built;
    } else {
      updated.add(built);
    }
    await _settingsService.saveMcpServers(updated);
    if (!mounted) return;
    _disposeHeaderDrafts();
    setState(() {
      _servers = updated;
      _isCreatingNew = false;
      _editingServerId = null;
    });
  }

  Future<void> _deleteServer(McpServerConfig server) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.deleteMcpServer,
      message: server.name,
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
    final updated = _servers.where((item) => item.id != server.id).toList();
    await _settingsService.saveMcpServers(updated);
    if (!mounted) return;
    setState(() {
      _servers = updated;
      if (_editingServerId == server.id) {
        _editingServerId = null;
        _disposeHeaderDrafts();
      }
    });
  }

  Future<void> _testConnection(McpServerConfig config) async {
    final l10n = AppLocalizations.of(context)!;
    final appVersion = await VersionService().getAppVersion();
    final client = McpClient(
      config: config,
      timeout: const Duration(seconds: 10),
      clientVersion: appVersion.isNotEmpty
          ? appVersion
          : McpClient.defaultClientVersion,
    );
    String message;
    try {
      final tools = await client.initializeAndListTools();
      if (tools.isEmpty) {
        message = l10n.mcpNoToolsReturned;
      } else {
        final names = tools.take(8).map((t) => t.name).join(', ');
        message = '${l10n.mcpConnectedToolsCount(tools.length)}: $names';
      }
    } catch (error) {
      message = error.toString();
    } finally {
      await client.close();
    }
    if (!mounted) return;
    setState(() => _mcpStatusMessage = '${config.name}: $message');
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

  String _skillImportErrorText(Object error, AppLocalizations l10n) {
    if (error is SkillImportException) {
      switch (error.code) {
        case SkillImportErrorCode.missingSkillFile:
          return l10n.skillsImportMissingSkillFile;
        case SkillImportErrorCode.ambiguousSkillFile:
          return l10n.skillsImportAmbiguousSkillFile;
        case SkillImportErrorCode.tooLarge:
          return l10n.skillsImportTooLarge;
        case SkillImportErrorCode.unsafePath:
          return l10n.skillsImportUnsafePath;
        case SkillImportErrorCode.invalidFormat:
        case SkillImportErrorCode.duplicateSkill:
          return l10n.skillsImportInvalidFormat;
      }
    }
    return error.toString();
  }

  Future<void> _importSkill() async {
    if (_isImportingSkill) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isImportingSkill = true);
    try {
      final picked = await pickImportFile(
        allowedExtensions: const ['md', 'zip', 'skill'],
        dialogTitle: l10n.skillsImportAction,
      );
      if (picked == null || picked.path == null) return;

      final file = File(picked.path!);
      if (await file.length() > SkillParser.maxImportBytes) {
        throw const SkillImportException(
          'Skill package is too large',
          code: SkillImportErrorCode.tooLarge,
        );
      }
      final bytes = await file.readAsBytes();
      final fileName =
          picked.name.trim().isNotEmpty ? picked.name : p.basename(file.path);

      AgentSkill imported;
      try {
        imported = await _skillService.importFromBytes(
          bytes,
          fileName: fileName,
          overwrite: false,
        );
      } on SkillAlreadyExistsException catch (duplicate) {
        if (!mounted) return;
        final overwrite = await showSwiftAlertDialog<bool>(
          context: context,
          title: l10n.skillsOverwriteTitle,
          message: l10n.skillsOverwriteConfirm(duplicate.skillName),
          actions: [
            SwiftDialogAction(
              label: l10n.cancel,
              onPressed: () => Navigator.pop(context, false),
            ),
            SwiftDialogAction(
              label: l10n.skillsOverwriteAction,
              isDefault: true,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );
        if (overwrite != true || !mounted) return;
        imported = await _skillService.importFromBytes(
          bytes,
          fileName: fileName,
          overwrite: true,
        );
      }

      final updated = await _skillService.listSkills();
      if (!mounted) return;
      setState(() => _skills = updated);
      _showNotice(l10n.importSuccess, l10n.skillsImportSuccess(imported.name));
    } catch (error) {
      if (!mounted) return;
      _showNotice(
        l10n.skillsImportFailed,
        _skillImportErrorText(error, l10n),
      );
    } finally {
      if (mounted) {
        setState(() => _isImportingSkill = false);
      }
    }
  }

  Future<void> _toggleSkill(AgentSkill skill, bool enabled) async {
    await _skillService.setSkillEnabled(skill.id, enabled);
    final updated = await _skillService.listSkills();
    if (!mounted) return;
    setState(() => _skills = updated);
  }

  Future<bool> _deleteSkill(AgentSkill skill) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.skillsDeleteTitle,
      message: l10n.skillsDeleteConfirm(skill.name),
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
    if (confirmed != true) return false;

    await _skillService.deleteSkill(skill.id);
    final updated = await _skillService.listSkills();
    if (!mounted) return true;
    setState(() => _skills = updated);
    return true;
  }

  Future<void> _openSkillDetail(AgentSkill skill) async {
    await showSwiftModalWindow<void>(
      context: context,
      title: skill.name,
      maxWidth: 560,
      maxHeight: 620,
      showCloseButton: true,
      builder: (_) => _SkillDetailModal(
        skill: skill,
        skillService: _skillService,
        onDelete: () => _deleteSkill(skill),
      ),
    );
  }

  bool get _platformSupportsTools =>
      AIProviderFactory.supportsTools(_activePlatformType);

  Future<void> _openWebSearchConfigPicker(BuildContext context) async {
    final result = await showWebSearchConfigPicker(
      context,
      initialConfig: _webSearchConfig,
    );
    if (result == null || !mounted) return;
    setState(() => _webSearchConfig = result);
    await _settingsService.saveWebSearchConfig(result);
  }

  Future<void> _openImageGenerationTargetPicker(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    var selectedPlatformId = _imageGenerationPlatformId;
    var lowModeration = _gptImageLowModeration;
    final modelController = TextEditingController(text: _imageGenerationModel);
    final isWide = useWideLayout(MediaQuery.sizeOf(context));

    Widget buildBody(BuildContext modalContext, {required bool showHeader}) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          AIPlatform? selectedPlatform;
          for (final p in _configuredPlatforms) {
            if (p.id == selectedPlatformId) {
              selectedPlatform = p;
              break;
            }
          }
          final suggestedModels = selectedPlatform == null
              ? const <String>[]
              : [
                  ...selectedPlatform.availableModels.where(
                    isKnownImageGenerationModel,
                  ),
                  ...selectedPlatform.availableModels.where(
                    (m) => !isKnownImageGenerationModel(m),
                  ),
                ];

          Widget buildPlatformChip({
            required String label,
            required bool selected,
            required VoidCallback onTap,
          }) {
            final accent = SwiftColors.accent(context);
            return SwiftPressable(
              onPressed: onTap,
              radius: SwiftRadius.pill,
              pressedScale: 0.96,
              padding: EdgeInsets.zero,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: SwiftShape.decoration(
                  radius: SwiftRadius.pill,
                  color: selected
                      ? accent.withValues(alpha: 0.16)
                      : SwiftColors.fillSoft(context),
                  side: BorderSide(
                    color: selected
                        ? accent.withValues(alpha: 0.45)
                        : SwiftColors.hairline(context),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  label,
                  style: SwiftTypography.footnote(
                    context,
                    color: selected ? accent : SwiftColors.label(context),
                  ).copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    height: 1.2,
                  ),
                ),
              ),
            );
          }

          final bottomInset = showHeader
              ? MediaQuery.paddingOf(context).bottom
              : 0.0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showHeader)
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: SwiftColors.hairline(context),
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.imageGenerationSection,
                          style: SwiftTypography.headline(context),
                        ),
                      ),
                      SwiftButton(
                        icon: CupertinoIcons.xmark,
                        iconSize: 15,
                        compact: true,
                        style: SwiftButtonStyle.glass,
                        radius: SwiftRadius.pill,
                        onPressed: () => Navigator.of(modalContext).maybePop(),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.imageGenerationTargetTitle,
                        style: SwiftTypography.footnote(
                          context,
                          color: SwiftColors.labelSecondary(context),
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          buildPlatformChip(
                            label: l10n.imageGenerationTargetAuto,
                            selected: selectedPlatformId.isEmpty,
                            onTap: () {
                              setModalState(() {
                                selectedPlatformId = '';
                                modelController.clear();
                              });
                            },
                          ),
                          for (final platform in _configuredPlatforms)
                            buildPlatformChip(
                              label: platform.name,
                              selected: selectedPlatformId == platform.id,
                              onTap: () {
                                setModalState(() {
                                  selectedPlatformId = platform.id;
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CupertinoTextField(
                        controller: modelController,
                        placeholder: l10n.imageGenerationModelPlaceholder,
                        style: SwiftTypography.body(context).copyWith(
                          fontSize: 14.5,
                        ),
                        placeholderStyle: SwiftTypography.body(
                          context,
                          color: SwiftColors.labelTertiary(context),
                        ).copyWith(fontSize: 14),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(SwiftRadius.md),
                          color: SwiftColors.fillSoft(context),
                          border: Border.all(
                            color: SwiftColors.hairline(context),
                            width: 0.5,
                          ),
                        ),
                      ),
                      if (suggestedModels.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          constraints: const BoxConstraints(maxHeight: 168),
                          decoration: SwiftShape.decoration(
                            radius: SwiftRadius.md,
                            color: SwiftColors.surface(context),
                            side: BorderSide(
                              color: SwiftColors.hairline(context),
                              width: 0.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(SwiftRadius.md),
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: suggestedModels.length,
                              separatorBuilder: (_, _) => Container(
                                height: 0.5,
                                margin: const EdgeInsets.only(left: 12),
                                color: SwiftColors.hairline(context),
                              ),
                              itemBuilder: (context, index) {
                                final modelId = suggestedModels[index];
                                final isSelected =
                                    modelController.text.trim() == modelId;
                                return SwiftPressable(
                                  onPressed: () {
                                    setModalState(() {
                                      modelController.text = modelId;
                                    });
                                  },
                                  radius: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          modelId,
                                          style: SwiftTypography.body(context)
                                              .copyWith(fontSize: 14),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isSelected)
                                        Icon(
                                          CupertinoIcons.check_mark,
                                          size: 15,
                                          color: SwiftColors.accent(context),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Container(
                        decoration: SwiftShape.decoration(
                          radius: SwiftRadius.md,
                          color: SwiftColors.surface(context),
                          side: BorderSide(
                            color: SwiftColors.hairline(context),
                            width: 0.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(SwiftRadius.md),
                          child: SettingsSwitchTile(
                            title: l10n.gptImageLowModeration,
                            subtitle: l10n.gptImageLowModerationDesc,
                            value: lowModeration,
                            onChanged: (v) {
                              setModalState(() => lowModeration = v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomInset),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: SwiftColors.hairline(context),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SwiftButton(
                      label: l10n.cancel,
                      style: SwiftButtonStyle.glass,
                      onPressed: () => Navigator.of(modalContext).pop(),
                    ),
                    const SizedBox(width: 8),
                    SwiftButton(
                      label: l10n.save,
                      style: SwiftButtonStyle.tinted,
                      onPressed: () => Navigator.of(modalContext).pop((
                        platformId: selectedPlatformId,
                        model: modelController.text.trim(),
                        lowModeration: lowModeration,
                      )),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
    }

    final ({String platformId, String model, bool lowModeration})? result;
    if (isWide) {
      result = await showSwiftModalWindow(
        context: context,
        title: l10n.imageGenerationSection,
        maxWidth: 460,
        maxHeight: 460,
        builder: (modalContext) => buildBody(modalContext, showHeader: false),
      );
    } else {
      result = await showSwiftSheet(
        context: context,
        detents: const [SwiftSheetDetent.medium, SwiftSheetDetent.large],
        builder: (sheetContext) => buildBody(sheetContext, showHeader: true),
      );
    }
    modelController.dispose();

    if (result == null || !mounted) return;
    setState(() {
      _imageGenerationPlatformId = result!.platformId;
      _imageGenerationModel = result.model;
      _gptImageLowModeration = result.lowModeration;
    });
    await _settingsService.setImageGenerationPlatformId(result.platformId);
    await _settingsService.setImageGenerationModel(result.model);
    await _settingsService.setImageModeration(
      result.lowModeration ? 'low' : 'auto',
    );
  }

  Widget _disabledShellToolTile(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SwiftTypography.body(
                    context,
                    color: SwiftColors.labelSecondary(context),
                  ).copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    height: 1.32,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: SwiftTypography.footnote(context).copyWith(
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _memoryToolTile(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.label(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppTokens.labelSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SwiftBadge(label: l10n.memoryToolsAuto),
        ],
      ),
    );
  }

  Widget _buildMcpEditor(BuildContext context, {McpServerConfig? original}) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      padding: const EdgeInsets.all(12),
      decoration: SwiftShape.decoration(
        radius: 12,
        color: SwiftColors.fillSoft(context),
        side: BorderSide(color: SwiftColors.hairline(context), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwiftTextField(
            controller: _mcpNameController,
            placeholder: l10n.mcpServerName,
            radius: 10,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          ),
          const SizedBox(height: 8),
          SwiftTextField(
            controller: _mcpUrlController,
            placeholder: l10n.mcpServerUrl,
            keyboardType: TextInputType.url,
            radius: 10,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.mcpHeadersTitle,
                style: SwiftTypography.footnote(context).copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              SwiftButton(
                label: '+ ${l10n.addHeader}',
                compact: true,
                radius: SwiftRadius.pill,
                style: SwiftButtonStyle.tinted,
                fontSize: 12,
                onPressed: () {
                  setState(() => _headerDrafts.add(_HeaderDraft('', '')));
                },
              ),
            ],
          ),
          for (int i = 0; i < _headerDrafts.length; i++) ...[
            const SizedBox(height: 6),
            Row(
              key: ValueKey(_headerDrafts[i]),
              children: [
                Expanded(
                  child: SwiftTextField(
                    controller: _headerDrafts[i].keyController,
                    placeholder: l10n.headerKeyPlaceholder,
                    radius: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: SwiftTextField(
                    controller: _headerDrafts[i].valueController,
                    placeholder: l10n.headerValuePlaceholder,
                    radius: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                SwiftButton(
                  icon: CupertinoIcons.minus_circle,
                  iconSize: 17,
                  compact: true,
                  tintColor: SwiftColors.red(context),
                  onPressed: () {
                    late final _HeaderDraft removed;
                    setState(() {
                      removed = _headerDrafts.removeAt(i);
                    });
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      removed.dispose();
                    });
                  },
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (original != null)
                SwiftButton(
                  label: l10n.delete,
                  compact: true,
                  style: SwiftButtonStyle.destructive,
                  onPressed: () => _deleteServer(original),
                ),
              const Spacer(),
              SwiftButton(
                label: l10n.cancel,
                compact: true,
                tintColor: SwiftColors.labelSecondary(context),
                onPressed: _cancelEditServer,
              ),
              const SizedBox(width: 6),
              SwiftButton(
                label: l10n.save,
                compact: true,
                style: SwiftButtonStyle.filled,
                onPressed: () => _saveDraftServer(original: original),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return SettingsPageScaffold(
        title: l10n.toolManagement,
        previousPageTitle: widget.previousPageTitle,
        embedded: widget.embedded,
        child: const Center(child: SwiftLoadingIndicator()),
      );
    }

    final shellEnvironment =
        widget.shellEnvironmentOverride ?? ShellEnvironmentDetector.detectCached();
    final computerUseEnvironment =
        widget.computerUseEnvironmentOverride ??
        ComputerUseEnvironmentDetector.detectCached();

    return SettingsPageScaffold(
      title: l10n.toolManagement,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: ListView(
        children: [
          SettingsSection(
            title: l10n.memoryTools,
            children: [
              _memoryToolTile(
                context,
                title: l10n.memoryNoteToolName,
                subtitle: l10n.memoryNoteToolDesc,
              ),
              _memoryToolTile(
                context,
                title: l10n.memoryRecallToolName,
                subtitle: l10n.memoryRecallToolDesc,
              ),
            ],
          ),
          SettingsSection(
            title: l10n.promptTools,
            children: [
              SettingsSwitchTile(
                title: l10n.builtinWebSearch,
                value: _builtinWebSearch,
                subtitle: l10n.builtinWebSearchDesc,
                onSettingsPressed: () => _openWebSearchConfigPicker(context),
                onChanged: (v) async {
                  setState(() => _builtinWebSearch = v);
                  await _settingsService.setBuiltinWebSearchEnabled(v);
                },
              ),
              SettingsSwitchTile(
                title: l10n.builtinImageGeneration,
                value: _builtinImageGeneration,
                subtitle: l10n.builtinImageGenerationDesc,
                onSettingsPressed: () =>
                    _openImageGenerationTargetPicker(context),
                onChanged: (v) async {
                  setState(() => _builtinImageGeneration = v);
                  await _settingsService.setBuiltinImageGenerationEnabled(v);
                },
              ),
              if (shellEnvironment.isDesktop)
                shellEnvironment.isSupported
                    ? SettingsSwitchTile(
                        title: l10n.builtinShell,
                        value: _builtinShell,
                        subtitle: l10n.builtinShellDesc(
                          shellEnvironment.displaySummary,
                        ),
                        onChanged: (v) async {
                          setState(() => _builtinShell = v);
                          await _settingsService.setBuiltinShellEnabled(v);
                        },
                      )
                    : _disabledShellToolTile(
                        context,
                        title: l10n.builtinShell,
                        subtitle: l10n.builtinShellUnavailable,
                      ),
              if (computerUseEnvironment.isDesktop)
                computerUseEnvironment.isSupported
                    ? SettingsSwitchTile(
                        title: l10n.builtinComputerUse,
                        value: _builtinComputerUse,
                        subtitle: l10n.builtinComputerUseDesc(
                          computerUseEnvironment.backendDisplayName,
                        ),
                        onChanged: (v) async {
                          setState(() => _builtinComputerUse = v);
                          await _settingsService.setBuiltinComputerUseEnabled(
                            v,
                          );
                        },
                      )
                    : _disabledShellToolTile(
                        context,
                        title: l10n.builtinComputerUse,
                        subtitle: l10n.builtinComputerUseUnavailable,
                      ),
              SettingsSwitchTile(
                title: l10n.addTimeToPrompt,
                value: _addTimeToPrompt,
                subtitle: l10n.addTimeToPromptDesc,
                onChanged: (v) async {
                  setState(() => _addTimeToPrompt = v);
                  await _settingsService.setAddTimeToPrompt(v);
                },
              ),
              SettingsSwitchTile(
                title: l10n.builtinDateMath,
                value: _builtinDateMath,
                subtitle: l10n.builtinDateMathDesc,
                onChanged: (v) async {
                  setState(() => _builtinDateMath = v);
                  await _settingsService.setBuiltinDateMathEnabled(v);
                },
              ),
              SettingsSwitchTile(
                title: l10n.builtinLunarCalendar,
                value: _builtinLunarCalendar,
                subtitle: l10n.builtinLunarCalendarDesc,
                onChanged: (v) async {
                  setState(() => _builtinLunarCalendar = v);
                  await _settingsService.setBuiltinLunarCalendarEnabled(v);
                },
              ),
              SettingsSwitchTile(
                title: l10n.builtinCalculator,
                value: _builtinCalculator,
                subtitle: l10n.builtinCalculatorDesc,
                onChanged: (v) async {
                  setState(() => _builtinCalculator = v);
                  await _settingsService.setBuiltinCalculatorEnabled(v);
                },
              ),
              SettingsSwitchTile(
                title: l10n.builtinTextTools,
                value: _builtinTextTools,
                subtitle: l10n.builtinTextToolsDesc,
                onChanged: (v) async {
                  setState(() => _builtinTextTools = v);
                  await _settingsService.setBuiltinTextToolsEnabled(v);
                },
              ),
              SettingsSwitchTile(
                title: l10n.builtinUnitConvert,
                value: _builtinUnitConvert,
                subtitle: l10n.builtinUnitConvertDesc,
                onChanged: (v) async {
                  setState(() => _builtinUnitConvert = v);
                  await _settingsService.setBuiltinUnitConvertEnabled(v);
                },
              ),
              SettingsSwitchTile(
                title: l10n.builtinCurrencyConvert,
                value: _builtinCurrencyConvert,
                subtitle: l10n.builtinCurrencyConvertDesc,
                onChanged: (v) async {
                  setState(() => _builtinCurrencyConvert = v);
                  await _settingsService.setBuiltinCurrencyConvertEnabled(v);
                },
              ),
              SettingsSwitchTile(
                title: l10n.builtinUserProfile,
                value: _builtinUserProfile,
                subtitle: l10n.builtinUserProfileDesc,
                onChanged: (v) async {
                  setState(() => _builtinUserProfile = v);
                  await _settingsService.setBuiltinUserProfileEnabled(v);
                },
              ),
            ],
          ),
          SettingsSection(
            title: l10n.skillsSectionTitle,
            footer: _platformSupportsTools
                ? l10n.skillsSectionFooter
                : l10n.mcpPlatformUnsupported,
            children: [
              for (final skill in _skills)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openSkillDetail(skill),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      skill.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppTokens.label(context),
                                      ),
                                    ),
                                  ),
                                  if (skill.resourcePaths.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    SwiftBadge(
                                      label: l10n.skillsResourceCount(
                                        skill.resourcePaths.length,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (skill.description.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  skill.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.35,
                                    color: AppTokens.labelSecondary(context),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SwiftToggle(
                        value: skill.enabled,
                        onChanged: (value) => _toggleSkill(skill, value),
                      ),
                    ],
                  ),
                ),
              SwiftPressable(
                onPressed: _isImportingSkill ? null : _importSkill,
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
                      '+ ${l10n.skillsImportAction}',
                      style: SwiftTypography.body(
                        context,
                        color: _isImportingSkill
                            ? SwiftColors.labelTertiary(context)
                            : SwiftColors.accent(context),
                      ).copyWith(fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                    if (_isImportingSkill) ...[
                      const SizedBox(width: 8),
                      const SwiftLoadingIndicator(size: 14),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.mcpServers,
            footer: _mcpStatusMessage ??
                (_platformSupportsTools
                    ? l10n.mcpPlatformSupported
                    : l10n.mcpPlatformUnsupported),
            children: [
              for (final server in _servers) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _editingServerId == server.id
                                  ? _cancelEditServer()
                                  : _beginEditServer(server),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    server.name,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w500,
                                      color: AppTokens.label(context),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    server.url,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppTokens.labelSecondary(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SwiftButton(
                            label: l10n.mcpTestConnection,
                            compact: true,
                            style: SwiftButtonStyle.tinted,
                            fontSize: 12.5,
                            onPressed: () => _testConnection(server),
                          ),
                          const SizedBox(width: 8),
                          SwiftToggle(
                            value: server.enabled,
                            onChanged: (value) async {
                              final updated = _servers
                                  .map(
                                    (item) => item.id == server.id
                                        ? McpServerConfig(
                                            id: item.id,
                                            name: item.name,
                                            url: item.url,
                                            headers: item.headers,
                                            enabled: value,
                                          )
                                        : item,
                                  )
                                  .toList();
                              await _settingsService.saveMcpServers(updated);
                              if (!mounted) return;
                              setState(() => _servers = updated);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_editingServerId == server.id)
                  _buildMcpEditor(context, original: server),
              ],
              if (_isCreatingNew) _buildMcpEditor(context),
              SwiftPressable(
                onPressed: () => _beginEditServer(null),
                pressedScale: 0.992,
                radius: 0,
                enableHaptic: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '+ ${l10n.addMcpServer}',
                    style: SwiftTypography.body(
                      context,
                      color: SwiftColors.accent(context),
                    ).copyWith(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _HeaderDraft {
  final TextEditingController keyController;
  final TextEditingController valueController;

  _HeaderDraft(String key, String value)
      : keyController = TextEditingController(text: key),
        valueController = TextEditingController(text: value);

  void dispose() {
    keyController.dispose();
    valueController.dispose();
  }
}

class _SkillDetailModal extends StatefulWidget {
  const _SkillDetailModal({
    required this.skill,
    required this.skillService,
    required this.onDelete,
  });

  final AgentSkill skill;
  final SkillService skillService;
  final Future<bool> Function() onDelete;

  @override
  State<_SkillDetailModal> createState() => _SkillDetailModalState();
}

class _SkillDetailModalState extends State<_SkillDetailModal> {
  String? _selectedResource;
  String _content = '';
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadContent(null);
  }

  Future<void> _loadContent(String? resourcePath) async {
    setState(() {
      _selectedResource = resourcePath;
      _loading = true;
      _loadError = null;
    });
    try {
      final text = resourcePath == null
          ? await widget.skillService.readSkillMarkdown(widget.skill.id)
          : await widget.skillService.readSkillResource(
              widget.skill,
              resourcePath,
            );
      if (!mounted) return;
      setState(() {
        _content = text;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final skill = widget.skill;
    final metaSummary = [
      if (skill.metadata['version'] != null) 'v${skill.metadata['version']}',
      if (skill.metadata['author'] != null) skill.metadata['author']!,
      if (skill.metadata['license'] != null) skill.metadata['license']!,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (skill.description.isNotEmpty)
            Text(
              skill.description,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: AppTokens.labelSecondary(context),
              ),
            ),
          if (metaSummary.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              metaSummary,
              style: TextStyle(
                fontSize: 12,
                color: SwiftColors.labelTertiary(context),
              ),
            ),
          ],
          if (skill.resourcePaths.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              l10n.skillsDetailResources,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTokens.labelSecondary(context),
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SwiftButton(
                    label: SkillParser.skillFileName,
                    compact: true,
                    fontSize: 12.5,
                    style: _selectedResource == null
                        ? SwiftButtonStyle.filled
                        : SwiftButtonStyle.tinted,
                    onPressed: () => _loadContent(null),
                  ),
                  for (final res in skill.resourcePaths) ...[
                    const SizedBox(width: 6),
                    SwiftButton(
                      label: res,
                      compact: true,
                      fontSize: 12.5,
                      style: _selectedResource == res
                          ? SwiftButtonStyle.filled
                          : SwiftButtonStyle.tinted,
                      onPressed: () => _loadContent(res),
                    ),
                  ],
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Text(
              l10n.skillsDetailInstructions,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTokens.labelSecondary(context),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: SwiftCard(
              radius: 12,
              padding: const EdgeInsets.all(12),
              child: _loading
                  ? const Center(child: SwiftLoadingIndicator())
                  : _loadError != null
                      ? Center(
                          child: Text(
                            _loadError!,
                            style: TextStyle(
                              fontSize: 13,
                              color: SwiftColors.red(context),
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          child: Text(
                            _content,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.5,
                              color: AppTokens.label(context),
                            ),
                          ),
                        ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SwiftButton(
                label: l10n.delete,
                compact: true,
                style: SwiftButtonStyle.destructive,
                onPressed: () async {
                  final deleted = await widget.onDelete();
                  if (deleted && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
              const Spacer(),
              SwiftButton(
                label: l10n.ok,
                compact: true,
                style: SwiftButtonStyle.filled,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
