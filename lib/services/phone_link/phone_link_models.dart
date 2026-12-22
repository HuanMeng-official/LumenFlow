import 'dart:io';

/// LumenFlow 局域网手机连接协议版本与默认端口。
abstract final class PhoneLinkProtocol {
  static const int version = 1;
  static const int defaultPort = 48215;
  static const String uriScheme = 'lumenflow-link';
  static const Duration pairingCodeTtl = Duration(minutes: 5);
  static const int maxPairingAttempts = 5;
}

/// 严格校验是否为私有局域网或本机回环 IP 地址（拒绝公网地址与非 IP 域名）。
bool isAllowedLanAddress(String rawHost) {
  final trimmed = rawHost.trim();
  if (trimmed.isEmpty) return false;

  // 去除 IPv6 方括号或作用域后缀（例如 fe80::1%en0）
  final stripped = trimmed.startsWith('[') && trimmed.endsWith(']')
      ? trimmed.substring(1, trimmed.length - 1)
      : trimmed;
  final withoutZone = stripped.split('%').first;

  final address = InternetAddress.tryParse(withoutZone);
  if (address == null) return false;

  if (address.type == InternetAddressType.IPv4) {
    final bytes = address.rawAddress;
    if (bytes.length != 4) return false;
    final a = bytes[0];
    final b = bytes[1];
    // 127.0.0.0/8 (loopback)
    if (a == 127) return true;
    // 10.0.0.0/8 (RFC 1918)
    if (a == 10) return true;
    // 172.16.0.0/12 (RFC 1918)
    if (a == 172 && b >= 16 && b <= 31) return true;
    // 192.168.0.0/16 (RFC 1918)
    if (a == 192 && b == 168) return true;
    // 169.254.0.0/16 (link-local)
    if (a == 169 && b == 254) return true;
    return false;
  }

  if (address.type == InternetAddressType.IPv6) {
    if (address.isLoopback || address.isLinkLocal) return true;
    final bytes = address.rawAddress;
    if (bytes.length == 16) {
      // Unique Local Address fc00::/7
      if ((bytes[0] & 0xFE) == 0xFC) return true;
      // IPv4-mapped IPv6 ::ffff:a.b.c.d
      final isV4Mapped =
          bytes.take(10).every((v) => v == 0) &&
          bytes[10] == 0xFF &&
          bytes[11] == 0xFF;
      if (isV4Mapped) {
        final ipv4 = '${bytes[12]}.${bytes[13]}.${bytes[14]}.${bytes[15]}';
        return isAllowedLanAddress(ipv4);
      }
    }
  }
  return false;
}

/// 枚举本机可用的局域网 IPv4 地址（优先 192.168.* / 10.* / 172.16-31.*）。
Future<List<String>> discoverLocalLanIpv4Addresses() async {
  try {
    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      includeLinkLocal: false,
      type: InternetAddressType.IPv4,
    );
    final candidates = <(int, String)>[];
    final seen = <String>{};
    for (final iface in interfaces) {
      final lowerName = iface.name.toLowerCase();
      final isVirtual =
          lowerName.contains('vethernet') ||
          lowerName.contains('vmware') ||
          lowerName.contains('virtualbox') ||
          lowerName.contains('docker') ||
          lowerName.contains('wsl') ||
          lowerName.contains('tailscale') ||
          lowerName.contains('utun') ||
          lowerName.contains('tap') ||
          lowerName.contains('tun');

      for (final addr in iface.addresses) {
        final ip = addr.address;
        if (!isAllowedLanAddress(ip) || addr.isLoopback) continue;
        if (!seen.add(ip)) continue;

        var priority = 10;
        if (ip.startsWith('192.168.')) {
          priority = 0;
        } else if (ip.startsWith('10.')) {
          priority = 1;
        } else if (ip.startsWith('172.')) {
          priority = 2;
        }
        if (isVirtual) priority += 20;
        candidates.add((priority, ip));
      }
    }
    candidates.sort((a, b) => a.$1.compareTo(b.$1));
    return candidates.map((e) => e.$2).toList(growable: false);
  } catch (_) {
    return const [];
  }
}

/// 电脑端生成的二维码配对信息。
class PhoneLinkPairingPayload {
  const PhoneLinkPairingPayload({
    required this.host,
    required this.port,
    required this.code,
    required this.hostName,
    this.version = PhoneLinkProtocol.version,
  });

  final int version;
  final String host;
  final int port;
  final String code;
  final String hostName;

  String toUriString() {
    return Uri(
      scheme: PhoneLinkProtocol.uriScheme,
      host: 'pair',
      queryParameters: <String, String>{
        'v': '$version',
        'h': host,
        'p': '$port',
        'c': code,
        'n': hostName,
      },
    ).toString();
  }

  static PhoneLinkPairingPayload? tryParse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.scheme != PhoneLinkProtocol.uriScheme ||
        uri.host != 'pair') {
      return null;
    }

    final host = (uri.queryParameters['h'] ?? '').trim();
    final port = int.tryParse(uri.queryParameters['p'] ?? '') ?? 0;
    final code = (uri.queryParameters['c'] ?? '').replaceAll(RegExp(r'\s+'), '');
    final hostName = (uri.queryParameters['n'] ?? '').trim();
    final version =
        int.tryParse(uri.queryParameters['v'] ?? '') ??
        PhoneLinkProtocol.version;

    if (!isAllowedLanAddress(host) ||
        port <= 0 ||
        port > 65535 ||
        !RegExp(r'^\d{6}$').hasMatch(code)) {
      return null;
    }

    return PhoneLinkPairingPayload(
      version: version,
      host: host,
      port: port,
      code: code,
      hostName: hostName.isEmpty ? host : hostName,
    );
  }
}

/// 电脑端保存的已配对手机设备记录。
class PairedClientDevice {
  const PairedClientDevice({
    required this.deviceId,
    required this.deviceName,
    required this.authToken,
    required this.sharedSecretBase64,
    required this.pairedAt,
    this.lastSeenAt,
  });

  final String deviceId;
  final String deviceName;
  final String authToken;
  final String sharedSecretBase64;
  final DateTime pairedAt;
  final DateTime? lastSeenAt;

  PairedClientDevice copyWith({
    String? deviceName,
    DateTime? lastSeenAt,
  }) {
    return PairedClientDevice(
      deviceId: deviceId,
      deviceName: deviceName ?? this.deviceName,
      authToken: authToken,
      sharedSecretBase64: sharedSecretBase64,
      pairedAt: pairedAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'deviceId': deviceId,
    'deviceName': deviceName,
    'authToken': authToken,
    'sharedSecretBase64': sharedSecretBase64,
    'pairedAt': pairedAt.toIso8601String(),
    if (lastSeenAt != null) 'lastSeenAt': lastSeenAt!.toIso8601String(),
  };

  factory PairedClientDevice.fromJson(Map<String, dynamic> json) {
    return PairedClientDevice(
      deviceId: json['deviceId']?.toString() ?? '',
      deviceName: json['deviceName']?.toString() ?? 'Mobile',
      authToken: json['authToken']?.toString() ?? '',
      sharedSecretBase64: json['sharedSecretBase64']?.toString() ?? '',
      pairedAt:
          DateTime.tryParse(json['pairedAt']?.toString() ?? '') ??
          DateTime.now(),
      lastSeenAt: DateTime.tryParse(json['lastSeenAt']?.toString() ?? ''),
    );
  }
}

/// 手机端保存的已配对电脑主机配置。
class PairedHostConfig {
  const PairedHostConfig({
    required this.hostId,
    required this.hostName,
    required this.host,
    required this.port,
    required this.deviceId,
    required this.authToken,
    required this.sharedSecretBase64,
    required this.pairedAt,
  });

  final String hostId;
  final String hostName;
  final String host;
  final int port;
  final String deviceId;
  final String authToken;
  final String sharedSecretBase64;
  final DateTime pairedAt;

  Uri httpUri(String path) => Uri(
    scheme: 'http',
    host: host,
    port: port,
    path: path,
  );

  Uri wsUri(String path) => Uri(
    scheme: 'ws',
    host: host,
    port: port,
    path: path,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'hostId': hostId,
    'hostName': hostName,
    'host': host,
    'port': port,
    'deviceId': deviceId,
    'authToken': authToken,
    'sharedSecretBase64': sharedSecretBase64,
    'pairedAt': pairedAt.toIso8601String(),
  };

  factory PairedHostConfig.fromJson(Map<String, dynamic> json) {
    return PairedHostConfig(
      hostId: json['hostId']?.toString() ?? '',
      hostName: json['hostName']?.toString() ?? 'Desktop',
      host: json['host']?.toString() ?? '',
      port: (json['port'] is num)
          ? (json['port'] as num).toInt()
          : int.tryParse(json['port']?.toString() ?? '') ??
                PhoneLinkProtocol.defaultPort,
      deviceId: json['deviceId']?.toString() ?? '',
      authToken: json['authToken']?.toString() ?? '',
      sharedSecretBase64: json['sharedSecretBase64']?.toString() ?? '',
      pairedAt:
          DateTime.tryParse(json['pairedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

/// 电脑端对外汇报的能力摘要（供手机端展示）。
class PhoneLinkHostCapabilities {
  const PhoneLinkHostCapabilities({
    required this.hostId,
    required this.hostName,
    required this.platform,
    required this.activePlatformName,
    required this.activeModel,
    required this.availableShells,
    required this.shellEnabled,
    required this.mcpServerCount,
  });

  final String hostId;
  final String hostName;
  final String platform;
  final String activePlatformName;
  final String activeModel;
  final List<String> availableShells;
  final bool shellEnabled;
  final int mcpServerCount;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'hostId': hostId,
    'hostName': hostName,
    'platform': platform,
    'activePlatformName': activePlatformName,
    'activeModel': activeModel,
    'availableShells': availableShells,
    'shellEnabled': shellEnabled,
    'mcpServerCount': mcpServerCount,
  };

  factory PhoneLinkHostCapabilities.fromJson(Map<String, dynamic> json) {
    final rawShells = json['availableShells'];
    return PhoneLinkHostCapabilities(
      hostId: json['hostId']?.toString() ?? '',
      hostName: json['hostName']?.toString() ?? 'Desktop',
      platform: json['platform']?.toString() ?? 'Desktop',
      activePlatformName: json['activePlatformName']?.toString() ?? '',
      activeModel: json['activeModel']?.toString() ?? '',
      availableShells: rawShells is List
          ? rawShells.map((e) => e.toString()).toList(growable: false)
          : const [],
      shellEnabled: json['shellEnabled'] == true,
      mcpServerCount: (json['mcpServerCount'] is num)
          ? (json['mcpServerCount'] as num).toInt()
          : 0,
    );
  }
}

/// 跨设备接力收到的对话事件。
class PhoneLinkHandoffEvent {
  const PhoneLinkHandoffEvent({
    required this.conversationId,
    required this.title,
    required this.fromDeviceName,
    required this.receivedAt,
  });

  final String conversationId;
  final String title;
  final String fromDeviceName;
  final DateTime receivedAt;
}

/// 局域网实时流转收到的静默会话变更类型。
enum PhoneLinkLiveUpdateType { upsert, delete }

/// 局域网实时流转收到的会话原地更新或删除事件。
class PhoneLinkLiveUpdateEvent {
  const PhoneLinkLiveUpdateEvent({
    required this.type,
    required this.conversationId,
    required this.fromDeviceName,
    required this.receivedAt,
    this.title = '',
  });

  final PhoneLinkLiveUpdateType type;
  final String conversationId;
  final String fromDeviceName;
  final DateTime receivedAt;
  final String title;
}

/// 手机端连接状态。
enum PhoneLinkConnectionState {
  disconnected,
  connecting,
  connected,
}
