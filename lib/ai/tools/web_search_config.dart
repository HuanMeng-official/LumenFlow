import 'dart:convert';

/// 支持的网页搜索引擎类型。
enum WebSearchEngineType {
  // 免配置直连引擎
  bing(
    id: 'bing',
    displayName: 'Bing',
    weight: 1.2,
    isDirect: true,
    preferDirectUrl: true,
    requiresApiKey: false,
  ),
  baidu(
    id: 'baidu',
    displayName: '百度',
    weight: 0.8,
    isDirect: true,
    preferDirectUrl: false,
    requiresApiKey: false,
  ),
  duckduckgo(
    id: 'duckduckgo',
    displayName: 'DuckDuckGo',
    weight: 1.15,
    isDirect: true,
    preferDirectUrl: true,
    requiresApiKey: false,
  ),
  yahoo(
    id: 'yahoo',
    displayName: 'Yahoo',
    weight: 1.0,
    isDirect: true,
    preferDirectUrl: true,
    requiresApiKey: false,
  ),
  sogou(
    id: 'sogou',
    displayName: '搜狗',
    weight: 0.85,
    isDirect: true,
    preferDirectUrl: false,
    requiresApiKey: false,
  ),
  wikipedia(
    id: 'wikipedia',
    displayName: 'Wikipedia',
    weight: 1.05,
    isDirect: true,
    preferDirectUrl: true,
    requiresApiKey: false,
  ),

  // API 与自定义实例引擎
  googleCse(
    id: 'google_cse',
    displayName: 'Google Custom Search',
    weight: 1.35,
    isDirect: false,
    preferDirectUrl: true,
    requiresApiKey: true,
  ),
  serper(
    id: 'serper',
    displayName: 'Serper (Google)',
    weight: 1.35,
    isDirect: false,
    preferDirectUrl: true,
    requiresApiKey: true,
  ),
  tavily(
    id: 'tavily',
    displayName: 'Tavily',
    weight: 1.3,
    isDirect: false,
    preferDirectUrl: true,
    requiresApiKey: true,
  ),
  brave(
    id: 'brave',
    displayName: 'Brave Search',
    weight: 1.25,
    isDirect: false,
    preferDirectUrl: true,
    requiresApiKey: true,
  ),
  exa(
    id: 'exa',
    displayName: 'Exa',
    weight: 1.25,
    isDirect: false,
    preferDirectUrl: true,
    requiresApiKey: true,
  ),
  bocha(
    id: 'bocha',
    displayName: '博查 (Bocha)',
    weight: 1.25,
    isDirect: false,
    preferDirectUrl: true,
    requiresApiKey: true,
  ),
  keenable(
    id: 'keenable',
    displayName: 'Keenable',
    weight: 1.25,
    isDirect: false,
    preferDirectUrl: true,
    requiresApiKey: true,
  ),
  searxng(
    id: 'searxng',
    displayName: 'SearXNG',
    weight: 1.25,
    isDirect: false,
    preferDirectUrl: true,
    requiresApiKey: false,
  );

  const WebSearchEngineType({
    required this.id,
    required this.displayName,
    required this.weight,
    required this.isDirect,
    required this.preferDirectUrl,
    required this.requiresApiKey,
  });

  final String id;
  final String displayName;
  final double weight;
  final bool isDirect;
  final bool preferDirectUrl;
  final bool requiresApiKey;

  static List<WebSearchEngineType> get directEngines =>
      values.where((e) => e.isDirect).toList(growable: false);

  static List<WebSearchEngineType> get apiEngines =>
      values.where((e) => !e.isDirect).toList(growable: false);

  static WebSearchEngineType? fromId(String? id) {
    if (id == null || id.isEmpty) return null;
    final normalized = id.trim().toLowerCase();
    for (final value in values) {
      if (value.id == normalized) return value;
    }
    return null;
  }
}

/// 网页搜索多引擎配置（支持自由启停直连引擎与配置第三方/自建搜索接口）。
class WebSearchConfig {
  const WebSearchConfig({
    this.enabledEngines = defaultEnabledEngines,
    this.apiKeys = const {},
    this.googleCseCx = '',
    this.searxngBaseUrl = '',
  });

  static const Set<WebSearchEngineType> defaultEnabledEngines = {
    WebSearchEngineType.bing,
    WebSearchEngineType.baidu,
  };

  static const WebSearchConfig defaults = WebSearchConfig();

  final Set<WebSearchEngineType> enabledEngines;
  final Map<String, String> apiKeys;
  final String googleCseCx;
  final String searxngBaseUrl;

  String apiKeyFor(WebSearchEngineType engine) =>
      (apiKeys[engine.id] ?? '').trim();

  bool isEngineEnabled(WebSearchEngineType engine) =>
      enabledEngines.contains(engine);

  /// 校验指定引擎的必填配置项是否完备（直连引擎始终返回 true）。
  bool isEngineConfigured(WebSearchEngineType engine) {
    if (engine.isDirect) return true;
    switch (engine) {
      case WebSearchEngineType.googleCse:
        return apiKeyFor(engine).isNotEmpty && googleCseCx.trim().isNotEmpty;
      case WebSearchEngineType.searxng:
        return isValidSearxngBaseUrl(searxngBaseUrl);
      case WebSearchEngineType.serper:
      case WebSearchEngineType.tavily:
      case WebSearchEngineType.brave:
      case WebSearchEngineType.exa:
      case WebSearchEngineType.bocha:
      case WebSearchEngineType.keenable:
        return apiKeyFor(engine).isNotEmpty;
      case WebSearchEngineType.bing:
      case WebSearchEngineType.baidu:
      case WebSearchEngineType.duckduckgo:
      case WebSearchEngineType.yahoo:
      case WebSearchEngineType.sogou:
      case WebSearchEngineType.wikipedia:
        return true;
    }
  }

  /// 当前已启用且配置完备、实际会参与并发检索的引擎列表（按枚举稳定顺序）。
  List<WebSearchEngineType> get effectiveEnabledEngines {
    return [
      for (final engine in WebSearchEngineType.values)
        if (enabledEngines.contains(engine) && isEngineConfigured(engine))
          engine,
    ];
  }

  /// 校验用户配置的 SearXNG 实例 URL（允许 http/https，支持本地或局域网自建实例，禁止内嵌凭据）。
  static bool isValidSearxngBaseUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return false;
    }
    return true;
  }

  WebSearchConfig copyWith({
    Set<WebSearchEngineType>? enabledEngines,
    Map<String, String>? apiKeys,
    String? googleCseCx,
    String? searxngBaseUrl,
  }) {
    return WebSearchConfig(
      enabledEngines: enabledEngines ?? this.enabledEngines,
      apiKeys: apiKeys ?? this.apiKeys,
      googleCseCx: googleCseCx ?? this.googleCseCx,
      searxngBaseUrl: searxngBaseUrl ?? this.searxngBaseUrl,
    );
  }

  /// 序列化为 JSON（[includeSecrets] 为 false 时脱敏，仅用于 SharedPreferences）。
  Map<String, dynamic> toJson({bool includeSecrets = true}) {
    final sanitizedKeys = <String, String>{};
    if (includeSecrets) {
      for (final entry in apiKeys.entries) {
        final trimmed = entry.value.trim();
        if (trimmed.isNotEmpty) {
          sanitizedKeys[entry.key] = trimmed;
        }
      }
    }
    return {
      'enabledEngines': [
        for (final engine in WebSearchEngineType.values)
          if (enabledEngines.contains(engine)) engine.id,
      ],
      if (googleCseCx.trim().isNotEmpty) 'googleCseCx': googleCseCx.trim(),
      if (searxngBaseUrl.trim().isNotEmpty)
        'searxngBaseUrl': searxngBaseUrl.trim(),
      if (includeSecrets && sanitizedKeys.isNotEmpty) 'apiKeys': sanitizedKeys,
    };
  }

  String toJsonString({bool includeSecrets = true}) =>
      jsonEncode(toJson(includeSecrets: includeSecrets));

  factory WebSearchConfig.fromJson(
    Map<String, dynamic> json, {
    Map<String, String>? secureApiKeys,
  }) {
    final rawEngines = json['enabledEngines'];
    final enabled = <WebSearchEngineType>{};
    if (rawEngines is List) {
      for (final item in rawEngines) {
        final engine = WebSearchEngineType.fromId(item?.toString());
        if (engine != null) {
          enabled.add(engine);
        }
      }
    } else {
      enabled.addAll(defaultEnabledEngines);
    }

    final mergedKeys = <String, String>{};
    final rawKeys = json['apiKeys'];
    if (rawKeys is Map) {
      for (final entry in rawKeys.entries) {
        final id = entry.key.toString().trim().toLowerCase();
        final value = entry.value?.toString().trim() ?? '';
        if (id.isNotEmpty && value.isNotEmpty) {
          mergedKeys[id] = value;
        }
      }
    }
    if (secureApiKeys != null) {
      for (final entry in secureApiKeys.entries) {
        final id = entry.key.trim().toLowerCase();
        final value = entry.value.trim();
        if (id.isNotEmpty && value.isNotEmpty) {
          mergedKeys[id] = value;
        }
      }
    }

    return WebSearchConfig(
      enabledEngines: Set<WebSearchEngineType>.unmodifiable(enabled),
      apiKeys: Map<String, String>.unmodifiable(mergedKeys),
      googleCseCx: json['googleCseCx']?.toString().trim() ?? '',
      searxngBaseUrl: json['searxngBaseUrl']?.toString().trim() ?? '',
    );
  }

  static WebSearchConfig fromJsonString(
    String? raw, {
    Map<String, String>? secureApiKeys,
  }) {
    if (raw == null || raw.trim().isEmpty) {
      if (secureApiKeys == null || secureApiKeys.isEmpty) {
        return defaults;
      }
      return defaults.copyWith(
        apiKeys: Map<String, String>.unmodifiable(secureApiKeys),
      );
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return WebSearchConfig.fromJson(
          decoded.cast<String, dynamic>(),
          secureApiKeys: secureApiKeys,
        );
      }
    } catch (_) {
      // 损坏配置回退至默认引擎组合。
    }
    return defaults;
  }
}
