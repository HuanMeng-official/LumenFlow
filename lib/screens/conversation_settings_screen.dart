import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/settings_service.dart';
import '../widgets/settings/settings_input_tile.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';
import '../widgets/settings/settings_slider_tile.dart';
import '../widgets/settings/settings_switch_tile.dart';

/// 对话设置页面
///
/// 管理对话相关配置：
/// - 对话历史记录
/// - 对话标题自动生成
///
/// 设置更改实时保存，无需手动点击保存按钮
class ConversationSettingsScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;

  const ConversationSettingsScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
  });

  @override
  State<ConversationSettingsScreen> createState() =>
      _ConversationSettingsScreenState();
}

class _ConversationSettingsScreenState
    extends State<ConversationSettingsScreen> {
  final SettingsService _settingsService = SettingsService();
  final TextEditingController _historyContextLengthController =
      TextEditingController();
  bool _isLoading = true;
  bool _enableHistory = SettingsService.defaultEnableHistory;
  bool _memoryCompressionEnabled =
      SettingsService.defaultMemoryCompressionEnabled;
  bool _autoTitleEnabled = SettingsService.defaultAutoTitleEnabled;
  final ValueNotifier<double> _autoTitleRoundsNotifier = ValueNotifier<double>(
    SettingsService.defaultAutoTitleRounds.toDouble(),
  );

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
    final memoryCompressionEnabled =
        await _settingsService.getMemoryCompressionEnabled();

    if (!mounted) return;
    setState(() {
      _enableHistory = enableHistory;
      _memoryCompressionEnabled = memoryCompressionEnabled;
      _historyContextLengthController.text = historyContextLength.toString();
      _autoTitleEnabled = autoTitleEnabled;
      _autoTitleRoundsNotifier.value = autoTitleRounds.toDouble();
      _isLoading = false;
    });
  }

  /// 实时保存历史记录开关状态
  Future<void> _onEnableHistoryChanged(bool value) async {
    setState(() {
      _enableHistory = value;
    });
    await _settingsService.setEnableHistory(value);
  }

  /// 实时保存历史记录轮数
  Future<void> _onHistoryContextLengthChanged(String value) async {
    final parsed = int.tryParse(value);
    if (parsed != null && parsed >= 1) {
      await _settingsService.setHistoryContextLength(parsed);
    }
  }

  /// 实时保存记忆压缩开关。
  Future<void> _onMemoryCompressionChanged(bool value) async {
    setState(() {
      _memoryCompressionEnabled = value;
    });
    await _settingsService.setMemoryCompressionEnabled(value);
  }

  /// 实时保存自动标题开关状态
  Future<void> _onAutoTitleEnabledChanged(bool value) async {
    setState(() {
      _autoTitleEnabled = value;
    });
    await _settingsService.setAutoTitleEnabled(value);
  }

  /// 拖动自动标题生成轮数时仅局部刷新滑块，松手后持久化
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
        child: const Center(child: SwiftLoadingIndicator()),
      );
    }

    return SettingsPageScaffold(
      title: l10n.conversationAndMemory,
      previousPageTitle: widget.previousPageTitle,
      embeddedTitle: l10n.conversationAndMemory,
      embedded: widget.embedded,
      child: ListView(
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
                  keyboardType: TextInputType.number,
                  onChanged: _onHistoryContextLengthChanged,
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
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
