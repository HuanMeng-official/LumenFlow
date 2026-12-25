import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../ai/contracts/cancellation_token.dart';
import '../../ai/contracts/tool_approval.dart';
import '../../ai/mcp/guarded_mcp_tool_executor.dart';
import '../../ai/tools/builtin_computer_use_tool.dart';
import '../../ai/tools/builtin_shell_tool.dart';
import '../../ai/tools/computer_use_driver.dart';
import '../../ai/tools/shell_environment.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import '../../l10n/app_localizations_zh.dart';
import '../../models/attachment.dart';
import '../../models/message.dart';
import '../background_compute_worker.dart';
import '../conversation_service.dart';
import '../full_backup_service.dart';
import '../preset_repository.dart';
import '../settings_service.dart';
import '../world_info_service.dart';
import 'phone_link_crypto.dart';
import 'phone_link_models.dart';

class PhoneLinkException implements Exception {
  const PhoneLinkException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// 手机端局域网连接客户端。
///
/// 职责：
/// 1. 仅允许连接私有局域网 / 回环地址（强制校验 [isAllowedLanAddress]）。
/// 2. 执行 X25519 + 6 位配对码加密握手并持久化凭据。
/// 3. 维护加密 WebSocket 通道，处理远程流式对话、电脑端 Shell/MCP 权限弹窗审批、
///    以及接收电脑端推送的对话接力。
/// 4. 提供一键拉取/推送加密整库同步与向电脑端发送对话接力接口。
class PhoneLinkClient {
  PhoneLinkClient({
    http.Client? httpClient,
    FullBackupService? fullBackupService,
    ConversationService? conversationService,
    SettingsService? settingsService,
    this.onConnectionStateChanged,
    this.onIncomingHandoff,
    this.onLiveConversationUpdate,
    this.l10nProvider,
    this.autoSyncEnabledProvider,
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null,
       _fullBackupService = fullBackupService ?? FullBackupService(),
       _conversationService = conversationService ?? ConversationService(),
       _settingsService = settingsService ?? SettingsService();

  final http.Client _httpClient;
  final bool _ownsHttpClient;
  final FullBackupService _fullBackupService;
  final ConversationService _conversationService;
  final SettingsService _settingsService;

  final void Function(PhoneLinkConnectionState state)? onConnectionStateChanged;
  final void Function(PhoneLinkHandoffEvent event)? onIncomingHandoff;
  final void Function(PhoneLinkLiveUpdateEvent event)? onLiveConversationUpdate;
  final AppLocalizations Function()? l10nProvider;
  final bool Function()? autoSyncEnabledProvider;

  bool get _isAutoSyncEnabled => autoSyncEnabledProvider?.call() ?? true;

  PairedHostConfig? _hostConfig;
  WebSocket? _socket;
  Timer? _heartbeatTimer;
  PhoneLinkConnectionState _state = PhoneLinkConnectionState.disconnected;

  final Map<String, _RemoteChatRun> _activeStreams = {};
  final Set<String> _deferredSyncUpsertIds = <String>{};
  Future<void> _wsSendQueue = Future<void>.value();
  Future<void>? _inFlightConnect;
  Future<void>? _inFlightReconnect;
  final PhoneLinkReplayGuard _envelopeReplayGuard = PhoneLinkReplayGuard();
  ShellApprovalCallback? _remoteShellApprovalHandler;
  McpApprovalCallback? _remoteMcpApprovalHandler;
  ComputerUseApprovalCallback? _remoteComputerUseApprovalHandler;

  static const int _maxWsFrameChars = 64 * 1024 * 1024;

  // 超过 256 KB 的会话增量同步自动改走加密 HTTP 接口，避免大归档阻塞 WebSocket 实时对话通道。
  static const int _wsSyncInlineThresholdBytes = 256 * 1024;

  // 远程代理对话最多携带最近 80 条（40 轮）轻量文本历史，剥离截图/工具详情/变体以防止帧过大断连。
  static const int _maxRemoteHistoryMessages = 80;
  static const int _maxRemoteAttachments = 10;
  static const int _maxRemoteSingleAttachmentBytes = 8 * 1024 * 1024;
  static const int _maxRemoteTotalAttachmentBytes = 12 * 1024 * 1024;

  PhoneLinkConnectionState get state => _state;
  PairedHostConfig? get hostConfig => _hostConfig;
  bool get isConnected =>
      _state == PhoneLinkConnectionState.connected &&
      _socket != null &&
      _socket!.readyState == WebSocket.open;

  void setHostConfig(PairedHostConfig? config) {
    _hostConfig = config;
  }

  void setApprovalHandlers({
    ShellApprovalCallback? onShellApproval,
    McpApprovalCallback? onMcpApproval,
    ComputerUseApprovalCallback? onComputerUseApproval,
  }) {
    _remoteShellApprovalHandler = onShellApproval;
    _remoteMcpApprovalHandler = onMcpApproval;
    _remoteComputerUseApprovalHandler = onComputerUseApproval;
  }

  /// 使用局域网 IP、端口与 6 位一次性配对码与电脑端完成加密配对。
  Future<PairedHostConfig> pair({
    required String host,
    required int port,
    required String code,
    required String deviceId,
    required String deviceName,
  }) async {
    final trimmedHost = host.trim();
    final cleanCode = code.replaceAll(RegExp(r'\s+'), '');
    if (!isAllowedLanAddress(trimmedHost)) {
      throw const PhoneLinkException(
        'Only private LAN IP addresses are allowed.',
      );
    }
    if (port <= 0 || port > 65535) {
      throw const PhoneLinkException('Invalid port number.');
    }
    if (!RegExp(r'^\d{6}$').hasMatch(cleanCode)) {
      throw const PhoneLinkException('Pairing code must be 6 digits.');
    }

    final clientScalar = PhoneLinkCrypto.generateCpaceScalar();
    final clientNonce = PhoneLinkCrypto.generateRandomToken(byteLength: 16);
    final clientShare = await PhoneLinkCrypto.computeCpacePublicShareBase64(
      scalar: clientScalar,
      pairingCode: cleanCode,
      clientNonce: clientNonce,
    );

    // 第一阶段：发送 CPace-X25519 客户端分片（不含任何可离线验证配对码的证明）。
    final startUri = Uri(
      scheme: 'http',
      host: trimmedHost,
      port: port,
      path: '/api/v1/pair/start',
    );

    final http.Response startResp;
    try {
      startResp = await _httpClient
          .post(
            startUri,
            headers: const {'content-type': 'application/json'},
            body: jsonEncode(<String, dynamic>{
              'deviceId': deviceId,
              'deviceName': deviceName,
              'clientShare': clientShare,
              'clientNonce': clientNonce,
            }),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw PhoneLinkException('Unable to reach desktop host: $e');
    }

    if (startResp.statusCode != HttpStatus.ok) {
      String detail = 'Pairing failed (${startResp.statusCode})';
      try {
        final map = jsonDecode(startResp.body);
        if (map is Map && map['error'] != null) {
          detail = map['error'].toString();
        }
      } catch (_) {}
      throw PhoneLinkException(detail, statusCode: startResp.statusCode);
    }

    final startDecoded = jsonDecode(startResp.body) as Map<String, dynamic>;
    final handshakeId = startDecoded['handshakeId']?.toString().trim() ?? '';
    final serverNonce = startDecoded['serverNonce']?.toString().trim() ?? '';
    final serverShare = startDecoded['serverShare']?.toString().trim() ?? '';
    if (handshakeId.isEmpty ||
        serverNonce.length < 16 ||
        !PhoneLinkCrypto.isValidX25519PublicKeyBase64(serverShare)) {
      throw const PhoneLinkException('Invalid pairing handshake from host.');
    }

    final cpace = await PhoneLinkCrypto.finishCpaceHandshake(
      localScalar: clientScalar,
      remoteShareBase64: serverShare,
      clientShareBase64: clientShare,
      serverShareBase64: serverShare,
      clientNonce: clientNonce,
      serverNonce: serverNonce,
      deviceId: deviceId,
    );

    // 第二阶段：发送基于共享点派生的客户端密钥确认证明，换取双向确认与加密凭据包。
    final finishUri = Uri(
      scheme: 'http',
      host: trimmedHost,
      port: port,
      path: '/api/v1/pair',
    );

    final http.Response resp;
    try {
      resp = await _httpClient
          .post(
            finishUri,
            headers: const {'content-type': 'application/json'},
            body: jsonEncode(<String, dynamic>{
              'handshakeId': handshakeId,
              'deviceId': deviceId,
              'clientProof': cpace.clientProof,
            }),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw PhoneLinkException('Unable to reach desktop host: $e');
    }

    if (resp.statusCode != HttpStatus.ok) {
      String detail = 'Pairing failed (${resp.statusCode})';
      try {
        final map = jsonDecode(resp.body);
        if (map is Map && map['error'] != null) {
          detail = map['error'].toString();
        }
      } catch (_) {}
      throw PhoneLinkException(detail, statusCode: resp.statusCode);
    }

    final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
    final serverProof = decoded['serverProof']?.toString() ?? '';
    final encryptedBundle = decoded['encryptedBundle'];
    if (serverProof.isEmpty || encryptedBundle is! Map) {
      throw const PhoneLinkException('Invalid pairing response from host.');
    }

    if (!PhoneLinkCrypto.constantTimeEquals(serverProof, cpace.serverProof)) {
      throw const PhoneLinkException('Host pairing verification failed.');
    }

    final sharedSecret = cpace.sharedSecretBase64;
    final bundle = await PhoneLinkCrypto.decryptJson(
      encryptedBundle.cast<String, dynamic>(),
      sharedSecret,
      aad: PhoneLinkCrypto.buildFrameAad(
        direction: 's2c',
        endpoint: '/api/v1/pair',
        deviceId: deviceId,
      ),
    );

    final authToken = bundle['authToken']?.toString().trim() ?? '';
    if (authToken.isEmpty) {
      throw const PhoneLinkException('Host returned empty auth token.');
    }

    final config = PairedHostConfig(
      hostId: bundle['hostId']?.toString() ?? '',
      hostName: bundle['hostName']?.toString() ?? trimmedHost,
      host: trimmedHost,
      port: port,
      deviceId: deviceId,
      authToken: authToken,
      sharedSecretBase64: sharedSecret,
      pairedAt: DateTime.now(),
    );
    _hostConfig = config;
    return config;
  }

  /// 建立到已配对电脑端的加密 WebSocket 长连接（串行化防并发泄漏连接与定时器）。
  Future<void> connect([
    PairedHostConfig? config,
    bool preserveActiveStreams = false,
  ]) async {
    final target = config ?? _hostConfig;
    if (target == null) {
      throw const PhoneLinkException('No paired desktop host configured.');
    }
    if (!isAllowedLanAddress(target.host)) {
      throw const PhoneLinkException(
        'Only private LAN IP addresses are allowed.',
      );
    }
    _hostConfig = target;

    final inFlight = _inFlightConnect;
    if (inFlight != null) {
      await inFlight;
      if (isConnected) return;
    }

    final future = _connectUnlocked(
      target,
      preserveActiveStreams: preserveActiveStreams,
    );
    _inFlightConnect = future;
    try {
      await future;
    } finally {
      if (identical(_inFlightConnect, future)) {
        _inFlightConnect = null;
      }
    }
  }

  Future<void> _connectUnlocked(
    PairedHostConfig target, {
    required bool preserveActiveStreams,
  }) async {
    await _closeSocketOnly(failActiveStreams: !preserveActiveStreams);
    _setState(PhoneLinkConnectionState.connecting);

    try {
      final headers = await _authHeaders(
        target,
        method: 'GET',
        path: '/api/v1/ws',
      );
      final ws = await WebSocket.connect(
        target.wsUri('/api/v1/ws').toString(),
        headers: headers,
      ).timeout(const Duration(seconds: 8));
      ws.pingInterval = const Duration(seconds: 15);

      // 防御性清理可能存在的旧定时器/连接
      _heartbeatTimer?.cancel();
      _heartbeatTimer = null;
      final oldWs = _socket;
      _socket = ws;
      if (oldWs != null && oldWs != ws) {
        unawaited(oldWs.close().catchError((Object _) {}));
      }

      _setState(PhoneLinkConnectionState.connected);

      _heartbeatTimer = Timer.periodic(const Duration(seconds: 15), (_) {
        unawaited(_sendEncryptedWs({'type': 'ping'}));
      });

      // 连上电脑后立即交换同步清单，自动补齐离线期间的对话进展。
      if (!preserveActiveStreams) {
        unawaited(sendSyncManifest());
      }

      var receiveQueue = Future<void>.value();
      ws.listen(
        (dynamic raw) {
          if (raw is! String || raw.length > _maxWsFrameChars) return;
          receiveQueue = receiveQueue
              .then((_) => _handleWsFrame(raw))
              .catchError((Object _) {});
        },
        onDone: () => _handleDisconnected(ws),
        onError: (_) => _handleDisconnected(ws),
        cancelOnError: true,
      );
    } catch (e) {
      _setState(PhoneLinkConnectionState.disconnected);
      throw PhoneLinkException('Failed to connect to desktop host: $e');
    }
  }

  Future<void> disconnect() async {
    // 主动断开前向电脑端发送在途远程对话的取消通知，避免等待 TCP 超时。
    if (isConnected && _activeStreams.isNotEmpty) {
      final activeIds = _activeStreams.keys.toList(growable: false);
      for (final requestId in activeIds) {
        final run = _activeStreams[requestId];
        if (run != null) {
          run.cancelled = true;
        }
        unawaited(
          _sendEncryptedWs(<String, dynamic>{
            'type': 'remote_chat_cancel',
            'requestId': requestId,
          }),
        );
      }
      try {
        await _wsSendQueue.timeout(const Duration(milliseconds: 300));
      } catch (_) {}
    }
    await _closeSocketOnly(failActiveStreams: true);
    _setState(PhoneLinkConnectionState.disconnected);
  }

  Future<void> _closeSocketOnly({required bool failActiveStreams}) async {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;

    final ws = _socket;
    _socket = null;
    if (ws != null) {
      try {
        await ws.close();
      } catch (_) {}
    }

    if (failActiveStreams) {
      _failAllActiveStreams('Disconnected from desktop host.');
    }
  }

  Future<PhoneLinkHostCapabilities> fetchHostCapabilities() async {
    final config = _requireConfig();
    final headers = await _authHeaders(
      config,
      method: 'GET',
      path: '/api/v1/status',
    );
    final sentNonce = headers['x-lumenflow-nonce'] ?? '';
    final resp = await _httpClient
        .get(config.httpUri('/api/v1/status'), headers: headers)
        .timeout(const Duration(seconds: 8));
    if (resp.statusCode != HttpStatus.ok) {
      throw PhoneLinkException(
        'Host status request failed (${resp.statusCode})',
        statusCode: resp.statusCode,
      );
    }
    final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
    final map = await PhoneLinkCrypto.decryptJson(
      decoded,
      config.sharedSecretBase64,
      aad: PhoneLinkCrypto.buildFrameAad(
        direction: 's2c',
        endpoint: '/api/v1/status',
        deviceId: config.deviceId,
      ),
    );
    final respReqNonce = map['_reqNonce']?.toString() ?? '';
    final tsRaw = map['_ts'];
    final respNonce = map['_nonce']?.toString() ?? '';
    if (sentNonce.isEmpty ||
        !PhoneLinkCrypto.constantTimeEquals(respReqNonce, sentNonce) ||
        tsRaw is! num ||
        respNonce.length < 8 ||
        !_envelopeReplayGuard.acceptNonce(
          '${config.deviceId}:status:$respNonce',
          tsRaw.toInt(),
        )) {
      throw const PhoneLinkException('Replayed or invalid host status response.');
    }
    return PhoneLinkHostCapabilities.fromJson(map);
  }

  /// 从电脑端拉取加密整库备份并还原到手机本地。
  Future<FullBackupRestoreResult> pullFullSyncFromHost() async {
    final config = _requireConfig();
    final headers = await _authHeaders(
      config,
      method: 'GET',
      path: '/api/v1/sync/backup',
    );
    final reqNonce = headers['x-lumenflow-nonce'] ?? '';
    final resp = await _httpClient
        .get(config.httpUri('/api/v1/sync/backup'), headers: headers)
        .timeout(const Duration(minutes: 2));
    if (resp.statusCode != HttpStatus.ok) {
      throw PhoneLinkException(
        'Failed to pull backup from desktop (${resp.statusCode})',
        statusCode: resp.statusCode,
      );
    }
    final passphrase = await PhoneLinkCrypto.deriveBackupPassphrase(
      config.sharedSecretBase64,
      purpose: reqNonce.isNotEmpty ? 'download:$reqNonce' : 'download',
    );
    return _fullBackupService.importFullBackup(
      resp.bodyBytes,
      passphrase: passphrase,
      requireEncrypted: true,
    );
  }

  /// 将手机本地整库加密打包推送到电脑端并还原。
  Future<FullBackupExportResult> pushFullSyncToHost() async {
    final config = _requireConfig();
    final headers = await _authHeaders(
      config,
      method: 'POST',
      path: '/api/v1/sync/backup',
    );
    final reqNonce = headers['x-lumenflow-nonce'] ?? '';
    final passphrase = await PhoneLinkCrypto.deriveBackupPassphrase(
      config.sharedSecretBase64,
      purpose: reqNonce.isNotEmpty ? 'upload:$reqNonce' : 'upload',
    );
    final exported = await _fullBackupService.exportFullBackup(
      passphrase: passphrase,
    );
    final resp = await _httpClient
        .post(
          config.httpUri('/api/v1/sync/backup'),
          headers: <String, String>{
            ...headers,
            'content-type': 'application/octet-stream',
          },
          body: exported.bytes,
        )
        .timeout(const Duration(minutes: 2));
    if (resp.statusCode != HttpStatus.ok) {
      throw PhoneLinkException(
        'Failed to push backup to desktop (${resp.statusCode})',
        statusCode: resp.statusCode,
      );
    }
    return exported;
  }

  /// 将手机端当前对话一键接力推送到电脑端。
  Future<void> pushConversationHandoff(
    String conversationId,
    AppLocalizations l10n,
  ) async {
    final config = _requireConfig();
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
        'archiveBase64': archiveBase64,
        '_ts': DateTime.now().millisecondsSinceEpoch,
        '_nonce': PhoneLinkCrypto.generateRandomToken(byteLength: 12),
      },
      config.sharedSecretBase64,
      aad: PhoneLinkCrypto.buildFrameAad(
        direction: 'c2s',
        endpoint: '/api/v1/handoff',
        deviceId: config.deviceId,
      ),
    );
    final headers = await _authHeaders(
      config,
      method: 'POST',
      path: '/api/v1/handoff',
    );
    final resp = await _httpClient
        .post(
          config.httpUri('/api/v1/handoff'),
          headers: <String, String>{
            ...headers,
            'content-type': 'application/json',
          },
          body: jsonEncode(envelope),
        )
        .timeout(const Duration(seconds: 30));
    if (resp.statusCode != HttpStatus.ok) {
      throw PhoneLinkException(
        'Conversation handoff failed (${resp.statusCode})',
        statusCode: resp.statusCode,
      );
    }
  }

  /// 静默将手机端发生变更的会话实时同步到已连接的电脑端（同一会话原地更新）。
  Future<void> pushConversationSyncUpsert(
    String conversationId, {
    AppLocalizations? l10n,
  }) async {
    if (!isConnected || !_isAutoSyncEnabled) return;
    // 若当前存在进行中的远程对话流，入队推迟到流结束后补发，避免大归档争抢同一 WebSocket 且不丢更新。
    if (_activeStreams.isNotEmpty) {
      _deferredSyncUpsertIds.add(conversationId);
      return;
    }
    final conv = await _conversationService.getConversationById(conversationId);
    if (conv == null ||
        conv.messages.isEmpty ||
        conv.messages.any((m) => m.status == MessageStatus.sending)) {
      return;
    }
    final archiveBytes = await _conversationService.exportConversationArchive(
      conversationId,
      l10n ?? _resolveL10n(),
      includeCharacter: true,
    );
    if (archiveBytes.length > _wsSyncInlineThresholdBytes) {
      await _pushConversationViaHttp(archiveBytes, openPrompt: false);
      return;
    }
    final archiveBase64 = await BackgroundComputeWorker.instance.encodeBase64(
      archiveBytes is Uint8List
          ? archiveBytes
          : Uint8List.fromList(archiveBytes),
    );
    await _sendEncryptedWs(<String, dynamic>{
      'type': 'conv_upsert',
      'conversationId': conv.id,
      'title': conv.title,
      'updatedAtMs': conv.updatedAt.millisecondsSinceEpoch,
      'openPrompt': false,
      'archiveBase64': archiveBase64,
    });
  }

  Future<void> _pushConversationViaHttp(
    List<int> archiveBytes, {
    required bool openPrompt,
  }) async {
    final config = _requireConfig();
    final archiveBase64 = await BackgroundComputeWorker.instance.encodeBase64(
      archiveBytes is Uint8List
          ? archiveBytes
          : Uint8List.fromList(archiveBytes),
    );
    final envelope = await PhoneLinkCrypto.encryptJson(
      <String, dynamic>{
        'archiveBase64': archiveBase64,
        'openPrompt': openPrompt,
        '_ts': DateTime.now().millisecondsSinceEpoch,
        '_nonce': PhoneLinkCrypto.generateRandomToken(byteLength: 12),
      },
      config.sharedSecretBase64,
      aad: PhoneLinkCrypto.buildFrameAad(
        direction: 'c2s',
        endpoint: '/api/v1/handoff',
        deviceId: config.deviceId,
      ),
    );
    final headers = await _authHeaders(
      config,
      method: 'POST',
      path: '/api/v1/handoff',
    );
    final resp = await _httpClient
        .post(
          config.httpUri('/api/v1/handoff'),
          headers: <String, String>{
            ...headers,
            'content-type': 'application/json',
          },
          body: jsonEncode(envelope),
        )
        .timeout(const Duration(seconds: 45));
    if (resp.statusCode != HttpStatus.ok) {
      throw PhoneLinkException(
        'Conversation sync failed (${resp.statusCode})',
        statusCode: resp.statusCode,
      );
    }
  }

  /// 将手机端删除会话的操作同步到已连接的电脑端。
  Future<void> pushConversationSyncDelete(String conversationId) async {
    if (!isConnected || !_isAutoSyncEnabled || conversationId.isEmpty) return;
    await _sendEncryptedWs(<String, dynamic>{
      'type': 'conv_delete',
      'conversationId': conversationId,
    });
  }

  void _flushDeferredSyncUpserts() {
    if (_activeStreams.isNotEmpty ||
        _deferredSyncUpsertIds.isEmpty ||
        !isConnected ||
        !_isAutoSyncEnabled) {
      return;
    }
    final pendingIds = List<String>.from(_deferredSyncUpsertIds);
    _deferredSyncUpsertIds.clear();
    for (final id in pendingIds) {
      unawaited(pushConversationSyncUpsert(id).catchError((Object _) {}));
    }
  }

  /// 主动向电脑端发送本地会话同步清单，触发双向增量对齐。
  Future<void> sendSyncManifest() async {
    if (!isConnected || !_isAutoSyncEnabled) return;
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
      await _sendEncryptedWs(<String, dynamic>{
        'type': 'sync_manifest',
        'conversations': items,
        if (deletedItems.isNotEmpty) 'deletedConversations': deletedItems,
      });
    } catch (_) {}
  }

  /// 远程代理对话：将消息发送给电脑端执行（复用电脑模型、桌面 Shell 与 MCP 工具），
  /// 并以与 AIService.sendMessageStreaming 完全一致的事件流格式返回。
  Stream<Map<String, dynamic>> streamRemoteChat({
    required String message,
    required List<Message> history,
    List<Attachment> attachments = const [],
    required String conversationId,
    bool thinkingMode = false,
    String presetSystemPrompt = '',
    String worldInfoBlock = '',
    String beforePresetWorldInfoBlock = '',
    String afterPresetWorldInfoBlock = '',
    List<WorldInfoDepthBlock> atDepthWorldInfo = const [],
    String globalMemoryBlock = '',
    String memoryBlock = '',
    CancellationToken? cancellationToken,
  }) {
    final controller = StreamController<Map<String, dynamic>>();
    final requestId = PhoneLinkCrypto.generateRandomToken(byteLength: 12);
    void Function()? removeCancelListener;

    Future<void> sendCancel() async {
      await _sendEncryptedWs(<String, dynamic>{
        'type': 'remote_chat_cancel',
        'requestId': requestId,
      });
    }

    final startPayload = <String, dynamic>{
      'type': 'remote_chat_start',
      'requestId': requestId,
      'conversationId': conversationId,
      'message': message,
      'history': _serializeRemoteHistory(history),
      'thinkingMode': thinkingMode,
      'presetSystemPrompt': presetSystemPrompt,
      'worldInfoBlock': worldInfoBlock,
      'beforePresetWorldInfoBlock': beforePresetWorldInfoBlock,
      'afterPresetWorldInfoBlock': afterPresetWorldInfoBlock,
      if (atDepthWorldInfo.isNotEmpty)
        'atDepthWorldInfo': atDepthWorldInfo
            .map(
              (entry) => <String, dynamic>{
                'depth': entry.depth,
                'text': entry.text,
              },
            )
            .toList(growable: false),
      'globalMemoryBlock': globalMemoryBlock,
      'memoryBlock': memoryBlock,
    };

    final run = _RemoteChatRun(
      requestId: requestId,
      controller: controller,
      startPayload: startPayload,
      cancellationToken: cancellationToken,
    );

    void handleCancelled() {
      if (run.cancelled) return;
      run.cancelled = true;
      final wasActive = _activeStreams.remove(requestId) != null;
      if (wasActive) {
        unawaited(sendCancel());
        _flushDeferredSyncUpserts();
      }
      if (!controller.isClosed) {
        unawaited(controller.close());
      }
    }

    controller.onListen = () async {
      if (run.cancelled || (cancellationToken?.isCancelled ?? false)) {
        handleCancelled();
        return;
      }

      if (cancellationToken != null) {
        removeCancelListener = cancellationToken.addListener(handleCancelled);
        unawaited(
          controller.done.whenComplete(() {
            removeCancelListener?.call();
            removeCancelListener = null;
          }),
        );
      }

      if (attachments.isNotEmpty) {
        final serializedAttachments = await _serializeRemoteAttachments(
          attachments,
        );
        if (serializedAttachments.isNotEmpty) {
          startPayload['attachments'] = serializedAttachments;
        }
      }

      if (run.cancelled || (cancellationToken?.isCancelled ?? false)) {
        handleCancelled();
        return;
      }

      if (!isConnected) {
        try {
          await connect(_hostConfig, true);
        } catch (e) {
          removeCancelListener?.call();
          removeCancelListener = null;
          if (!controller.isClosed && !run.cancelled) {
            controller.addError(e);
            await controller.close();
          }
          return;
        }
      }

      if (run.cancelled || (cancellationToken?.isCancelled ?? false)) {
        handleCancelled();
        return;
      }

      _activeStreams[requestId] = run;

      try {
        await _sendEncryptedWs(startPayload, throwOnClosed: true);
      } catch (e) {
        _activeStreams.remove(requestId);
        removeCancelListener?.call();
        removeCancelListener = null;
        if (!controller.isClosed && !run.cancelled) {
          controller.addError(e);
          await controller.close();
        }
      }
    };

    controller.onCancel = () async {
      final wasActive = _activeStreams.remove(requestId) != null;
      run.cancelled = true;
      removeCancelListener?.call();
      removeCancelListener = null;
      if (wasActive) {
        await sendCancel();
        _flushDeferredSyncUpserts();
      }
    };

    return controller.stream;
  }

  static Future<List<Map<String, dynamic>>> _serializeRemoteAttachments(
    List<Attachment> attachments,
  ) async {
    final result = <Map<String, dynamic>>[];
    var totalBytes = 0;
    for (final att in attachments) {
      if (result.length >= _maxRemoteAttachments) break;
      String? dataBase64;
      final filePath = att.filePath;
      if (filePath != null && filePath.isNotEmpty) {
        try {
          final file = File(filePath);
          if (await file.exists()) {
            final length = await file.length();
            if (length > 0 &&
                length <= _maxRemoteSingleAttachmentBytes &&
                totalBytes + length <= _maxRemoteTotalAttachmentBytes) {
              final bytes = await file.readAsBytes();
              totalBytes += bytes.length;
              dataBase64 = await BackgroundComputeWorker.instance.encodeBase64(
                bytes,
              );
            }
          }
        } catch (_) {}
      }
      if (dataBase64 == null && (att.url == null || att.url!.isEmpty)) {
        continue;
      }
      result.add(<String, dynamic>{
        'id': att.id,
        'fileName': att.fileName,
        'type': att.type.index,
        'fileSize': att.fileSize,
        'mimeType': ?att.mimeType,
        'url': ?att.url,
        'dataBase64': ?dataBase64,
        'createdAt': att.createdAt.toIso8601String(),
      });
    }
    return result;
  }

  /*
   * 精简远程对话历史：仅保留桌面端模型真正需要的文本与角色字段，
   * 剔除截图预览、工具调用细节、历史变体与附件，并将窗口限制在最近 80 条消息内，
   * 彻底避免长对话时单个 WebSocket 帧膨胀到数 MB 导致断连。
   */
  static List<Map<String, dynamic>> _serializeRemoteHistory(
    List<Message> history,
  ) {
    final eligible = history
        .where(
          (m) =>
              m.status != MessageStatus.error && m.content.trim().isNotEmpty,
        )
        .toList(growable: false);
    final recent = eligible.length > _maxRemoteHistoryMessages
        ? eligible.sublist(eligible.length - _maxRemoteHistoryMessages)
        : eligible;
    return recent
        .map(
          (m) => <String, dynamic>{
            'id': m.id,
            'content': m.content,
            if (m.reasoningContent != null && m.reasoningContent!.isNotEmpty)
              'reasoningContent': m.reasoningContent,
            'isUser': m.isUser,
            'timestamp': m.timestamp.toIso8601String(),
            'status': m.status.index,
          },
        )
        .toList(growable: false);
  }

  Future<void> _handleWsFrame(String raw) async {
    final config = _hostConfig;
    if (config == null) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final message = await PhoneLinkCrypto.decryptJson(
        decoded.cast<String, dynamic>(),
        config.sharedSecretBase64,
        aad: PhoneLinkCrypto.buildFrameAad(
          direction: 's2c',
          endpoint: '/api/v1/ws',
          deviceId: config.deviceId,
        ),
      );
      final tsRaw = message['_ts'];
      final nonce = message['_nonce']?.toString() ?? '';
      if (tsRaw is! num ||
          nonce.length < 8 ||
          !_envelopeReplayGuard.acceptNonce(
            '${config.deviceId}:ws:$nonce',
            tsRaw.toInt(),
          )) {
        return;
      }
      final type = message['type']?.toString() ?? '';

      switch (type) {
        case 'pong':
          return;
        case 'remote_chat_event':
          final requestId = message['requestId']?.toString() ?? '';
          final event = message['event'];
          final run = _activeStreams[requestId];
          if (run != null && !run.controller.isClosed && event is Map) {
            run.receivedAnyEvent = true;
            run.controller.add(event.cast<String, dynamic>());
          }
          return;
        case 'remote_chat_done':
          final requestId = message['requestId']?.toString() ?? '';
          final run = _activeStreams.remove(requestId);
          if (run != null && !run.controller.isClosed) {
            // 不阻塞 receiveQueue 等待下游 cancel/finalize，立即关闭流让 ChatSendController 触发 onDone。
            unawaited(run.controller.close());
          }
          _flushDeferredSyncUpserts();
          return;
        case 'remote_chat_error':
          final requestId = message['requestId']?.toString() ?? '';
          final err = message['error']?.toString() ?? 'Remote execution failed';
          final run = _activeStreams.remove(requestId);
          if (run != null && !run.controller.isClosed) {
            run.controller.addError(PhoneLinkException(err));
            unawaited(run.controller.close());
          }
          _flushDeferredSyncUpserts();
          return;
        case 'approval_request':
          unawaited(_handleApprovalRequest(message));
          return;
        case 'handoff_push':
          await _handleIncomingConvUpsert(message, forceOpenPrompt: true);
          return;
        case 'conv_upsert':
          await _handleIncomingConvUpsert(
            message,
            forceOpenPrompt: message['openPrompt'] == true,
          );
          return;
        case 'conv_upsert_ref':
          await _handleIncomingConvUpsertRef(message);
          return;
        case 'conv_delete':
          await _handleIncomingConvDelete(message);
          return;
        case 'sync_manifest':
          unawaited(_handleSyncManifest(message));
          return;
      }
    } catch (_) {
      // Ignore malformed / tampered frames.
    }
  }

  Future<void> _handleApprovalRequest(Map<String, dynamic> message) async {
    final approvalId = message['approvalId']?.toString() ?? '';
    final requestId = message['requestId']?.toString() ?? '';
    final kind = message['kind']?.toString() ?? '';
    if (approvalId.isEmpty) return;

    // 若对应的远程对话已取消或结束，忽略延迟到达的审批请求，避免弹出无效弹窗。
    if (requestId.isNotEmpty) {
      final activeRun = _activeStreams[requestId];
      if (activeRun == null ||
          activeRun.cancelled ||
          (activeRun.cancellationToken?.isCancelled ?? false)) {
        return;
      }
    }

    var decision = ToolApprovalDecision.deny;
    try {
      if (kind == 'shell' && _remoteShellApprovalHandler != null) {
        final shellId = message['shellId']?.toString() ?? 'pwsh';
        final shellKind = ShellKind.values.firstWhere(
          (k) => k.id == shellId,
          orElse: () => ShellKind.pwsh,
        );
        final req = ShellCommandRequest(
          shell: DetectedShell(kind: shellKind, executablePath: shellId),
          command: message['command']?.toString() ?? '',
          workingDirectory: message['workingDirectory']?.toString() ?? '',
          timeout: Duration(
            seconds: (message['timeoutSeconds'] is num)
                ? (message['timeoutSeconds'] as num).toInt()
                : BuiltInShellTool.defaultTimeoutSeconds,
          ),
        );
        decision = await _remoteShellApprovalHandler!(req);
      } else if (kind == 'mcp' && _remoteMcpApprovalHandler != null) {
        final rawArgs = message['arguments'];
        final rawAnnotations = message['annotations'];
        final req = McpToolApprovalRequest(
          prefixedName: message['prefixedName']?.toString() ?? '',
          serverId: message['serverId']?.toString() ?? '',
          serverName: message['serverName']?.toString() ?? 'MCP',
          toolName: message['toolName']?.toString() ?? '',
          toolTitle: message['toolTitle']?.toString(),
          description: message['description']?.toString() ?? '',
          arguments: rawArgs is Map
              ? rawArgs.cast<String, dynamic>()
              : const <String, dynamic>{},
          argumentsJson: message['argumentsJson']?.toString() ?? '{}',
          annotations: rawAnnotations is Map
              ? rawAnnotations.cast<String, dynamic>()
              : null,
        );
        decision = await _remoteMcpApprovalHandler!(req);
      } else if (kind == 'computer_use' &&
          _remoteComputerUseApprovalHandler != null) {
        final actionId = message['action']?.toString() ?? 'screenshot';
        final actionType =
            ComputerUseActionType.tryParse(actionId) ??
            ComputerUseActionType.screenshot;
        final req = ComputerUseApprovalRequest(
          action: actionType,
          summary: message['summary']?.toString() ?? actionId,
          detailsJson: message['detailsJson']?.toString() ?? '{}',
          platformDisplayName:
              message['platformDisplayName']?.toString() ?? 'Desktop',
          isHighRisk: message['isHighRisk'] == true,
        );
        decision = await _remoteComputerUseApprovalHandler!(req);
      }
    } catch (_) {
      decision = ToolApprovalDecision.deny;
    }

    if (requestId.isNotEmpty) {
      final activeRun = _activeStreams[requestId];
      if (activeRun == null ||
          activeRun.cancelled ||
          (activeRun.cancellationToken?.isCancelled ?? false)) {
        return;
      }
    }

    await _sendEncryptedWs(<String, dynamic>{
      'type': 'approval_response',
      'approvalId': approvalId,
      'decision': decision.name,
    });
  }

  Future<void> _handleSyncManifest(Map<String, dynamic> message) async {
    if (!_isAutoSyncEnabled || !isConnected) return;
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

    // 先处理对端的离线删除墓碑，避免已删除会话在重连后被旧副本复活。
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
          deletedLocally.add(entry.key);
          _conversationService.clearCache();
          onLiveConversationUpdate?.call(
            PhoneLinkLiveUpdateEvent(
              type: PhoneLinkLiveUpdateType.delete,
              conversationId: entry.key,
              fromDeviceName: _hostConfig?.hostName ?? 'Desktop',
              receivedAt: DateTime.now(),
            ),
          );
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
        await pushConversationSyncUpsert(local.id, l10n: l10n);
      } catch (_) {}
    }
  }

  Future<void> _handleIncomingConvUpsertRef(
    Map<String, dynamic> message,
  ) async {
    final openPrompt = message['openPrompt'] == true;
    if (!openPrompt && !_isAutoSyncEnabled) return;
    final conversationId = message['conversationId']?.toString() ?? '';
    final config = _hostConfig;
    if (conversationId.isEmpty || config == null) return;
    try {
      final headers = await _authHeaders(
        config,
        method: 'GET',
        path: '/api/v1/conversations',
      );
      final reqNonce = headers['x-lumenflow-nonce'] ?? '';
      final uri = config
          .httpUri('/api/v1/conversations')
          .replace(queryParameters: <String, String>{'id': conversationId});
      final resp = await _httpClient
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 45));
      if (resp.statusCode != HttpStatus.ok) return;
      final decoded = jsonDecode(resp.body);
      if (decoded is! Map) return;
      final payload = await PhoneLinkCrypto.decryptJson(
        decoded.cast<String, dynamic>(),
        config.sharedSecretBase64,
        aad: PhoneLinkCrypto.buildFrameAad(
          direction: 's2c',
          endpoint: '/api/v1/conversations',
          deviceId: config.deviceId,
        ),
      );
      if ((payload['_reqNonce']?.toString() ?? '') != reqNonce ||
          (payload['conversationId']?.toString() ?? '') != conversationId) {
        return;
      }
      await _handleIncomingConvUpsert(
        <String, dynamic>{
          ...payload,
          'fromDeviceName':
              message['fromDeviceName'] ?? payload['fromDeviceName'],
          'openPrompt': openPrompt,
        },
        forceOpenPrompt: openPrompt,
      );
    } catch (_) {
      // Ignore failed HTTP pull; manifest catch-up will retry on next reconnect.
    }
  }

  Future<void> _handleIncomingConvUpsert(
    Map<String, dynamic> message, {
    required bool forceOpenPrompt,
  }) async {
    if (!forceOpenPrompt && !_isAutoSyncEnabled) return;
    final archiveBase64 = message['archiveBase64']?.toString() ?? '';
    if (archiveBase64.isEmpty) return;
    final fromDeviceName =
        message['fromDeviceName']?.toString() ??
        _hostConfig?.hostName ??
        'Desktop';
    try {
      final bytes = await BackgroundComputeWorker.instance.decodeBase64(
        archiveBase64,
      );
      final l10n = _resolveL10n();
      final result = await _conversationService.upsertSyncedConversationArchive(
        bytes: bytes,
        l10n: l10n,
        settingsService: _settingsService,
        forceOverwrite: forceOpenPrompt,
      );
      final merged = result.conversation;
      final now = DateTime.now();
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
            fromDeviceName: fromDeviceName,
            receivedAt: now,
          ),
        );
      }
      if (forceOpenPrompt) {
        onIncomingHandoff?.call(
          PhoneLinkHandoffEvent(
            conversationId: merged.id,
            title: merged.title,
            fromDeviceName: fromDeviceName,
            receivedAt: now,
          ),
        );
      }
    } catch (_) {
      // Ignore invalid handoff / sync archive.
    }
  }

  Future<void> _handleIncomingConvDelete(Map<String, dynamic> message) async {
    if (!_isAutoSyncEnabled) return;
    final conversationId = message['conversationId']?.toString() ?? '';
    if (conversationId.isEmpty) return;
    final fromDeviceName =
        message['fromDeviceName']?.toString() ??
        _hostConfig?.hostName ??
        'Desktop';
    try {
      await _conversationService.runWithoutSyncBroadcast(
        () => _conversationService.deleteConversation(conversationId),
      );
      _conversationService.clearCache();
      onLiveConversationUpdate?.call(
        PhoneLinkLiveUpdateEvent(
          type: PhoneLinkLiveUpdateType.delete,
          conversationId: conversationId,
          fromDeviceName: fromDeviceName,
          receivedAt: DateTime.now(),
        ),
      );
    } catch (_) {}
  }

  Future<void> _sendEncryptedWs(
    Map<String, dynamic> payload, {
    bool throwOnClosed = false,
  }) {
    final next = _wsSendQueue.then((_) async {
      final ws = _socket;
      final config = _hostConfig;
      if (ws == null || ws.readyState != WebSocket.open || config == null) {
        if (throwOnClosed) {
          throw const PhoneLinkException('Connection to desktop host closed.');
        }
        return;
      }
      final stamped = <String, dynamic>{
        ...payload,
        '_ts': DateTime.now().millisecondsSinceEpoch,
        '_nonce': PhoneLinkCrypto.generateRandomToken(byteLength: 12),
      };
      final envelope = await PhoneLinkCrypto.encryptJson(
        stamped,
        config.sharedSecretBase64,
        aad: PhoneLinkCrypto.buildFrameAad(
          direction: 'c2s',
          endpoint: '/api/v1/ws',
          deviceId: config.deviceId,
        ),
      );
      if (!identical(_socket, ws) || ws.readyState != WebSocket.open) {
        if (throwOnClosed) {
          throw const PhoneLinkException('Connection to desktop host closed.');
        }
        return;
      }
      try {
        ws.add(jsonEncode(envelope));
      } catch (_) {
        if (throwOnClosed) {
          throw const PhoneLinkException('Connection to desktop host closed.');
        }
        // Socket closed while sending; disconnect handler will recover/notify.
      }
    });
    _wsSendQueue = next.catchError((Object _) {});
    return next;
  }

  void _handleDisconnected(WebSocket ws) {
    if (!identical(_socket, ws)) return;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _socket = null;
    _setState(PhoneLinkConnectionState.disconnected);

    /*
     * 若存在尚未收到首条输出且尚未重试过的远程对话请求（典型场景：长对话静置后半开连接断开），
     * 自动重连一次并透明重发，避免直接报 “Connection to desktop host closed.”。
     */
    final retryable = <_RemoteChatRun>[];
    final toFail = <_RemoteChatRun>[];
    for (final run in _activeStreams.values.toList()) {
      if (!run.receivedAnyEvent && !run.hasRetried && !run.cancelled) {
        run.hasRetried = true;
        retryable.add(run);
      } else {
        toFail.add(run);
      }
    }

    for (final run in toFail) {
      _activeStreams.remove(run.requestId);
      if (!run.controller.isClosed) {
        run.controller.addError(
          const PhoneLinkException('Connection to desktop host closed.'),
        );
        unawaited(run.controller.close());
      }
    }

    if (retryable.isNotEmpty && _hostConfig != null) {
      unawaited(_reconnectAndRetryRuns(retryable));
    }
  }

  Future<void> _reconnectAndRetryRuns(List<_RemoteChatRun> runs) async {
    try {
      final reconnect = _inFlightReconnect ??= connect(_hostConfig, true)
          .whenComplete(() {
            _inFlightReconnect = null;
          });
      await reconnect;
      for (final run in runs) {
        if (run.cancelled ||
            (run.cancellationToken?.isCancelled ?? false) ||
            run.controller.isClosed) {
          _activeStreams.remove(run.requestId);
          continue;
        }
        if (!_activeStreams.containsKey(run.requestId)) continue;
        await _sendEncryptedWs(run.startPayload, throwOnClosed: true);
      }
    } catch (_) {
      for (final run in runs) {
        _activeStreams.remove(run.requestId);
        if (!run.controller.isClosed) {
          run.controller.addError(
            const PhoneLinkException('Connection to desktop host closed.'),
          );
          unawaited(run.controller.close());
        }
      }
    }
  }

  void _failAllActiveStreams(String message) {
    final active = Map<String, _RemoteChatRun>.of(_activeStreams);
    _activeStreams.clear();
    for (final run in active.values) {
      if (!run.controller.isClosed) {
        run.controller.addError(PhoneLinkException(message));
        unawaited(run.controller.close());
      }
    }
  }

  PairedHostConfig _requireConfig() {
    final config = _hostConfig;
    if (config == null) {
      throw const PhoneLinkException('No paired desktop host configured.');
    }
    if (!isAllowedLanAddress(config.host)) {
      throw const PhoneLinkException(
        'Only private LAN IP addresses are allowed.',
      );
    }
    return config;
  }

  Future<Map<String, String>> _authHeaders(
    PairedHostConfig config, {
    required String method,
    required String path,
  }) => PhoneLinkCrypto.buildSignedAuthHeaders(
    method: method,
    path: path,
    deviceId: config.deviceId,
    authToken: config.authToken,
    sharedSecretBase64: config.sharedSecretBase64,
  );

  void _setState(PhoneLinkConnectionState next) {
    if (_state == next) return;
    _state = next;
    onConnectionStateChanged?.call(next);
  }

  AppLocalizations _resolveL10n() {
    final provided = l10nProvider?.call();
    if (provided != null) return provided;
    return Platform.localeName.toLowerCase().startsWith('zh')
        ? AppLocalizationsZh()
        : AppLocalizationsEn();
  }

  Future<void> dispose() async {
    await disconnect();
    if (_ownsHttpClient) {
      _httpClient.close();
    }
  }
}

class _RemoteChatRun {
  _RemoteChatRun({
    required this.requestId,
    required this.controller,
    required this.startPayload,
    this.cancellationToken,
  });

  final String requestId;
  final StreamController<Map<String, dynamic>> controller;
  final Map<String, dynamic> startPayload;
  final CancellationToken? cancellationToken;
  bool receivedAnyEvent = false;
  bool hasRetried = false;
  bool cancelled = false;
}
