import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ai/mcp/mcp_models.dart';
import '../ai/providers/comfyui_image_client.dart';
import '../ai/tools/web_search_config.dart';
import '../models/active_platform_config.dart';
import '../models/ai_platform.dart';
import '../utils/app_theme.dart';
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
  static const String _appAccentColorKey = 'app_accent_color';
  static const String _thinkingModeKey = 'thinking_mode';
  static const String _autoExpandThinkingKey = 'auto_expand_thinking';
  static const String _imageModerationKey = 'image_moderation';
  static const String _builtinImageGenerationKey =
      'builtin_image_generation_enabled';
  static const String _imageGenerationPlatformIdKey =
      'image_generation_platform_id';
  static const String _imageGenerationModelKey = 'image_generation_model';
  static const String _comfyUiConfigKey = 'comfyui_image_config';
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
  static const String _webSearchConfigKey = 'web_search_config';
  static const String _builtinShellKey = 'builtin_shell_enabled';
  static const String _builtinComputerUseKey =
      'builtin_computer_use_enabled';
  // 多平台配置相关的key
  static const String _platformsKey = 'ai_platforms';
  static const String _currentPlatformIdKey = 'current_platform_id';
  static const String _mcpServersKey = 'mcp_servers';
  static const String defaultCustomSystemPrompt = '';
  static const String defaultApiType = 'openai';
  static const bool defaultDarkMode = false;
  static const bool defaultFollowSystemTheme = true;
  static const String defaultAppTheme = 'light';
  static const String defaultAppAccentColor = 'blue';
  static const bool defaultThinkingMode = false;
  static const bool defaultAutoExpandThinking = false;
  static const String defaultImageModeration = 'auto';
  static const bool defaultBuiltinImageGenerationEnabled = true;
  static const String defaultImageGenerationPlatformId = '';
  static const String defaultImageGenerationModel = '';
  static final ValueNotifier<bool> autoExpandThinkingNotifier =
      ValueNotifier<bool>(defaultAutoExpandThinking);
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
  static const bool defaultBuiltinWebSearchEnabled = true;
  static const String defaultBuiltinWebSearchApiKey = '';
  static const bool defaultBuiltinShellEnabled = true;
  static const bool defaultBuiltinComputerUseEnabled = true;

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
  static int _activeConfigGeneration = 0;
  static Future<void>? _migrationFuture;
  static Future<void>? _platformMutationTail;
  static String? _lastCleanPlatformsRaw;
  static String? _lastCleanMcpRaw;
  static String? _lastCleanWebSearchRaw;

  static void _invalidateActiveConfig() {
    _activeConfigGeneration++;
    _cachedActiveConfig = null;
    _activeConfigFuture = null;
  }

  static Future<T> _serializedPlatformMutation<T>(Future<T> Function() action) {
    final previous = _platformMutationTail;
    final completer = Completer<T>();

    Future<void> run() async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    }

    late final Future<void> tail;
    tail = (previous == null
            ? run()
            : previous.catchError((Object _) {}).then((_) => run()))
        .whenComplete(() {
          if (identical(_platformMutationTail, tail)) {
            _platformMutationTail = null;
          }
        });
    _platformMutationTail = tail;
    return completer.future;
  }

  /// Clears the resolved active-platform snapshot (tests and write paths).
  @visibleForTesting
  static void clearActiveConfigCache() {
    _invalidateActiveConfig();
    _lastCleanPlatformsRaw = null;
    _lastCleanMcpRaw = null;
  }

  /// 将旧版本保存在 SharedPreferences 中的明文凭据（平台 API Key、旧版 API Key、
  /// 联网搜索 API Key 与 MCP 请求头）迁移至系统级加密存储，并在加密写入成功后清除明文。
  ///
  /// 幂等且崩溃安全：若加密存储写入失败，不会清理 SharedPreferences 原值，避免密钥丢失。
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
    final webSearchRaw = prefs.getString(_webSearchConfigKey);

    final useFastPath = _credentialStoreOverride == null;
    if (useFastPath &&
        !hasLegacyKeyEntry &&
        !hasWebSearchKeyEntry &&
        platformsRaw == _lastCleanPlatformsRaw &&
        mcpRaw == _lastCleanMcpRaw &&
        webSearchRaw == _lastCleanWebSearchRaw) {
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

    WebSearchConfig? parsedWebSearchConfig;
    var hasWebSearchEnginePlainSecrets = false;
    final webSearchEngineKeysToMigrate = <String, String>{};
    if (webSearchRaw != null && webSearchRaw.isNotEmpty) {
      final config = WebSearchConfig.fromJsonString(webSearchRaw);
      parsedWebSearchConfig = config;
      for (final entry in config.apiKeys.entries) {
        final id = entry.key.trim().toLowerCase();
        final value = entry.value.trim();
        if (id.isNotEmpty && value.isNotEmpty) {
          hasWebSearchEnginePlainSecrets = true;
          webSearchEngineKeysToMigrate[id] = value;
        }
      }
    }

    final needsVaultWrite =
        legacyPlain.isNotEmpty ||
        webSearchPlain.isNotEmpty ||
        hasPlatformPlainSecrets ||
        hasMcpPlainSecrets ||
        hasWebSearchEnginePlainSecrets;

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

        final mergedWebSearchEngineKeys = Map<String, String>.from(
          current.webSearchEngineApiKeys,
        );
        for (final entry in webSearchEngineKeysToMigrate.entries) {
          if ((mergedWebSearchEngineKeys[entry.key] ?? '').isEmpty) {
            mergedWebSearchEngineKeys[entry.key] = entry.value;
          }
        }

        return current.copyWith(
          legacyApiKey: current.legacyApiKey.isNotEmpty
              ? current.legacyApiKey
              : legacyPlain,
          webSearchApiKey: current.webSearchApiKey.isNotEmpty
              ? current.webSearchApiKey
              : webSearchPlain,
          webSearchEngineApiKeys: Map<String, String>.unmodifiable(
            mergedWebSearchEngineKeys,
          ),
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

    var finalWebSearchRaw = webSearchRaw;
    if (hasWebSearchEnginePlainSecrets && parsedWebSearchConfig != null) {
      finalWebSearchRaw = parsedWebSearchConfig.toJsonString(
        includeSecrets: false,
      );
      await prefs.setString(_webSearchConfigKey, finalWebSearchRaw);
    }

    if (useFastPath) {
      _lastCleanPlatformsRaw = finalPlatformsRaw;
      _lastCleanMcpRaw = finalMcpRaw;
      _lastCleanWebSearchRaw = finalWebSearchRaw;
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
    if (_credentialStoreOverride != null) {
      return _resolveActivePlatformConfig();
    }
    final cached = _cachedActiveConfig;
    if (cached != null) return Future.value(cached);

    final existing = _activeConfigFuture;
    if (existing != null) return existing;

    final generation = _activeConfigGeneration;
    late final Future<ActivePlatformConfig> future;
    future = _resolveActivePlatformConfig().then(
      (config) {
        if (generation == _activeConfigGeneration) {
          _cachedActiveConfig = config;
        }
        if (identical(_activeConfigFuture, future)) {
          _activeConfigFuture = null;
        }
        return config;
      },
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_activeConfigFuture, future)) {
          _activeConfigFuture = null;
        }
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
    _activeConfigFuture = future;
    return future;
  }

  /// 判断平台在当前设备上是否可用（已配置 API Key，或为无需密钥的本地/自定义端点）。
  static bool isPlatformUsable(AIPlatform platform) {
    if (platform.isConfigured) return true;
    if (platform.type == 'lmstudio') return true;
    if (platform.type == 'other' &&
        platform.endpoint.trim().isNotEmpty &&
        !platform.endpoint.contains('YOUR_LLM_ADDRESS')) {
      return true;
    }
    return false;
  }

  /// 解析指定会话绑定的平台与模型配置；未绑定、绑定平台已被删除或当前设备未配置时安全回退到全局默认配置。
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
      if (target == null || !isPlatformUsable(target)) {
        /*
         * 绑定的平台已被删除，或跨设备导入/接力后当前设备未配置该平台：
         * 安全回退到当前设备的全局默认平台及其默认模型，避免输入框被禁用或发送失败。
         */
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

  /// 校验跨设备接力或导入会话所携带的平台/模型绑定在当前设备是否可用；
  /// 若目标平台在本机未配置或模型不兼容，自动回退为跟随本机全局默认或平台默认模型。
  Future<({String platformId, String model})> sanitizeConversationModelBinding({
    required String platformId,
    required String model,
  }) async {
    final normalizedPlatformId = platformId.trim();
    final normalizedModel = model.trim();
    if (normalizedPlatformId.isEmpty && normalizedModel.isEmpty) {
      return (platformId: '', model: '');
    }

    if (normalizedPlatformId.isNotEmpty) {
      final target = await getPlatformById(normalizedPlatformId);
      if (target == null || !isPlatformUsable(target)) {
        return (platformId: '', model: '');
      }
      if (normalizedModel.isEmpty) {
        return (platformId: target.id, model: '');
      }
      final modelCompatible =
          target.defaultModel == normalizedModel ||
          target.availableModels.contains(normalizedModel) ||
          (target.availableModels.isEmpty && target.defaultModel.isEmpty);
      return (
        platformId: target.id,
        model: modelCompatible ? normalizedModel : '',
      );
    }

    final active = await getActivePlatformConfig();
    final activePlatform = active.platform;
    final modelCompatible =
        active.model == normalizedModel ||
        activePlatform.defaultModel == normalizedModel ||
        activePlatform.availableModels.contains(normalizedModel);
    return (
      platformId: '',
      model: modelCompatible ? normalizedModel : '',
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

    /*
     * Legacy keys are a fallback only before a platform list is materialized.
     * Once it exists, the active platform is authoritative: clearing or
     * deleting a key must not resurrect an old legacy credential.
     */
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

  Future<String> getAppAccentColor() async {
    final prefs = await SharedPreferences.getInstance();
    return AppAccentColor.fromId(prefs.getString(_appAccentColorKey)).id;
  }

  Future<void> setAppAccentColor(String accentColor) async {
    final normalized = AppAccentColor.fromId(accentColor).id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appAccentColorKey, normalized);
  }

  Future<bool> getThinkingMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_thinkingModeKey) ?? defaultThinkingMode;
  }

  Future<void> setThinkingMode(bool thinkingMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_thinkingModeKey, thinkingMode);
  }

  /// 是否在对话中默认展开思考过程与工具调用卡片（默认关闭，以减少长思考时的页面渲染开销）。
  Future<bool> getAutoExpandThinking() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled =
        prefs.getBool(_autoExpandThinkingKey) ?? defaultAutoExpandThinking;
    if (autoExpandThinkingNotifier.value != enabled) {
      autoExpandThinkingNotifier.value = enabled;
    }
    return enabled;
  }

  Future<void> setAutoExpandThinking(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoExpandThinkingKey, enabled);
    autoExpandThinkingNotifier.value = enabled;
  }

  /// GPT Image 系列生图审核力度（'auto' 或 'low'），仅对 gpt-image-* 生效。
  Future<String> getImageModeration() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = (prefs.getString(_imageModerationKey) ?? defaultImageModeration)
        .trim()
        .toLowerCase();
    return raw == 'low' ? 'low' : 'auto';
  }

  Future<void> setImageModeration(String value) async {
    final normalized = value.trim().toLowerCase() == 'low' ? 'low' : 'auto';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_imageModerationKey, normalized);
  }

  /// 是否启用内置图像生成自动路由工具（默认开启，对话模型可按需自动调用生图模型）。
  Future<bool> getBuiltinImageGenerationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinImageGenerationKey) ??
        defaultBuiltinImageGenerationEnabled;
  }

  Future<void> setBuiltinImageGenerationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinImageGenerationKey, enabled);
  }

  /// 图像生成工具偏好的平台 ID（空字符串表示自动选择）。
  Future<String> getImageGenerationPlatformId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_imageGenerationPlatformIdKey) ??
        defaultImageGenerationPlatformId;
  }

  Future<void> setImageGenerationPlatformId(String platformId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_imageGenerationPlatformIdKey, platformId.trim());
  }

  /// 图像生成工具偏好的模型名称（空字符串表示自动选择）。
  Future<String> getImageGenerationModel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_imageGenerationModelKey) ??
        defaultImageGenerationModel;
  }

  Future<void> setImageGenerationModel(String model) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_imageGenerationModelKey, model.trim());
  }

  /// 读取 ComfyUI 图像生成配置。
  Future<ComfyUiConfig> getComfyUiConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return ComfyUiConfig.fromJsonString(prefs.getString(_comfyUiConfigKey));
  }

  /// 保存 ComfyUI 图像生成配置。
  Future<void> saveComfyUiConfig(ComfyUiConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_comfyUiConfigKey, config.toJsonString());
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

  /// 是否启用桌面端本地终端命令执行工具（默认开启，仅在桌面端且每次运行前经用户确认后生效）。
  Future<bool> getBuiltinShellEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinShellKey) ?? defaultBuiltinShellEnabled;
  }

  Future<void> setBuiltinShellEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinShellKey, enabled);
  }

  /// 是否启用桌面端 Computer Use（屏幕观察与键鼠控制，默认开启，仅在桌面端且经用户确认后生效）。
  Future<bool> getBuiltinComputerUseEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_builtinComputerUseKey) ??
        defaultBuiltinComputerUseEnabled;
  }

  Future<void> setBuiltinComputerUseEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_builtinComputerUseKey, enabled);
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

  /// 读取网页搜索多引擎配置（API Key 来自加密存储，其余元数据来自 SharedPreferences）。
  Future<WebSearchConfig> getWebSearchConfig() async {
    await migrateCredentialsIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final vault = await _credentialStore.load();
    return WebSearchConfig.fromJsonString(
      prefs.getString(_webSearchConfigKey),
      secureApiKeys: vault.webSearchEngineApiKeys,
    );
  }

  /// 保存网页搜索多引擎配置（API Key 写入系统级加密存储，SharedPreferences 仅保存脱敏元数据）。
  Future<void> saveWebSearchConfig(WebSearchConfig config) async {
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
    await prefs.setString(_webSearchConfigKey, sanitizedJson);
    if (_credentialStoreOverride == null) {
      _lastCleanWebSearchRaw = sanitizedJson;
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
    settings[_appAccentColorKey] = AppAccentColor.fromId(
      prefs.getString(_appAccentColorKey),
    ).id;
    settings[_thinkingModeKey] =
        prefs.getBool(_thinkingModeKey) ?? defaultThinkingMode;
    settings[_autoExpandThinkingKey] =
        prefs.getBool(_autoExpandThinkingKey) ?? defaultAutoExpandThinking;
    settings[_imageModerationKey] =
        (prefs.getString(_imageModerationKey) ?? defaultImageModeration) == 'low'
        ? 'low'
        : 'auto';
    settings[_builtinImageGenerationKey] =
        prefs.getBool(_builtinImageGenerationKey) ??
        defaultBuiltinImageGenerationEnabled;
    settings[_imageGenerationPlatformIdKey] =
        prefs.getString(_imageGenerationPlatformIdKey) ??
        defaultImageGenerationPlatformId;
    settings[_imageGenerationModelKey] =
        prefs.getString(_imageGenerationModelKey) ??
        defaultImageGenerationModel;
    final comfyUiConfig = ComfyUiConfig.fromJsonString(
      prefs.getString(_comfyUiConfigKey),
    );
    settings[_comfyUiConfigKey] = comfyUiConfig.toJsonString();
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
    settings[_builtinShellKey] =
        prefs.getBool(_builtinShellKey) ?? defaultBuiltinShellEnabled;
    settings[_builtinComputerUseKey] =
        prefs.getBool(_builtinComputerUseKey) ??
        defaultBuiltinComputerUseEnabled;
    settings[_builtinWebSearchApiKeyKey] = vault.webSearchApiKey.isNotEmpty
        ? vault.webSearchApiKey
        : defaultBuiltinWebSearchApiKey;
    final webSearchConfig = WebSearchConfig.fromJsonString(
      prefs.getString(_webSearchConfigKey),
      secureApiKeys: vault.webSearchEngineApiKeys,
    );
    settings[_webSearchConfigKey] = webSearchConfig.toJsonString(
      includeSecrets: true,
    );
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

  /// 导出所有设置为口令加密的 v2.1 .lumenflow ZIP 归档。
  Future<List<int>> exportSettingsArchive({
    required String passphrase,
  }) async {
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

    return LumenflowArchive.writeEncrypted(
      manifest,
      [
        LumenflowArchiveFile(
          path: 'settings/settings.json',
          role: 'settings',
          bytes: content,
        ),
      ],
      passphrase: passphrase,
    );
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
    await migrateCredentialsIfNeeded();
    final existingVault = await _credentialStore.load();

    bool canWrite(String key) => overwrite || !prefs.containsKey(key);

    Future<void> setStringIfValid(String key) async {
      final value = settings[key];
      if (value is String && canWrite(key)) {
        await prefs.setString(key, value);
      }
    }

    Future<void> setBoolIfValid(String key) async {
      final value = settings[key];
      if (value is bool && canWrite(key)) {
        await prefs.setBool(key, value);
      }
    }

    Future<void> setIntIfValid(String key) async {
      final value = settings[key];
      if (value is int && canWrite(key)) {
        await prefs.setInt(key, value);
      } else if (value is num && value.isFinite && canWrite(key)) {
        await prefs.setInt(key, value.toInt());
      }
    }

    Future<void> setDoubleIfValid(String key) async {
      final value = settings[key];
      if (value is num && value.isFinite && canWrite(key)) {
        await prefs.setDouble(key, value.toDouble());
      }
    }

    // 只导入存在且类型合法的键值对
    await setStringIfValid(_apiEndpointKey);
    if (settings[_apiKeyKey] is String &&
        (overwrite || existingVault.legacyApiKey.isEmpty)) {
      await setApiKey(settings[_apiKeyKey] as String);
    } else if (clearMissingCollections && settings[_apiKeyKey] == null) {
      await setApiKey('');
    }
    await setStringIfValid(_modelKey);
    await setDoubleIfValid(_temperatureKey);
    await setIntIfValid(_maxTokensKey);
    await setBoolIfValid(_enableHistoryKey);
    await setIntIfValid(_historyContextLengthKey);
    await setBoolIfValid(_memoryCompressionEnabledKey);
    await setBoolIfValid(_globalMemoryEnabledKey);
    await setStringIfValid(_customSystemPromptKey);
    await setStringIfValid(_apiTypeKey);
    await setBoolIfValid(_darkModeKey);
    await setBoolIfValid(_followSystemThemeKey);
    await setStringIfValid(_appThemeKey);
    final rawAccent = settings[_appAccentColorKey];
    if (rawAccent is String && canWrite(_appAccentColorKey)) {
      final preset = AppAccentColor.fromId(rawAccent);
      await prefs.setString(_appAccentColorKey, preset.id);
      appAccentColor.value = preset;
    }
    await setBoolIfValid(_thinkingModeKey);
    if (settings[_autoExpandThinkingKey] is bool &&
        canWrite(_autoExpandThinkingKey)) {
      final enabled = settings[_autoExpandThinkingKey] as bool;
      await prefs.setBool(_autoExpandThinkingKey, enabled);
      autoExpandThinkingNotifier.value = enabled;
    }
    if (settings[_imageModerationKey] is String &&
        canWrite(_imageModerationKey)) {
      final raw = (settings[_imageModerationKey] as String).trim().toLowerCase();
      await prefs.setString(_imageModerationKey, raw == 'low' ? 'low' : 'auto');
    }
    await setBoolIfValid(_builtinImageGenerationKey);
    await setStringIfValid(_imageGenerationPlatformIdKey);
    await setStringIfValid(_imageGenerationModelKey);
    if (settings.containsKey(_comfyUiConfigKey) &&
        settings[_comfyUiConfigKey] != null &&
        canWrite(_comfyUiConfigKey)) {
      final rawComfy = settings[_comfyUiConfigKey];
      final parsed = rawComfy is String
          ? ComfyUiConfig.fromJsonString(rawComfy)
          : rawComfy is Map
          ? ComfyUiConfig.fromJson(rawComfy.cast<String, dynamic>())
          : null;
      if (parsed != null) {
        await saveComfyUiConfig(parsed);
      }
    }
    await setBoolIfValid(_autoTitleEnabledKey);
    await setIntIfValid(_autoTitleRoundsKey);
    await setStringIfValid(_localeKey);
    await setBoolIfValid(_notificationEnabledKey);
    await setBoolIfValid(_liveUpdateEnabledKey);
    await setBoolIfValid(_premiumLiquidGlassKey);
    await setBoolIfValid(_addTimeToPromptKey);
    await setBoolIfValid(_builtinCalculatorKey);
    await setBoolIfValid(_builtinTextToolsKey);
    await setBoolIfValid(_builtinDateMathKey);
    await setBoolIfValid(_builtinUserProfileKey);
    await setBoolIfValid(_builtinWebSearchKey);
    await setBoolIfValid(_builtinShellKey);
    await setBoolIfValid(_builtinComputerUseKey);
    if (settings[_builtinWebSearchApiKeyKey] is String &&
        (overwrite || existingVault.webSearchApiKey.isEmpty)) {
      await setBuiltinWebSearchApiKey(
        settings[_builtinWebSearchApiKeyKey] as String,
      );
    } else if (clearMissingCollections &&
        settings[_builtinWebSearchApiKeyKey] == null) {
      await setBuiltinWebSearchApiKey('');
    }
    if (settings.containsKey(_webSearchConfigKey) &&
        settings[_webSearchConfigKey] != null &&
        canWrite(_webSearchConfigKey)) {
      final rawConfig = settings[_webSearchConfigKey];
      final parsed = rawConfig is String
          ? WebSearchConfig.fromJsonString(rawConfig)
          : rawConfig is Map
          ? WebSearchConfig.fromJson(rawConfig.cast<String, dynamic>())
          : null;
      if (parsed != null) {
        await saveWebSearchConfig(parsed);
      }
    } else if (clearMissingCollections &&
        settings[_webSearchConfigKey] == null) {
      await prefs.remove(_webSearchConfigKey);
      if (_credentialStoreOverride == null) {
        _lastCleanWebSearchRaw = null;
      }
      await _credentialStore.update(
        (vault) => vault.copyWith(
          webSearchEngineApiKeys: const <String, String>{},
        ),
      );
    }
    await setBoolIfValid(_builtinUnitConvertKey);
    await setBoolIfValid(_builtinCurrencyConvertKey);
    await setBoolIfValid(_builtinLunarCalendarKey);
    if (settings[_backgroundImagePathKey] is String &&
        canWrite(_backgroundImagePathKey)) {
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
    await setDoubleIfValid(_backgroundImageOpacityKey);
    await setBoolIfValid(_backgroundImageEnabledKey);

    // 导入平台设置（凭据进入加密存储，SharedPreferences 仅保留脱敏元数据）
    if (settings.containsKey(_platformsKey) &&
        settings[_platformsKey] != null) {
      if (canWrite(_platformsKey)) {
        final rawPlatforms = settings[_platformsKey];
        final platformsJson = rawPlatforms is String
            ? rawPlatforms
            : jsonEncode(rawPlatforms);
        await savePlatforms(_parsePlatforms(platformsJson));
      }
    } else if (clearMissingCollections) {
      await _serializedPlatformMutation(() async {
        await prefs.remove(_platformsKey);
        await _credentialStore.update(
          (vault) => vault.copyWith(platformApiKeys: const <String, String>{}),
        );
      });
    }
    await setStringIfValid(_currentPlatformIdKey);
    if (settings.containsKey(_mcpServersKey) &&
        settings[_mcpServersKey] != null) {
      if (canWrite(_mcpServersKey)) {
        final importedServers = _decodeMcpServersRaw(settings[_mcpServersKey]);
        await saveMcpServers(importedServers);
      }
    } else if (clearMissingCollections) {
      await saveMcpServers(const []);
    }

    _invalidateActiveConfig();
  }

  /// 从 .lumenflow 归档导入设置（支持 v2.1 口令加密归档，并兼容旧版 v2.0 归档）。
  Future<void> importSettingsArchive(
    List<int> bytes, {
    String? passphrase,
  }) async {
    final archive = await LumenflowArchive.readAsync(
      bytes,
      passphrase: passphrase,
    );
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
      final decoded = jsonDecode(platformsJson);
      if (decoded is! List) {
        return _getDefaultPlatforms();
      }
      if (decoded.isEmpty) {
        return <AIPlatform>[];
      }
      final result = <AIPlatform>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        try {
          result.add(AIPlatform.fromJson(item.cast<String, dynamic>()));
        } catch (_) {
          // 跳过单条损坏配置，不拖累其余有效平台。
        }
      }
      return result.isEmpty ? _getDefaultPlatforms() : result;
    } catch (e) {
      // 解析失败，返回默认列表
      return _getDefaultPlatforms();
    }
  }

  /// 保存所有AI平台配置（API Key 写入系统级加密存储，SharedPreferences 仅保存脱敏元数据）
  Future<void> savePlatforms(List<AIPlatform> platforms) {
    return _serializedPlatformMutation(() => _savePlatformsUnlocked(platforms));
  }

  Future<void> _savePlatformsUnlocked(List<AIPlatform> platforms) async {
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
  Future<void> savePlatform(AIPlatform platform) {
    return _serializedPlatformMutation(() async {
      final platforms = await getPlatforms();
      final index = platforms.indexWhere((p) => p.id == platform.id);

      if (index >= 0) {
        // 更新现有平台
        platforms[index] = platform;
      } else {
        // 添加新平台
        platforms.add(platform);
      }

      await _savePlatformsUnlocked(platforms);
    });
  }

  /// 保存单平台配置：更新同类型平台或创建新平台，并设为当前平台。
  Future<AIPlatform> saveSinglePlatformConfig({
    required String type,
    required String endpoint,
    required String apiKey,
  }) {
    return _serializedPlatformMutation(() async {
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
          : AIPlatform.createDefaultPlatform(type).copyWith(
              id: '${type}_${DateTime.now().microsecondsSinceEpoch}',
            );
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

      await _savePlatformsUnlocked(platforms);
      await setCurrentPlatformId(updated.id);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_apiEndpointKey, endpoint);
      await setApiKey(apiKey);
      await prefs.setString(_apiTypeKey, type);
      _invalidateActiveConfig();

      return updated;
    });
  }

  /// 删除一个AI平台配置
  Future<void> deletePlatform(String platformId) {
    return _serializedPlatformMutation(() async {
      final platforms = await getPlatforms();
      platforms.removeWhere((p) => p.id == platformId);
      await _savePlatformsUnlocked(platforms);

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
    });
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
  }) {
    return _serializedPlatformMutation(() async {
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
        await _savePlatformsUnlocked(platforms);
      }
    });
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

  // 获取默认平台列表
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
