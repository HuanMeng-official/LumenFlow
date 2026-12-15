import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';

/// DeepSeek 官方网页搜索与抓取客户端（`POST /v1/tools/search` 与 `POST /v1/tools/fetch`）。
class DeepSeekSearchClient {
  DeepSeekSearchClient({
    required this.apiKey,
    http.Client? client,
    this.baseUrl = defaultBaseUrl,
    this.timeout = const Duration(seconds: 25),
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  static const String defaultBaseUrl = 'https://api.deepseek.com';
  static const int maxQueryLength = 128;
  static const int maxUrlLength = 8192;
  static const int defaultSearchCount = 8;
  static const int maxSearchCount = 50;
  static const int maxInlineContentChars = 12000;
  static const int maxFetchedContentChars = 24000;

  final String apiKey;
  final String baseUrl;
  final Duration timeout;
  final http.Client _client;
  final bool _ownsClient;

  Uri _endpoint(String path) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$normalizedBase$path');
  }

  Map<String, String> get _headers => {
        'Authorization': 'Bearer ${apiKey.trim()}',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<Map<String, dynamic>> search({
    required String query,
    int count = defaultSearchCount,
    String? oriQuestion,
    String? localization,
    bool needContent = false,
  }) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      throw const DeepSeekSearchException('Search query must not be empty.');
    }
    if (trimmedQuery.runes.length > maxQueryLength) {
      throw const DeepSeekSearchException(
        'Search query must be 128 characters or fewer.',
      );
    }
    if (apiKey.trim().isEmpty) {
      throw const DeepSeekSearchException(
        'DeepSeek API key is not configured for web search.',
      );
    }

    final clampedCount = count.clamp(1, maxSearchCount);
    final body = <String, dynamic>{
      'query': trimmedQuery,
      'count': clampedCount,
      'need_content': needContent,
    };

    final trimmedOri = oriQuestion?.trim();
    if (trimmedOri != null && trimmedOri.isNotEmpty) {
      body['ori_question'] = _truncateRunes(trimmedOri, maxQueryLength);
    }

    final trimmedLoc = localization?.trim();
    if (trimmedLoc != null && trimmedLoc.isNotEmpty) {
      body['localization'] = trimmedLoc;
    }

    final decoded = await _postJson('/v1/tools/search', body);
    final rawResults = decoded['results'];
    final results = <Map<String, dynamic>>[];

    if (rawResults is List) {
      for (final item in rawResults) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final entry = <String, dynamic>{
          'title': (map['title'] ?? '').toString(),
          'url': (map['url'] ?? '').toString(),
          'snippet': (map['snippet'] ?? '').toString(),
          'summary': (map['summary'] ?? '').toString(),
          if (map['rerank_score'] is num)
            'rerank_score': (map['rerank_score'] as num).toDouble(),
        };
        if (needContent) {
          final content = (map['content'] ?? '').toString();
          if (content.length > maxInlineContentChars) {
            entry['content'] = content.substring(0, maxInlineContentChars);
            entry['content_truncated'] = true;
            entry['content_total_chars'] = content.length;
          } else {
            entry['content'] = content;
          }
        }
        results.add(entry);
      }
    }

    return <String, dynamic>{
      'query': trimmedQuery,
      'count': results.length,
      'results': results,
    };
  }

  Future<Map<String, dynamic>> fetch({required String url}) async {
    final trimmedUrl = url.trim();
    final validationError = validateFetchUrl(trimmedUrl);
    if (validationError != null) {
      throw DeepSeekSearchException(validationError);
    }
    if (apiKey.trim().isEmpty) {
      throw const DeepSeekSearchException(
        'DeepSeek API key is not configured for web fetch.',
      );
    }

    final decoded = await _postJson(
      '/v1/tools/fetch',
      <String, dynamic>{'url': trimmedUrl},
      isFetch: true,
    );

    final title = (decoded['title'] ?? '').toString();
    final content = (decoded['content'] ?? '').toString();
    final truncated = content.length > maxFetchedContentChars;

    return <String, dynamic>{
      'url': trimmedUrl,
      'title': title,
      'content':
          truncated ? content.substring(0, maxFetchedContentChars) : content,
      'truncated': truncated,
      if (truncated) 'total_chars': content.length,
    };
  }

  /// 校验 `url` 是否满足 DeepSeek Fetch API 约束（HTTP/HTTPS、含主机名、无凭据、≤8192 字符）。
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
    return null;
  }

  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> body, {
    bool isFetch = false,
  }) async {
    http.Response response;
    try {
      response = await _client
          .post(
            _endpoint(path),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw DeepSeekSearchException(
        'DeepSeek ${isFetch ? 'fetch' : 'search'} request timed out after ${timeout.inSeconds}s.',
      );
    } catch (e) {
      throw DeepSeekSearchException(
        'Network error calling DeepSeek ${isFetch ? 'fetch' : 'search'} API: $e',
      );
    }

    final text = utf8.decode(response.bodyBytes, allowMalformed: true);
    final status = response.statusCode;
    if (status < 200 || status >= 300) {
      throw DeepSeekSearchException(
        _formatHttpError(status, text, isFetch: isFetch),
        statusCode: status,
      );
    }

    try {
      final parsed = jsonDecode(text);
      if (parsed is Map<String, dynamic>) {
        return parsed;
      }
      throw const DeepSeekSearchException(
        'DeepSeek API returned a non-object JSON payload.',
      );
    } on FormatException {
      throw const DeepSeekSearchException(
        'DeepSeek API returned malformed JSON.',
      );
    }
  }

  String _formatHttpError(
    int status,
    String body, {
    required bool isFetch,
  }) {
    String? detail;
    try {
      final parsed = jsonDecode(body);
      if (parsed is Map) {
        final err = parsed['error'];
        if (err is Map && err['message'] != null) {
          detail = err['message'].toString();
        } else if (parsed['message'] != null) {
          detail = parsed['message'].toString();
        } else if (parsed['detail'] != null) {
          detail = parsed['detail'].toString();
        }
      }
    } catch (_) {
      // Ignore non-JSON error body.
    }

    final suffix = (detail != null && detail.trim().isNotEmpty)
        ? ' (${detail.trim()})'
        : '';

    switch (status) {
      case 401:
        return 'Invalid or unauthorized DeepSeek API key (HTTP 401)$suffix.';
      case 402:
        return 'Insufficient DeepSeek API account balance (HTTP 402)$suffix.';
      case 403:
        return isFetch
            ? 'Target URL or API access rejected (HTTP 403)$suffix.'
            : 'DeepSeek API access forbidden (HTTP 403)$suffix.';
      case 404:
        return isFetch
            ? 'Target URL could not be fetched or has no extractable content (HTTP 404)$suffix.'
            : 'DeepSeek search endpoint not found (HTTP 404)$suffix.';
      case 422:
        return 'Invalid request parameters for DeepSeek ${isFetch ? 'fetch' : 'search'} (HTTP 422)$suffix.';
      case 429:
        return 'DeepSeek API rate limit exceeded (HTTP 429)$suffix.';
      default:
        return 'DeepSeek ${isFetch ? 'fetch' : 'search'} API failed with HTTP $status$suffix.';
    }
  }

  static String _truncateRunes(String input, int maxRunes) {
    final runes = input.runes;
    if (runes.length <= maxRunes) return input;
    return String.fromCharCodes(runes.take(maxRunes));
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}

class DeepSeekSearchException implements Exception {
  const DeepSeekSearchException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// 内置联网搜索工具（基于 DeepSeek `POST /v1/tools/search`）。
class BuiltInWebSearchTool implements AIToolExecutor {
  BuiltInWebSearchTool({
    required String apiKey,
    this.enabled = true,
    http.Client? client,
    DeepSeekSearchClient? searchClient,
    String baseUrl = DeepSeekSearchClient.defaultBaseUrl,
  }) : _ownsSearchClient = searchClient == null,
       _client =
           searchClient ??
           DeepSeekSearchClient(
             apiKey: apiKey,
             client: client,
             baseUrl: baseUrl,
           );

  final bool _ownsSearchClient;

  void close() {
    if (_ownsSearchClient) {
      _client.close();
    }
  }

  static const String toolName = 'builtin__web_search';

  static const AIToolDefinition definition = AIToolDefinition(
    name: toolName,
    description:
        'Search the live web using DeepSeek Search API. Returns ranked web '
        'results with title, URL, snippet, and LLM-friendly summary. Use '
        'builtin__web_fetch afterwards if you need the full Markdown content '
        'of a specific URL.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'query': {
          'type': 'string',
          'description':
              'Search query (1-128 Unicode characters, non-blank). Supports '
              'operators such as site:, -site:, and "exact phrase".',
        },
        'count': {
          'type': 'integer',
          'description':
              'Optional number of results to return (1-50, default 8).',
        },
        'ori_question': {
          'type': 'string',
          'description':
              'Optional original user question (up to 128 characters) to '
              'improve search intent understanding.',
        },
        'need_content': {
          'type': 'boolean',
          'description':
              'Optional: set true only if you need full Markdown page content '
              'included inline with search results (default false).',
        },
      },
      'required': ['query'],
    },
  );

  final bool enabled;
  final DeepSeekSearchClient _client;

  @override
  List<AIToolDefinition> get tools =>
      enabled && _client.apiKey.trim().isNotEmpty
          ? const [definition]
          : const [];

  @override
  Future<AIToolResult> execute(AIToolCall call) async {
    final query = call.arguments['query']?.toString() ?? '';
    final rawCount = call.arguments['count'];
    final count = (rawCount is num && rawCount.isFinite)
        ? rawCount.toInt()
        : (int.tryParse(rawCount?.toString() ?? '') ??
            DeepSeekSearchClient.defaultSearchCount);
    final oriQuestion = call.arguments['ori_question']?.toString();
    final rawNeedContent = call.arguments['need_content'];
    final needContent = rawNeedContent is bool
        ? rawNeedContent
        : rawNeedContent?.toString().toLowerCase() == 'true';

    try {
      final result = await _client.search(
        query: query,
        count: count,
        oriQuestion: oriQuestion,
        needContent: needContent,
      );
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode(result),
      );
    } on DeepSeekSearchException catch (e) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: e.message,
        isError: true,
      );
    }
  }
}

/// 内置网页正文抓取工具（基于 DeepSeek `POST /v1/tools/fetch`）。
class BuiltInWebFetchTool implements AIToolExecutor {
  BuiltInWebFetchTool({
    required String apiKey,
    this.enabled = true,
    http.Client? client,
    DeepSeekSearchClient? searchClient,
    String baseUrl = DeepSeekSearchClient.defaultBaseUrl,
  }) : _ownsSearchClient = searchClient == null,
       _client =
           searchClient ??
           DeepSeekSearchClient(
             apiKey: apiKey,
             client: client,
             baseUrl: baseUrl,
           );

  final bool _ownsSearchClient;

  void close() {
    if (_ownsSearchClient) {
      _client.close();
    }
  }

  static const String toolName = 'builtin__web_fetch';

  static const AIToolDefinition definition = AIToolDefinition(
    name: toolName,
    description:
        'Fetch a single web page URL using DeepSeek Fetch API and extract its '
        'title and clean Markdown body content.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'url': {
          'type': 'string',
          'description':
              'HTTP or HTTPS web page URL to fetch (1-8192 characters, must '
              'include a host and must not contain embedded credentials).',
        },
      },
      'required': ['url'],
    },
  );

  final bool enabled;
  final DeepSeekSearchClient _client;

  @override
  List<AIToolDefinition> get tools =>
      enabled && _client.apiKey.trim().isNotEmpty
          ? const [definition]
          : const [];

  @override
  Future<AIToolResult> execute(AIToolCall call) async {
    final url = call.arguments['url']?.toString() ?? '';
    try {
      final result = await _client.fetch(url: url);
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode(result),
      );
    } on DeepSeekSearchException catch (e) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: e.message,
        isError: true,
      );
    }
  }
}
