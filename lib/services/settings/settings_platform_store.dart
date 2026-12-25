import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../ai/mcp/mcp_models.dart';
import '../../models/active_platform_config.dart';
import '../../models/ai_platform.dart';
import '../secure_credential_store.dart';
import 'settings_credential_migrator.dart';
import 'settings_schema.dart';

/// 负责多平台配置与 MCP 服务器的持久化读写、串行变更锁、活跃配置缓存与模型绑定校验。
class SettingsPlatformStore {
  SettingsPlatformStore({
    required this.credentialStore,
    required this.hasCredentialStoreOverride,
    required this.migrator,
  });

  final SecureCredentialStore credentialStore;
  final bool hasCredentialStoreOverride;
  final SettingsCredentialMigrator migrator;

  static ActivePlatformConfig? _cachedActiveConfig;
  static Future<ActivePlatformConfig>? _activeConfigFuture;
  static int _activeConfigGeneration = 0;
  static Future<void>? _platformMutationTail;

  static void invalidateActiveConfig() {
    _activeConfigGeneration++;
    _cachedActiveConfig = null;
    _activeConfigFuture = null;
  }

  static Future<T> runSerializedMutation<T>(Future<T> Function() action) {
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

  /// 判断平台在当前设备上是否可用（已配置 API Key，或为已填写有效端点的无需密钥本地/自定义端点）。
  static bool isPlatformUsable(AIPlatform platform) {
    if (platform.isConfigured) return true;
    final endpoint = platform.endpoint.trim();
    if (endpoint.isEmpty) return false;
    if (platform.type == 'lmstudio' &&
        !endpoint.contains('YOUR_LM-STUDIO_ADDRESS')) {
      return true;
    }
    if (platform.type == 'other' && !endpoint.contains('YOUR_LLM_ADDRESS')) {
      return true;
    }
    return false;
  }

  static List<AIPlatform> defaultPlatforms() {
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

  static List<AIPlatform> parsePlatforms(String? platformsJson) {
    if (platformsJson == null || platformsJson.isEmpty) {
      return defaultPlatforms();
    }

    try {
      final decoded = jsonDecode(platformsJson);
      if (decoded is! List) {
        return defaultPlatforms();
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
      return result.isEmpty ? defaultPlatforms() : result;
    } catch (_) {
      return defaultPlatforms();
    }
  }

  Future<void> _migrateCredentials() => migrator.migrateIfNeeded(
    store: credentialStore,
    useFastPath: !hasCredentialStoreOverride,
  );

  /// 将当前选中平台（或旧版配置回退）解析为统一快照，带并发去重缓存。
  Future<ActivePlatformConfig> getActivePlatformConfig() {
    if (hasCredentialStoreOverride) {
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

  Future<ActivePlatformConfig> _resolveActivePlatformConfig() async {
    await _migrateCredentials();
    final prefs = await SharedPreferences.getInstance();
    final vault = await credentialStore.load();
    final platforms = SettingsCredentialMigrator.hydratePlatforms(
      parsePlatforms(prefs.getString(SettingsKeys.platforms)),
      vault,
    );
    final currentId =
        prefs.getString(SettingsKeys.currentPlatformId) ??
        SettingsDefaults.currentPlatformId;

    AIPlatform? selected;
    for (final platform in platforms) {
      if (platform.id == currentId) {
        selected = platform;
        break;
      }
    }
    if (selected == null) {
      final configured = platforms.where(isPlatformUsable);
      selected = configured.isNotEmpty
          ? configured.first
          : (platforms.isNotEmpty
                ? platforms.first
                : AIPlatform.createDefaultPlatform(SettingsDefaults.apiType));
    }
    final active = selected;

    /*
     * Legacy keys are a fallback only before a platform list is materialized.
     * Once it exists, the active platform is authoritative: clearing or
     * deleting a key must not resurrect an old legacy credential.
     */
    if (!prefs.containsKey(SettingsKeys.platforms)) {
      return ActivePlatformConfig(
        platform: active,
        endpoint:
            prefs.getString(SettingsKeys.apiEndpoint) ??
            SettingsDefaults.endpoint,
        apiKey: vault.legacyApiKey,
        model: prefs.getString(SettingsKeys.model) ?? SettingsDefaults.model,
        apiType:
            prefs.getString(SettingsKeys.apiType) ?? SettingsDefaults.apiType,
      );
    }

    return ActivePlatformConfig(
      platform: active,
      endpoint: active.endpoint.isNotEmpty
          ? active.endpoint
          : SettingsDefaults.endpoint,
      apiKey: active.apiKey,
      model: active.defaultModel.isNotEmpty
          ? active.defaultModel
          : SettingsDefaults.model,
      apiType: active.type.isNotEmpty ? active.type : SettingsDefaults.apiType,
    );
  }

  /// 解析指定会话绑定的平台与模型配置；缺失或不可用时回退全局默认。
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
        return getActivePlatformConfig();
      }
      final resolvedModel = normalizedModel.isNotEmpty
          ? normalizedModel
          : (target.defaultModel.isNotEmpty
                ? target.defaultModel
                : SettingsDefaults.model);
      return ActivePlatformConfig(
        platform: target,
        endpoint: target.endpoint.isNotEmpty
            ? target.endpoint
            : SettingsDefaults.endpoint,
        apiKey: target.apiKey,
        model: resolvedModel,
        apiType: target.type.isNotEmpty
            ? target.type
            : SettingsDefaults.apiType,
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

  /// 校验跨设备接力或导入会话所携带的平台/模型绑定在当前设备是否可用。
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

  Future<List<AIPlatform>> getPlatforms() async {
    await _migrateCredentials();
    final prefs = await SharedPreferences.getInstance();
    final vault = await credentialStore.load();
    return SettingsCredentialMigrator.hydratePlatforms(
      parsePlatforms(prefs.getString(SettingsKeys.platforms)),
      vault,
    );
  }

  Future<void> savePlatforms(List<AIPlatform> platforms) {
    return runSerializedMutation(() => _savePlatformsUnlocked(platforms));
  }

  Future<void> _savePlatformsUnlocked(List<AIPlatform> platforms) async {
    await _migrateCredentials();
    final prefs = await SharedPreferences.getInstance();
    final nextPlatformKeys = <String, String>{};
    for (final platform in platforms) {
      if (platform.apiKey.isNotEmpty) {
        nextPlatformKeys[platform.id] = platform.apiKey;
      }
    }
    await credentialStore.update(
      (current) => current.copyWith(
        platformApiKeys: Map<String, String>.unmodifiable(nextPlatformKeys),
      ),
    );
    final sanitizedJson = SettingsCredentialMigrator.encodeSanitizedPlatforms(
      platforms,
    );
    await prefs.setString(SettingsKeys.platforms, sanitizedJson);
    if (!hasCredentialStoreOverride) {
      SettingsCredentialMigrator.markCleanPlatformsRaw(sanitizedJson);
    }
    invalidateActiveConfig();
  }

  Future<void> savePlatform(AIPlatform platform) {
    return runSerializedMutation(() async {
      final platforms = await getPlatforms();
      final index = platforms.indexWhere((p) => p.id == platform.id);
      if (index >= 0) {
        platforms[index] = platform;
      } else {
        platforms.add(platform);
      }
      await _savePlatformsUnlocked(platforms);
    });
  }

  Future<AIPlatform> saveSinglePlatformConfig({
    required String type,
    required String endpoint,
    required String apiKey,
    required Future<void> Function(String apiKey) setLegacyApiKey,
  }) {
    return runSerializedMutation(() async {
      final platforms = await getPlatforms();
      final active = await getCurrentPlatform();

      var index = -1;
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
      await prefs.setString(SettingsKeys.apiEndpoint, endpoint);
      await setLegacyApiKey(apiKey);
      await prefs.setString(SettingsKeys.apiType, type);
      invalidateActiveConfig();

      return updated;
    });
  }

  Future<void> deletePlatform(String platformId) {
    return runSerializedMutation(() async {
      final platforms = await getPlatforms();
      platforms.removeWhere((p) => p.id == platformId);
      await _savePlatformsUnlocked(platforms);

      final currentPlatformId = await getCurrentPlatformId();
      if (currentPlatformId == platformId) {
        final remainingPlatforms = await getPlatforms();
        if (remainingPlatforms.isNotEmpty) {
          final next = remainingPlatforms.firstWhere(
            isPlatformUsable,
            orElse: () => remainingPlatforms.first,
          );
          await setCurrentPlatformId(next.id);
        }
      }
    });
  }

  Future<String> getCurrentPlatformId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(SettingsKeys.currentPlatformId) ??
        SettingsDefaults.currentPlatformId;
  }

  Future<void> setCurrentPlatformId(String platformId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(SettingsKeys.currentPlatformId, platformId);
    invalidateActiveConfig();
  }

  Future<AIPlatform?> getCurrentPlatform() async {
    final platforms = await getPlatforms();
    final currentId = await getCurrentPlatformId();
    for (final platform in platforms) {
      if (platform.id == currentId) return platform;
    }
    return platforms.isNotEmpty ? platforms.first : null;
  }

  Future<AIPlatform?> getPlatformById(String platformId) async {
    final platforms = await getPlatforms();
    for (final platform in platforms) {
      if (platform.id == platformId) return platform;
    }
    return null;
  }

  Future<void> updatePlatformModels(
    String platformId,
    List<String> models, {
    String? newDefaultModel,
  }) {
    return runSerializedMutation(() async {
      final platforms = await getPlatforms();
      final index = platforms.indexWhere((p) => p.id == platformId);
      if (index >= 0) {
        final platform = platforms[index];
        platforms[index] = platform.copyWith(
          availableModels: models,
          defaultModel: newDefaultModel ?? platform.defaultModel,
          lastModelUpdate: DateTime.now(),
        );
        await _savePlatformsUnlocked(platforms);
      }
    });
  }

  Future<bool> hasConfiguredPlatform() async {
    final platforms = await getPlatforms();
    return platforms.any(isPlatformUsable);
  }

  Future<bool> isConfigured() async {
    final active = await getActivePlatformConfig();
    return active.isConfigured || isPlatformUsable(active.platform);
  }

  /// 迁移旧版本单端点配置到多平台配置（仅在尚无任何已配置平台时执行，受平台写锁保护）。
  Future<void> migrateLegacySettings() {
    return runSerializedMutation(() async {
      final platforms = await getPlatforms();
      if (platforms.any((platform) => platform.isConfigured)) {
        return;
      }

      await _migrateCredentials();
      final prefs = await SharedPreferences.getInstance();
      final vault = await credentialStore.load();
      final oldApiType =
          prefs.getString(SettingsKeys.apiType) ?? SettingsDefaults.apiType;
      final oldEndpoint =
          prefs.getString(SettingsKeys.apiEndpoint) ??
          SettingsDefaults.endpoint;
      final oldApiKey = vault.legacyApiKey;
      final oldModel =
          prefs.getString(SettingsKeys.model) ?? SettingsDefaults.model;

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

      await _savePlatformsUnlocked(platforms);
      await setCurrentPlatformId(updatedPlatform.id);
    });
  }

  Future<List<McpServerConfig>> getMcpServers() async {
    await _migrateCredentials();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(SettingsKeys.mcpServers);
    if (raw == null || raw.isEmpty) return const [];

    final vault = await credentialStore.load();
    return SettingsCredentialMigrator.hydrateMcpServers(
      SettingsCredentialMigrator.decodeMcpServersRaw(raw),
      vault,
    );
  }

  Future<void> saveMcpServers(List<McpServerConfig> servers) {
    return runSerializedMutation(() async {
      await _migrateCredentials();
      final prefs = await SharedPreferences.getInstance();
      final nextHeaders = <String, Map<String, String>>{};
      for (final server in servers) {
        if (server.headers.isNotEmpty) {
          nextHeaders[server.id] = Map<String, String>.unmodifiable(
            server.headers,
          );
        }
      }
      await credentialStore.update(
        (current) => current.copyWith(
          mcpHeaders: Map<String, Map<String, String>>.unmodifiable(
            nextHeaders,
          ),
        ),
      );
      final sanitizedJson = SettingsCredentialMigrator.encodeSanitizedMcpServers(
        servers,
      );
      await prefs.setString(SettingsKeys.mcpServers, sanitizedJson);
      if (!hasCredentialStoreOverride) {
        SettingsCredentialMigrator.markCleanMcpRaw(sanitizedJson);
      }
    });
  }
}
