import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../ai/contracts/ai_error.dart';
import '../../ai/contracts/cancellation_token.dart';
import '../../ai/contracts/tool_approval.dart';
import '../../ai/mcp/guarded_mcp_tool_executor.dart';
import '../../ai/tools/builtin_computer_use_tool.dart';
import '../../ai/tools/builtin_shell_tool.dart';
import '../../ai/tools/computer_use_driver.dart';
import '../../ai/tools/computer_use_environment.dart';
import '../../ai/tools/shell_environment.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import '../../l10n/app_localizations_zh.dart';
import '../../models/attachment.dart';
import '../../models/message.dart';
import '../ai_service.dart';
import '../background_compute_worker.dart';
import '../conversation_service.dart';
import '../full_backup_service.dart';
import '../preset_repository.dart';
import '../settings_service.dart';
import 'phone_link_crypto.dart';
import 'phone_link_models.dart';

typedef HostPairedDevicesChanged = Future<void> Function(
  List<PairedClientDevice> devices,
);

/// 电脑端局域网手机连接服务（HTTP + WebSocket）。
///
/// 职责：
/// 1. 仅监听并接受私有局域网 / 回环客户端连接。
/// 2. 提供 6 位一次性配对码 + X25519/AES-GCM 配对接口。
/// 3. 提供加密的整库备份拉取/推送同步接口与跨设备对话接力接口。
/// 4. 通过加密 WebSocket 代理手机端远程对话执行（复用电脑端模型、Shell 与 MCP），
///    并在触发 Shell/MCP 权限确认时实时回传手机端弹窗审批。
class PhoneLinkHostServer {
  PhoneLinkHostServer({
    required this.hostId,
    required this.hostName,
    AIService? aiService,
    SettingsService? settingsService,
    FullBackupService? fullBackupService,
    ConversationService? conversationService,
    this.shellEnvironmentOverride,
    this.computerUseEnvironmentOverride,
    this.computerUseDriverOverride,
    this.onPairedDevicesChanged,
    this.onConnectedDevicesChanged,
    this.onIncomingHandoff,
    this.onLiveConversationUpdate,
    this.onFullBackupRestored,
    this.l10nProvider,
    this.autoSyncEnabledProvider,
  }) : _aiService = aiService ?? AIService(),
       _settingsService = settingsService ?? SettingsService(),
       _fullBackupService = fullBackupService ?? FullBackupService(),
       _conversationService = conversationService ?? ConversationService();

  final String hostId;
  final String hostName;
  final AIService _aiService;
  final SettingsService _settingsService;
  final FullBackupService _fullBackupService;
  final ConversationService _conversationService;
  final ShellEnvironment? shellEnvironmentOverride;
  final ComputerUseEnvironment? computerUseEnvironmentOverride;
  final ComputerUseDriver? computerUseDriverOverride;

  final HostPairedDevicesChanged? onPairedDevicesChanged;
  final void Function(Set<String> connectedDeviceIds)? onConnectedDevicesChanged;
  final void Function(PhoneLinkHandoffEvent event)? onIncomingHandoff;
  final void Function(PhoneLinkLiveUpdateEvent event)? onLiveConversationUpdate;
  final Future<void> Function(FullBackupRestoreResult result)? onFullBackupRestored;
  final AppLocalizations Function()? l10nProvider;
  final bool Function()? autoSyncEnabledProvider;

  bool get _isAutoSyncEnabled => autoSyncEnabledProvider?.call() ?? true;

  HttpServer? _server;
  String _pairingCode = '';
  DateTime _pairingExpiresAt = DateTime.fromMillisecondsSinceEpoch(0);
  int _failedPairAttempts = 0;

  final Map<String, PairedClientDevice> _devicesById = {};
  final Map<String, WebSocket> _socketsByDeviceId = {};
  final Map<String, _ActiveRemoteRun> _activeRemoteRuns = {};
  final Map<String, Completer<ToolApprovalDecision>> _pendingApprovals = {};
  final ConversationToolApprovalMemory _remoteApprovalMemory =
      ConversationToolApprovalMemory();

  bool get isRunning => _server != null;
  int get port => _server?.port ?? 0;
  String get pairingCode => _pairingCode;
  DateTime get pairingExpiresAt => _pairingExpiresAt;

  List<PairedClientDevice> get pairedDevices =>
      List<PairedClientDevice>.unmodifiable(_devicesById.values);

  Set<String> get connectedDeviceIds =>
      Set<String>.unmodifiable(_socketsByDeviceId.keys);

  void loadPairedDevices(List<PairedClientDevice> devices) {
    _devicesById
      ..clear()
      ..addEntries(devices.map((d) => MapEntry(d.deviceId, d)));
  }

  /// 刷新 6 位一次性配对码并重置错误计数。
  String rotatePairingCode() {
    _pairingCode = PhoneLinkCrypto.generatePairingCode();
    _pairingExpiresAt = DateTime.now().add(PhoneLinkProtocol.pairingCodeTtl);
    _failedPairAttempts = 0;
    return _pairingCode;
  }

  Future<int> start({
    int preferredPort = PhoneLinkProtocol.defaultPort,
    InternetAddress? bindAddress,
  }) async {
    if (_server != null) return _server!.port;
    final addr = bindAddress ?? InternetAddress.anyIPv4;
    try {
      _server = await HttpServer.bind(addr, preferredPort, shared: false);
    } on SocketException {
      _server = await HttpServer.bind(addr, 0, shared: false);
    }
    rotatePairingCode();
    _server!.listen(_handleHttpRequest, onError: (_) {});
    return _server!.port;
  }

  Future<void> stop() async {
    for (final run in _activeRemoteRuns.values) {
      run.token.cancel();
    }
    _activeRemoteRuns.clear();

    for (final completer in _pendingApprovals.values) {
      if (!completer.isCompleted) {
        completer.completeError(
          const AIError(
            type: AIErrorType.cancelled,
            message: 'Request cancelled',
          ),
        );
      }
    }
    _pendingApprovals.clear();

    final sockets = List<WebSocket>.of(_socketsByDeviceId.values);
    _socketsByDeviceId.clear();
    for (final ws in sockets) {
      try {
        await ws.close();
      } catch (_) {}
    }
    onConnectedDevicesChanged?.call(const {});

    final server = _server;
    _server = null;
    await server?.close(force: true);
  }

  Future<void> revokeDevice(String deviceId) async {
    _devicesById.remove(deviceId);
    _cancelDeviceRunsAndApprovals(deviceId);
    final ws = _socketsByDeviceId.remove(deviceId);
    if (ws != null) {
      try {
        await ws.close();
      } catch (_) {}
      onConnectedDevicesChanged?.call(connectedDeviceIds);
    }
    await onPairedDevicesChanged?.call(pairedDevices);
  }

  /// 电脑端主动将当前对话通过加密 WebSocket 接力推送到已连接的手机端（原地同 ID 流转并弹窗提示）。
  Future<int> pushConversationToConnectedPhones(
    String conversationId,
    AppLocalizations l10n,
  ) async {
    if (_socketsByDeviceId.isEmpty) {
      throw StateError('No connected phone devices');
    }
    return _broadcastConversationArchive(
      conversationId,
      l10n,
      openPrompt: true,
    );
  }

  /// 静默将电脑端发生变更的会话实时同步到所有在线手机（不弹窗，同一会话原地更新）。
  Future<int> broadcastConversationUpsert(
    String conversationId, {
    AppLocalizations? l10n,
    String? excludeDeviceId,
  }) async {
    if (_socketsByDeviceId.isEmpty) return 0;
    final conv = await _conversationService.getConversationById(conversationId);
    if (conv == null ||
        conv.messages.isEmpty ||
        conv.messages.any((m) => m.status == MessageStatus.sending)) {
      return 0;
    }
    return _broadcastConversationArchive(
      conversationId,
      l10n ?? _resolveL10n(),
      openPrompt: false,
      excludeDeviceId: excludeDeviceId,
    );
  }

  /// 将电脑端删除会话的操作同步到所有在线手机。
  Future<int> broadcastConversationDelete(
    String conversationId, {
    String? excludeDeviceId,
  }) async {
    if (_socketsByDeviceId.isEmpty || conversationId.isEmpty) return 0;
    final payload = <String, dynamic>{
      'type': 'conv_delete',
      'conversationId': conversationId,
      'fromDeviceName': hostName,
    };
    var sent = 0;
    for (final entry in _socketsByDeviceId.entries.toList()) {
      if (excludeDeviceId != null && entry.key == excludeDeviceId) continue;
      final device = _devicesById[entry.key];
      if (device == null) continue;
      await _sendEncryptedWs(entry.value, device, payload);
      sent++;
    }
    return sent;
  }

  /// 主动向所有已连接手机重新广播本地同步清单，触发增量补齐。
  Future<void> triggerSyncManifestToAllConnected() async {
    if (!_isAutoSyncEnabled || _socketsByDeviceId.isEmpty) return;
    for (final entry in _socketsByDeviceId.entries.toList()) {
      final device = _devicesById[entry.key];
      if (device == null) continue;
      await _sendSyncManifest(entry.value, device);
    }
  }

  Future<int> _broadcastConversationArchive(
    String conversationId,
    AppLocalizations l10n, {
    required bool openPrompt,
    String? excludeDeviceId,
    String? targetDeviceId,
  }) async {
    final conv = await _conversationService.getConversationById(conversationId);
    if (conv == null) return 0;
    if (!openPrompt &&
        conv.messages.any((m) => m.status == MessageStatus.sending)) {
      return 0;
    }
    final archiveBytes = await _conversationService.exportConversationArchive(
      conversationId,
      l10n,
      includeCharacter: true,
    );
    final archiveBase64 = await BackgroundComputeWorker.instance.encodeBase64(
      archiveBytes is Uint8List
          ? archiveBytes
          : Uint8List.fromList(archiveBytes),
    );
    final payload = <String, dynamic>{
      'type': openPrompt ? 'handoff_push' : 'conv_upsert',
      'conversationId': conv.id,
      'fromDeviceName': hostName,
      'title': conv.title,
      'updatedAtMs': conv.updatedAt.millisecondsSinceEpoch,
      'openPrompt': openPrompt,
      'archiveBase64': archiveBase64,
    };

    var sent = 0;
    for (final entry in _socketsByDeviceId.entries.toList()) {
      if (targetDeviceId != null && entry.key != targetDeviceId) continue;
      if (excludeDeviceId != null && entry.key == excludeDeviceId) continue;
      final device = _devicesById[entry.key];
      if (device == null) continue;
      await _sendEncryptedWs(entry.value, device, payload);
      sent++;
    }
    return sent;
  }

  Future<void> _sendSyncManifest(
    WebSocket socket,
    PairedClientDevice device,
  ) async {
    if (!_isAutoSyncEnabled) return;
    try {
      final manifest = await _conversationService.getConversationSyncManifest();
      final items = manifest
          .where((entry) => entry.messageCount > 0)
          .map(
            (entry) => <String, dynamic>{
              'id': entry.id,
              'updatedAtMs': entry.updatedAtMs,
              'messageCount': entry.messageCount,
            },
          )
          .toList(growable: false);
      await _sendEncryptedWs(socket, device, <String, dynamic>{
        'type': 'sync_manifest',
        'conversations': items,
      });
    } catch (_) {}
  }

  Future<void> _handleSyncManifest(
    PairedClientDevice device,
    Map<String, dynamic> message,
  ) async {
    if (!_isAutoSyncEnabled) return;
    final rawList = message['conversations'];
    final peerById = <String, ({int updatedAtMs, int messageCount})>{};
    if (rawList is List) {
      for (final item in rawList) {
        if (item is! Map) continue;
        final id = item['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final updatedAtMs = (item['updatedAtMs'] is num)
            ? (item['updatedAtMs'] as num).toInt()
            : 0;
        final messageCount = (item['messageCount'] is num)
            ? (item['messageCount'] as num).toInt()
            : 0;
        peerById[id] = (updatedAtMs: updatedAtMs, messageCount: messageCount);
      }
    }

    final localManifest = await _conversationService
        .getConversationSyncManifest();
    final l10n = _resolveL10n();
    for (final local in localManifest) {
      if (local.messageCount <= 0) continue;
      final peer = peerById[local.id];
      final localIsNewer =
          peer == null ||
          local.updatedAtMs > peer.updatedAtMs ||
          (local.updatedAtMs == peer.updatedAtMs &&
              local.messageCount > peer.messageCount);
      if (!localIsNewer) continue;
      try {
        await _broadcastConversationArchive(
          local.id,
          l10n,
          openPrompt: false,
          targetDeviceId: device.deviceId,
        );
      } catch (_) {}
    }
  }

  Future<PhoneLinkHostCapabilities> buildCapabilities() async {
    final config = await _settingsService.getActivePlatformConfig();
    final shellEnabled = await _settingsService.getBuiltinShellEnabled();
    final mcpServers = await _settingsService.getMcpServers();
    final shellEnv =
        shellEnvironmentOverride ?? ShellEnvironmentDetector.detectCached();

    return PhoneLinkHostCapabilities(
      hostId: hostId,
      hostName: hostName,
      platform: shellEnv.platform.displayName,
      activePlatformName: config.apiType,
      activeModel: config.model,
      availableShells: shellEnv.shells.map((s) => s.displayName).toList(),
      shellEnabled: shellEnabled && shellEnv.isSupported,
      mcpServerCount: mcpServers.where((s) => s.enabled).length,
    );
  }

  Future<void> _handleHttpRequest(HttpRequest request) async {
    try {
      final remoteIp = request.connectionInfo?.remoteAddress.address ?? '';
      if (!isAllowedLanAddress(remoteIp)) {
        await _writeJson(
          request.response,
          HttpStatus.forbidden,
          {'error': 'LAN connections only'},
        );
        return;
      }

      final path = request.uri.path;
      final method = request.method.toUpperCase();

      if (method == 'POST' && path == '/api/v1/pair') {
        await _handlePair(request);
        return;
      }

      final device = _authenticateRequest(request);
      if (device == null) {
        await _writeJson(
          request.response,
          HttpStatus.unauthorized,
          {'error': 'Unauthorized device'},
        );
        return;
      }

      if (method == 'GET' && path == '/api/v1/ws') {
        await _handleWebSocket(request, device);
        return;
      }
      if (method == 'GET' && path == '/api/v1/status') {
        final caps = await buildCapabilities();
        await _writeJson(request.response, HttpStatus.ok, caps.toJson());
        return;
      }
      if (method == 'GET' && path == '/api/v1/sync/backup') {
        await _handleSyncDownload(request, device);
        return;
      }
      if (method == 'POST' && path == '/api/v1/sync/backup') {
        await _handleSyncUpload(request, device);
        return;
      }
      if (method == 'POST' && path == '/api/v1/handoff') {
        await _handleIncomingHandoff(request, device);
        return;
      }

      await _writeJson(
        request.response,
        HttpStatus.notFound,
        {'error': 'Not found'},
      );
    } catch (e) {
      try {
        await _writeJson(
          request.response,
          HttpStatus.internalServerError,
          {'error': e.toString()},
        );
      } catch (_) {}
    }
  }

  PairedClientDevice? _authenticateRequest(HttpRequest request) {
    final auth = request.headers.value(HttpHeaders.authorizationHeader) ?? '';
    final deviceId = request.headers.value('x-lumenflow-device-id') ?? '';
    if (!auth.startsWith('Bearer ') || deviceId.isEmpty) return null;
    final token = auth.substring(7).trim();
    final device = _devicesById[deviceId];
    if (device == null) return null;
    if (!PhoneLinkCrypto.constantTimeEquals(device.authToken, token)) {
      return null;
    }
    return device;
  }

  Future<void> _handlePair(HttpRequest request) async {
    final body = await _readJsonBody(request);
    final code = (body['code']?.toString() ?? '').trim();
    final deviceId = (body['deviceId']?.toString() ?? '').trim();
    final deviceName = (body['deviceName']?.toString() ?? 'Mobile').trim();
    final clientPublicKey = (body['clientPublicKey']?.toString() ?? '').trim();

    if (deviceId.isEmpty || clientPublicKey.isEmpty) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'error': 'Missing pairing fields'},
      );
      return;
    }

    if (DateTime.now().isAfter(_pairingExpiresAt)) {
      rotatePairingCode();
      await _writeJson(
        request.response,
        HttpStatus.gone,
        {'error': 'Pairing code expired'},
      );
      return;
    }

    if (!PhoneLinkCrypto.constantTimeEquals(code, _pairingCode)) {
      _failedPairAttempts++;
      if (_failedPairAttempts >= PhoneLinkProtocol.maxPairingAttempts) {
        rotatePairingCode();
      }
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'error': 'Invalid pairing code'},
      );
      return;
    }

    final serverKeyPair = await PhoneLinkCrypto.generateEphemeralKeyPair();
    final serverPublicKey = await PhoneLinkCrypto.extractPublicKeyBase64(
      serverKeyPair,
    );
    final sharedSecret = await PhoneLinkCrypto.deriveSharedSecretBase64(
      localKeyPair: serverKeyPair,
      remotePublicKeyBase64: clientPublicKey,
      pairingCode: code,
    );
    final authToken = PhoneLinkCrypto.generateRandomToken();

    final device = PairedClientDevice(
      deviceId: deviceId,
      deviceName: deviceName.isEmpty ? 'Mobile' : deviceName,
      authToken: authToken,
      sharedSecretBase64: sharedSecret,
      pairedAt: DateTime.now(),
      lastSeenAt: DateTime.now(),
    );
    _devicesById[device.deviceId] = device;
    // 配对成功后立即轮换一次性配对码，防止重放。
    rotatePairingCode();
    await onPairedDevicesChanged?.call(pairedDevices);

    final encryptedBundle = await PhoneLinkCrypto.encryptJson(
      <String, dynamic>{
        'authToken': authToken,
        'hostId': hostId,
        'hostName': hostName,
      },
      sharedSecret,
    );

    await _writeJson(request.response, HttpStatus.ok, <String, dynamic>{
      'serverPublicKey': serverPublicKey,
      'encryptedBundle': encryptedBundle,
    });
  }

  Future<void> _handleSyncDownload(
    HttpRequest request,
    PairedClientDevice device,
  ) async {
    final passphrase = await PhoneLinkCrypto.deriveBackupPassphrase(
      device.sharedSecretBase64,
    );
    final exported = await _fullBackupService.exportFullBackup(
      passphrase: passphrase,
    );
    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.binary
      ..headers.set('x-lumenflow-conversations', '${exported.conversationCount}')
      ..headers.set('x-lumenflow-memories', '${exported.globalMemoryCount}')
      ..add(exported.bytes);
    await request.response.close();
  }

  Future<void> _handleSyncUpload(
    HttpRequest request,
    PairedClientDevice device,
  ) async {
    final bytes = await _readBinaryBody(request);
    final passphrase = await PhoneLinkCrypto.deriveBackupPassphrase(
      device.sharedSecretBase64,
    );
    final restored = await _fullBackupService.importFullBackup(
      bytes,
      passphrase: passphrase,
    );
    await onFullBackupRestored?.call(restored);
    await _writeJson(request.response, HttpStatus.ok, <String, dynamic>{
      'conversations': restored.conversationCount,
      'memories': restored.globalMemoryCount,
      'files': restored.restoredFileCount,
    });
  }

  Future<void> _handleIncomingHandoff(
    HttpRequest request,
    PairedClientDevice device,
  ) async {
    final envelope = await _readJsonBody(request);
    final payload = await PhoneLinkCrypto.decryptJson(
      envelope,
      device.sharedSecretBase64,
    );
    final archiveBase64 = payload['archiveBase64']?.toString() ?? '';
    if (archiveBase64.isEmpty) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'error': 'Empty handoff archive'},
      );
      return;
    }

    final openPrompt = payload['openPrompt'] != false;
    final bytes = await BackgroundComputeWorker.instance.decodeBase64(
      archiveBase64,
    );
    final l10n = _resolveL10n();
    final upserted = await _conversationService.upsertSyncedConversationArchive(
      bytes: bytes,
      l10n: l10n,
      settingsService: _settingsService,
      forceOverwrite: openPrompt,
    );
    final imported = upserted.conversation;
    if (upserted.applied) {
      if (imported.promptPresetEnabled) {
        try {
          await PresetRepository.instance.ensureLoaded(force: true);
        } catch (_) {}
      }
      _conversationService.clearCache();
      final now = DateTime.now();
      onLiveConversationUpdate?.call(
        PhoneLinkLiveUpdateEvent(
          type: PhoneLinkLiveUpdateType.upsert,
          conversationId: imported.id,
          title: imported.title,
          fromDeviceName: device.deviceName,
          receivedAt: now,
        ),
      );
    }
    if (openPrompt) {
      onIncomingHandoff?.call(
        PhoneLinkHandoffEvent(
          conversationId: imported.id,
          title: imported.title,
          fromDeviceName: device.deviceName,
          receivedAt: DateTime.now(),
        ),
      );
    }
    await _writeJson(request.response, HttpStatus.ok, <String, dynamic>{
      'conversationId': imported.id,
      'title': imported.title,
    });
  }

  Future<void> _handleWebSocket(
    HttpRequest request,
    PairedClientDevice device,
  ) async {
    final socket = await WebSocketTransformer.upgrade(request);
    // 开启 WebSocket 协议层心跳保活，防止长对话期间局域网/移动端 Wi-Fi 静默回收空闲连接。
    socket.pingInterval = const Duration(seconds: 15);
    final previous = _socketsByDeviceId[device.deviceId];
    if (previous != null && previous != socket) {
      try {
        await previous.close();
      } catch (_) {}
    }

    _socketsByDeviceId[device.deviceId] = socket;
    _devicesById[device.deviceId] = device.copyWith(lastSeenAt: DateTime.now());
    onConnectedDevicesChanged?.call(connectedDeviceIds);

    // 连接建立后主动发送本地会话清单，实现跨设备断线重连后的自动双向增量补齐。
    unawaited(_sendSyncManifest(socket, device));

    var receiveQueue = Future<void>.value();
    socket.listen(
      (dynamic raw) {
        if (raw is! String) return;
        receiveQueue = receiveQueue
            .then((_) => _handleWsFrame(socket, device, raw))
            .catchError((Object _) {});
      },
      onDone: () => _handleSocketClosed(device.deviceId, socket),
      onError: (_) => _handleSocketClosed(device.deviceId, socket),
      cancelOnError: true,
    );
  }

  void _handleSocketClosed(String deviceId, WebSocket socket) {
    final wasActive = identical(_socketsByDeviceId[deviceId], socket);
    if (wasActive) {
      _socketsByDeviceId.remove(deviceId);
      onConnectedDevicesChanged?.call(connectedDeviceIds);
    }
    /*
     * 仅在断开的是当前活跃连接时取消该设备的在途远程任务与挂起审批，
     * 避免重连替换旧 socket 时误杀新连接上的会话，同时杜绝断线后僵尸任务继续运行。
     */
    if (wasActive) {
      _cancelDeviceRunsAndApprovals(deviceId, onlyForSocket: socket);
    }
  }

  void _cancelDeviceRunsAndApprovals(
    String deviceId, {
    WebSocket? onlyForSocket,
  }) {
    for (final entry in _activeRemoteRuns.entries.toList()) {
      final run = entry.value;
      if (run.deviceId != deviceId) continue;
      if (onlyForSocket != null && !identical(run.socket, onlyForSocket)) {
        continue;
      }
      _activeRemoteRuns.remove(entry.key);
      run.token.cancel();
    }

    for (final entry in _pendingApprovals.entries.toList()) {
      if (entry.key.startsWith('$deviceId:')) {
        final completer = _pendingApprovals.remove(entry.key);
        if (completer != null && !completer.isCompleted) {
          completer.completeError(
            const AIError(
              type: AIErrorType.cancelled,
              message: 'Request cancelled',
            ),
          );
        }
      }
    }
  }

  Future<void> _handleWsFrame(
    WebSocket socket,
    PairedClientDevice device,
    String raw,
  ) async {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final message = await PhoneLinkCrypto.decryptJson(
        decoded.cast<String, dynamic>(),
        device.sharedSecretBase64,
      );
      final type = message['type']?.toString() ?? '';

      switch (type) {
        case 'ping':
          await _sendEncryptedWs(socket, device, {'type': 'pong'});
          return;
        case 'approval_response':
          final approvalId = message['approvalId']?.toString() ?? '';
          final decisionName = message['decision']?.toString() ?? 'deny';
          final completer = _pendingApprovals.remove('${device.deviceId}:$approvalId');
          if (completer != null && !completer.isCompleted) {
            completer.complete(_parseDecision(decisionName));
          }
          return;
        case 'remote_chat_cancel':
          final requestId = message['requestId']?.toString() ?? '';
          final active = _activeRemoteRuns[requestId];
          if (active != null && active.deviceId == device.deviceId) {
            _activeRemoteRuns.remove(requestId);
            active.token.cancel();
          }
          return;
        case 'remote_chat_start':
          unawaited(_runRemoteChat(socket, device, message));
          return;
        case 'sync_manifest':
          unawaited(_handleSyncManifest(device, message));
          return;
        case 'conv_upsert':
          await _handleIncomingConvUpsert(device, message);
          return;
        case 'conv_delete':
          await _handleIncomingConvDelete(device, message);
          return;
      }
    } catch (_) {
      // Ignore malformed / tampered frames.
    }
  }

  Future<void> _handleIncomingConvUpsert(
    PairedClientDevice device,
    Map<String, dynamic> message,
  ) async {
    final openPrompt = message['openPrompt'] == true;
    if (!openPrompt && !_isAutoSyncEnabled) return;
    final archiveBase64 = message['archiveBase64']?.toString() ?? '';
    if (archiveBase64.isEmpty) return;

    try {
      final bytes = await BackgroundComputeWorker.instance.decodeBase64(
        archiveBase64,
      );
      final l10n = _resolveL10n();
      final result = await _conversationService.upsertSyncedConversationArchive(
        bytes: bytes,
        l10n: l10n,
        settingsService: _settingsService,
        forceOverwrite: openPrompt,
      );
      final merged = result.conversation;
      if (result.applied) {
        if (merged.promptPresetEnabled) {
          try {
            await PresetRepository.instance.ensureLoaded(force: true);
          } catch (_) {}
        }
        _conversationService.clearCache();
        onLiveConversationUpdate?.call(
          PhoneLinkLiveUpdateEvent(
            type: PhoneLinkLiveUpdateType.upsert,
            conversationId: merged.id,
            title: merged.title,
            fromDeviceName: device.deviceName,
            receivedAt: DateTime.now(),
          ),
        );
        // 若连接了多台手机，转发给其他在线手机保持一致。
        if (_socketsByDeviceId.length > 1) {
          unawaited(
            broadcastConversationUpsert(
              merged.id,
              l10n: l10n,
              excludeDeviceId: device.deviceId,
            ),
          );
        }
      }
      if (openPrompt) {
        onIncomingHandoff?.call(
          PhoneLinkHandoffEvent(
            conversationId: merged.id,
            title: merged.title,
            fromDeviceName: device.deviceName,
            receivedAt: DateTime.now(),
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _handleIncomingConvDelete(
    PairedClientDevice device,
    Map<String, dynamic> message,
  ) async {
    if (!_isAutoSyncEnabled) return;
    final conversationId = message['conversationId']?.toString() ?? '';
    if (conversationId.isEmpty) return;
    try {
      await _conversationService.runWithoutSyncBroadcast(
        () => _conversationService.deleteConversation(conversationId),
      );
      _conversationService.clearCache();
      onLiveConversationUpdate?.call(
        PhoneLinkLiveUpdateEvent(
          type: PhoneLinkLiveUpdateType.delete,
          conversationId: conversationId,
          fromDeviceName: device.deviceName,
          receivedAt: DateTime.now(),
        ),
      );
      if (_socketsByDeviceId.length > 1) {
        unawaited(
          broadcastConversationDelete(
            conversationId,
            excludeDeviceId: device.deviceId,
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _runRemoteChat(
    WebSocket socket,
    PairedClientDevice device,
    Map<String, dynamic> payload,
  ) async {
    final requestId = payload['requestId']?.toString() ?? '';
    if (requestId.isEmpty) return;

    // 同一 requestId 已在执行中时直接忽略重复启动请求，既不取消旧任务也不启动第二个并发任务。
    if (_activeRemoteRuns.containsKey(requestId)) {
      return;
    }

    final cancelToken = CancellationToken();
    _activeRemoteRuns[requestId] = _ActiveRemoteRun(
      deviceId: device.deviceId,
      socket: socket,
      token: cancelToken,
    );

    final messageText = payload['message']?.toString() ?? '';
    final conversationId =
        payload['conversationId']?.toString() ?? 'remote_${device.deviceId}';
    final thinkingMode = payload['thinkingMode'] == true;
    final presetSystemPrompt = payload['presetSystemPrompt']?.toString() ?? '';
    final worldInfoBlock = payload['worldInfoBlock']?.toString() ?? '';
    final beforePresetWorldInfoBlock =
        payload['beforePresetWorldInfoBlock']?.toString() ?? '';
    final afterPresetWorldInfoBlock =
        payload['afterPresetWorldInfoBlock']?.toString() ?? '';
    final globalMemoryBlock = payload['globalMemoryBlock']?.toString() ?? '';
    final memoryBlock = payload['memoryBlock']?.toString() ?? '';
    final rawHistory = payload['history'];
    final history = <Message>[];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is Map) {
          try {
            history.add(Message.fromJson(item.cast<String, dynamic>()));
          } catch (_) {}
        }
      }
    }

    final l10n = _resolveL10n();

    Future<ToolApprovalDecision> requestRemoteApproval(
      Map<String, dynamic> approvalPayload,
    ) async {
      cancelToken.throwIfCancelled();
      final approvalId = PhoneLinkCrypto.generateRandomToken(byteLength: 12);
      final key = '${device.deviceId}:$approvalId';
      final completer = Completer<ToolApprovalDecision>();
      _pendingApprovals[key] = completer;

      final removeCancel = cancelToken.addListener(() {
        final pending = _pendingApprovals.remove(key);
        if (pending != null && !pending.isCompleted) {
          pending.completeError(
            const AIError(
              type: AIErrorType.cancelled,
              message: 'Request cancelled',
            ),
          );
        }
      });

      try {
        await _sendEncryptedWs(socket, device, <String, dynamic>{
          'type': 'approval_request',
          'requestId': requestId,
          'approvalId': approvalId,
          ...approvalPayload,
        });
        return await completer.future.timeout(
          const Duration(minutes: 3),
          onTimeout: () {
            _pendingApprovals.remove(key);
            return ToolApprovalDecision.deny;
          },
        );
      } finally {
        removeCancel();
        _pendingApprovals.remove(key);
      }
    }

    final doneCompleter = Completer<void>();
    var sendQueue = Future<void>.value();
    StreamSubscription<Map<String, dynamic>>? streamSub;

    WebSocket activeSocket() => _socketsByDeviceId[device.deviceId] ?? socket;

    void enqueueWs(Map<String, dynamic> message) {
      sendQueue = sendQueue
          .then((_) => _sendEncryptedWs(activeSocket(), device, message))
          .catchError((Object _) {});
    }

    // 合并高频流式文本/思考分片（35ms 窗口），大幅降低移动端 WebSocket 与 AES-256-GCM 解密压力。
    String? pendingChunkType;
    final pendingChunkBuffer = StringBuffer();
    Timer? chunkFlushTimer;

    void flushPendingChunks() {
      chunkFlushTimer?.cancel();
      chunkFlushTimer = null;
      if (pendingChunkType == null || pendingChunkBuffer.isEmpty) {
        pendingChunkType = null;
        pendingChunkBuffer.clear();
        return;
      }
      final type = pendingChunkType!;
      final text = pendingChunkBuffer.toString();
      pendingChunkType = null;
      pendingChunkBuffer.clear();
      if (cancelToken.isCancelled) return;
      enqueueWs(<String, dynamic>{
        'type': 'remote_chat_event',
        'requestId': requestId,
        'event': <String, dynamic>{'type': type, 'content': text},
      });
    }

    void enqueueCoalescedEvent(Map<String, dynamic> event) {
      final evType = event['type'] as String?;
      final evContent = event['content'];
      final isCoalescable =
          (evType == 'content' || evType == 'reasoning') &&
          evContent is String &&
          event.length == 2;
      if (!isCoalescable) {
        flushPendingChunks();
        enqueueWs(<String, dynamic>{
          'type': 'remote_chat_event',
          'requestId': requestId,
          'event': event,
        });
        return;
      }
      if (pendingChunkType != null && pendingChunkType != evType) {
        flushPendingChunks();
      }
      pendingChunkType = evType;
      pendingChunkBuffer.write(evContent);
      chunkFlushTimer ??= Timer(
        const Duration(milliseconds: 35),
        flushPendingChunks,
      );
    }

    final removeCancel = cancelToken.addListener(() {
      final sub = streamSub;
      streamSub = null;
      if (sub != null) {
        unawaited(sub.cancel().catchError((Object _) {}));
      }
      if (!doneCompleter.isCompleted) {
        doneCompleter.complete();
      }
    });

    try {
      streamSub = _aiService
          .sendMessageStreaming(
            messageText,
            history,
            attachments: const <Attachment>[],
            thinkingMode: thinkingMode,
            presetSystemPrompt: presetSystemPrompt,
            worldInfoBlock: worldInfoBlock,
            beforePresetWorldInfoBlock: beforePresetWorldInfoBlock,
            afterPresetWorldInfoBlock: afterPresetWorldInfoBlock,
            globalMemoryBlock: globalMemoryBlock,
            memoryBlock: memoryBlock,
            shellEnvironment: shellEnvironmentOverride,
            computerUseEnvironment: computerUseEnvironmentOverride,
            computerUseDriver: computerUseDriverOverride,
            shellApprovalHandler: (ShellCommandRequest req) =>
                requestRemoteApproval(<String, dynamic>{
                  'kind': 'shell',
                  'shellId': req.shell.id,
                  'shellDisplayName': req.shell.displayName,
                  'command': req.command,
                  'workingDirectory': req.workingDirectory,
                  'timeoutSeconds': req.timeout.inSeconds,
                }),
            computerUseApprovalHandler: (ComputerUseApprovalRequest req) =>
                requestRemoteApproval(<String, dynamic>{
                  'kind': 'computer_use',
                  'action': req.action.id,
                  'summary': req.summary,
                  'detailsJson': req.detailsJson,
                  'platformDisplayName': req.platformDisplayName,
                }),
            mcpApprovalHandler: (McpToolApprovalRequest req) =>
                requestRemoteApproval(<String, dynamic>{
                  'kind': 'mcp',
                  'prefixedName': req.prefixedName,
                  'serverId': req.serverId,
                  'serverName': req.serverName,
                  'toolName': req.toolName,
                  'toolTitle': req.toolTitle,
                  'description': req.description,
                  'arguments': req.arguments,
                  'argumentsJson': req.argumentsJson,
                  'annotations': req.annotations,
                }),
            toolApprovalMemory: _remoteApprovalMemory,
            conversationId: conversationId,
            cancellationToken: cancelToken,
            l10n: l10n,
          )
          .listen(
            (event) {
              if (cancelToken.isCancelled) return;
              enqueueCoalescedEvent(event);
            },
            onError: (Object error, StackTrace stackTrace) {
              flushPendingChunks();
              if (!cancelToken.isCancelled) {
                enqueueWs(<String, dynamic>{
                  'type': 'remote_chat_error',
                  'requestId': requestId,
                  'error': error.toString(),
                });
              }
              if (!doneCompleter.isCompleted) {
                doneCompleter.complete();
              }
            },
            onDone: () {
              flushPendingChunks();
              if (!cancelToken.isCancelled) {
                enqueueWs(<String, dynamic>{
                  'type': 'remote_chat_done',
                  'requestId': requestId,
                });
              }
              if (!doneCompleter.isCompleted) {
                doneCompleter.complete();
              }
            },
            cancelOnError: true,
          );

      await doneCompleter.future;
      flushPendingChunks();
      await sendQueue;
    } catch (error) {
      flushPendingChunks();
      if (!cancelToken.isCancelled) {
        enqueueWs(<String, dynamic>{
          'type': 'remote_chat_error',
          'requestId': requestId,
          'error': error.toString(),
        });
        await sendQueue;
      }
    } finally {
      chunkFlushTimer?.cancel();
      chunkFlushTimer = null;
      removeCancel();
      final sub = streamSub;
      streamSub = null;
      if (sub != null) {
        unawaited(sub.cancel().catchError((Object _) {}));
      }
      if (identical(_activeRemoteRuns[requestId]?.token, cancelToken)) {
        _activeRemoteRuns.remove(requestId);
      }
    }
  }

  Future<void> _sendEncryptedWs(
    WebSocket socket,
    PairedClientDevice device,
    Map<String, dynamic> payload,
  ) async {
    if (socket.readyState != WebSocket.open) return;
    final envelope = await PhoneLinkCrypto.encryptJson(
      payload,
      device.sharedSecretBase64,
    );
    if (socket.readyState != WebSocket.open) return;
    try {
      socket.add(jsonEncode(envelope));
    } catch (_) {
      // Socket may have closed while encrypting a large frame.
    }
  }

  AppLocalizations _resolveL10n() {
    final provided = l10nProvider?.call();
    if (provided != null) return provided;
    return Platform.localeName.toLowerCase().startsWith('zh')
        ? AppLocalizationsZh()
        : AppLocalizationsEn();
  }

  static ToolApprovalDecision _parseDecision(String name) {
    switch (name) {
      case 'allowOnce':
        return ToolApprovalDecision.allowOnce;
      case 'allowForConversation':
        return ToolApprovalDecision.allowForConversation;
      default:
        return ToolApprovalDecision.deny;
    }
  }

  static Future<Map<String, dynamic>> _readJsonBody(HttpRequest request) async {
    final text = await utf8.decoder.bind(request).join();
    if (text.trim().isEmpty) return const {};
    final decoded = jsonDecode(text);
    if (decoded is! Map) return const {};
    return decoded.cast<String, dynamic>();
  }

  static Future<List<int>> _readBinaryBody(HttpRequest request) async {
    final chunks = <int>[];
    await for (final chunk in request) {
      chunks.addAll(chunk);
    }
    return chunks;
  }

  static Future<void> _writeJson(
    HttpResponse response,
    int statusCode,
    Map<String, dynamic> body,
  ) async {
    response
      ..statusCode = statusCode
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    await response.close();
  }
}

class _ActiveRemoteRun {
  const _ActiveRemoteRun({
    required this.deviceId,
    required this.socket,
    required this.token,
  });

  final String deviceId;
  final WebSocket socket;
  final CancellationToken token;
}
