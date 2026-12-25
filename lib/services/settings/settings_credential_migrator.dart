import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../ai/mcp/mcp_models.dart';
import '../../ai/tools/web_search_config.dart';
import '../../models/ai_platform.dart';
import '../secure_credential_store.dart';
import 'settings_schema.dart';

/// 负责将旧版 `SharedPreferences` 中的明文凭据迁移至系统级加密存储，
/// 并提供平台配置与 MCP 服务器配置的脱敏编解码与凭据回填工具。
class SettingsCredentialMigrator {
  const SettingsCredentialMigrator();

  static Future<void>? _migrationFuture;
  static String? _lastCleanPlatformsRaw;
  static String? _lastCleanMcpRaw;
  static String? _lastCleanWebSearchRaw;

  static void clearFastPathCache() {
    _lastCleanPlatformsRaw = null;
    _lastCleanMcpRaw = null;
    _lastCleanWebSearchRaw = null;
  }

  static void markCleanPlatformsRaw(String? raw) {
    _lastCleanPlatformsRaw = raw;
  }

  static void markCleanMcpRaw(String? raw) {
    _lastCleanMcpRaw = raw;
  }

  static void markCleanWebSearchRaw(String? raw) {
    _lastCleanWebSearchRaw = raw;
  }

  /// 幂等且崩溃安全的凭据迁移入口：先写入安全存储，成功后再擦除明文。
  Future<void> migrateIfNeeded({
    required SecureCredentialStore store,
    required bool useFastPath,
  }) {
    if (!useFastPath) {
      return _performMigration(store, useFastPath: false);
    }
    return _migrationFuture ??= _performMigration(
      store,
      useFastPath: true,
    ).whenComplete(() {
      _migrationFuture = null;
    });
  }

  Future<void> _performMigration(
    SecureCredentialStore store, {
    required bool useFastPath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final hasLegacyKeyEntry = prefs.containsKey(SettingsKeys.apiKey);
    final hasWebSearchKeyEntry = prefs.containsKey(
      SettingsKeys.builtinWebSearchApiKey,
    );
    final platformsRaw = prefs.getString(SettingsKeys.platforms);
    final mcpRaw = prefs.getString(SettingsKeys.mcpServers);
    final webSearchRaw = prefs.getString(SettingsKeys.webSearchConfig);

    if (useFastPath &&
        !hasLegacyKeyEntry &&
        !hasWebSearchKeyEntry &&
        platformsRaw == _lastCleanPlatformsRaw &&
        mcpRaw == _lastCleanMcpRaw &&
        webSearchRaw == _lastCleanWebSearchRaw) {
      return;
    }

    final legacyPlain = hasLegacyKeyEntry
        ? (prefs.getString(SettingsKeys.apiKey) ?? '')
        : '';
    final webSearchPlain = hasWebSearchKeyEntry
        ? (prefs.getString(SettingsKeys.builtinWebSearchApiKey) ?? '').trim()
        : '';

    List<AIPlatform>? parsedPlatforms;
    var hasPlatformPlainSecrets = false;
    final platformSecretsToMigrate = <String, String>{};
    if (platformsRaw != null && platformsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(platformsRaw);
        if (decoded is List) {
          final platforms = decoded
              .map(
                (e) => AIPlatform.fromJson((e as Map).cast<String, dynamic>()),
              )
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
        // 损坏 JSON 保持原样，交由平台解析层回退默认列表。
      }
    }

    List<McpServerConfig>? parsedMcpServers;
    var hasMcpPlainSecrets = false;
    final mcpHeadersToMigrate = <String, Map<String, String>>{};
    if (mcpRaw != null && mcpRaw.isNotEmpty) {
      final servers = decodeMcpServersRaw(mcpRaw);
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
      await prefs.remove(SettingsKeys.apiKey);
    }
    if (hasWebSearchKeyEntry) {
      await prefs.remove(SettingsKeys.builtinWebSearchApiKey);
    }

    var finalPlatformsRaw = platformsRaw;
    if (hasPlatformPlainSecrets && parsedPlatforms != null) {
      finalPlatformsRaw = encodeSanitizedPlatforms(parsedPlatforms);
      await prefs.setString(SettingsKeys.platforms, finalPlatformsRaw);
    }

    var finalMcpRaw = mcpRaw;
    if (hasMcpPlainSecrets && parsedMcpServers != null) {
      finalMcpRaw = encodeSanitizedMcpServers(parsedMcpServers);
      await prefs.setString(SettingsKeys.mcpServers, finalMcpRaw);
    }

    var finalWebSearchRaw = webSearchRaw;
    if (hasWebSearchEnginePlainSecrets && parsedWebSearchConfig != null) {
      finalWebSearchRaw = parsedWebSearchConfig.toJsonString(
        includeSecrets: false,
      );
      await prefs.setString(SettingsKeys.webSearchConfig, finalWebSearchRaw);
    }

    if (useFastPath) {
      _lastCleanPlatformsRaw = finalPlatformsRaw;
      _lastCleanMcpRaw = finalMcpRaw;
      _lastCleanWebSearchRaw = finalWebSearchRaw;
    }
  }

  static String encodeSanitizedPlatforms(List<AIPlatform> platforms) {
    return jsonEncode(
      platforms
          .map((platform) => platform.copyWith(apiKey: '').toJson())
          .toList(),
    );
  }

  static String encodeSanitizedMcpServers(List<McpServerConfig> servers) {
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

  static List<McpServerConfig> decodeMcpServersRaw(Object? raw) {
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
        // 跳过单条损坏配置。
      }
    }
    return servers;
  }

  static List<AIPlatform> hydratePlatforms(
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

  static List<McpServerConfig> hydrateMcpServers(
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
}
