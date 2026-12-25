import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/token_usage.dart';
import '../contracts/ai_content_part.dart';
import '../contracts/ai_error.dart';
import '../contracts/ai_message.dart';
import '../contracts/ai_request.dart';
import '../contracts/ai_stream_event.dart';
import '../contracts/ai_tool.dart';
import '../contracts/cancellation_token.dart';
import '../transport/http_stream_utils.dart';
import '../transport/sse_decoder.dart';
import 'chat_completions_tool_provider.dart'
    show
        AIStreamingProvider,
        ResettableStreamingProvider,
        ToolChoiceNoneRequiresToolsProvider;

class _ToolCallBuilder {
  String? id;
  String name = '';
  final StringBuffer arguments = StringBuffer();

  /// True once an input_json_delta has been applied. A non-empty input on
  /// content_block_start is a complete JSON object; if deltas follow, they
  /// replace it instead of being appended to it.
  bool streamingArguments = false;
}

class _ClaudeUsageAccumulator {
  int _inputTokens = 0;
  int _cacheCreationInputTokens = 0;
  int _cacheReadInputTokens = 0;
  int _outputTokens = 0;
  bool _hasData = false;

  void merge(Object? raw) {
    if (raw is! Map) return;
    final input = _asNonNegativeInt(raw['input_tokens']);
    final cacheCreation = _asNonNegativeInt(raw['cache_creation_input_tokens']);
    final cacheRead = _asNonNegativeInt(raw['cache_read_input_tokens']);
    final output = _asNonNegativeInt(raw['output_tokens']);

    if (input != null) {
      _inputTokens = input;
      _hasData = true;
    }
    if (cacheCreation != null) {
      _cacheCreationInputTokens = cacheCreation;
      _hasData = true;
    }
    if (cacheRead != null) {
      _cacheReadInputTokens = cacheRead;
      _hasData = true;
    }
    if (output != null) {
      _outputTokens = output;
      _hasData = true;
    }
  }

  TokenUsage? build() {
    if (!_hasData) return null;
    final totalInput =
        _inputTokens + _cacheCreationInputTokens + _cacheReadInputTokens;
    final total = totalInput + _outputTokens;
    if (total <= 0) return null;
    return TokenUsage(
      promptTokens: totalInput,
      completionTokens: _outputTokens,
      totalTokens: total,
      cachedTokens: _cacheReadInputTokens > 0 ? _cacheReadInputTokens : null,
    );
  }

  static int? _asNonNegativeInt(Object? value) {
    if (value is int) return value >= 0 ? value : null;
    if (value is num) {
      final rounded = value.round();
      return rounded >= 0 ? rounded : null;
    }
    return null;
  }
}

/// Streams an Anthropic Messages request with client tools.
class ClaudeToolProvider
    implements
        AIStreamingProvider,
        ResettableStreamingProvider,
        ToolChoiceNoneRequiresToolsProvider {
  static const String defaultAnthropicVersion = '2026-10-21';

  ClaudeToolProvider({
    http.Client Function()? clientFactory,
    this.connectionTimeout = const Duration(seconds: 30),
    this.streamingTimeout = const Duration(minutes: 5),
    this.retryBaseDelay = const Duration(seconds: 1),
    this.maxRetries = 3,
    this.anthropicVersion = defaultAnthropicVersion,
  }) : _clientFactory = clientFactory ?? http.Client.new;

  final http.Client Function() _clientFactory;
  final Duration connectionTimeout;
  final Duration streamingTimeout;
  final Duration retryBaseDelay;
  final int maxRetries;
  final String anthropicVersion;

  /*
   * Raw assistant content blocks from the previous response. Thinking blocks
   * carry signatures and must be sent back unchanged during tool use.
   * Preserves signed thinking / redacted_thinking blocks keyed by the
   * first tool_use id of each assistant turn so retries and multi-round tool
   * loops replay them unchanged.
   */
  final Map<String, List<Map<String, dynamic>>> _assistantBlocksByFirstCallId =
      {};

  void _recordAssistantBlocks(
    List<AIToolCall> calls,
    Map<int, Map<String, dynamic>> blocks,
  ) {
    if (calls.isEmpty) return;
    final built = _buildAssistantBlocks(blocks);
    if (built != null && built.isNotEmpty) {
      _assistantBlocksByFirstCallId[calls.first.id] = built;
    }
  }

  @override
  void resetState() {
    _assistantBlocksByFirstCallId.clear();
  }

  @override
  Stream<AIStreamEvent> stream(AIRequest request) async* {
    request.cancellationToken?.throwIfCancelled();

    for (var attempt = 0; ; attempt++) {
      request.cancellationToken?.throwIfCancelled();

      final client = _clientFactory();
      final removeClientCancel = request.cancellationToken?.addListener(
        client.close,
      );
      final decoder = SseDecoder();
      final blocks = <int, Map<String, dynamic>>{};
      final builders = <int, _ToolCallBuilder>{};
      final answer = StringBuffer();
        final reasoning = StringBuffer();
        final usageAcc = _ClaudeUsageAccumulator();
        var sawTerminal = false;
        var hasYielded = false;

        try {
          final response = await _sendOnce(client, request);
          final contentType =
              (response.headers['content-type'] ??
                      response.headers['Content-Type'] ??
                      '')
                  .toLowerCase();

          if (contentType.contains('application/json')) {
            final body = await readBoundedUtf8Stream(
              response.stream,
              timeout: streamingTimeout,
              token: request.cancellationToken,
            );
            await for (final event in _parseNonStreamingBody(body)) {
              hasYielded = true;
              yield event;
            }
            return;
          }

          if (contentType.isNotEmpty &&
              !contentType.contains('text/event-stream')) {
            drainAndIgnore(response.stream);
            throw AIError(
              type: AIErrorType.invalidResponse,
              message: 'Unexpected response content type: $contentType',
            );
          }

          final iterator = StreamIterator<String>(
            response.stream
                .timeout(streamingTimeout)
                .transform(const Utf8Decoder(allowMalformed: true)),
          );
          final removeStreamCancel = request.cancellationToken?.addListener(() {
            unawaited(iterator.cancel().catchError((Object _) {}));
          });

          try {
            while (await iterator.moveNext()) {
              request.cancellationToken?.throwIfCancelled();

              for (final event in decoder.add(iterator.current)) {
                final data = event.data.trim();
                if (data.isEmpty) continue;

                if (data == '[DONE]') {
                  sawTerminal = true;
                  final calls = _buildToolCalls(builders, blocks);
                  _recordAssistantBlocks(calls, blocks);
                  if (calls.isNotEmpty) {
                    hasYielded = true;
                    yield AIToolCallsComplete(calls);
                  }
                  final usage = usageAcc.build();
                  if (usage != null) {
                    hasYielded = true;
                    yield AIUsageEvent(usage);
                  }
                  return;
                }

                final parsed = _parseEvent(
                  data,
                  event.event,
                  blocks,
                  builders,
                  answer,
                  reasoning,
                  usageAcc,
                );
                for (final parsedEvent in parsed.events) {
                  hasYielded = true;
                  yield parsedEvent;
                }
                if (parsed.terminal) {
                  sawTerminal = true;
                  final calls = _buildToolCalls(builders, blocks);
                  _recordAssistantBlocks(calls, blocks);
                  if (calls.isNotEmpty) {
                    hasYielded = true;
                    yield AIToolCallsComplete(calls);
                  }
                  final usage = usageAcc.build();
                  if (usage != null) {
                    hasYielded = true;
                    yield AIUsageEvent(usage);
                  }
                  return;
                }
              }
            }

            request.cancellationToken?.throwIfCancelled();
            for (final event in decoder.flush()) {
              final data = event.data.trim();
              if (data.isEmpty) continue;

              if (data == '[DONE]') {
                sawTerminal = true;
                continue;
              }

              final parsed = _parseEvent(
                data,
                event.event,
                blocks,
                builders,
                answer,
                reasoning,
                usageAcc,
              );
              for (final parsedEvent in parsed.events) {
                hasYielded = true;
                yield parsedEvent;
              }
              if (parsed.terminal) {
                sawTerminal = true;
              }
            }

            if (!sawTerminal) {
              throw const AIError(
                type: AIErrorType.invalidResponse,
                message: 'Stream ended before completion',
              );
            }

            final calls = _buildToolCalls(builders, blocks);
            _recordAssistantBlocks(calls, blocks);
            if (calls.isNotEmpty) {
              hasYielded = true;
              yield AIToolCallsComplete(calls);
            }
            final usage = usageAcc.build();
            if (usage != null) {
              hasYielded = true;
              yield AIUsageEvent(usage);
            }
            return;
          } finally {
            removeStreamCancel?.call();
            await iterator.cancel();
          }
        } catch (error) {
          final aiError = _normalizeStreamError(error);
          if (!hasYielded && aiError.isRetryable && attempt < maxRetries) {
            await _waitRetryDelay(attempt, request.cancellationToken);
            continue;
          }
          throw aiError;
        } finally {
          removeClientCancel?.call();
          client.close();
        }
    }
  }

  AIError _normalizeStreamError(Object error) {
    if (error is AIError) return error;
    if (error is TimeoutException) {
      return AIError(
        type: AIErrorType.timeout,
        message: error.message ?? 'Streaming timed out',
        cause: error,
      );
    }
    if (error is SocketException) {
      return AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    }
    if (error is HttpException) {
      return AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    }
    if (error is TlsException && error is! CertificateException) {
      return AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    }
    if (error is http.ClientException) {
      return AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    }
    if (error is FormatException) {
      return AIError(
        type: AIErrorType.invalidResponse,
        message: error.message,
        cause: error,
      );
    }
    if (error is TypeError) {
      return AIError(
        type: AIErrorType.invalidResponse,
        message: error.toString(),
        cause: error,
      );
    }
    return AIError(
      type: AIErrorType.invalidResponse,
      message: error.toString(),
      cause: error,
    );
  }

  ({List<AIStreamEvent> events, bool terminal}) _parseEvent(
    String data,
    String? eventName,
    Map<int, Map<String, dynamic>> blocks,
    Map<int, _ToolCallBuilder> builders,
    StringBuffer answer,
    StringBuffer reasoning,
    _ClaudeUsageAccumulator usageAcc,
  ) {
    dynamic json;
    try {
      json = jsonDecode(data);
    } catch (_) {
      return (events: const [], terminal: false);
    }
    if (json is! Map) {
      return (events: const [], terminal: false);
    }

    final map = json.cast<String, dynamic>();
    final type = map['type']?.toString() ?? eventName;

    switch (type) {
      case 'error':
        throw _errorFromPayload(map['error'] ?? map);
      case 'content_block_start':
        final index = (map['index'] as num?)?.toInt() ?? blocks.length;
        final rawBlock = map['content_block'];
        if (rawBlock is Map) {
          final block = rawBlock.cast<String, dynamic>();
          blocks[index] = block;
          if (block['type'] == 'tool_use') {
            final builder = builders.putIfAbsent(index, _ToolCallBuilder.new);
            final id = block['id'];
            if (id is String && id.isNotEmpty) builder.id = id;
            final name = block['name'];
            if (name is String && name.isNotEmpty) builder.name = name;
            final input = block['input'];
            if (input is Map && input.isNotEmpty) {
              builder.arguments.write(jsonEncode(input));
            }
          }
        }
        return (events: const [], terminal: false);
      case 'content_block_delta':
        final index = (map['index'] as num?)?.toInt() ?? 0;
        final delta = map['delta'];
        if (delta is! Map) {
          return (events: const [], terminal: false);
        }
        final deltaMap = delta.cast<String, dynamic>();
        final block = blocks.putIfAbsent(
          index,
          () => <String, dynamic>{'type': 'text', 'text': ''},
        );
        final events = <AIStreamEvent>[];

        switch (deltaMap['type']) {
          case 'text_delta':
            final text = deltaMap['text'];
            if (text is String && text.isNotEmpty) {
              _appendBlockBuffer(block, 'text', text);
              answer.write(text);
              events.add(AIAnswerDelta(text));
            }
          case 'thinking_delta':
            final thinking = deltaMap['thinking'];
            if (thinking is String && thinking.isNotEmpty) {
              _appendBlockBuffer(block, 'thinking', thinking);
              reasoning.write(thinking);
              events.add(AIReasoningDelta(thinking));
            }
          case 'signature_delta':
            final signature = deltaMap['signature'];
            if (signature is String && signature.isNotEmpty) {
              _appendBlockBuffer(block, 'signature', signature);
            }
          case 'input_json_delta':
            final partial = deltaMap['partial_json'];
            if (partial is String) {
              final builder = builders.putIfAbsent(
                index,
                _ToolCallBuilder.new,
              );
              if (!builder.streamingArguments) {
                /*
                 * Drop a complete input object from content_block_start;
                 * appending deltas to it would produce invalid JSON.
                 */
                builder.arguments.clear();
                builder.streamingArguments = true;
              }
              builder.arguments.write(partial);
            }
        }

        return (events: events, terminal: false);
      case 'content_block_stop':
        final index = (map['index'] as num?)?.toInt() ?? 0;
        final builder = builders[index];
        final block = blocks[index];
        if (builder != null && block != null) {
          final arguments = builder.arguments.toString();
          if (arguments.trim().isNotEmpty) {
            try {
              final parsed = jsonDecode(arguments);
              if (parsed is Map) {
                block['input'] = parsed;
              }
            } catch (_) {
              // Keep the original input; execution will report the error.
            }
          }
        }
        return (events: const [], terminal: false);
      case 'message_stop':
        return (events: const [], terminal: true);
      case 'message_start':
        final message = map['message'];
        if (message is Map) {
          usageAcc.merge(message['usage']);
          _logCacheUsage(message['usage']);
        }
        return (events: const [], terminal: false);
      case 'message_delta':
        usageAcc.merge(map['usage']);
        _logCacheUsage(map['usage']);
        return (events: const [], terminal: false);
      case 'ping':
      default:
        return (events: const [], terminal: false);
    }
  }

  void _logCacheUsage(Object? usage) {
    if (!kDebugMode || usage is! Map) return;
    debugPrint(
      'Claude usage: input=${usage['input_tokens']} '
      'cache_write=${usage['cache_creation_input_tokens']} '
      'cache_read=${usage['cache_read_input_tokens']}',
    );
  }

  Stream<AIStreamEvent> _parseNonStreamingBody(String body) async* {
    dynamic json;
    try {
      json = jsonDecode(body);
    } catch (error) {
      throw AIError(
        type: AIErrorType.invalidResponse,
        message: 'Invalid JSON response',
        cause: error,
      );
    }

    if (json is! Map) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Invalid JSON response',
      );
    }

    final map = json.cast<String, dynamic>();
    final error = map['error'];
    if (error != null) {
      throw _errorFromPayload(error);
    }

    final content = map['content'];
    if (content is! List) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Response contains no content',
      );
    }

    final blocks = <int, Map<String, dynamic>>{};
    final builders = <int, _ToolCallBuilder>{};
    final answer = StringBuffer();
    final reasoning = StringBuffer();

    for (var index = 0; index < content.length; index++) {
      final raw = content[index];
      if (raw is! Map) continue;
      final block = raw.cast<String, dynamic>();
      blocks[index] = block;

      switch (block['type']) {
        case 'text':
          final text = block['text'];
          if (text is String && text.isNotEmpty) {
            answer.write(text);
          }
        case 'thinking':
          final thinking = block['thinking'];
          if (thinking is String && thinking.isNotEmpty) {
            reasoning.write(thinking);
          }
        case 'tool_use':
          final builder = builders.putIfAbsent(index, _ToolCallBuilder.new);
          final id = block['id'];
          if (id is String && id.isNotEmpty) builder.id = id;
          final name = block['name'];
          if (name is String && name.isNotEmpty) builder.name = name;
          final input = block['input'];
          if (input is Map) {
            builder.arguments.write(jsonEncode(input));
          }
      }
    }

    final calls = _buildToolCalls(builders, blocks);
    _recordAssistantBlocks(calls, blocks);

    if (reasoning.isNotEmpty) {
      yield AIReasoningDelta(reasoning.toString());
    }
    if (answer.isNotEmpty) {
      yield AIAnswerDelta(answer.toString());
    }
    if (calls.isNotEmpty) {
      yield AIToolCallsComplete(calls);
    }
    final usageAcc = _ClaudeUsageAccumulator()..merge(map['usage']);
    final usage = usageAcc.build();
    if (usage != null) {
      yield AIUsageEvent(usage);
    }
  }

  static void _appendBlockBuffer(
    Map<String, dynamic> block,
    String key,
    String delta,
  ) {
    final existing = block[key];
    if (existing is StringBuffer) {
      existing.write(delta);
    } else if (existing is String && existing.isNotEmpty) {
      block[key] = StringBuffer(existing)..write(delta);
    } else {
      block[key] = StringBuffer(delta);
    }
  }

  static Map<String, dynamic> _materializeBlock(Map<String, dynamic> block) {
    final materialized = <String, dynamic>{};
    for (final entry in block.entries) {
      final value = entry.value;
      materialized[entry.key] = value is StringBuffer ? value.toString() : value;
    }
    return materialized;
  }

  List<Map<String, dynamic>>? _buildAssistantBlocks(
    Map<int, Map<String, dynamic>> blocks,
  ) {
    if (blocks.isEmpty) return null;

    final result = <Map<String, dynamic>>[];
    final indexes = blocks.keys.toList()..sort();

    for (final index in indexes) {
      final block = _materializeBlock(blocks[index]!);
      final type = block['type'];
      if (type == 'text') {
        final text = block['text'];
        if (text is String && text.isEmpty) continue;
        result.add(block);
      } else if (type == 'thinking') {
        final thinking = block['thinking'];
        if (thinking is String && thinking.isEmpty) continue;
        result.add(block);
      } else if (type == 'tool_use' || type == 'redacted_thinking') {
        result.add(block);
      }
    }

    return result.isEmpty ? null : result;
  }

  List<AIToolCall> _buildToolCalls(
    Map<int, _ToolCallBuilder> builders,
    Map<int, Map<String, dynamic>> blocks,
  ) {
    final calls = <AIToolCall>[];
    final indexes = builders.keys.toList()..sort();

    for (final index in indexes) {
      final builder = builders[index]!;
      if (builder.name.isEmpty) continue;

      final argumentsJson = builder.arguments.toString();
      if (argumentsJson.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(argumentsJson);
          if (decoded is! Map) {
            throw const FormatException('arguments must be an object');
          }
          blocks[index]?['input'] = decoded;
        } catch (error) {
          throw AIError(
            type: AIErrorType.invalidResponse,
            message: 'Invalid tool call arguments for ${builder.name}',
            cause: error,
          );
        }
      }

      calls.add(
        AIToolCall(
          id: builder.id ?? 'call_$index',
          name: builder.name,
          argumentsJson: argumentsJson,
        ),
      );
    }

    return calls;
  }

  http.Request _buildRequest(AIRequest request) {
    final httpRequest = http.Request('POST', _resolveUrl(request.endpoint))
      ..followRedirects = false;

    httpRequest.headers['Content-Type'] = 'application/json';
    httpRequest.headers['Accept'] = 'text/event-stream, application/json';
    if (request.apiKey.isNotEmpty) {
      httpRequest.headers['X-Api-Key'] = request.apiKey;
    }
    httpRequest.headers['anthropic-version'] = anthropicVersion;
    httpRequest.headers.addAll(request.headers);

    final messages = _buildMessages(request);
    final body = <String, dynamic>{
      'model': request.model,
      'max_tokens': request.maxTokens,
      if (!request.thinkingMode && !_usesAdaptiveThinking(request.model))
        'temperature': request.temperature,
      ..._thinkingFields(request.model, request.thinkingMode, request.maxTokens),
      'messages': messages.messages,
      'stream': true,
      if (messages.system.isNotEmpty)
        'system': [
          {
            'type': 'text',
            'text': messages.system,
            'cache_control': {'type': 'ephemeral'},
          },
        ],
      if (request.tools.isNotEmpty) 'tools': _buildTools(request.tools),
      if (request.tools.isNotEmpty)
        'tool_choice': _toolChoice(request.toolChoice),
    };

    httpRequest.body = jsonEncode(body);
    return httpRequest;
  }

  Map<String, dynamic> _thinkingFields(
    String model,
    bool thinkingMode,
    int maxTokens,
  ) {
    if (_usesAdaptiveThinking(model)) {
      return {
        if (thinkingMode) 'thinking': {'type': 'adaptive'},
        'output_config': {'effort': thinkingMode ? 'high' : 'low'},
      };
    }
    if (!thinkingMode || maxTokens <= 1024) return const {};
    return {
      'thinking': {'type': 'enabled', 'budget_tokens': 1024},
    };
  }

  ({List<Map<String, dynamic>> messages, String system}) _buildMessages(
    AIRequest request,
  ) {
    final messages = <Map<String, dynamic>>[];
    final system = StringBuffer();

    var index = 0;
    while (index < request.messages.length) {
      final message = request.messages[index];

      switch (message.role) {
        case AIMessageRole.system:
          if (system.isNotEmpty) system.write('\n\n');
          system.write(message.content);
          index++;
        case AIMessageRole.user:
          _appendClaudeMessage(
            messages,
            role: 'user',
            blocks: _encodeClaudeUserParts(message),
          );
          index++;
        case AIMessageRole.assistant:
          final firstCallId = message.toolCalls.isEmpty
              ? null
              : message.toolCalls.first.id;
          final savedBlocks = firstCallId == null
              ? null
              : _assistantBlocksByFirstCallId[firstCallId];
          if (message.toolCalls.isEmpty) {
            if (message.content.trim().isNotEmpty) {
              _appendClaudeMessage(
                messages,
                role: 'assistant',
                blocks: [
                  {'type': 'text', 'text': message.content},
                ],
              );
            }
          } else if (savedBlocks != null &&
              _blocksMatch(savedBlocks, message.toolCalls)) {
            _appendClaudeMessage(
              messages,
              role: 'assistant',
              blocks: savedBlocks,
            );
          } else {
            final content = <Map<String, dynamic>>[];
            if (message.content.trim().isNotEmpty) {
              content.add({'type': 'text', 'text': message.content});
            }
            for (final call in message.toolCalls) {
              content.add({
                'type': 'tool_use',
                'id': call.id,
                'name': call.name,
                'input': _decodeArguments(call.argumentsJson),
              });
            }
            _appendClaudeMessage(messages, role: 'assistant', blocks: content);
          }
          index++;
        case AIMessageRole.tool:
          final content = <Map<String, dynamic>>[];
          while (index < request.messages.length &&
              request.messages[index].role == AIMessageRole.tool) {
            final toolMessage = request.messages[index];
            final Object resultContent;
            if (toolMessage.hasMedia) {
              final hasTextPart = toolMessage.parts.any((p) => p is AITextPart);
              resultContent = [
                if (!hasTextPart && toolMessage.content.isNotEmpty)
                  {'type': 'text', 'text': toolMessage.content},
                ..._encodeClaudeUserParts(toolMessage),
              ];
            } else {
              resultContent = toolMessage.content;
            }
            content.add({
              'type': 'tool_result',
              'tool_use_id': toolMessage.toolCallId ?? '',
              'content': resultContent,
              if (toolMessage.isError) 'is_error': true,
            });
            index++;
          }
          _appendClaudeMessage(messages, role: 'user', blocks: content);
      }
    }

    /*
     * Anthropic Messages API requires the conversation to begin with a user
     * turn; drop any orphaned leading assistant turns.
     */
    while (messages.isNotEmpty && messages.first['role'] != 'user') {
      messages.removeAt(0);
    }

    return (messages: messages, system: system.toString());
  }

  /*
   * Appends [blocks] under [role], merging into the previous message when it
   * shares the same role so Anthropic's strict alternating-roles rule is
   * always satisfied (e.g. with at_depth world info or skipped error turns).
   */
  void _appendClaudeMessage(
    List<Map<String, dynamic>> messages, {
    required String role,
    required List<Map<String, dynamic>> blocks,
  }) {
    if (blocks.isEmpty) return;
    if (messages.isNotEmpty && messages.last['role'] == role) {
      final existing = messages.last['content'] as List<Map<String, dynamic>>;
      existing.addAll(blocks);
      return;
    }
    messages.add({
      'role': role,
      'content': List<Map<String, dynamic>>.from(blocks),
    });
  }

  static const Set<String> _claudeSupportedImageMimes = {
    'image/jpeg',
    'image/png',
    'image/gif',
    'image/webp',
  };

  List<Map<String, dynamic>> _encodeClaudeUserParts(AIMessage message) {
    if (!message.hasMedia) {
      return [
        {'type': 'text', 'text': message.content},
      ];
    }
    final blocks = <Map<String, dynamic>>[];
    for (final part in message.parts) {
      switch (part) {
        case AITextPart(:final text):
          if (text.isNotEmpty) {
            blocks.add({'type': 'text', 'text': text});
          }
        case AIMediaPart():
          if (part.mediaType == AIMediaType.image &&
              _claudeSupportedImageMimes.contains(part.mimeType.toLowerCase())) {
            blocks.add({
              'type': 'image',
              'source': part.hasHttpUrl && part.base64Data.isEmpty
                  ? {'type': 'url', 'url': part.url!}
                  : {
                      'type': 'base64',
                      'media_type': part.mimeType.toLowerCase(),
                      'data': part.base64Data,
                    },
            });
          } else if (part.mediaType == AIMediaType.pdf) {
            blocks.add({
              'type': 'document',
              'source': part.hasHttpUrl && part.base64Data.isEmpty
                  ? {'type': 'url', 'url': part.url!}
                  : {
                      'type': 'base64',
                      'media_type': 'application/pdf',
                      'data': part.base64Data,
                    },
            });
          } else {
            blocks.add({
              'type': 'text',
              'text':
                  '[Unsupported attachment for Claude: ${part.fileName ?? part.mimeType}]',
            });
          }
      }
    }
    if (blocks.isEmpty) {
      blocks.add({'type': 'text', 'text': message.content});
    }
    return blocks;
  }

  bool _blocksMatch(List<Map<String, dynamic>> blocks, List<AIToolCall> calls) {
    final ids = blocks
        .where((block) => block['type'] == 'tool_use')
        .map((block) => block['id']?.toString())
        .whereType<String>()
        .toSet();
    return ids.length == calls.length &&
        calls.every((call) => ids.contains(call.id));
  }

  Map<String, dynamic> _decodeArguments(String argumentsJson) {
    if (argumentsJson.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(argumentsJson);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // The executor will report invalid arguments.
    }
    return const {};
  }

  List<Map<String, dynamic>> _buildTools(List<AIToolDefinition> tools) {
    return tools
        .map(
          (tool) => {
            'name': tool.name,
            'description': tool.description,
            'input_schema': tool.inputSchema,
          },
        )
        .toList();
  }

  bool _usesAdaptiveThinking(String model) {
    final match = RegExp(r'claude-[a-z]+-(\d+)-(\d+)').firstMatch(model);
    if (match != null) {
      final major = int.tryParse(match.group(1) ?? '') ?? 0;
      final minor = int.tryParse(match.group(2) ?? '') ?? 0;
      return major > 4 || (major == 4 && minor >= 7);
    }
    return model.startsWith('claude-fable-5') ||
        model.startsWith('claude-mythos-5');
  }

  Map<String, dynamic> _toolChoice(AIToolChoice choice) {
    switch (choice) {
      case AIToolChoice.auto:
        return const {'type': 'auto'};
      case AIToolChoice.none:
        return const {'type': 'none'};
      case AIToolChoice.required:
        return const {'type': 'any'};
    }
  }

  Uri _resolveUrl(String endpoint) {
    final raw = endpoint.trim();
    if (raw.isEmpty) {
      throw const AIError(
        type: AIErrorType.unsupported,
        message: 'API endpoint is empty',
      );
    }

    final uri = Uri.tryParse(raw);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Invalid API endpoint',
      );
    }

    var path = uri.path;
    if (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    if (!path.endsWith('/messages')) {
      path = '$path/messages';
    }

    return uri.replace(path: path);
  }

  AIError _errorFromPayload(dynamic error) {
    if (error is Map) {
      final message = error['message']?.toString() ?? 'Provider error';
      final code = error['code'];
      final type = error['type']?.toString() ?? '';
      final numericCode = code is num ? code.toInt() : null;

      final AIErrorType errorType;
      if (numericCode == 401 ||
          numericCode == 403 ||
          type.contains('authentication')) {
        errorType = AIErrorType.authentication;
      } else if (numericCode == 429 || type.contains('rate_limit')) {
        errorType = AIErrorType.rateLimit;
      } else if ((numericCode != null && numericCode >= 500) ||
          type.contains('server') ||
          type.contains('overloaded')) {
        errorType = AIErrorType.server;
        final resolvedCode =
            numericCode ?? (type.contains('overloaded') ? 529 : 500);
        return AIError(
          type: errorType,
          message: message,
          statusCode: resolvedCode,
        );
      } else {
        errorType = AIErrorType.invalidResponse;
      }

      return AIError(
        type: errorType,
        message: message,
        statusCode: numericCode,
      );
    }

    return AIError(
      type: AIErrorType.invalidResponse,
      message: error.toString(),
    );
  }

  Future<http.StreamedResponse> _sendOnce(
    http.Client client,
    AIRequest request,
  ) async {
    try {
      final response = await raceWithCancellation(
        client.send(_buildRequest(request)).timeout(connectionTimeout),
        request.cancellationToken,
      );

      if (response.statusCode == 200) {
        return response;
      }

      final body = await readBoundedUtf8Stream(
        response.stream,
        timeout: connectionTimeout,
        token: request.cancellationToken,
        maxBytes: defaultMaxErrorBodyBytes,
      );
      throw _errorFromResponse(response.statusCode, body);
    } on AIError {
      rethrow;
    } on CertificateException catch (error) {
      throw AIError(
        type: AIErrorType.invalidResponse,
        message: error.message,
        cause: error,
      );
    } on TimeoutException catch (error) {
      throw AIError(
        type: AIErrorType.timeout,
        message: 'Connection timed out',
        cause: error,
      );
    } on SocketException catch (error) {
      throw AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    } on FormatException catch (error) {
      throw AIError(
        type: AIErrorType.invalidResponse,
        message: error.message,
        cause: error,
      );
    } on TypeError catch (error) {
      throw AIError(
        type: AIErrorType.invalidResponse,
        message: error.toString(),
        cause: error,
      );
    } catch (error) {
      throw AIError(
        type: AIErrorType.network,
        message: error.toString(),
        cause: error,
      );
    }
  }

  Future<void> _waitRetryDelay(int attempt, CancellationToken? token) async {
    if (retryBaseDelay <= Duration.zero) return;
    final delay = retryBaseDelay * (1 << attempt);
    await raceWithCancellation(Future<void>.delayed(delay), token);
  }

  AIError _errorFromResponse(int statusCode, String body) {
    var message = body.trim();

    try {
      final json = jsonDecode(body);
      if (json is Map) {
        final error = json['error'];
        if (error is Map && error['message'] != null) {
          message = error['message'].toString();
        } else if (json['message'] != null) {
          message = json['message'].toString();
        } else if (error != null) {
          message = error.toString();
        }
      }
    } catch (_) {
      // Keep the raw body as the message.
    }

    message = sanitizeHttpErrorMessage(message, statusCode: statusCode);

    AIErrorType type;
    if (statusCode == 401 || statusCode == 403) {
      type = AIErrorType.authentication;
    } else if (statusCode == 429) {
      type = AIErrorType.rateLimit;
    } else if (statusCode >= 500) {
      type = AIErrorType.server;
    } else {
      type = AIErrorType.invalidResponse;
    }

    return AIError(type: type, message: message, statusCode: statusCode);
  }
}
