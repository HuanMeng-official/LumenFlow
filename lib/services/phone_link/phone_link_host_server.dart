import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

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
import '../world_info_service.dart';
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
  Future<int>? _startFuture;
  int _serverGeneration = 0;
  String _pairingCode = '';
  bool _pairingOpen = false;
  DateTime _pairingExpiresAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _pairingLockoutUntil = DateTime.fromMillisecondsSinceEpoch(0);
  int _failedPairAttempts = 0;
  bool _pairingInProgress = false;

  static const int _maxPairBodyBytes = 16 * 1024;
  static const int _maxHandoffBodyBytes = 64 * 1024 * 1024;
  static const int _maxBackupBodyBytes = 512 * 1024 * 1024;
  static const int _maxWsFrameChars = 64 * 1024 * 1024;
  static const int _wsSyncInlineThresholdBytes = 256 * 1024;
  static const int _maxRemoteAttachments = 10;
  static const int _maxRemoteSingleAttachmentBytes = 8 * 1024 * 1024;
  static const int _maxRemoteTotalAttachmentBytes = 12 * 1024 * 1024;
  static const Duration _bodyReadTimeout = Duration(seconds: 30);
  static const Duration _backupBodyReadTimeout = Duration(minutes: 2);
  static const Duration _pairingLockoutDuration = Duration(minutes: 2);
  static const Duration _pendingHandshakeTtl = Duration(seconds: 30);
  static const int _maxPendingHandshakes = 4;

  final Map<String, PairedClientDevice> _devicesById = {};
  final Map<String, WebSocket> _socketsByDeviceId = {};
  final Map<String, _ActiveRemoteRun> _activeRemoteRuns = {};
  final Map<String, _PendingApproval> _pendingApprovals = {};
  final Map<String, _PendingPairHandshake> _pendingPairHandshakes = {};
  final Map<String, ConversationToolApprovalMemory>
  _remoteApprovalMemoryByDevice = {};
  final PhoneLinkReplayGuard _httpReplayGuard = PhoneLinkReplayGuard();
  final PhoneLinkReplayGuard _envelopeReplayGuard = PhoneLinkReplayGuard();

  bool get isRunning => _server != null;
  int get port => _server?.port ?? 0;
  String get pairingCode => isPairingOpen ? _pairingCode : '';
  DateTime get pairingExpiresAt => _pairingExpiresAt;
  bool get isPairingOpen =>
      _pairingOpen &&
      _pairingCode.isNotEmpty &&
      DateTime.now().isBefore(_pairingExpiresAt);

  List<PairedClientDevice> get pairedDevices =>
      List<PairedClientDevice>.unmodifiable(_devicesById.values);

  Set<String> get connectedDeviceIds =>
      Set<String>.unmodifiable(_socketsByDeviceId.keys);

  void loadPairedDevices(List<PairedClientDevice> devices) {
    _devicesById
      ..clear()
      ..addEntries(devices.map((d) => MapEntry(d.deviceId, d)));
  }

  /// 刷新 6 位一次性配对码并开启限时配对窗口。
  String rotatePairingCode() {
    _pairingCode = PhoneLinkCrypto.generatePairingCode();
    _pairingExpiresAt = DateTime.now().add(PhoneLinkProtocol.pairingCodeTtl);
    _pairingOpen = true;
    _failedPairAttempts = 0;
    _pairingLockoutUntil = DateTime.fromMillisecondsSinceEpoch(0);
    _pendingPairHandshakes.clear();
    return _pairingCode;
  }

  /// 关闭当前配对窗口并清除一次性配对码。
  void closePairing() {
    _pairingOpen = false;
    _pairingCode = '';
    _pairingExpiresAt = DateTime.fromMillisecondsSinceEpoch(0);
    _failedPairAttempts = 0;
    _pendingPairHandshakes.clear();
  }

  Future<int> start({
    int preferredPort = PhoneLinkProtocol.defaultPort,
    InternetAddress? bindAddress,
    bool openPairing = true,
  }) async {
    if (_server != null) {
      if (openPairing && !isPairingOpen) {
        rotatePairingCode();
      }
      return _server!.port;
    }
    final inFlight = _startFuture;
    if (inFlight != null) return inFlight;

    final startGen = ++_serverGeneration;
    final future = () async {
      final addr = bindAddress ?? InternetAddress.anyIPv4;
      HttpServer bound;
      try {
        bound = await HttpServer.bind(addr, preferredPort, shared: false);
      } on SocketException {
        bound = await HttpServer.bind(addr, 0, shared: false);
      }
      if (startGen != _serverGeneration) {
        await bound.close(force: true);
        throw StateError('PhoneLinkHostServer stopped while starting');
      }
      _server = bound;
      if (openPairing) {
        rotatePairingCode();
      } else {
        closePairing();
      }
      bound.listen(_handleHttpRequest, onError: (_) {});
      return bound.port;
    }();
    _startFuture = future;
    try {
      return await future;
    } finally {
      if (identical(_startFuture, future)) {
        _startFuture = null;
      }
    }
  }

  Future<void> stop() async {
    _serverGeneration++;
    closePairing();
    _httpReplayGuard.clear();
    _envelopeReplayGuard.clear();
    _remoteApprovalMemoryByDevice.clear();

    for (final run in _activeRemoteRuns.values) {
      run.token.cancel();
    }
    _activeRemoteRuns.clear();

    for (final pending in _pendingApprovals.values) {
      if (!pending.completer.isCompleted) {
        pending.completer.completeError(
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
    _remoteApprovalMemoryByDevice.remove(deviceId);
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
    final Map<String, dynamic> payload;
    if (archiveBytes.length > _wsSyncInlineThresholdBytes) {
      // 超出内联阈值的会话改发轻量引用帧，由手机端通过加密 HTTP 接口拉取，避免阻塞实时 WS。
      payload = <String, dynamic>{
        'type': 'conv_upsert_ref',
        'conversationId': conv.id,
        'fromDeviceName': hostName,
        'title': conv.title,
        'updatedAtMs': conv.updatedAt.millisecondsSinceEpoch,
        'openPrompt': openPrompt,
      };
    } else {
      final archiveBase64 = await BackgroundComputeWorker.instance.encodeBase64(
        archiveBytes is Uint8List
            ? archiveBytes
            : Uint8List.fromList(archiveBytes),
      );
      payload = <String, dynamic>{
        'type': openPrompt ? 'handoff_push' : 'conv_upsert',
        'conversationId': conv.id,
        'fromDeviceName': hostName,
        'title': conv.title,
        'updatedAtMs': conv.updatedAt.millisecondsSinceEpoch,
        'openPrompt': openPrompt,
        'archiveBase64': archiveBase64,
      };
    }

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
      final tombstones = await _conversationService
          .getDeletedConversationTombstones();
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
      final deletedItems = tombstones.entries
          .map(
            (entry) => <String, dynamic>{
              'id': entry.key,
              'deletedAtMs': entry.value,
            },
          )
          .toList(growable: false);
      await _sendEncryptedWs(socket, device, <String, dynamic>{
        'type': 'sync_manifest',
        'conversations': items,
        if (deletedItems.isNotEmpty) 'deletedConversations': deletedItems,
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

    final peerDeletedById = <String, int>{};
    final rawDeleted = message['deletedConversations'];
    if (rawDeleted is List) {
      for (final item in rawDeleted) {
        if (item is! Map) continue;
        final id = item['id']?.toString() ?? '';
        final deletedAtMs = item['deletedAtMs'];
        if (id.isEmpty || deletedAtMs is! num) continue;
        peerDeletedById[id] = deletedAtMs.toInt();
      }
    }

    final localManifest = await _conversationService
        .getConversationSyncManifest();
    final localById = <String, ({int updatedAtMs, int messageCount})>{
      for (final local in localManifest)
        local.id: (
          updatedAtMs: local.updatedAtMs,
          messageCount: local.messageCount,
        ),
    };

    final deletedLocally = <String>{};
    for (final entry in peerDeletedById.entries) {
      final local = localById[entry.key];
      if (local != null && entry.value >= local.updatedAtMs) {
        try {
          await _conversationService.runWithoutSyncBroadcast(
            () => _conversationService.deleteConversation(entry.key),
          );
          await _conversationService.recordDeletedConversationTombstone(
            entry.key,
            entry.value,
          );
          for (final mem in _remoteApprovalMemoryByDevice.values) {
            mem.clearConversation(entry.key);
          }
          deletedLocally.add(entry.key);
          _conversationService.clearCache();
          onLiveConversationUpdate?.call(
            PhoneLinkLiveUpdateEvent(
              type: PhoneLinkLiveUpdateType.delete,
              conversationId: entry.key,
              fromDeviceName: device.deviceName,
              receivedAt: DateTime.now(),
            ),
          );
          if (_socketsByDeviceId.length > 1) {
            unawaited(
              broadcastConversationDelete(
                entry.key,
                excludeDeviceId: device.deviceId,
              ),
            );
          }
        } catch (_) {}
      }
    }

    final l10n = _resolveL10n();
    for (final local in localManifest) {
      if (local.messageCount <= 0 || deletedLocally.contains(local.id)) {
        continue;
      }
      final peerDeletedAt = peerDeletedById[local.id];
      if (peerDeletedAt != null && peerDeletedAt >= local.updatedAtMs) {
        continue;
      }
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

      // 拒绝任何携带浏览器 Origin 头的跨站请求，防止恶意网页攻击本机回环端口。
      final origin = request.headers.value('origin');
      if (origin != null && origin.trim().isNotEmpty) {
        await _writeJson(
          request.response,
          HttpStatus.forbidden,
          {'error': 'Cross-origin requests are forbidden'},
        );
        return;
      }

      // 严格校验 Host 头必须为合法局域网/回环 IP 字面量，阻断 DNS Rebinding。
      final hostHeader = request.headers.value(HttpHeaders.hostHeader) ?? '';
      final hostLiteral = _extractHostHeaderAddress(hostHeader);
      if (hostLiteral == null || !isAllowedLanAddress(hostLiteral)) {
        await _writeJson(
          request.response,
          HttpStatus.forbidden,
          {'error': 'Invalid Host header'},
        );
        return;
      }

      final path = request.uri.path;
      final method = request.method.toUpperCase();

      if (method == 'POST' &&
          (path == '/api/v1/pair/start' || path == '/api/v1/pair')) {
        if (!_isJsonContentType(request)) {
          await _writeJson(
            request.response,
            HttpStatus.unsupportedMediaType,
            {'error': 'JSON content type required'},
          );
          return;
        }
        if (path == '/api/v1/pair/start') {
          await _handlePairStart(request);
        } else {
          await _handlePair(request);
        }
        return;
      }

      final device = await _authenticateRequest(
        request,
        method: method,
        path: path,
      );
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
        final reqNonce = request.headers.value('x-lumenflow-nonce') ?? '';
        final caps = await buildCapabilities();
        final envelope = await PhoneLinkCrypto.encryptJson(
          <String, dynamic>{
            ...caps.toJson(),
            '_reqNonce': reqNonce,
            '_ts': DateTime.now().millisecondsSinceEpoch,
            '_nonce': PhoneLinkCrypto.generateRandomToken(byteLength: 12),
          },
          device.sharedSecretBase64,
          aad: PhoneLinkCrypto.buildFrameAad(
            direction: 's2c',
            endpoint: '/api/v1/status',
            deviceId: device.deviceId,
          ),
        );
        await _writeJson(request.response, HttpStatus.ok, envelope);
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
      if (method == 'GET' && path == '/api/v1/conversations') {
        await _handleConversationDownload(request, device);
        return;
      }
      if (method == 'POST' && path == '/api/v1/handoff') {
        if (!_isJsonContentType(request)) {
          await _writeJson(
            request.response,
            HttpStatus.unsupportedMediaType,
            {'error': 'JSON content type required'},
          );
          return;
        }
        await _handleIncomingHandoff(request, device);
        return;
      }

      await _writeJson(
        request.response,
        HttpStatus.notFound,
        {'error': 'Not found'},
      );
    } on _PayloadTooLargeException {
      try {
        await _writeJson(
          request.response,
          HttpStatus.requestEntityTooLarge,
          {'error': 'Request payload too large'},
        );
      } catch (_) {}
    } on _BodyTimeoutException {
      try {
        await _writeJson(
          request.response,
          HttpStatus.requestTimeout,
          {'error': 'Request body timed out'},
        );
      } catch (_) {}
    } on FormatException {
      try {
        await _writeJson(
          request.response,
          HttpStatus.badRequest,
          {'error': 'Invalid request payload'},
        );
      } catch (_) {}
    } catch (_) {
      try {
        await _writeJson(
          request.response,
          HttpStatus.internalServerError,
          {'error': 'Internal server error'},
        );
      } catch (_) {}
    }
  }

  Future<PairedClientDevice?> _authenticateRequest(
    HttpRequest request, {
    required String method,
    required String path,
  }) async {
    final auth = request.headers.value(HttpHeaders.authorizationHeader) ?? '';
    final deviceId = request.headers.value('x-lumenflow-device-id') ?? '';
    if (!auth.startsWith('Bearer ') || deviceId.isEmpty) return null;
    final token = auth.substring(7).trim();
    final device = _devicesById[deviceId];
    if (device == null) return null;
    if (!PhoneLinkCrypto.constantTimeEquals(device.authToken, token)) {
      return null;
    }
    final ts = request.headers.value('x-lumenflow-ts') ?? '';
    final nonce = request.headers.value('x-lumenflow-nonce') ?? '';
    final sig = request.headers.value('x-lumenflow-sig') ?? '';
    final validSig = await PhoneLinkCrypto.verifySignedAuthHeaders(
      method: method,
      path: path,
      deviceId: deviceId,
      authToken: device.authToken,
      sharedSecretBase64: device.sharedSecretBase64,
      timestampMs: ts,
      nonce: nonce,
      signature: sig,
      replayGuard: _httpReplayGuard,
    );
    if (!validSig) return null;
    return device;
  }

  Future<void> _handlePairStart(HttpRequest request) async {
    if (_pairingInProgress) {
      await _writeJson(
        request.response,
        HttpStatus.tooManyRequests,
        {'error': 'Pairing attempt already in progress'},
      );
      return;
    }
    _pairingInProgress = true;
    try {
      await _handlePairStartSerialized(request);
    } finally {
      _pairingInProgress = false;
    }
  }

  Future<void> _handlePairStartSerialized(HttpRequest request) async {
    final body = await _readJsonBody(request, maxBytes: _maxPairBodyBytes);
    final deviceId = (body['deviceId']?.toString() ?? '').trim();
    final deviceName = (body['deviceName']?.toString() ?? 'Mobile').trim();
    final clientShare = (body['clientShare']?.toString() ?? '').trim();
    final clientNonce = (body['clientNonce']?.toString() ?? '').trim();

    if (deviceId.isEmpty ||
        deviceId.length > 128 ||
        clientNonce.length < 16 ||
        clientNonce.length > 128 ||
        !PhoneLinkCrypto.isValidX25519PublicKeyBase64(clientShare)) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'error': 'Missing or invalid pairing fields'},
      );
      return;
    }

    if (DateTime.now().isBefore(_pairingLockoutUntil)) {
      await _writeJson(
        request.response,
        HttpStatus.tooManyRequests,
        {'error': 'Too many pairing attempts'},
      );
      return;
    }

    if (!_pairingOpen || _pairingCode.isEmpty) {
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'error': 'Pairing is closed'},
      );
      return;
    }

    if (DateTime.now().isAfter(_pairingExpiresAt)) {
      closePairing();
      await _writeJson(
        request.response,
        HttpStatus.gone,
        {'error': 'Pairing code expired'},
      );
      return;
    }

    final now = DateTime.now();
    _pendingPairHandshakes.removeWhere((_, h) => now.isAfter(h.expiresAt));
    if (_pendingPairHandshakes.length >= _maxPendingHandshakes) {
      // 驱逐最早一条未完成握手，防止局域网占位耗尽配对槽位。
      _pendingPairHandshakes.remove(_pendingPairHandshakes.keys.first);
    }

    final currentCode = _pairingCode;
    final serverScalar = PhoneLinkCrypto.generateCpaceScalar();
    final serverNonce = PhoneLinkCrypto.generateRandomToken(byteLength: 16);
    final serverShare = await PhoneLinkCrypto.computeCpacePublicShareBase64(
      scalar: serverScalar,
      pairingCode: currentCode,
      clientNonce: clientNonce,
    );
    final cpace = await PhoneLinkCrypto.finishCpaceHandshake(
      localScalar: serverScalar,
      remoteShareBase64: clientShare,
      clientShareBase64: clientShare,
      serverShareBase64: serverShare,
      clientNonce: clientNonce,
      serverNonce: serverNonce,
      deviceId: deviceId,
    );

    if (!_pairingOpen || _pairingCode != currentCode) {
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'error': 'Pairing is closed'},
      );
      return;
    }

    final handshakeId = PhoneLinkCrypto.generateRandomToken(byteLength: 16);
    _pendingPairHandshakes[handshakeId] = _PendingPairHandshake(
      handshakeId: handshakeId,
      deviceId: deviceId,
      deviceName: deviceName.isEmpty ? 'Mobile' : deviceName,
      pairingCodeSnapshot: currentCode,
      sharedSecretBase64: cpace.sharedSecretBase64,
      expectedClientProof: cpace.clientProof,
      serverProof: cpace.serverProof,
      expiresAt: DateTime.now().add(_pendingHandshakeTtl),
    );

    // 第一阶段仅回传服务器分片与随机挑战，不暴露任何可用于离线试错的证明。
    await _writeJson(request.response, HttpStatus.ok, <String, dynamic>{
      'handshakeId': handshakeId,
      'serverNonce': serverNonce,
      'serverShare': serverShare,
    });
  }

  Future<void> _handlePair(HttpRequest request) async {
    // 严格串行化配对校验，阻止并发请求绕过 5 次失败锁定或重放一次性配对窗口。
    if (_pairingInProgress) {
      await _writeJson(
        request.response,
        HttpStatus.tooManyRequests,
        {'error': 'Pairing attempt already in progress'},
      );
      return;
    }
    _pairingInProgress = true;
    try {
      await _handlePairSerialized(request);
    } finally {
      _pairingInProgress = false;
    }
  }

  Future<void> _handlePairSerialized(HttpRequest request) async {
    final body = await _readJsonBody(request, maxBytes: _maxPairBodyBytes);
    final handshakeId = (body['handshakeId']?.toString() ?? '').trim();
    final deviceId = (body['deviceId']?.toString() ?? '').trim();
    final clientProof = (body['clientProof']?.toString() ?? '').trim();

    if (handshakeId.isEmpty ||
        handshakeId.length > 128 ||
        deviceId.isEmpty ||
        deviceId.length > 128 ||
        clientProof.isEmpty ||
        clientProof.length > 128) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'error': 'Missing or invalid pairing fields'},
      );
      return;
    }

    if (DateTime.now().isBefore(_pairingLockoutUntil)) {
      await _writeJson(
        request.response,
        HttpStatus.tooManyRequests,
        {'error': 'Too many pairing attempts'},
      );
      return;
    }

    if (!_pairingOpen || _pairingCode.isEmpty) {
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'error': 'Pairing is closed'},
      );
      return;
    }

    if (DateTime.now().isAfter(_pairingExpiresAt)) {
      closePairing();
      await _writeJson(
        request.response,
        HttpStatus.gone,
        {'error': 'Pairing code expired'},
      );
      return;
    }

    // 一次性消费待确认握手记录，杜绝同一握手被重放。
    final pending = _pendingPairHandshakes.remove(handshakeId);
    if (pending == null ||
        DateTime.now().isAfter(pending.expiresAt) ||
        pending.deviceId != deviceId ||
        pending.pairingCodeSnapshot != _pairingCode) {
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'error': 'Invalid or expired pairing handshake'},
      );
      return;
    }

    if (!PhoneLinkCrypto.constantTimeEquals(
      clientProof,
      pending.expectedClientProof,
    )) {
      _failedPairAttempts++;
      if (_failedPairAttempts >= PhoneLinkProtocol.maxPairingAttempts) {
        closePairing();
        _pairingLockoutUntil = DateTime.now().add(_pairingLockoutDuration);
      }
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'error': 'Invalid pairing code'},
      );
      return;
    }

    // 校验通过后立即关闭一次性配对窗口，防止重放或并发复用。
    closePairing();

    final sharedSecret = pending.sharedSecretBase64;
    final authToken = PhoneLinkCrypto.generateRandomToken();

    final device = PairedClientDevice(
      deviceId: pending.deviceId,
      deviceName: pending.deviceName,
      authToken: authToken,
      sharedSecretBase64: sharedSecret,
      pairedAt: DateTime.now(),
      lastSeenAt: DateTime.now(),
    );

    // 若同 deviceId 重新配对，先清理旧连接、在途任务与审批记忆。
    final previousDevice = _devicesById[device.deviceId];
    if (previousDevice != null) {
      _remoteApprovalMemoryByDevice.remove(device.deviceId);
      _cancelDeviceRunsAndApprovals(device.deviceId);
      final oldSocket = _socketsByDeviceId.remove(device.deviceId);
      if (oldSocket != null) {
        try {
          await oldSocket.close();
        } catch (_) {}
        onConnectedDevicesChanged?.call(connectedDeviceIds);
      }
    }

    _devicesById[device.deviceId] = device;
    try {
      await onPairedDevicesChanged?.call(pairedDevices);
    } catch (_) {
      if (previousDevice != null) {
        _devicesById[device.deviceId] = previousDevice;
      } else {
        _devicesById.remove(device.deviceId);
      }
      rethrow;
    }

    final encryptedBundle = await PhoneLinkCrypto.encryptJson(
      <String, dynamic>{
        'authToken': authToken,
        'hostId': hostId,
        'hostName': hostName,
      },
      sharedSecret,
      aad: PhoneLinkCrypto.buildFrameAad(
        direction: 's2c',
        endpoint: '/api/v1/pair',
        deviceId: device.deviceId,
      ),
    );

    await _writeJson(request.response, HttpStatus.ok, <String, dynamic>{
      'serverProof': pending.serverProof,
      'encryptedBundle': encryptedBundle,
    });
  }

  Future<void> _handleSyncDownload(
    HttpRequest request,
    PairedClientDevice device,
  ) async {
    final reqNonce = request.headers.value('x-lumenflow-nonce') ?? '';
    final passphrase = await PhoneLinkCrypto.deriveBackupPassphrase(
      device.sharedSecretBase64,
      purpose: reqNonce.isNotEmpty ? 'download:$reqNonce' : 'download',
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

  Future<void> _handleConversationDownload(
    HttpRequest request,
    PairedClientDevice device,
  ) async {
    final conversationId = request.uri.queryParameters['id']?.trim() ?? '';
    if (conversationId.isEmpty) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'error': 'Missing conversation id'},
      );
      return;
    }
    final conv = await _conversationService.getConversationById(conversationId);
    if (conv == null) {
      await _writeJson(
        request.response,
        HttpStatus.notFound,
        {'error': 'Conversation not found'},
      );
      return;
    }
    final reqNonce = request.headers.value('x-lumenflow-nonce') ?? '';
    final l10n = _resolveL10n();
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
    final envelope = await PhoneLinkCrypto.encryptJson(
      <String, dynamic>{
        'conversationId': conv.id,
        'fromDeviceName': hostName,
        'title': conv.title,
        'updatedAtMs': conv.updatedAt.millisecondsSinceEpoch,
        'archiveBase64': archiveBase64,
        '_reqNonce': reqNonce,
        '_ts': DateTime.now().millisecondsSinceEpoch,
        '_nonce': PhoneLinkCrypto.generateRandomToken(byteLength: 12),
      },
      device.sharedSecretBase64,
      aad: PhoneLinkCrypto.buildFrameAad(
        direction: 's2c',
        endpoint: '/api/v1/conversations',
        deviceId: device.deviceId,
      ),
    );
    await _writeJson(request.response, HttpStatus.ok, envelope);
  }

  Future<void> _handleSyncUpload(
    HttpRequest request,
    PairedClientDevice device,
  ) async {
    final bytes = await _readBinaryBody(
      request,
      maxBytes: _maxBackupBodyBytes,
      timeout: _backupBodyReadTimeout,
    );
    final reqNonce = request.headers.value('x-lumenflow-nonce') ?? '';
    final passphrase = await PhoneLinkCrypto.deriveBackupPassphrase(
      device.sharedSecretBase64,
      purpose: reqNonce.isNotEmpty ? 'upload:$reqNonce' : 'upload',
    );
    final restored = await _fullBackupService.importFullBackup(
      bytes,
      passphrase: passphrase,
      requireEncrypted: true,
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
    final envelope = await _readJsonBody(
      request,
      maxBytes: _maxHandoffBodyBytes,
    );
    final payload = await PhoneLinkCrypto.decryptJson(
      envelope,
      device.sharedSecretBase64,
      aad: PhoneLinkCrypto.buildFrameAad(
        direction: 'c2s',
        endpoint: '/api/v1/handoff',
        deviceId: device.deviceId,
      ),
    );
    if (!_verifyEnvelopeFreshness(
      deviceId: device.deviceId,
      scope: 'handoff',
      payload: payload,
    )) {
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'error': 'Replayed or stale handoff payload'},
      );
      return;
    }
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
    // 升级完成后重新核验服务运行态及设备未被撤销/重配，防止并发撤销竞态复活设备。
    final current = _devicesById[device.deviceId];
    if (!isRunning ||
        current == null ||
        !PhoneLinkCrypto.constantTimeEquals(
          current.authToken,
          device.authToken,
        )) {
      try {
        await socket.close(WebSocketStatus.policyViolation, 'Revoked');
      } catch (_) {}
      return;
    }

    // 开启 WebSocket 协议层心跳保活，防止长对话期间局域网/移动端 Wi-Fi 静默回收空闲连接。
    socket.pingInterval = const Duration(seconds: 15);
    final previous = _socketsByDeviceId[device.deviceId];
    // 先将新连接注册为当前活跃连接，再关闭旧连接，避免旧连接 onDone 误杀新会话或发生并发覆盖。
    _socketsByDeviceId[device.deviceId] = socket;
    _devicesById[device.deviceId] = current.copyWith(lastSeenAt: DateTime.now());
    onConnectedDevicesChanged?.call(connectedDeviceIds);

    if (previous != null && previous != socket) {
      // 重连替换旧 socket 时立即取消旧连接上遗留的远程任务与审批，杜绝僵尸任务并允许新连接无缝重试。
      _cancelDeviceRunsAndApprovals(device.deviceId, onlyForSocket: previous);
      unawaited(previous.close().catchError((Object _) {}));
    }

    // 连接建立后主动发送本地会话清单，实现跨设备断线重连后的自动双向增量补齐。
    unawaited(_sendSyncManifest(socket, current));

    var receiveQueue = Future<void>.value();
    socket.listen(
      (dynamic raw) {
        if (raw is! String || raw.length > _maxWsFrameChars) return;
        receiveQueue = receiveQueue
            .then((_) => _handleWsFrame(socket, current, raw))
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
      if (!entry.key.startsWith('$deviceId:')) continue;
      if (onlyForSocket != null &&
          !identical(entry.value.socket, onlyForSocket)) {
        continue;
      }
      final pending = _pendingApprovals.remove(entry.key);
      if (pending != null && !pending.completer.isCompleted) {
        pending.completer.completeError(
          const AIError(
            type: AIErrorType.cancelled,
            message: 'Request cancelled',
          ),
        );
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
        aad: PhoneLinkCrypto.buildFrameAad(
          direction: 'c2s',
          endpoint: '/api/v1/ws',
          deviceId: device.deviceId,
        ),
      );
      if (!_verifyEnvelopeFreshness(
        deviceId: device.deviceId,
        scope: 'ws',
        payload: message,
      )) {
        return;
      }
      final type = message['type']?.toString() ?? '';

      switch (type) {
        case 'ping':
          await _sendEncryptedWs(socket, device, {'type': 'pong'});
          return;
        case 'approval_response':
          final approvalId = message['approvalId']?.toString() ?? '';
          final decisionName = message['decision']?.toString() ?? 'deny';
          final pending = _pendingApprovals.remove('${device.deviceId}:$approvalId');
          if (pending != null && !pending.completer.isCompleted) {
            pending.completer.complete(_parseDecision(decisionName));
          }
          return;
        case 'remote_chat_cancel':
          final requestId = message['requestId']?.toString() ?? '';
          final runKey = '${device.deviceId}:$requestId';
          final active = _activeRemoteRuns.remove(runKey);
          if (active != null) {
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
      for (final mem in _remoteApprovalMemoryByDevice.values) {
        mem.clearConversation(conversationId);
      }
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
    final runKey = '${device.deviceId}:$requestId';

    // 同一设备的同一 requestId 已在执行中时直接忽略重复启动请求，既不取消旧任务也不启动第二个并发任务。
    if (_activeRemoteRuns.containsKey(runKey)) {
      return;
    }

    final cancelToken = CancellationToken();
    _activeRemoteRuns[runKey] = _ActiveRemoteRun(
      deviceId: device.deviceId,
      socket: socket,
      token: cancelToken,
    );

    final messageText = payload['message']?.toString() ?? '';
    final rawConversationId =
        payload['conversationId']?.toString() ?? 'remote_${device.deviceId}';
    final conversationId = rawConversationId.isEmpty
        ? 'remote_${device.deviceId}'
        : rawConversationId;
    final deviceApprovalMemory = _remoteApprovalMemoryByDevice.putIfAbsent(
      device.deviceId,
      ConversationToolApprovalMemory.new,
    );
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

    final atDepthWorldInfo = <WorldInfoDepthBlock>[];
    final rawAtDepth = payload['atDepthWorldInfo'];
    if (rawAtDepth is List) {
      for (final item in rawAtDepth) {
        if (item is! Map) continue;
        final depth = item['depth'];
        final text = (item['text'] ?? item['content'])?.toString() ?? '';
        if (depth is num && text.isNotEmpty) {
          atDepthWorldInfo.add(
            WorldInfoDepthBlock(depth: depth.toInt(), text: text),
          );
        }
      }
    }

    Directory? tempAttachmentDir;
    final remoteAttachments = <Attachment>[];
    final rawAttachments = payload['attachments'];
    if (rawAttachments is List && rawAttachments.isNotEmpty) {
      var totalBytes = 0;
      for (final item in rawAttachments) {
        if (remoteAttachments.length >= _maxRemoteAttachments) break;
        if (item is! Map) continue;
        final map = item.cast<String, dynamic>();
        final id = map['id']?.toString() ?? '';
        final rawFileName = map['fileName']?.toString() ?? 'attachment';
        final baseName = p.basename(rawFileName.replaceAll('\\', '/'));
        final safeName = (baseName.isEmpty || baseName == '.' || baseName == '..')
            ? 'attachment'
            : baseName;
        final diskFileName = safeName.replaceAll(
          RegExp(r'[^a-zA-Z0-9._-]'),
          '_',
        );
        final typeIndex = map['type'] is num ? (map['type'] as num).toInt() : 0;
        final attType =
            (typeIndex >= 0 && typeIndex < AttachmentType.values.length)
            ? AttachmentType.values[typeIndex]
            : AttachmentType.other;
        final mimeType = map['mimeType']?.toString();
        final url = map['url']?.toString();
        final dataBase64 = map['dataBase64']?.toString();
        DateTime createdAt;
        try {
          createdAt = DateTime.parse(map['createdAt']?.toString() ?? '');
        } catch (_) {
          createdAt = DateTime.now();
        }
        String? materializedPath;
        int fileSize = map['fileSize'] is num
            ? (map['fileSize'] as num).toInt()
            : 0;
        if (dataBase64 != null && dataBase64.isNotEmpty) {
          try {
            final bytes = await BackgroundComputeWorker.instance.decodeBase64(
              dataBase64,
            );
            if (bytes.isNotEmpty &&
                bytes.length <= _maxRemoteSingleAttachmentBytes &&
                totalBytes + bytes.length <= _maxRemoteTotalAttachmentBytes) {
              tempAttachmentDir ??= await Directory.systemTemp.createTemp(
                'lf_remote_att_',
              );
              final fileName = '${remoteAttachments.length}_$diskFileName';
              final target = File(p.join(tempAttachmentDir.path, fileName));
              await target.writeAsBytes(bytes, flush: false);
              materializedPath = target.path;
              fileSize = bytes.length;
              totalBytes += bytes.length;
            }
          } catch (_) {}
        }
        if (materializedPath == null && (url == null || url.isEmpty)) {
          continue;
        }
        remoteAttachments.add(
          Attachment(
            id: id.isEmpty ? 'att_${remoteAttachments.length}' : id,
            fileName: safeName.isEmpty ? 'attachment' : safeName,
            filePath: materializedPath,
            url: url,
            type: attType,
            fileSize: fileSize,
            mimeType: mimeType,
            createdAt: createdAt,
          ),
        );
      }
    }

    final l10n = _resolveL10n();
    WebSocket activeSocket() => _socketsByDeviceId[device.deviceId] ?? socket;

    Future<ToolApprovalDecision> requestRemoteApproval(
      Map<String, dynamic> approvalPayload,
    ) async {
      cancelToken.throwIfCancelled();
      final approvalId = PhoneLinkCrypto.generateRandomToken(byteLength: 12);
      final key = '${device.deviceId}:$approvalId';
      final currentSocket = activeSocket();
      final completer = Completer<ToolApprovalDecision>();
      _pendingApprovals[key] = _PendingApproval(
        socket: currentSocket,
        completer: completer,
      );

      final removeCancel = cancelToken.addListener(() {
        final pending = _pendingApprovals.remove(key);
        if (pending != null && !pending.completer.isCompleted) {
          pending.completer.completeError(
            const AIError(
              type: AIErrorType.cancelled,
              message: 'Request cancelled',
            ),
          );
        }
      });

      try {
        await _sendEncryptedWs(currentSocket, device, <String, dynamic>{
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
            attachments: remoteAttachments,
            thinkingMode: thinkingMode,
            presetSystemPrompt: presetSystemPrompt,
            worldInfoBlock: worldInfoBlock,
            beforePresetWorldInfoBlock: beforePresetWorldInfoBlock,
            afterPresetWorldInfoBlock: afterPresetWorldInfoBlock,
            atDepthWorldInfo: atDepthWorldInfo,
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
                  'isHighRisk': req.isHighRisk,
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
            toolApprovalMemory: deviceApprovalMemory,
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
      if (identical(_activeRemoteRuns[runKey]?.token, cancelToken)) {
        _activeRemoteRuns.remove(runKey);
      }
      if (tempAttachmentDir != null) {
        unawaited(
          tempAttachmentDir.delete(recursive: true).catchError((Object _) {
            return tempAttachmentDir!;
          }),
        );
      }
    }
  }

  Future<void> _sendEncryptedWs(
    WebSocket socket,
    PairedClientDevice device,
    Map<String, dynamic> payload,
  ) async {
    if (socket.readyState != WebSocket.open) return;
    final stamped = <String, dynamic>{
      ...payload,
      '_ts': DateTime.now().millisecondsSinceEpoch,
      '_nonce': PhoneLinkCrypto.generateRandomToken(byteLength: 12),
    };
    final envelope = await PhoneLinkCrypto.encryptJson(
      stamped,
      device.sharedSecretBase64,
      aad: PhoneLinkCrypto.buildFrameAad(
        direction: 's2c',
        endpoint: '/api/v1/ws',
        deviceId: device.deviceId,
      ),
    );
    if (socket.readyState != WebSocket.open) return;
    try {
      socket.add(jsonEncode(envelope));
    } catch (_) {
      // Socket may have closed while encrypting a large frame.
    }
  }

  bool _verifyEnvelopeFreshness({
    required String deviceId,
    required String scope,
    required Map<String, dynamic> payload,
  }) {
    final tsRaw = payload['_ts'];
    final nonce = payload['_nonce']?.toString() ?? '';
    if (tsRaw is! num || nonce.length < 8) return false;
    final ts = tsRaw.toInt();
    return _envelopeReplayGuard.acceptNonce('$deviceId:$scope:$nonce', ts);
  }

  static bool _isJsonContentType(HttpRequest request) {
    final mime = request.headers.contentType?.mimeType.toLowerCase() ?? '';
    return mime == 'application/json';
  }

  static String? _extractHostHeaderAddress(String rawHostHeader) {
    final trimmed = rawHostHeader.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('[')) {
      final close = trimmed.indexOf(']');
      if (close <= 1) return null;
      return trimmed.substring(1, close);
    }
    final colonCount = ':'.allMatches(trimmed).length;
    if (colonCount == 1) {
      return trimmed.split(':').first;
    }
    return trimmed;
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

  static Future<Map<String, dynamic>> _readJsonBody(
    HttpRequest request, {
    required int maxBytes,
  }) async {
    final bytes = await _readBinaryBody(request, maxBytes: maxBytes);
    if (bytes.isEmpty) return const {};
    final text = utf8.decode(bytes);
    if (text.trim().isEmpty) return const {};
    final decoded = jsonDecode(text);
    if (decoded is! Map) {
      throw const FormatException('JSON object expected');
    }
    return decoded.cast<String, dynamic>();
  }

  static Future<Uint8List> _readBinaryBody(
    HttpRequest request, {
    required int maxBytes,
    Duration timeout = _bodyReadTimeout,
  }) async {
    final declaredLength = request.contentLength;
    if (declaredLength > maxBytes) {
      throw const _PayloadTooLargeException();
    }
    final builder = BytesBuilder(copy: false);
    final deadline = DateTime.now().add(timeout);
    final chunkIdleTimeout = timeout < _bodyReadTimeout
        ? timeout
        : _bodyReadTimeout;
    await for (final chunk in request.timeout(
      chunkIdleTimeout,
      onTimeout: (sink) => sink.addError(const _BodyTimeoutException()),
    )) {
      if (DateTime.now().isAfter(deadline)) {
        throw const _BodyTimeoutException();
      }
      if (builder.length + chunk.length > maxBytes) {
        throw const _PayloadTooLargeException();
      }
      builder.add(chunk);
    }
    return builder.takeBytes();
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

class _PendingPairHandshake {
  const _PendingPairHandshake({
    required this.handshakeId,
    required this.deviceId,
    required this.deviceName,
    required this.pairingCodeSnapshot,
    required this.sharedSecretBase64,
    required this.expectedClientProof,
    required this.serverProof,
    required this.expiresAt,
  });

  final String handshakeId;
  final String deviceId;
  final String deviceName;
  final String pairingCodeSnapshot;
  final String sharedSecretBase64;
  final String expectedClientProof;
  final String serverProof;
  final DateTime expiresAt;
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

class _PendingApproval {
  const _PendingApproval({
    required this.socket,
    required this.completer,
  });

  final WebSocket socket;
  final Completer<ToolApprovalDecision> completer;
}

class _PayloadTooLargeException implements Exception {
  const _PayloadTooLargeException();
}

class _BodyTimeoutException implements Exception {
  const _BodyTimeoutException();
}
