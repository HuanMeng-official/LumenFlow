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
import 'chat_completions_profile.dart';
import 'image_generation_client.dart';
import 'markdown_image_stream_extractor.dart';

abstract class AIStreamingProvider {
  Stream<AIStreamEvent> stream(AIRequest request);
}

/// Optional capability for providers that keep per-run tool-loop state
/// (Claude thinking blocks, Gemini interaction ids).
abstract class ResettableStreamingProvider implements AIStreamingProvider {
  void resetState();
}

/// Marker interface for providers that require `tools` definitions to remain
/// present alongside `tool_choice: none` whenever tool history exists in
/// `messages` (e.g., Anthropic Messages API and Gemini Interactions API).
abstract class ToolChoiceNoneRequiresToolsProvider
    implements AIStreamingProvider {}

class _ToolCallBuilder {
  String? id;
  String name = '';
  final StringBuffer arguments = StringBuffer();
}

/// Streams an OpenAI Chat Completions request with optional tool definitions.
class ChatCompletionsToolProvider implements AIStreamingProvider {
  ChatCompletionsToolProvider({
    required this.profile,
    http.Client Function()? clientFactory,
    this.connectionTimeout = const Duration(seconds: 30),
    this.streamingTimeout = const Duration(minutes: 5),
    this.retryBaseDelay = const Duration(seconds: 1),
    this.maxRetries = 3,
  }) : _clientFactory = clientFactory ?? http.Client.new,
       _hasCustomClientFactory = clientFactory != null;

  final ChatCompletionsProfile profile;
  final http.Client Function() _clientFactory;
  final bool _hasCustomClientFactory;
  final Duration connectionTimeout;
  final Duration streamingTimeout;
  final Duration retryBaseDelay;
  final int maxRetries;

  @override
  Stream<AIStreamEvent> stream(AIRequest request) async* {
    request.cancellationToken?.throwIfCancelled();

    if (isDedicatedOpenAiImageModel(request.model)) {
      yield* OpenAiImagesApiClient(
        clientFactory: _hasCustomClientFactory ? _clientFactory : null,
      ).stream(request, extraHeaders: profile.extraHeaders(request));
      return;
    }

    yield* interceptRelayMarkdownImages(
      _streamChatCompletions(request),
      model: request.model,
      endpoint: request.endpoint,
      clientFactory: _hasCustomClientFactory ? _clientFactory : null,
      cancellationToken: request.cancellationToken,
    );
  }

  Stream<AIStreamEvent> _streamChatCompletions(AIRequest request) async* {
    request.cancellationToken?.throwIfCancelled();

    if (!profile.supportsTools && request.tools.isNotEmpty) {
      throw const AIError(
        type: AIErrorType.unsupported,
        message: 'Provider does not support tools',
      );
    }

    var includeStreamUsage = profile.supportsStreamUsageOption;

    for (var attempt = 0; ; attempt++) {
      request.cancellationToken?.throwIfCancelled();

      final client = _clientFactory();
      final removeClientCancel = request.cancellationToken?.addListener(
        client.close,
      );
      final toolBuilders = <int, _ToolCallBuilder>{};
      final decoder = SseDecoder();
      final reasoningBuffer = StringBuffer();
      TokenUsage? latestUsage;
      var sawTerminal = false;
      var hasYielded = false;

      try {
        final response = await _sendOnce(
          client,
          request,
          includeStreamUsage: includeStreamUsage,
        );
          final contentType = (response.headers['content-type'] ??
                  response.headers['Content-Type'] ??
                  '')
              .toLowerCase();

          if (contentType.contains('application/json')) {
            final body = await readBoundedUtf8Stream(
              response.stream,
              timeout: streamingTimeout,
              token: request.cancellationToken,
            );
            await for (final event in _parseNonStreamingBody(
              body,
              toolBuilders,
            )) {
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
                  await for (final callEvent in _emitToolCalls(toolBuilders)) {
                    hasYielded = true;
                    yield callEvent;
                  }
                  if (latestUsage != null && latestUsage.hasData) {
                    hasYielded = true;
                    yield AIUsageEvent(latestUsage);
                  }
                  return;
                }

                final parsed = _parseData(data, toolBuilders, reasoningBuffer);
                if (parsed.terminal) sawTerminal = true;
                if (parsed.usage != null && parsed.usage!.hasData) {
                  latestUsage = parsed.usage;
                }
                for (final parsedEvent in parsed.events) {
                  hasYielded = true;
                  yield parsedEvent;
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

              final parsed = _parseData(data, toolBuilders, reasoningBuffer);
              if (parsed.terminal) sawTerminal = true;
              if (parsed.usage != null && parsed.usage!.hasData) {
                latestUsage = parsed.usage;
              }
              for (final parsedEvent in parsed.events) {
                hasYielded = true;
                yield parsedEvent;
              }
            }

            if (!sawTerminal) {
              throw const AIError(
                type: AIErrorType.invalidResponse,
                message: 'Stream ended before completion',
              );
            }

            await for (final callEvent in _emitToolCalls(toolBuilders)) {
              hasYielded = true;
              yield callEvent;
            }
            if (latestUsage != null && latestUsage.hasData) {
              hasYielded = true;
              yield AIUsageEvent(latestUsage);
            }
            return;
          } finally {
            removeStreamCancel?.call();
            await iterator.cancel();
          }
        } catch (error) {
          final aiError = _normalizeStreamError(error);
          if (!hasYielded &&
              includeStreamUsage &&
              _isUnsupportedStreamOptionsError(aiError)) {
            includeStreamUsage = false;
            attempt--;
            continue;
          }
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

  Stream<AIStreamEvent> _parseNonStreamingBody(
    String body,
    Map<int, _ToolCallBuilder> builders,
  ) async* {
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

    final error = json['error'];
    if (error != null) {
      throw _errorFromPayload(error);
    }

    final choices = json['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Response contains no choices',
      );
    }

    final choice = choices.first;
    if (choice is! Map) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Invalid choice in response',
      );
    }

    final message = choice['message'];
    if (message is! Map) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Response contains no message',
      );
    }

    final messageMap = message.cast<String, dynamic>();
    final reasoning = profile.reasoningDelta(messageMap);
    if (reasoning != null && reasoning.isNotEmpty) {
      yield AIReasoningDelta(reasoning);
    }

    final content = messageMap['content'];
    if (content is String && content.isNotEmpty) {
      yield AIAnswerDelta(content);
    } else if (content is List) {
      for (final event in _extractInlineContentParts(content)) {
        yield event;
      }
    }
    for (final imgEvent in _extractChatImages(messageMap['images'])) {
      yield imgEvent;
    }

    final toolCalls = messageMap['tool_calls'];
    if (toolCalls is List) {
      var index = 0;
      for (final raw in toolCalls) {
        if (raw is! Map) continue;
        final map = raw.cast<String, dynamic>();
        final function = map['function'];
        if (function is! Map) continue;

        final name = function['name']?.toString() ?? '';
        if (name.isEmpty) continue;

        final id = map['id']?.toString() ?? 'call_$index';
        final arguments = function['arguments']?.toString() ?? '';
        builders[index++] = _ToolCallBuilder()
          ..id = id
          ..name = name
          ..arguments.write(arguments);
      }
    }

    yield* _emitToolCalls(builders);
    final usage = TokenUsage.fromProviderMap(json['usage']);
    if (usage != null && usage.hasData) {
      yield AIUsageEvent(usage);
    }
  }

  ({List<AIStreamEvent> events, bool terminal, TokenUsage? usage}) _parseData(
    String data,
    Map<int, _ToolCallBuilder> builders,
    StringBuffer reasoningBuffer,
  ) {
    dynamic json;
    try {
      json = jsonDecode(data);
    } catch (_) {
      return (events: const [], terminal: false, usage: null);
    }
    if (json is! Map) {
      return (events: const [], terminal: false, usage: null);
    }

    final error = json['error'];
    if (error != null) {
      throw _errorFromPayload(error);
    }

    final usage = TokenUsage.fromProviderMap(json['usage']);

    final choices = json['choices'];
    if (choices is! List || choices.isEmpty) {
      return (events: const [], terminal: false, usage: usage);
    }

    final choice = choices.first;
    if (choice is! Map) {
      return (events: const [], terminal: false, usage: usage);
    }

    final finishReason = choice['finish_reason'];
    final terminal = finishReason is String && finishReason.isNotEmpty;
    final delta = choice['delta'];
    if (delta is! Map) {
      return (events: const [], terminal: terminal, usage: usage);
    }

    final deltaMap = delta.cast<String, dynamic>();
    final events = <AIStreamEvent>[];

    final reasoning = _extractReasoningDelta(deltaMap, reasoningBuffer);
    if (reasoning != null && reasoning.isNotEmpty) {
      events.add(AIReasoningDelta(reasoning));
    }

    final content = deltaMap['content'];
    if (content is String && content.isNotEmpty) {
      events.add(AIAnswerDelta(content));
    } else if (content is List) {
      events.addAll(_extractInlineContentParts(content));
    }
    events.addAll(_extractChatImages(deltaMap['images']));

    final toolCalls = deltaMap['tool_calls'];
    if (toolCalls is List) {
      for (final raw in toolCalls) {
        if (raw is! Map) continue;
        final map = raw.cast<String, dynamic>();
        final index = (map['index'] as num?)?.toInt() ?? 0;
        final builder = builders.putIfAbsent(index, _ToolCallBuilder.new);

        final id = map['id'];
        if (id is String && id.isNotEmpty) {
          builder.id = id;
        }

        final function = map['function'];
        if (function is Map) {
          final name = function['name'];
          if (name is String && name.isNotEmpty) {
            builder.name = name;
          }
          final arguments = function['arguments'];
          if (arguments is String) {
            builder.arguments.write(arguments);
          }
        }
      }
    }

    return (events: events, terminal: terminal, usage: usage);
  }

  List<AIStreamEvent> _extractInlineContentParts(List<dynamic> parts) {
    final events = <AIStreamEvent>[];
    for (final raw in parts) {
      if (raw is! Map) continue;
      final map = raw.cast<String, dynamic>();
      final type = map['type']?.toString();
      if (type == 'text') {
        final text = map['text']?.toString();
        if (text != null && text.isNotEmpty) {
          events.add(AIAnswerDelta(text));
        }
      } else if (type == 'image_url' || type == 'image') {
        events.addAll(_extractChatImages([map]));
      }
    }
    return events;
  }

  List<AIStreamEvent> _extractChatImages(dynamic rawImages) {
    if (rawImages is! List) return const [];
    final events = <AIStreamEvent>[];
    for (final raw in rawImages) {
      if (raw is! Map) continue;
      final map = raw.cast<String, dynamic>();
      final imageUrl = map['image_url'];
      final rawUrl = imageUrl is Map
          ? imageUrl['url']?.toString()
          : (imageUrl ?? map['url'])?.toString();
      final parsedUri = parseImageDataUri(rawUrl);
      if (parsedUri != null) {
        events.add(
          AIGeneratedImageEvent(
            base64Data: parsedUri.base64Data,
            mimeType: parsedUri.mimeType,
          ),
        );
        continue;
      }
      final b64 = (map['b64_json'] ?? map['data'])?.toString().trim();
      if (b64 != null && b64.isNotEmpty) {
        final mime = (map['mime_type'] ?? map['mimeType'])?.toString().trim();
        events.add(
          AIGeneratedImageEvent(
            base64Data: b64,
            mimeType: (mime != null && mime.isNotEmpty) ? mime : 'image/png',
          ),
        );
      }
    }
    return events;
  }

  String? _extractReasoningDelta(
    Map<String, dynamic> deltaMap,
    StringBuffer reasoningBuffer,
  ) {
    if (profile.id == 'minimax') {
      final reasoningContent = deltaMap['reasoning_content'];
      if (reasoningContent is String && reasoningContent.isNotEmpty) {
        reasoningBuffer.write(reasoningContent);
        return reasoningContent;
      }

      final details = deltaMap['reasoning_details'];
      if (details is List) {
        final full = StringBuffer();
        for (final item in details) {
          if (item is Map) {
            final text = item['text'];
            if (text is String && text.isNotEmpty) {
              full.write(text);
            }
          }
        }
        final next = full.toString();
        if (next.isEmpty) return null;
        final current = reasoningBuffer.toString();
        if (next == current) return null;
        if (next.startsWith(current)) {
          final delta = next.substring(current.length);
          reasoningBuffer.write(delta);
          return delta;
        }
        reasoningBuffer
          ..clear()
          ..write(next);
        return next;
      }
      return null;
    }

    return profile.reasoningDelta(deltaMap);
  }

  AIError _errorFromPayload(dynamic error) {
    if (error is Map) {
      final message = error['message']?.toString() ?? 'Provider error';
      final code = (error['code'] as num?)?.toInt();
      final AIErrorType type;
      if (code == 429) {
        type = AIErrorType.rateLimit;
      } else if (code != null && code >= 500) {
        type = AIErrorType.server;
      } else {
        type = AIErrorType.invalidResponse;
      }
      return AIError(type: type, message: message, statusCode: code);
    }
    return AIError(
      type: AIErrorType.invalidResponse,
      message: error.toString(),
    );
  }

  Stream<AIStreamEvent> _emitToolCalls(
    Map<int, _ToolCallBuilder> builders,
  ) async* {
    final calls = _buildToolCalls(builders);
    if (calls.isNotEmpty) {
      yield AIToolCallsComplete(calls);
    }
  }

  List<AIToolCall> _buildToolCalls(Map<int, _ToolCallBuilder> builders) {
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
          id: builder.id ?? 'call_$index',
          name: builder.name,
          argumentsJson: argumentsJson,
        ),
      );
    }

    return calls;
  }

  Future<http.StreamedResponse> _sendOnce(
    http.Client client,
    AIRequest request, {
    required bool includeStreamUsage,
  }) async {
    try {
      final response = await raceWithCancellation(
        client
            .send(
              _buildRequest(request, includeStreamUsage: includeStreamUsage),
            )
            .timeout(connectionTimeout),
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

  bool _isUnsupportedStreamOptionsError(AIError error) {
    if (error.statusCode != 400 && error.statusCode != 422) return false;
    final lower = error.message.toLowerCase();
    return lower.contains('stream_options') ||
        lower.contains('include_usage') ||
        lower.contains('extra_forbidden') ||
        lower.contains('unknown field') ||
        lower.contains('unrecognized request argument');
  }

  http.Request _buildRequest(
    AIRequest request, {
    required bool includeStreamUsage,
  }) {
    final uri = _resolveUrl(request.endpoint);
    final httpRequest = http.Request('POST', uri)..followRedirects = false;

    httpRequest.headers['Content-Type'] = 'application/json';
    httpRequest.headers['Accept'] = 'text/event-stream, application/json';
    if (request.apiKey.isNotEmpty) {
      httpRequest.headers['Authorization'] = 'Bearer ${request.apiKey}';
    }
    httpRequest.headers.addAll(profile.extraHeaders(request));
    httpRequest.headers.addAll(request.headers);

    final temperature = profile.temperature(request);
    final serializedMessages = <Map<String, dynamic>>[];
    final pendingToolMedia = <AIMediaPart>[];

    void flushToolMedia() {
      if (pendingToolMedia.isEmpty) return;
      final mediaMessage = AIMessage.user(
        '',
        parts: <AIContentPart>[
          const AITextPart(
            'Attached visual output from the preceding tool call(s):',
          ),
          ...pendingToolMedia,
        ],
      );
      serializedMessages.add(
        mediaMessage.toOpenAIJson(
          supportsVideoUrl: profile.supportsVideoUrl,
          supportsFileUrl: profile.supportsFileUrl,
          supportsInputAudio: profile.supportsInputAudio,
        ),
      );
      pendingToolMedia.clear();
    }

    for (final message in request.messages) {
      if (message.role != AIMessageRole.tool) {
        flushToolMedia();
      }
      serializedMessages.add(
        message.toOpenAIJson(
          includeReasoningContent: profile.replaysReasoningContent,
          omitEmptyReasoning: profile.omitEmptyReasoningReplay,
          supportsVideoUrl: profile.supportsVideoUrl,
          supportsFileUrl: profile.supportsFileUrl,
          supportsInputAudio: profile.supportsInputAudio,
        ),
      );
      if (message.role == AIMessageRole.tool && message.hasMedia) {
        pendingToolMedia.addAll(message.parts.whereType<AIMediaPart>());
      }
    }
    flushToolMedia();

    final body = <String, dynamic>{
      'model': request.model,
      'messages': serializedMessages,
      'stream': true,
      if (includeStreamUsage) 'stream_options': const {'include_usage': true},
      profile.tokenField: request.maxTokens,
      'temperature': ?temperature,
    };

    body.addAll(profile.thinkingFields(request));
    body.addAll(profile.extraFields(request));

    if (request.tools.isNotEmpty) {
      body['tools'] = request.tools.map((t) => t.toOpenAIJson()).toList();
      if (!request.thinkingMode || profile.supportsToolChoiceWithThinking) {
        body['tool_choice'] = request.toolChoice.name;
      }
    }

    httpRequest.body = jsonEncode(body);
    return httpRequest;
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

    final path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    if (path.endsWith(profile.path)) {
      return uri;
    }

    return uri.replace(path: '$path${profile.path}');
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
