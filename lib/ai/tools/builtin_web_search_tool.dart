import 'package:http/http.dart' as http;

import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';
import 'local_web_search_client.dart';

export 'local_web_parser.dart'
    show ExtractedWebPage, LocalSearchHit, LocalWebParser;
export 'local_web_search_client.dart'
    show LocalWebSearchClient, LocalWebSearchException;
export 'web_search_config.dart' show WebSearchConfig, WebSearchEngineType;

/// 内置本地联网搜索工具（支持可配置多搜索引擎并发检索与 RRF 融合）。
class BuiltInWebSearchTool implements CancellableToolExecutor {
  BuiltInWebSearchTool({
    this.enabled = true,
    http.Client? client,
    LocalWebSearchClient? searchClient,
  }) : _ownsSearchClient = searchClient == null,
       _client = searchClient ?? LocalWebSearchClient(client: client);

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
        'Search the live web across configured search engines with RRF '
        'ranking. Returns compact plain-text ranked results (title, URL, and '
        'snippet). Use builtin__web_fetch afterwards to read the full text of '
        'a specific result URL.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'query': {
          'type': 'string',
          'description':
              'Search keywords (1-128 Unicode characters, non-blank).',
        },
        'count': {
          'type': 'integer',
          'description':
              'Optional number of results to return (1-8, default 8).',
        },
      },
      'required': ['query'],
    },
  );

  final bool enabled;
  final LocalWebSearchClient _client;

  @override
  List<AIToolDefinition> get tools => enabled ? const [definition] : const [];

  @override
  Future<AIToolResult> execute(AIToolCall call) {
    return executeCancellable(call);
  }

  @override
  Future<AIToolResult> executeCancellable(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    final query = call.arguments['query']?.toString() ?? '';
    final rawCount = call.arguments['count'];
    final count = (rawCount is num && rawCount.isFinite)
        ? rawCount.toInt()
        : (int.tryParse(rawCount?.toString() ?? '') ??
              LocalWebSearchClient.defaultSearchCount);

    try {
      final result = await _client.search(
        query: query,
        count: count,
        cancellationToken: cancellationToken,
      );
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: result.formattedText,
      );
    } on LocalWebSearchException catch (e) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: e.message,
        isError: true,
      );
    }
  }
}

/// 内置本地网页正文抓取工具（纯 Dart 抓取 + 自动重定向 + 四步法清洗，无需 API Key）。
class BuiltInWebFetchTool implements CancellableToolExecutor {
  BuiltInWebFetchTool({
    this.enabled = true,
    http.Client? client,
    LocalWebSearchClient? searchClient,
  }) : _ownsSearchClient = searchClient == null,
       _client = searchClient ?? LocalWebSearchClient(client: client);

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
        'Fetch a single HTTP or HTTPS web page locally (following redirects '
        'including Baidu redirect links) and extract its clean plain-text '
        'title and main body. If a page cannot be read due to JS rendering or '
        'anti-bot checks, try another link from the search results.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'url': {
          'type': 'string',
          'description':
              'HTTP or HTTPS web page URL to fetch (1-8192 characters, public '
              'host, no embedded credentials).',
        },
      },
      'required': ['url'],
    },
  );

  final bool enabled;
  final LocalWebSearchClient _client;

  @override
  List<AIToolDefinition> get tools => enabled ? const [definition] : const [];

  @override
  Future<AIToolResult> execute(AIToolCall call) {
    return executeCancellable(call);
  }

  @override
  Future<AIToolResult> executeCancellable(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    final url = call.arguments['url']?.toString() ?? '';
    try {
      final result = await _client.fetch(
        url: url,
        cancellationToken: cancellationToken,
      );
      final buffer = StringBuffer();
      if (result.title.isNotEmpty) {
        buffer.writeln('标题: ${result.title}');
      }
      buffer.writeln('链接: ${result.finalUrl}');
      buffer.writeln();
      buffer.write(result.content);
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: buffer.toString(),
      );
    } on LocalWebSearchException catch (e) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: e.message,
        isError: true,
      );
    }
  }
}
