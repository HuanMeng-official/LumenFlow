import 'dart:convert';
import 'dart:typed_data';

import 'package:charset/charset.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

/// 单条搜索结果（由 Bing 或百度解析得到）。
class LocalSearchHit {
  const LocalSearchHit({
    required this.title,
    required this.url,
    required this.snippet,
    required this.engine,
    required this.rank,
    this.hintUrl,
    this.sourceLabel,
  });

  final String title;
  final String url;
  final String snippet;
  final String engine;
  final int rank;

  /// 仅用于去重/降权判断的目标地址提示（如百度 .c-container[mu]），不改写对外展示链接。
  final String? hintUrl;

  /// 搜索结果卡片展示的来源站点名（如百度结果底部站点标识），用于识别需要登录的平台。
  final String? sourceLabel;
}

/// 网页正文清洗结果。
class ExtractedWebPage {
  const ExtractedWebPage({
    required this.title,
    required this.content,
    required this.truncated,
    required this.unreadable,
    this.failureReason,
  });

  final String title;
  final String content;
  final bool truncated;
  final bool unreadable;
  final String? failureReason;
}

/// 纯 Dart、无状态、可直接在后台 Isolate.run 执行的网页解析与清洗器。
class LocalWebParser {
  const LocalWebParser._();

  static const double bingWeight = 1.2;
  static const double baiduWeight = 0.8;

  /// 对知乎、小红书、微信公众号、抖音、快手、微博等强登录墙/强反爬平台的 RRF 降权系数。
  /// 不直接剔除，保证开放站点稳定排在前列，同时在全网仅该平台有结果时仍保留摘要兜底。
  static const double loginWalledWeightMultiplier = 0.25;

  /// 对百度百科等偶发触发前端 JS 质询（如 __PARIS_CHALLENGE_START__）站点的轻度降权系数，
  /// 让维基百科、官方文档等更稳定可读的开放来源优先排在前面。
  static const double softDemotedWeightMultiplier = 0.6;
  static const int rrfK = 60;

  static const Set<String> loginWalledDomains = <String>{
    'zhihu.com',
    'xiaohongshu.com',
    'xhslink.com',
    'mp.weixin.qq.com',
    'douyin.com',
    'iesdouyin.com',
    'kuaishou.com',
    'chenzhongtech.com',
    'weibo.com',
    'weibo.cn',
  };

  static const Set<String> softDemotedDomains = <String>{
    'baike.baidu.com',
    'wapbaike.baidu.com',
  };

  static const Set<String> _loginWalledSourceLabels = <String>{
    '知乎',
    '知乎专栏',
    '小红书',
    '微信公众号',
    '微信公众平台',
    '抖音',
    '抖音短视频',
    '快手',
    '微博',
    '新浪微博',
  };

  static final RegExp _loginWalledTitleSuffixPattern = RegExp(
    r'[\s\-_|—–·]+(?:知乎|知乎专栏|小红书|微信公众号|微信公众平台|抖音|快手|微博|新浪微博)\s*$',
  );
  static const int defaultMaxResults = 8;
  static const int maxResultsLimit = 8;
  static const int defaultMaxContentChars = 5000;
  static const int minReadableChars = 60;
  static const int minMetaFallbackChars = 40;

  static const String unreadablePageMessage =
      '该页面无法直接读取，请尝试读取其他搜索结果链接。';

  static const Set<String> _hardNonContentTags = <String>{
    'script',
    'style',
    'noscript',
    'svg',
    'iframe',
    'canvas',
    'template',
    'link',
    'meta',
  };

  static const Set<String> _noiseTags = <String>{
    ..._hardNonContentTags,
    'nav',
    'header',
    'footer',
    'aside',
    'form',
    'button',
  };

  /*
   * 仅匹配高度确定的噪声区块词元，避免 has-sidebar、with-header、page-banner
   * 等常见外层布局类名误删整页正文。
   */
  static const Set<String> _noiseClassTokens = <String>{
    'ad',
    'ads',
    'advert',
    'advertisement',
    'adbox',
    'sponsor',
    'sponsored',
    'sidebar',
    'comment',
    'comments',
    'commentlist',
    'navbar',
    'breadcrumb',
    'breadcrumbs',
    'popup',
    'modal',
    'cookie',
    'cookies',
    'share',
    'social',
    'recommend',
    'recommended',
    'related',
    'toolbar',
    'pagination',
    'pager',
    'guanggao',
    'tuiguang',
  };

  // 若类名/ID 包含这些外层布局或正文语义修饰词，则绝不将其当作噪声节点删除。
  static const Set<String> _layoutWrapperTokens = <String>{
    'has',
    'with',
    'no',
    'without',
    'page',
    'layout',
    'wrapper',
    'wrap',
    'container',
    'root',
    'app',
    'main',
    'content',
    'article',
    'post',
    'entry',
    'detail',
    'body',
    'primary',
  };

  static const Set<String> _blockTags = <String>{
    'address',
    'article',
    'aside',
    'blockquote',
    'br',
    'dd',
    'div',
    'dl',
    'dt',
    'fieldset',
    'figcaption',
    'figure',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'hr',
    'li',
    'main',
    'ol',
    'p',
    'pre',
    'section',
    'table',
    'tbody',
    'td',
    'tfoot',
    'th',
    'thead',
    'tr',
    'ul',
  };

  static final List<String> _antiBotMarkers = <String>[
    '请开启 javascript',
    '请启用 javascript',
    '请开启javascript',
    '请启用javascript',
    'enable javascript',
    'javascript is required',
    'javascript must be enabled',
    '安全验证',
    '访问验证',
    '人机验证',
    '验证您是真人',
    '百度安全验证',
    'wappass.baidu.com',
    '__paris_challenge_start__',
    'checking your browser',
    'just a moment',
    'attention required! | cloudflare',
    'verify you are human',
    'please complete the security check',
    'access denied',
  ];

  static final RegExp _charsetHeaderPattern = RegExp(
    r'charset\s*=\s*"?([a-zA-Z0-9._-]+)"?',
    caseSensitive: false,
  );

  static final RegExp _metaCharsetPattern = RegExp(
    r'''<meta[^>]+charset\s*=\s*["']?\s*([a-zA-Z0-9._-]+)''',
    caseSensitive: false,
  );

  static final RegExp _metaHttpEquivCharsetPattern = RegExp(
    r'''<meta[^>]+content\s*=\s*["'][^"']*charset\s*=\s*([a-zA-Z0-9._-]+)''',
    caseSensitive: false,
  );

  static final RegExp _titleCleanPattern = RegExp(
    r'[\s\p{P}\p{S}]+',
    unicode: true,
  );

  static final RegExp _horizontalWhitespacePattern = RegExp(r'[ \t\u00A0\f\v]+');
  static final RegExp _excessiveNewlinePattern = RegExp(r'\n{3,}');

  /// 优先按响应头 Content-Type 声明的编码解码，其次探测 HTML <meta charset>，
  /// 最终默认使用 UTF-8 容错解码，避免非法字节导致崩溃。
  static String decodeHtmlBytes(
    Uint8List bytes, {
    String? contentTypeHeader,
  }) {
    if (bytes.isEmpty) return '';

    String? charsetName = _extractCharsetFromHeader(contentTypeHeader);
    if (charsetName == null) {
      final probeLen = bytes.length < 8192 ? bytes.length : 8192;
      final headAscii = latin1.decode(
        Uint8List.sublistView(bytes, 0, probeLen),
        allowInvalid: true,
      );
      charsetName =
          _metaCharsetPattern.firstMatch(headAscii)?.group(1) ??
          _metaHttpEquivCharsetPattern.firstMatch(headAscii)?.group(1);
    }

    if (charsetName != null) {
      final normalized = charsetName.trim().toLowerCase();
      if (normalized == 'utf-8' || normalized == 'utf8') {
        return utf8.decode(bytes, allowMalformed: true);
      }
      final encoding = _lookupCharset(normalized);
      if (encoding != null) {
        try {
          return encoding.decode(bytes);
        } catch (_) {
          // 回退至 UTF-8 容错模式。
        }
      }
    }

    final utf8Text = utf8.decode(bytes, allowMalformed: true);
    if (_hasHighReplacementRatio(utf8Text)) {
      try {
        final gbkText = gbk.decode(bytes);
        if (!_hasHighReplacementRatio(gbkText)) {
          return gbkText;
        }
      } catch (_) {
        // 保持 UTF-8 容错解码结果。
      }
    }
    return utf8Text;
  }

  static bool _hasHighReplacementRatio(String text) {
    if (text.isEmpty) return false;
    var malformed = 0;
    final sampleLen = text.length < 4096 ? text.length : 4096;
    for (var i = 0; i < sampleLen; i++) {
      if (text.codeUnitAt(i) == 0xFFFD) {
        malformed++;
        if (malformed >= 6) return true;
      }
    }
    return false;
  }

  static String? _extractCharsetFromHeader(String? contentTypeHeader) {
    if (contentTypeHeader == null || contentTypeHeader.isEmpty) return null;
    return _charsetHeaderPattern.firstMatch(contentTypeHeader)?.group(1);
  }

  static Encoding? _lookupCharset(String normalized) {
    if (normalized == 'gb2312' ||
        normalized == 'gbk' ||
        normalized == 'gb18030' ||
        normalized == 'x-gbk') {
      return gbk;
    }
    if (normalized == 'latin1' ||
        normalized == 'iso-8859-1' ||
        normalized == 'iso8859-1') {
      return latin1;
    }
    return Charset.getByName(normalized);
  }

  /// 检测搜索结果页或正文页是否命中反爬/安全验证。
  static bool looksLikeChallengePage(String htmlOrText) {
    final lower = htmlOrText.toLowerCase();
    for (final marker in _antiBotMarkers) {
      if (lower.contains(marker)) {
        return true;
      }
    }
    return false;
  }

  /// 解码 Bing 的 /ck/a 跳转追踪链接，还原真实目标 URL。
  ///
  /// 规则：提取 query 参数 u，去掉开头 a1 两个字符，补齐 Base64 填充后
  /// 进行 URL-Safe Base64 解码。无法解码时原样返回。
  static String decodeBingUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return trimmed;

    final isBingRedirect =
        uri.path.contains('/ck/a') &&
        (uri.host.isEmpty || uri.host.toLowerCase().contains('bing.com'));
    if (!isBingRedirect) {
      return trimmed;
    }

    final uParam = uri.queryParameters['u'];
    if (uParam == null || uParam.isEmpty) {
      return trimmed;
    }

    final payload = uParam.startsWith('a1') ? uParam.substring(2) : uParam;
    if (payload.isEmpty) return trimmed;

    try {
      final padded = base64Url.normalize(payload.trim());
      final decodedBytes = base64Url.decode(padded);
      final decodedUrl = utf8.decode(decodedBytes, allowMalformed: false).trim();
      final decodedUri = Uri.tryParse(decodedUrl);
      if (decodedUri != null &&
          (decodedUri.scheme == 'http' || decodedUri.scheme == 'https') &&
          decodedUri.host.isNotEmpty) {
        return decodedUrl;
      }
    } catch (_) {
      // Base64 解码失败时回退保留原链接。
    }
    return trimmed;
  }

  /// 解析 Bing 搜索结果 HTML（li.b_algo）。
  static List<LocalSearchHit> parseBingSearchHtml(String html) {
    if (html.trim().isEmpty) return const [];
    final document = html_parser.parse(html);
    final items = document.querySelectorAll('li.b_algo');
    if (items.isEmpty) {
      return const [];
    }

    final hits = <LocalSearchHit>[];
    var rank = 0;
    for (final item in items) {
      final anchor = item.querySelector('h2 a');
      if (anchor == null) continue;

      final title = _cleanInlineText(anchor.text);
      final rawHref = (anchor.attributes['href'] ?? '').trim();
      if (title.isEmpty || rawHref.isEmpty) continue;

      final resolvedHref = _resolveHref(rawHref, 'https://cn.bing.com');
      final decodedUrl = decodeBingUrl(resolvedHref);
      if (!_isHttpUrl(decodedUrl)) continue;

      final snippetElement =
          item.querySelector('.b_caption p') ?? item.querySelector('p');
      final snippet = _cleanInlineText(snippetElement?.text ?? '');

      rank++;
      hits.add(
        LocalSearchHit(
          title: title,
          url: decodedUrl,
          snippet: snippet,
          engine: 'bing',
          rank: rank,
        ),
      );
    }
    return hits;
  }

  /// 解析百度搜索结果 HTML（.result / .c-container）。
  static List<LocalSearchHit> parseBaiduSearchHtml(String html) {
    if (html.trim().isEmpty) return const [];
    final document = html_parser.parse(html);
    final candidates = document.querySelectorAll('.result, .c-container');
    if (candidates.isEmpty) {
      return const [];
    }

    final visitedContainers = <dom.Element>{};
    final hits = <LocalSearchHit>[];
    var rank = 0;

    for (final container in candidates) {
      // 跳过被已处理外层容器包含的嵌套子容器，防止同一结果重复计数。
      if (_hasAncestorIn(container, visitedContainers)) continue;
      visitedContainers.add(container);

      if (_isBaiduAdNode(container)) continue;

      final anchor = container.querySelector('h3 a');
      if (anchor == null) continue;

      final title = _cleanInlineText(anchor.text);
      final rawHref = (anchor.attributes['href'] ?? '').trim();
      if (title.isEmpty || rawHref.isEmpty) continue;

      final resolvedHref = _resolveHref(rawHref, 'https://www.baidu.com');
      if (!_isHttpUrl(resolvedHref)) continue;

      final snippetElement =
          container.querySelector('span[class*="content-right"]') ??
          container.querySelector('[class*="content-right"]') ??
          container.querySelector('.c-abstract') ??
          container.querySelector('[class*="summary"]');
      var snippet = _cleanInlineText(snippetElement?.text ?? '');
      if (snippet.isEmpty) {
        for (final p in container.querySelectorAll('p')) {
          final text = _cleanInlineText(p.text);
          if (text.isNotEmpty && text != title) {
            snippet = text;
            break;
          }
        }
      }

      final muAttr = (container.attributes['mu'] ?? '').trim();
      final hintUrl = _isHttpUrl(muAttr) ? muAttr : null;
      final sourceElement =
          container.querySelector('.cosc-source-text') ??
          container.querySelector('.c-showurl') ??
          container.querySelector('[class*="source"]');
      final sourceLabel = _cleanInlineText(sourceElement?.text ?? '');

      rank++;
      hits.add(
        LocalSearchHit(
          title: title,
          url: resolvedHref,
          snippet: snippet,
          engine: 'baidu',
          rank: rank,
          hintUrl: hintUrl,
          sourceLabel: sourceLabel.isEmpty ? null : sourceLabel,
        ),
      );
    }
    return hits;
  }

  /// 解码 DuckDuckGo HTML 版跳转链接（//duckduckgo.com/l/?uddg=...）。
  static String decodeDuckDuckGoUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';
    final normalized = trimmed.startsWith('//') ? 'https:$trimmed' : trimmed;
    final uri = Uri.tryParse(normalized);
    if (uri == null) return normalized;
    if (uri.host.toLowerCase().contains('duckduckgo.com') &&
        uri.path.startsWith('/l')) {
      final uddg = uri.queryParameters['uddg'];
      if (uddg != null && uddg.isNotEmpty) {
        final decoded = uddg.trim();
        if (_isHttpUrl(decoded)) return decoded;
      }
    }
    return normalized;
  }

  /// 解析 DuckDuckGo HTML 搜索结果（https://html.duckduckgo.com/html/）。
  static List<LocalSearchHit> parseDuckDuckGoSearchHtml(String html) {
    if (html.trim().isEmpty) return const [];
    final document = html_parser.parse(html);
    final items = document.querySelectorAll('.result, .results_links');
    if (items.isEmpty) return const [];

    final hits = <LocalSearchHit>[];
    final seenUrls = <String>{};
    var rank = 0;
    for (final item in items) {
      final classes = item.classes;
      if (classes.contains('result--ad') || classes.contains('ad')) continue;
      final anchor =
          item.querySelector('a.result__a') ??
          item.querySelector('.result__title a') ??
          item.querySelector('h2 a');
      if (anchor == null) continue;

      final title = _cleanInlineText(anchor.text);
      final rawHref = (anchor.attributes['href'] ?? '').trim();
      if (title.isEmpty || rawHref.isEmpty) continue;

      final resolvedHref = _resolveHref(rawHref, 'https://html.duckduckgo.com');
      final decodedUrl = decodeDuckDuckGoUrl(resolvedHref);
      if (!_isHttpUrl(decodedUrl) || !seenUrls.add(decodedUrl)) continue;

      final snippetElement =
          item.querySelector('.result__snippet') ??
          item.querySelector('a.result__snippet');
      final snippet = _cleanInlineText(snippetElement?.text ?? '');

      rank++;
      hits.add(
        LocalSearchHit(
          title: title,
          url: decodedUrl,
          snippet: snippet,
          engine: 'duckduckgo',
          rank: rank,
        ),
      );
    }
    return hits;
  }

  /// 解码 Yahoo 搜索重定向链接（.../RU=https%3A%2F%2F.../RK=...）。
  static String decodeYahooUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';
    final match = RegExp(r'/RU=([^/]+)/RK=').firstMatch(trimmed);
    if (match != null) {
      final encoded = match.group(1) ?? '';
      if (encoded.isNotEmpty) {
        try {
          final decoded = Uri.decodeComponent(encoded).trim();
          if (_isHttpUrl(decoded)) return decoded;
        } catch (_) {
          // 解码失败回退原链接。
        }
      }
    }
    return trimmed;
  }

  /// 解析 Yahoo 网页搜索结果 HTML（div.algo）。
  static List<LocalSearchHit> parseYahooSearchHtml(String html) {
    if (html.trim().isEmpty) return const [];
    final document = html_parser.parse(html);
    final items = document.querySelectorAll('div.algo, div.dd.algo, li div.algo');
    if (items.isEmpty) return const [];

    final hits = <LocalSearchHit>[];
    final seenUrls = <String>{};
    var rank = 0;
    for (final item in items) {
      final anchor =
          item.querySelector('h3.title a') ??
          item.querySelector('h3 a') ??
          item.querySelector('a.ac-algo');
      if (anchor == null) continue;

      final title = _cleanInlineText(anchor.text);
      final rawHref = (anchor.attributes['href'] ?? '').trim();
      if (title.isEmpty || rawHref.isEmpty) continue;

      final resolvedHref = _resolveHref(rawHref, 'https://search.yahoo.com');
      final decodedUrl = decodeYahooUrl(resolvedHref);
      if (!_isHttpUrl(decodedUrl) || !seenUrls.add(decodedUrl)) continue;

      final snippetElement =
          item.querySelector('.compText p') ??
          item.querySelector('.compText') ??
          item.querySelector('p');
      final snippet = _cleanInlineText(snippetElement?.text ?? '');

      rank++;
      hits.add(
        LocalSearchHit(
          title: title,
          url: decodedUrl,
          snippet: snippet,
          engine: 'yahoo',
          rank: rank,
        ),
      );
    }
    return hits;
  }

  /// 解析搜狗搜索结果 HTML（.vrwrap / .rb）。
  static List<LocalSearchHit> parseSogouSearchHtml(String html) {
    if (html.trim().isEmpty) return const [];
    final document = html_parser.parse(html);
    final candidates = document.querySelectorAll('.vrwrap, .rb');
    if (candidates.isEmpty) return const [];

    final hits = <LocalSearchHit>[];
    final seenUrls = <String>{};
    var rank = 0;
    for (final container in candidates) {
      if (container.attributes.containsKey('data-ad') ||
          container.classes.contains('ad')) {
        continue;
      }
      final anchor =
          container.querySelector('h3.vr-title a') ??
          container.querySelector('h3.pt a') ??
          container.querySelector('h3 a');
      if (anchor == null) continue;

      final title = _cleanInlineText(anchor.text);
      final rawHref = (anchor.attributes['href'] ?? '').trim();
      if (title.isEmpty || rawHref.isEmpty) continue;

      final resolvedHref = _resolveHref(rawHref, 'https://www.sogou.com');
      if (!_isHttpUrl(resolvedHref) || !seenUrls.add(resolvedHref)) continue;

      final snippetElement =
          container.querySelector('.space-txt') ??
          container.querySelector('.star-wiki') ??
          container.querySelector('.ft') ??
          container.querySelector('p');
      final snippet = _cleanInlineText(snippetElement?.text ?? '');

      rank++;
      hits.add(
        LocalSearchHit(
          title: title,
          url: resolvedHref,
          snippet: snippet,
          engine: 'sogou',
          rank: rank,
        ),
      );
    }
    return hits;
  }

  /// 解析 Wikipedia Action Search API JSON。
  static List<LocalSearchHit> parseWikipediaSearchJson(
    String jsonBody, {
    String lang = 'zh',
  }) {
    final decoded = _tryDecodeJsonMap(jsonBody);
    final query = decoded?['query'];
    if (query is! Map) return const [];
    final items = query['search'];
    if (items is! List) return const [];

    final host = lang == 'en' ? 'en.wikipedia.org' : 'zh.wikipedia.org';
    final hits = <LocalSearchHit>[];
    var rank = 0;
    for (final item in items) {
      if (item is! Map) continue;
      final title = _cleanInlineText(item['title']?.toString() ?? '');
      if (title.isEmpty) continue;
      final slug = Uri.encodeComponent(title.replaceAll(' ', '_'));
      final url = 'https://$host/wiki/$slug';
      final rawSnippet = item['snippet']?.toString() ?? '';
      final snippet = _stripHtmlTags(rawSnippet);

      rank++;
      hits.add(
        LocalSearchHit(
          title: title,
          url: url,
          snippet: snippet,
          engine: 'wikipedia',
          rank: rank,
        ),
      );
    }
    return hits;
  }

  /// 解析 Google Custom Search JSON API 响应。
  static List<LocalSearchHit> parseGoogleCseJson(String jsonBody) {
    final decoded = _tryDecodeJsonMap(jsonBody);
    final items = decoded?['items'];
    if (items is! List) return const [];
    return _parseJsonHitList(
      items,
      engine: 'google_cse',
      titleKeys: const ['title'],
      urlKeys: const ['link', 'url'],
      snippetKeys: const ['snippet'],
    );
  }

  /// 解析 Serper (Google) API 响应。
  static List<LocalSearchHit> parseSerperJson(String jsonBody) {
    final decoded = _tryDecodeJsonMap(jsonBody);
    final items = decoded?['organic'];
    if (items is! List) return const [];
    return _parseJsonHitList(
      items,
      engine: 'serper',
      titleKeys: const ['title'],
      urlKeys: const ['link', 'url'],
      snippetKeys: const ['snippet'],
    );
  }

  /// 解析 Tavily Search API 响应。
  static List<LocalSearchHit> parseTavilyJson(String jsonBody) {
    final decoded = _tryDecodeJsonMap(jsonBody);
    final items = decoded?['results'];
    if (items is! List) return const [];
    return _parseJsonHitList(
      items,
      engine: 'tavily',
      titleKeys: const ['title'],
      urlKeys: const ['url'],
      snippetKeys: const ['content', 'snippet'],
    );
  }

  /// 解析 Brave Search API 响应。
  static List<LocalSearchHit> parseBraveSearchJson(String jsonBody) {
    final decoded = _tryDecodeJsonMap(jsonBody);
    final web = decoded?['web'];
    final items = web is Map ? web['results'] : null;
    if (items is! List) return const [];
    return _parseJsonHitList(
      items,
      engine: 'brave',
      titleKeys: const ['title'],
      urlKeys: const ['url'],
      snippetKeys: const ['description', 'snippet'],
    );
  }

  /// 解析 Exa Search API 响应。
  static List<LocalSearchHit> parseExaJson(String jsonBody) {
    final decoded = _tryDecodeJsonMap(jsonBody);
    final items = decoded?['results'];
    if (items is! List) return const [];
    final hits = <LocalSearchHit>[];
    var rank = 0;
    for (final item in items) {
      if (item is! Map) continue;
      final url = (item['url']?.toString() ?? '').trim();
      if (!_isHttpUrl(url)) continue;
      final rawTitle = _cleanInlineText(item['title']?.toString() ?? '');
      final title = rawTitle.isNotEmpty ? rawTitle : url;
      var snippet = '';
      final highlights = item['highlights'];
      if (highlights is List && highlights.isNotEmpty) {
        snippet = _cleanInlineText(
          highlights.map((e) => e?.toString() ?? '').join(' ... '),
        );
      }
      if (snippet.isEmpty) {
        snippet = _cleanInlineText(
          item['summary']?.toString() ?? item['text']?.toString() ?? '',
        );
      }
      if (snippet.length > 320) {
        snippet = '${snippet.substring(0, 320)}…';
      }
      rank++;
      hits.add(
        LocalSearchHit(
          title: title,
          url: url,
          snippet: snippet,
          engine: 'exa',
          rank: rank,
        ),
      );
    }
    return hits;
  }

  /// 解析博查（Bocha）Web Search API 响应。
  static List<LocalSearchHit> parseBochaJson(String jsonBody) {
    final decoded = _tryDecodeJsonMap(jsonBody);
    final data = decoded?['data'];
    final webPages = data is Map ? data['webPages'] : decoded?['webPages'];
    final items = webPages is Map ? webPages['value'] : null;
    if (items is! List) return const [];
    return _parseJsonHitList(
      items,
      engine: 'bocha',
      titleKeys: const ['name', 'title'],
      urlKeys: const ['url'],
      snippetKeys: const ['summary', 'snippet'],
    );
  }

  /// Parses a Keenable search response (results[].title/url/snippet).
  static List<LocalSearchHit> parseKeenableJson(String jsonBody) {
    final decoded = _tryDecodeJsonMap(jsonBody);
    final items = decoded?['results'];
    if (items is! List) return const [];
    return _parseJsonHitList(
      items,
      engine: 'keenable',
      titleKeys: const ['title'],
      urlKeys: const ['url'],
      snippetKeys: const ['snippet'],
    );
  }

  /// 解析 SearXNG JSON API 响应。
  static List<LocalSearchHit> parseSearxngJson(String jsonBody) {
    final decoded = _tryDecodeJsonMap(jsonBody);
    final items = decoded?['results'];
    if (items is! List) return const [];
    return _parseJsonHitList(
      items,
      engine: 'searxng',
      titleKeys: const ['title'],
      urlKeys: const ['url'],
      snippetKeys: const ['content', 'snippet'],
    );
  }

  static Map<String, dynamic>? _tryDecodeJsonMap(String jsonBody) {
    if (jsonBody.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(jsonBody);
      if (decoded is Map) {
        return decoded.cast<String, dynamic>();
      }
    } catch (_) {
      // 忽略无效 JSON。
    }
    return null;
  }

  static List<LocalSearchHit> _parseJsonHitList(
    List<dynamic> items, {
    required String engine,
    required List<String> titleKeys,
    required List<String> urlKeys,
    required List<String> snippetKeys,
  }) {
    final hits = <LocalSearchHit>[];
    final seenUrls = <String>{};
    var rank = 0;
    for (final item in items) {
      if (item is! Map) continue;
      String pick(List<String> keys) {
        for (final key in keys) {
          final val = item[key]?.toString().trim() ?? '';
          if (val.isNotEmpty) return val;
        }
        return '';
      }

      final url = pick(urlKeys);
      final title = _cleanInlineText(pick(titleKeys));
      if (title.isEmpty || !_isHttpUrl(url) || !seenUrls.add(url)) continue;
      var snippet = _stripHtmlTags(pick(snippetKeys));
      if (snippet.length > 320) {
        snippet = '${snippet.substring(0, 320)}…';
      }
      rank++;
      hits.add(
        LocalSearchHit(
          title: title,
          url: url,
          snippet: snippet,
          engine: engine,
          rank: rank,
        ),
      );
    }
    return hits;
  }

  static String _stripHtmlTags(String raw) {
    if (raw.isEmpty) return '';
    if (!raw.contains('<') && !raw.contains('&')) {
      return _cleanInlineText(raw);
    }
    final fragment = html_parser.parseFragment(raw);
    return _cleanInlineText(fragment.text ?? raw);
  }

  /// 判断某条搜索结果是否属于需要登录才能查看正文的强封闭平台。
  static bool isLoginWalledHit(LocalSearchHit hit) {
    if (_isLoginWalledUrl(hit.url) || _isLoginWalledUrl(hit.hintUrl)) {
      return true;
    }
    final label = hit.sourceLabel?.trim() ?? '';
    if (label.isNotEmpty) {
      for (final marker in _loginWalledSourceLabels) {
        if (label == marker || label.startsWith('$marker ')) {
          return true;
        }
      }
      if (label.contains('zhihu.com') ||
          label.contains('xiaohongshu.com') ||
          label.contains('mp.weixin.qq.com') ||
          label.contains('douyin.com') ||
          label.contains('kuaishou.com') ||
          label.contains('weibo.com')) {
        return true;
      }
    }
    // 仅对无法直接看出目标域名的中转链接检查标题末尾平台后缀，避免误伤开放站点报道这些平台的文章。
    final uri = Uri.tryParse(hit.url);
    final isOpaqueRedirect =
        uri != null &&
        uri.host.toLowerCase().contains('baidu.com') &&
        uri.path.contains('/link');
    if (isOpaqueRedirect &&
        _loginWalledTitleSuffixPattern.hasMatch(hit.title)) {
      return true;
    }
    return false;
  }

  /// 计算单条搜索结果的站点可读性权重系数（1.0 / 0.6 / 0.25）。
  static double domainWeightMultiplier(LocalSearchHit hit) {
    if (isLoginWalledHit(hit)) return loginWalledWeightMultiplier;
    if (_matchesDomainSet(hit.url, softDemotedDomains) ||
        _matchesDomainSet(hit.hintUrl, softDemotedDomains)) {
      return softDemotedWeightMultiplier;
    }
    final label = hit.sourceLabel?.trim() ?? '';
    if (label == '百度百科' || label.contains('baike.baidu.com')) {
      return softDemotedWeightMultiplier;
    }
    final uri = Uri.tryParse(hit.url);
    final isOpaqueRedirect =
        uri != null &&
        uri.host.toLowerCase().contains('baidu.com') &&
        uri.path.contains('/link');
    if (isOpaqueRedirect &&
        RegExp(r'[\s\-_|—–·]+百度百科\s*$').hasMatch(hit.title)) {
      return softDemotedWeightMultiplier;
    }
    return 1.0;
  }

  static bool _isLoginWalledUrl(String? rawUrl) =>
      _matchesDomainSet(rawUrl, loginWalledDomains);

  static bool _matchesDomainSet(String? rawUrl, Set<String> domains) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return false;
    final host = Uri.tryParse(rawUrl.trim())?.host.toLowerCase() ?? '';
    if (host.isEmpty) return false;
    for (final domain in domains) {
      if (host == domain || host.endsWith('.$domain')) {
        return true;
      }
    }
    return false;
  }

  /// 使用 RRF（倒数排名融合）去重并合并 Bing（权重 1.2）与百度（权重 0.8）结果。
  static List<LocalSearchHit> fuseSearchResults({
    required List<LocalSearchHit> bingHits,
    required List<LocalSearchHit> baiduHits,
    int maxResults = defaultMaxResults,
  }) {
    return fuseMultiEngineSearchResults(
      sources: [
        (hits: bingHits, weight: bingWeight, preferDirectUrl: true),
        (hits: baiduHits, weight: baiduWeight, preferDirectUrl: false),
      ],
      maxResults: maxResults,
    );
  }

  /// 通用多引擎 RRF（倒数排名融合）去重排序：
  /// 1. 优先处理直链引擎（[preferDirectUrl] == true），按规范化 URL 与清洗标题建立去重索引；
  /// 2. 中转跳转链接引擎（如百度、搜狗）命中相同标题时叠加得分并保留直链；
  /// 3. 若多个来源中任一侧识别到登录墙/反爬站点，统一收敛至更严格的降权系数。
  static List<LocalSearchHit> fuseMultiEngineSearchResults({
    required List<
      ({List<LocalSearchHit> hits, double weight, bool preferDirectUrl})
    >
    sources,
    int maxResults = defaultMaxResults,
  }) {
    final entries = <_FusedEntry>[];
    final byUrlKey = <String, _FusedEntry>{};
    final byTitleKey = <String, _FusedEntry>{};

    // 先处理直链来源，再处理中转跳转来源，确保同条结果优先保留真实目标 URL。
    final orderedSources = [
      ...sources.where((s) => s.preferDirectUrl),
      ...sources.where((s) => !s.preferDirectUrl),
    ];

    for (final source in orderedSources) {
      for (final hit in source.hits) {
        final urlKey = source.preferDirectUrl
            ? normalizeUrlDedupKey(hit.url)
            : (hit.hintUrl != null ? normalizeUrlDedupKey(hit.hintUrl!) : '');
        final titleKey = normalizeTitleDedupKey(hit.title);
        if (!source.preferDirectUrl && titleKey.isEmpty && urlKey.isEmpty) {
          continue;
        }
        final hitMultiplier = domainWeightMultiplier(hit);

        final existing =
            (urlKey.isNotEmpty ? byUrlKey[urlKey] : null) ??
            (titleKey.isNotEmpty ? byTitleKey[titleKey] : null);
        if (existing != null) {
          if (hitMultiplier < existing.weightMultiplier) {
            existing.score *= hitMultiplier / existing.weightMultiplier;
            existing.weightMultiplier = hitMultiplier;
          }
          existing.score +=
              (source.weight * existing.weightMultiplier) / (rrfK + hit.rank);
          if (existing.snippet.isEmpty && hit.snippet.isNotEmpty) {
            existing.snippet = hit.snippet;
          }
          continue;
        }

        final score = (source.weight * hitMultiplier) / (rrfK + hit.rank);
        final entry = _FusedEntry(
          title: hit.title,
          url: hit.url,
          snippet: hit.snippet,
          engine: hit.engine,
          score: score,
          firstOrder: entries.length,
          weightMultiplier: hitMultiplier,
        );
        entries.add(entry);
        if (urlKey.isNotEmpty) byUrlKey[urlKey] = entry;
        if (titleKey.isNotEmpty) byTitleKey[titleKey] = entry;
      }
    }

    entries.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      return a.firstOrder.compareTo(b.firstOrder);
    });

    final limit = maxResults.clamp(1, maxResultsLimit);
    final selected = entries.take(limit).toList(growable: false);
    return [
      for (var i = 0; i < selected.length; i++)
        LocalSearchHit(
          title: selected[i].title,
          url: selected[i].url,
          snippet: selected[i].snippet,
          engine: selected[i].engine,
          rank: i + 1,
        ),
    ];
  }

  /// 将融合排序后的搜索结果格式化为极简纯文本（节省 Token）。
  static String formatSearchResultsPlainText(List<LocalSearchHit> hits) {
    if (hits.isEmpty) {
      return '未找到相关搜索结果，请尝试更换关键词。';
    }
    final buffer = StringBuffer();
    for (var i = 0; i < hits.length; i++) {
      final hit = hits[i];
      if (i > 0) buffer.writeln();
      buffer.writeln('[${i + 1}] ${hit.title}');
      buffer.writeln('链接: ${hit.url}');
      if (hit.snippet.isNotEmpty) {
        buffer.writeln('摘要: ${hit.snippet}');
      }
    }
    return buffer.toString().trimRight();
  }

  /// 检测百度/空壳中转 HTML 中的客户端跳转链接（仅在 DOM `<script>` 与 `<meta http-equiv="refresh">` 中探测，
  /// 不扫描 `<pre>`/`<code>`/正文文本以防内容劫持）。
  static String? extractClientRedirectUrl(String html, String baseUrl) {
    if (html.isEmpty || html.length > 262144) return null;

    final document = html_parser.parse(html);

    // 1. 仅扫描真实 <script> 标签内容中的 location.replace / location.href 跳转
    final jsPattern = RegExp(
      r'''(?:window|self|top)?\.?location(?:\.href)?\s*(?:\.replace\(\s*|=\s*)["'](https?://[^"'<>\s]+)["']''',
      caseSensitive: false,
    );
    for (final script in document.querySelectorAll('script')) {
      final body = script.text;
      if (body.isEmpty) continue;
      final jsMatch = jsPattern.firstMatch(body);
      if (jsMatch != null) {
        return jsMatch.group(1)?.trim();
      }
    }

    // 2. 扫描 DOM <meta http-equiv="refresh" content="0;url=...">
    for (final meta in document.querySelectorAll('meta')) {
      String? httpEquiv;
      String? content;
      for (final entry in meta.attributes.entries) {
        final key = entry.key.toString().toLowerCase();
        if (key == 'http-equiv') {
          httpEquiv = entry.value.trim().toLowerCase();
        } else if (key == 'content') {
          content = entry.value;
        }
      }
      if (httpEquiv != 'refresh' || content == null || content.isEmpty) {
        continue;
      }
      final urlMatch = RegExp(
        r'''url\s*=\s*["']?([^"'\s>;]+)["']?''',
        caseSensitive: false,
      ).firstMatch(content);
      final raw = urlMatch?.group(1)?.trim() ?? '';
      if (raw.isNotEmpty) {
        return _resolveHref(raw, baseUrl);
      }
    }
    return null;
  }

  /// 网页正文清洗（多级容错）：
  /// 1. 预先提取 <title>、JSON-LD、内联 SPA 状态（__NEXT_DATA__/__NUXT__/__INITIAL_STATE__/__remixContext）与 Meta/OG 摘要；
  /// 2. 安全剔除噪声节点（保护主语义祖先、外层布局容器及正文占比 >60% 的大容器）；
  /// 3. 按 article → main → [role="main"] → 常见正文容器 → body 抽取正文；
  /// 4. 若严格模式内容不足，自动回退温和模式（仅删脚本/样式等硬噪声），再回退 JSON-LD / 内联 SPA 状态 / Meta 摘要。
  static ExtractedWebPage extractWebPageContent(
    String html, {
    bool isPlainText = false,
    int maxChars = defaultMaxContentChars,
  }) {
    if (isPlainText) {
      final cleaned = _normalizePlainText(html);
      return _finalizeExtractedPage(
        title: '',
        text: cleaned,
        maxChars: maxChars,
      );
    }

    final document = html_parser.parse(html);

    // 第一步：在删除 <script>/<meta> 前预先提取标题、JSON-LD、Meta 摘要，并暂存潜在 SPA 状态脚本（仅在 Pass 3 延迟解析）
    var title = _cleanInlineText(document.querySelector('title')?.text ?? '');
    if (title.isEmpty) {
      title = _extractMetaContent(document, const [
        'meta[property="og:title"]',
        'meta[name="twitter:title"]',
      ]);
    }
    final jsonLdText = _extractJsonLdContent(document);
    final embeddedStateCandidates = _collectEmbeddedStateScriptCandidates(
      document,
    );
    final metaDescription = _extractMetaContent(document, const [
      'meta[property="og:description"]',
      'meta[name="description"]',
      'meta[name="twitter:description"]',
    ]);

    // 统计原始 body 纯文本基线（仅忽略脚本/样式），防止误删包裹全页的外层 div
    final protectedAncestors = _collectSemanticAncestors(document);
    final bodyBaselineLen = _estimateVisibleTextLength(
      document.body ?? document.documentElement,
    );

    // 第二步：安全删除噪声节点
    final toRemove = <dom.Element>[];
    for (final element in document.querySelectorAll('*')) {
      final tag = element.localName?.toLowerCase() ?? '';
      if (tag == 'html' || tag == 'head' || tag == 'body') continue;

      if (_noiseTags.contains(tag)) {
        toRemove.add(element);
        continue;
      }

      if (tag == 'article' ||
          tag == 'main' ||
          element.attributes['role'] == 'main' ||
          protectedAncestors.contains(element)) {
        continue;
      }

      if (_hasNoiseClassOrId(element)) {
        // 若该节点承载了整页 60% 以上的文本，它大概率是外层布局容器而非侧边栏/广告
        if (bodyBaselineLen >= 200) {
          final nodeLen = _estimateVisibleTextLength(element);
          if (nodeLen * 100 >= bodyBaselineLen * 60) {
            continue;
          }
        }
        toRemove.add(element);
      }
    }
    for (final element in toRemove) {
      element.remove();
    }

    // 第三步：按优先级定位正文主容器
    var bestText = _extractBestContainerText(document);

    // 温和回退（Pass 2）：仅当严格清洗后内容不足可读下限时，重新解析并只删除 script/style 等硬噪声
    if (_countEffectiveChars(bestText) < minReadableChars) {
      final gentleDoc = html_parser.parse(html);
      for (final element in gentleDoc.querySelectorAll('*').toList()) {
        final tag = element.localName?.toLowerCase() ?? '';
        if (_hardNonContentTags.contains(tag)) {
          element.remove();
        }
      }
      final gentleBody = gentleDoc.body ?? gentleDoc.documentElement;
      if (gentleBody != null) {
        final gentleText = _normalizePlainText(
          _extractStructuredText(gentleBody),
        );
        if (_countEffectiveChars(gentleText) > _countEffectiveChars(bestText)) {
          bestText = gentleText;
        }
      }
    }

    // 若页面本身明确是反爬/安全验证拦截页，绝不用 Meta 拼凑假成功
    final looksBlocked =
        bestText.length < 600 && looksLikeChallengePage('$title\n$bestText');

    // 结构化兜底（Pass 3）：常见 SPA / Next.js / Nuxt / Remix 页常把完整正文塞在 JSON-LD 或内联状态 JSON 中
    if (!looksBlocked && _countEffectiveChars(bestText) < minReadableChars) {
      final embeddedStateText = _extractEmbeddedStateContent(
        embeddedStateCandidates,
      );
      final structuredCandidates = <String>[
        if (jsonLdText.isNotEmpty) jsonLdText,
        if (embeddedStateText.isNotEmpty) embeddedStateText,
      ]..sort(
        (a, b) => _countEffectiveChars(b).compareTo(_countEffectiveChars(a)),
      );
      final richestStructured =
          structuredCandidates.isNotEmpty ? structuredCandidates.first : '';

      if (_countEffectiveChars(richestStructured) >= minReadableChars) {
        bestText = richestStructured;
      } else {
        final combinedMeta = <String>[
          if (richestStructured.isNotEmpty) richestStructured,
          if (metaDescription.isNotEmpty &&
              !richestStructured.contains(metaDescription))
            metaDescription,
          if (bestText.isNotEmpty &&
              !richestStructured.contains(bestText) &&
              !metaDescription.contains(bestText))
            bestText,
        ].join('\n\n').trim();
        if (_countEffectiveChars(combinedMeta) >= minMetaFallbackChars &&
            !looksLikeChallengePage('$title\n$combinedMeta')) {
          return _finalizeExtractedPage(
            title: title,
            text: combinedMeta,
            maxChars: maxChars,
            minCharsOverride: minMetaFallbackChars,
          );
        }
      }
    }

    return _finalizeExtractedPage(
      title: title,
      text: bestText,
      maxChars: maxChars,
    );
  }

  static Set<dom.Element> _collectSemanticAncestors(dom.Document document) {
    final ancestors = <dom.Element>{};
    final anchors = document.querySelectorAll(
      'article, main, [role="main"], .rich_media_content, .markdown-body, '
      '.J-lemma-content, .lemma-summary, .main-content',
    );
    for (final anchor in anchors) {
      var parent = anchor.parent;
      while (parent != null) {
        ancestors.add(parent);
        parent = parent.parent;
      }
    }
    return ancestors;
  }

  static int _estimateVisibleTextLength(dom.Element? root) {
    if (root == null) return 0;
    var count = 0;
    void walk(dom.Node node) {
      if (node is dom.Text) {
        count += node.text.trim().length;
        return;
      }
      if (node is dom.Element) {
        final tag = node.localName?.toLowerCase() ?? '';
        if (_hardNonContentTags.contains(tag)) return;
        for (final child in node.nodes) {
          walk(child);
        }
      }
    }

    walk(root);
    return count;
  }

  static String _extractBestContainerText(dom.Document document) {
    final primaryCandidates = <dom.Element>[
      ...document.querySelectorAll('article'),
      ...document.querySelectorAll('main'),
      ...document.querySelectorAll('[role="main"]'),
      ...document.querySelectorAll(
        '.rich_media_content, .markdown-body, .article-content, '
        '.post-content, .entry-content, .J-lemma-content, .lemma-summary, '
        '.main-content, #js_content, #article-content, #content',
      ),
    ];

    var bestText = '';
    var bestEffective = 0;
    for (final candidate in primaryCandidates) {
      final text = _normalizePlainText(_extractStructuredText(candidate));
      final effective = _countEffectiveChars(text);
      if (effective >= minReadableChars && effective > bestEffective) {
        bestText = text;
        bestEffective = effective;
      }
    }

    if (bestEffective < minReadableChars) {
      final body = document.body ?? document.documentElement;
      if (body != null) {
        final bodyText = _normalizePlainText(_extractStructuredText(body));
        final bodyEffective = _countEffectiveChars(bodyText);
        if (bodyEffective > bestEffective) {
          bestText = bodyText;
        }
      }
    }

    return bestText;
  }

  static String _extractMetaContent(
    dom.Document document,
    List<String> selectors,
  ) {
    for (final selector in selectors) {
      final content = _cleanInlineText(
        document.querySelector(selector)?.attributes['content'] ?? '',
      );
      if (content.isNotEmpty) return content;
    }
    return '';
  }

  static String _extractJsonLdContent(dom.Document document) {
    final blocks = document.querySelectorAll(
      'script[type="application/ld+json"]',
    );
    if (blocks.isEmpty) return '';

    final collected = <String>[];
    void visit(Object? node) {
      if (node is List) {
        for (final item in node) {
          visit(item);
        }
        return;
      }
      if (node is Map) {
        for (final key in const ['articleBody', 'text', 'description']) {
          final value = node[key];
          if (value is String) {
            final cleaned = _normalizePlainText(value);
            if (cleaned.isNotEmpty && !collected.contains(cleaned)) {
              collected.add(cleaned);
            }
          }
        }
        final graph = node['@graph'];
        if (graph != null) visit(graph);
        final mainEntity = node['mainEntity'];
        if (mainEntity != null) visit(mainEntity);
      }
    }

    for (final block in blocks) {
      final raw = block.text.trim();
      if (raw.isEmpty || raw.length > 200000) continue;
      try {
        visit(jsonDecode(raw));
      } catch (_) {
        // 忽略非法 JSON-LD 块。
      }
    }

    if (collected.isEmpty) return '';
    collected.sort(
      (a, b) => _countEffectiveChars(b).compareTo(_countEffectiveChars(a)),
    );
    return collected.first;
  }

  static const Set<String> _embeddedStateScriptIds = <String>{
    '__next_data__',
    '__nuxt_data__',
    'initial-state',
    'js-initialdata',
    '__initial_data__',
  };

  static final RegExp _embeddedStateAssignmentPattern = RegExp(
    r'''(?:window|self|globalThis)\s*\.\s*(?:__INITIAL_STATE__|__NUXT__|__PRELOADED_STATE__|__remixContext|__DATA__|INITIAL_DATA|PAGE_DATA)\s*=''',
  );

  static const Set<String> _preferredStateContentKeys = <String>{
    'articlebody',
    'articlecontent',
    'postcontent',
    'content',
    'body',
    'markdown',
    'md',
    'mdcontent',
    'htmlcontent',
    'richtext',
    'text',
    'detail',
    'summary',
    'abstract',
    'excerpt',
    'description',
    'intro',
    'lead',
    'answer',
  };

  static final RegExp _htmlTagFragmentPattern = RegExp(
    r'<\s*/?\s*(?:p|div|br|h[1-6]|li|ul|ol|blockquote|pre|section|article|span)\b',
    caseSensitive: false,
  );

  static List<({String text, bool isJsonTag})>
  _collectEmbeddedStateScriptCandidates(dom.Document document) {
    final candidates = <({String text, bool isJsonTag})>[];
    for (final script in document.querySelectorAll('script')) {
      final type = (script.attributes['type'] ?? '').trim().toLowerCase();
      if (type == 'application/ld+json') continue;
      final id = (script.attributes['id'] ?? '').trim().toLowerCase();
      final raw = script.text.trim();
      if (raw.isEmpty || raw.length > 1000000) continue;

      final isJsonTag =
          _embeddedStateScriptIds.contains(id) ||
          ((type == 'application/json' || type == 'text/json') &&
              raw.length >= 80 &&
              (raw.startsWith('{') || raw.startsWith('[')));
      if (isJsonTag) {
        candidates.add((text: raw, isJsonTag: true));
        continue;
      }

      if (_embeddedStateAssignmentPattern.hasMatch(raw)) {
        candidates.add((text: raw, isJsonTag: false));
      }
    }
    return candidates;
  }

  /*
   * 从 Next.js (#__NEXT_DATA__)、Nuxt (#__NUXT_DATA__/window.__NUXT__)、
   * Remix (window.__remixContext) 及 window.__INITIAL_STATE__ 等内联水合 JSON 中抢救正文。
   */
  static String _extractEmbeddedStateContent(
    List<({String text, bool isJsonTag})> candidates,
  ) {
    if (candidates.isEmpty) return '';

    final preferredSegments = <String>[];
    final arrayFallbackSegments = <String>[];
    var visitedNodes = 0;
    const maxVisitedNodes = 6000;
    const maxDepth = 24;

    void collectSegment(String raw, {required bool preferred}) {
      final cleaned = _cleanStateStringValue(raw);
      if (cleaned.isEmpty) return;
      final effective = _countEffectiveChars(cleaned);
      final minLen = preferred ? 24 : 45;
      if (effective < minLen) return;
      if (_looksLikeCodeOrNoise(cleaned)) return;

      final target = preferred ? preferredSegments : arrayFallbackSegments;
      for (final existing in target) {
        if (existing == cleaned || existing.contains(cleaned)) return;
      }
      target.removeWhere((existing) => cleaned.contains(existing));
      target.add(cleaned);
    }

    void walk(Object? node, {required int depth, required bool inPreferredKey}) {
      if (node == null || depth > maxDepth || visitedNodes >= maxVisitedNodes) {
        return;
      }
      visitedNodes++;

      if (node is String) {
        if (inPreferredKey) {
          collectSegment(node, preferred: true);
        } else if (depth <= 3) {
          // Nuxt 3 #__NUXT_DATA__ 等扁平数组格式没有对象键名，放宽顶层数组字符串兜底
          collectSegment(node, preferred: false);
        }
        return;
      }

      if (node is List) {
        for (final item in node) {
          if (visitedNodes >= maxVisitedNodes) break;
          walk(item, depth: depth + 1, inPreferredKey: inPreferredKey);
        }
        return;
      }

      if (node is Map) {
        for (final entry in node.entries) {
          if (visitedNodes >= maxVisitedNodes) break;
          final key = entry.key.toString().toLowerCase();
          final nextPreferred =
              inPreferredKey || _preferredStateContentKeys.contains(key);
          walk(
            entry.value,
            depth: depth + 1,
            inPreferredKey: nextPreferred,
          );
        }
      }
    }

    for (final candidate in candidates) {
      if (visitedNodes >= maxVisitedNodes) break;
      final parsed = candidate.isJsonTag
          ? _tryDecodeJson(candidate.text)
          : _extractAssignedJsonValue(candidate.text);
      if (parsed != null) {
        walk(parsed, depth: 0, inPreferredKey: false);
      }
    }

    final chosen =
        preferredSegments.isNotEmpty ? preferredSegments : arrayFallbackSegments;
    if (chosen.isEmpty) return '';

    final buffer = StringBuffer();
    for (final segment in chosen) {
      if (buffer.isNotEmpty) buffer.write('\n\n');
      buffer.write(segment);
      if (buffer.length >= defaultMaxContentChars * 2) break;
    }
    return _normalizePlainText(buffer.toString());
  }

  static Object? _tryDecodeJson(String raw) {
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  /*
   * 从 window.__INITIAL_STATE__ = {...}; 或 window.__INITIAL_STATE__ = JSON.parse("...");
   * 中安全截取首个括号配对完整的 JSON 值并解码。
   */
  static Object? _extractAssignedJsonValue(String script) {
    for (final match in _embeddedStateAssignmentPattern.allMatches(script)) {
      var index = match.end;
      while (index < script.length &&
          (script.codeUnitAt(index) == 0x20 ||
              script.codeUnitAt(index) == 0x09 ||
              script.codeUnitAt(index) == 0x0A ||
              script.codeUnitAt(index) == 0x0D)) {
        index++;
      }
      if (index >= script.length) continue;

      // 兼容 JSON.parse("...") 包装形式
      if (script.startsWith('JSON.parse(', index)) {
        var strStart = index + 'JSON.parse('.length;
        while (strStart < script.length &&
            script.codeUnitAt(strStart) == 0x20) {
          strStart++;
        }
        final literal = _extractQuotedStringLiteral(script, strStart);
        if (literal != null) {
          final innerJson = _tryDecodeJson(literal);
          if (innerJson is String) {
            final parsed = _tryDecodeJson(innerJson);
            if (parsed != null) return parsed;
          }
        }
        continue;
      }

      final ch = script.codeUnitAt(index);
      if (ch == 0x7B /* { */ || ch == 0x5B /* [ */) {
        final slice = _extractBalancedJsonLiteral(script, index);
        if (slice != null) {
          final parsed = _tryDecodeJson(slice);
          if (parsed != null) return parsed;
        }
      }
    }
    return null;
  }

  static String? _extractQuotedStringLiteral(String source, int start) {
    if (start >= source.length || source.codeUnitAt(start) != 0x22 /* " */) {
      return null;
    }
    var escaped = false;
    for (var i = start + 1; i < source.length; i++) {
      final c = source.codeUnitAt(i);
      if (escaped) {
        escaped = false;
        continue;
      }
      if (c == 0x5C /* \ */) {
        escaped = true;
        continue;
      }
      if (c == 0x22 /* " */) {
        return source.substring(start, i + 1);
      }
    }
    return null;
  }

  static String? _extractBalancedJsonLiteral(String source, int start) {
    if (start >= source.length) return null;
    final openChar = source.codeUnitAt(start);
    if (openChar != 0x7B /* { */ && openChar != 0x5B /* [ */) return null;

    var depth = 0;
    var inString = false;
    var escaped = false;
    for (var i = start; i < source.length; i++) {
      final c = source.codeUnitAt(i);
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (c == 0x5C /* \ */) {
          escaped = true;
        } else if (c == 0x22 /* " */) {
          inString = false;
        }
        continue;
      }
      if (c == 0x22 /* " */) {
        inString = true;
      } else if (c == 0x7B /* { */ || c == 0x5B /* [ */) {
        depth++;
      } else if (c == 0x7D /* } */ || c == 0x5D /* ] */) {
        depth--;
        if (depth == 0) {
          return source.substring(start, i + 1);
        }
      }
    }
    return null;
  }

  static String _cleanStateStringValue(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (_htmlTagFragmentPattern.hasMatch(trimmed)) {
      final fragment = html_parser.parseFragment(trimmed);
      for (final el in fragment.querySelectorAll('*').toList()) {
        final tag = el.localName?.toLowerCase() ?? '';
        if (_hardNonContentTags.contains(tag)) {
          el.remove();
        }
      }
      return _normalizePlainText(_extractStructuredText(fragment));
    }
    return _normalizePlainText(trimmed);
  }

  static bool _looksLikeCodeOrNoise(String text) {
    final lower = text.toLowerCase();
    if (lower.startsWith('http://') ||
        lower.startsWith('https://') ||
        lower.startsWith('data:') ||
        lower.startsWith('blob:') ||
        lower.startsWith('javascript:') ||
        lower.startsWith('//')) {
      return true;
    }
    if (lower.contains('function(') ||
        lower.contains('function (') ||
        lower.contains('=> {') ||
        lower.contains('@media') ||
        lower.contains('background-color:') ||
        lower.contains('border-radius:') ||
        lower.contains('var(--') ||
        lower.contains('<svg')) {
      return true;
    }
    // 纯符号/路径/编码串（有效字母或中文占比过低）
    var readableChars = 0;
    var totalNonSpace = 0;
    for (final rune in text.runes) {
      if (rune <= 0x20) continue;
      totalNonSpace++;
      final isAsciiAlphaNum =
          (rune >= 0x30 && rune <= 0x39) ||
          (rune >= 0x41 && rune <= 0x5A) ||
          (rune >= 0x61 && rune <= 0x7A);
      final isCjk = rune >= 0x4E00 && rune <= 0x9FFF;
      if (isAsciiAlphaNum || isCjk) {
        readableChars++;
      }
    }
    if (totalNonSpace == 0) return true;
    return readableChars * 100 < totalNonSpace * 45;
  }

  static int _countEffectiveChars(String text) =>
      text.replaceAll(RegExp(r'\s+'), '').length;

  static ExtractedWebPage _finalizeExtractedPage({
    required String title,
    required String text,
    required int maxChars,
    int minCharsOverride = minReadableChars,
  }) {
    final effectiveChars = _countEffectiveChars(text);
    final looksBlocked =
        text.length < 600 && looksLikeChallengePage('$title\n$text');

    if (effectiveChars < minCharsOverride || looksBlocked) {
      return ExtractedWebPage(
        title: title,
        content: '',
        truncated: false,
        unreadable: true,
        failureReason: unreadablePageMessage,
      );
    }

    final safeMax = maxChars.clamp(1000, 12000);
    if (text.length > safeMax) {
      var clipEnd = safeMax;
      if (clipEnd > 0 &&
          clipEnd < text.length &&
          text.codeUnitAt(clipEnd - 1) >= 0xD800 &&
          text.codeUnitAt(clipEnd - 1) <= 0xDBFF &&
          text.codeUnitAt(clipEnd) >= 0xDC00 &&
          text.codeUnitAt(clipEnd) <= 0xDFFF) {
        clipEnd--;
      }
      final clipped = text.substring(0, clipEnd).trimRight();
      return ExtractedWebPage(
        title: title,
        content: '$clipped\n\n[内容过长已截断]',
        truncated: true,
        unreadable: false,
      );
    }

    return ExtractedWebPage(
      title: title,
      content: text,
      truncated: false,
      unreadable: false,
    );
  }

  static String normalizeUrlDedupKey(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return url.trim().toLowerCase();
    var normalized = uri.toString();
    while (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized.toLowerCase();
  }

  static String normalizeTitleDedupKey(String title) {
    return title.toLowerCase().replaceAll(_titleCleanPattern, '');
  }

  static bool _isBaiduAdNode(dom.Element container) {
    if (container.attributes.containsKey('data-tuiguang')) return true;
    if (container.querySelector('.ec_tuiguang_pplink, [data-tuiguang]') != null) {
      return true;
    }
    final classAttr = (container.attributes['class'] ?? '').toLowerCase();
    if (classAttr.contains('ec_wise_ad') || classAttr.contains('ec-pl')) {
      return true;
    }
    for (final badge in container.querySelectorAll('span, a')) {
      final text = _cleanInlineText(badge.text);
      if (text == '广告' || text == '商业推广') {
        return true;
      }
    }
    return false;
  }

  static bool _hasNoiseClassOrId(dom.Element element) {
    final raw =
        '${element.attributes['class'] ?? ''} ${element.attributes['id'] ?? ''}'
            .toLowerCase();
    if (raw.trim().isEmpty) return false;
    final tokens = raw.split(RegExp(r'[\s_\-:]+'));
    var matchedNoise = false;
    for (final token in tokens) {
      if (token.isEmpty) continue;
      if (_layoutWrapperTokens.contains(token)) {
        return false;
      }
      if (_noiseClassTokens.contains(token)) {
        matchedNoise = true;
      }
    }
    return matchedNoise;
  }

  static bool _hasAncestorIn(dom.Element element, Set<dom.Element> ancestors) {
    var parent = element.parent;
    while (parent != null) {
      if (ancestors.contains(parent)) return true;
      parent = parent.parent;
    }
    return false;
  }

  static String _extractStructuredText(dom.Node node) {
    final buffer = StringBuffer();
    void walk(dom.Node current) {
      if (current is dom.Text) {
        buffer.write(current.text);
        return;
      }
      if (current is dom.Element) {
        final tag = current.localName?.toLowerCase() ?? '';
        if (tag == 'br') {
          buffer.write('\n');
          return;
        }
        final isBlock = _blockTags.contains(tag);
        if (isBlock) buffer.write('\n');
        for (final child in current.nodes) {
          walk(child);
        }
        if (isBlock) buffer.write('\n');
        return;
      }
      if (current is dom.DocumentFragment || current is dom.Document) {
        for (final child in current.nodes) {
          walk(child);
        }
      }
    }

    walk(node);
    return buffer.toString();
  }

  static String _normalizePlainText(String raw) {
    final unix = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final lines = unix
        .split('\n')
        .map((line) => line.replaceAll(_horizontalWhitespacePattern, ' ').trim())
        .toList(growable: false);
    return lines.join('\n').replaceAll(_excessiveNewlinePattern, '\n\n').trim();
  }

  static String _cleanInlineText(String raw) {
    return raw
        .replaceAll(RegExp(r'[\r\n\t\u00A0]+'), ' ')
        .replaceAll(RegExp(r' {2,}'), ' ')
        .trim();
  }

  static String _resolveHref(String rawHref, String baseUrl) {
    if (rawHref.startsWith('//')) {
      return 'https:$rawHref';
    }
    final parsed = Uri.tryParse(rawHref);
    if (parsed != null && parsed.hasScheme) {
      return rawHref;
    }
    final base = Uri.tryParse(baseUrl);
    if (base == null) return rawHref;
    return base.resolve(rawHref).toString();
  }

  static bool _isHttpUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}

class _FusedEntry {
  _FusedEntry({
    required this.title,
    required this.url,
    required this.snippet,
    required this.engine,
    required this.score,
    required this.firstOrder,
    this.weightMultiplier = 1.0,
  });

  final String title;
  final String url;
  String snippet;
  final String engine;
  double score;
  final int firstOrder;
  double weightMultiplier;
}

/// 单引擎原始搜索响应载荷（可安全跨 Isolate 传递）。
class RawSearchEnginePayload {
  const RawSearchEnginePayload({
    required this.engineId,
    required this.weight,
    required this.preferDirectUrl,
    required this.bytes,
    this.contentType,
    this.extra,
  });

  final String engineId;
  final double weight;
  final bool preferDirectUrl;
  final Uint8List bytes;
  final String? contentType;
  final String? extra;
}

/// 顶层 Isolate 入口：并发解析多引擎原始响应并执行 RRF 融合。
({List<LocalSearchHit> hits, String formattedText})
parseAndFuseMultiEngineSearchInIsolate({
  required List<RawSearchEnginePayload> payloads,
  required int maxResults,
}) {
  final sources =
      <({List<LocalSearchHit> hits, double weight, bool preferDirectUrl})>[];
  for (final payload in payloads) {
    final hits = _decodeAndParseEnginePayload(payload);
    if (hits.isNotEmpty) {
      sources.add((
        hits: hits,
        weight: payload.weight,
        preferDirectUrl: payload.preferDirectUrl,
      ));
    }
  }
  final fused = LocalWebParser.fuseMultiEngineSearchResults(
    sources: sources,
    maxResults: maxResults,
  );
  return (
    hits: fused,
    formattedText: LocalWebParser.formatSearchResultsPlainText(fused),
  );
}

List<LocalSearchHit> _decodeAndParseEnginePayload(
  RawSearchEnginePayload payload,
) {
  switch (payload.engineId) {
    case 'bing':
      return _decodeAndParseBing(payload.bytes, payload.contentType);
    case 'baidu':
      return _decodeAndParseBaidu(payload.bytes, payload.contentType);
    case 'duckduckgo':
      final html = LocalWebParser.decodeHtmlBytes(
        payload.bytes,
        contentTypeHeader: payload.contentType,
      );
      return LocalWebParser.parseDuckDuckGoSearchHtml(html);
    case 'yahoo':
      final html = LocalWebParser.decodeHtmlBytes(
        payload.bytes,
        contentTypeHeader: payload.contentType,
      );
      return LocalWebParser.parseYahooSearchHtml(html);
    case 'sogou':
      final html = LocalWebParser.decodeHtmlBytes(
        payload.bytes,
        contentTypeHeader: payload.contentType,
      );
      if (html.contains('antispider') || html.contains('验证码')) {
        return const [];
      }
      return LocalWebParser.parseSogouSearchHtml(html);
    case 'wikipedia':
      final jsonText = utf8.decode(payload.bytes, allowMalformed: true);
      return LocalWebParser.parseWikipediaSearchJson(
        jsonText,
        lang: payload.extra ?? 'zh',
      );
    case 'google_cse':
      return LocalWebParser.parseGoogleCseJson(
        utf8.decode(payload.bytes, allowMalformed: true),
      );
    case 'serper':
      return LocalWebParser.parseSerperJson(
        utf8.decode(payload.bytes, allowMalformed: true),
      );
    case 'tavily':
      return LocalWebParser.parseTavilyJson(
        utf8.decode(payload.bytes, allowMalformed: true),
      );
    case 'brave':
      return LocalWebParser.parseBraveSearchJson(
        utf8.decode(payload.bytes, allowMalformed: true),
      );
    case 'exa':
      return LocalWebParser.parseExaJson(
        utf8.decode(payload.bytes, allowMalformed: true),
      );
    case 'bocha':
      return LocalWebParser.parseBochaJson(
        utf8.decode(payload.bytes, allowMalformed: true),
      );
    case 'keenable':
      return LocalWebParser.parseKeenableJson(
        utf8.decode(payload.bytes, allowMalformed: true),
      );
    case 'searxng':
      return LocalWebParser.parseSearxngJson(
        utf8.decode(payload.bytes, allowMalformed: true),
      );
    default:
      return const [];
  }
}

/// 顶层 Isolate 入口：并发解析 Bing 与百度 HTML 并执行 RRF 融合。
({List<LocalSearchHit> hits, String formattedText})
parseAndFuseSearchInIsolate({
  required Uint8List? bingBytes,
  required String? bingContentType,
  required Uint8List? baiduBytes,
  required String? baiduContentType,
  required int maxResults,
}) {
  final bingHits = bingBytes == null
      ? const <LocalSearchHit>[]
      : _decodeAndParseBing(bingBytes, bingContentType);
  final baiduHits = baiduBytes == null
      ? const <LocalSearchHit>[]
      : _decodeAndParseBaidu(baiduBytes, baiduContentType);

  final fused = LocalWebParser.fuseSearchResults(
    bingHits: bingHits,
    baiduHits: baiduHits,
    maxResults: maxResults,
  );
  return (
    hits: fused,
    formattedText: LocalWebParser.formatSearchResultsPlainText(fused),
  );
}

List<LocalSearchHit> _decodeAndParseBing(
  Uint8List bytes,
  String? contentType,
) {
  final html = LocalWebParser.decodeHtmlBytes(
    bytes,
    contentTypeHeader: contentType,
  );
  if (LocalWebParser.looksLikeChallengePage(html)) {
    final hits = LocalWebParser.parseBingSearchHtml(html);
    return hits;
  }
  return LocalWebParser.parseBingSearchHtml(html);
}

List<LocalSearchHit> _decodeAndParseBaidu(
  Uint8List bytes,
  String? contentType,
) {
  final html = LocalWebParser.decodeHtmlBytes(
    bytes,
    contentTypeHeader: contentType,
  );
  if (html.contains('百度安全验证') || html.contains('wappass.baidu.com')) {
    return const [];
  }
  return LocalWebParser.parseBaiduSearchHtml(html);
}

/// 顶层 Isolate 入口：解码并执行四步法正文清洗。
ExtractedWebPage decodeAndExtractWebPageInIsolate({
  required Uint8List bytes,
  required String? contentType,
  required bool isPlainText,
  required int maxChars,
}) {
  final decoded = LocalWebParser.decodeHtmlBytes(
    bytes,
    contentTypeHeader: contentType,
  );
  return LocalWebParser.extractWebPageContent(
    decoded,
    isPlainText: isPlainText,
    maxChars: maxChars,
  );
}
