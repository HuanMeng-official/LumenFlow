import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
    show AIStreamingProvider, ResettableStreamingProvider;
import 'image_generation_support.dart';
import 'markdown_image_stream_extractor.dart';

bool _openAiSupportsTemperature(AIRequest request) {
  if (request.thinkingMode) return false;
  return !RegExp(
    r'^(o[134]($|-)|gpt-[56]($|[.-]))',
    caseSensitive: false,
  ).hasMatch(request.model.trim());
}

/// Per-platform differences for the OpenAI Responses protocol.
class ResponsesToolProfile {
  const ResponsesToolProfile({
    required this.id,
    required this.useInstructions,
    this.reasoningBuilder,
    this.extraBodyBuilder,
    this.temperatureSupported,
    this.extraHeaders = const {},
  });

  final String id;

  /// OpenAI/OpenRouter/LM Studio use top-level instructions.
  /// Grok expects system messages inside input instead.
  final bool useInstructions;

  final Map<String, dynamic> Function(AIRequest request)? reasoningBuilder;
  final Map<String, dynamic> Function(AIRequest request)? extraBodyBuilder;
  final bool Function(AIRequest request)? temperatureSupported;
  final Map<String, String> extraHeaders;

  Map<String, dynamic> reasoning(AIRequest request) {
    return reasoningBuilder?.call(request) ?? const {};
  }

  Map<String, dynamic> extraBody(AIRequest request) {
    return extraBodyBuilder?.call(request) ?? const {};
  }

  bool supportsTemperature(AIRequest request) {
    return temperatureSupported?.call(request) ?? true;
  }
}

class ResponsesToolProfiles {
  static final ResponsesToolProfile openai = ResponsesToolProfile(
    id: 'openai',
    useInstructions: true,
    temperatureSupported: _openAiSupportsTemperature,
    reasoningBuilder: (request) => request.thinkingMode
        ? const {'effort': 'medium', 'summary': 'auto'}
        : const {},
  );

  static final ResponsesToolProfile grok = ResponsesToolProfile(
    id: 'grok',
    // Grok accepts system/user/assistant in any order inside input.
    useInstructions: false,
    extraBodyBuilder: (request) => {
      'reasoning_effort': request.thinkingMode ? 'high' : 'low',
      'include': const ['reasoning.encrypted_content'],
    },
  );

  static final ResponsesToolProfile openrouter = ResponsesToolProfile(
    id: 'openrouter',
    useInstructions: true,
    extraHeaders: const {'X-Title': 'LumenFlow'},
    reasoningBuilder: (request) => request.thinkingMode
        ? const {'effort': 'medium', 'summary': 'auto'}
        : const {},
  );

  static final ResponsesToolProfile lmstudio = ResponsesToolProfile(
    id: 'lmstudio',
    useInstructions: true,
    reasoningBuilder: (request) => request.thinkingMode
        ? const {'effort': 'medium', 'summary': 'auto'}
        : const {},
  );

  static ResponsesToolProfile? forType(String type) {
    switch (type) {
      case 'openai':
        return openai;
      case 'grok':
        return grok;
      case 'openrouter':
        return openrouter;
      case 'lmstudio':
        return lmstudio;
      default:
        return null;
    }
  }

  static bool supports(String type) => forType(type) != null;
}

class _ToolCallBuilder {
  String? id;
  String? itemId;
  String name = '';
  int? outputIndex;
  final StringBuffer arguments = StringBuffer();

  void setArguments(String value) {
    arguments.clear();
    arguments.write(value);
  }
}

/// Streams a Responses API request with function tools.
class ResponsesToolProvider
    implements AIStreamingProvider, ResettableStreamingProvider {
  ResponsesToolProvider({
    required this.profile,
    http.Client Function()? clientFactory,
    this.connectionTimeout = const Duration(seconds: 30),
    this.streamingTimeout = const Duration(minutes: 5),
    this.retryBaseDelay = const Duration(seconds: 1),
    this.maxRetries = 3,
  }) : _clientFactory = clientFactory ?? http.Client.new,
       _hasCustomClientFactory = clientFactory != null;

  final ResponsesToolProfile profile;
  final http.Client Function() _clientFactory;
  final bool _hasCustomClientFactory;
  final Duration connectionTimeout;
  final Duration streamingTimeout;
  final Duration retryBaseDelay;
  final int maxRetries;

  /*
   * Encrypted reasoning items captured from the previous turn, keyed by the
   * first call_id of the tool calls they preceded, so multi-turn tool loops
   * (xAI Grok-4 / OpenAI) replay them unchanged.
   */
  final Map<String, List<Map<String, dynamic>>> _reasoningByFirstCallId = {};

  @override
  void resetState() {
    _reasoningByFirstCallId.clear();
  }

  @override
  Stream<AIStreamEvent> stream(AIRequest request) async* {
    request.cancellationToken?.throwIfCancelled();

    if (isDedicatedOpenAiImageModel(request.model)) {
      yield* OpenAiImagesApiClient(
        clientFactory: _hasCustomClientFactory ? _clientFactory : null,
      ).stream(request, extraHeaders: profile.extraHeaders);
      return;
    }

    yield* interceptRelayMarkdownImages(
      _streamResponses(request),
      model: request.model,
      endpoint: request.endpoint,
      clientFactory: _hasCustomClientFactory ? _clientFactory : null,
      cancellationToken: request.cancellationToken,
    );
  }

  Stream<AIStreamEvent> _streamResponses(AIRequest request) async* {
    request.cancellationToken?.throwIfCancelled();

    for (var attempt = 0; ; attempt++) {
      request.cancellationToken?.throwIfCancelled();

      final client = _clientFactory();
      final removeClientCancel = request.cancellationToken?.addListener(
        client.close,
      );
      final builders = <Object, _ToolCallBuilder>{};
      final indexToKey = <int, Object>{};
      final reasoningItems = <Map<String, dynamic>>[];
      final emittedImageKeys = <String>{};
      final decoder = SseDecoder();
        final answer = StringBuffer();
        final reasoning = StringBuffer();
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
                  await for (final callEvent in _emitToolCalls(
                    builders,
                    reasoningItems,
                  )) {
                    hasYielded = true;
                    yield callEvent;
                  }
                  return;
                }

                final parsed = _parseEvent(
                  data,
                  event.event,
                  builders,
                  indexToKey,
                  reasoningItems,
                  emittedImageKeys,
                  answer,
                  reasoning,
                );
                for (final parsedEvent in parsed.events) {
                  hasYielded = true;
                  yield parsedEvent;
                }
                if (parsed.terminal) {
                  sawTerminal = true;
                  await for (final callEvent in _emitToolCalls(
                    builders,
                    reasoningItems,
                  )) {
                    hasYielded = true;
                    yield callEvent;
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
                builders,
                indexToKey,
                reasoningItems,
                emittedImageKeys,
                answer,
                reasoning,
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

            await for (final callEvent in _emitToolCalls(
              builders,
              reasoningItems,
            )) {
              hasYielded = true;
              yield callEvent;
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
    Map<Object, _ToolCallBuilder> builders,
    Map<int, Object> indexToKey,
    List<Map<String, dynamic>> reasoningItems,
    Set<String> emittedImageKeys,
    StringBuffer answer,
    StringBuffer reasoning,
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

    if (type == 'error') {
      throw _errorFromPayload(map['error'] ?? map);
    }

    switch (type) {
      case 'response.output_text.delta':
        return _appendDelta(map['delta'], answer, reasoning: false);
      case 'response.output_text.done':
        return (
          events: _reconcile(map['text'], answer, reasoning: false),
          terminal: false,
        );
      case 'response.reasoning_text.delta':
      case 'response.reasoning_summary_text.delta':
        return _appendDelta(map['delta'], reasoning, reasoning: true);
      case 'response.reasoning_text.done':
      case 'response.reasoning_summary_text.done':
        return (
          events: _reconcile(map['text'], reasoning, reasoning: true),
          terminal: false,
        );
      case 'response.content_part.delta':
        final part = map['part'];
        if (part is Map && part['type'] == 'output_text') {
          return _appendDelta(map['delta'], answer, reasoning: false);
        }
        return (events: const [], terminal: false);
      case 'response.output_item.added':
      case 'response.output_item.done':
        final item = map['item'];
        final itemEvents = <AIStreamEvent>[];
        if (item is Map) {
          final itemMap = item.cast<String, dynamic>();
          _handleOutputItem(
            map,
            itemMap,
            builders,
            indexToKey,
          );
          if (type == 'response.output_item.done') {
            if (itemMap['type'] == 'reasoning' &&
                itemMap['encrypted_content'] is String &&
                (itemMap['encrypted_content'] as String).isNotEmpty) {
              _recordReasoningItem(reasoningItems, itemMap);
            } else {
              itemEvents.addAll(
                _extractImagesFromOutputItem(itemMap, emittedImageKeys),
              );
            }
          }
        }
        return (events: itemEvents, terminal: false);
      case 'response.function_call_arguments.delta':
        final builder = _resolveStreamingBuilder(map, builders, indexToKey);
        if (builder == null) return (events: const [], terminal: false);
        final delta = map['delta'];
        if (delta is String) {
          builder.arguments.write(delta);
        }
        return (events: const [], terminal: false);
      case 'response.function_call_arguments.done':
        final builder = _resolveStreamingBuilder(map, builders, indexToKey);
        if (builder == null) return (events: const [], terminal: false);
        final arguments = map['arguments'];
        if (arguments is String) {
          builder.setArguments(arguments);
        }
        return (events: const [], terminal: false);
      case 'response.completed':
      case 'response.done':
      case 'response.incomplete':
        final events = _collectCompletedResponse(
          map['response'] ?? map,
          builders,
          indexToKey,
          reasoningItems,
          emittedImageKeys,
          answer,
          reasoning,
          fallbackUsage: map['usage'],
        );
        return (events: events, terminal: true);
      case 'response.failed':
        final response = map['response'];
        final error = response is Map
            ? response['error'] ?? response
            : map['error'] ?? map;
        throw _errorFromPayload(error);
      default:
        return (events: const [], terminal: false);
    }
  }

  _ToolCallBuilder? _resolveStreamingBuilder(
    Map<String, dynamic> event,
    Map<Object, _ToolCallBuilder> builders,
    Map<int, Object> indexToKey,
  ) {
    final rawIndex = event['output_index'];
    final outputIndex = rawIndex is num ? rawIndex.toInt() : null;
    final rawItemId = event['item_id'];
    final itemId = rawItemId is String && rawItemId.isNotEmpty
        ? rawItemId
        : null;

    final Object? key = itemId ??
        (outputIndex != null ? (indexToKey[outputIndex] ?? outputIndex) : null);
    if (key == null) return null;

    if (outputIndex != null) {
      final existingKey = indexToKey[outputIndex];
      /*
       * Only an int placeholder (created before the item id was known) may be
       * migrated. A different string key means this index belongs to another
       * item in this event stream.
       */
      if (existingKey is int &&
          existingKey != key &&
          builders.containsKey(existingKey)) {
        builders[key] = builders.remove(existingKey)!;
      }
      if (existingKey == null || existingKey is int || existingKey == key) {
        indexToKey[outputIndex] = key;
      }
    }

    final builder = builders.putIfAbsent(key, _ToolCallBuilder.new);
    if (outputIndex != null) {
      builder.outputIndex ??= outputIndex;
    }
    return builder;
  }

  void _handleOutputItem(
    Map<String, dynamic> event,
    Map<String, dynamic> item,
    Map<Object, _ToolCallBuilder> builders,
    Map<int, Object> indexToKey,
  ) {
    if (item['type'] != 'function_call') return;

    final rawIndex = event['output_index'];
    final outputIndex = rawIndex is num ? rawIndex.toInt() : null;
    final rawItemId = item['id'];
    final itemId = rawItemId is String && rawItemId.isNotEmpty
        ? rawItemId
        : null;
    final rawCallId = item['call_id'];
    final callId = rawCallId is String && rawCallId.isNotEmpty
        ? rawCallId
        : null;

    final Object key;
    if (itemId != null) {
      key = itemId;
    } else if (callId != null) {
      key = callId;
    } else if (outputIndex != null) {
      key = indexToKey[outputIndex] ?? outputIndex;
    } else {
      key = builders.length;
    }

    if (outputIndex != null) {
      final existingKey = indexToKey[outputIndex];
      if (existingKey is int &&
          existingKey != key &&
          builders.containsKey(existingKey)) {
        builders[key] = builders.remove(existingKey)!;
      }
      if (existingKey == null || existingKey is int || existingKey == key) {
        indexToKey[outputIndex] = key;
      }
    }

    final builder = builders.putIfAbsent(key, _ToolCallBuilder.new);
    if (outputIndex != null) {
      builder.outputIndex ??= outputIndex;
    }
    if (callId != null) builder.id = callId;
    if (itemId != null) builder.itemId = itemId;
    final name = item['name'];
    if (name is String && name.isNotEmpty) {
      builder.name = name;
    }
    final arguments = item['arguments'];
    if (arguments is String && arguments.isNotEmpty) {
      builder.setArguments(arguments);
    }
  }

  List<AIStreamEvent> _collectCompletedResponse(
    dynamic rawResponse,
    Map<Object, _ToolCallBuilder> builders,
    Map<int, Object> indexToKey,
    List<Map<String, dynamic>> reasoningItems,
    Set<String> emittedImageKeys,
    StringBuffer answer,
    StringBuffer reasoning, {
    Object? fallbackUsage,
  }) {
    if (rawResponse is! Map) {
      final usage = TokenUsage.fromProviderMap(fallbackUsage);
      return usage != null && usage.hasData ? [AIUsageEvent(usage)] : const [];
    }
    final response = rawResponse.cast<String, dynamic>();
    final usage =
        TokenUsage.fromProviderMap(response['usage']) ??
        TokenUsage.fromProviderMap(fallbackUsage);
    final output = response['output'];
    if (output is! List) {
      final events = <AIStreamEvent>[];
      final outputText = response['output_text'];
      if (outputText is String && outputText.isNotEmpty) {
        events.addAll(_reconcile(outputText, answer, reasoning: false));
      }
      if (usage != null && usage.hasData) {
        events.add(AIUsageEvent(usage));
      }
      return events;
    }

    final completedAnswer = StringBuffer();
    final completedReasoning = StringBuffer();
    final imageEvents = <AIStreamEvent>[];

    for (var index = 0; index < output.length; index++) {
      final rawItem = output[index];
      if (rawItem is! Map) continue;
      final item = rawItem.cast<String, dynamic>();

      switch (item['type']) {
        case 'function_call':
          _handleOutputItem(
            {'output_index': index},
            item,
            builders,
            indexToKey,
          );
        case 'message':
          _collectMessageParts(item, completedAnswer, completedReasoning);
          imageEvents.addAll(_extractImagesFromOutputItem(item, emittedImageKeys));
        case 'image_generation_call':
          imageEvents.addAll(_extractImagesFromOutputItem(item, emittedImageKeys));
        case 'reasoning':
          _collectReasoningParts(item, completedReasoning);
          if (item['encrypted_content'] is String &&
              (item['encrypted_content'] as String).isNotEmpty) {
            _recordReasoningItem(reasoningItems, item);
          }
      }
    }

    if (completedAnswer.isEmpty) {
      final outputText = response['output_text'];
      if (outputText is String && outputText.isNotEmpty) {
        completedAnswer.write(outputText);
      }
    }

    final events = <AIStreamEvent>[];
    events.addAll(
      _reconcile(
        completedReasoning.toString(),
        reasoning,
        reasoning: true,
      ),
    );
    events.addAll(
      _reconcile(
        completedAnswer.toString(),
        answer,
        reasoning: false,
      ),
    );
    events.addAll(imageEvents);
    if (usage != null && usage.hasData) {
      events.add(AIUsageEvent(usage));
    }
    return events;
  }

  List<AIStreamEvent> _extractImagesFromOutputItem(
    Map<String, dynamic> item,
    Set<String> emittedImageKeys,
  ) {
    final events = <AIStreamEvent>[];
    final itemType = item['type']?.toString();
    final itemId = item['id']?.toString() ?? '';

    if (itemType == 'image_generation_call') {
      final result = item['result']?.toString().trim();
      if (result != null && result.isNotEmpty) {
        final dedupKey = itemId.isNotEmpty
            ? 'id:$itemId'
            : 'len:${result.length}:${result.hashCode}';
        if (emittedImageKeys.add(dedupKey)) {
          final parsedUri = parseImageDataUri(result);
          final b64 = parsedUri?.base64Data ?? result;
          final mime = parsedUri?.mimeType ??
              mimeTypeFromOutputFormat(item['output_format']?.toString());
          final revised = item['revised_prompt']?.toString().trim();
          events.add(
            AIGeneratedImageEvent(
              base64Data: b64,
              mimeType: mime,
              revisedPrompt: (revised != null && revised.isNotEmpty)
                  ? revised
                  : null,
            ),
          );
        }
      }
      return events;
    }

    if (itemType == 'message') {
      final content = item['content'];
      if (content is List) {
        for (var i = 0; i < content.length; i++) {
          final raw = content[i];
          if (raw is! Map) continue;
          final part = raw.cast<String, dynamic>();
          final partType = part['type']?.toString();
          if (partType != 'output_image' &&
              partType != 'image' &&
              partType != 'image_url') {
            continue;
          }
          String? b64;
          String mime = 'image/png';
          final rawUrl = part['image_url'] is Map
              ? (part['image_url'] as Map)['url']?.toString()
              : part['image_url']?.toString();
          final parsedUri = parseImageDataUri(rawUrl);
          if (parsedUri != null) {
            b64 = parsedUri.base64Data;
            mime = parsedUri.mimeType;
          } else {
            final rawData = (part['data'] ?? part['b64_json'] ?? part['result'])
                ?.toString()
                .trim();
            if (rawData != null && rawData.isNotEmpty) {
              b64 = rawData;
              final rawMime = part['mime_type']?.toString().trim();
              if (rawMime != null && rawMime.isNotEmpty) {
                mime = rawMime;
              }
            }
          }
          if (b64 == null || b64.isEmpty) continue;
          final dedupKey = itemId.isNotEmpty
              ? 'msg:$itemId:$i'
              : 'len:${b64.length}:${b64.hashCode}';
          if (emittedImageKeys.add(dedupKey)) {
            events.add(AIGeneratedImageEvent(base64Data: b64, mimeType: mime));
          }
        }
      }
    }
    return events;
  }

  void _collectMessageParts(
    Map<String, dynamic> item,
    StringBuffer answer,
    StringBuffer reasoning,
  ) {
    final content = item['content'];
    if (content is! List) return;

    for (final raw in content) {
      if (raw is! Map) continue;
      final part = raw.cast<String, dynamic>();
      final text = part['text'];
      if (text is! String || text.isEmpty) continue;
      if (part['type'] == 'output_text' || part['type'] == 'text') {
        answer.write(text);
      }
    }
  }

  void _collectReasoningParts(
    Map<String, dynamic> item,
    StringBuffer reasoning,
  ) {
    final summary = item['summary'];
    if (summary is List) {
      for (final raw in summary) {
        if (raw is! Map) continue;
        final text = raw['text'];
        if (text is String && text.isNotEmpty) {
          reasoning.write(text);
        }
      }
    }

    final content = item['content'];
    if (content is List) {
      for (final raw in content) {
        if (raw is! Map) continue;
        final text = raw['text'];
        if (text is String && text.isNotEmpty) {
          reasoning.write(text);
        }
      }
    }
  }

  ({List<AIStreamEvent> events, bool terminal}) _appendDelta(
    dynamic raw,
    StringBuffer buffer, {
    required bool reasoning,
  }) {
    if (raw is! String || raw.isEmpty) {
      return (events: const [], terminal: false);
    }

    buffer.write(raw);
    return (
      events: [
        reasoning ? AIReasoningDelta(raw) : AIAnswerDelta(raw),
      ],
      terminal: false,
    );
  }

  List<AIStreamEvent> _reconcile(
    dynamic raw,
    StringBuffer buffer, {
    required bool reasoning,
  }) {
    if (raw is! String || raw.isEmpty) return const [];

    final current = buffer.toString();
    if (raw == current) return const [];

    if (raw.startsWith(current)) {
      final remaining = raw.substring(current.length);
      if (remaining.isEmpty) return const [];
      buffer.write(remaining);
      return [
        reasoning ? AIReasoningDelta(remaining) : AIAnswerDelta(remaining),
      ];
    }

    if (current.isEmpty) {
      buffer.write(raw);
      return [reasoning ? AIReasoningDelta(raw) : AIAnswerDelta(raw)];
    }

    return const [];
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

    final output = map['output'];
    if (output is! List) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Response contains no output',
      );
    }

    final builders = <Object, _ToolCallBuilder>{};
    final indexToKey = <int, Object>{};
    final reasoningItems = <Map<String, dynamic>>[];
    final emittedImageKeys = <String>{};
    final imageEvents = <AIStreamEvent>[];
    final answer = StringBuffer();
    final reasoning = StringBuffer();

    for (var index = 0; index < output.length; index++) {
      final rawItem = output[index];
      if (rawItem is! Map) continue;
      final item = rawItem.cast<String, dynamic>();

      switch (item['type']) {
        case 'function_call':
          _handleOutputItem(
            {'output_index': index},
            item,
            builders,
            indexToKey,
          );
        case 'message':
          _collectMessageParts(item, answer, reasoning);
          imageEvents.addAll(_extractImagesFromOutputItem(item, emittedImageKeys));
        case 'image_generation_call':
          imageEvents.addAll(_extractImagesFromOutputItem(item, emittedImageKeys));
        case 'reasoning':
          _collectReasoningParts(item, reasoning);
          if (item['encrypted_content'] is String &&
              (item['encrypted_content'] as String).isNotEmpty) {
            _recordReasoningItem(reasoningItems, item);
          }
      }
    }

    final outputText = map['output_text'];
    if (outputText is String &&
        outputText.isNotEmpty &&
        answer.isEmpty) {
      answer.write(outputText);
    }

    if (reasoning.isNotEmpty) {
      yield AIReasoningDelta(reasoning.toString());
    }
    if (answer.isNotEmpty) {
      yield AIAnswerDelta(answer.toString());
    }
    for (final imgEvent in imageEvents) {
      yield imgEvent;
    }
    yield* _emitToolCalls(builders, reasoningItems);
    final usage = TokenUsage.fromProviderMap(map['usage']);
    if (usage != null && usage.hasData) {
      yield AIUsageEvent(usage);
    }
  }

  void _recordReasoningItem(
    List<Map<String, dynamic>> target,
    Map<String, dynamic> item,
  ) {
    final encrypted = item['encrypted_content'];
    if (encrypted is! String || encrypted.isEmpty) return;
    final alreadyRecorded = target.any(
      (existing) => existing['encrypted_content'] == encrypted,
    );
    if (alreadyRecorded) return;
    target.add({
      'type': 'reasoning',
      if (item['id'] is String && (item['id'] as String).isNotEmpty)
        'id': item['id'],
      'summary': item['summary'] is List ? item['summary'] : const <dynamic>[],
      'encrypted_content': encrypted,
    });
  }

  Stream<AIStreamEvent> _emitToolCalls(
    Map<Object, _ToolCallBuilder> builders,
    List<Map<String, dynamic>> reasoningItems,
  ) async* {
    final calls = <AIToolCall>[];
    var index = 0;

    final ordered = builders.values.toList()
      ..sort((a, b) {
        final ai = a.outputIndex ?? 1 << 30;
        final bi = b.outputIndex ?? 1 << 30;
        if (ai != bi) return ai.compareTo(bi);
        final aid = a.id ?? a.itemId ?? a.name;
        final bid = b.id ?? b.itemId ?? b.name;
        return aid.compareTo(bid);
      });

    for (final builder in ordered) {
      if (builder.name.isEmpty) continue;

      final argumentsJson = builder.arguments.toString();
      if (argumentsJson.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(argumentsJson);
          if (decoded is! Map) {
            throw const FormatException('arguments must be an object');
          }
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
          providerItemId: builder.itemId,
        ),
      );
      index++;
    }

    if (calls.isNotEmpty) {
      if (reasoningItems.isNotEmpty) {
        _reasoningByFirstCallId[calls.first.id] =
            List<Map<String, dynamic>>.from(reasoningItems);
      }
      yield AIToolCallsComplete(calls);
    }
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
          type.contains('server')) {
        errorType = AIErrorType.server;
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

  http.Request _buildRequest(AIRequest request) {
    final httpRequest = http.Request('POST', _resolveUrl(request.endpoint))
      ..followRedirects = false;

    httpRequest.headers['Content-Type'] = 'application/json';
    httpRequest.headers['Accept'] = 'text/event-stream, application/json';
    if (request.apiKey.isNotEmpty) {
      httpRequest.headers['Authorization'] = 'Bearer ${request.apiKey}';
    }
    httpRequest.headers.addAll(profile.extraHeaders);
    httpRequest.headers.addAll(request.headers);

    final input = _buildInput(request);
    final body = <String, dynamic>{
      'model': request.model,
      'input': input.items,
      if (profile.supportsTemperature(request))
        'temperature': request.temperature,
      'max_output_tokens': request.maxTokens,
      'stream': true,
      if (input.instructions.isNotEmpty) 'instructions': input.instructions,
      if (request.tools.isNotEmpty) 'tools': _buildTools(request.tools),
      if (request.tools.isNotEmpty)
        'tool_choice': _toolChoice(request.toolChoice),
      ...profile.extraBody(request),
    };

    final reasoning = profile.reasoning(request);
    if (reasoning.isNotEmpty) {
      body['reasoning'] = reasoning;
    }

    httpRequest.body = jsonEncode(body);
    return httpRequest;
  }

  ({List<Map<String, dynamic>> items, String instructions}) _buildInput(
    AIRequest request,
  ) {
    final items = <Map<String, dynamic>>[];
    final instructions = StringBuffer();

    for (final message in request.messages) {
      switch (message.role) {
        case AIMessageRole.system:
          if (profile.useInstructions) {
            if (instructions.isNotEmpty) {
              instructions.write('\n\n');
            }
            instructions.write(message.content);
          } else {
            items.add({'role': 'system', 'content': message.content});
          }
        case AIMessageRole.user:
          items.add({
            'role': 'user',
            'content': message.hasMedia
                ? _encodeResponsesUserParts(message.parts)
                : message.content,
          });
        case AIMessageRole.assistant:
          if (message.toolCalls.isNotEmpty) {
            final savedReasoning =
                _reasoningByFirstCallId[message.toolCalls.first.id];
            if (savedReasoning != null) {
              items.addAll(savedReasoning);
            }
          }
          if (message.content.trim().isNotEmpty) {
            items.add({'role': 'assistant', 'content': message.content});
          }
          for (final call in message.toolCalls) {
            items.add({
              'type': 'function_call',
              if (call.providerItemId != null) 'id': call.providerItemId,
              'call_id': call.id,
              'name': call.name,
              'arguments': call.argumentsJson,
            });
          }
        case AIMessageRole.tool:
          final Object output;
          if (message.hasMedia) {
            final toolParts = <AIContentPart>[
              if (message.content.isNotEmpty &&
                  !message.parts.any((p) => p is AITextPart))
                AITextPart(message.content),
              ...message.parts,
            ];
            output = _encodeResponsesUserParts(toolParts);
          } else {
            output = message.content;
          }
          items.add({
            'type': 'function_call_output',
            'call_id': message.toolCallId ?? '',
            'output': output,
          });
      }
    }

    return (items: items, instructions: instructions.toString());
  }

  List<Map<String, dynamic>> _encodeResponsesUserParts(
    List<AIContentPart> parts,
  ) {
    final encoded = <Map<String, dynamic>>[];
    for (final part in parts) {
      switch (part) {
        case AITextPart(:final text):
          if (text.isNotEmpty) {
            encoded.add({'type': 'input_text', 'text': text});
          }
        case AIMediaPart():
          switch (part.mediaType) {
            case AIMediaType.image:
              encoded.add({
                'type': 'input_image',
                'image_url': part.effectiveUrl,
              });
            case AIMediaType.pdf:
              if (part.hasHttpUrl && part.base64Data.isEmpty) {
                encoded.add({
                  'type': 'input_file',
                  'file_url': part.url!,
                });
              } else {
                encoded.add({
                  'type': 'input_file',
                  'filename': part.fileName ?? 'document.pdf',
                  'file_data': part.dataUrl,
                });
              }
            case AIMediaType.audio:
            case AIMediaType.video:
              encoded.add({
                'type': 'input_text',
                'text':
                    '[Unsupported ${part.mediaType.name} attachment: ${part.fileName ?? part.mimeType}]',
              });
          }
      }
    }
    return encoded;
  }

  List<Map<String, dynamic>> _buildTools(List<AIToolDefinition> tools) {
    return tools
        .map(
          (tool) => {
            'type': 'function',
            'name': tool.name,
            'description': tool.description,
            'parameters': tool.inputSchema,
          },
        )
        .toList();
  }

  String _toolChoice(AIToolChoice choice) {
    switch (choice) {
      case AIToolChoice.auto:
        return 'auto';
      case AIToolChoice.none:
        return 'none';
      case AIToolChoice.required:
        return 'required';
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
    if (!path.endsWith('/responses')) {
      path = '$path/responses';
    }

    return uri.replace(path: path);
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
