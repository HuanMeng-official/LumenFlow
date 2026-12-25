import 'dart:io';

import 'package:flutter/foundation.dart';

typedef DnsLookupCallback = Future<List<InternetAddress>> Function(String host);

/// 统一 SSRF 防护校验器（用于网页抓取、中转站图片下载与外部链接拉取）。
///
/// 防护覆盖：
/// 1. 仅放行 http / https 且禁止内嵌 userInfo；
/// 2. 剥离主机名尾部点（如 `localhost.`），拒绝 `localhost` / `.localhost` / `.local` / `.internal`；
/// 3. 拒绝非标准 IPv4 字面量（十进制整数如 `2130706433`、十六进制 `0x7f000001`、八进制 `0177.0.0.1`、简写 `127.1`）；
/// 4. 拒绝所有回环、私网、链路本地、云元数据（169.254.169.254）、CGNAT（100.64.0.0/10）、组播与未指定 IPv4/IPv6；
/// 5. 展开并校验 IPv4-mapped（`::ffff:0:0/96`）、IPv4-compatible（`::/96`）、NAT64（`64:ff9b::/96`）、
///    6to4（`2002::/16`）和 Teredo（`2001:0000::/32`）内嵌 IPv4 地址；
/// 6. 异步执行 DNS 解析，校验全部解析结果均为公网可路由地址。
class SsrfGuard {
  const SsrfGuard._();

  static final RegExp _numericOrHexIpv4Variant = RegExp(
    r'^(?:0x[0-9a-f]+|0[0-7]+|\d+)(?:\.(?:0x[0-9a-f]+|0[0-7]+|\d+)){0,3}$',
    caseSensitive: false,
  );

  /// 标准化主机名：去首尾空白、去 IPv6 方括号、去尾点并转小写。
  static String normalizeHost(String rawHost) {
    var host = rawHost.trim().toLowerCase();
    if (host.startsWith('[') && host.endsWith(']')) {
      host = host.substring(1, host.length - 1);
    }
    final zoneIdx = host.indexOf('%');
    if (zoneIdx >= 0) {
      host = host.substring(0, zoneIdx);
    }
    while (host.endsWith('.')) {
      host = host.substring(0, host.length - 1);
    }
    return host;
  }

  /// 检查单个 IPv4 四字节是否属于非公网/受限网段。
  static bool isPrivateOrLocalIpv4Bytes(int a, int b, int c, int d) {
    if (a == 0 || a == 10 || a == 127) return true;
    if (a == 169 && b == 254) return true; // link-local / cloud metadata
    if (a == 172 && b >= 16 && b <= 31) return true; // RFC 1918
    if (a == 192 && b == 168) return true; // RFC 1918
    if (a == 100 && b >= 64 && b <= 127) return true; // CGNAT RFC 6598
    if (a == 192 && b == 0 && c == 0) return true; // IETF protocol assignments
    if (a == 192 && b == 0 && c == 2) return true; // TEST-NET-1
    if (a == 198 && b == 51 && c == 100) return true; // TEST-NET-2
    if (a == 203 && b == 0 && c == 113) return true; // TEST-NET-3
    if (a >= 224) return true; // Multicast / Reserved / Broadcast
    return false;
  }

  /// 检查 [InternetAddress] 是否属于非公网/受限地址（含各类内嵌 IPv4 的 IPv6）。
  static bool isPrivateOrLocalAddress(InternetAddress ip) {
    if (ip.isLoopback || ip.isLinkLocal || ip.isMulticast) return true;
    final raw = ip.rawAddress;
    if (ip.type == InternetAddressType.IPv4 && raw.length == 4) {
      return isPrivateOrLocalIpv4Bytes(raw[0], raw[1], raw[2], raw[3]);
    }
    if (ip.type == InternetAddressType.IPv6 && raw.length == 16) {
      // Unspecified ::
      if (raw.every((byte) => byte == 0)) return true;
      // Unique Local Address fc00::/7
      if ((raw[0] & 0xFE) == 0xFC) return true;
      // Link-local fe80::/10
      if (raw[0] == 0xFE && (raw[1] & 0xC0) == 0x80) return true;
      // Site-local (deprecated) fec0::/10
      if (raw[0] == 0xFE && (raw[1] & 0xC0) == 0xC0) return true;
      // IPv4-mapped IPv6 ::ffff:a.b.c.d
      final isV4Mapped =
          raw.take(10).every((b) => b == 0) &&
          raw[10] == 0xFF &&
          raw[11] == 0xFF;
      if (isV4Mapped) {
        return isPrivateOrLocalIpv4Bytes(raw[12], raw[13], raw[14], raw[15]);
      }
      // IPv4-compatible IPv6 ::a.b.c.d
      final isV4Compat = raw.take(12).every((b) => b == 0);
      if (isV4Compat) {
        return isPrivateOrLocalIpv4Bytes(raw[12], raw[13], raw[14], raw[15]);
      }
      // NAT64 well-known prefix 64:ff9b::/96
      final isNat64 =
          raw[0] == 0x00 &&
          raw[1] == 0x64 &&
          raw[2] == 0xFF &&
          raw[3] == 0x9B &&
          raw.skip(4).take(8).every((b) => b == 0);
      if (isNat64) {
        return isPrivateOrLocalIpv4Bytes(raw[12], raw[13], raw[14], raw[15]);
      }
      // 6to4 2002::/16 (embedded IPv4 in bytes 2..5)
      if (raw[0] == 0x20 && raw[1] == 0x02) {
        return isPrivateOrLocalIpv4Bytes(raw[2], raw[3], raw[4], raw[5]);
      }
      // Teredo 2001:0000::/32 (obfuscated client IPv4 in bytes 12..15 XOR 0xFF)
      if (raw[0] == 0x20 &&
          raw[1] == 0x01 &&
          raw[2] == 0x00 &&
          raw[3] == 0x00) {
        return isPrivateOrLocalIpv4Bytes(
          raw[12] ^ 0xFF,
          raw[13] ^ 0xFF,
          raw[14] ^ 0xFF,
          raw[15] ^ 0xFF,
        );
      }
    }
    return false;
  }

  /// 同步检查主机名/IP 字面量是否为本机、内网或畸形数字 IPv4 表示。
  static bool isPrivateOrLocalHostLiteral(String rawHost) {
    final host = normalizeHost(rawHost);
    if (host.isEmpty) return true;
    if (host == 'localhost' ||
        host == 'ip6-localhost' ||
        host == 'ip6-loopback' ||
        host == 'metadata.google.internal' ||
        host.endsWith('.localhost') ||
        host.endsWith('.local') ||
        host.endsWith('.internal')) {
      return true;
    }

    final parsedIp = InternetAddress.tryParse(host);
    if (parsedIp != null) {
      return isPrivateOrLocalAddress(parsedIp);
    }

    // 拦截非标准 IPv4 表示（十进制 2130706433、十六进制 0x7f000001、八进制 0177.0.0.1、简写 127.1）。
    if (_numericOrHexIpv4Variant.hasMatch(host)) {
      return true;
    }

    return false;
  }

  /// 计算 URI 的有效端口（http 默认 80，https 默认 443）。
  static int effectivePort(Uri uri) {
    if (uri.hasPort) return uri.port;
    return uri.scheme.toLowerCase() == 'https' ? 443 : 80;
  }

  /// 严格比对两个 HTTP(S) URI 是否同源（协议 + 归一化主机 + 有效端口）。
  static bool isSameOrigin(Uri a, Uri b) {
    return a.scheme.toLowerCase() == b.scheme.toLowerCase() &&
        normalizeHost(a.host) == normalizeHost(b.host) &&
        effectivePort(a) == effectivePort(b);
  }

  /// 为 [HttpClient] 挂载 DNS Pinning 连接工厂，在建连前单次解析并校验全部目标 IP，
  /// 直连已校验 IP（同时保留原始域名供 TLS SNI 与证书校验），阻断 DNS Rebinding (TOCTOU)。
  ///
  /// 若走系统代理（[proxyHost] 非空）则放行代理建连，不误拦本机代理端口。
  static void configurePinnedConnectionFactory(
    HttpClient client, {
    Uri? allowedOrigin,
    Set<String> allowedHosts = const <String>{},
  }) {
    final normalizedAllowedHosts = allowedHosts
        .map(normalizeHost)
        .where((h) => h.isNotEmpty)
        .toSet();
    client.connectionFactory =
        (Uri uri, String? proxyHost, int? proxyPort) async {
          if (proxyHost != null && proxyHost.isNotEmpty) {
            return Socket.startConnect(proxyHost, proxyPort ?? 80);
          }
          final host = normalizeHost(uri.host);
          final port = effectivePort(uri);
          final originAllowed =
              allowedOrigin != null && isSameOrigin(uri, allowedOrigin);
          final hostAllowed = normalizedAllowedHosts.contains(host);
          if (originAllowed || hostAllowed) {
            return Socket.startConnect(uri.host, port);
          }
          if (isPrivateOrLocalHostLiteral(host)) {
            throw SocketException(
              'Refusing to connect to private or local address: ${uri.host}',
            );
          }
          final parsedIp = InternetAddress.tryParse(host);
          if (parsedIp != null) {
            return Socket.startConnect(parsedIp, port);
          }
          final resolved = await InternetAddress.lookup(
            host,
          ).timeout(const Duration(seconds: 3));
          if (resolved.isEmpty) {
            throw SocketException('DNS lookup returned no addresses: $host');
          }
          for (final addr in resolved) {
            if (isPrivateOrLocalAddress(addr)) {
              throw SocketException(
                'Refusing to connect to resolved private address for $host',
              );
            }
          }
          return Socket.startConnect(resolved.first, port);
        };
  }

  /// 异步校验 URI 合法性及 DNS 解析后的全部目标 IP（阻断域名解析到内网/回环/元数据地址）。
  ///
  /// 优先推荐传入 [allowedOrigin]（严格匹配协议 + 主机 + 端口，防本机跨端口 SSRF）；
  /// 若配置了 [allowedHost]（如内置搜索引擎初始域名），与该主机精确匹配时放行。
  static Future<bool> isUriAllowed(
    Uri uri, {
    Uri? allowedOrigin,
    String? allowedHost,
    DnsLookupCallback? dnsLookup,
  }) async {
    if (uri.scheme != 'http' && uri.scheme != 'https') return false;
    if (uri.userInfo.isNotEmpty) return false;
    final host = normalizeHost(uri.host);
    if (host.isEmpty) return false;

    if (allowedOrigin != null && isSameOrigin(uri, allowedOrigin)) {
      return true;
    }

    if (allowedHost != null && allowedHost.trim().isNotEmpty) {
      if (host == normalizeHost(allowedHost)) {
        return true;
      }
    }

    if (isPrivateOrLocalHostLiteral(host)) {
      return false;
    }

    // 若本身是合法公网 IP 字面量，无需再次 DNS 查询。
    if (InternetAddress.tryParse(host) != null) {
      return true;
    }

    // 单元测试环境下未注入自定义 dnsLookup 时跳过真实宿主 OS DNS 查询，
    // 防止 MockClient 虚构域名或本地 DNS 污染导致测试不确定性。
    if (dnsLookup == null && _isFlutterTest()) {
      return true;
    }

    final lookup = dnsLookup ?? InternetAddress.lookup;
    try {
      final resolved = await lookup(host).timeout(const Duration(seconds: 3));
      if (resolved.isEmpty) {
        return false;
      }
      for (final addr in resolved) {
        if (isPrivateOrLocalAddress(addr)) {
          return false;
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static bool _isFlutterTest() {
    if (!kDebugMode || kIsWeb) return false;
    try {
      return Platform.environment['FLUTTER_TEST'] == 'true';
    } catch (_) {
      return false;
    }
  }
}
