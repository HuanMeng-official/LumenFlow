import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 底层安全存储后端接口（便于单元测试替换）。
abstract class SecureStorageBackend {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}

/// 内存态安全存储后端，仅用于单元测试或无原生通道环境。
class InMemorySecureStorageBackend implements SecureStorageBackend {
  InMemorySecureStorageBackend([Map<String, String>? initialValues])
    : _values = Map<String, String>.from(initialValues ?? const {});

  final Map<String, String> _values;

  Map<String, String> get debugValues => Map<String, String>.unmodifiable(_values);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }
}

/// 基于 flutter_secure_storage 的系统级加密存储后端：
/// 1. Android：Android Keystore（RSA OAEP + AES-GCM）
/// 2. iOS：Keychain（first_unlock_this_device，兼容后台流式生成）
/// 3. macOS：登录钥匙串（关闭 usesDataProtectionKeychain，兼容无描述文件的 ad-hoc DMG）
/// 4. Windows：DPAPI
/// 5. Linux：libsecret
class FlutterSecureStorageBackend implements SecureStorageBackend {
  FlutterSecureStorageBackend({FlutterSecureStorage? storage})
    : _storage = storage ?? _createDefaultStorage(),
      _pluginUnavailable = _isFlutterTestEnvironment();

  final FlutterSecureStorage _storage;
  final Map<String, String> _missingPluginFallback = <String, String>{};
  bool _pluginUnavailable;

  static bool _isFlutterTestEnvironment() {
    if (!kDebugMode || kIsWeb) return false;
    return Platform.environment['FLUTTER_TEST'] == 'true';
  }

  static FlutterSecureStorage _createDefaultStorage() {
    return const FlutterSecureStorage(
      aOptions: AndroidOptions(
        migrateWithBackup: true,
        resetOnError: false,
      ),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
      mOptions: MacOsOptions(
        usesDataProtectionKeychain: false,
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
      wOptions: WindowsOptions(),
      lOptions: LinuxOptions(),
    );
  }

  @override
  Future<String?> read(String key) async {
    if (_pluginUnavailable) {
      return _missingPluginFallback[key];
    }
    try {
      return await _storage.read(key: key);
    } on MissingPluginException {
      if (_isFlutterTestEnvironment()) {
        _pluginUnavailable = true;
        return _missingPluginFallback[key];
      }
      rethrow;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    if (_pluginUnavailable) {
      _missingPluginFallback[key] = value;
      return;
    }
    try {
      await _storage.write(key: key, value: value);
    } on MissingPluginException {
      if (_isFlutterTestEnvironment()) {
        _pluginUnavailable = true;
        _missingPluginFallback[key] = value;
        return;
      }
      rethrow;
    }
  }

  @override
  Future<void> delete(String key) async {
    if (_pluginUnavailable) {
      _missingPluginFallback.remove(key);
      return;
    }
    try {
      await _storage.delete(key: key);
    } on MissingPluginException {
      if (_isFlutterTestEnvironment()) {
        _pluginUnavailable = true;
        _missingPluginFallback.remove(key);
        return;
      }
      rethrow;
    }
  }
}

/// 统一加密凭据保险库数据模型。
///
/// 采用单条 JSON 密文存储所有凭据，避免 macOS 钥匙串产生大量独立条目与重复授权弹窗，
/// 同时保证跨平台原子读写与极低 IPC 开销。
class CredentialVault {
  static const int currentVersion = 1;

  final String legacyApiKey;
  final String webSearchApiKey;
  final Map<String, String> webSearchEngineApiKeys;
  final Map<String, String> platformApiKeys;
  final Map<String, Map<String, String>> mcpHeaders;

  const CredentialVault({
    this.legacyApiKey = '',
    this.webSearchApiKey = '',
    this.webSearchEngineApiKeys = const {},
    this.platformApiKeys = const {},
    this.mcpHeaders = const {},
  });

  static const CredentialVault empty = CredentialVault();

  bool get isEmpty =>
      legacyApiKey.isEmpty &&
      webSearchApiKey.isEmpty &&
      webSearchEngineApiKeys.isEmpty &&
      platformApiKeys.isEmpty &&
      mcpHeaders.isEmpty;

  CredentialVault copyWith({
    String? legacyApiKey,
    String? webSearchApiKey,
    Map<String, String>? webSearchEngineApiKeys,
    Map<String, String>? platformApiKeys,
    Map<String, Map<String, String>>? mcpHeaders,
  }) {
    return CredentialVault(
      legacyApiKey: legacyApiKey ?? this.legacyApiKey,
      webSearchApiKey: webSearchApiKey ?? this.webSearchApiKey,
      webSearchEngineApiKeys:
          webSearchEngineApiKeys ?? this.webSearchEngineApiKeys,
      platformApiKeys: platformApiKeys ?? this.platformApiKeys,
      mcpHeaders: mcpHeaders ?? this.mcpHeaders,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'v': currentVersion,
      if (legacyApiKey.isNotEmpty) 'legacyApiKey': legacyApiKey,
      if (webSearchApiKey.isNotEmpty) 'webSearchApiKey': webSearchApiKey,
      if (webSearchEngineApiKeys.isNotEmpty)
        'webSearchEngineApiKeys': webSearchEngineApiKeys,
      if (platformApiKeys.isNotEmpty) 'platformApiKeys': platformApiKeys,
      if (mcpHeaders.isNotEmpty) 'mcpHeaders': mcpHeaders,
    };
  }

  factory CredentialVault.fromJson(Map<String, dynamic> json) {
    final webSearchEngineApiKeys = <String, String>{};
    final rawEngineKeys = json['webSearchEngineApiKeys'];
    if (rawEngineKeys is Map) {
      for (final entry in rawEngineKeys.entries) {
        final key = entry.key.toString().trim().toLowerCase();
        final value = entry.value?.toString().trim() ?? '';
        if (key.isNotEmpty && value.isNotEmpty) {
          webSearchEngineApiKeys[key] = value;
        }
      }
    }

    final platformApiKeys = <String, String>{};
    final rawPlatforms = json['platformApiKeys'];
    if (rawPlatforms is Map) {
      for (final entry in rawPlatforms.entries) {
        final key = entry.key.toString();
        final value = entry.value?.toString() ?? '';
        if (key.isNotEmpty && value.isNotEmpty) {
          platformApiKeys[key] = value;
        }
      }
    }

    final mcpHeaders = <String, Map<String, String>>{};
    final rawMcpHeaders = json['mcpHeaders'];
    if (rawMcpHeaders is Map) {
      for (final entry in rawMcpHeaders.entries) {
        final serverId = entry.key.toString();
        final rawHeaderMap = entry.value;
        if (serverId.isEmpty || rawHeaderMap is! Map) continue;
        final headers = <String, String>{};
        for (final header in rawHeaderMap.entries) {
          final headerName = header.key.toString();
          final headerValue = header.value?.toString() ?? '';
          if (headerName.isNotEmpty) {
            headers[headerName] = headerValue;
          }
        }
        if (headers.isNotEmpty) {
          mcpHeaders[serverId] = Map<String, String>.unmodifiable(headers);
        }
      }
    }

    return CredentialVault(
      legacyApiKey: json['legacyApiKey']?.toString() ?? '',
      webSearchApiKey: json['webSearchApiKey']?.toString() ?? '',
      webSearchEngineApiKeys: Map<String, String>.unmodifiable(
        webSearchEngineApiKeys,
      ),
      platformApiKeys: Map<String, String>.unmodifiable(platformApiKeys),
      mcpHeaders: Map<String, Map<String, String>>.unmodifiable(mcpHeaders),
    );
  }
}

/// 系统级加密凭据存储服务。
class SecureCredentialStore {
  static const String vaultStorageKey = 'lumenflow_credentials_v1';

  static SecureCredentialStore _instance = SecureCredentialStore._(
    FlutterSecureStorageBackend(),
  );

  static SecureCredentialStore get instance => _instance;

  SecureCredentialStore._(this._backend);

  @visibleForTesting
  factory SecureCredentialStore.forTesting(SecureStorageBackend backend) {
    return SecureCredentialStore._(backend);
  }

  /// 在测试中替换默认单例后端，传入 null 恢复默认系统实现。
  @visibleForTesting
  static void setTestingBackend(SecureStorageBackend? backend) {
    _instance = SecureCredentialStore._(
      backend ?? FlutterSecureStorageBackend(),
    );
  }

  final SecureStorageBackend _backend;
  CredentialVault? _cachedVault;
  int _cacheGeneration = 0;
  bool _lastBackendDecodeFailed = false;
  Future<void>? _inFlight;

  Future<T> _serialized<T>(Future<T> Function() action) {
    final previous = _inFlight;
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
          if (identical(_inFlight, tail)) {
            _inFlight = null;
          }
        });
    _inFlight = tail;
    return completer.future;
  }

  /// 读取完整凭据保险库（带内存缓存）。
  Future<CredentialVault> load() async {
    final cached = _cachedVault;
    if (cached != null) return cached;
    return _serialized(() async {
      final secondCheck = _cachedVault;
      if (secondCheck != null) return secondCheck;
      final gen = _cacheGeneration;
      final vault = await _readFromBackend(throwOnCorrupt: false);
      if (gen == _cacheGeneration && !_lastBackendDecodeFailed) {
        _cachedVault = vault;
      }
      return vault;
    });
  }

  /// 串行执行「读取 → 变换 → 加密写入」。
  Future<CredentialVault> update(
    CredentialVault Function(CredentialVault current) transform,
  ) {
    return _serialized(() async {
      final current =
          _cachedVault ?? await _readFromBackend(throwOnCorrupt: true);
      final next = transform(current);
      if (next.isEmpty) {
        await _backend.delete(vaultStorageKey);
      } else {
        await _backend.write(vaultStorageKey, jsonEncode(next.toJson()));
      }
      _lastBackendDecodeFailed = false;
      _cachedVault = next;
      return next;
    });
  }

  void invalidateCache() {
    _cacheGeneration++;
    _cachedVault = null;
  }

  Future<CredentialVault> _readFromBackend({
    required bool throwOnCorrupt,
  }) async {
    final raw = await _backend.read(vaultStorageKey);
    if (raw == null || raw.isEmpty) {
      _lastBackendDecodeFailed = false;
      return CredentialVault.empty;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        _lastBackendDecodeFailed = false;
        return CredentialVault.fromJson(decoded.cast<String, dynamic>());
      }
      _lastBackendDecodeFailed = true;
      if (throwOnCorrupt) {
        throw const FormatException('Corrupted credential vault format');
      }
    } catch (error) {
      _lastBackendDecodeFailed = true;
      if (throwOnCorrupt) {
        rethrow;
      }
      // 读取阶段损坏密文回退为空避免阻塞启动，但拒绝在未知状态下覆写已有密文。
    }
    return CredentialVault.empty;
  }
}
