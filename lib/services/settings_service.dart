import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ai/mcp/mcp_models.dart';
import '../ai/providers/comfyui_image_client.dart';
import '../ai/tools/web_search_config.dart';
import '../models/active_platform_config.dart';
import '../models/ai_platform.dart';
import '../utils/app_theme.dart';
import 'secure_credential_store.dart';
import 'settings/settings_credential_migrator.dart';
import 'settings/settings_platform_store.dart';
import 'settings/settings_schema.dart';
import 'settings/settings_transfer_service.dart';

/// 应用设置的统一门面服务（保持对外 API 稳定，内部按职责拆分至 `lib/services/settings/`）。
///
/// 子模块结构：
/// - `SettingsKeys` / `SettingsDefaults` / `SettingsSchema`：键名、默认值与表驱动导入导出清单
/// - `SettingsCredentialMigrator`：明文凭据迁移至 `SecureCredentialStore` 与脱敏编解码
/// - `SettingsPlatformStore`：多平台与 MCP 持久化、串行写锁、活跃配置缓存与模型绑定校验
/// - `SettingsTransferService`：JSON 与 `.lumenflow` 口令加密归档的导入导出
class SettingsService {
  SettingsService({SecureCredentialStore? credentialStore})
    : _credentialStoreOverride = credentialStore;

  final SecureCredentialStore? _credentialStoreOverride;

  SecureCredentialStore get _credentialStore =>
      _credentialStoreOverride ?? SecureCredentialStore.instance;

  bool get _hasCredentialStoreOverride => _credentialStoreOverride != null;

  static const SettingsCredentialMigrator _migrator =
      SettingsCredentialMigrator();

  late final SettingsPlatformStore _platformStore = SettingsPlatformStore(
    credentialStore: _credentialStore,
    hasCredentialStoreOverride: _hasCredentialStoreOverride,
    migrator: _migrator,
  );

  late final SettingsTransferService _transferService = SettingsTransferService(
    credentialStore: _credentialStore,
    hasCredentialStoreOverride: _hasCredentialStoreOverride,
    migrator: _migrator,
    platformStore: _platformStore,
    autoExpandThinkingNotifier: autoExpandThinkingNotifier,
    setLegacyApiKey: setApiKey,
    setBuiltinWebSearchApiKey: setBuiltinWebSearchApiKey,
    saveWebSearchConfig: saveWebSearchConfig,
    saveComfyUiConfig: saveComfyUiConfig,
  );

  // 对外保留全部默认常量，确保调用方零破坏性变更。
  static const String defaultCustomSystemPrompt =
      SettingsDefaults.customSystemPrompt;
  static const String defaultApiType = SettingsDefaults.apiType;
  static const bool defaultDarkMode = SettingsDefaults.darkMode;
  static const bool defaultFollowSystemTheme =
      SettingsDefaults.followSystemTheme;
  static const String defaultAppTheme = SettingsDefaults.appTheme;
  static const String defaultAppAccentColor = SettingsDefaults.appAccentColor;
  static const bool defaultThinkingMode = SettingsDefaults.thinkingMode;
  static const bool defaultAutoExpandThinking =
      SettingsDefaults.autoExpandThinking;
  static const String defaultImageModeration = SettingsDefaults.imageModeration;
  static const bool defaultBuiltinImageGenerationEnabled =
      SettingsDefaults.builtinImageGenerationEnabled;
  static const String defaultImageGenerationPlatformId =
      SettingsDefaults.imageGenerationPlatformId;
  static const String defaultImageGenerationModel =
      SettingsDefaults.imageGenerationModel;
  static final ValueNotifier<bool> autoExpandThinkingNotifier =
      ValueNotifier<bool>(defaultAutoExpandThinking);
  static const bool defaultAutoTitleEnabled = SettingsDefaults.autoTitleEnabled;
  static const int defaultAutoTitleRounds = SettingsDefaults.autoTitleRounds;
  static const String defaultLocale = SettingsDefaults.locale;
  static const bool defaultNotificationEnabled =
      SettingsDefaults.notificationEnabled;
  static const bool defaultLiveUpdateEnabled =
      SettingsDefaults.liveUpdateEnabled;
  static const bool defaultPremiumLiquidGlassEnabled =
      SettingsDefaults.premiumLiquidGlassEnabled;
  static const String defaultBackgroundImagePath =
      SettingsDefaults.backgroundImagePath;
  static const double defaultBackgroundImageOpacity =
      SettingsDefaults.backgroundImageOpacity;
  static const bool defaultBackgroundImageEnabled =
      SettingsDefaults.backgroundImageEnabled;
  static const bool defaultAddTimeToPrompt = SettingsDefaults.addTimeToPrompt;
  static const bool defaultBuiltinCalculatorEnabled =
      SettingsDefaults.builtinCalculatorEnabled;
  static const bool defaultBuiltinTextToolsEnabled =
      SettingsDefaults.builtinTextToolsEnabled;
  static const bool defaultBuiltinDateMathEnabled =
      SettingsDefaults.builtinDateMathEnabled;
  static const bool defaultBuiltinUnitConvertEnabled =
      SettingsDefaults.builtinUnitConvertEnabled;
  static const bool defaultBuiltinCurrencyConvertEnabled =
      SettingsDefaults.builtinCurrencyConvertEnabled;
  static const bool defaultBuiltinLunarCalendarEnabled =
      SettingsDefaults.builtinLunarCalendarEnabled;
  static const bool defaultBuiltinUserProfileEnabled =
      SettingsDefaults.builtinUserProfileEnabled;
  static const bool defaultBuiltinWebSearchEnabled =
      SettingsDefaults.builtinWebSearchEnabled;
  static const String defaultBuiltinWebSearchApiKey =
      SettingsDefaults.builtinWebSearchApiKey;
  static const bool defaultBuiltinShellEnabled =
      SettingsDefaults.builtinShellEnabled;
  static const bool defaultBuiltinComputerUseEnabled =
      SettingsDefaults.builtinComputerUseEnabled;

  static const String defaultEndpoint = SettingsDefaults.endpoint;
  static const String defaultModel = SettingsDefaults.model;
  static const double defaultTemperature = SettingsDefaults.temperature;
  static const int defaultMaxTokens = SettingsDefaults.maxTokens;
  static const bool defaultEnableHistory = SettingsDefaults.enableHistory;
  static const int defaultHistoryContextLength =
      SettingsDefaults.historyContextLength;
  static const bool defaultMemoryCompressionEnabled =
      SettingsDefaults.memoryCompressionEnabled;
  static const bool defaultGlobalMemoryEnabled =
      SettingsDefaults.globalMemoryEnabled;
  static const String defaultVoiceDownloadSource =
      SettingsDefaults.voiceDownloadSource;
  static const double defaultVoiceTtsSpeed = SettingsDefaults.voiceTtsSpeed;
  static const int defaultVoiceTtsSpeakerId =
      SettingsDefaults.voiceTtsSpeakerId;
  static const int defaultVoiceTtsNumSteps = SettingsDefaults.voiceTtsNumSteps;
  static const bool defaultVoiceUseVad = SettingsDefaults.voiceUseVad;

  /// Clears the resolved active-platform snapshot and migration fast-path cache.
  @visibleForTesting
  static void clearActiveConfigCache() {
    SettingsPlatformStore.invalidateActiveConfig();
    SettingsCredentialMigrator.clearFastPathCache();
  }

  /// 判断平台在当前设备上是否可用（已配置 API Key，或为无需密钥的本地/自定义端点）。
  static bool isPlatformUsable(AIPlatform platform) =>
      SettingsPlatformStore.isPlatformUsable(platform);

  // 通用标量读写辅助
  Future<bool> _getBool(String key, bool defaultValue) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? defaultValue;
  }

  Future<void> _setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<int> _getInt(String key, int defaultValue) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key) ?? defaultValue;
  }

  Future<void> _setInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  Future<double> _getDouble(String key, double defaultValue) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key) ?? defaultValue;
  }

  Future<void> _setDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, value);
  }

  Future<String> _getString(String key, String defaultValue) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key) ?? defaultValue;
  }

  Future<void> _setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  // 凭据迁移与旧版基础端点设置
  Future<void> migrateCredentialsIfNeeded() => _migrator.migrateIfNeeded(
    store: _credentialStore,
    useFastPath: !_hasCredentialStoreOverride,
  );

  Future<String> getApiEndpoint() async =>
      (await getActivePlatformConfig()).endpoint;

  Future<void> setApiEndpoint(String endpoint) async {
    await _setString(SettingsKeys.apiEndpoint, endpoint);
    SettingsPlatformStore.invalidateActiveConfig();
  }

  Future<String> getApiKey() async => (await getActivePlatformConfig()).apiKey;

  Future<void> setApiKey(String apiKey) async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    await _credentialStore.update(
      (current) => current.copyWith(legacyApiKey: apiKey),
    );
    if (prefs.containsKey(SettingsKeys.apiKey)) {
      await prefs.remove(SettingsKeys.apiKey);
    }
    SettingsPlatformStore.invalidateActiveConfig();
  }

  Future<String> getModel() async => (await getActivePlatformConfig()).model;

  Future<void> setModel(String model) async {
    await _setString(SettingsKeys.model, model);
    SettingsPlatformStore.invalidateActiveConfig();
  }

  Future<String> getApiType() async =>
      (await getActivePlatformConfig()).apiType;

  Future<void> setApiType(String apiType) async {
    await _setString(SettingsKeys.apiType, apiType);
    SettingsPlatformStore.invalidateActiveConfig();
  }

  // 对话参数与记忆设置
  Future<double> getTemperature() =>
      _getDouble(SettingsKeys.temperature, defaultTemperature);

  Future<void> setTemperature(double temperature) =>
      _setDouble(SettingsKeys.temperature, temperature);

  Future<int> getMaxTokens() =>
      _getInt(SettingsKeys.maxTokens, defaultMaxTokens);

  Future<void> setMaxTokens(int maxTokens) =>
      _setInt(SettingsKeys.maxTokens, maxTokens);

  Future<bool> getEnableHistory() =>
      _getBool(SettingsKeys.enableHistory, defaultEnableHistory);

  Future<void> setEnableHistory(bool enableHistory) =>
      _setBool(SettingsKeys.enableHistory, enableHistory);

  Future<int> getHistoryContextLength() =>
      _getInt(SettingsKeys.historyContextLength, defaultHistoryContextLength);

  Future<void> setHistoryContextLength(int length) =>
      _setInt(SettingsKeys.historyContextLength, length);

  Future<bool> getMemoryCompressionEnabled() => _getBool(
    SettingsKeys.memoryCompressionEnabled,
    defaultMemoryCompressionEnabled,
  );

  Future<void> setMemoryCompressionEnabled(bool enabled) =>
      _setBool(SettingsKeys.memoryCompressionEnabled, enabled);

  Future<bool> getGlobalMemoryEnabled() =>
      _getBool(SettingsKeys.globalMemoryEnabled, defaultGlobalMemoryEnabled);

  Future<void> setGlobalMemoryEnabled(bool enabled) =>
      _setBool(SettingsKeys.globalMemoryEnabled, enabled);

  Future<String> getCustomSystemPrompt() =>
      _getString(SettingsKeys.customSystemPrompt, defaultCustomSystemPrompt);

  Future<void> setCustomSystemPrompt(String prompt) =>
      _setString(SettingsKeys.customSystemPrompt, prompt);

  Future<bool> getThinkingMode() =>
      _getBool(SettingsKeys.thinkingMode, defaultThinkingMode);

  Future<void> setThinkingMode(bool thinkingMode) =>
      _setBool(SettingsKeys.thinkingMode, thinkingMode);

  /// 是否在对话中默认展开思考过程与工具调用卡片。
  Future<bool> getAutoExpandThinking() async {
    final enabled = await _getBool(
      SettingsKeys.autoExpandThinking,
      defaultAutoExpandThinking,
    );
    if (autoExpandThinkingNotifier.value != enabled) {
      autoExpandThinkingNotifier.value = enabled;
    }
    return enabled;
  }

  Future<void> setAutoExpandThinking(bool enabled) async {
    await _setBool(SettingsKeys.autoExpandThinking, enabled);
    autoExpandThinkingNotifier.value = enabled;
  }

  Future<bool> getAutoTitleEnabled() =>
      _getBool(SettingsKeys.autoTitleEnabled, defaultAutoTitleEnabled);

  Future<void> setAutoTitleEnabled(bool enabled) =>
      _setBool(SettingsKeys.autoTitleEnabled, enabled);

  Future<int> getAutoTitleRounds() =>
      _getInt(SettingsKeys.autoTitleRounds, defaultAutoTitleRounds);

  Future<void> setAutoTitleRounds(int rounds) =>
      _setInt(SettingsKeys.autoTitleRounds, rounds);

  // 外观、语言与通知设置
  Future<bool> getDarkMode() =>
      _getBool(SettingsKeys.darkMode, defaultDarkMode);

  Future<void> setDarkMode(bool darkMode) =>
      _setBool(SettingsKeys.darkMode, darkMode);

  Future<bool> getFollowSystemTheme() =>
      _getBool(SettingsKeys.followSystemTheme, defaultFollowSystemTheme);

  Future<void> setFollowSystemTheme(bool followSystemTheme) =>
      _setBool(SettingsKeys.followSystemTheme, followSystemTheme);

  Future<String> getAppTheme() =>
      _getString(SettingsKeys.appTheme, defaultAppTheme);

  Future<void> setAppTheme(String appTheme) =>
      _setString(SettingsKeys.appTheme, appTheme);

  Future<String> getAppAccentColor() async {
    final prefs = await SharedPreferences.getInstance();
    return AppAccentColor.fromId(
      prefs.getString(SettingsKeys.appAccentColor),
    ).id;
  }

  Future<void> setAppAccentColor(String accentColor) async {
    final normalized = AppAccentColor.fromId(accentColor).id;
    await _setString(SettingsKeys.appAccentColor, normalized);
  }

  Future<String> getLocale() => _getString(SettingsKeys.locale, defaultLocale);

  Future<void> setLocale(String locale) =>
      _setString(SettingsKeys.locale, locale);

  Future<bool> getNotificationEnabled() =>
      _getBool(SettingsKeys.notificationEnabled, defaultNotificationEnabled);

  Future<void> setNotificationEnabled(bool enabled) =>
      _setBool(SettingsKeys.notificationEnabled, enabled);

  Future<bool> getLiveUpdateEnabled() =>
      _getBool(SettingsKeys.liveUpdateEnabled, defaultLiveUpdateEnabled);

  Future<void> setLiveUpdateEnabled(bool enabled) =>
      _setBool(SettingsKeys.liveUpdateEnabled, enabled);

  Future<bool> getPremiumLiquidGlassEnabled() => _getBool(
    SettingsKeys.premiumLiquidGlass,
    defaultPremiumLiquidGlassEnabled,
  );

  Future<void> setPremiumLiquidGlassEnabled(bool enabled) =>
      _setBool(SettingsKeys.premiumLiquidGlass, enabled);

  /// 读取本机缓存的自适应液态玻璃质量档位（7 天 TTL，避免每次冷启动重跑 3 秒测速）。
  Future<String?> getCachedAdaptiveGlassQuality({
    Duration maxAge = const Duration(days: 7),
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(SettingsKeys.adaptiveGlassQuality);
    final savedAt = prefs.getInt(SettingsKeys.adaptiveGlassQualitySavedAt);
    if (saved == null || savedAt == null) return null;
    final ageMs = DateTime.now().millisecondsSinceEpoch - savedAt;
    if (ageMs < 0 || ageMs >= maxAge.inMilliseconds) return null;
    return saved;
  }

  /// 缓存本机自适应液态玻璃质量判定结果。
  Future<void> saveCachedAdaptiveGlassQuality(String qualityName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(SettingsKeys.adaptiveGlassQuality, qualityName);
    await prefs.setInt(
      SettingsKeys.adaptiveGlassQualitySavedAt,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<String> getBackgroundImagePath() =>
      _getString(SettingsKeys.backgroundImagePath, defaultBackgroundImagePath);

  Future<void> setBackgroundImagePath(String path) =>
      _setString(SettingsKeys.backgroundImagePath, path);

  Future<double> getBackgroundImageOpacity() => _getDouble(
    SettingsKeys.backgroundImageOpacity,
    defaultBackgroundImageOpacity,
  );

  Future<void> setBackgroundImageOpacity(double opacity) =>
      _setDouble(SettingsKeys.backgroundImageOpacity, opacity);

  Future<bool> getBackgroundImageEnabled() => _getBool(
    SettingsKeys.backgroundImageEnabled,
    defaultBackgroundImageEnabled,
  );

  Future<void> setBackgroundImageEnabled(bool enabled) =>
      _setBool(SettingsKeys.backgroundImageEnabled, enabled);

  // 图像生成与 ComfyUI 设置
  // GPT Image 系列生图审核力度（'auto' 或 'low'），仅对 gpt-image-* 生效。
  Future<String> getImageModeration() async {
    final raw = (await _getString(
      SettingsKeys.imageModeration,
      defaultImageModeration,
    )).trim().toLowerCase();
    return raw == 'low' ? 'low' : 'auto';
  }

  Future<void> setImageModeration(String value) async {
    final normalized = value.trim().toLowerCase() == 'low' ? 'low' : 'auto';
    await _setString(SettingsKeys.imageModeration, normalized);
  }

  Future<bool> getBuiltinImageGenerationEnabled() => _getBool(
    SettingsKeys.builtinImageGeneration,
    defaultBuiltinImageGenerationEnabled,
  );

  Future<void> setBuiltinImageGenerationEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinImageGeneration, enabled);

  Future<String> getImageGenerationPlatformId() => _getString(
    SettingsKeys.imageGenerationPlatformId,
    defaultImageGenerationPlatformId,
  );

  Future<void> setImageGenerationPlatformId(String platformId) =>
      _setString(SettingsKeys.imageGenerationPlatformId, platformId.trim());

  Future<String> getImageGenerationModel() => _getString(
    SettingsKeys.imageGenerationModel,
    defaultImageGenerationModel,
  );

  Future<void> setImageGenerationModel(String model) =>
      _setString(SettingsKeys.imageGenerationModel, model.trim());

  Future<ComfyUiConfig> getComfyUiConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return ComfyUiConfig.fromJsonString(
      prefs.getString(SettingsKeys.comfyUiConfig),
    );
  }

  Future<void> saveComfyUiConfig(ComfyUiConfig config) =>
      _setString(SettingsKeys.comfyUiConfig, config.toJsonString());

  // 内置工具与网页搜索配置
  Future<bool> getAddTimeToPrompt() =>
      _getBool(SettingsKeys.addTimeToPrompt, defaultAddTimeToPrompt);

  Future<void> setAddTimeToPrompt(bool enabled) =>
      _setBool(SettingsKeys.addTimeToPrompt, enabled);

  Future<bool> getBuiltinCalculatorEnabled() => _getBool(
    SettingsKeys.builtinCalculator,
    defaultBuiltinCalculatorEnabled,
  );

  Future<void> setBuiltinCalculatorEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinCalculator, enabled);

  Future<bool> getBuiltinTextToolsEnabled() =>
      _getBool(SettingsKeys.builtinTextTools, defaultBuiltinTextToolsEnabled);

  Future<void> setBuiltinTextToolsEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinTextTools, enabled);

  Future<bool> getBuiltinDateMathEnabled() =>
      _getBool(SettingsKeys.builtinDateMath, defaultBuiltinDateMathEnabled);

  Future<void> setBuiltinDateMathEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinDateMath, enabled);

  Future<bool> getBuiltinUnitConvertEnabled() => _getBool(
    SettingsKeys.builtinUnitConvert,
    defaultBuiltinUnitConvertEnabled,
  );

  Future<void> setBuiltinUnitConvertEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinUnitConvert, enabled);

  Future<bool> getBuiltinCurrencyConvertEnabled() => _getBool(
    SettingsKeys.builtinCurrencyConvert,
    defaultBuiltinCurrencyConvertEnabled,
  );

  Future<void> setBuiltinCurrencyConvertEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinCurrencyConvert, enabled);

  Future<bool> getBuiltinLunarCalendarEnabled() => _getBool(
    SettingsKeys.builtinLunarCalendar,
    defaultBuiltinLunarCalendarEnabled,
  );

  Future<void> setBuiltinLunarCalendarEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinLunarCalendar, enabled);

  Future<bool> getBuiltinUserProfileEnabled() => _getBool(
    SettingsKeys.builtinUserProfile,
    defaultBuiltinUserProfileEnabled,
  );

  Future<void> setBuiltinUserProfileEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinUserProfile, enabled);

  Future<bool> getBuiltinWebSearchEnabled() =>
      _getBool(SettingsKeys.builtinWebSearch, defaultBuiltinWebSearchEnabled);

  Future<void> setBuiltinWebSearchEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinWebSearch, enabled);

  Future<bool> getBuiltinShellEnabled() =>
      _getBool(SettingsKeys.builtinShell, defaultBuiltinShellEnabled);

  Future<void> setBuiltinShellEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinShell, enabled);

  Future<bool> getBuiltinComputerUseEnabled() => _getBool(
    SettingsKeys.builtinComputerUse,
    defaultBuiltinComputerUseEnabled,
  );

  Future<void> setBuiltinComputerUseEnabled(bool enabled) =>
      _setBool(SettingsKeys.builtinComputerUse, enabled);

  Future<String> getBuiltinWebSearchApiKey() async {
    await migrateCredentialsIfNeeded();
    final vault = await _credentialStore.load();
    return vault.webSearchApiKey.isNotEmpty
        ? vault.webSearchApiKey
        : defaultBuiltinWebSearchApiKey;
  }

  Future<void> setBuiltinWebSearchApiKey(String apiKey) async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    await _credentialStore.update(
      (current) => current.copyWith(webSearchApiKey: apiKey.trim()),
    );
    if (prefs.containsKey(SettingsKeys.builtinWebSearchApiKey)) {
      await prefs.remove(SettingsKeys.builtinWebSearchApiKey);
    }
  }

  Future<WebSearchConfig> getWebSearchConfig() async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final vault = await _credentialStore.load();
    return WebSearchConfig.fromJsonString(
      prefs.getString(SettingsKeys.webSearchConfig),
      secureApiKeys: vault.webSearchEngineApiKeys,
    );
  }

  Future<void> saveWebSearchConfig(WebSearchConfig config) {
    return SettingsPlatformStore.runSerializedMutation(() async {
      await migrateCredentialsIfNeeded();
      final prefs = await SharedPreferences.getInstance();
      final nextKeys = <String, String>{};
      for (final entry in config.apiKeys.entries) {
        final id = entry.key.trim().toLowerCase();
        final value = entry.value.trim();
        if (id.isNotEmpty && value.isNotEmpty) {
          nextKeys[id] = value;
        }
      }
      await _credentialStore.update(
        (current) => current.copyWith(
          webSearchEngineApiKeys: Map<String, String>.unmodifiable(nextKeys),
        ),
      );
      final sanitizedJson = config.toJsonString(includeSecrets: false);
      await prefs.setString(SettingsKeys.webSearchConfig, sanitizedJson);
      if (!_hasCredentialStoreOverride) {
        SettingsCredentialMigrator.markCleanWebSearchRaw(sanitizedJson);
      }
    });
  }

  // 多平台与 MCP 委派
  Future<ActivePlatformConfig> getActivePlatformConfig() =>
      _platformStore.getActivePlatformConfig();

  Future<ActivePlatformConfig> resolvePlatformConfig({
    String? platformId,
    String? model,
  }) => _platformStore.resolvePlatformConfig(
    platformId: platformId,
    model: model,
  );

  Future<({String platformId, String model})> sanitizeConversationModelBinding({
    required String platformId,
    required String model,
  }) => _platformStore.sanitizeConversationModelBinding(
    platformId: platformId,
    model: model,
  );

  Future<List<AIPlatform>> getPlatforms() => _platformStore.getPlatforms();

  Future<void> savePlatforms(List<AIPlatform> platforms) =>
      _platformStore.savePlatforms(platforms);

  Future<void> savePlatform(AIPlatform platform) =>
      _platformStore.savePlatform(platform);

  Future<AIPlatform> saveSinglePlatformConfig({
    required String type,
    required String endpoint,
    required String apiKey,
  }) => _platformStore.saveSinglePlatformConfig(
    type: type,
    endpoint: endpoint,
    apiKey: apiKey,
    setLegacyApiKey: setApiKey,
  );

  Future<void> deletePlatform(String platformId) =>
      _platformStore.deletePlatform(platformId);

  Future<String> getCurrentPlatformId() =>
      _platformStore.getCurrentPlatformId();

  Future<void> setCurrentPlatformId(String platformId) =>
      _platformStore.setCurrentPlatformId(platformId);

  Future<AIPlatform?> getCurrentPlatform() =>
      _platformStore.getCurrentPlatform();

  Future<AIPlatform?> getPlatformById(String platformId) =>
      _platformStore.getPlatformById(platformId);

  Future<void> updatePlatformModels(
    String platformId,
    List<String> models, {
    String? newDefaultModel,
  }) => _platformStore.updatePlatformModels(
    platformId,
    models,
    newDefaultModel: newDefaultModel,
  );

  Future<bool> hasConfiguredPlatform() =>
      _platformStore.hasConfiguredPlatform();

  Future<bool> isConfigured() => _platformStore.isConfigured();

  Future<void> migrateLegacySettings() =>
      _platformStore.migrateLegacySettings();

  Future<List<McpServerConfig>> getMcpServers() =>
      _platformStore.getMcpServers();

  Future<void> saveMcpServers(List<McpServerConfig> servers) =>
      _platformStore.saveMcpServers(servers);

  // 本地语音（ASR / TTS / VAD）设置
  Future<String> getVoiceDownloadSource() => _getString(
    SettingsKeys.voiceDownloadSource,
    defaultVoiceDownloadSource,
  );

  Future<void> setVoiceDownloadSource(String source) =>
      _setString(SettingsKeys.voiceDownloadSource, source);

  Future<double> getVoiceTtsSpeed() async {
    final value = await _getDouble(
      SettingsKeys.voiceTtsSpeed,
      defaultVoiceTtsSpeed,
    );
    return value.clamp(0.5, 2.0);
  }

  Future<void> setVoiceTtsSpeed(double speed) =>
      _setDouble(SettingsKeys.voiceTtsSpeed, speed.clamp(0.5, 2.0));

  Future<int> getVoiceTtsSpeakerId() async {
    final value = await _getInt(
      SettingsKeys.voiceTtsSpeakerId,
      defaultVoiceTtsSpeakerId,
    );
    return value.clamp(0, 9);
  }

  Future<void> setVoiceTtsSpeakerId(int speakerId) =>
      _setInt(SettingsKeys.voiceTtsSpeakerId, speakerId.clamp(0, 9));

  Future<int> getVoiceTtsNumSteps() async {
    final value = await _getInt(
      SettingsKeys.voiceTtsNumSteps,
      defaultVoiceTtsNumSteps,
    );
    return value.clamp(2, 20);
  }

  Future<void> setVoiceTtsNumSteps(int numSteps) =>
      _setInt(SettingsKeys.voiceTtsNumSteps, numSteps.clamp(2, 20));

  Future<bool> getVoiceUseVad() =>
      _getBool(SettingsKeys.voiceUseVad, defaultVoiceUseVad);

  Future<void> setVoiceUseVad(bool enabled) =>
      _setBool(SettingsKeys.voiceUseVad, enabled);

  // 设置导入 / 导出与加密归档委派
  Future<Map<String, dynamic>> exportSettingsToJson() =>
      _transferService.exportSettingsToJson();

  Future<List<int>> exportSettingsArchive({required String passphrase}) =>
      _transferService.exportSettingsArchive(passphrase: passphrase);

  Future<void> importSettingsFromJson(
    Map<String, dynamic> settings, {
    bool overwrite = true,
    String? allowedBackgroundsDir,
    bool clearMissingCollections = false,
  }) => _transferService.importSettingsFromJson(
    settings,
    overwrite: overwrite,
    allowedBackgroundsDir: allowedBackgroundsDir,
    clearMissingCollections: clearMissingCollections,
  );

  Future<void> importSettingsArchive(
    List<int> bytes, {
    String? passphrase,
  }) => _transferService.importSettingsArchive(bytes, passphrase: passphrase);
}
