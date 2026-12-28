import 'dart:async';

import '../ai/agent/agent_runner.dart';
import '../ai/contracts/ai_content_part.dart';
import '../ai/contracts/ai_message.dart';
import '../ai/contracts/ai_request.dart';
import '../ai/contracts/ai_stream_event.dart';
import '../ai/contracts/ai_tool.dart';
import '../ai/contracts/ai_tool_executor.dart';
import '../ai/contracts/cancellation_token.dart';
import '../ai/providers/ai_provider_factory.dart';
import '../ai/providers/chat_completions_tool_provider.dart';
import '../models/active_platform_config.dart';
import '../models/message.dart';

/// Unified execution bridge between [AIService] and the four protocol providers
/// (ChatCompletionsToolProvider, ResponsesToolProvider,
/// ClaudeToolProvider, GeminiToolProvider).
///
/// Handles both multimodal turns and multi-step tool calling, and wires stream
/// cancellation directly into [CancellationToken] so stopping a response
/// immediately aborts in-flight HTTP retries, SSE reads, and tool calls.
class ToolChatService {
  ToolChatService({
    required this.executor,
    this._providerFactory,
    this.maxIterations = 5,
  });

  final AIToolExecutor executor;
  final AIStreamingProvider Function(ActivePlatformConfig config)?
  _providerFactory;
  final int maxIterations;

  Stream<Map<String, dynamic>> run({
    required ActivePlatformConfig config,
    required String message,
    List<AIContentPart> userParts = const [],
    required List<Message> history,
    required String systemPrompt,
    required double temperature,
    required int maxTokens,
    required bool thinkingMode,
    required bool enableHistory,
    required int historyContextLength,
    String? imageModeration,
    CancellationToken? cancellationToken,
  }) {
    final token = cancellationToken ?? CancellationToken();
    final controller = StreamController<Map<String, dynamic>>();
    StreamSubscription<AIStreamEvent>? innerSubscription;
    var streamFinished = false;

    controller.onListen = () {
      try {
        final provider =
            _providerFactory?.call(config) ??
            AIProviderFactory.create(config.apiType);

        final request = _buildRequest(
          config: config,
          message: message,
          userParts: userParts,
          history: history,
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
          thinkingMode: thinkingMode,
          enableHistory: enableHistory,
          historyContextLength: historyContextLength,
          imageModeration: imageModeration,
          cancellationToken: token,
        );

        final runner = AgentRunner(
          provider: provider,
          executor: executor,
          maxIterations: maxIterations,
        );

        innerSubscription = runner.run(request).listen(
          (event) {
            if (controller.isClosed) return;
            if (event is AIReasoningDelta) {
              controller.add({'type': 'reasoning', 'content': event.text});
            } else if (event is AIAnswerDelta) {
              controller.add({'type': 'answer', 'content': event.text});
            } else if (event is AIToolCallsComplete) {
              for (final call in event.calls) {
                controller.add({
                  'type': 'tool_call',
                  'id': call.id,
                  'name': call.name,
                  'arguments': call.argumentsJson,
                });
              }
            } else if (event is AIToolResultEvent) {
              AIMediaPart? previewImage;
              for (final part in event.result.parts) {
                if (part is AIMediaPart &&
                    part.mediaType == AIMediaType.image &&
                    part.base64Data.isNotEmpty) {
                  previewImage = part;
                  break;
                }
              }
              controller.add({
                'type': 'tool_result',
                'id': event.call.id,
                'name': event.result.name,
                'content': event.result.content,
                'isError': event.result.isError,
                if (previewImage != null)
                  'previewImageBase64': previewImage.base64Data,
                if (previewImage != null)
                  'previewMimeType': previewImage.mimeType,
              });
            } else if (event is AIUsageEvent) {
              controller.add({
                'type': 'usage',
                'usage': event.usage.toJson(),
              });
            } else if (event is AIGeneratedImageEvent) {
              controller.add({
                'type': 'image',
                'base64': event.base64Data,
                'mimeType': event.mimeType,
                if (event.revisedPrompt != null &&
                    event.revisedPrompt!.isNotEmpty)
                  'revisedPrompt': event.revisedPrompt,
              });
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            streamFinished = true;
            if (!controller.isClosed) {
              controller.addError(error, stackTrace);
            }
          },
          onDone: () {
            streamFinished = true;
            innerSubscription = null;
            if (!controller.isClosed) {
              controller.close();
            }
          },
        );
      } catch (error, stackTrace) {
        streamFinished = true;
        if (!controller.isClosed) {
          controller.addError(error, stackTrace);
          controller.close();
        }
      }
    };

    controller.onPause = () {
      innerSubscription?.pause();
    };

    controller.onResume = () {
      innerSubscription?.resume();
    };

    controller.onCancel = () {
      // 仅在调用方主动中断流时触发取消令牌；上游自然结束触发的 onCancel 不应误标记为已取消。
      if (!streamFinished) {
        token.cancel();
      }
      final cancelFuture = innerSubscription?.cancel();
      innerSubscription = null;
      return cancelFuture;
    };

    return controller.stream;
  }

  /// Runs a single-turn (tool-free or tool-capable) request and collects the
  /// aggregated reasoningContent and content.
  Future<Map<String, dynamic>> runToCompletion({
    required ActivePlatformConfig config,
    required String message,
    List<AIContentPart> userParts = const [],
    required List<Message> history,
    required String systemPrompt,
    required double temperature,
    required int maxTokens,
    required bool thinkingMode,
    required bool enableHistory,
    required int historyContextLength,
    CancellationToken? cancellationToken,
  }) async {
    final reasoning = StringBuffer();
    final content = StringBuffer();

    await for (final event in run(
      config: config,
      message: message,
      userParts: userParts,
      history: history,
      systemPrompt: systemPrompt,
      temperature: temperature,
      maxTokens: maxTokens,
      thinkingMode: thinkingMode,
      enableHistory: enableHistory,
      historyContextLength: historyContextLength,
      cancellationToken: cancellationToken,
    )) {
      final type = event['type'];
      final chunk = event['content']?.toString() ?? '';
      if (type == 'reasoning' && chunk.isNotEmpty) {
        reasoning.write(chunk);
      } else if (type == 'answer' && chunk.isNotEmpty) {
        content.write(chunk);
      }
    }

    return {
      'reasoningContent': reasoning.toString().trim(),
      'content': content.toString().trim(),
    };
  }

  AIRequest _buildRequest({
    required ActivePlatformConfig config,
    required String message,
    required List<AIContentPart> userParts,
    required List<Message> history,
    required String systemPrompt,
    required double temperature,
    required int maxTokens,
    required bool thinkingMode,
    required bool enableHistory,
    required int historyContextLength,
    String? imageModeration,
    required CancellationToken cancellationToken,
  }) {
    final messages = <AIMessage>[
      if (systemPrompt.isNotEmpty) AIMessage.system(systemPrompt),
    ];

    if (enableHistory) {
      final filtered = history
          .where(
            (msg) =>
                msg.status != MessageStatus.error &&
                msg.content.trim().isNotEmpty,
          )
          .toList();

      final maxMessages = historyContextLength * 2;
      final recent = maxMessages <= 0
          ? const <Message>[]
          : filtered.length > maxMessages
          ? filtered.sublist(filtered.length - maxMessages)
          : filtered;

      for (final historical in recent) {
        messages.add(
          historical.isUser
              ? AIMessage.user(historical.content)
              : AIMessage.assistant(
                  historical.content,
                  reasoningContent: historical.reasoningContent,
                ),
        );
      }
    }

    messages.add(AIMessage.user(message, parts: userParts));

    final sortedTools = List<AIToolDefinition>.from(executor.tools)
      ..sort((a, b) => a.name.compareTo(b.name));

    return AIRequest(
      model: config.model,
      endpoint: config.endpoint,
      apiKey: config.apiKey,
      messages: messages,
      temperature: temperature,
      maxTokens: maxTokens,
      thinkingMode: thinkingMode,
      // 工具定义位于提示词前缀最前部，按名称排序保证跨请求字节稳定。
      tools: sortedTools,
      toolChoice: sortedTools.isEmpty ? AIToolChoice.none : AIToolChoice.auto,
      imageModeration: imageModeration,
      cancellationToken: cancellationToken,
    );
  }
}
