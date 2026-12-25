import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'windows_system_proxy_ffi.dart';

/// 规范化后的系统代理配置快照。
class SystemProxyConfig {
  const SystemProxyConfig({
    this.httpProxy = '',
    this.httpsProxy = '',
    this.bypassRules = const [],
  });

  static const SystemProxyConfig direct = SystemProxyConfig();

  /// HTTP 代理（host:port 格式，无 scheme 前缀；空表示未配置）。
  final String httpProxy;

  /// HTTPS 代理（host:port 格式，无 scheme 前缀；空表示未配置）。
  final String httpsProxy;

  /// 绕过代理规则列表（支持本地短主机名规则、*.domain、.domain、IP 通配符及 CIDR）。
  final List<String> bypassRules;

  bool get isDirect => httpProxy.isEmpty && httpsProxy.isEmpty;

  /// 为指定 [uri] 生成 dart:io HttpClient.findProxy 所需的 PAC 风格指令。
  String findProxyForUri(Uri uri) {
    if (isDirect) return 'DIRECT';

    final host = uri.host.trim();
    if (host.isEmpty) return 'DIRECT';

    // 始终直连回环与局域网私网地址，确保手机连接（局域网直连）、LM Studio、本地 MCP 与本地 SearXNG 不被代理拦截。
    if (isAlwaysDirectHost(host)) {
      return 'DIRECT';
    }

    if (matchesBypassRules(host, uri.port, bypassRules)) {
      return 'DIRECT';
    }

    final scheme = uri.scheme.toLowerCase();
    final isSecure = scheme == 'https' || scheme == 'wss';
    final selected = isSecure
        ? (httpsProxy.isNotEmpty ? httpsProxy : httpProxy)
        : (httpProxy.isNotEmpty ? httpProxy : httpsProxy);

    if (selected.isEmpty) return 'DIRECT';
    return 'PROXY $selected';
  }

  /// 从标准环境变量（HTTP_PROXY / HTTPS_PROXY / ALL_PROXY / NO_PROXY）解析代理配置。
  factory SystemProxyConfig.fromEnvironment([Map<String, String>? env]) {
    final map = env ?? Platform.environment;
    String readEnv(String upper) {
      return (map[upper] ?? map[upper.toLowerCase()] ?? '').trim();
    }

    final allProxy = normalizeHttpProxyEndpoint(readEnv('ALL_PROXY'));
    final httpProxy =
        normalizeHttpProxyEndpoint(readEnv('HTTP_PROXY')).isNotEmpty
        ? normalizeHttpProxyEndpoint(readEnv('HTTP_PROXY'))
        : allProxy;
    final httpsProxy =
        normalizeHttpProxyEndpoint(readEnv('HTTPS_PROXY')).isNotEmpty
        ? normalizeHttpProxyEndpoint(readEnv('HTTPS_PROXY'))
        : (httpProxy.isNotEmpty ? httpProxy : allProxy);

    final noProxy = readEnv('NO_PROXY');
    final bypass = splitBypassList(noProxy);

    return SystemProxyConfig(
      httpProxy: httpProxy,
      httpsProxy: httpsProxy,
      bypassRules: bypass,
    );
  }

  /// 解析 Windows WinINET/WinHTTP 代理字符串。
  ///
  /// 常见格式：
  /// 1. 127.0.0.1:7890
  /// 2. http://127.0.0.1:7890
  /// 3. http=127.0.0.1:7890;https=127.0.0.1:7890;socks=127.0.0.1:7891
  factory SystemProxyConfig.fromWindowsProxyStrings({
    required String proxy,
    String bypass = '',
  }) {
    final trimmed = proxy.trim();
    if (trimmed.isEmpty) return direct;

    var httpProxy = '';
    var httpsProxy = '';
    var fallbackProxy = '';

    final segments = trimmed.split(';');
    for (final rawSegment in segments) {
      final segment = rawSegment.trim();
      if (segment.isEmpty) continue;
      final eqIndex = segment.indexOf('=');
      if (eqIndex > 0) {
        final proto = segment.substring(0, eqIndex).trim().toLowerCase();
        final value = segment.substring(eqIndex + 1).trim();
        if (proto == 'http') {
          httpProxy = normalizeHttpProxyEndpoint(value);
        } else if (proto == 'https') {
          httpsProxy = normalizeHttpProxyEndpoint(value);
        }
        // dart:io HttpClient.findProxy 仅支持 HTTP CONNECT (PROXY host:port)，忽略纯 socks/ftp 条目。
      } else {
        final normalized = normalizeHttpProxyEndpoint(segment);
        if (normalized.isNotEmpty && fallbackProxy.isEmpty) {
          fallbackProxy = normalized;
        }
      }
    }

    if (httpProxy.isEmpty) httpProxy = fallbackProxy;
    if (httpsProxy.isEmpty) {
      httpsProxy = fallbackProxy.isNotEmpty ? fallbackProxy : httpProxy;
    }
    if (httpProxy.isEmpty && httpsProxy.isEmpty) return direct;

    return SystemProxyConfig(
      httpProxy: httpProxy,
      httpsProxy: httpsProxy,
      bypassRules: splitBypassList(bypass),
    );
  }

  /// 解析 macOS scutil --proxy 输出。
  factory SystemProxyConfig.fromMacScutilOutput(String output) {
    if (output.trim().isEmpty) return direct;

    final values = <String, String>{};
    final exceptions = <String>[];
    var inExceptionsList = false;

    for (final rawLine in output.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('ExceptionsList')) {
        inExceptionsList = true;
        continue;
      }
      if (inExceptionsList) {
        if (line == '}') {
          inExceptionsList = false;
          continue;
        }
        final colonIdx = line.indexOf(':');
        if (colonIdx >= 0) {
          final entry = line.substring(colonIdx + 1).trim();
          if (entry.isNotEmpty) exceptions.add(entry);
        }
        continue;
      }

      final colonIdx = line.indexOf(':');
      if (colonIdx <= 0) continue;
      final key = line.substring(0, colonIdx).trim();
      final value = line.substring(colonIdx + 1).trim();
      values[key] = value;
    }

    final httpEnabled = values['HTTPEnable'] == '1';
    final httpsEnabled = values['HTTPSEnable'] == '1';

    final httpProxy = httpEnabled
        ? formatHostPort(values['HTTPProxy'], values['HTTPPort'])
        : '';
    final httpsProxy = httpsEnabled
        ? formatHostPort(values['HTTPSProxy'], values['HTTPSPort'])
        : '';

    if (httpProxy.isEmpty && httpsProxy.isEmpty) return direct;
    return SystemProxyConfig(
      httpProxy: httpProxy,
      httpsProxy: httpsProxy.isNotEmpty ? httpsProxy : httpProxy,
      bypassRules: List<String>.unmodifiable(exceptions),
    );
  }

  /// 从原生移动端 MethodChannel 返回的 Map 构造代理配置。
  factory SystemProxyConfig.fromPlatformMap(Map<Object?, Object?> map) {
    final httpProxy = normalizeHttpProxyEndpoint(
      map['httpProxy']?.toString() ?? '',
    );
    final httpsProxy = normalizeHttpProxyEndpoint(
      map['httpsProxy']?.toString() ?? '',
    );
    final rawBypass = map['bypass'];
    final bypass = <String>[];
    if (rawBypass is List) {
      for (final item in rawBypass) {
        final entry = item?.toString().trim() ?? '';
        if (entry.isNotEmpty) bypass.add(entry);
      }
    } else if (rawBypass is String) {
      bypass.addAll(splitBypassList(rawBypass));
    }

    if (httpProxy.isEmpty && httpsProxy.isEmpty) return direct;
    return SystemProxyConfig(
      httpProxy: httpProxy,
      httpsProxy: httpsProxy.isNotEmpty ? httpsProxy : httpProxy,
      bypassRules: List<String>.unmodifiable(bypass),
    );
  }

  /// 规范化 HTTP/HTTPS 代理地址为 host:port（兼容 IPv6 [::1]:7890；忽略 socks*://）。
  static String normalizeHttpProxyEndpoint(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return '';

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('socks://') ||
        lower.startsWith('socks4://') ||
        lower.startsWith('socks4a://') ||
        lower.startsWith('socks5://') ||
        lower.startsWith('socks5h://')) {
      return '';
    }

    if (!trimmed.contains('://')) {
      trimmed = 'http://$trimmed';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) return '';
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return '';

    final port = uri.hasPort ? uri.port : (scheme == 'https' ? 443 : 80);
    if (port <= 0 || port > 65535) return '';
    return formatHostPort(uri.host, '$port');
  }

  static String formatHostPort(String? rawHost, String? rawPort) {
    final host = (rawHost ?? '').trim();
    final port = int.tryParse((rawPort ?? '').trim()) ?? 0;
    if (host.isEmpty || port <= 0 || port > 65535) return '';
    final needsBrackets = host.contains(':') && !host.startsWith('[');
    final formattedHost = needsBrackets ? '[$host]' : host;
    return '$formattedHost:$port';
  }

  static List<String> splitBypassList(String raw) {
    if (raw.trim().isEmpty) return const [];
    return raw
        .split(RegExp(r'[;,\s|]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }

  /// 判断目标主机是否属于应始终直连的回环、本机或局域网私有地址。
  static bool isAlwaysDirectHost(String rawHost) {
    var host = rawHost.trim().toLowerCase();
    if (host.startsWith('[') && host.endsWith(']')) {
      host = host.substring(1, host.length - 1);
    }
    if (host.isEmpty) return true;
    if (host == 'localhost' ||
        host == 'ip6-localhost' ||
        host.endsWith('.localhost') ||
        host.endsWith('.local')) {
      return true;
    }

    final ip = InternetAddress.tryParse(host);
    if (ip == null) return false;
    if (ip.isLoopback || ip.isLinkLocal || ip.isMulticast) return true;

    final raw = ip.rawAddress;
    if (ip.type == InternetAddressType.IPv4 && raw.length == 4) {
      final a = raw[0];
      final b = raw[1];
      if (a == 0 || a == 10 || a == 127) return true;
      if (a == 169 && b == 254) return true;
      if (a == 172 && b >= 16 && b <= 31) return true;
      if (a == 192 && b == 168) return true;
    } else if (ip.type == InternetAddressType.IPv6 && raw.length == 16) {
      // Unique local fc00::/7 or unspecified ::
      if ((raw[0] & 0xFE) == 0xFC) return true;
      if (raw.every((byte) => byte == 0)) return true;
      // IPv4-mapped IPv6 ::ffff:a.b.c.d
      final isV4Mapped =
          raw.take(10).every((byte) => byte == 0) &&
          raw[10] == 0xFF &&
          raw[11] == 0xFF;
      if (isV4Mapped) {
        final a = raw[12];
        final b = raw[13];
        if (a == 0 || a == 10 || a == 127) return true;
        if (a == 169 && b == 254) return true;
        if (a == 172 && b >= 16 && b <= 31) return true;
        if (a == 192 && b == 168) return true;
      }
    }
    return false;
  }

  /// 线性时间通配符匹配（仅支持 `*` 匹配任意长度子串），避免正则多 `*` 回溯导致的 ReDoS。
  static bool _matchesGlobLinear(String pattern, String input) {
    var pIdx = 0;
    var sIdx = 0;
    var starIdx = -1;
    var matchIdx = 0;

    while (sIdx < input.length) {
      if (pIdx < pattern.length && pattern.codeUnitAt(pIdx) == input.codeUnitAt(sIdx)) {
        pIdx++;
        sIdx++;
      } else if (pIdx < pattern.length && pattern.codeUnitAt(pIdx) == 0x2A /* * */) {
        starIdx = pIdx++;
        matchIdx = sIdx;
      } else if (starIdx != -1) {
        pIdx = starIdx + 1;
        sIdx = ++matchIdx;
      } else {
        return false;
      }
    }
    while (pIdx < pattern.length && pattern.codeUnitAt(pIdx) == 0x2A /* * */) {
      pIdx++;
    }
    return pIdx == pattern.length;
  }

  /// 检查目标主机/端口是否命中系统绕过规则。
  static bool matchesBypassRules(
    String rawHost,
    int port,
    List<String> rules,
  ) {
    if (rules.isEmpty) return false;
    var host = rawHost.trim().toLowerCase();
    if (host.startsWith('[') && host.endsWith(']')) {
      host = host.substring(1, host.length - 1);
    }
    if (host.isEmpty) return false;

    for (final rawRule in rules) {
      final rule = rawRule.trim().toLowerCase();
      if (rule.isEmpty) continue;
      if (rule == '*') return true;
      if (rule == '<local>') {
        if (!host.contains('.')) return true;
        continue;
      }

      // 去掉可选 scheme 前缀（如 Windows/IE 绕过列表中的 http://...）
      var pattern = rule;
      final schemeIdx = pattern.indexOf('://');
      if (schemeIdx >= 0) {
        pattern = pattern.substring(schemeIdx + 3);
      }
      final slashIdx = pattern.indexOf('/');
      if (slashIdx > 0) {
        final cidr = _matchesIpv4Cidr(host, pattern);
        if (cidr != null) {
          if (cidr) return true;
          continue;
        }
        pattern = pattern.substring(0, slashIdx);
      }

      // 处理带方括号的 IPv6 规则（支持 `[::1]` 与 `[2001:db8::1]:8080`）或普通 host:port
      int? rulePort;
      if (pattern.startsWith('[')) {
        final closeBracket = pattern.indexOf(']');
        if (closeBracket > 1) {
          final afterBracket = pattern.substring(closeBracket + 1);
          if (afterBracket.startsWith(':')) {
            final parsedPort = int.tryParse(afterBracket.substring(1));
            if (parsedPort != null) {
              rulePort = parsedPort;
            }
          }
          pattern = pattern.substring(1, closeBracket);
        }
      } else if (pattern.indexOf(':') == pattern.lastIndexOf(':') &&
          pattern.contains(':')) {
        final colonIdx = pattern.lastIndexOf(':');
        final parsedPort = int.tryParse(pattern.substring(colonIdx + 1));
        if (parsedPort != null) {
          rulePort = parsedPort;
          pattern = pattern.substring(0, colonIdx);
        }
      }
      if (rulePort != null && port > 0 && rulePort != port) {
        continue;
      }

      if (pattern.startsWith('.')) {
        final suffix = pattern.substring(1);
        if (host == suffix || host.endsWith(pattern)) return true;
        continue;
      }

      if (pattern.contains('*')) {
        if (_matchesGlobLinear(pattern, host)) return true;
        continue;
      }

      if (host == pattern || host.endsWith('.$pattern')) {
        return true;
      }
    }
    return false;
  }

  // 匹配 IPv4 CIDR（支持完整 192.168.0.0/16 与 macOS 简写 169.254/16）。
  static bool? _matchesIpv4Cidr(String host, String cidrRule) {
    final parts = cidrRule.split('/');
    if (parts.length != 2) return null;
    final prefixLen = int.tryParse(parts[1]);
    if (prefixLen == null || prefixLen < 0 || prefixLen > 32) return null;

    final octets = parts[0].split('.');
    if (octets.isEmpty || octets.length > 4) return null;
    final parsedOctets = <int>[];
    for (final o in octets) {
      final v = int.tryParse(o);
      if (v == null || v < 0 || v > 255) return null;
      parsedOctets.add(v);
    }
    while (parsedOctets.length < 4) {
      parsedOctets.add(0);
    }

    final hostIp = InternetAddress.tryParse(host);
    if (hostIp == null || hostIp.type != InternetAddressType.IPv4) {
      return false;
    }

    final hostBytes = hostIp.rawAddress;
    final hostInt =
        (hostBytes[0] << 24) |
        (hostBytes[1] << 16) |
        (hostBytes[2] << 8) |
        hostBytes[3];
    final netInt =
        (parsedOctets[0] << 24) |
        (parsedOctets[1] << 16) |
        (parsedOctets[2] << 8) |
        parsedOctets[3];
    final mask = prefixLen == 0 ? 0 : (0xFFFFFFFF << (32 - prefixLen)) & 0xFFFFFFFF;
    return (hostInt & mask) == (netInt & mask);
  }
}

/// 全局系统代理服务：通过 [HttpOverrides] 让应用内所有 HTTP/HTTPS/WebSocket 请求自动遵循系统代理。
class SystemProxyService {
  SystemProxyService._();

  static final SystemProxyService instance = SystemProxyService._();

  static const MethodChannel _channel = MethodChannel(
    'me.huanmeng.lumenflow/system_proxy',
  );

  static const Duration _windowsSyncTtl = Duration(seconds: 3);
  static const Duration _asyncRefreshTtl = Duration(seconds: 15);

  SystemProxyConfig _cachedConfig = SystemProxyConfig.direct;
  DateTime? _lastUpdatedAt;
  Future<void>? _inFlightRefresh;
  bool _installed = false;

  // 当前缓存的系统代理配置快照。
  SystemProxyConfig get currentConfig => _cachedConfig;

  /// 安装全局 [HttpOverrides]，并立即初始化一次代理配置。
  static void install() {
    if (instance._installed) return;
    instance._installed = true;
    instance._refreshSyncFastPath();
    HttpOverrides.global = _SystemProxyHttpOverrides(instance);
    if (!Platform.isWindows) {
      unawaited(instance.refresh(force: true));
    }
  }

  /// HttpClient.findProxy 同步回调（永不阻塞 UI 线程）。
  String findProxy(Uri uri) {
    final now = DateTime.now();
    if (Platform.isWindows) {
      if (_lastUpdatedAt == null ||
          now.difference(_lastUpdatedAt!) >= _windowsSyncTtl) {
        _refreshSyncFastPath();
      }
    } else {
      if (_lastUpdatedAt == null ||
          now.difference(_lastUpdatedAt!) >= _asyncRefreshTtl) {
        unawaited(refresh());
      }
    }
    return _cachedConfig.findProxyForUri(uri);
  }

  // 同步快速路径：Windows 直接经由 WinHTTP FFI 微秒级读取，其余平台先读环境变量。
  void _refreshSyncFastPath() {
    if (Platform.isWindows) {
      final raw = WindowsSystemProxyReader.readCurrentUserProxy();
      final winConfig = raw != null
          ? SystemProxyConfig.fromWindowsProxyStrings(
              proxy: raw.proxy,
              bypass: raw.bypass,
            )
          : SystemProxyConfig.direct;
      _cachedConfig = winConfig.isDirect
          ? SystemProxyConfig.fromEnvironment()
          : winConfig;
      _lastUpdatedAt = DateTime.now();
      return;
    }

    _cachedConfig = SystemProxyConfig.fromEnvironment();
  }

  /// 异步刷新系统代理快照（用于启动后、切回前台及缓存过期时）。
  Future<void> refresh({bool force = false}) {
    if (!force && _inFlightRefresh != null) {
      return _inFlightRefresh!;
    }
    final future = _refreshInternal();
    _inFlightRefresh = future;
    future.whenComplete(() {
      if (identical(_inFlightRefresh, future)) {
        _inFlightRefresh = null;
      }
    });
    return future;
  }

  Future<void> _refreshInternal() async {
    try {
      if (Platform.isWindows) {
        _refreshSyncFastPath();
        return;
      }

      SystemProxyConfig resolved = SystemProxyConfig.direct;
      if (Platform.isAndroid || Platform.isIOS) {
        resolved = await _readMobilePlatformProxy();
      } else if (Platform.isMacOS) {
        resolved = await _readMacOsProxy();
      } else if (Platform.isLinux) {
        resolved = await _readLinuxProxy();
      }

      if (resolved.isDirect) {
        resolved = SystemProxyConfig.fromEnvironment();
      }
      _cachedConfig = resolved;
      _lastUpdatedAt = DateTime.now();
    } catch (error) {
      debugPrint('读取系统代理失败，回退环境变量: $error');
      _cachedConfig = SystemProxyConfig.fromEnvironment();
      _lastUpdatedAt = DateTime.now();
    }
  }

  Future<SystemProxyConfig> _readMobilePlatformProxy() async {
    try {
      final raw = await _channel.invokeMethod<dynamic>('getSystemProxy');
      if (raw is Map) {
        return SystemProxyConfig.fromPlatformMap(raw);
      }
    } on MissingPluginException {
      // 测试环境或不支持通道时静默回退。
    } catch (_) {
      // 忽略瞬时原生查询异常。
    }
    return SystemProxyConfig.direct;
  }

  Future<SystemProxyConfig> _readMacOsProxy() async {
    final nativeConfig = await _readMobilePlatformProxy();
    if (!nativeConfig.isDirect) {
      return nativeConfig;
    }
    try {
      final result = await Process.run('scutil', const ['--proxy']).timeout(
        const Duration(seconds: 2),
      );
      if (result.exitCode == 0 && result.stdout is String) {
        return SystemProxyConfig.fromMacScutilOutput(result.stdout as String);
      }
    } catch (_) {
      // 沙盒或命令不可用时回退环境变量。
    }
    return SystemProxyConfig.direct;
  }

  Future<SystemProxyConfig> _readLinuxProxy() async {
    final envConfig = SystemProxyConfig.fromEnvironment();
    if (!envConfig.isDirect) return envConfig;

    // 环境变量未配置时，尝试读取 GNOME 系统手动代理配置。
    try {
      final modeRes = await Process.run('gsettings', const [
        'get',
        'org.gnome.system.proxy',
        'mode',
      ]).timeout(const Duration(seconds: 2));
      if (modeRes.exitCode != 0) return SystemProxyConfig.direct;
      final mode = _unquoteGSettings(modeRes.stdout.toString());
      if (mode != 'manual') return SystemProxyConfig.direct;

      final results = await Future.wait<ProcessResult>([
        Process.run('gsettings', const [
          'get',
          'org.gnome.system.proxy.http',
          'host',
        ]),
        Process.run('gsettings', const [
          'get',
          'org.gnome.system.proxy.http',
          'port',
        ]),
        Process.run('gsettings', const [
          'get',
          'org.gnome.system.proxy.https',
          'host',
        ]),
        Process.run('gsettings', const [
          'get',
          'org.gnome.system.proxy.https',
          'port',
        ]),
        Process.run('gsettings', const [
          'get',
          'org.gnome.system.proxy',
          'ignore-hosts',
        ]),
      ]).timeout(const Duration(seconds: 2));

      final httpHost = _unquoteGSettings(results[0].stdout.toString());
      final httpPort = results[1].stdout.toString().trim();
      final httpsHost = _unquoteGSettings(results[2].stdout.toString());
      final httpsPort = results[3].stdout.toString().trim();
      final ignoreRaw = results[4].stdout.toString().trim();

      final httpProxy = SystemProxyConfig.formatHostPort(httpHost, httpPort);
      final httpsProxy = SystemProxyConfig.formatHostPort(httpsHost, httpsPort);
      if (httpProxy.isEmpty && httpsProxy.isEmpty) {
        return SystemProxyConfig.direct;
      }

      final bypass = parseGSettingsStringList(ignoreRaw);
      return SystemProxyConfig(
        httpProxy: httpProxy,
        httpsProxy: httpsProxy.isNotEmpty ? httpsProxy : httpProxy,
        bypassRules: bypass,
      );
    } catch (_) {
      return SystemProxyConfig.direct;
    }
  }

  static String _unquoteGSettings(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length >= 2 &&
        ((trimmed.startsWith("'") && trimmed.endsWith("'")) ||
            (trimmed.startsWith('"') && trimmed.endsWith('"')))) {
      return trimmed.substring(1, trimmed.length - 1).trim();
    }
    return trimmed;
  }

  /// 解析 GNOME gsettings 字符串数组输出，如 ['localhost', '127.0.0.0/8']。
  static List<String> parseGSettingsStringList(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == '@as []' || trimmed == '[]') {
      return const [];
    }
    final matches = RegExp(r"'([^']+)'|" r'"([^"]+)"').allMatches(trimmed);
    return [
      for (final m in matches)
        (m.group(1) ?? m.group(2) ?? '').trim(),
    ].where((e) => e.isNotEmpty).toList(growable: false);
  }
}

class _SystemProxyHttpOverrides extends HttpOverrides {
  _SystemProxyHttpOverrides(this._service);

  final SystemProxyService _service;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = _service.findProxy;
    return client;
  }
}
