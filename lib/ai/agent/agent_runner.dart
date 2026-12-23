import '../contracts/ai_content_part.dart';
import '../contracts/ai_error.dart';
import '../contracts/ai_message.dart';
import '../contracts/cancellation_token.dart';
import '../contracts/ai_request.dart';
import '../contracts/ai_stream_event.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../providers/chat_completions_tool_provider.dart';
import '../tools/builtin_global_memory_tool.dart';
import '../tools/builtin_image_generation_tool.dart';
import '../tools/builtin_memory_note_tool.dart';

/// Alternates model calls and tool executions until the model produces a
/// final answer or the iteration budget is exhausted.
class AgentRunner {
  AgentRunner({
    required this.provider,
    required this.executor,
    this.maxIterations = 5,
    this.maxToolCallsPerRound = 16,
    this.silentSideEffectTools = defaultSilentSideEffectTools,
  });

  /// 纯写入型静默记忆工具：当模型在同一轮已向用户输出回复正文，且本轮调用的
  /// 全部工具均属于此集合并执行成功时，直接结束本轮，避免再请求模型导致重复输出。
  static const Set<String> defaultSilentSideEffectTools = <String>{
    GlobalMemoryTool.saveToolName,
    GlobalMemoryTool.forgetToolName,
    MemoryNoteTool.toolName,
  };

  final AIStreamingProvider provider;
  final AIToolExecutor executor;
  final int maxIterations;
  final int maxToolCallsPerRound;
  final Set<String> silentSideEffectTools;

  Stream<AIStreamEvent> run(AIRequest request) async* {
    // Provider instances keep tool-loop state (Claude thinking blocks, Gemini
    // interaction ids); reset it so a reused instance cannot leak a previous
    // conversation into this run.
    final resettable = provider;
    if (resettable is ResettableStreamingProvider) {
      resettable.resetState();
    }

    final messages = List<AIMessage>.from(request.messages);
    final tools = request.tools.isNotEmpty ? request.tools : executor.tools;
    var hasEmittedAnswer = false;
    var lastEmittedEndsWithNewline = true;

    for (var iteration = 0; iteration < maxIterations; iteration++) {
      final currentRequest = request.copyWith(
        messages: messages,
        tools: tools,
        toolChoice:
            iteration == 0 ? request.toolChoice : AIToolChoice.auto,
      );

      final answer = StringBuffer();
      final reasoning = StringBuffer();
      var toolCalls = const <AIToolCall>[];
      var emittedAnswerInThisRound = false;

      await for (final event in provider.stream(currentRequest)) {
        if (event is AIAnswerDelta) {
          if (event.text.isNotEmpty) {
            if (!emittedAnswerInThisRound &&
                hasEmittedAnswer &&
                !lastEmittedEndsWithNewline &&
                !event.text.startsWith('\n')) {
              yield const AIAnswerDelta('\n\n');
            }
            emittedAnswerInThisRound = true;
            hasEmittedAnswer = true;
            lastEmittedEndsWithNewline = event.text.endsWith('\n');
          }
          answer.write(event.text);
          yield event;
        } else if (event is AIReasoningDelta) {
          reasoning.write(event.text);
          yield event;
        } else if (event is AIToolCallsComplete) {
          toolCalls = event.calls;
          yield event;
        } else {
          yield event;
        }
      }

      if (toolCalls.isEmpty) {
        return;
      }

      final isLastIteration = iteration == maxIterations - 1;
      messages.add(
        AIMessage.assistant(
          answer.toString(),
          reasoningContent: reasoning.toString(),
          toolCalls: toolCalls,
        ),
      );

      final executedResults = <AIToolResult>[];
      for (var index = 0; index < toolCalls.length; index++) {
        final call = toolCalls[index];
        request.cancellationToken?.throwIfCancelled();
        AIToolResult result;
        if (index >= maxToolCallsPerRound) {
          result = AIToolResult(
            toolCallId: call.id,
            name: call.name,
            content:
                'Tool call skipped: exceeded per-round limit of $maxToolCallsPerRound calls.',
            isError: true,
          );
        } else {
          try {
            result = await _executeTool(call, request.cancellationToken);
          } catch (error) {
            if (error is AIError && error.type == AIErrorType.cancelled) {
              rethrow;
            }
            result = AIToolResult(
              toolCallId: call.id,
              name: call.name,
              content: error.toString(),
              isError: true,
            );
          }
        }

        executedResults.add(result);
        if (result.name == BuiltInImageGenerationTool.toolName &&
            !result.isError &&
            result.parts.isNotEmpty) {
          for (final part in result.parts) {
            if (part is AIMediaPart &&
                part.mediaType == AIMediaType.image &&
                part.base64Data.isNotEmpty) {
              yield AIGeneratedImageEvent(
                base64Data: part.base64Data,
                mimeType: part.mimeType,
              );
            }
          }
          // 图像已作为独立 AIGeneratedImageEvent 渲染到气泡大图，不向对话模型回灌原始字节，
          // 既省 Token 又兼容不支持图片工具结果的纯文本对话模型。
          final lightResult = AIToolResult(
            toolCallId: result.toolCallId,
            name: result.name,
            content: result.content,
            isError: result.isError,
          );
          yield AIToolResultEvent(call: call, result: lightResult);
          messages.add(
            AIMessage.tool(
              toolCallId: call.id,
              name: call.name,
              content: lightResult.content,
              isError: lightResult.isError,
            ),
          );
        } else {
          yield AIToolResultEvent(call: call, result: result);
          messages.add(
            AIMessage.tool(
              toolCallId: call.id,
              name: call.name,
              content: result.content,
              parts: result.parts,
              isError: result.isError,
            ),
          );
        }
      }

      final hasSubstantiveAnswer = answer.toString().trim().isNotEmpty;
      final onlySucceededSilentTools =
          executedResults.isNotEmpty &&
          executedResults.every(
            (result) =>
                !result.isError && silentSideEffectTools.contains(result.name),
          );
      if (hasSubstantiveAnswer && onlySucceededSilentTools) {
        return;
      }

      if (isLastIteration) {
        request.cancellationToken?.throwIfCancelled();
        // Give the model one tool-free turn to summarize the tool results
        // instead of failing the whole request at the iteration limit.
        // 在最后一条 tool 结果中明确告知工具调用轮次已达上限，避免 DeepSeek 等
        // 模型在 tools 被清空后仍输出原始 <｜DSML｜...> 工具调用标记。
        final finalMessages = List<AIMessage>.from(messages);
        if (finalMessages.isNotEmpty &&
            finalMessages.last.role == AIMessageRole.tool) {
          final lastTool = finalMessages.last;
          finalMessages[finalMessages.length - 1] = AIMessage.tool(
            toolCallId: lastTool.toolCallId ?? '',
            name: lastTool.name,
            content:
                '${lastTool.content}\n\n[System note: Tool call limit reached. Do not call any more tools or emit tool-call markup; answer the user directly based on the gathered information.]',
            isError: lastTool.isError,
          );
        }
        final finalRequest = request.copyWith(
          messages: finalMessages,
          tools: const [],
          toolChoice: AIToolChoice.none,
        );
        var emittedAnswerInFinal = false;
        await for (final event in provider.stream(finalRequest)) {
          if (event is AIAnswerDelta) {
            if (event.text.isNotEmpty) {
              if (!emittedAnswerInFinal &&
                  hasEmittedAnswer &&
                  !lastEmittedEndsWithNewline &&
                  !event.text.startsWith('\n')) {
                yield const AIAnswerDelta('\n\n');
              }
              emittedAnswerInFinal = true;
              hasEmittedAnswer = true;
              lastEmittedEndsWithNewline = event.text.endsWith('\n');
            }
            yield event;
          } else if (event is AIReasoningDelta || event is AIUsageEvent) {
            yield event;
          }
        }
        return;
      }
    }

    throw const AIError(
      type: AIErrorType.invalidResponse,
      message: 'Tool call limit reached',
    );
  }

  Future<AIToolResult> _executeTool(
    AIToolCall call,
    CancellationToken? token,
  ) {
    token?.throwIfCancelled();
    final future = executor.execute(call);
    if (token == null) return future;
    return Future.any<AIToolResult>([
      future,
      token.whenCancelled.then<AIToolResult>((_) {
        throw const AIError(
          type: AIErrorType.cancelled,
          message: 'Request cancelled',
        );
      }),
    ]);
  }
}
