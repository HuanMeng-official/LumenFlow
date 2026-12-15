import 'package:cupertino_ui/cupertino_ui.dart';

import '../ai/mcp/mcp_client.dart';
import '../ai/mcp/mcp_models.dart';
import '../ai/providers/ai_provider_factory.dart';
import '../ai/tools/builtin_web_search_tool.dart';
import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/settings_service.dart';
import '../services/version_service.dart';
import '../utils/app_theme.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';
import '../widgets/settings/settings_switch_tile.dart';

/// 工具与 MCP 管理页面（含自动记忆工具、7 项内置工具与结构化 MCP 服务器表单）。
class ToolManagementScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;

  const ToolManagementScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
  });

  @override
  State<ToolManagementScreen> createState() => _ToolManagementScreenState();
}

class _ToolManagementScreenState extends State<ToolManagementScreen> {
  final SettingsService _settingsService = SettingsService();
  bool _isLoading = true;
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
  String _webSearchApiKey = SettingsService.defaultBuiltinWebSearchApiKey;
  String _detectedDeepSeekPlatformKey = '';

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
    final webSearchApiKey = await _settingsService.getBuiltinWebSearchApiKey();
    final platforms = await _settingsService.getPlatforms();
    String detectedDeepSeekKey = '';
    for (final platform in platforms) {
      final isDeepSeek = platform.type.toLowerCase() == 'deepseek' ||
          platform.endpoint.toLowerCase().contains('api.deepseek.com');
      if (isDeepSeek && platform.apiKey.trim().isNotEmpty) {
        detectedDeepSeekKey = platform.apiKey.trim();
        break;
      }
    }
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
      _webSearchApiKey = webSearchApiKey;
      _detectedDeepSeekPlatformKey = detectedDeepSeekKey;
      _servers = servers;
      _activePlatformType = config.apiType;
      _isLoading = false;
    });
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

  bool get _platformSupportsTools =>
      AIProviderFactory.supportsTools(_activePlatformType);

  Future<void> _handleWebSearchToggle(bool value) async {
    if (value && _webSearchApiKey.trim().isEmpty) {
      await _openWebSearchConfig(enableAfterSave: true);
      return;
    }
    setState(() => _builtinWebSearch = value);
    await _settingsService.setBuiltinWebSearchEnabled(value);
  }

  Future<void> _openWebSearchConfig({bool enableAfterSave = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final savedKey = await showSwiftModalWindow<String>(
      context: context,
      title: l10n.webSearchConfigTitle,
      maxWidth: 460,
      maxHeight: 380,
      showCloseButton: true,
      builder: (_) => _WebSearchConfigModal(
        initialApiKey: _webSearchApiKey,
        suggestedPlatformKey: _detectedDeepSeekPlatformKey,
      ),
    );
    if (savedKey == null || !mounted) return;

    final trimmed = savedKey.trim();
    await _settingsService.setBuiltinWebSearchApiKey(trimmed);
    var nextEnabled = _builtinWebSearch;
    if (trimmed.isEmpty) {
      nextEnabled = false;
      await _settingsService.setBuiltinWebSearchEnabled(false);
    } else if (enableAfterSave) {
      nextEnabled = true;
      await _settingsService.setBuiltinWebSearchEnabled(true);
    }

    if (!mounted) return;
    setState(() {
      _webSearchApiKey = trimmed;
      _builtinWebSearch = nextEnabled;
    });
  }

  Widget _buildWebSearchTile(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasKey = _webSearchApiKey.trim().isNotEmpty;
    final statusColor =
        hasKey ? SwiftColors.green(context) : SwiftColors.labelSecondary(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _openWebSearchConfig,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.builtinWebSearch,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                      color: AppTokens.label(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.builtinWebSearchDesc,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppTokens.labelSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6.5,
                        height: 6.5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          hasKey
                              ? l10n.webSearchConfigured
                              : l10n.webSearchNotConfigured,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          SwiftButton(
            label: l10n.webSearchConfigureButton,
            compact: true,
            style: SwiftButtonStyle.tinted,
            fontSize: 12.5,
            onPressed: _openWebSearchConfig,
          ),
          const SizedBox(width: 8),
          SwiftToggle(
            value: _builtinWebSearch && hasKey,
            onChanged: _handleWebSearchToggle,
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
              _buildWebSearchTile(context),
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

class _WebSearchConfigModal extends StatefulWidget {
  final String initialApiKey;
  final String suggestedPlatformKey;

  const _WebSearchConfigModal({
    required this.initialApiKey,
    required this.suggestedPlatformKey,
  });

  @override
  State<_WebSearchConfigModal> createState() => _WebSearchConfigModalState();
}

class _WebSearchConfigModalState extends State<_WebSearchConfigModal> {
  late final TextEditingController _apiKeyController;
  bool _obscureText = true;
  bool _isTesting = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _apiKeyController = TextEditingController(text: widget.initialApiKey);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    final l10n = AppLocalizations.of(context)!;
    final key = _apiKeyController.text.trim();
    if (key.isEmpty) {
      setState(() {
        _statusMessage = l10n.webSearchApiKeyRequired;
        _statusIsError = true;
      });
      return;
    }

    setState(() {
      _isTesting = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    final client = DeepSeekSearchClient(
      apiKey: key,
      timeout: const Duration(seconds: 12),
    );
    try {
      final result = await client.search(query: 'DeepSeek', count: 1);
      final count = (result['count'] as int?) ?? 0;
      if (!mounted) return;
      setState(() {
        _isTesting = false;
        _statusMessage = l10n.webSearchTestSuccess(count);
        _statusIsError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isTesting = false;
        _statusMessage = e.toString();
        _statusIsError = true;
      });
    } finally {
      client.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canFillFromPlatform = widget.suggestedPlatformKey.isNotEmpty &&
        _apiKeyController.text.trim() != widget.suggestedPlatformKey;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.webSearchConfigDesc,
                    style: SwiftTypography.footnote(context).copyWith(
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.webSearchApiKeyLabel,
                          style: SwiftTypography.subheadline(
                            context,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (canFillFromPlatform)
                        SwiftButton(
                          label: l10n.webSearchFillFromPlatform,
                          compact: true,
                          radius: SwiftRadius.pill,
                          style: SwiftButtonStyle.tinted,
                          fontSize: 12,
                          onPressed: () {
                            setState(() {
                              _apiKeyController.text =
                                  widget.suggestedPlatformKey;
                              _statusMessage = null;
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwiftTextField(
                    controller: _apiKeyController,
                    placeholder: l10n.webSearchApiKeyPlaceholder,
                    obscureText: _obscureText,
                    maxLines: 1,
                    radius: 12,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    onChanged: (_) {
                      if (_statusMessage != null ||
                          widget.suggestedPlatformKey.isNotEmpty) {
                        setState(() => _statusMessage = null);
                      }
                    },
                    suffixIcon: Icon(
                      _obscureText
                          ? CupertinoIcons.eye
                          : CupertinoIcons.eye_slash,
                      size: 16,
                      color: SwiftColors.labelSecondary(context),
                    ),
                    onSuffixTap: () =>
                        setState(() => _obscureText = !_obscureText),
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: SwiftShape.decoration(
                        radius: 10,
                        color: (_statusIsError
                                ? SwiftColors.red(context)
                                : SwiftColors.green(context))
                            .withValues(alpha: 0.12),
                      ),
                      child: Text(
                        _statusMessage!,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: _statusIsError
                              ? SwiftColors.red(context)
                              : SwiftColors.green(context),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SwiftButton(
                label: _isTesting
                    ? l10n.webSearchTesting
                    : l10n.webSearchTestConnection,
                compact: true,
                style: SwiftButtonStyle.tinted,
                onPressed: _isTesting ? null : _testConnection,
              ),
              const Spacer(),
              SwiftButton(
                label: l10n.cancel,
                compact: true,
                tintColor: SwiftColors.labelSecondary(context),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: 8),
              SwiftButton(
                label: l10n.save,
                compact: true,
                style: SwiftButtonStyle.filled,
                onPressed: () =>
                    Navigator.of(context).pop(_apiKeyController.text.trim()),
              ),
            ],
          ),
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
