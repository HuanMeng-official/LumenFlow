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
    show
        AIStreamingProvider,
        ResettableStreamingProvider,
        ToolChoiceNoneRequiresToolsProvider;
import 'image_generation_client.dart';

class _ToolCallBuilder {
  String? id;
  String name = '';
  final StringBuffer arguments = StringBuffer();
  bool streamingArguments = false;
}

/// Streams a Gemini Interactions request with client tools.
///
/// Tool loops use server-side interaction state: after a function call we send
/// only the matching function_result steps plus previous_interaction_id.
class GeminiToolProvider
    implements
        AIStreamingProvider,
        ResettableStreamingProvider,
        ToolChoiceNoneRequiresToolsProvider {
  GeminiToolProvider({
    http.Client Function()? clientFactory,
    this.connectionTimeout = const Duration(seconds: 30),
    this.streamingTimeout = const Duration(minutes: 5),
    this.retryBaseDelay = const Duration(seconds: 1),
    this.maxRetries = 3,
  }) : _clientFactory = clientFactory ?? http.Client.new;

  final http.Client Function() _clientFactory;
  final Duration connectionTimeout;
  final Duration streamingTimeout;
  final Duration retryBaseDelay;
  final int maxRetries;

  String? _previousInteractionId;
  final Set<String> _sentToolResultIds = {};

  @override
  void resetState() {
    _previousInteractionId = null;
    _sentToolResultIds.clear();
  }

  @override
  Stream<AIStreamEvent> stream(AIRequest request) async* {
    request.cancellationToken?.throwIfCancelled();

    if (isGeminiImagenModel(request.model)) {
      yield* GeminiImagenApiClient(
        clientFactory: _clientFactory,
      ).stream(request);
      return;
    }

    for (var attempt = 0; ; attempt++) {
      request.cancellationToken?.throwIfCancelled();

      final client = _clientFactory();
      final removeClientCancel = request.cancellationToken?.addListener(
        client.close,
      );
      final decoder = SseDecoder();
      final stepTypes = <int, String>{};
      final builders = <int, _ToolCallBuilder>{};
      final emittedImageKeys = <String>{};
      final answer = StringBuffer();
      final reasoning = StringBuffer();
      TokenUsage? latestUsage;
      String? pendingInteractionId;
      var sawEvent = false;
      var hasYielded = false;

      void commitInteractionId() {
        final id = pendingInteractionId;
        if (id != null && id.isNotEmpty) {
          _previousInteractionId = id;
        }
      }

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
            _markToolResultsSent(request.messages);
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
                  await for (final callEvent in _emitToolCalls(builders)) {
                    hasYielded = true;
                    yield callEvent;
                  }
                  if (latestUsage != null && latestUsage.hasData) {
                    hasYielded = true;
                    yield AIUsageEvent(latestUsage);
                  }
                  commitInteractionId();
                  _markToolResultsSent(request.messages);
                  return;
                }

                sawEvent = true;
                final parsed = _parseEvent(
                  data,
                  event.event,
                  stepTypes,
                  builders,
                  emittedImageKeys,
                  answer,
                  reasoning,
                );
                if (parsed.interactionId != null &&
                    parsed.interactionId!.isNotEmpty) {
                  pendingInteractionId = parsed.interactionId;
                }
                if (parsed.usage != null && parsed.usage!.hasData) {
                  latestUsage = parsed.usage;
                }
                for (final parsedEvent in parsed.events) {
                  hasYielded = true;
                  yield parsedEvent;
                }
                if (parsed.terminal) {
                  await for (final callEvent in _emitToolCalls(builders)) {
                    hasYielded = true;
                    yield callEvent;
                  }
                  if (latestUsage != null && latestUsage.hasData) {
                    hasYielded = true;
                    yield AIUsageEvent(latestUsage);
                  }
                  commitInteractionId();
                  _markToolResultsSent(request.messages);
                  return;
                }
              }
            }

            request.cancellationToken?.throwIfCancelled();
            for (final event in decoder.flush()) {
              final data = event.data.trim();
              if (data.isEmpty) continue;
              if (data == '[DONE]') {
                await for (final callEvent in _emitToolCalls(builders)) {
                  hasYielded = true;
                  yield callEvent;
                }
                if (latestUsage != null && latestUsage.hasData) {
                  hasYielded = true;
                  yield AIUsageEvent(latestUsage);
                }
                commitInteractionId();
                _markToolResultsSent(request.messages);
                return;
              }
              sawEvent = true;
              final parsed = _parseEvent(
                data,
                event.event,
                stepTypes,
                builders,
                emittedImageKeys,
                answer,
                reasoning,
              );
              if (parsed.interactionId != null &&
                  parsed.interactionId!.isNotEmpty) {
                pendingInteractionId = parsed.interactionId;
              }
              if (parsed.usage != null && parsed.usage!.hasData) {
                latestUsage = parsed.usage;
              }
              for (final parsedEvent in parsed.events) {
                hasYielded = true;
                yield parsedEvent;
              }
              if (parsed.terminal) {
                await for (final callEvent in _emitToolCalls(builders)) {
                  hasYielded = true;
                  yield callEvent;
                }
                if (latestUsage != null && latestUsage.hasData) {
                  hasYielded = true;
                  yield AIUsageEvent(latestUsage);
                }
                commitInteractionId();
                _markToolResultsSent(request.messages);
                return;
              }
            }

            if (!sawEvent) {
              throw const AIError(
                type: AIErrorType.invalidResponse,
                message: 'Stream ended before any event was received',
              );
            }

            throw const AIError(
              type: AIErrorType.invalidResponse,
              message: 'Stream ended before completion',
            );
          } finally {
            removeStreamCancel?.call();
            await iterator.cancel();
          }
        } catch (error) {
          final aiError = _normalizeStreamError(error);
          // 尚未向调用方输出任何内容前，遇到可重试错误（含 SSE 首帧 503/429）自动退避重试。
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

  ({
    List<AIStreamEvent> events,
    bool terminal,
    TokenUsage? usage,
    String? interactionId,
  })
  _parseEvent(
    String data,
    String? eventName,
    Map<int, String> stepTypes,
    Map<int, _ToolCallBuilder> builders,
    Set<String> emittedImageKeys,
    StringBuffer answer,
    StringBuffer reasoning,
  ) {
    dynamic json;
    try {
      json = jsonDecode(data);
    } catch (_) {
      return (
        events: const [],
        terminal: false,
        usage: null,
        interactionId: null,
      );
    }
    if (json is! Map) {
      return (
        events: const [],
        terminal: false,
        usage: null,
        interactionId: null,
      );
    }

    final map = json.cast<String, dynamic>();
    final type =
        map['type']?.toString() ?? map['event_type']?.toString() ?? eventName;
    final events = <AIStreamEvent>[];

    if (type == 'error' || type == 'interaction.failed') {
      final interaction = map['interaction'];
      final error = interaction is Map
          ? interaction['error'] ?? interaction
          : map['error'] ?? map;
      throw _errorFromPayload(error);
    }

    String? detectedInteractionId;
    final interaction = map['interaction'];
    if (interaction is Map) {
      final id = interaction['id'];
      if (id is String && id.isNotEmpty) {
        detectedInteractionId = id;
      }
    }
    final interactionId = map['interaction_id'];
    if (interactionId is String && interactionId.isNotEmpty) {
      detectedInteractionId = interactionId;
    }

    final usage = _extractGeminiUsage(map, interaction);

    if (type == 'interaction.status_update') {
      final status = map['status']?.toString() ?? '';
      if (status == 'failed') {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message: 'Gemini interaction failed',
        );
      }
      if (status == 'cancelled') {
        throw const AIError(
          type: AIErrorType.cancelled,
          message: 'Gemini interaction cancelled',
        );
      }
      /*
       * Keep reading until interaction.completed so we can capture the
       * interaction id even when requires_action is reported early.
       */
      return (events: const [], terminal: false, usage: usage, interactionId: detectedInteractionId);
    }

    switch (type) {
      case 'step.start':
        final index = (map['index'] as num?)?.toInt() ?? 0;
        final step = map['step'];
        if (step is Map) {
          final stepMap = step.cast<String, dynamic>();
          final stepType = stepMap['type']?.toString() ?? '';
          stepTypes[index] = stepType;
          if (stepType == 'function_call') {
            final builder = builders.putIfAbsent(index, _ToolCallBuilder.new);
            final id = stepMap['id'];
            if (id is String && id.isNotEmpty) builder.id = id;
            final name = stepMap['name'];
            if (name is String && name.isNotEmpty) builder.name = name;
            final arguments = stepMap['arguments'];
            if (arguments is Map && arguments.isNotEmpty) {
              builder.arguments.write(jsonEncode(arguments));
            } else if (arguments is String && arguments.isNotEmpty) {
              builder.arguments.write(arguments);
            }
          } else if (stepType == 'model_output') {
            for (final text in _extractTexts(stepMap['content'])) {
              answer.write(text);
              events.add(AIAnswerDelta(text));
            }
            events.addAll(
              _extractImages(stepMap['content'], emittedImageKeys),
            );
          } else if (stepType == 'image') {
            events.addAll(_extractImages(stepMap, emittedImageKeys));
          } else if (stepType == 'thought') {
            for (final text in _extractTexts(stepMap['summary'])) {
              reasoning.write(text);
              events.add(AIReasoningDelta(text));
            }
          }
        }
        return (events: events, terminal: false, usage: usage, interactionId: detectedInteractionId);

      case 'step.delta':
        final index = (map['index'] as num?)?.toInt() ?? 0;
        final delta = map['delta'];
        if (delta is! Map) {
          return (events: const [], terminal: false, usage: usage, interactionId: detectedInteractionId);
        }
        final deltaMap = delta.cast<String, dynamic>();
        final deltaType = deltaMap['type']?.toString() ?? '';
        final stepType = stepTypes[index] ?? 'model_output';

        if (deltaType == 'arguments' || deltaType == 'arguments_delta') {
          final partial =
              deltaMap['partial_arguments'] ?? deltaMap['arguments'];
          if (partial is String) {
            final builder = builders.putIfAbsent(index, _ToolCallBuilder.new);
            if (!builder.streamingArguments) {
              builder.arguments.clear();
              builder.streamingArguments = true;
            }
            builder.arguments.write(partial);
          }
        } else if (deltaType == 'thought_summary' || deltaType == 'thought') {
          final texts = _extractTexts(deltaMap['content']).toList();
          final text = deltaMap['text'];
          if (texts.isEmpty && text is String && text.isNotEmpty) {
            texts.add(text);
          }
          for (final thought in texts) {
            reasoning.write(thought);
            events.add(AIReasoningDelta(thought));
          }
        } else if (deltaType == 'image') {
          events.addAll(_extractImages(deltaMap, emittedImageKeys));
        } else if (deltaType == 'text') {
          final text = deltaMap['text'];
          if (text is String && text.isNotEmpty) {
            if (stepType == 'thought') {
              reasoning.write(text);
              events.add(AIReasoningDelta(text));
            } else {
              answer.write(text);
              events.add(AIAnswerDelta(text));
            }
          }
        }
        return (events: events, terminal: false, usage: usage, interactionId: detectedInteractionId);

      case 'step.stop':
        final index = (map['index'] as num?)?.toInt() ?? 0;
        final builder = builders[index];
        if (builder != null) {
          final arguments = builder.arguments.toString();
          if (arguments.trim().isNotEmpty) {
            try {
              final decoded = jsonDecode(arguments);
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
        }
        return (events: const [], terminal: false, usage: usage, interactionId: detectedInteractionId);

      case 'interaction.requires_action':
        return (events: const [], terminal: true, usage: usage, interactionId: detectedInteractionId);

      case 'interaction.completed':
      case 'interaction.complete':
        final completed = map['interaction'];
        final status = completed is Map
            ? completed['status']?.toString() ?? ''
            : '';
        if (status == 'failed') {
          throw const AIError(
            type: AIErrorType.invalidResponse,
            message: 'Gemini interaction failed',
          );
        }
        if (status == 'cancelled') {
          throw const AIError(
            type: AIErrorType.cancelled,
            message: 'Gemini interaction cancelled',
          );
        }
        if (completed is Map) {
          final completedMap = completed.cast<String, dynamic>();
          events.addAll(
            _extractImages(completedMap['output_image'], emittedImageKeys),
          );
          events.addAll(
            _extractImages(completedMap['outputs'], emittedImageKeys),
          );
          final completedSteps = completedMap['steps'];
          if (completedSteps is List) {
            for (final rawStep in completedSteps) {
              if (rawStep is! Map) continue;
              final step = rawStep.cast<String, dynamic>();
              if (step['type'] == 'model_output') {
                events.addAll(
                  _extractImages(step['content'], emittedImageKeys),
                );
              } else if (step['type'] == 'image') {
                events.addAll(_extractImages(step, emittedImageKeys));
              }
            }
          }
        }
        return (events: events, terminal: true, usage: usage, interactionId: detectedInteractionId);

      default:
        return (events: const [], terminal: false, usage: usage, interactionId: detectedInteractionId);
    }
  }

  TokenUsage? _extractGeminiUsage(
    Map<String, dynamic> map,
    Object? interaction,
  ) {
    if (interaction is Map) {
      final fromInteraction =
          TokenUsage.fromProviderMap(interaction['usage']) ??
          TokenUsage.fromProviderMap(interaction['usageMetadata']);
      if (fromInteraction != null && fromInteraction.hasData) {
        return fromInteraction;
      }
    }
    return TokenUsage.fromProviderMap(map['usage']) ??
        TokenUsage.fromProviderMap(map['usageMetadata']);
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

    final id = map['id'];
    final steps = map['steps'];
    final outputs = map['outputs'];
    final outputImage = map['output_image'];
    if (steps is! List && outputs is! List && outputImage is! Map) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Response contains no steps',
      );
    }
    if (id is String && id.isNotEmpty) {
      _previousInteractionId = id;
    }

    final answer = StringBuffer();
    final reasoning = StringBuffer();
    final calls = <AIToolCall>[];
    final emittedImageKeys = <String>{};
    final imageEvents = <AIStreamEvent>[];

    if (steps is List) {
      for (final rawStep in steps) {
        if (rawStep is! Map) continue;
        final step = rawStep.cast<String, dynamic>();

        switch (step['type']) {
          case 'thought':
            _collectThought(step, reasoning);
          case 'model_output':
            _collectModelOutput(step, answer);
            imageEvents.addAll(
              _extractImages(step['content'], emittedImageKeys),
            );
          case 'image':
            imageEvents.addAll(_extractImages(step, emittedImageKeys));
          case 'function_call':
            final name = step['name']?.toString() ?? '';
            if (name.isEmpty) continue;
            final args = step['arguments'];
            calls.add(
              AIToolCall(
                id: step['id']?.toString() ?? 'gemini_call_${calls.length}',
                name: name,
                argumentsJson: args is Map
                    ? jsonEncode(args)
                    : args is String
                    ? args
                    : '{}',
              ),
            );
        }
      }
    }

    if (outputs is List) {
      if (answer.isEmpty) {
        for (final text in _extractTexts(outputs)) {
          answer.write(text);
        }
      }
      imageEvents.addAll(_extractImages(outputs, emittedImageKeys));
    }
    if (outputImage != null) {
      imageEvents.addAll(_extractImages(outputImage, emittedImageKeys));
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
    if (calls.isNotEmpty) {
      yield AIToolCallsComplete(calls);
    }
    final usage = _extractGeminiUsage(map, map['interaction']);
    if (usage != null && usage.hasData) {
      yield AIUsageEvent(usage);
    }
  }

  List<AIStreamEvent> _extractImages(
    dynamic raw,
    Set<String> emittedImageKeys,
  ) {
    if (raw == null) return const [];
    final items = raw is List ? raw : [raw];
    final events = <AIStreamEvent>[];
    for (final item in items) {
      if (item is! Map) continue;
      final map = item.cast<String, dynamic>();
      final itemType = map['type']?.toString();
      final inlineData = map['inlineData'] ?? map['inline_data'];
      String? b64;
      String mime = 'image/png';
      if (inlineData is Map) {
        b64 = inlineData['data']?.toString().trim();
        final m = (inlineData['mimeType'] ?? inlineData['mime_type'])
            ?.toString()
            .trim();
        if (m != null && m.isNotEmpty) mime = m;
      } else if (itemType == 'image' ||
          (itemType == null && map['data'] is String)) {
        b64 = map['data']?.toString().trim();
        final m = (map['mime_type'] ?? map['mimeType'])?.toString().trim();
        if (m != null && m.isNotEmpty) mime = m;
      }
      if (b64 == null || b64.isEmpty) continue;
      final parsedUri = parseImageDataUri(b64);
      if (parsedUri != null) {
        b64 = parsedUri.base64Data;
        mime = parsedUri.mimeType;
      }
      final sig = 'len:${b64.length}:${b64.hashCode}';
      if (emittedImageKeys.add(sig)) {
        events.add(AIGeneratedImageEvent(base64Data: b64, mimeType: mime));
      }
    }
    return events;
  }

  Iterable<String> _extractTexts(dynamic raw) sync* {
    if (raw == null) return;
    final items = raw is List ? raw : [raw];
    for (final item in items) {
      if (item is! Map) continue;
      final text = item['text'];
      if (text is String && text.isNotEmpty) yield text;
    }
  }

  void _collectThought(Map<String, dynamic> step, StringBuffer buffer) {
    for (final text in _extractTexts(step['summary'])) {
      buffer.write(text);
    }
  }

  void _collectModelOutput(Map<String, dynamic> step, StringBuffer buffer) {
    for (final text in _extractTexts(step['content'])) {
      buffer.write(text);
    }
  }

  Stream<AIStreamEvent> _emitToolCalls(
    Map<int, _ToolCallBuilder> builders,
  ) async* {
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
          id: builder.id ?? 'gemini_call_$index',
          name: builder.name,
          argumentsJson: argumentsJson,
        ),
      );
    }

    if (calls.isNotEmpty) {
      yield AIToolCallsComplete(calls);
    }
  }

  http.Request _buildRequest(AIRequest request) {
    final httpRequest = http.Request('POST', _resolveUrl(request.endpoint))
      ..followRedirects = false;

    httpRequest.headers['Content-Type'] = 'application/json';
    httpRequest.headers['Accept'] = 'text/event-stream, application/json';
    if (request.apiKey.isNotEmpty) {
      httpRequest.headers['x-goog-api-key'] = request.apiKey;
    }
    httpRequest.headers.addAll(request.headers);

    final built = _buildInput(request);
    final isNativeImageModel = isGeminiNativeImageModel(request.model);
    final includeTools = request.tools.isNotEmpty && !isNativeImageModel;
    final body = <String, dynamic>{
      'model': _normalizeModel(request.model),
      'input': built.input,
      'stream': true,
      'store': includeTools || _previousInteractionId != null,
      if (isNativeImageModel) 'response_modalities': const ['text', 'image'],
      if (built.system.isNotEmpty) 'system_instruction': built.system,
      'generation_config': {
        'max_output_tokens': _effectiveMaxTokens(request.maxTokens),
        if (!isNativeImageModel) ...{
          'thinking_level': request.thinkingMode ? 'high' : 'low',
          'thinking_summaries': request.thinkingMode ? 'auto' : 'none',
        },
        if (_supportsSamplingParams(request.model))
          'temperature': request.temperature,
        if (includeTools) 'tool_choice': _toolChoice(request.toolChoice),
      },
      if (includeTools)
        'tools': request.tools
            .map(
              (tool) => {
                'type': 'function',
                'name': tool.name,
                'description': tool.description,
                'parameters': tool.inputSchema,
              },
            )
            .toList(),
      if (_previousInteractionId != null)
        'previous_interaction_id': _previousInteractionId,
    };

    httpRequest.body = jsonEncode(body);
    return httpRequest;
  }

  ({List<Map<String, dynamic>> input, String system}) _buildInput(
    AIRequest request,
  ) {
    final system = StringBuffer();
    final input = <Map<String, dynamic>>[];

    if (_previousInteractionId == null) {
      for (final message in request.messages) {
        switch (message.role) {
          case AIMessageRole.system:
            if (system.isNotEmpty) system.write('\n\n');
            system.write(message.content);
          case AIMessageRole.user:
            input.add({
              'type': 'user_input',
              'content': _encodeGeminiUserParts(message),
            });
          case AIMessageRole.assistant:
            if (message.content.trim().isNotEmpty) {
              input.add({
                'type': 'model_output',
                'content': [
                  {'type': 'text', 'text': message.content},
                ],
              });
            }
            for (final call in message.toolCalls) {
              input.add({
                'type': 'function_call',
                'id': call.id,
                'name': call.name,
                'arguments': _decodeArguments(call.argumentsJson),
              });
            }
          case AIMessageRole.tool:
            input.add(_functionResultStep(message));
        }
      }
      return (input: input, system: system.toString());
    }

    /*
     * Subsequent turns only need the new tool results; the interaction state
     * carries the prior user/model/thought/function_call steps. A user message
     * appended after the last tool result is new in this turn and must be sent
     * as well, otherwise it is silently dropped.
     */
    var lastToolIndex = -1;
    for (var index = 0; index < request.messages.length; index++) {
      if (request.messages[index].role == AIMessageRole.tool) {
        lastToolIndex = index;
      }
    }
    for (var index = 0; index < request.messages.length; index++) {
      final message = request.messages[index];
      if (message.role == AIMessageRole.system) {
        if (system.isNotEmpty) system.write('\n\n');
        system.write(message.content);
      } else if (message.role == AIMessageRole.tool) {
        final callId = message.toolCallId ?? '';
        if (callId.isNotEmpty && _sentToolResultIds.contains(callId)) {
          continue;
        }
        input.add(_functionResultStep(message));
      } else if (message.role == AIMessageRole.user &&
          index > lastToolIndex) {
        input.add({
          'type': 'user_input',
          'content': _encodeGeminiUserParts(message),
        });
      }
    }

    return (input: input, system: system.toString());
  }

  List<Map<String, dynamic>> _encodeGeminiUserParts(AIMessage message) {
    if (!message.hasMedia) {
      return [
        {'type': 'text', 'text': message.content},
      ];
    }
    final content = <Map<String, dynamic>>[];
    for (final part in message.parts) {
      switch (part) {
        case AITextPart(:final text):
          if (text.isNotEmpty) {
            content.add({'type': 'text', 'text': text});
          }
        case AIMediaPart():
          final geminiType = switch (part.mediaType) {
            AIMediaType.image => 'image',
            AIMediaType.video => 'video',
            AIMediaType.audio => 'audio',
            AIMediaType.pdf => 'document',
          };
          content.add({
            'type': geminiType,
            'mime_type': part.mimeType,
            if (part.base64Data.isNotEmpty) 'data': part.base64Data,
            if (part.base64Data.isEmpty && part.hasHttpUrl) 'uri': part.url!,
          });
      }
    }
    if (content.isEmpty) {
      content.add({'type': 'text', 'text': message.content});
    }
    return content;
  }

  int _effectiveMaxTokens(int maxTokens) {
    // Synchronous Interactions requests are capped at 64K output tokens.
    if (maxTokens <= 0) return 1;
    if (maxTokens > 65536) return 65536;
    return maxTokens;
  }

  bool _supportsSamplingParams(String model) {
    final name = _normalizeModel(model);
    return !(name.startsWith('gemini-4') ||
        name.startsWith('gemini-3.6') ||
        name.startsWith('gemini-3.7') ||
        name.startsWith('gemini-3.8'));
  }

  void _markToolResultsSent(List<AIMessage> messages) {
    for (final message in messages) {
      if (message.role != AIMessageRole.tool) continue;
      final callId = message.toolCallId;
      if (callId != null && callId.isNotEmpty) {
        _sentToolResultIds.add(callId);
      }
    }
  }

  String _normalizeModel(String model) {
    final trimmed = model.trim();
    return trimmed.startsWith('models/')
        ? trimmed.substring('models/'.length)
        : trimmed;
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

  Map<String, dynamic> _functionResultStep(AIMessage message) {
    final name = message.name ?? '';
    final List<Map<String, dynamic>> resultBlocks;
    if (message.hasMedia) {
      final hasTextPart = message.parts.any((p) => p is AITextPart);
      resultBlocks = [
        if (!hasTextPart && message.content.isNotEmpty)
          {'type': 'text', 'text': message.content},
        ..._encodeGeminiUserParts(message),
      ];
    } else {
      resultBlocks = [
        {'type': 'text', 'text': message.content},
      ];
    }
    return {
      'type': 'function_result',
      'name': name,
      'call_id': message.toolCallId ?? '',
      'result': resultBlocks,
      if (message.isError) 'is_error': true,
    };
  }

  String _toolChoice(AIToolChoice choice) {
    switch (choice) {
      case AIToolChoice.auto:
        return 'auto';
      case AIToolChoice.none:
        return 'none';
      case AIToolChoice.required:
        return 'any';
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

    var uri = Uri.tryParse(raw);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Invalid API endpoint',
      );
    }

    var path = uri.path;
    final modelsIndex = path.indexOf('/models/');
    if (modelsIndex >= 0) {
      path = path.substring(0, modelsIndex);
    }
    if (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    if (path.endsWith('/models')) {
      path = path.substring(0, path.length - '/models'.length);
    }
    if (!path.endsWith('/interactions')) {
      path = '$path/interactions';
    }

    return uri.replace(path: path);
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

  AIError _errorFromPayload(dynamic error) {
    if (error is Map) {
      final message = error['message']?.toString() ?? 'Provider error';
      final code = error['code'];
      final status = error['status']?.toString() ?? '';
      var numericCode = code is num ? code.toInt() : null;

      final AIErrorType type;
      if (numericCode == 401 ||
          numericCode == 403 ||
          status == 'UNAUTHENTICATED' ||
          status == 'PERMISSION_DENIED') {
        type = AIErrorType.authentication;
      } else if (numericCode == 429 || status == 'RESOURCE_EXHAUSTED') {
        type = AIErrorType.rateLimit;
        numericCode ??= 429;
      } else if ((numericCode != null && numericCode >= 500) ||
          status == 'INTERNAL' ||
          status == 'UNAVAILABLE') {
        type = AIErrorType.server;
        numericCode ??= status == 'UNAVAILABLE' ? 503 : 500;
      } else {
        type = AIErrorType.invalidResponse;
      }

      return AIError(type: type, message: message, statusCode: numericCode);
    }

    return AIError(
      type: AIErrorType.invalidResponse,
      message: error.toString(),
    );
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
