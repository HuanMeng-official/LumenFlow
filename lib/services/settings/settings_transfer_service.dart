import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../ai/providers/comfyui_image_client.dart';
import '../../ai/tools/web_search_config.dart';
import '../../utils/app_theme.dart';
import '../../utils/path_utils.dart';
import '../lumenflow_archive.dart';
import '../secure_credential_store.dart';
import '../version_service.dart';
import 'settings_credential_migrator.dart';
import 'settings_platform_store.dart';
import 'settings_schema.dart';

/// 负责设置的 JSON 序列化、导入（含凭据与壁纸路径安全校验）及 `.lumenflow` 口令加密归档读写。
class SettingsTransferService {
  SettingsTransferService({
    required this.credentialStore,
    required this.hasCredentialStoreOverride,
    required this.migrator,
    required this.platformStore,
    required this.autoExpandThinkingNotifier,
    required this.setLegacyApiKey,
    required this.setBuiltinWebSearchApiKey,
    required this.saveWebSearchConfig,
    required this.saveComfyUiConfig,
  });

  final SecureCredentialStore credentialStore;
  final bool hasCredentialStoreOverride;
  final SettingsCredentialMigrator migrator;
  final SettingsPlatformStore platformStore;
  final ValueNotifier<bool> autoExpandThinkingNotifier;
  final Future<void> Function(String apiKey) setLegacyApiKey;
  final Future<void> Function(String apiKey) setBuiltinWebSearchApiKey;
  final Future<void> Function(WebSearchConfig config) saveWebSearchConfig;
  final Future<void> Function(ComfyUiConfig config) saveComfyUiConfig;

  /// 导出所有设置为 JSON Map（安全存储凭据重新注入以便加密备份与跨机迁移）。
  Future<Map<String, dynamic>> exportSettingsToJson() async {
    await migrator.migrateIfNeeded(
      store: credentialStore,
      useFastPath: !hasCredentialStoreOverride,
    );
    final prefs = await SharedPreferences.getInstance();
    final vault = await credentialStore.load();
    final settings = <String, dynamic>{};

    // 1. 表驱动导出全部纯标量设置项
    for (final spec in SettingsSchema.plainScalarSpecs) {
      switch (spec.type) {
        case ScalarSettingType.boolType:
          settings[spec.key] =
              prefs.getBool(spec.key) ?? (spec.defaultValue as bool);
        case ScalarSettingType.intType:
          settings[spec.key] =
              prefs.getInt(spec.key) ?? (spec.defaultValue as int);
        case ScalarSettingType.doubleType:
          settings[spec.key] =
              prefs.getDouble(spec.key) ?? (spec.defaultValue as double);
        case ScalarSettingType.stringType:
          settings[spec.key] =
              prefs.getString(spec.key) ?? (spec.defaultValue as String);
      }
    }

    // 2. 导出带归一化/Notifier/结构化配置/凭据的特殊字段
    settings[SettingsKeys.apiKey] = vault.legacyApiKey;
    settings[SettingsKeys.appAccentColor] = AppAccentColor.fromId(
      prefs.getString(SettingsKeys.appAccentColor),
    ).id;
    settings[SettingsKeys.autoExpandThinking] =
        prefs.getBool(SettingsKeys.autoExpandThinking) ??
        SettingsDefaults.autoExpandThinking;
    settings[SettingsKeys.imageModeration] =
        (prefs.getString(SettingsKeys.imageModeration) ??
                    SettingsDefaults.imageModeration)
                .trim()
                .toLowerCase() ==
            'low'
        ? 'low'
        : 'auto';

    final comfyUiConfig = ComfyUiConfig.fromJsonString(
      prefs.getString(SettingsKeys.comfyUiConfig),
    );
    settings[SettingsKeys.comfyUiConfig] = comfyUiConfig.toJsonString();

    settings[SettingsKeys.builtinWebSearchApiKey] =
        vault.webSearchApiKey.isNotEmpty
        ? vault.webSearchApiKey
        : SettingsDefaults.builtinWebSearchApiKey;
    final webSearchConfig = WebSearchConfig.fromJsonString(
      prefs.getString(SettingsKeys.webSearchConfig),
      secureApiKeys: vault.webSearchEngineApiKeys,
    );
    settings[SettingsKeys.webSearchConfig] = webSearchConfig.toJsonString(
      includeSecrets: true,
    );

    settings[SettingsKeys.backgroundImagePath] =
        prefs.getString(SettingsKeys.backgroundImagePath) ??
        SettingsDefaults.backgroundImagePath;

    if (prefs.containsKey(SettingsKeys.platforms)) {
      final hydratedPlatforms = SettingsCredentialMigrator.hydratePlatforms(
        SettingsPlatformStore.parsePlatforms(
          prefs.getString(SettingsKeys.platforms),
        ),
        vault,
      );
      settings[SettingsKeys.platforms] = jsonEncode(
        hydratedPlatforms.map((p) => p.toJson()).toList(),
      );
    } else {
      settings[SettingsKeys.platforms] = null;
    }

    if (prefs.containsKey(SettingsKeys.mcpServers)) {
      final hydratedMcp = SettingsCredentialMigrator.hydrateMcpServers(
        SettingsCredentialMigrator.decodeMcpServersRaw(
          prefs.getString(SettingsKeys.mcpServers),
        ),
        vault,
      );
      settings[SettingsKeys.mcpServers] = jsonEncode(
        hydratedMcp.map((s) => s.toJson()).toList(),
      );
    } else {
      settings[SettingsKeys.mcpServers] = null;
    }

    return settings;
  }

  /// 导出所有设置为口令加密的 v2.1 `.lumenflow` 归档。
  Future<List<int>> exportSettingsArchive({required String passphrase}) async {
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

  /// 从 JSON Map 导入设置，凭据写入安全存储、壁纸路径做目录沙盒校验。
  Future<void> importSettingsFromJson(
    Map<String, dynamic> settings, {
    bool overwrite = true,
    String? allowedBackgroundsDir,
    bool clearMissingCollections = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await migrator.migrateIfNeeded(
      store: credentialStore,
      useFastPath: !hasCredentialStoreOverride,
    );
    final existingVault = await credentialStore.load();

    bool canWrite(String key) => overwrite || !prefs.containsKey(key);

    // 1. 表驱动导入全部纯标量设置项
    for (final spec in SettingsSchema.plainScalarSpecs) {
      final value = settings[spec.key];
      if (value == null || !canWrite(spec.key)) continue;
      switch (spec.type) {
        case ScalarSettingType.boolType:
          if (value is bool) {
            await prefs.setBool(spec.key, value);
          }
        case ScalarSettingType.intType:
          if (value is int) {
            await prefs.setInt(spec.key, value);
          } else if (value is num && value.isFinite) {
            await prefs.setInt(spec.key, value.toInt());
          }
        case ScalarSettingType.doubleType:
          if (value is num && value.isFinite) {
            await prefs.setDouble(spec.key, value.toDouble());
          }
        case ScalarSettingType.stringType:
          if (value is String) {
            await prefs.setString(spec.key, value);
          }
      }
    }

    // 2. 特殊/凭据/集合字段导入
    if (settings[SettingsKeys.apiKey] is String &&
        (overwrite || existingVault.legacyApiKey.isEmpty)) {
      await setLegacyApiKey(settings[SettingsKeys.apiKey] as String);
    } else if (clearMissingCollections &&
        settings[SettingsKeys.apiKey] == null) {
      await setLegacyApiKey('');
    }

    final rawAccent = settings[SettingsKeys.appAccentColor];
    if (rawAccent is String && canWrite(SettingsKeys.appAccentColor)) {
      final preset = AppAccentColor.fromId(rawAccent);
      await prefs.setString(SettingsKeys.appAccentColor, preset.id);
      appAccentColor.value = preset;
    }

    if (settings[SettingsKeys.autoExpandThinking] is bool &&
        canWrite(SettingsKeys.autoExpandThinking)) {
      final enabled = settings[SettingsKeys.autoExpandThinking] as bool;
      await prefs.setBool(SettingsKeys.autoExpandThinking, enabled);
      autoExpandThinkingNotifier.value = enabled;
    }

    if (settings[SettingsKeys.imageModeration] is String &&
        canWrite(SettingsKeys.imageModeration)) {
      final raw = (settings[SettingsKeys.imageModeration] as String)
          .trim()
          .toLowerCase();
      await prefs.setString(
        SettingsKeys.imageModeration,
        raw == 'low' ? 'low' : 'auto',
      );
    }

    if (settings.containsKey(SettingsKeys.comfyUiConfig) &&
        settings[SettingsKeys.comfyUiConfig] != null &&
        canWrite(SettingsKeys.comfyUiConfig)) {
      final rawComfy = settings[SettingsKeys.comfyUiConfig];
      ComfyUiConfig? parsed;
      try {
        parsed = rawComfy is String
            ? ComfyUiConfig.fromJsonString(rawComfy)
            : rawComfy is Map
            ? ComfyUiConfig.fromJson(rawComfy.cast<String, dynamic>())
            : null;
      } catch (_) {
        parsed = null;
      }
      if (parsed != null) {
        await saveComfyUiConfig(parsed);
      }
    } else if (clearMissingCollections &&
        settings[SettingsKeys.comfyUiConfig] == null) {
      await prefs.remove(SettingsKeys.comfyUiConfig);
    }

    if (settings[SettingsKeys.builtinWebSearchApiKey] is String &&
        (overwrite || existingVault.webSearchApiKey.isEmpty)) {
      await setBuiltinWebSearchApiKey(
        settings[SettingsKeys.builtinWebSearchApiKey] as String,
      );
    } else if (clearMissingCollections &&
        settings[SettingsKeys.builtinWebSearchApiKey] == null) {
      await setBuiltinWebSearchApiKey('');
    }

    if (settings.containsKey(SettingsKeys.webSearchConfig) &&
        settings[SettingsKeys.webSearchConfig] != null &&
        (overwrite ||
            (!prefs.containsKey(SettingsKeys.webSearchConfig) &&
                existingVault.webSearchEngineApiKeys.isEmpty))) {
      final rawConfig = settings[SettingsKeys.webSearchConfig];
      WebSearchConfig? parsed;
      try {
        parsed = rawConfig is String
            ? WebSearchConfig.fromJsonString(rawConfig)
            : rawConfig is Map
            ? WebSearchConfig.fromJson(rawConfig.cast<String, dynamic>())
            : null;
      } catch (_) {
        parsed = null;
      }
      if (parsed != null) {
        await saveWebSearchConfig(parsed);
      }
    } else if (clearMissingCollections &&
        settings[SettingsKeys.webSearchConfig] == null) {
      await SettingsPlatformStore.runSerializedMutation(() async {
        await credentialStore.update(
          (vault) =>
              vault.copyWith(webSearchEngineApiKeys: const <String, String>{}),
        );
        await prefs.remove(SettingsKeys.webSearchConfig);
        if (!hasCredentialStoreOverride) {
          SettingsCredentialMigrator.markCleanWebSearchRaw(null);
        }
      });
    }

    if (settings[SettingsKeys.backgroundImagePath] is String &&
        canWrite(SettingsKeys.backgroundImagePath)) {
      final rawBgPath = settings[SettingsKeys.backgroundImagePath] as String;
      var sanitizedBgPath = SettingsDefaults.backgroundImagePath;
      if (rawBgPath.trim().isNotEmpty) {
        final bgDir =
            allowedBackgroundsDir ?? await PathUtils.getBackgroundsDirPath();
        if (await PathUtils.isPathWithinDirectory(rawBgPath, bgDir) &&
            await File(rawBgPath).exists()) {
          sanitizedBgPath = rawBgPath;
        }
      }
      await prefs.setString(SettingsKeys.backgroundImagePath, sanitizedBgPath);
    }

    if (settings.containsKey(SettingsKeys.platforms) &&
        settings[SettingsKeys.platforms] != null) {
      if (overwrite ||
          (!prefs.containsKey(SettingsKeys.platforms) &&
              existingVault.platformApiKeys.isEmpty)) {
        final rawPlatforms = settings[SettingsKeys.platforms];
        final platformsJson = rawPlatforms is String
            ? rawPlatforms
            : jsonEncode(rawPlatforms);
        await platformStore.savePlatforms(
          SettingsPlatformStore.parsePlatforms(platformsJson),
        );
      }
    } else if (clearMissingCollections) {
      await SettingsPlatformStore.runSerializedMutation(() async {
        await credentialStore.update(
          (vault) => vault.copyWith(platformApiKeys: const <String, String>{}),
        );
        await prefs.remove(SettingsKeys.platforms);
        if (!hasCredentialStoreOverride) {
          SettingsCredentialMigrator.markCleanPlatformsRaw(null);
        }
      });
    }

    if (settings.containsKey(SettingsKeys.mcpServers) &&
        settings[SettingsKeys.mcpServers] != null) {
      if (overwrite ||
          (!prefs.containsKey(SettingsKeys.mcpServers) &&
              existingVault.mcpHeaders.isEmpty)) {
        final importedServers = SettingsCredentialMigrator.decodeMcpServersRaw(
          settings[SettingsKeys.mcpServers],
        );
        await platformStore.saveMcpServers(importedServers);
      }
    } else if (clearMissingCollections) {
      await platformStore.saveMcpServers(const []);
    }

    SettingsPlatformStore.invalidateActiveConfig();
  }

  /// 从 `.lumenflow` 归档导入设置（支持 v2.1 口令加密归档，并兼容旧版 v2.0 归档）。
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
}
