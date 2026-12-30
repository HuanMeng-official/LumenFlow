import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../contracts/ai_error.dart';
import '../contracts/cancellation_token.dart';
import '../transport/http_stream_utils.dart';
import '../transport/ssrf_guard.dart';
import 'extra_root_ca_certs.dart';
import 'local_web_parser.dart';
import 'web_search_config.dart';

/// 本地联网搜索与网页正文抓取异常。
class LocalWebSearchException implements Exception {
  const LocalWebSearchException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 1. search: 并发请求用户已启用的搜索引擎（支持 Bing、百度、DuckDuckGo、Yahoo、搜狗、
///   Wikipedia 及 Google CSE、Serper、Tavily、Brave、Exa、博查、SearXNG），
///   单引擎独立超时熔断，在后台 Isolate 完成解析与 RRF 倒数排名融合。
/// 2. fetch: 自动跟随 HTTP 30x 重定向（兼容百度中转链）、12 秒硬超时、2 MB 流式体积上限、
///   非网页 Content-Type 拦截、内网/回环 SSRF 阻断，并在后台 Isolate 完成多级正文清洗。
class LocalWebSearchClient {
  LocalWebSearchClient({
    http.Client? client,
    this.config = WebSearchConfig.defaults,
    this.searchTimeout = defaultSearchTimeout,
    this.apiSearchTimeout = defaultApiSearchTimeout,
    this.fetchTimeout = defaultFetchTimeout,
    this.maxFetchBytes = defaultMaxFetchBytes,
    this.maxRedirects = defaultMaxRedirects,
    this.maxFetchChars = LocalWebParser.defaultMaxContentChars,
    this.useIsolate = true,
  }) : _client = client ?? _createDefaultHttpClient(config),
       _ownsClient = client == null;

  static http.Client _createDefaultHttpClient(WebSearchConfig config) {
    final securityContext = buildWebFetchSecurityContext();
    final ioHttpClient = HttpClient(context: securityContext);
    final allowedSearchHosts = <String>{
      'cn.bing.com',
      'www.baidu.com',
      'html.duckduckgo.com',
      'search.yahoo.com',
      'www.sogou.com',
      'zh.wikipedia.org',
      'en.wikipedia.org',
      'www.googleapis.com',
      'google.serper.dev',
      'api.tavily.com',
      'api.search.brave.com',
      'api.exa.ai',
      'api.bochaai.com',
      'api.keenable.ai',
    };
    final allowedOrigins = <Uri>{};
    final searxUri = Uri.tryParse(config.searxngBaseUrl.trim());
    if (searxUri != null &&
        (searxUri.scheme == 'http' || searxUri.scheme == 'https') &&
        searxUri.host.isNotEmpty) {
      // SearXNG 自建地址严格限定到完整 Origin（协议+主机+端口），防止开放本机/内网其他端口。
      allowedOrigins.add(searxUri);
    }
    SsrfGuard.configurePinnedConnectionFactory(
      ioHttpClient,
      securityContext: securityContext,
      allowedOrigins: allowedOrigins,
      allowedHosts: allowedSearchHosts,
    );
    return IOClient(ioHttpClient);
  }

  static const Duration defaultSearchTimeout = Duration(seconds: 4);
  static const Duration defaultApiSearchTimeout = Duration(seconds: 8);
  static const Duration defaultFetchTimeout = Duration(seconds: 12);
  static const Duration defaultMobileRetryTimeout = Duration(seconds: 6);
  static const int defaultMaxFetchBytes = 2 * 1024 * 1024;
  static const int defaultMaxSearchHtmlBytes = 2 * 1024 * 1024;
  static const int defaultMaxRedirects = 10;
  static const int defaultMaxClientRedirects = 2;
  static const int maxClientRedirectProbeBytes = 262144;
  static const int maxQueryLength = 128;
  static const int maxUrlLength = 8192;
  static const int defaultSearchCount = 8;

  static const String desktopChromeUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
      'AppleWebKit/537.36 (KHTML, like Gecko) '
      'Chrome/134.0.0.0 Safari/537.36';

  static const String mobileChromeUserAgent =
      'Mozilla/5.0 (Linux; Android 14; Pixel 8) '
      'AppleWebKit/537.36 (KHTML, like Gecko) '
      'Chrome/134.0.0.0 Mobile Safari/537.36';

  static const Map<String, String> defaultHeaders = <String, String>{
    'User-Agent': desktopChromeUserAgent,
    'Accept':
        'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7',
    'Accept-Language': 'zh-CN,zh;q=0.9,en-US;q=0.8,en;q=0.7',
    'Accept-Encoding': 'gzip',
    'Cache-Control': 'max-age=0',
    'Priority': 'u=0, i',
    'Upgrade-Insecure-Requests': '1',
    'Sec-Fetch-Dest': 'document',
    'Sec-Fetch-Mode': 'navigate',
    'Sec-Fetch-Site': 'none',
    'Sec-Fetch-User': '?1',
    'Sec-Ch-Ua':
        '"Chromium";v="134", "Not:A-Brand";v="24", "Google Chrome";v="134"',
    'Sec-Ch-Ua-Mobile': '?0',
    'Sec-Ch-Ua-Platform': '"Windows"',
  };

  static const Map<String, String> mobileFallbackHeaders = <String, String>{
    'User-Agent': mobileChromeUserAgent,
    'Accept':
        'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7',
    'Accept-Language': 'zh-CN,zh;q=0.9,en-US;q=0.8,en;q=0.7',
    'Accept-Encoding': 'gzip',
    'Cache-Control': 'max-age=0',
    'Priority': 'u=0, i',
    'Upgrade-Insecure-Requests': '1',
    'Sec-Fetch-Dest': 'document',
    'Sec-Fetch-Mode': 'navigate',
    'Sec-Fetch-Site': 'none',
    'Sec-Fetch-User': '?1',
    'Sec-Ch-Ua':
        '"Chromium";v="134", "Not:A-Brand";v="24", "Google Chrome";v="134"',
    'Sec-Ch-Ua-Mobile': '?1',
    'Sec-Ch-Ua-Platform': '"Android"',
  };

  final http.Client _client;
  final bool _ownsClient;
  final WebSearchConfig config;
  final Duration searchTimeout;
  final Duration apiSearchTimeout;
  final Duration fetchTimeout;
  final int maxFetchBytes;
  final int maxRedirects;
  final int maxFetchChars;
  final bool useIsolate;

  static const String _wikipediaUserAgent =
      'LumenFlow/1.0 (https://github.com/HuanMeng-official/LumenFlow)';

  static final RegExp _cjkPattern = RegExp(r'[\u4E00-\u9FFF]');

  /// 并发聚合所有已启用的搜索引擎结果，返回结构化条目及精简纯文本。
  Future<({List<LocalSearchHit> hits, String formattedText})> search({
    required String query,
    int count = defaultSearchCount,
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      throw const LocalWebSearchException('搜索关键词不能为空。');
    }
    if (trimmedQuery.runes.length > maxQueryLength) {
      throw const LocalWebSearchException('搜索关键词不能超过 128 个字符。');
    }

    final activeEngines = config.effectiveEnabledEngines;
    if (activeEngines.isEmpty) {
      throw const LocalWebSearchException(
        '未启用可用的搜索引擎，请在工具管理中的网页搜索设置里配置并启用至少一个搜索引擎。',
      );
    }

    final clampedCount = count.clamp(1, LocalWebParser.maxResultsLimit);
    final rawPayloads = await Future.wait<RawSearchEnginePayload?>(
      activeEngines.map(
        (engine) => _fetchSingleEngine(
          engine: engine,
          query: trimmedQuery,
          count: clampedCount,
          cancellationToken: cancellationToken,
        ),
      ),
    );
    cancellationToken?.throwIfCancelled();

    final payloads = rawPayloads.whereType<RawSearchEnginePayload>().toList(
      growable: false,
    );
    if (payloads.isEmpty) {
      throw const LocalWebSearchException(
        '搜索请求失败或超时，请稍后重试或换个关键词。',
      );
    }

    if (useIsolate) {
      return _runMultiEngineSearchInIsolate(
        payloads: payloads,
        maxResults: clampedCount,
      );
    }
    return parseAndFuseMultiEngineSearchInIsolate(
      payloads: payloads,
      maxResults: clampedCount,
    );
  }

  Future<RawSearchEnginePayload?> _fetchSingleEngine({
    required WebSearchEngineType engine,
    required String query,
    required int count,
    CancellationToken? cancellationToken,
  }) async {
    try {
      cancellationToken?.throwIfCancelled();
      switch (engine) {
        case WebSearchEngineType.bing:
          final uri = Uri.https('cn.bing.com', '/search', <String, String>{
            'q': query,
            'setlang': 'zh-hans',
          });
          return await _fetchDirectHtmlEngine(
            engine,
            uri,
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.baidu:
          final uri = Uri.https('www.baidu.com', '/s', <String, String>{
            'wd': query,
          });
          return await _fetchDirectHtmlEngine(
            engine,
            uri,
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.duckduckgo:
          final uri = Uri.https('html.duckduckgo.com', '/html/', <String, String>{
            'q': query,
          });
          return await _fetchDirectHtmlEngine(
            engine,
            uri,
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.yahoo:
          final uri = Uri.https('search.yahoo.com', '/search', <String, String>{
            'p': query,
          });
          return await _fetchDirectHtmlEngine(
            engine,
            uri,
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.sogou:
          final uri = Uri.https('www.sogou.com', '/web', <String, String>{
            'query': query,
          });
          return await _fetchDirectHtmlEngine(
            engine,
            uri,
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.wikipedia:
          final lang = _cjkPattern.hasMatch(query) ? 'zh' : 'en';
          final uri = Uri.https('$lang.wikipedia.org', '/w/api.php', <String, String>{
            'action': 'query',
            'list': 'search',
            'srsearch': query,
            'srlimit': '$count',
            'utf8': '1',
            'format': 'json',
          });
          final fetched = await _sendBoundedRequestWithSafeRedirects(
            'GET',
            uri,
            headers: const <String, String>{
              'User-Agent': _wikipediaUserAgent,
              'Accept': 'application/json',
            },
            timeout: searchTimeout,
            maxBytes: defaultMaxSearchHtmlBytes,
            allowedHost: uri.host,
            cancellationToken: cancellationToken,
          );
          if (fetched.statusCode != 200) return null;
          return RawSearchEnginePayload(
            engineId: engine.id,
            weight: engine.weight,
            preferDirectUrl: engine.preferDirectUrl,
            bytes: fetched.bytes,
            contentType: fetched.contentType,
            extra: lang,
          );
        case WebSearchEngineType.googleCse:
          final apiKey = config.apiKeyFor(engine);
          final cx = config.googleCseCx.trim();
          if (apiKey.isEmpty || cx.isEmpty) return null;
          final uri = Uri.https(
            'www.googleapis.com',
            '/customsearch/v1',
            <String, String>{
              'key': apiKey,
              'cx': cx,
              'q': query,
              'num': '${count.clamp(1, 10)}',
            },
          );
          return await _fetchApiEngine(
            engine,
            method: 'GET',
            uri: uri,
            headers: const <String, String>{'Accept': 'application/json'},
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.serper:
          final apiKey = config.apiKeyFor(engine);
          if (apiKey.isEmpty) return null;
          return await _fetchApiEngine(
            engine,
            method: 'POST',
            uri: Uri.https('google.serper.dev', '/search'),
            headers: <String, String>{
              'X-API-KEY': apiKey,
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            bodyBytes: utf8.encode(
              jsonEncode(<String, Object>{'q': query, 'num': count}),
            ),
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.tavily:
          final apiKey = config.apiKeyFor(engine);
          if (apiKey.isEmpty) return null;
          return await _fetchApiEngine(
            engine,
            method: 'POST',
            uri: Uri.https('api.tavily.com', '/search'),
            headers: const <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            bodyBytes: utf8.encode(
              jsonEncode(<String, Object>{
                'api_key': apiKey,
                'query': query,
                'max_results': count,
                'search_depth': 'basic',
              }),
            ),
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.brave:
          final apiKey = config.apiKeyFor(engine);
          if (apiKey.isEmpty) return null;
          final uri = Uri.https(
            'api.search.brave.com',
            '/res/v1/web/search',
            <String, String>{'q': query, 'count': '$count'},
          );
          return await _fetchApiEngine(
            engine,
            method: 'GET',
            uri: uri,
            headers: <String, String>{
              'X-Subscription-Token': apiKey,
              'Accept': 'application/json',
              'Accept-Encoding': 'gzip',
            },
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.exa:
          final apiKey = config.apiKeyFor(engine);
          if (apiKey.isEmpty) return null;
          return await _fetchApiEngine(
            engine,
            method: 'POST',
            uri: Uri.https('api.exa.ai', '/search'),
            headers: <String, String>{
              'x-api-key': apiKey,
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            bodyBytes: utf8.encode(
              jsonEncode(<String, Object>{
                'query': query,
                'numResults': count,
                'contents': const <String, Object>{'highlights': true},
              }),
            ),
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.bocha:
          final apiKey = config.apiKeyFor(engine);
          if (apiKey.isEmpty) return null;
          return await _fetchApiEngine(
            engine,
            method: 'POST',
            uri: Uri.https('api.bochaai.com', '/v1/web-search'),
            headers: <String, String>{
              'Authorization': 'Bearer $apiKey',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            bodyBytes: utf8.encode(
              jsonEncode(<String, Object>{
                'query': query,
                'count': count,
                'summary': true,
              }),
            ),
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.keenable:
          final apiKey = config.apiKeyFor(engine);
          if (apiKey.isEmpty) return null;
          return await _fetchApiEngine(
            engine,
            method: 'POST',
            uri: Uri.https('api.keenable.ai', '/v1/search'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            bodyBytes: utf8.encode(
              jsonEncode(<String, Object>{
                'query': query,
                'max_results': count,
              }),
            ),
            cancellationToken: cancellationToken,
          );
        case WebSearchEngineType.searxng:
          final baseRaw = config.searxngBaseUrl.trim();
          if (!WebSearchConfig.isValidSearxngBaseUrl(baseRaw)) return null;
          final baseUri = Uri.parse(baseRaw);
          final normalizedPath = baseUri.path.endsWith('/search')
              ? baseUri.path
              : '${baseUri.path.replaceAll(RegExp(r'/+$'), '')}/search';
          final uri = baseUri.replace(
            path: normalizedPath,
            queryParameters: <String, String>{
              ...baseUri.queryParameters,
              'q': query,
              'format': 'json',
            },
          );
          return await _fetchApiEngine(
            engine,
            method: 'GET',
            uri: uri,
            headers: const <String, String>{
              'Accept': 'application/json',
              'User-Agent': desktopChromeUserAgent,
            },
            cancellationToken: cancellationToken,
          );
      }
    } on AIError catch (error) {
      if (error.type == AIErrorType.cancelled) rethrow;
      return null;
    } catch (_) {
      // 任一搜索引擎超时、报错或被拦截时直接返回空，绝不阻塞其余引擎。
      return null;
    }
  }

  Future<RawSearchEnginePayload?> _fetchDirectHtmlEngine(
    WebSearchEngineType engine,
    Uri uri, {
    CancellationToken? cancellationToken,
  }) async {
    final fetched = await _sendBoundedRequestWithSafeRedirects(
      'GET',
      uri,
      headers: defaultHeaders,
      timeout: searchTimeout,
      maxBytes: defaultMaxSearchHtmlBytes,
      allowedHost: uri.host,
      cancellationToken: cancellationToken,
    );
    if (fetched.statusCode != 200) return null;
    return RawSearchEnginePayload(
      engineId: engine.id,
      weight: engine.weight,
      preferDirectUrl: engine.preferDirectUrl,
      bytes: fetched.bytes,
      contentType: fetched.contentType,
    );
  }

  Future<RawSearchEnginePayload?> _fetchApiEngine(
    WebSearchEngineType engine, {
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    List<int>? bodyBytes,
    CancellationToken? cancellationToken,
  }) async {
    final isSearxng = engine == WebSearchEngineType.searxng;
    final fetched = await _sendBoundedRequestWithSafeRedirects(
      method,
      uri,
      headers: headers,
      bodyBytes: bodyBytes,
      timeout: apiSearchTimeout,
      maxBytes: defaultMaxSearchHtmlBytes,
      allowedOrigin: isSearxng ? uri : null,
      allowedHost: isSearxng ? null : uri.host,
      cancellationToken: cancellationToken,
    );
    if (fetched.statusCode < 200 || fetched.statusCode >= 300) return null;
    return RawSearchEnginePayload(
      engineId: engine.id,
      weight: engine.weight,
      preferDirectUrl: engine.preferDirectUrl,
      bytes: fetched.bytes,
      contentType: fetched.contentType,
    );
  }

  static const Set<String> _sensitiveRedirectHeaders = <String>{
    'authorization',
    'x-api-key',
    'x-subscription-token',
    'x-goog-api-key',
    'cookie',
  };

  Future<
    ({
      int statusCode,
      Uint8List bytes,
      String? contentType,
      String? locationHeader,
      String? setCookieHeader,
    })
  >
  _sendBoundedRequestWithSafeRedirects(
    String method,
    Uri initialUri, {
    Map<String, String> headers = defaultHeaders,
    List<int>? bodyBytes,
    required Duration timeout,
    required int maxBytes,
    Uri? allowedOrigin,
    String? allowedHost,
    CancellationToken? cancellationToken,
  }) async {
    var currentUri = initialUri;
    var currentMethod = method;
    var currentBody = bodyBytes;
    var currentHeaders = Map<String, String>.from(headers);
    final deadline = DateTime.now().add(timeout);

    for (var hop = 0; hop <= maxRedirects; hop++) {
      cancellationToken?.throwIfCancelled();
      // 仅在首跳放行内置搜索引擎初始主机（自建 SearXNG 仅允许同源重定向），跨源/跨主机重定向全部执行完整 SSRF 校验。
      final allowed = await SsrfGuard.isUriAllowed(
        currentUri,
        allowedOrigin: allowedOrigin,
        allowedHost: hop == 0 ? allowedHost : null,
      );
      if (!allowed) {
        throw LocalWebSearchException(
          'Refusing to fetch private or local network address: ${currentUri.host}.',
        );
      }
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        throw const LocalWebSearchException('网页读取超时，请尝试其他搜索结果链接。');
      }

      final resp = await _sendBoundedRequest(
        currentMethod,
        currentUri,
        headers: currentHeaders,
        bodyBytes: currentBody,
        timeout: remaining,
        maxBytes: maxBytes,
        followRedirects: false,
        cancellationToken: cancellationToken,
      );
      final status = resp.statusCode;
      if (status == 301 ||
          status == 302 ||
          status == 303 ||
          status == 307 ||
          status == 308) {
        final location = resp.locationHeader?.trim() ?? '';
        if (location.isEmpty || hop == maxRedirects) {
          return resp;
        }
        final Uri nextUri;
        try {
          nextUri = currentUri.resolve(location);
        } on FormatException {
          throw const LocalWebSearchException('目标网页返回了无效的重定向地址。');
        }
        if (nextUri.scheme != 'http' && nextUri.scheme != 'https') {
          throw LocalWebSearchException(
            'Refusing unsafe redirect scheme: ${nextUri.scheme}.',
          );
        }
        // 跨源重定向时剥离敏感认证请求头；若携带 POST 请求体且为 307/308，拒绝转发以防 Body 内密钥外泄（如 Tavily）。
        final sameOrigin = SsrfGuard.isSameOrigin(nextUri, currentUri);
        if (!sameOrigin) {
          if ((status == 307 || status == 308) && currentBody != null) {
            throw const LocalWebSearchException(
              'Refusing cross-origin 307/308 redirect with request body.',
            );
          }
          currentHeaders.removeWhere(
            (key, _) => _sensitiveRedirectHeaders.contains(key.toLowerCase()),
          );
        }
        if (status == 303 ||
            ((status == 301 || status == 302) &&
                currentMethod.toUpperCase() == 'POST')) {
          currentMethod = 'GET';
          currentBody = null;
        }
        currentUri = nextUri;
        continue;
      }
      return resp;
    }

    throw const LocalWebSearchException('网页重定向次数过多，无法读取。');
  }

  /// 读取单个网页正文（自动跟随重定向与会话 Cookie、12s 超时、2MB 上限、非网页拦截、多级清洗与移动端回退）。
  Future<({String finalUrl, String title, String content, bool truncated})>
  fetch({
    required String url,
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    final trimmedUrl = url.trim();
    final validationError = validateFetchUrl(trimmedUrl);
    if (validationError != null) {
      throw LocalWebSearchException(validationError);
    }

    final initialUri = Uri.parse(trimmedUrl);
    if (!await SsrfGuard.isUriAllowed(initialUri)) {
      throw LocalWebSearchException(
        'Refusing to fetch private or local network address: ${initialUri.host}.',
      );
    }

    try {
      return await _fetchAndExtractOnce(
        initialUri,
        headers: defaultHeaders,
        timeout: fetchTimeout,
        cancellationToken: cancellationToken,
      );
    } on _RetryableFetchFailure catch (primaryFailure) {
      cancellationToken?.throwIfCancelled();
      /*
       * 仅对疑似反爬/桌面 SPA 空壳/403/406/418/429/503 尝试一次移动端 UA 回退，
       * 绝不重试 SSRF、超体积或非网页二进制文件拦截。
       */
      final retryTimeout = fetchTimeout < defaultMobileRetryTimeout
          ? fetchTimeout
          : defaultMobileRetryTimeout;
      try {
        return await _fetchAndExtractOnce(
          initialUri,
          headers: mobileFallbackHeaders,
          timeout: retryTimeout,
          cancellationToken: cancellationToken,
        );
      } on _RetryableFetchFailure {
        throw LocalWebSearchException(primaryFailure.userMessage);
      } on LocalWebSearchException {
        throw LocalWebSearchException(primaryFailure.userMessage);
      }
    }
  }

  Future<({String finalUrl, String title, String content, bool truncated})>
  _fetchAndExtractOnce(
    Uri initialUri, {
    required Map<String, String> headers,
    required Duration timeout,
    CancellationToken? cancellationToken,
  }) async {
    final deadline = DateTime.now().add(timeout);
    final cookieJar = _RedirectCookieJar();
    final fetched = await _fetchPageWithRedirects(
      initialUri,
      baseHeaders: headers,
      deadline: deadline,
      cookieJar: cookieJar,
      cancellationToken: cancellationToken,
    );
    final contentType = fetched.contentType;
    if (!_isSupportedWebContentType(contentType)) {
      throw LocalWebSearchException(
        '不支持的非网页文件${contentType != null && contentType.isNotEmpty ? '（$contentType）' : ''}。',
      );
    }

    var targetBytes = fetched.bytes;
    var targetContentType = contentType;
    var finalUrl = fetched.finalUrl;

    // 仅对已知跳转中转页（如百度 link?url）或正文提取判定不可读的空壳页，才探测客户端 JS/Meta 跳转（最多 2 次），
    // 防止普通文章页面内的代码示例或评论文本误触发跳转劫持。
    Future<ExtractedWebPage> runExtract(
      Uint8List bytes,
      String? ct,
    ) {
      final isPlain = _isPlainTextContentType(ct);
      if (useIsolate) {
        return _runExtractInIsolate(
          bytes: bytes,
          contentType: ct,
          isPlainText: isPlain,
          maxChars: maxFetchChars,
        );
      }
      return Future<ExtractedWebPage>.value(
        decodeAndExtractWebPageInIsolate(
          bytes: bytes,
          contentType: ct,
          isPlainText: isPlain,
          maxChars: maxFetchChars,
        ),
      );
    }

    ExtractedWebPage? extracted;
    for (var hop = 0; hop < defaultMaxClientRedirects; hop++) {
      if (_isPlainTextContentType(targetContentType) ||
          targetBytes.length > maxClientRedirectProbeBytes) {
        break;
      }
      if (deadline.difference(DateTime.now()) <= Duration.zero) {
        break;
      }
      final parsedCurrent = Uri.tryParse(finalUrl);
      final isKnownRedirector =
          parsedCurrent != null &&
          ((parsedCurrent.host.toLowerCase().endsWith('baidu.com') &&
                  parsedCurrent.path.toLowerCase().startsWith('/link')) ||
              parsedCurrent.host.toLowerCase().endsWith('sogou.com') &&
                  parsedCurrent.path.toLowerCase().startsWith('/link'));
      if (!isKnownRedirector) {
        extracted = await runExtract(targetBytes, targetContentType);
        if (!extracted.unreadable) {
          break;
        }
      }
      final headText = LocalWebParser.decodeHtmlBytes(
        targetBytes,
        contentTypeHeader: targetContentType,
      );
      final clientRedirect = LocalWebParser.extractClientRedirectUrl(
        headText,
        finalUrl,
      );
      if (clientRedirect == null ||
          clientRedirect == finalUrl ||
          validateFetchUrl(clientRedirect) != null) {
        break;
      }
      try {
        final followed = await _fetchPageWithRedirects(
          Uri.parse(clientRedirect),
          baseHeaders: headers,
          deadline: deadline,
          cookieJar: cookieJar,
          initialReferer: _originReferer(Uri.tryParse(finalUrl)),
          cancellationToken: cancellationToken,
        );
        if (!_isSupportedWebContentType(followed.contentType)) {
          break;
        }
        targetBytes = followed.bytes;
        targetContentType = followed.contentType;
        finalUrl = followed.finalUrl;
        extracted = null;
      } on AIError catch (error) {
        if (error.type == AIErrorType.cancelled) rethrow;
        break;
      } catch (_) {
        // 客户端跳转失败时保留前一次结果进入清洗判断。
        break;
      }
    }

    extracted ??= await runExtract(targetBytes, targetContentType);

    if (extracted.unreadable) {
      throw _RetryableFetchFailure(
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
    return SsrfGuard.isPrivateOrLocalHostLiteral(rawHost);
  }

  Future<({Uint8List bytes, String? contentType, String finalUrl})>
  _fetchPageWithRedirects(
    Uri initialUri, {
    required Map<String, String> baseHeaders,
    required DateTime deadline,
    required _RedirectCookieJar cookieJar,
    String? initialReferer,
    CancellationToken? cancellationToken,
  }) async {
    var currentUri = initialUri;
    var currentReferer = initialReferer;

    for (var hop = 0; hop <= maxRedirects; hop++) {
      cancellationToken?.throwIfCancelled();
      if (!await SsrfGuard.isUriAllowed(currentUri)) {
        throw LocalWebSearchException(
          'Refusing to fetch private or local network address: ${currentUri.host}.',
        );
      }
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        throw const LocalWebSearchException('网页读取超时，请尝试其他搜索结果链接。');
      }

      final hopHeaders = Map<String, String>.from(baseHeaders);
      if (currentReferer != null && currentReferer.isNotEmpty) {
        hopHeaders['Referer'] = currentReferer;
        if (hopHeaders.containsKey('Sec-Fetch-Site')) {
          hopHeaders['Sec-Fetch-Site'] = _secFetchSiteFor(
            Uri.tryParse(currentReferer),
            currentUri,
          );
        }
      }
      final cookieHeader = cookieJar.headerFor(currentUri);
      if (cookieHeader != null) {
        hopHeaders['Cookie'] = cookieHeader;
      }

      final response = await _sendBoundedGet(
        currentUri,
        headers: hopHeaders,
        timeout: remaining,
        maxBytes: maxFetchBytes,
        followRedirects: false,
        enforceWebContentType: true,
        cancellationToken: cancellationToken,
      );

      cookieJar.storeFromHeader(currentUri, response.setCookieHeader);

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
        final Uri nextUri;
        try {
          nextUri = currentUri.resolve(location);
        } on FormatException {
          throw const LocalWebSearchException('目标网页返回了无效的重定向地址。');
        }
        final err = validateFetchUrl(nextUri.toString());
        if (err != null) {
          throw LocalWebSearchException(err);
        }
        currentReferer = _originReferer(currentUri);
        currentUri = nextUri;
        continue;
      }

      if (status < 200 || status >= 300) {
        if (status == 403 ||
            status == 406 ||
            status == 418 ||
            status == 429 ||
            status == 503) {
          throw _RetryableFetchFailure(
            '${LocalWebParser.unreadablePageMessage}（HTTP $status）',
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

  static String? _originReferer(Uri? uri) {
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    return '${uri.scheme}://${uri.host}/';
  }

  static String _secFetchSiteFor(Uri? refererUri, Uri targetUri) {
    if (refererUri == null || refererUri.host.isEmpty) return 'none';
    final refHost = refererUri.host.toLowerCase();
    final targetHost = targetUri.host.toLowerCase();
    if (refererUri.scheme == targetUri.scheme &&
        refHost == targetHost &&
        refererUri.port == targetUri.port) {
      return 'same-origin';
    }
    final refParts = refHost.split('.');
    final targetParts = targetHost.split('.');
    if (refParts.length >= 2 &&
        targetParts.length >= 2 &&
        refParts[refParts.length - 1] == targetParts[targetParts.length - 1] &&
        refParts[refParts.length - 2] == targetParts[targetParts.length - 2]) {
      return 'same-site';
    }
    return 'cross-site';
  }

  Future<
    ({
      int statusCode,
      Uint8List bytes,
      String? contentType,
      String? locationHeader,
      String? setCookieHeader,
    })
  >
  _sendBoundedGet(
    Uri uri, {
    Map<String, String> headers = defaultHeaders,
    required Duration timeout,
    required int maxBytes,
    required bool followRedirects,
    bool enforceWebContentType = false,
    CancellationToken? cancellationToken,
  }) {
    return _sendBoundedRequest(
      'GET',
      uri,
      headers: headers,
      timeout: timeout,
      maxBytes: maxBytes,
      followRedirects: followRedirects,
      enforceWebContentType: enforceWebContentType,
      cancellationToken: cancellationToken,
    );
  }

  Future<
    ({
      int statusCode,
      Uint8List bytes,
      String? contentType,
      String? locationHeader,
      String? setCookieHeader,
    })
  >
  _sendBoundedRequest(
    String method,
    Uri uri, {
    Map<String, String> headers = defaultHeaders,
    List<int>? bodyBytes,
    required Duration timeout,
    required int maxBytes,
    required bool followRedirects,
    bool enforceWebContentType = false,
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    final deadline = DateTime.now().add(timeout);
    final abortCompleter = Completer<void>();
    void abortRequest() {
      if (!abortCompleter.isCompleted) {
        abortCompleter.complete();
      }
    }

    final removeCancel = cancellationToken?.addListener(abortRequest);
    final request = http.AbortableRequest(
      method,
      uri,
      abortTrigger: abortCompleter.future,
    )
      ..followRedirects = followRedirects
      ..maxRedirects = maxRedirects;
    request.headers.addAll(headers);
    if (bodyBytes != null) {
      request.bodyBytes = bodyBytes;
    }

    final http.StreamedResponse streamed;
    try {
      final sendFuture = _client.send(request);
      streamed = await raceWithCancellation(
        sendFuture.timeout(
          timeout,
          onTimeout: () {
            abortRequest();
            unawaited(
              sendFuture
                  .then((lateResp) => _drainOrCancelQuietly(lateResp.stream))
                  .catchError((Object _) {}),
            );
            throw TimeoutException('HTTP headers timed out');
          },
        ),
        cancellationToken,
      );
    } on TimeoutException {
      removeCancel?.call();
      throw const LocalWebSearchException('网页读取超时，请尝试其他搜索结果链接。');
    } catch (error) {
      removeCancel?.call();
      if (cancellationToken?.isCancelled ?? false) {
        rethrow;
      }
      throw LocalWebSearchException('网络请求失败：$error');
    }

    try {
      final status = streamed.statusCode;
      final contentType = streamed.headers['content-type'];
      final location = streamed.headers['location'];
      final setCookie = streamed.headers['set-cookie'];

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
          setCookieHeader: setCookie,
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
      final remainingForBody = deadline.difference(DateTime.now());
      if (remainingForBody <= Duration.zero) {
        await _drainOrCancelQuietly(streamed.stream);
        throw const LocalWebSearchException('网页读取超时，请尝试其他搜索结果链接。');
      }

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

      final Uint8List bytes;
      try {
        bytes = await raceWithCancellation(
          completer.future.timeout(
            remainingForBody,
            onTimeout: () {
              abortRequest();
              unawaited(sub.cancel());
              throw const LocalWebSearchException('网页读取超时，请尝试其他搜索结果链接。');
            },
          ),
          cancellationToken,
        );
      } finally {
        unawaited(sub.cancel().catchError((Object _) {}));
      }

      return (
        statusCode: status,
        bytes: bytes,
        contentType: contentType,
        locationHeader: location,
        setCookieHeader: setCookie,
      );
    } finally {
      removeCancel?.call();
    }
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
        mime == 'text/xml' ||
        mime == 'application/rss+xml' ||
        mime == 'application/atom+xml' ||
        mime == 'application/json';
  }

  static bool _isPlainTextContentType(String? rawContentType) {
    if (rawContentType == null || rawContentType.trim().isEmpty) {
      return false;
    }
    final mime = rawContentType.split(';').first.trim().toLowerCase();
    return mime == 'text/plain' ||
        mime == 'text/markdown' ||
        mime == 'application/json';
  }

  static Future<({List<LocalSearchHit> hits, String formattedText})>
  _runMultiEngineSearchInIsolate({
    required List<RawSearchEnginePayload> payloads,
    required int maxResults,
  }) {
    return Isolate.run(
      () => parseAndFuseMultiEngineSearchInIsolate(
        payloads: payloads,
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

class _RetryableFetchFailure implements Exception {
  const _RetryableFetchFailure(this.userMessage);

  final String userMessage;
}

// 仅在单次 fetch 重定向链内存活的轻量域名隔离 Cookie 容器，不跨请求持久化、不跨域名泄漏。
class _RedirectCookieJar {
  final List<_ScopedCookie> _cookies = <_ScopedCookie>[];

  static final RegExp _setCookieSplitPattern = RegExp(
    r',(?=\s*[!#$%&*+\-.^_`|~0-9A-Za-z]+=)',
  );

  void storeFromHeader(Uri sourceUri, String? rawSetCookie) {
    if (rawSetCookie == null || rawSetCookie.trim().isEmpty) return;
    final sourceHost = sourceUri.host.toLowerCase();
    if (sourceHost.isEmpty) return;

    for (final rawEntry in rawSetCookie.split(_setCookieSplitPattern)) {
      final parts = rawEntry.split(';');
      if (parts.isEmpty) continue;
      final pair = parts.first.trim();
      final eqIndex = pair.indexOf('=');
      if (eqIndex <= 0) continue;
      final name = pair.substring(0, eqIndex).trim();
      final value = pair.substring(eqIndex + 1).trim();
      if (name.isEmpty) continue;

      var domain = sourceHost;
      var hostOnly = true;
      var secure = false;
      var cookiePath = '/';
      for (var i = 1; i < parts.length; i++) {
        final attr = parts[i].trim();
        if (attr.isEmpty) continue;
        final attrEq = attr.indexOf('=');
        if (attrEq <= 0) {
          if (attr.toLowerCase() == 'secure') {
            secure = true;
          }
          continue;
        }
        final attrKey = attr.substring(0, attrEq).trim().toLowerCase();
        final attrVal = attr.substring(attrEq + 1).trim();
        if (attrKey == 'domain') {
          final normalized = attrVal.toLowerCase().startsWith('.')
              ? attrVal.toLowerCase().substring(1)
              : attrVal.toLowerCase();
          // 拒绝公共多级后缀（如 .co.uk / .com.cn）及单级 TLD，防止跨站 Cookie 泄露。
          if (normalized.isNotEmpty &&
              normalized.contains('.') &&
              !_commonMultiLabelPublicSuffixes.contains(normalized) &&
              (sourceHost == normalized || sourceHost.endsWith('.$normalized'))) {
            domain = normalized;
            hostOnly = false;
          }
        } else if (attrKey == 'path' && attrVal.startsWith('/')) {
          cookiePath = attrVal;
        }
      }

      _cookies.removeWhere(
        (c) =>
            c.name == name &&
            c.domain == domain &&
            c.hostOnly == hostOnly &&
            c.path == cookiePath,
      );
      _cookies.add(
        _ScopedCookie(
          name: name,
          value: value,
          domain: domain,
          hostOnly: hostOnly,
          secure: secure,
          path: cookiePath,
        ),
      );
      if (_cookies.length > 32) {
        _cookies.removeAt(0);
      }
    }
  }

  static const Set<String> _commonMultiLabelPublicSuffixes = <String>{
    'co.uk',
    'org.uk',
    'gov.uk',
    'ac.uk',
    'com.cn',
    'net.cn',
    'org.cn',
    'gov.cn',
    'edu.cn',
    'com.hk',
    'com.tw',
    'co.jp',
    'ne.jp',
    'or.jp',
    'com.au',
    'com.sg',
    'co.kr',
    'com.br',
  };

  String? headerFor(Uri uri) {
    if (_cookies.isEmpty) return null;
    final host = uri.host.toLowerCase();
    final isHttps = uri.scheme.toLowerCase() == 'https';
    final reqPath = uri.path.isEmpty ? '/' : uri.path;
    final matched = <String>[];
    for (final cookie in _cookies) {
      if (cookie.secure && !isHttps) continue;
      final matchesHost = cookie.hostOnly
          ? host == cookie.domain
          : (host == cookie.domain || host.endsWith('.${cookie.domain}'));
      if (!matchesHost) continue;
      final matchesPath =
          reqPath == cookie.path ||
          (cookie.path.endsWith('/')
              ? reqPath.startsWith(cookie.path)
              : reqPath.startsWith('${cookie.path}/'));
      if (matchesPath) {
        matched.add('${cookie.name}=${cookie.value}');
      }
    }
    return matched.isEmpty ? null : matched.join('; ');
  }
}

class _ScopedCookie {
  const _ScopedCookie({
    required this.name,
    required this.value,
    required this.domain,
    required this.hostOnly,
    required this.secure,
    required this.path,
  });

  final String name;
  final String value;
  final String domain;
  final bool hostOnly;
  final bool secure;
  final String path;
}
