import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'local_web_parser.dart';

/// 本地联网搜索与网页正文抓取异常。
class LocalWebSearchException implements Exception {
  const LocalWebSearchException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// - `search`: 并发请求 Bing（cn.bing.com）与百度（www.baidu.com），单引擎 4 秒硬超时熔断，
///   在后台 Isolate 完成 DOM 解析、Bing 追踪链本地 Base64 解码与 RRF 倒数排名融合。
/// - `fetch`: 自动跟随 HTTP 30x 重定向（兼容百度中转链）、8 秒硬超时、2 MB 流式体积上限、
///   非网页 Content-Type 拦截、内网/回环 SSRF 阻断，并在后台 Isolate 完成四步法正文清洗。
class LocalWebSearchClient {
  LocalWebSearchClient({
    http.Client? client,
    this.searchTimeout = defaultSearchTimeout,
    this.fetchTimeout = defaultFetchTimeout,
    this.maxFetchBytes = defaultMaxFetchBytes,
    this.maxRedirects = defaultMaxRedirects,
    this.maxFetchChars = LocalWebParser.defaultMaxContentChars,
    this.useIsolate = true,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  static const Duration defaultSearchTimeout = Duration(seconds: 4);
  static const Duration defaultFetchTimeout = Duration(seconds: 8);
  static const int defaultMaxFetchBytes = 2 * 1024 * 1024;
  static const int defaultMaxSearchHtmlBytes = 2 * 1024 * 1024;
  static const int defaultMaxRedirects = 8;
  static const int maxQueryLength = 128;
  static const int maxUrlLength = 8192;
  static const int defaultSearchCount = 8;

  static const String desktopChromeUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
      'AppleWebKit/537.36 (KHTML, like Gecko) '
      'Chrome/134.0.0.0 Safari/537.36';

  static const Map<String, String> defaultHeaders = <String, String>{
    'User-Agent': desktopChromeUserAgent,
    'Accept':
        'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
    'Cache-Control': 'no-cache',
  };

  final http.Client _client;
  final bool _ownsClient;
  final Duration searchTimeout;
  final Duration fetchTimeout;
  final int maxFetchBytes;
  final int maxRedirects;
  final int maxFetchChars;
  final bool useIsolate;

  /// 聚合 Bing 与百度搜索结果，返回结构化条目及精简纯文本。
  Future<({List<LocalSearchHit> hits, String formattedText})> search({
    required String query,
    int count = defaultSearchCount,
  }) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      throw const LocalWebSearchException('搜索关键词不能为空。');
    }
    if (trimmedQuery.runes.length > maxQueryLength) {
      throw const LocalWebSearchException('搜索关键词不能超过 128 个字符。');
    }

    final clampedCount = count.clamp(1, LocalWebParser.maxResultsLimit);
    final bingUri = Uri.https('cn.bing.com', '/search', <String, String>{
      'q': trimmedQuery,
      'setlang': 'zh-hans',
    });
    final baiduUri = Uri.https('www.baidu.com', '/s', <String, String>{
      'wd': trimmedQuery,
    });

    final results = await Future.wait<({Uint8List? bytes, String? contentType})>([
      _fetchSearchEngineRaw(bingUri),
      _fetchSearchEngineRaw(baiduUri),
    ]);

    final bingRaw = results[0];
    final baiduRaw = results[1];
    if (bingRaw.bytes == null && baiduRaw.bytes == null) {
      throw const LocalWebSearchException(
        '搜索请求失败或超时，请稍后重试或换个关键词。',
      );
    }

    if (useIsolate) {
      return _runSearchInIsolate(
        bingBytes: bingRaw.bytes,
        bingContentType: bingRaw.contentType,
        baiduBytes: baiduRaw.bytes,
        baiduContentType: baiduRaw.contentType,
        maxResults: clampedCount,
      );
    }
    return parseAndFuseSearchInIsolate(
      bingBytes: bingRaw.bytes,
      bingContentType: bingRaw.contentType,
      baiduBytes: baiduRaw.bytes,
      baiduContentType: baiduRaw.contentType,
      maxResults: clampedCount,
    );
  }

  /// 读取单个网页正文（自动跟随重定向、8s 超时、2MB 上限、非网页拦截、四步法清洗）。
  Future<({String finalUrl, String title, String content, bool truncated})>
  fetch({required String url}) async {
    final trimmedUrl = url.trim();
    final validationError = validateFetchUrl(trimmedUrl);
    if (validationError != null) {
      throw LocalWebSearchException(validationError);
    }

    final fetched = await _fetchPageWithRedirects(Uri.parse(trimmedUrl));
    final contentType = fetched.contentType;
    if (!_isSupportedWebContentType(contentType)) {
      throw LocalWebSearchException(
        '不支持的非网页文件${contentType != null && contentType.isNotEmpty ? '（$contentType）' : ''}。',
      );
    }

    final isPlainText = _isPlainTextContentType(contentType);

    // 针对百度 link?url 返回 200 HTML 内嵌 JS/Meta 跳转的兜底跟随（最多 1 次）
    var targetBytes = fetched.bytes;
    var targetContentType = contentType;
    var finalUrl = fetched.finalUrl;

    if (!isPlainText && targetBytes.length <= 65536) {
      final headText = LocalWebParser.decodeHtmlBytes(
        targetBytes,
        contentTypeHeader: targetContentType,
      );
      final clientRedirect = LocalWebParser.extractClientRedirectUrl(
        headText,
        finalUrl,
      );
      if (clientRedirect != null && validateFetchUrl(clientRedirect) == null) {
        try {
          final followed = await _fetchPageWithRedirects(
            Uri.parse(clientRedirect),
          );
          if (_isSupportedWebContentType(followed.contentType)) {
            targetBytes = followed.bytes;
            targetContentType = followed.contentType;
            finalUrl = followed.finalUrl;
          }
        } catch (_) {
          // 二次跳转失败时保留首次结果进入清洗判断。
        }
      }
    }

    final effectiveIsPlainText = _isPlainTextContentType(targetContentType);
    final ExtractedWebPage extracted;
    if (useIsolate) {
      extracted = await _runExtractInIsolate(
        bytes: targetBytes,
        contentType: targetContentType,
        isPlainText: effectiveIsPlainText,
        maxChars: maxFetchChars,
      );
    } else {
      extracted = decodeAndExtractWebPageInIsolate(
        bytes: targetBytes,
        contentType: targetContentType,
        isPlainText: effectiveIsPlainText,
        maxChars: maxFetchChars,
      );
    }

    if (extracted.unreadable) {
      throw LocalWebSearchException(
        extracted.failureReason ?? LocalWebParser.unreadablePageMessage,
      );
    }

    return (
      finalUrl: finalUrl,
      title: extracted.title,
      content: extracted.content,
      truncated: extracted.truncated,
    );
  }

  /// 校验目标 URL（HTTP/HTTPS、含主机名、无内嵌凭据、≤8192 字符、拒绝本地与内网 SSRF 地址）。
  static String? validateFetchUrl(String rawUrl) {
    if (rawUrl.isEmpty) {
      return 'URL must not be empty.';
    }
    if (rawUrl.length > maxUrlLength) {
      return 'URL must be $maxUrlLength characters or fewer.';
    }
    final uri = Uri.tryParse(rawUrl);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'URL must be a valid http or https URL with a host.';
    }
    if (uri.userInfo.isNotEmpty) {
      return 'URL must not contain embedded username or password credentials.';
    }
    if (_isPrivateOrLocalHost(uri.host)) {
      return 'Refusing to fetch private or local network address: ${uri.host}.';
    }
    return null;
  }

  static bool _isPrivateOrLocalHost(String rawHost) {
    final host = rawHost.trim().toLowerCase();
    if (host.isEmpty) return true;
    if (host == 'localhost' ||
        host == 'ip6-localhost' ||
        host.endsWith('.localhost') ||
        host.endsWith('.local') ||
        host.endsWith('.internal')) {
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
      if (a == 100 && b >= 64 && b <= 127) return true; // CGNAT
    } else if (ip.type == InternetAddressType.IPv6 && raw.length == 16) {
      // Unique local fc00::/7 or unspecified ::
      if ((raw[0] & 0xFE) == 0xFC) return true;
      if (raw.every((byte) => byte == 0)) return true;
    }
    return false;
  }

  Future<({Uint8List? bytes, String? contentType})> _fetchSearchEngineRaw(
    Uri uri,
  ) async {
    try {
      final fetched = await _sendBoundedGet(
        uri,
        timeout: searchTimeout,
        maxBytes: defaultMaxSearchHtmlBytes,
        followRedirects: true,
      );
      if (fetched.statusCode != 200) {
        return (bytes: null, contentType: null);
      }
      return (bytes: fetched.bytes, contentType: fetched.contentType);
    } catch (_) {
      // 任一搜索引擎超时、报错或被拦截时直接返回空，绝不阻塞另一方。
      return (bytes: null, contentType: null);
    }
  }

  Future<({Uint8List bytes, String? contentType, String finalUrl})>
  _fetchPageWithRedirects(Uri initialUri) async {
    final deadline = DateTime.now().add(fetchTimeout);
    var currentUri = initialUri;

    for (var hop = 0; hop <= maxRedirects; hop++) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        throw const LocalWebSearchException('网页读取超时，请尝试其他搜索结果链接。');
      }

      final response = await _sendBoundedGet(
        currentUri,
        timeout: remaining,
        maxBytes: maxFetchBytes,
        followRedirects: false,
        enforceWebContentType: true,
      );

      final status = response.statusCode;
      if (status == 301 ||
          status == 302 ||
          status == 303 ||
          status == 307 ||
          status == 308) {
        final location = response.locationHeader;
        if (location == null || location.isEmpty) {
          throw LocalWebSearchException('目标网页重定向失败（HTTP $status）。');
        }
        final nextUri = currentUri.resolve(location);
        final err = validateFetchUrl(nextUri.toString());
        if (err != null) {
          throw LocalWebSearchException(err);
        }
        currentUri = nextUri;
        continue;
      }

      if (status < 200 || status >= 300) {
        if (status == 403 || status == 429 || status == 503) {
          throw const LocalWebSearchException(
            LocalWebParser.unreadablePageMessage,
          );
        }
        throw LocalWebSearchException('网页请求失败（HTTP $status），请尝试读取其他搜索结果链接。');
      }

      return (
        bytes: response.bytes,
        contentType: response.contentType,
        finalUrl: currentUri.toString(),
      );
    }

    throw const LocalWebSearchException('网页重定向次数过多，无法读取。');
  }

  Future<
    ({
      int statusCode,
      Uint8List bytes,
      String? contentType,
      String? locationHeader,
    })
  >
  _sendBoundedGet(
    Uri uri, {
    required Duration timeout,
    required int maxBytes,
    required bool followRedirects,
    bool enforceWebContentType = false,
  }) async {
    final request = http.Request('GET', uri)
      ..followRedirects = followRedirects
      ..maxRedirects = maxRedirects;
    request.headers.addAll(defaultHeaders);

    final http.StreamedResponse streamed;
    try {
      streamed = await _client.send(request).timeout(timeout);
    } on TimeoutException {
      throw const LocalWebSearchException('网页读取超时，请尝试其他搜索结果链接。');
    } catch (error) {
      throw LocalWebSearchException('网络请求失败：$error');
    }

    final status = streamed.statusCode;
    final contentType = streamed.headers['content-type'];
    final location = streamed.headers['location'];

    // 重定向响应无需读取响应体，直接取消流
    if (!followRedirects &&
        (status == 301 ||
            status == 302 ||
            status == 303 ||
            status == 307 ||
            status == 308)) {
      await _drainOrCancelQuietly(streamed.stream);
      return (
        statusCode: status,
        bytes: Uint8List(0),
        contentType: contentType,
        locationHeader: location,
      );
    }

    if (enforceWebContentType &&
        status >= 200 &&
        status < 300 &&
        !_isSupportedWebContentType(contentType)) {
      await _drainOrCancelQuietly(streamed.stream);
      throw LocalWebSearchException(
        '不支持的非网页文件${contentType != null && contentType.isNotEmpty ? '（$contentType）' : ''}。',
      );
    }

    final declaredLength = streamed.contentLength;
    if (declaredLength != null && declaredLength > maxBytes) {
      await _drainOrCancelQuietly(streamed.stream);
      throw LocalWebSearchException(
        '网页体积超过 ${maxBytes ~/ (1024 * 1024)} MB 限制，已中止读取。',
      );
    }

    final builder = BytesBuilder(copy: false);
    final deadline = DateTime.now().add(timeout);
    final completer = Completer<Uint8List>();
    late StreamSubscription<List<int>> sub;

    sub = streamed.stream.listen(
      (chunk) {
        if (completer.isCompleted) return;
        if (DateTime.now().isAfter(deadline)) {
          unawaited(sub.cancel());
          completer.completeError(
            const LocalWebSearchException('网页读取超时，请尝试其他搜索结果链接。'),
          );
          return;
        }
        if (builder.length + chunk.length > maxBytes) {
          unawaited(sub.cancel());
          completer.completeError(
            LocalWebSearchException(
              '网页体积超过 ${maxBytes ~/ (1024 * 1024)} MB 限制，已中止读取。',
            ),
          );
          return;
        }
        builder.add(chunk);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(LocalWebSearchException('网络读取失败：$error'));
        }
      },
      onDone: () {
        if (!completer.isCompleted) {
          completer.complete(builder.takeBytes());
        }
      },
      cancelOnError: true,
    );

    final bytes = await completer.future.timeout(
      timeout,
      onTimeout: () {
        unawaited(sub.cancel());
        throw const LocalWebSearchException('网页读取超时，请尝试其他搜索结果链接。');
      },
    );

    return (
      statusCode: status,
      bytes: bytes,
      contentType: contentType,
      locationHeader: location,
    );
  }

  static Future<void> _drainOrCancelQuietly(http.ByteStream stream) async {
    try {
      final sub = stream.listen((_) {}, onError: (_) {});
      await sub.cancel();
    } catch (_) {
      // Ignore cleanup errors.
    }
  }

  static bool _isSupportedWebContentType(String? rawContentType) {
    if (rawContentType == null || rawContentType.trim().isEmpty) {
      return true;
    }
    final mime = rawContentType.split(';').first.trim().toLowerCase();
    return mime == 'text/html' ||
        mime == 'application/xhtml+xml' ||
        mime == 'text/plain' ||
        mime == 'text/markdown' ||
        mime == 'application/xml' ||
        mime == 'text/xml';
  }

  static bool _isPlainTextContentType(String? rawContentType) {
    if (rawContentType == null || rawContentType.trim().isEmpty) {
      return false;
    }
    final mime = rawContentType.split(';').first.trim().toLowerCase();
    return mime == 'text/plain' || mime == 'text/markdown';
  }

  static Future<({List<LocalSearchHit> hits, String formattedText})>
  _runSearchInIsolate({
    required Uint8List? bingBytes,
    required String? bingContentType,
    required Uint8List? baiduBytes,
    required String? baiduContentType,
    required int maxResults,
  }) {
    return Isolate.run(
      () => parseAndFuseSearchInIsolate(
        bingBytes: bingBytes,
        bingContentType: bingContentType,
        baiduBytes: baiduBytes,
        baiduContentType: baiduContentType,
        maxResults: maxResults,
      ),
    );
  }

  static Future<ExtractedWebPage> _runExtractInIsolate({
    required Uint8List bytes,
    required String? contentType,
    required bool isPlainText,
    required int maxChars,
  }) {
    return Isolate.run(
      () => decodeAndExtractWebPageInIsolate(
        bytes: bytes,
        contentType: contentType,
        isPlainText: isPlainText,
        maxChars: maxChars,
      ),
    );
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
