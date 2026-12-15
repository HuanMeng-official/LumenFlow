import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ai/mcp/mcp_models.dart';
import '../models/active_platform_config.dart';
import '../models/ai_platform.dart';
import '../utils/path_utils.dart';
import 'lumenflow_archive.dart';
import 'secure_credential_store.dart';
import 'version_service.dart';

class SettingsService {
  SettingsService({SecureCredentialStore? credentialStore})
    : _credentialStoreOverride = credentialStore;

  final SecureCredentialStore? _credentialStoreOverride;

  SecureCredentialStore get _credentialStore =>
      _credentialStoreOverride ?? SecureCredentialStore.instance;
  static const String _apiEndpointKey = 'api_endpoint';
  static const String _apiKeyKey = 'api_key';
  static const String _modelKey = 'model';
  static const String _temperatureKey = 'temperature';
  static const String _maxTokensKey = 'max_tokens';
  static const String _enableHistoryKey = 'enable_history';
  static const String _historyContextLengthKey = 'history_context_length';
  static const String _memoryCompressionEnabledKey =
      'memory_compression_enabled';
  static const String _globalMemoryEnabledKey = 'global_memory_enabled';
  static const String _customSystemPromptKey = 'custom_system_prompt';
  static const String _apiTypeKey = 'api_type';
  static const String _darkModeKey = 'dark_mode';
  static const String _followSystemThemeKey = 'follow_system_theme';
  static const String _appThemeKey = 'app_theme';
  static const String _thinkingModeKey = 'thinking_mode';
  static const String _autoTitleEnabledKey = 'auto_title_enabled';
  static const String _autoTitleRoundsKey = 'auto_title_rounds';
  static const String _localeKey = 'locale';
  static const String _notificationEnabledKey = 'notification_enabled';
  static const String _liveUpdateEnabledKey = 'live_update_enabled';
  static const String _premiumLiquidGlassKey = 'premium_liquid_glass_enabled';
  // 聊天背景设置相关的key
  static const String _backgroundImagePathKey = 'background_image_path';
  static const String _backgroundImageOpacityKey = 'background_image_opacity';
  static const String _backgroundImageEnabledKey = 'background_image_enabled';
  // 工具管理相关的key
  static const String _addTimeToPromptKey = 'add_time_to_prompt';
  static const String _builtinCalculatorKey = 'builtin_calculator_enabled';
  static const String _builtinTextToolsKey = 'builtin_text_tools_enabled';
  static const String _builtinDateMathKey = 'builtin_date_math_enabled';
  static const String _builtinUnitConvertKey =
      'builtin_unit_convert_enabled';
  static const String _builtinCurrencyConvertKey =
      'builtin_currency_convert_enabled';
  static const String _builtinLunarCalendarKey =
      'builtin_lunar_calendar_enabled';
  static const String _builtinUserProfileKey = 'builtin_user_profile_enabled';
  static const String _builtinWebSearchKey = 'builtin_web_search_enabled';
  static const String _builtinWebSearchApiKeyKey = 'builtin_web_search_api_key';
  // 多平台配置相关的key
  static const String _platformsKey = 'ai_platforms';
  static const String _currentPlatformIdKey = 'current_platform_id';
  static const String _mcpServersKey = 'mcp_servers';
  static const String defaultCustomSystemPrompt = '';
  static const String defaultApiType = 'openai';
  static const bool defaultDarkMode = false;
  static const bool defaultFollowSystemTheme = true;
  static const String defaultAppTheme = 'light';
  static const bool defaultThinkingMode = false;
  static const bool defaultAutoTitleEnabled = true;
  static const int defaultAutoTitleRounds = 3;
  static const String defaultLocale = 'zh';
  static const bool defaultNotificationEnabled = true;
  static const bool defaultLiveUpdateEnabled = true;
  static const bool defaultPremiumLiquidGlassEnabled = false;
  // 聊天背景设置默认值
  static const String defaultBackgroundImagePath = '';
  static const double defaultBackgroundImageOpacity = 0.15;
  static const bool defaultBackgroundImageEnabled = false;
  // 工具管理默认值
  static const bool defaultAddTimeToPrompt = true;
  static const bool defaultBuiltinCalculatorEnabled = true;
  static const bool defaultBuiltinTextToolsEnabled = true;
  static const bool defaultBuiltinDateMathEnabled = true;
  static const bool defaultBuiltinUnitConvertEnabled = true;
  static const bool defaultBuiltinCurrencyConvertEnabled = true;
  static const bool defaultBuiltinLunarCalendarEnabled = true;
  static const bool defaultBuiltinUserProfileEnabled = true;
  static const bool defaultBuiltinWebSearchEnabled = false;
  static const String defaultBuiltinWebSearchApiKey = '';

  static const String defaultEndpoint = 'https://api.openai.com/v1';
  static const String defaultModel = 'gpt-6.1-sol';
  static const double defaultTemperature = 0.7;
  static const int defaultMaxTokens = 8192;
  static const bool defaultEnableHistory = true;
  static const int defaultHistoryContextLength = 30;
  static const bool defaultMemoryCompressionEnabled = true;
  static const bool defaultGlobalMemoryEnabled = true;

  static ActivePlatformConfig? _cachedActiveConfig;
  static Future<ActivePlatformConfig>? _activeConfigFuture;
  static Future<void>? _migrationFuture;
  static String? _lastCleanPlatformsRaw;
  static String? _lastCleanMcpRaw;

  static void _invalidateActiveConfig() {
    _cachedActiveConfig = null;
    _activeConfigFuture = null;
  }

  /// Clears the resolved active-platform snapshot (tests and write paths).
  @visibleForTesting
  static void clearActiveConfigCache() {
    _invalidateActiveConfig();
    _lastCleanPlatformsRaw = null;
    _lastCleanMcpRaw = null;
  }

  /// 将旧版本保存在 `SharedPreferences` 中的明文凭据（平台 API Key、旧版 API Key、
  /// 联网搜索 API Key 与 MCP 请求头）迁移至系统级加密存储，并在加密写入成功后清除明文。
  ///
  /// 幂等且崩溃安全：若加密存储写入失败，不会清理 `SharedPreferences` 原值，避免密钥丢失。
  Future<void> migrateCredentialsIfNeeded() {
    if (_credentialStoreOverride != null) {
      return _performCredentialMigration(_credentialStoreOverride);
    }
    return _migrationFuture ??= _performCredentialMigration(
      _credentialStore,
    ).whenComplete(() {
      _migrationFuture = null;
    });
  }

  Future<void> _performCredentialMigration(SecureCredentialStore store) async {
    final prefs = await SharedPreferences.getInstance();
    final hasLegacyKeyEntry = prefs.containsKey(_apiKeyKey);
    final hasWebSearchKeyEntry = prefs.containsKey(_builtinWebSearchApiKeyKey);
    final platformsRaw = prefs.getString(_platformsKey);
    final mcpRaw = prefs.getString(_mcpServersKey);

    final useFastPath = _credentialStoreOverride == null;
    if (useFastPath &&
        !hasLegacyKeyEntry &&
        !hasWebSearchKeyEntry &&
        platformsRaw == _lastCleanPlatformsRaw &&
        mcpRaw == _lastCleanMcpRaw) {
      return;
    }

    final legacyPlain = hasLegacyKeyEntry
        ? (prefs.getString(_apiKeyKey) ?? '')
        : '';
    final webSearchPlain = hasWebSearchKeyEntry
        ? (prefs.getString(_builtinWebSearchApiKeyKey) ?? '').trim()
        : '';

    List<AIPlatform>? parsedPlatforms;
    var hasPlatformPlainSecrets = false;
    final platformSecretsToMigrate = <String, String>{};
    if (platformsRaw != null && platformsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(platformsRaw);
        if (decoded is List) {
          final platforms = decoded
              .map((e) => AIPlatform.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
          parsedPlatforms = platforms;
          for (final platform in platforms) {
            if (platform.apiKey.isNotEmpty) {
              hasPlatformPlainSecrets = true;
              platformSecretsToMigrate[platform.id] = platform.apiKey;
            }
          }
        }
      } catch (_) {
        // 损坏 JSON 保持原样，交由 _parsePlatforms 回退默认列表。
      }
    }

    List<McpServerConfig>? parsedMcpServers;
    var hasMcpPlainSecrets = false;
    final mcpHeadersToMigrate = <String, Map<String, String>>{};
    if (mcpRaw != null && mcpRaw.isNotEmpty) {
      final servers = _decodeMcpServersRaw(mcpRaw);
      parsedMcpServers = servers;
      for (final server in servers) {
        if (server.headers.isNotEmpty) {
          hasMcpPlainSecrets = true;
          mcpHeadersToMigrate[server.id] = Map<String, String>.unmodifiable(
            server.headers,
          );
        }
      }
    }

    final needsVaultWrite =
        legacyPlain.isNotEmpty ||
        webSearchPlain.isNotEmpty ||
        hasPlatformPlainSecrets ||
        hasMcpPlainSecrets;

    if (needsVaultWrite) {
      // 先写入系统级加密存储；只有成功写入后才清除 SharedPreferences 中的明文。
      await store.update((current) {
        final mergedPlatformKeys = Map<String, String>.from(
          current.platformApiKeys,
        );
        for (final entry in platformSecretsToMigrate.entries) {
          if ((mergedPlatformKeys[entry.key] ?? '').isEmpty) {
            mergedPlatformKeys[entry.key] = entry.value;
          }
        }

        final mergedMcpHeaders = Map<String, Map<String, String>>.from(
          current.mcpHeaders,
        );
        for (final entry in mcpHeadersToMigrate.entries) {
          if ((mergedMcpHeaders[entry.key] ?? const {}).isEmpty) {
            mergedMcpHeaders[entry.key] = entry.value;
          }
        }

        return current.copyWith(
          legacyApiKey: current.legacyApiKey.isNotEmpty
              ? current.legacyApiKey
              : legacyPlain,
          webSearchApiKey: current.webSearchApiKey.isNotEmpty
              ? current.webSearchApiKey
              : webSearchPlain,
          platformApiKeys: Map<String, String>.unmodifiable(mergedPlatformKeys),
          mcpHeaders: Map<String, Map<String, String>>.unmodifiable(
            mergedMcpHeaders,
          ),
        );
      });
    }

    if (hasLegacyKeyEntry) {
      await prefs.remove(_apiKeyKey);
    }
    if (hasWebSearchKeyEntry) {
      await prefs.remove(_builtinWebSearchApiKeyKey);
    }

    var finalPlatformsRaw = platformsRaw;
    if (hasPlatformPlainSecrets && parsedPlatforms != null) {
      finalPlatformsRaw = _encodeSanitizedPlatforms(parsedPlatforms);
      await prefs.setString(_platformsKey, finalPlatformsRaw);
    }

    var finalMcpRaw = mcpRaw;
    if (hasMcpPlainSecrets && parsedMcpServers != null) {
      finalMcpRaw = _encodeSanitizedMcpServers(parsedMcpServers);
      await prefs.setString(_mcpServersKey, finalMcpRaw);
    }

    if (useFastPath) {
      _lastCleanPlatformsRaw = finalPlatformsRaw;
      _lastCleanMcpRaw = finalMcpRaw;
    }
  }

  static String _encodeSanitizedPlatforms(List<AIPlatform> platforms) {
    return jsonEncode(
      platforms.map((platform) => platform.copyWith(apiKey: '').toJson()).toList(),
    );
  }

  static String _encodeSanitizedMcpServers(List<McpServerConfig> servers) {
    return jsonEncode(
      servers
          .map(
            (server) => McpServerConfig(
              id: server.id,
              name: server.name,
              url: server.url,
              headers: const {},
              enabled: server.enabled,
            ).toJson(),
          )
          .toList(),
    );
  }

  static List<McpServerConfig> _decodeMcpServersRaw(Object? raw) {
    if (raw == null) return const [];
    Object? decoded = raw;
    if (raw is String) {
      if (raw.isEmpty) return const [];
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        return const [];
      }
    }
    if (decoded is! List) return const [];

    final servers = <McpServerConfig>[];
    for (final item in decoded) {
      if (item is! Map) continue;
      try {
        servers.add(McpServerConfig.fromJson(item.cast<String, dynamic>()));
      } catch (_) {
        // Skip malformed entries.
      }
    }
    return servers;
  }

  Future<String> getApiEndpoint() async =>
      (await getActivePlatformConfig()).endpoint;

  Future<void> setApiEndpoint(String endpoint) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiEndpointKey, endpoint);
    _invalidateActiveConfig();
  }

  Future<String> getApiKey() async => (await getActivePlatformConfig()).apiKey;

  Future<void> setApiKey(String apiKey) async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    await _credentialStore.update(
      (current) => current.copyWith(legacyApiKey: apiKey),
    );
    if (prefs.containsKey(_apiKeyKey)) {
      await prefs.remove(_apiKeyKey);
    }
    _invalidateActiveConfig();
  }

  Future<String> getModel() async => (await getActivePlatformConfig()).model;

  Future<void> setModel(String model) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modelKey, model);
    _invalidateActiveConfig();
  }

  Future<double> getTemperature() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_temperatureKey) ?? defaultTemperature;
  }

  Future<void> setTemperature(double temperature) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_temperatureKey, temperature);
  }

  Future<int> getMaxTokens() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_maxTokensKey) ?? defaultMaxTokens;
  }

  Future<void> setMaxTokens(int maxTokens) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_maxTokensKey, maxTokens);
  }

  Future<bool> getEnableHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enableHistoryKey) ?? defaultEnableHistory;
  }

  Future<void> setEnableHistory(bool enableHistory) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enableHistoryKey, enableHistory);
  }

  Future<int> getHistoryContextLength() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_historyContextLengthKey) ??
        defaultHistoryContextLength;
  }

  Future<void> setHistoryContextLength(int length) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_historyContextLengthKey, length);
  }

  Future<bool> getMemoryCompressionEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_memoryCompressionEnabledKey) ??
        defaultMemoryCompressionEnabled;
  }

  Future<void> setMemoryCompressionEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_memoryCompressionEnabledKey, enabled);
  }

  Future<bool> getGlobalMemoryEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_globalMemoryEnabledKey) ??
        defaultGlobalMemoryEnabled;
  }

  Future<void> setGlobalMemoryEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_globalMemoryEnabledKey, enabled);
  }

  Future<String> getCustomSystemPrompt() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_customSystemPromptKey) ?? defaultCustomSystemPrompt;
  }

  Future<void> setCustomSystemPrompt(String prompt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_customSystemPromptKey, prompt);
  }

  Future<String> getApiType() async =>
      (await getActivePlatformConfig()).apiType;

  Future<void> setApiType(String apiType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiTypeKey, apiType);
    _invalidateActiveConfig();
  }

  /// Resolves the current platform (or legacy fallback) into one snapshot.
  Future<ActivePlatformConfig> getActivePlatformConfig() {
    final cached = _cachedActiveConfig;
    if (cached != null) return Future.value(cached);

    return _activeConfigFuture ??= _resolveActivePlatformConfig().then(
      (config) {
        _cachedActiveConfig = config;
        _activeConfigFuture = null;
        return config;
      },
      onError: (Object error, StackTrace stackTrace) {
        _activeConfigFuture = null;
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
  }

  /// 解析指定会话绑定的平台与模型配置；未绑定或绑定平台已被删除时安全回退到全局默认配置。
  Future<ActivePlatformConfig> resolvePlatformConfig({
    String? platformId,
    String? model,
  }) async {
    final normalizedPlatformId = platformId?.trim() ?? '';
    final normalizedModel = model?.trim() ?? '';
    if (normalizedPlatformId.isEmpty && normalizedModel.isEmpty) {
      return getActivePlatformConfig();
    }

    if (normalizedPlatformId.isNotEmpty) {
      final target = await getPlatformById(normalizedPlatformId);
      if (target == null) {
        // 绑定的平台已被删除，回退到全局默认平台及其默认模型，避免跨平台模型名不兼容。
        return getActivePlatformConfig();
      }
      final resolvedModel = normalizedModel.isNotEmpty
          ? normalizedModel
          : (target.defaultModel.isNotEmpty
                ? target.defaultModel
                : defaultModel);
      return ActivePlatformConfig(
        platform: target,
        endpoint: target.endpoint.isNotEmpty
            ? target.endpoint
            : defaultEndpoint,
        apiKey: target.apiKey,
        model: resolvedModel,
        apiType: target.type.isNotEmpty ? target.type : defaultApiType,
      );
    }

    final fallback = await getActivePlatformConfig();
    return ActivePlatformConfig(
      platform: fallback.platform,
      endpoint: fallback.endpoint,
      apiKey: fallback.apiKey,
      model: normalizedModel,
      apiType: fallback.apiType,
    );
  }

  Future<ActivePlatformConfig> _resolveActivePlatformConfig() async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final vault = await _credentialStore.load();
    final platforms = _hydratePlatforms(
      _parsePlatforms(prefs.getString(_platformsKey)),
      vault,
    );
    final currentId = prefs.getString(_currentPlatformIdKey) ?? 'openai';

    AIPlatform? selected;
    for (final platform in platforms) {
      if (platform.id == currentId) {
        selected = platform;
        break;
      }
    }
    if (selected == null) {
      final configured = platforms.where((platform) => platform.isConfigured);
      selected = configured.isNotEmpty
          ? configured.first
          : (platforms.isNotEmpty
                ? platforms.first
                : AIPlatform.createDefaultPlatform(defaultApiType));
    }
    final active = selected;

    // Legacy keys are a fallback only before a platform list is materialized.
    // Once it exists, the active platform is authoritative: clearing or
    // deleting a key must not resurrect an old legacy credential.
    if (!prefs.containsKey(_platformsKey)) {
      return ActivePlatformConfig(
        platform: active,
        endpoint: prefs.getString(_apiEndpointKey) ?? defaultEndpoint,
        apiKey: vault.legacyApiKey,
        model: prefs.getString(_modelKey) ?? defaultModel,
        apiType: prefs.getString(_apiTypeKey) ?? defaultApiType,
      );
    }

    return ActivePlatformConfig(
      platform: active,
      endpoint: active.endpoint.isNotEmpty ? active.endpoint : defaultEndpoint,
      apiKey: active.apiKey,
      model: active.defaultModel.isNotEmpty
          ? active.defaultModel
          : defaultModel,
      apiType: active.type.isNotEmpty ? active.type : defaultApiType,
    );
  }

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? defaultDarkMode;
  }

  Future<void> setDarkMode(bool darkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, darkMode);
  }

  Future<bool> getFollowSystemTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_followSystemThemeKey) ?? defaultFollowSystemTheme;
  }

  Future<void> setFollowSystemTheme(bool followSystemTheme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_followSystemThemeKey, followSystemTheme);
  }

  Future<String> getAppTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_appThemeKey) ?? defaultAppTheme;
  }

  Future<void> setAppTheme(String appTheme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appThemeKey, appTheme);
  }

  Future<bool> getThinkingMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_thinkingModeKey) ?? defaultThinkingMode;
  }

  Future<void> setThinkingMode(bool thinkingMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_thinkingModeKey, thinkingMode);
  }

  Future<bool> getAutoTitleEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoTitleEnabledKey) ?? defaultAutoTitleEnabled;
  }

  Future<void> setAutoTitleEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoTitleEnabledKey, enabled);
  }

  Future<int> getAutoTitleRounds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_autoTitleRoundsKey) ?? defaultAutoTitleRounds;
  }

  Future<void> setAutoTitleRounds(int rounds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_autoTitleRoundsKey, rounds);
  }

  Future<String> getLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localeKey) ?? defaultLocale;
  }

  Future<void> setLocale(String locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale);
  }

  Future<bool> getNotificationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationEnabledKey) ?? defaultNotificationEnabled;
  }

  Future<void> setNotificationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationEnabledKey, enabled);
  }

  Future<bool> getLiveUpdateEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_liveUpdateEnabledKey) ?? defaultLiveUpdateEnabled;
  }

  Future<void> setLiveUpdateEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_liveUpdateEnabledKey, enabled);
  }

  Future<bool> getPremiumLiquidGlassEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_premiumLiquidGlassKey) ??
        defaultPremiumLiquidGlassEnabled;
  }

  Future<void> setPremiumLiquidGlassEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumLiquidGlassKey, enabled);
  }

  Future<String> getBackgroundImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_backgroundImagePathKey) ??
        defaultBackgroundImagePath;
  }

  Future<void> setBackgroundImagePath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_backgroundImagePathKey, path);
  }

  Future<double> getBackgroundImageOpacity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_backgroundImageOpacityKey) ??
        defaultBackgroundImageOpacity;
  }

  Future<void> setBackgroundImageOpacity(double opacity) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_backgroundImageOpacityKey, opacity);
  }

  Future<bool> getBackgroundImageEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_backgroundImageEnabledKey) ??
        defaultBackgroundImageEnabled;
  }

  Future<void> setBackgroundImageEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_backgroundImageEnabledKey, enabled);
  }

  /// 是否启用内置时间工具（键名为兼容旧设置而保留）。
  Future<bool> getAddTimeToPrompt() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_addTimeToPromptKey) ?? defaultAddTimeToPrompt;
  }

  Future<void> setAddTimeToPrompt(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_addTimeToPromptKey, enabled);
  }

  /// 是否启用内置计算器工具。
  Future<bool> getBuiltinCalculatorEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinCalculatorKey) ??
        defaultBuiltinCalculatorEnabled;
  }

  Future<void> setBuiltinCalculatorEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinCalculatorKey, enabled);
  }

  /// 是否启用内置文本对比与统计工具。
  Future<bool> getBuiltinTextToolsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinTextToolsKey) ??
        defaultBuiltinTextToolsEnabled;
  }

  Future<void> setBuiltinTextToolsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinTextToolsKey, enabled);
  }

  /// 是否启用内置日期计算工具。
  Future<bool> getBuiltinDateMathEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinDateMathKey) ??
        defaultBuiltinDateMathEnabled;
  }

  Future<void> setBuiltinDateMathEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinDateMathKey, enabled);
  }

  /// 是否启用内置单位换算工具。
  Future<bool> getBuiltinUnitConvertEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinUnitConvertKey) ??
        defaultBuiltinUnitConvertEnabled;
  }

  Future<void> setBuiltinUnitConvertEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinUnitConvertKey, enabled);
  }

  /// 是否启用内置货币汇率换算工具（聚合银联 / Visa / Mastercard 每日汇率）。
  Future<bool> getBuiltinCurrencyConvertEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinCurrencyConvertKey) ??
        defaultBuiltinCurrencyConvertEnabled;
  }

  Future<void> setBuiltinCurrencyConvertEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinCurrencyConvertKey, enabled);
  }

  /// 是否启用内置农历换算工具。
  Future<bool> getBuiltinLunarCalendarEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinLunarCalendarKey) ??
        defaultBuiltinLunarCalendarEnabled;
  }

  Future<void> setBuiltinLunarCalendarEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinLunarCalendarKey, enabled);
  }

  /// 是否启用内置用户资料工具。
  Future<bool> getBuiltinUserProfileEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinUserProfileKey) ??
        defaultBuiltinUserProfileEnabled;
  }

  Future<void> setBuiltinUserProfileEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinUserProfileKey, enabled);
  }

  /// 是否启用内置网页搜索与抓取工具（DeepSeek Search & Fetch API）。
  Future<bool> getBuiltinWebSearchEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinWebSearchKey) ??
        defaultBuiltinWebSearchEnabled;
  }

  Future<void> setBuiltinWebSearchEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinWebSearchKey, enabled);
  }

  /// 内置网页搜索与抓取工具专用的 DeepSeek API Key。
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
    if (prefs.containsKey(_builtinWebSearchApiKeyKey)) {
      await prefs.remove(_builtinWebSearchApiKeyKey);
    }
  }

  /// 导出所有设置为JSON格式的Map
  /// 返回包含所有设置键值对的Map
  Future<Map<String, dynamic>> exportSettingsToJson() async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final vault = await _credentialStore.load();
    final Map<String, dynamic> settings = {};

    // 收集所有设置键值对
    settings[_apiEndpointKey] =
        prefs.getString(_apiEndpointKey) ?? defaultEndpoint;
    settings[_apiKeyKey] = vault.legacyApiKey;
    settings[_modelKey] = prefs.getString(_modelKey) ?? defaultModel;
    settings[_temperatureKey] =
        prefs.getDouble(_temperatureKey) ?? defaultTemperature;
    settings[_maxTokensKey] = prefs.getInt(_maxTokensKey) ?? defaultMaxTokens;
    settings[_enableHistoryKey] =
        prefs.getBool(_enableHistoryKey) ?? defaultEnableHistory;
    settings[_historyContextLengthKey] =
        prefs.getInt(_historyContextLengthKey) ?? defaultHistoryContextLength;
    settings[_memoryCompressionEnabledKey] =
        prefs.getBool(_memoryCompressionEnabledKey) ??
        defaultMemoryCompressionEnabled;
    settings[_globalMemoryEnabledKey] =
        prefs.getBool(_globalMemoryEnabledKey) ?? defaultGlobalMemoryEnabled;
    settings[_customSystemPromptKey] =
        prefs.getString(_customSystemPromptKey) ?? defaultCustomSystemPrompt;
    settings[_apiTypeKey] = prefs.getString(_apiTypeKey) ?? defaultApiType;
    settings[_darkModeKey] = prefs.getBool(_darkModeKey) ?? defaultDarkMode;
    settings[_followSystemThemeKey] =
        prefs.getBool(_followSystemThemeKey) ?? defaultFollowSystemTheme;
    settings[_appThemeKey] = prefs.getString(_appThemeKey) ?? defaultAppTheme;
    settings[_thinkingModeKey] =
        prefs.getBool(_thinkingModeKey) ?? defaultThinkingMode;
    settings[_autoTitleEnabledKey] =
        prefs.getBool(_autoTitleEnabledKey) ?? defaultAutoTitleEnabled;
    settings[_autoTitleRoundsKey] =
        prefs.getInt(_autoTitleRoundsKey) ?? defaultAutoTitleRounds;
    settings[_localeKey] = prefs.getString(_localeKey) ?? defaultLocale;
    settings[_notificationEnabledKey] =
        prefs.getBool(_notificationEnabledKey) ?? defaultNotificationEnabled;
    settings[_liveUpdateEnabledKey] =
        prefs.getBool(_liveUpdateEnabledKey) ?? defaultLiveUpdateEnabled;
    settings[_premiumLiquidGlassKey] =
        prefs.getBool(_premiumLiquidGlassKey) ??
        defaultPremiumLiquidGlassEnabled;
    settings[_addTimeToPromptKey] =
        prefs.getBool(_addTimeToPromptKey) ?? defaultAddTimeToPrompt;
    settings[_builtinCalculatorKey] =
        prefs.getBool(_builtinCalculatorKey) ?? defaultBuiltinCalculatorEnabled;
    settings[_builtinTextToolsKey] =
        prefs.getBool(_builtinTextToolsKey) ?? defaultBuiltinTextToolsEnabled;
    settings[_builtinDateMathKey] =
        prefs.getBool(_builtinDateMathKey) ?? defaultBuiltinDateMathEnabled;
    settings[_builtinUnitConvertKey] =
        prefs.getBool(_builtinUnitConvertKey) ??
        defaultBuiltinUnitConvertEnabled;
    settings[_builtinCurrencyConvertKey] =
        prefs.getBool(_builtinCurrencyConvertKey) ??
        defaultBuiltinCurrencyConvertEnabled;
    settings[_builtinLunarCalendarKey] =
        prefs.getBool(_builtinLunarCalendarKey) ??
        defaultBuiltinLunarCalendarEnabled;
    settings[_builtinUserProfileKey] =
        prefs.getBool(_builtinUserProfileKey) ??
        defaultBuiltinUserProfileEnabled;
    settings[_builtinWebSearchKey] =
        prefs.getBool(_builtinWebSearchKey) ?? defaultBuiltinWebSearchEnabled;
    settings[_builtinWebSearchApiKeyKey] = vault.webSearchApiKey.isNotEmpty
        ? vault.webSearchApiKey
        : defaultBuiltinWebSearchApiKey;
    settings[_backgroundImagePathKey] =
        prefs.getString(_backgroundImagePathKey) ?? defaultBackgroundImagePath;
    settings[_backgroundImageOpacityKey] =
        prefs.getDouble(_backgroundImageOpacityKey) ??
        defaultBackgroundImageOpacity;
    settings[_backgroundImageEnabledKey] =
        prefs.getBool(_backgroundImageEnabledKey) ??
        defaultBackgroundImageEnabled;

    // 导出平台设置与 MCP 服务器（重新注入安全存储中的凭据，供归档迁移使用）
    if (prefs.containsKey(_platformsKey)) {
      final hydratedPlatforms = _hydratePlatforms(
        _parsePlatforms(prefs.getString(_platformsKey)),
        vault,
      );
      settings[_platformsKey] = jsonEncode(
        hydratedPlatforms.map((p) => p.toJson()).toList(),
      );
    } else {
      settings[_platformsKey] = null;
    }
    settings[_currentPlatformIdKey] =
        prefs.getString(_currentPlatformIdKey) ?? 'openai';
    if (prefs.containsKey(_mcpServersKey)) {
      final hydratedMcp = _hydrateMcpServers(
        _decodeMcpServersRaw(prefs.getString(_mcpServersKey)),
        vault,
      );
      settings[_mcpServersKey] = jsonEncode(
        hydratedMcp.map((s) => s.toJson()).toList(),
      );
    } else {
      settings[_mcpServersKey] = null;
    }

    return settings;
  }

  /// 导出所有设置为 v2 `.lumenflow` ZIP 归档。
  Future<List<int>> exportSettingsArchive() async {
    final settings = await exportSettingsToJson();
    final versionInfo = await VersionService().getVersionInfo();
    final content = utf8.encode(jsonEncode(settings));

    final manifest = LumenflowManifest(
      type: LumenflowArchiveType.settings,
      created: DateTime.now().toUtc(),
      appVersion: versionInfo['version'] ?? 'unknown',
      title: 'LumenFlow Settings',
      language: 'und',
      containsSecrets: true,
      files: const [],
    );

    return LumenflowArchive.write(manifest, [
      LumenflowArchiveFile(
        path: 'settings/settings.json',
        role: 'settings',
        bytes: content,
      ),
    ]);
  }

  /// 从JSON Map导入设置
  /// [settings] 包含设置键值对的Map
  /// [overwrite] 是否覆盖现有设置，默认为true
  Future<void> importSettingsFromJson(
    Map<String, dynamic> settings, {
    bool overwrite = true,
    String? allowedBackgroundsDir,
    bool clearMissingCollections = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // 只导入存在的键值对
    if (settings.containsKey(_apiEndpointKey)) {
      await prefs.setString(
        _apiEndpointKey,
        settings[_apiEndpointKey] as String,
      );
    }
    if (settings.containsKey(_apiKeyKey)) {
      await setApiKey(settings[_apiKeyKey] as String);
    }
    if (settings.containsKey(_modelKey)) {
      await prefs.setString(_modelKey, settings[_modelKey] as String);
    }
    if (settings.containsKey(_temperatureKey)) {
      await prefs.setDouble(
        _temperatureKey,
        (settings[_temperatureKey] as num).toDouble(),
      );
    }
    if (settings.containsKey(_maxTokensKey)) {
      await prefs.setInt(_maxTokensKey, settings[_maxTokensKey] as int);
    }
    if (settings.containsKey(_enableHistoryKey)) {
      await prefs.setBool(
        _enableHistoryKey,
        settings[_enableHistoryKey] as bool,
      );
    }
    if (settings.containsKey(_historyContextLengthKey)) {
      await prefs.setInt(
        _historyContextLengthKey,
        settings[_historyContextLengthKey] as int,
      );
    }
    if (settings.containsKey(_memoryCompressionEnabledKey)) {
      await prefs.setBool(
        _memoryCompressionEnabledKey,
        settings[_memoryCompressionEnabledKey] as bool,
      );
    }
    if (settings.containsKey(_globalMemoryEnabledKey)) {
      await prefs.setBool(
        _globalMemoryEnabledKey,
        settings[_globalMemoryEnabledKey] as bool,
      );
    }
    if (settings.containsKey(_customSystemPromptKey)) {
      await prefs.setString(
        _customSystemPromptKey,
        settings[_customSystemPromptKey] as String,
      );
    }
    if (settings.containsKey(_apiTypeKey)) {
      await prefs.setString(_apiTypeKey, settings[_apiTypeKey] as String);
    }
    if (settings.containsKey(_darkModeKey)) {
      await prefs.setBool(_darkModeKey, settings[_darkModeKey] as bool);
    }
    if (settings.containsKey(_followSystemThemeKey)) {
      await prefs.setBool(
        _followSystemThemeKey,
        settings[_followSystemThemeKey] as bool,
      );
    }
    if (settings.containsKey(_appThemeKey)) {
      await prefs.setString(_appThemeKey, settings[_appThemeKey] as String);
    }
    if (settings.containsKey(_thinkingModeKey)) {
      await prefs.setBool(_thinkingModeKey, settings[_thinkingModeKey] as bool);
    }
    if (settings.containsKey(_autoTitleEnabledKey)) {
      await prefs.setBool(
        _autoTitleEnabledKey,
        settings[_autoTitleEnabledKey] as bool,
      );
    }
    if (settings.containsKey(_autoTitleRoundsKey)) {
      await prefs.setInt(
        _autoTitleRoundsKey,
        settings[_autoTitleRoundsKey] as int,
      );
    }
    if (settings.containsKey(_localeKey)) {
      await prefs.setString(_localeKey, settings[_localeKey] as String);
    }
    if (settings.containsKey(_notificationEnabledKey)) {
      await prefs.setBool(
        _notificationEnabledKey,
        settings[_notificationEnabledKey] as bool,
      );
    }
    if (settings.containsKey(_liveUpdateEnabledKey)) {
      await prefs.setBool(
        _liveUpdateEnabledKey,
        settings[_liveUpdateEnabledKey] as bool,
      );
    }
    if (settings.containsKey(_premiumLiquidGlassKey)) {
      await prefs.setBool(
        _premiumLiquidGlassKey,
        settings[_premiumLiquidGlassKey] as bool,
      );
    }
    if (settings.containsKey(_addTimeToPromptKey)) {
      await prefs.setBool(
        _addTimeToPromptKey,
        settings[_addTimeToPromptKey] as bool,
      );
    }
    if (settings.containsKey(_builtinCalculatorKey)) {
      await prefs.setBool(
        _builtinCalculatorKey,
        settings[_builtinCalculatorKey] as bool,
      );
    }
    if (settings.containsKey(_builtinTextToolsKey)) {
      await prefs.setBool(
        _builtinTextToolsKey,
        settings[_builtinTextToolsKey] as bool,
      );
    }
    if (settings.containsKey(_builtinDateMathKey)) {
      await prefs.setBool(
        _builtinDateMathKey,
        settings[_builtinDateMathKey] as bool,
      );
    }
    if (settings.containsKey(_builtinUserProfileKey)) {
      await prefs.setBool(
        _builtinUserProfileKey,
        settings[_builtinUserProfileKey] as bool,
      );
    }
    if (settings.containsKey(_builtinWebSearchKey)) {
      await prefs.setBool(
        _builtinWebSearchKey,
        settings[_builtinWebSearchKey] as bool,
      );
    }
    if (settings.containsKey(_builtinWebSearchApiKeyKey)) {
      await setBuiltinWebSearchApiKey(
        settings[_builtinWebSearchApiKeyKey] as String,
      );
    }
    if (settings.containsKey(_builtinUnitConvertKey)) {
      await prefs.setBool(
        _builtinUnitConvertKey,
        settings[_builtinUnitConvertKey] as bool,
      );
    }
    if (settings.containsKey(_builtinCurrencyConvertKey)) {
      await prefs.setBool(
        _builtinCurrencyConvertKey,
        settings[_builtinCurrencyConvertKey] as bool,
      );
    }
    if (settings.containsKey(_builtinLunarCalendarKey)) {
      await prefs.setBool(
        _builtinLunarCalendarKey,
        settings[_builtinLunarCalendarKey] as bool,
      );
    }
    if (settings.containsKey(_backgroundImagePathKey)) {
      final rawBgPath = settings[_backgroundImagePathKey] as String;
      var sanitizedBgPath = defaultBackgroundImagePath;
      if (rawBgPath.trim().isNotEmpty) {
        final bgDir =
            allowedBackgroundsDir ?? await PathUtils.getBackgroundsDirPath();
        if (await PathUtils.isPathWithinDirectory(rawBgPath, bgDir) &&
            await File(rawBgPath).exists()) {
          sanitizedBgPath = rawBgPath;
        }
      }
      await prefs.setString(_backgroundImagePathKey, sanitizedBgPath);
    }
    if (settings.containsKey(_backgroundImageOpacityKey)) {
      await prefs.setDouble(
        _backgroundImageOpacityKey,
        (settings[_backgroundImageOpacityKey] as num).toDouble(),
      );
    }
    if (settings.containsKey(_backgroundImageEnabledKey)) {
      await prefs.setBool(
        _backgroundImageEnabledKey,
        settings[_backgroundImageEnabledKey] as bool,
      );
    }

    // 导入平台设置（凭据进入加密存储，SharedPreferences 仅保留脱敏元数据）
    if (settings.containsKey(_platformsKey) &&
        settings[_platformsKey] != null) {
      final rawPlatforms = settings[_platformsKey];
      final platformsJson = rawPlatforms is String
          ? rawPlatforms
          : jsonEncode(rawPlatforms);
      await savePlatforms(_parsePlatforms(platformsJson));
    } else if (clearMissingCollections) {
      await savePlatforms(const []);
    }
    if (settings.containsKey(_currentPlatformIdKey) &&
        settings[_currentPlatformIdKey] is String) {
      await prefs.setString(
        _currentPlatformIdKey,
        settings[_currentPlatformIdKey] as String,
      );
    }
    if (settings.containsKey(_mcpServersKey) &&
        settings[_mcpServersKey] != null) {
      final importedServers = _decodeMcpServersRaw(settings[_mcpServersKey]);
      await saveMcpServers(importedServers);
    } else if (clearMissingCollections) {
      await saveMcpServers(const []);
    }

    _invalidateActiveConfig();
  }

  /// 从 v2 `.lumenflow` ZIP 归档导入设置。
  Future<void> importSettingsArchive(List<int> bytes) async {
    final archive = LumenflowArchive.read(bytes);
    if (archive.manifest.type != LumenflowArchiveType.settings) {
      throw const FormatException('Not a lumenflow settings archive');
    }

    final content = archive.files['settings/settings.json'];
    if (content == null) {
      throw const FormatException('Missing settings/settings.json');
    }

    final decoded = jsonDecode(utf8.decode(content));
    if (decoded is! Map) {
      throw const FormatException('Invalid settings/settings.json');
    }

    await importSettingsFromJson(decoded.cast<String, dynamic>());
  }

  /// 获取所有AI平台配置
  Future<List<AIPlatform>> getPlatforms() async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final vault = await _credentialStore.load();
    return _hydratePlatforms(
      _parsePlatforms(prefs.getString(_platformsKey)),
      vault,
    );
  }

  List<AIPlatform> _hydratePlatforms(
    List<AIPlatform> platforms,
    CredentialVault vault,
  ) {
    return platforms
        .map(
          (platform) => platform.copyWith(
            apiKey: vault.platformApiKeys[platform.id] ?? platform.apiKey,
          ),
        )
        .toList();
  }

  List<McpServerConfig> _hydrateMcpServers(
    List<McpServerConfig> servers,
    CredentialVault vault,
  ) {
    return servers
        .map((server) {
          final secureHeaders = vault.mcpHeaders[server.id];
          if (secureHeaders == null || secureHeaders.isEmpty) {
            return server;
          }
          return McpServerConfig(
            id: server.id,
            name: server.name,
            url: server.url,
            headers: Map<String, String>.from(secureHeaders),
            enabled: server.enabled,
          );
        })
        .toList();
  }

  List<AIPlatform> _parsePlatforms(String? platformsJson) {
    if (platformsJson == null || platformsJson.isEmpty) {
      // 如果没有保存的配置，返回默认平台列表
      return _getDefaultPlatforms();
    }

    try {
      final List<dynamic> decoded = jsonDecode(platformsJson);
      return decoded
          .map((e) => AIPlatform.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // 解析失败，返回默认列表
      return _getDefaultPlatforms();
    }
  }

  /// 保存所有AI平台配置（API Key 写入系统级加密存储，SharedPreferences 仅保存脱敏元数据）
  Future<void> savePlatforms(List<AIPlatform> platforms) async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final nextPlatformKeys = <String, String>{};
    for (final platform in platforms) {
      if (platform.apiKey.isNotEmpty) {
        nextPlatformKeys[platform.id] = platform.apiKey;
      }
    }
    await _credentialStore.update(
      (current) => current.copyWith(
        platformApiKeys: Map<String, String>.unmodifiable(nextPlatformKeys),
      ),
    );
    final sanitizedJson = _encodeSanitizedPlatforms(platforms);
    await prefs.setString(_platformsKey, sanitizedJson);
    if (_credentialStoreOverride == null) {
      _lastCleanPlatformsRaw = sanitizedJson;
    }
    _invalidateActiveConfig();
  }

  /// 添加或更新一个AI平台配置
  Future<void> savePlatform(AIPlatform platform) async {
    final platforms = await getPlatforms();
    final index = platforms.indexWhere((p) => p.id == platform.id);

    if (index >= 0) {
      // 更新现有平台
      platforms[index] = platform;
    } else {
      // 添加新平台
      platforms.add(platform);
    }

    await savePlatforms(platforms);
  }

  /// 保存单平台配置：更新同类型平台或创建新平台，并设为当前平台。
  Future<AIPlatform> saveSinglePlatformConfig({
    required String type,
    required String endpoint,
    required String apiKey,
  }) async {
    final platforms = await getPlatforms();
    final active = await getCurrentPlatform();

    int index = -1;
    if (active != null && active.type == type) {
      index = platforms.indexWhere((platform) => platform.id == active.id);
    }

    if (index < 0) {
      final matches = platforms
          .where((platform) => platform.type == type)
          .toList();
      if (matches.length == 1) {
        index = platforms.indexWhere(
          (platform) => platform.id == matches.single.id,
        );
      }
    }

    final base = index >= 0
        ? platforms[index]
        : AIPlatform.createDefaultPlatform(type)
              .copyWith(id: '${type}_${DateTime.now().millisecondsSinceEpoch}');
    final updated = base.copyWith(
      type: type,
      endpoint: endpoint,
      apiKey: apiKey,
    );

    if (index >= 0) {
      platforms[index] = updated;
    } else {
      platforms.add(updated);
    }

    await savePlatforms(platforms);
    await setCurrentPlatformId(updated.id);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiEndpointKey, endpoint);
    await setApiKey(apiKey);
    await prefs.setString(_apiTypeKey, type);
    _invalidateActiveConfig();

    return updated;
  }

  /// 删除一个AI平台配置
  Future<void> deletePlatform(String platformId) async {
    final platforms = await getPlatforms();
    platforms.removeWhere((p) => p.id == platformId);
    await savePlatforms(platforms);

    // 如果删除的是当前平台，优先切换到剩余平台中第一个已配置的平台
    final currentPlatformId = await getCurrentPlatformId();
    if (currentPlatformId == platformId) {
      final remainingPlatforms = await getPlatforms();
      if (remainingPlatforms.isNotEmpty) {
        final next = remainingPlatforms.firstWhere(
          (platform) => platform.isConfigured,
          orElse: () => remainingPlatforms.first,
        );
        await setCurrentPlatformId(next.id);
      }
    }
  }

  /// 获取当前选中的平台ID
  Future<String> getCurrentPlatformId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentPlatformIdKey) ?? 'openai';
  }

  /// 设置当前选中的平台ID
  Future<void> setCurrentPlatformId(String platformId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentPlatformIdKey, platformId);
    _invalidateActiveConfig();
  }

  /// 获取当前选中的平台配置
  Future<AIPlatform?> getCurrentPlatform() async {
    final platforms = await getPlatforms();
    final currentId = await getCurrentPlatformId();
    try {
      return platforms.firstWhere((p) => p.id == currentId);
    } catch (e) {
      // 如果找不到当前平台，返回第一个配置的平台
      if (platforms.isNotEmpty) {
        return platforms.first;
      }
      return null;
    }
  }

  /// 根据ID获取平台配置
  Future<AIPlatform?> getPlatformById(String platformId) async {
    final platforms = await getPlatforms();
    try {
      return platforms.firstWhere((p) => p.id == platformId);
    } catch (e) {
      return null;
    }
  }

  /// 更新平台的模型列表
  Future<void> updatePlatformModels(
    String platformId,
    List<String> models, {
    String? newDefaultModel,
  }) async {
    final platforms = await getPlatforms();
    final index = platforms.indexWhere((p) => p.id == platformId);

    if (index >= 0) {
      final platform = platforms[index];
      final updatedPlatform = platform.copyWith(
        availableModels: models,
        defaultModel: newDefaultModel ?? platform.defaultModel,
        lastModelUpdate: DateTime.now(),
      );
      platforms[index] = updatedPlatform;
      await savePlatforms(platforms);
    }
  }

  /// 检查是否有任何平台已配置
  Future<bool> hasConfiguredPlatform() async {
    final platforms = await getPlatforms();
    return platforms.any((p) => p.isConfigured);
  }

  /// 检查应用是否已配置。
  /// 只检查当前解析出的平台配置，而不是任意平台。
  Future<bool> isConfigured() async {
    return (await getActivePlatformConfig()).isConfigured;
  }

  /// 迁移旧版本配置到新版本的多平台配置。
  ///
  /// 只在没有任何已配置平台时执行，且只读取原始旧键，避免把已解析的
  /// 平台配置再写回平台列表。已有配置的平台永远不会被覆盖。
  Future<void> migrateLegacySettings() async {
    final platforms = await getPlatforms();
    if (platforms.any((platform) => platform.isConfigured)) {
      return;
    }

    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final vault = await _credentialStore.load();
    final oldApiType = prefs.getString(_apiTypeKey) ?? defaultApiType;
    final oldEndpoint = prefs.getString(_apiEndpointKey) ?? defaultEndpoint;
    final oldApiKey = vault.legacyApiKey;
    final oldModel = prefs.getString(_modelKey) ?? defaultModel;

    if (oldApiKey.isEmpty) return;

    final index = platforms.indexWhere((p) => p.type == oldApiType);
    final base = index >= 0
        ? platforms[index]
        : AIPlatform.createDefaultPlatform(oldApiType);

    var updatedPlatform = base.copyWith(
      endpoint: oldEndpoint,
      apiKey: oldApiKey,
      defaultModel: oldModel,
    );

    if (!updatedPlatform.availableModels.contains(oldModel)) {
      updatedPlatform = updatedPlatform.copyWith(
        availableModels: [...updatedPlatform.availableModels, oldModel],
      );
    }

    if (index >= 0) {
      platforms[index] = updatedPlatform;
    } else {
      platforms.add(updatedPlatform);
    }

    await savePlatforms(platforms);
    await setCurrentPlatformId(updatedPlatform.id);
  }

  /// 获取已配置的 MCP 服务器。
  Future<List<McpServerConfig>> getMcpServers() async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mcpServersKey);
    if (raw == null || raw.isEmpty) return const [];

    final vault = await _credentialStore.load();
    return _hydrateMcpServers(_decodeMcpServersRaw(raw), vault);
  }

  /// 保存 MCP 服务器配置（自定义 Headers 写入系统级加密存储，SharedPreferences 仅保存脱敏元数据）。
  Future<void> saveMcpServers(List<McpServerConfig> servers) async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final nextHeaders = <String, Map<String, String>>{};
    for (final server in servers) {
      if (server.headers.isNotEmpty) {
        nextHeaders[server.id] = Map<String, String>.unmodifiable(server.headers);
      }
    }
    await _credentialStore.update(
      (current) => current.copyWith(
        mcpHeaders: Map<String, Map<String, String>>.unmodifiable(nextHeaders),
      ),
    );
    final sanitizedJson = _encodeSanitizedMcpServers(servers);
    await prefs.setString(_mcpServersKey, sanitizedJson);
    if (_credentialStoreOverride == null) {
      _lastCleanMcpRaw = sanitizedJson;
    }
  }

  /// 获取默认平台列表
  List<AIPlatform> _getDefaultPlatforms() {
    return [
      AIPlatform.createDefaultPlatform('openai'),
      AIPlatform.createDefaultPlatform('gemini'),
      AIPlatform.createDefaultPlatform('claude'),
      AIPlatform.createDefaultPlatform('grok'),
      AIPlatform.createDefaultPlatform('deepseek'),
      AIPlatform.createDefaultPlatform('kimi'),
      AIPlatform.createDefaultPlatform('zhipu'),
      AIPlatform.createDefaultPlatform('minimax'),
      AIPlatform.createDefaultPlatform('xiaomimimo'),
      AIPlatform.createDefaultPlatform('siliconflow'),
      AIPlatform.createDefaultPlatform('openrouter'),
      AIPlatform.createDefaultPlatform('lmstudio'),
      AIPlatform.createDefaultPlatform('other'),
    ];
  }
}
