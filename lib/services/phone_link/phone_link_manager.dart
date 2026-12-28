import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../ai/mcp/guarded_mcp_tool_executor.dart';
import '../../ai/tools/builtin_computer_use_tool.dart';
import '../../ai/tools/builtin_shell_tool.dart';
import '../../ai/tools/shell_environment.dart';
import '../../l10n/app_localizations.dart';
import '../conversation_service.dart';
import '../full_backup_service.dart';
import '../preset_repository.dart';
import '../secure_credential_store.dart';
import '../user_service.dart';
import 'phone_link_client.dart';
import 'phone_link_crypto.dart';
import 'phone_link_host_server.dart';
import 'phone_link_models.dart';

/// 局域网手机连接全局协调器（桌面端主机 + 手机端客户端）。
///
/// 1. 配对凭据（authToken 与 X25519 派生的 sharedSecret）存入系统加密存储；
/// 2. 非敏感元信息（设备 ID、是否开启手机端远程代理执行）存入 SharedPreferences；
/// 3. 广播 [incomingHandoffStream] 供聊天界面即时弹出「跨设备对话接力」提示。
class PhoneLinkManager extends ChangeNotifier {
  PhoneLinkManager({
    SecureStorageBackend? secureStorage,
    ShellHostPlatform? platformOverride,
    PhoneLinkHostServer? hostServer,
    PhoneLinkClient? client,
    ConversationService? conversationService,
  }) : _secureStorage = secureStorage ?? FlutterSecureStorageBackend(),
       _platform = platformOverride ?? ShellHostPlatform.current(),
       _customHostServer = hostServer,
       _customClient = client,
       _conversationService = conversationService ?? ConversationService();

  static final PhoneLinkManager instance = PhoneLinkManager();

  static const String _deviceIdPrefKey = 'phone_link_device_id';
  static const String _remoteExecutionPrefKey = 'phone_link_remote_execution';
  static const String _autoSyncPrefKey = 'phone_link_auto_sync';
  static const String _hostEnabledPrefKey = 'phone_link_host_enabled';
  static const String _hostPairedDevicesSecureKey =
      'lumenflow_phone_link_host_devices_v1';
  static const String _clientPairedHostSecureKey =
      'lumenflow_phone_link_client_host_v1';

  final SecureStorageBackend _secureStorage;
  final ShellHostPlatform _platform;
  final PhoneLinkHostServer? _customHostServer;
  final PhoneLinkClient? _customClient;
  final ConversationService _conversationService;

  PhoneLinkHostServer? _hostServer;
  PhoneLinkClient? _client;

  final StreamController<PhoneLinkHandoffEvent> _handoffController =
      StreamController<PhoneLinkHandoffEvent>.broadcast();
  final StreamController<PhoneLinkLiveUpdateEvent> _liveUpdateController =
      StreamController<PhoneLinkLiveUpdateEvent>.broadcast();
  final StreamController<FullBackupRestoreResult> _syncRestoredController =
      StreamController<FullBackupRestoreResult>.broadcast();

  StreamSubscription<ConversationSyncChange>? _localChangeSub;
  final Map<String, Timer> _pendingUpsertTimers = <String, Timer>{};
  Timer? _autoReconnectTimer;
  bool _manualDisconnect = false;
  bool _reconnecting = false;

  bool _initialized = false;
  Future<void>? _initFuture;
  bool _pairedDevicesLoadFailed = false;
  String _deviceId = '';
  String _deviceName = '';
  List<String> _localAddresses = const [];
  String _selectedAddress = '';
  PairedHostConfig? _pairedHost;
  PhoneLinkHostCapabilities? _hostCapabilities;
  PhoneLinkConnectionState _connectionState =
      PhoneLinkConnectionState.disconnected;
  bool _remoteExecutionEnabled = false;
  bool _autoSyncEnabled = true;
  Set<String> _connectedDeviceIds = const {};

  bool get isDesktop => _platform.isDesktop;
  bool get isInitialized => _initialized;
  String get deviceId => _deviceId;
  String get deviceName => _deviceName;

  /// 桌面端主机状态
  bool get isHostRunning => _hostServer?.isRunning ?? false;
  int get hostPort => _hostServer?.port ?? 0;
  List<String> get localAddresses => _localAddresses;
  String get selectedAddress => _selectedAddress;
  String get pairingCode => _hostServer?.pairingCode ?? '';
  DateTime? get pairingExpiresAt => _hostServer?.pairingExpiresAt;
  List<PairedClientDevice> get pairedDevices =>
      _hostServer?.pairedDevices ?? const [];
  Set<String> get connectedDeviceIds => _connectedDeviceIds;

  PhoneLinkPairingPayload? get pairingPayload {
    if (!isHostRunning ||
        !(_hostServer?.isPairingOpen ?? false) ||
        _selectedAddress.isEmpty ||
        pairingCode.isEmpty) {
      return null;
    }
    return PhoneLinkPairingPayload(
      host: _selectedAddress,
      port: hostPort,
      code: pairingCode,
      hostName: _deviceName,
    );
  }

  // 手机端连接状态
  PairedHostConfig? get pairedHost => _pairedHost;
  PhoneLinkConnectionState get connectionState => _connectionState;
  bool get isMobileConnected =>
      _connectionState == PhoneLinkConnectionState.connected;
  PhoneLinkHostCapabilities? get hostCapabilities => _hostCapabilities;
  bool get remoteExecutionEnabled => _remoteExecutionEnabled;
  bool get autoSyncEnabled => _autoSyncEnabled;

  /// 手机端是否处于「通过电脑执行对话」生效态。
  bool get isRemoteExecutionActive =>
      !isDesktop && _remoteExecutionEnabled && _pairedHost != null;

  /// 当前是否具备向对端发送对话接力的条件。
  bool get canSendHandoff =>
      (isDesktop && _connectedDeviceIds.isNotEmpty) ||
      (!isDesktop && _pairedHost != null);

  Stream<PhoneLinkHandoffEvent> get incomingHandoffStream =>
      _handoffController.stream;

  /// 同一对话实时双向流转事件流（不弹窗，供侧栏与打开中的聊天页原地热刷新）。
  Stream<PhoneLinkLiveUpdateEvent> get liveConversationUpdateStream =>
      _liveUpdateController.stream;

  Stream<FullBackupRestoreResult> get incomingSyncStream =>
      _syncRestoredController.stream;

  PhoneLinkClient get client {
    _client ??=
        _customClient ??
        PhoneLinkClient(
          conversationService: _conversationService,
          onConnectionStateChanged: _handleClientConnectionChanged,
          onIncomingHandoff: _emitIncomingHandoff,
          onLiveConversationUpdate: _emitLiveUpdate,
          autoSyncEnabledProvider: () => _autoSyncEnabled,
        );
    return _client!;
  }

  PhoneLinkHostServer get hostServer {
    _hostServer ??=
        _customHostServer ??
        PhoneLinkHostServer(
          hostId: _deviceId.isEmpty ? 'host' : _deviceId,
          hostName: _deviceName.isEmpty ? 'LumenFlow' : _deviceName,
          conversationService: _conversationService,
          onPairedDevicesChanged: _persistPairedDevices,
          onConnectedDevicesChanged: (ids) {
            _connectedDeviceIds = ids;
            notifyListeners();
          },
          onIncomingHandoff: _emitIncomingHandoff,
          onLiveConversationUpdate: _emitLiveUpdate,
          autoSyncEnabledProvider: () => _autoSyncEnabled,
          onFullBackupRestored: (result) async {
            _conversationService.clearCache();
            await PresetRepository.instance.ensureLoaded(force: true);
            await UserService().getUserProfile();
            _emitIncomingSync(result);
            notifyListeners();
          },
        );
    return _hostServer!;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    final inFlight = _initFuture;
    if (inFlight != null) return inFlight;

    final future = _initializeUnlocked();
    _initFuture = future;
    try {
      await future;
    } finally {
      if (identical(_initFuture, future)) {
        _initFuture = null;
      }
    }
  }

  Future<void> _initializeUnlocked() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdPrefKey) ?? '';
    if (id.isEmpty) {
      id = PhoneLinkCrypto.generateRandomToken(byteLength: 16);
      await prefs.setString(_deviceIdPrefKey, id);
    }
    _deviceId = id;
    _deviceName = await _resolveDeviceName();
    _remoteExecutionEnabled = prefs.getBool(_remoteExecutionPrefKey) ?? false;
    _autoSyncEnabled = prefs.getBool(_autoSyncPrefKey) ?? true;

    _attachLocalSyncListener();

    if (isDesktop) {
      await _loadPairedDevices();
      unawaited(refreshLocalAddresses());
      final shouldAutoStart = prefs.getBool(_hostEnabledPrefKey) ?? false;
      if (shouldAutoStart && !isHostRunning) {
        // 后台自动恢复仅开放已配对设备重连，默认关闭新配对窗口，防止局域网无人值守被配对。
        unawaited(
          hostServer
              .start(openPairing: false)
              .then((_) => notifyListeners())
              .catchError((_) {}),
        );
      }
    } else {
      await _loadPairedHost();
      if (_pairedHost != null) {
        _startMobileReconnectLoop();
        unawaited(_tryAutoReconnect());
      }
    }

    _initialized = true;
    notifyListeners();
  }

  void _attachLocalSyncListener() {
    _localChangeSub?.cancel();
    _localChangeSub = _conversationService.syncChanges.listen(
      _handleLocalConversationChange,
    );
  }

  void _handleLocalConversationChange(ConversationSyncChange change) {
    if (!_autoSyncEnabled) return;
    final convId = change.conversationId;
    if (convId.isEmpty) return;

    if (change.type == ConversationSyncChangeType.delete) {
      _pendingUpsertTimers.remove(convId)?.cancel();
      if (isDesktop && _connectedDeviceIds.isNotEmpty) {
        unawaited(hostServer.broadcastConversationDelete(convId));
      } else if (!isDesktop && isMobileConnected) {
        unawaited(client.pushConversationSyncDelete(convId));
      }
      return;
    }

    // 合并 250ms 内同会话的连续写入（消息完成 + 自动标题 + 记忆保存）为一次增量推送。
    _pendingUpsertTimers[convId]?.cancel();
    _pendingUpsertTimers[convId] = Timer(
      const Duration(milliseconds: 250),
      () {
        _pendingUpsertTimers.remove(convId);
        if (!_autoSyncEnabled) return;
        if (isDesktop && _connectedDeviceIds.isNotEmpty) {
          unawaited(hostServer.broadcastConversationUpsert(convId));
        } else if (!isDesktop && isMobileConnected) {
          unawaited(client.pushConversationSyncUpsert(convId));
        }
      },
    );
  }

  /// 应用从后台切回前台时调用：移动端自动重连电脑并触发增量对齐，桌面端刷新同步清单。
  void onAppResumed() {
    if (!_initialized) return;
    if (isDesktop) {
      if (isHostRunning && _autoSyncEnabled) {
        unawaited(hostServer.triggerSyncManifestToAllConnected());
      }
    } else if (_pairedHost != null && !_manualDisconnect) {
      if (isMobileConnected) {
        if (_autoSyncEnabled) {
          unawaited(client.sendSyncManifest());
        }
      } else {
        unawaited(_tryAutoReconnect());
      }
    }
  }

  void _startMobileReconnectLoop() {
    _autoReconnectTimer?.cancel();
    if (isDesktop || _pairedHost == null || _manualDisconnect) return;
    _autoReconnectTimer = Timer.periodic(
      const Duration(seconds: 12),
      (_) {
        if (_pairedHost == null || _manualDisconnect) {
          _autoReconnectTimer?.cancel();
          _autoReconnectTimer = null;
          return;
        }
        if (!isMobileConnected &&
            _connectionState != PhoneLinkConnectionState.connecting) {
          unawaited(_tryAutoReconnect());
        }
      },
    );
  }

  Future<void> _tryAutoReconnect() async {
    if (_reconnecting ||
        isDesktop ||
        _pairedHost == null ||
        _manualDisconnect ||
        isMobileConnected) {
      return;
    }
    _reconnecting = true;
    try {
      await connectToHost();
    } catch (_) {
      // 电脑睡眠或不在同一 Wi-Fi 时静默等待下一次重试或前台唤醒。
    } finally {
      _reconnecting = false;
    }
  }

  Future<void> refreshLocalAddresses() async {
    final addrs = await discoverLocalLanIpv4Addresses();
    _localAddresses = addrs;
    if (_selectedAddress.isEmpty || !addrs.contains(_selectedAddress)) {
      _selectedAddress = addrs.isNotEmpty ? addrs.first : '127.0.0.1';
    }
    notifyListeners();
  }

  void selectAddress(String address) {
    if (_selectedAddress == address) return;
    _selectedAddress = address;
    notifyListeners();
  }

  /// 桌面端：启动局域网配对与同步服务（并记住开启状态以便下次启动自动恢复）。
  Future<void> startHost({bool openPairing = true}) async {
    await initialize();
    await refreshLocalAddresses();
    await hostServer.start(openPairing: openPairing);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hostEnabledPrefKey, true);
    notifyListeners();
  }

  /// 桌面端：停止局域网服务。
  Future<void> stopHost() async {
    await _hostServer?.stop();
    _connectedDeviceIds = const {};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hostEnabledPrefKey, false);
    notifyListeners();
  }

  /// 桌面端：手动刷新一次性 6 位配对码。
  String regeneratePairingCode() {
    final code = hostServer.rotatePairingCode();
    notifyListeners();
    return code;
  }

  /// 桌面端：移除已配对手机设备。
  Future<void> revokeDevice(String deviceId) async {
    await hostServer.revokeDevice(deviceId);
    notifyListeners();
  }

  /// 桌面端：将指定对话推送到当前在线的手机。
  Future<int> pushConversationToMobile(
    String conversationId,
    AppLocalizations l10n,
  ) async {
    return hostServer.pushConversationToConnectedPhones(conversationId, l10n);
  }

  /// 手机端：通过扫描二维码配对并连接电脑。
  Future<PairedHostConfig> pairWithQrString(String rawQr) async {
    final payload = PhoneLinkPairingPayload.tryParse(rawQr);
    if (payload == null) {
      throw const PhoneLinkException('Invalid LumenFlow QR code.');
    }
    return pairManually(
      host: payload.host,
      port: payload.port,
      code: payload.code,
    );
  }

  /// 手机端：手动输入局域网 IP、端口与 6 位配对码配对并连接电脑。
  Future<PairedHostConfig> pairManually({
    required String host,
    required int port,
    required String code,
  }) async {
    await initialize();
    final config = await client.pair(
      host: host,
      port: port,
      code: code,
      deviceId: _deviceId,
      deviceName: _deviceName,
    );
    _pairedHost = config;
    _manualDisconnect = false;
    await _persistPairedHost(config);
    await connectToHost();
    _startMobileReconnectLoop();
    notifyListeners();
    return config;
  }

  /// 手机端：连接已配对的电脑端并拉取其能力摘要。
  Future<void> connectToHost() async {
    await initialize();
    final host = _pairedHost;
    if (host == null) {
      throw const PhoneLinkException('No paired desktop host.');
    }
    _manualDisconnect = false;
    await client.connect(host);
    _startMobileReconnectLoop();
    try {
      _hostCapabilities = await client.fetchHostCapabilities();
    } catch (_) {
      // Non-fatal; status card can still render with paired host info.
    }
    notifyListeners();
  }

  Future<void> disconnectFromHost() async {
    _manualDisconnect = true;
    _autoReconnectTimer?.cancel();
    _autoReconnectTimer = null;
    await _client?.disconnect();
    notifyListeners();
  }

  Future<void> unpairHost() async {
    await disconnectFromHost();
    _pairedHost = null;
    _hostCapabilities = null;
    _remoteExecutionEnabled = false;
    await _secureStorage.delete(_clientPairedHostSecureKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_remoteExecutionPrefKey, false);
    notifyListeners();
  }

  Future<void> setRemoteExecutionEnabled(bool enabled) async {
    _remoteExecutionEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_remoteExecutionPrefKey, enabled);
    notifyListeners();
  }

  Future<void> setAutoSyncEnabled(bool enabled) async {
    _autoSyncEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoSyncPrefKey, enabled);
    notifyListeners();
    if (enabled) {
      if (isDesktop && isHostRunning) {
        unawaited(hostServer.triggerSyncManifestToAllConnected());
      } else if (!isDesktop && isMobileConnected) {
        unawaited(client.sendSyncManifest());
      }
    }
  }

  /// 手机端注册远程终端 / MCP / Computer Use 权限审批弹窗回调。
  void registerMobileApprovalHandlers({
    ShellApprovalCallback? onShellApproval,
    McpApprovalCallback? onMcpApproval,
    ComputerUseApprovalCallback? onComputerUseApproval,
  }) {
    client.setApprovalHandlers(
      onShellApproval: onShellApproval,
      onMcpApproval: onMcpApproval,
      onComputerUseApproval: onComputerUseApproval,
    );
  }

  Future<FullBackupRestoreResult> syncPullFromHost() async {
    await initialize();
    final restored = await client.pullFullSyncFromHost();
    ConversationService().clearCache();
    await PresetRepository.instance.ensureLoaded(force: true);
    await UserService().getUserProfile();
    _emitIncomingSync(restored);
    notifyListeners();
    return restored;
  }

  Future<FullBackupExportResult> syncPushToHost() async {
    await initialize();
    return client.pushFullSyncToHost();
  }

  Future<void> pushConversationToHost(
    String conversationId,
    AppLocalizations l10n,
  ) async {
    await initialize();
    await client.pushConversationHandoff(conversationId, l10n);
  }

  void _handleClientConnectionChanged(PhoneLinkConnectionState next) {
    _connectionState = next;
    notifyListeners();
  }

  void _emitIncomingHandoff(PhoneLinkHandoffEvent event) {
    if (!_handoffController.isClosed) {
      _handoffController.add(event);
    }
  }

  void _emitLiveUpdate(PhoneLinkLiveUpdateEvent event) {
    if (!_liveUpdateController.isClosed) {
      _liveUpdateController.add(event);
    }
  }

  void _emitIncomingSync(FullBackupRestoreResult result) {
    if (!_syncRestoredController.isClosed) {
      _syncRestoredController.add(result);
    }
  }

  Future<void> _loadPairedDevices() async {
    try {
      final raw = await _secureStorage.read(_hostPairedDevicesSecureKey);
      _pairedDevicesLoadFailed = false;
      if (raw == null || raw.trim().isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        _pairedDevicesLoadFailed = true;
        return;
      }
      final list = decoded
          .whereType<Map<Object?, Object?>>()
          .map((m) => PairedClientDevice.fromJson(m.cast<String, dynamic>()))
          .where((d) => d.deviceId.isNotEmpty && d.authToken.isNotEmpty)
          .toList(growable: false);
      hostServer.loadPairedDevices(list);
    } catch (_) {
      _pairedDevicesLoadFailed = true;
    }
  }

  Future<void> _persistPairedDevices(List<PairedClientDevice> devices) async {
    if (_pairedDevicesLoadFailed) {
      throw StateError(
        'Refusing to overwrite paired devices after secure storage load failure',
      );
    }
    final encoded = jsonEncode(devices.map((d) => d.toJson()).toList());
    await _secureStorage.write(_hostPairedDevicesSecureKey, encoded);
  }

  Future<void> _loadPairedHost() async {
    try {
      final raw = await _secureStorage.read(_clientPairedHostSecureKey);
      if (raw == null || raw.trim().isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final config = PairedHostConfig.fromJson(decoded.cast<String, dynamic>());
      if (config.host.isNotEmpty && config.authToken.isNotEmpty) {
        _pairedHost = config;
        client.setHostConfig(config);
      }
    } catch (_) {}
  }

  Future<void> _persistPairedHost(PairedHostConfig config) async {
    await _secureStorage.write(
      _clientPairedHostSecureKey,
      jsonEncode(config.toJson()),
    );
  }

  Future<String> _resolveDeviceName() async {
    String? validHostname;
    try {
      final raw = Platform.localHostname.trim();
      final lower = raw.toLowerCase();
      final isGeneric =
          raw.isEmpty ||
          lower == 'localhost' ||
          lower == 'localhost.localdomain' ||
          lower == '127.0.0.1' ||
          lower == '::1' ||
          lower == 'unknown';
      if (!isGeneric) {
        validHostname = raw;
      }
    } catch (_) {}

    if (validHostname != null) {
      return validHostname;
    }

    try {
      final profile = await UserService().getUserProfile();
      final username = profile.username.trim();
      if (username.isNotEmpty) {
        return '$username · ${_platform.displayName}';
      }
    } catch (_) {}

    return _platform.displayName;
  }

  @override
  void dispose() {
    _localChangeSub?.cancel();
    _autoReconnectTimer?.cancel();
    for (final timer in _pendingUpsertTimers.values) {
      timer.cancel();
    }
    _pendingUpsertTimers.clear();
    final server = _hostServer;
    _hostServer = null;
    if (server != null) {
      unawaited(server.stop().catchError((Object _) {}));
    }
    final client = _client;
    _client = null;
    if (client != null) {
      unawaited(client.dispose().catchError((Object _) {}));
    }
    _handoffController.close();
    _liveUpdateController.close();
    _syncRestoredController.close();
    super.dispose();
  }
}
