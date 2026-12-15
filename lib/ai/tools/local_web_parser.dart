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
  });

  final String title;
  final String url;
  final String snippet;
  final String engine;
  final int rank;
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

/// 纯 Dart、无状态、可直接在后台 `Isolate.run` 执行的网页解析与清洗器。
class LocalWebParser {
  const LocalWebParser._();

  static const double bingWeight = 1.2;
  static const double baiduWeight = 0.8;
  static const int rrfK = 60;
  static const int defaultMaxResults = 8;
  static const int maxResultsLimit = 8;
  static const int defaultMaxContentChars = 5000;
  static const int minReadableChars = 150;

  static const String unreadablePageMessage =
      '该页面无法直接读取，请尝试读取其他搜索结果链接。';

  static const Set<String> _noiseTags = <String>{
    'script',
    'style',
    'noscript',
    'svg',
    'iframe',
    'canvas',
    'nav',
    'header',
    'footer',
    'aside',
    'form',
    'button',
    'template',
    'link',
    'meta',
  };

  static const Set<String> _noiseClassTokens = <String>{
    'ad',
    'ads',
    'advert',
    'advertisement',
    'adbox',
    'banner',
    'sponsor',
    'sponsored',
    'sidebar',
    'side',
    'comment',
    'comments',
    'commentlist',
    'menu',
    'navbar',
    'nav',
    'navigation',
    'breadcrumb',
    'breadcrumbs',
    'footer',
    'header',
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

  static final RegExp _titleCleanPattern = RegExp(
    r'[\s\p{P}\p{S}]+',
    unicode: true,
  );

  static final RegExp _horizontalWhitespacePattern = RegExp(r'[ \t\u00A0\f\v]+');
  static final RegExp _excessiveNewlinePattern = RegExp(r'\n{3,}');

  /// 优先按响应头 `Content-Type` 声明的编码解码，其次探测 HTML `<meta charset>`，
  /// 最终默认使用 UTF-8 容错解码，避免非法字节导致崩溃。
  static String decodeHtmlBytes(
    Uint8List bytes, {
    String? contentTypeHeader,
  }) {
    if (bytes.isEmpty) return '';

    String? charsetName = _extractCharsetFromHeader(contentTypeHeader);
    if (charsetName == null) {
      final probeLen = bytes.length < 2048 ? bytes.length : 2048;
      final headAscii = latin1.decode(
        Uint8List.sublistView(bytes, 0, probeLen),
        allowInvalid: true,
      );
      charsetName = _metaCharsetPattern.firstMatch(headAscii)?.group(1);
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

    return utf8.decode(bytes, allowMalformed: true);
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

  /// 解码 Bing 的 `/ck/a` 跳转追踪链接，还原真实目标 URL。
  ///
  /// 规则：提取 query 参数 `u`，去掉开头 `a1` 两个字符，补齐 Base64 填充后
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

  /// 解析 Bing 搜索结果 HTML（`li.b_algo`）。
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

  /// 解析百度搜索结果 HTML（`.result` / `.c-container`）。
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

      rank++;
      hits.add(
        LocalSearchHit(
          title: title,
          url: resolvedHref,
          snippet: snippet,
          engine: 'baidu',
          rank: rank,
        ),
      );
    }
    return hits;
  }

  /// 使用 RRF（倒数排名融合）去重并合并 Bing（权重 1.2）与百度（权重 0.8）结果。
  ///
  /// - Bing 使用还原后的真实 URL（去除末尾斜杠）作为去重键；
  /// - 百度使用清洗后的标题（小写、去空格与标点）作为去重键；
  /// - 若两家命中同一条，得分叠加并优先保留 Bing 的真实直链。
  static List<LocalSearchHit> fuseSearchResults({
    required List<LocalSearchHit> bingHits,
    required List<LocalSearchHit> baiduHits,
    int maxResults = defaultMaxResults,
  }) {
    final entries = <_FusedEntry>[];
    final byUrlKey = <String, _FusedEntry>{};
    final byTitleKey = <String, _FusedEntry>{};

    for (final hit in bingHits) {
      final urlKey = normalizeUrlDedupKey(hit.url);
      final titleKey = normalizeTitleDedupKey(hit.title);
      final score = bingWeight / (rrfK + hit.rank);

      final existing = byUrlKey[urlKey] ?? (titleKey.isNotEmpty ? byTitleKey[titleKey] : null);
      if (existing != null) {
        existing.score += score;
        if (existing.snippet.isEmpty && hit.snippet.isNotEmpty) {
          existing.snippet = hit.snippet;
        }
        continue;
      }

      final entry = _FusedEntry(
        title: hit.title,
        url: hit.url,
        snippet: hit.snippet,
        engine: 'bing',
        score: score,
        firstOrder: entries.length,
      );
      entries.add(entry);
      if (urlKey.isNotEmpty) byUrlKey[urlKey] = entry;
      if (titleKey.isNotEmpty) byTitleKey[titleKey] = entry;
    }

    for (final hit in baiduHits) {
      final titleKey = normalizeTitleDedupKey(hit.title);
      if (titleKey.isEmpty) continue;
      final score = baiduWeight / (rrfK + hit.rank);

      final existing = byTitleKey[titleKey];
      if (existing != null) {
        // 两家命中同一条：叠加 RRF 得分并优先保留 Bing 真实直链。
        existing.score += score;
        if (existing.snippet.isEmpty && hit.snippet.isNotEmpty) {
          existing.snippet = hit.snippet;
        }
        continue;
      }

      final entry = _FusedEntry(
        title: hit.title,
        url: hit.url,
        snippet: hit.snippet,
        engine: 'baidu',
        score: score,
        firstOrder: entries.length,
      );
      entries.add(entry);
      byTitleKey[titleKey] = entry;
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

  /// 检测百度/普通 HTML 中的客户端跳转链接（用于 `web_fetch` 自动跟随百度中转页）。
  static String? extractClientRedirectUrl(String html, String baseUrl) {
    if (html.isEmpty || html.length > 65536) return null;

    // 1. 百度 link?url 返回的 window.location.replace("...")
    final jsMatch = RegExp(
      r'''window\.location\.replace\(\s*["'](https?://[^"']+)["']\s*\)''',
      caseSensitive: false,
    ).firstMatch(html);
    if (jsMatch != null) {
      return jsMatch.group(1)?.trim();
    }

    // 2. <meta http-equiv="refresh" content="0;url=...">
    final metaMatch = RegExp(
      r'''<meta[^>]+http-equiv\s*=\s*["']?refresh["']?[^>]+content\s*=\s*["'][^"']*url\s*=\s*([^"'\s>]+)''',
      caseSensitive: false,
    ).firstMatch(html);
    if (metaMatch != null) {
      final raw = metaMatch.group(1)?.trim() ?? '';
      if (raw.isNotEmpty) {
        return _resolveHref(raw, baseUrl);
      }
    }
    return null;
  }

  /// 网页正文清洗四步法：
  /// 1. 提取 `<title>`；
  /// 2. 删除噪声标签与广告/侧边栏/评论/菜单节点；
  /// 3. 依次定位 `article` → `main` → `[role="main"]` → `body`；
  /// 4. 提取纯文本、折叠空白与多余换行，并做反爬/过短兜底与字数截断。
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

    // 第一步：提取 title
    final title = _cleanInlineText(document.querySelector('title')?.text ?? '');

    // 第二步：在 DOM 树中彻底删除噪声节点
    final toRemove = <dom.Element>[];
    for (final element in document.querySelectorAll('*')) {
      final tag = element.localName?.toLowerCase() ?? '';
      if (tag == 'html' || tag == 'head' || tag == 'body') continue;

      if (_noiseTags.contains(tag)) {
        toRemove.add(element);
        continue;
      }

      // 保护主语义容器不被误删
      if (tag == 'article' || tag == 'main' || element.attributes['role'] == 'main') {
        continue;
      }

      if (_hasNoiseClassOrId(element)) {
        toRemove.add(element);
      }
    }
    for (final element in toRemove) {
      element.remove();
    }

    // 第三步：按优先级定位正文主容器（article → main → [role="main"] → body）
    final primaryCandidates = <dom.Element>[
      ...document.querySelectorAll('article'),
      ...document.querySelectorAll('main'),
      ...document.querySelectorAll('[role="main"]'),
    ];

    String bestText = '';
    for (final candidate in primaryCandidates) {
      final text = _normalizePlainText(_extractStructuredText(candidate));
      if (text.length >= minReadableChars && text.length > bestText.length) {
        bestText = text;
      }
    }

    if (bestText.length < minReadableChars) {
      final body = document.body ?? document.documentElement;
      if (body != null) {
        final bodyText = _normalizePlainText(_extractStructuredText(body));
        if (bodyText.length > bestText.length) {
          bestText = bodyText;
        }
      }
    }

    return _finalizeExtractedPage(
      title: title,
      text: bestText,
      maxChars: maxChars,
    );
  }

  static ExtractedWebPage _finalizeExtractedPage({
    required String title,
    required String text,
    required int maxChars,
  }) {
    final effectiveChars = text.replaceAll(RegExp(r'\s+'), '').length;
    final looksBlocked =
        text.length < 600 && looksLikeChallengePage('$title\n$text');

    if (effectiveChars < minReadableChars || looksBlocked) {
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
      final clipped = text.substring(0, safeMax).trimRight();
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
    for (final token in tokens) {
      if (token.isEmpty) continue;
      if (_noiseClassTokens.contains(token)) {
        return true;
      }
    }
    return false;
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
  });

  final String title;
  final String url;
  String snippet;
  final String engine;
  double score;
  final int firstOrder;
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
