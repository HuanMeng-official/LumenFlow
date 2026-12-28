import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/global_memory_service.dart';
import '../services/settings_service.dart';
import '../widgets/settings/settings_action_tile.dart';
import '../widgets/settings/settings_detail_nav_scope.dart';
import '../widgets/settings/settings_input_tile.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';
import '../widgets/settings/settings_slider_tile.dart';
import '../widgets/settings/settings_switch_tile.dart';
import 'global_memory_screen.dart';

/// 对话设置页面
///
/// 管理对话相关配置：
/// 1. 对话历史记录
/// 2. 对话标题自动生成
///
/// 设置更改实时保存，无需手动点击保存按钮
class ConversationSettingsScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;
  final GlobalMemoryService? globalMemoryService;

  const ConversationSettingsScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
    this.globalMemoryService,
  });

  @override
  State<ConversationSettingsScreen> createState() =>
      _ConversationSettingsScreenState();
}

class _ConversationSettingsScreenState
    extends State<ConversationSettingsScreen> {
  final SettingsService _settingsService = SettingsService();
  late final GlobalMemoryService _globalMemoryService =
      widget.globalMemoryService ?? GlobalMemoryService();
  final TextEditingController _historyContextLengthController =
      TextEditingController();
  bool _isLoading = true;
  bool _enableHistory = SettingsService.defaultEnableHistory;
  bool _memoryCompressionEnabled =
      SettingsService.defaultMemoryCompressionEnabled;
  bool _globalMemoryEnabled = SettingsService.defaultGlobalMemoryEnabled;
  int _globalMemoryCount = 0;
  bool _autoTitleEnabled = SettingsService.defaultAutoTitleEnabled;
  bool _autoExpandThinking = SettingsService.defaultAutoExpandThinking;
  int _lastValidHistoryRounds = SettingsService.defaultHistoryContextLength;
  String? _historyRoundsError;
  final ValueNotifier<double> _autoTitleRoundsNotifier = ValueNotifier<double>(
    SettingsService.defaultAutoTitleRounds.toDouble(),
  );

  static const int _minHistoryRounds = 1;
  static const int _maxHistoryRounds = 200;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _historyContextLengthController.dispose();
    _autoTitleRoundsNotifier.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final enableHistory = await _settingsService.getEnableHistory();
    final historyContextLength = await _settingsService
        .getHistoryContextLength();
    final autoTitleEnabled = await _settingsService.getAutoTitleEnabled();
    final autoTitleRounds = await _settingsService.getAutoTitleRounds();
    final autoExpandThinking = await _settingsService.getAutoExpandThinking();
    final memoryCompressionEnabled =
        await _settingsService.getMemoryCompressionEnabled();
    final globalMemoryEnabled =
        await _settingsService.getGlobalMemoryEnabled();
    var globalMemoryCount = 0;
    try {
      globalMemoryCount = (await _globalMemoryService.loadAll()).length;
    } catch (_) {
      globalMemoryCount = 0;
    }

    if (!mounted) return;
    setState(() {
      _enableHistory = enableHistory;
      _memoryCompressionEnabled = memoryCompressionEnabled;
      _globalMemoryEnabled = globalMemoryEnabled;
      _globalMemoryCount = globalMemoryCount;
      _lastValidHistoryRounds = historyContextLength.clamp(
        _minHistoryRounds,
        _maxHistoryRounds,
      );
      _historyRoundsError = null;
      _historyContextLengthController.text = _lastValidHistoryRounds.toString();
      _autoTitleEnabled = autoTitleEnabled;
      _autoTitleRoundsNotifier.value = autoTitleRounds.toDouble();
      _autoExpandThinking = autoExpandThinking;
      _isLoading = false;
    });
  }

  // 实时保存历史记录开关状态
  Future<void> _onEnableHistoryChanged(bool value) async {
    setState(() {
      _enableHistory = value;
    });
    await _settingsService.setEnableHistory(value);
  }

  // 实时保存历史记录轮数并校验有效范围
  void _onHistoryContextLengthChanged(String value) {
    final l10n = AppLocalizations.of(context)!;
    final parsed = int.tryParse(value.trim());
    if (parsed != null &&
        parsed >= _minHistoryRounds &&
        parsed <= _maxHistoryRounds) {
      _lastValidHistoryRounds = parsed;
      if (_historyRoundsError != null) {
        setState(() => _historyRoundsError = null);
      }
      unawaited(_settingsService.setHistoryContextLength(parsed));
    } else {
      final hint = l10n.historyRoundsRangeHint(
        _minHistoryRounds,
        _maxHistoryRounds,
      );
      if (_historyRoundsError != hint) {
        setState(() => _historyRoundsError = hint);
      }
    }
  }

  void _normalizeHistoryRoundsOnBlur() {
    final parsed = int.tryParse(_historyContextLengthController.text.trim());
    final resolved = parsed == null
        ? _lastValidHistoryRounds
        : parsed.clamp(_minHistoryRounds, _maxHistoryRounds);
    _lastValidHistoryRounds = resolved;
    _historyContextLengthController.text = resolved.toString();
    if (_historyRoundsError != null) {
      setState(() => _historyRoundsError = null);
    }
    unawaited(_settingsService.setHistoryContextLength(resolved));
  }

  Future<void> _resetConversationDefaults() async {
    final l10n = AppLocalizations.of(context)!;
    await _settingsService.setEnableHistory(
      SettingsService.defaultEnableHistory,
    );
    await _settingsService.setHistoryContextLength(
      SettingsService.defaultHistoryContextLength,
    );
    await _settingsService.setMemoryCompressionEnabled(
      SettingsService.defaultMemoryCompressionEnabled,
    );
    await _settingsService.setAutoTitleEnabled(
      SettingsService.defaultAutoTitleEnabled,
    );
    await _settingsService.setAutoTitleRounds(
      SettingsService.defaultAutoTitleRounds,
    );
    await _settingsService.setAutoExpandThinking(
      SettingsService.defaultAutoExpandThinking,
    );
    if (!mounted) return;
    setState(() {
      _enableHistory = SettingsService.defaultEnableHistory;
      _lastValidHistoryRounds = SettingsService.defaultHistoryContextLength;
      _historyRoundsError = null;
      _historyContextLengthController.text =
          SettingsService.defaultHistoryContextLength.toString();
      _memoryCompressionEnabled =
          SettingsService.defaultMemoryCompressionEnabled;
      _autoTitleEnabled = SettingsService.defaultAutoTitleEnabled;
      _autoTitleRoundsNotifier.value =
          SettingsService.defaultAutoTitleRounds.toDouble();
      _autoExpandThinking = SettingsService.defaultAutoExpandThinking;
    });
    showAppToast(
      context,
      message: l10n.resetToDefaultsSuccess,
      tone: AppToastTone.success,
    );
  }

  // 实时保存记忆压缩开关。
  Future<void> _onMemoryCompressionChanged(bool value) async {
    setState(() {
      _memoryCompressionEnabled = value;
    });
    await _settingsService.setMemoryCompressionEnabled(value);
  }

  // 实时保存跨对话全局记忆开关。
  Future<void> _onGlobalMemoryChanged(bool value) async {
    setState(() {
      _globalMemoryEnabled = value;
    });
    await _settingsService.setGlobalMemoryEnabled(value);
  }

  Future<void> _openGlobalMemoryManager() async {
    final l10n = AppLocalizations.of(context)!;
    final detailNav = SettingsDetailNavScope.maybeOf(context);
    if (widget.embedded && detailNav != null) {
      await detailNav.pushSubPage<void>(
        const GlobalMemoryScreen(embedded: true),
        parentTitle: l10n.conversationAndMemory,
      );
    } else if (widget.embedded) {
      await showAppModalWindow<void>(
        context: context,
        maxWidth: 720,
        maxHeight: 620,
        showCloseButton: true,
        builder: (_) => const GlobalMemoryScreen(embedded: true),
      );
    } else {
      await Navigator.push<void>(
        context,
        CupertinoPageRoute(
          builder: (_) => GlobalMemoryScreen(
            previousPageTitle: l10n.conversationAndMemory,
          ),
        ),
      );
    }
    try {
      final count = (await _globalMemoryService.loadAll()).length;
      if (mounted) {
        setState(() => _globalMemoryCount = count);
      }
    } catch (_) {
      // 忽略刷新异常
    }
  }

  // 实时保存默认展开思考过程开关状态
  Future<void> _onAutoExpandThinkingChanged(bool value) async {
    setState(() {
      _autoExpandThinking = value;
    });
    await _settingsService.setAutoExpandThinking(value);
  }

  // 实时保存自动标题开关状态
  Future<void> _onAutoTitleEnabledChanged(bool value) async {
    setState(() {
      _autoTitleEnabled = value;
    });
    await _settingsService.setAutoTitleEnabled(value);
  }

  // 拖动自动标题生成轮数时仅局部刷新滑块，松手后持久化
  void _onAutoTitleRoundsChanged(double value) {
    _autoTitleRoundsNotifier.value = value.roundToDouble();
  }

  Future<void> _onAutoTitleRoundsChangeEnd(double value) async {
    final rounded = value.round();
    _autoTitleRoundsNotifier.value = rounded.toDouble();
    await _settingsService.setAutoTitleRounds(rounded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return SettingsPageScaffold(
        title: l10n.conversationAndMemory,
        previousPageTitle: widget.previousPageTitle,
        embeddedTitle: l10n.conversationAndMemory,
        embedded: widget.embedded,
        child: const Center(child: AppLoadingIndicator()),
      );
    }

    return SettingsPageScaffold(
      title: l10n.conversationAndMemory,
      previousPageTitle: widget.previousPageTitle,
      embeddedTitle: l10n.conversationAndMemory,
      embedded: widget.embedded,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          SettingsSection(
            title: l10n.historyConversation,
            children: [
              SettingsSwitchTile(
                title: l10n.enableHistory,
                value: _enableHistory,
                subtitle: l10n.enableHistoryDesc,
                onChanged: _onEnableHistoryChanged,
              ),
              if (_enableHistory) ...[
                SettingsInputTile(
                  title: l10n.historyRounds,
                  controller: _historyContextLengthController,
                  placeholder: l10n.historyRoundsPlaceholder,
                  subtitle: l10n.historyRoundsDesc,
                  errorText: _historyRoundsError,
                  keyboardType: TextInputType.number,
                  onChanged: _onHistoryContextLengthChanged,
                  onSubmitted: (_) => _normalizeHistoryRoundsOnBlur(),
                  onFocusLost: _normalizeHistoryRoundsOnBlur,
                ),
                SettingsSwitchTile(
                  title: l10n.memoryCompression,
                  value: _memoryCompressionEnabled,
                  subtitle: l10n.memoryCompressionDesc,
                  onChanged: _onMemoryCompressionChanged,
                ),
              ],
            ],
          ),
          SettingsSection(
            title: l10n.globalMemorySection,
            children: [
              SettingsSwitchTile(
                title: l10n.enableGlobalMemory,
                value: _globalMemoryEnabled,
                subtitle: l10n.enableGlobalMemoryDesc,
                onChanged: _onGlobalMemoryChanged,
              ),
              SettingsActionTile(
                icon: CupertinoIcons.sparkles,
                title: l10n.manageGlobalMemory,
                subtitle: l10n.globalMemoryCount(_globalMemoryCount),
                onTap: _openGlobalMemoryManager,
              ),
            ],
          ),
          SettingsSection(
            title: l10n.conversationTitle,
            children: [
              SettingsSwitchTile(
                title: l10n.autoGenerateTitle,
                value: _autoTitleEnabled,
                subtitle: l10n.autoGenerateTitleDesc,
                onChanged: _onAutoTitleEnabledChanged,
              ),
              if (_autoTitleEnabled)
                ValueListenableBuilder<double>(
                  valueListenable: _autoTitleRoundsNotifier,
                  builder: (context, rounds, _) => SettingsSliderTile(
                    title: l10n.generateTiming,
                    value: rounds,
                    subtitle: l10n.generateTimingDesc,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    decimalPlaces: 0,
                    valueSuffix: ' ${l10n.rounds}',
                    showValueInRow: true,
                    onChanged: _onAutoTitleRoundsChanged,
                    onChangeEnd: _onAutoTitleRoundsChangeEnd,
                  ),
                ),
            ],
          ),
          SettingsSection(
            title: l10n.thinkingDisplaySection,
            children: [
              SettingsSwitchTile(
                title: l10n.autoExpandThinking,
                value: _autoExpandThinking,
                subtitle: l10n.autoExpandThinkingDesc,
                onChanged: _onAutoExpandThinkingChanged,
              ),
            ],
          ),
          SettingsSection(
            title: '',
            children: [
              SettingsActionTile(
                icon: CupertinoIcons.arrow_counterclockwise,
                title: l10n.resetToDefaults,
                onTap: _resetConversationDefaults,
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
