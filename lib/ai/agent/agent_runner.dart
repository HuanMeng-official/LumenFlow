import 'dart:convert';

import '../contracts/ai_content_part.dart';
import '../contracts/ai_error.dart';
import '../contracts/ai_message.dart';
import '../contracts/cancellation_token.dart';
import '../contracts/ai_request.dart';
import '../contracts/ai_stream_event.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../providers/chat_completions_tool_provider.dart';
import '../tools/builtin_computer_use_tool.dart';
import '../tools/builtin_global_memory_tool.dart';
import '../tools/builtin_image_generation_tool.dart';
import '../tools/builtin_memory_note_tool.dart';
import '../tools/builtin_shell_tool.dart';
import '../transport/http_stream_utils.dart';

/// Alternates model calls and tool executions until the model produces a
/// final answer or the iteration budget is exhausted.
class AgentRunner {
  AgentRunner({
    required this.provider,
    required this.executor,
    this.maxIterations = 5,
    this.maxToolCallsPerRound = 16,
    this.maxConcurrentToolCalls = 5,
    this.silentSideEffectTools = defaultSilentSideEffectTools,
    this.serialOnlyTools = defaultSerialOnlyTools,
  });

  /// 纯写入型静默记忆工具：当模型在同一轮已向用户输出回复正文，且本轮调用的
  /// 全部工具均属于此集合并执行成功时，直接结束本轮，避免再请求模型导致重复输出。
  static const Set<String> defaultSilentSideEffectTools = <String>{
    GlobalMemoryTool.saveToolName,
    GlobalMemoryTool.forgetToolName,
    MemoryNoteTool.toolName,
  };

  /// 涉及本地进程、鼠标键盘或屏幕焦点的工具，同轮存在时保持串行执行以避免状态竞争与弹窗冲突。
  static const Set<String> defaultSerialOnlyTools = <String>{
    BuiltInShellTool.toolName,
    BuiltInComputerUseTool.toolName,
  };

  final AIStreamingProvider provider;
  final AIToolExecutor executor;
  final int maxIterations;
  final int maxToolCallsPerRound;
  final int maxConcurrentToolCalls;
  final Set<String> silentSideEffectTools;
  final Set<String> serialOnlyTools;

  Stream<AIStreamEvent> run(AIRequest request) async* {
    /*
     * Provider instances keep tool-loop state (Claude thinking blocks, Gemini
     * interaction ids); reset it so a reused instance cannot leak a previous
     * conversation into this run.
     */
    final resettable = provider;
    if (resettable is ResettableStreamingProvider) {
      resettable.resetState();
    }

    final messages = List<AIMessage>.from(request.messages);
    final tools = request.tools.isNotEmpty ? request.tools : executor.tools;
    var hasEmittedAnswer = false;
    var lastEmittedEndsWithNewline = true;
    var hasAttachedGeneratedImageParts = false;

    for (var iteration = 0; iteration < maxIterations; iteration++) {
      final answer = StringBuffer();
      final reasoning = StringBuffer();
      var toolCalls = const <AIToolCall>[];
      var emittedAnswerInThisRound = false;
      var emittedAnyEventInThisRound = false;

      while (true) {
        final currentRequest = request.copyWith(
          messages: messages,
          tools: tools,
          toolChoice:
              iteration == 0 ? request.toolChoice : AIToolChoice.auto,
        );

        try {
          await for (final event in provider.stream(currentRequest)) {
            emittedAnyEventInThisRound = true;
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
          // 一旦对话模型成功接收并完成了本轮流式响应，说明模型支持视觉输入，
          // 重置标记避免后续轮次因其他 400/413/422 错误误触发剥离图片重试。
          hasAttachedGeneratedImageParts = false;
          break;
        } catch (error) {
          /*
           * 兼容不支持视觉输入的纯文本对话模型：若刚向对话模型回传了生图结果且上游以
           * 400/413/422 或 unsupported 拒收图片，则自动剥离图片并告知模型不得臆测画面后重试。
           */
          if (!emittedAnyEventInThisRound &&
              hasAttachedGeneratedImageParts &&
              _isImageInputRejectionError(error)) {
            hasAttachedGeneratedImageParts = false;
            _stripGeneratedImagePartsFromMessages(messages);
            continue;
          }
          rethrow;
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

      final executedResults = await _executeToolBatch(
        toolCalls,
        request.cancellationToken,
      );
      for (var index = 0; index < toolCalls.length; index++) {
        final call = toolCalls[index];
        final result = executedResults[index];
        if (result.name == BuiltInImageGenerationTool.toolName &&
            !result.isError &&
            result.parts.isNotEmpty) {
          final generatedImageParts = <AIMediaPart>[];
          for (final part in result.parts) {
            if (part is AIMediaPart &&
                part.mediaType == AIMediaType.image &&
                part.base64Data.isNotEmpty) {
              generatedImageParts.add(part);
              yield AIGeneratedImageEvent(
                base64Data: part.base64Data,
                mimeType: part.mimeType,
              );
            }
          }
          /*
           * UI 侧已通过 AIGeneratedImageEvent 渲染大图，AIToolResultEvent 保持轻量避免工具卡片重复展示；
           * 模型上下文侧回传生成的图片（最多 2 张），让对话模型基于真实画面准确描述或继续调整。
           */
          final lightResult = AIToolResult(
            toolCallId: result.toolCallId,
            name: result.name,
            content: result.content,
            isError: result.isError,
          );
          yield AIToolResultEvent(call: call, result: lightResult);
          final modelImageParts = generatedImageParts.take(2).toList(
            growable: false,
          );
          if (modelImageParts.isNotEmpty) {
            hasAttachedGeneratedImageParts = true;
          }
          messages.add(
            AIMessage.tool(
              toolCallId: call.id,
              name: call.name,
              content: lightResult.content,
              parts: modelImageParts,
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
        /*
         * Give the model one tool-free turn to summarize the tool results
         * instead of failing the whole request at the iteration limit.
         * 在最后一条 tool 结果中明确告知工具调用轮次已达上限，避免 DeepSeek 等
         * 模型在 tools 被清空后仍输出原始 <｜DSML｜...> 工具调用标记。
         */
        final finalMessages = List<AIMessage>.from(messages);
        if (finalMessages.isNotEmpty &&
            finalMessages.last.role == AIMessageRole.tool) {
          final lastTool = finalMessages.last;
          finalMessages[finalMessages.length - 1] = AIMessage.tool(
            toolCallId: lastTool.toolCallId ?? '',
            name: lastTool.name,
            content:
                '${lastTool.content}\n\n[System note: Tool call limit reached. Do not call any more tools or emit tool-call markup; answer the user directly based on the gathered information.]',
            parts: lastTool.parts,
            isError: lastTool.isError,
          );
        }
        var emittedAnswerInFinal = false;
        var emittedAnyFinalEvent = false;
        while (true) {
          final keepToolsForNone =
              provider is ToolChoiceNoneRequiresToolsProvider;
          final finalRequest = request.copyWith(
            messages: finalMessages,
            tools: keepToolsForNone ? tools : const [],
            toolChoice: AIToolChoice.none,
          );
          try {
            await for (final event in provider.stream(finalRequest)) {
              emittedAnyFinalEvent = true;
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
            // 一旦对话模型成功接收并完成了本轮流式响应，说明模型支持视觉输入，
          // 重置标记避免后续轮次因其他 400/413/422 错误误触发剥离图片重试。
          hasAttachedGeneratedImageParts = false;
          break;
          } catch (error) {
            if (!emittedAnyFinalEvent &&
                hasAttachedGeneratedImageParts &&
                _isImageInputRejectionError(error)) {
              hasAttachedGeneratedImageParts = false;
              _stripGeneratedImagePartsFromMessages(finalMessages);
              continue;
            }
            rethrow;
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

  static bool _isImageInputRejectionError(Object error) {
    if (error is! AIError) return false;
    if (error.type == AIErrorType.cancelled ||
        error.type == AIErrorType.authentication ||
        error.type == AIErrorType.rateLimit) {
      return false;
    }
    if (error.type == AIErrorType.unsupported) return true;
    final status = error.statusCode;
    return status == 400 || status == 413 || status == 422;
  }

  static void _stripGeneratedImagePartsFromMessages(List<AIMessage> messages) {
    for (var i = 0; i < messages.length; i++) {
      final msg = messages[i];
      if (msg.role != AIMessageRole.tool ||
          msg.name != BuiltInImageGenerationTool.toolName ||
          msg.parts.isEmpty) {
        continue;
      }
      var updatedContent = msg.content;
      try {
        final decoded = jsonDecode(msg.content);
        if (decoded is Map) {
          final map = decoded.cast<String, dynamic>();
          map['image_visible_to_model'] = false;
          map['note'] =
              'The generated image has already been displayed directly to the user, '
              'but this model cannot inspect images directly. '
              'Do NOT invent, guess, or describe specific visual details of the generated image; '
              'simply inform the user concisely that the image has been generated.';
          updatedContent = jsonEncode(map);
        }
      } catch (_) {
        updatedContent =
            '${msg.content}\n\n[Note: Image preview could not be attached to this text-only model. Do not guess or describe unseen visual details.]';
      }
      messages[i] = AIMessage.tool(
        toolCallId: msg.toolCallId ?? '',
        name: msg.name,
        content: updatedContent,
        isError: msg.isError,
      );
    }
  }

  Future<List<AIToolResult>> _executeToolBatch(
    List<AIToolCall> toolCalls,
    CancellationToken? token,
  ) async {
    token?.throwIfCancelled();

    final results = List<AIToolResult?>.filled(toolCalls.length, null);
    final runnableIndices = <int>[];
    for (var i = 0; i < toolCalls.length; i++) {
      if (i >= maxToolCallsPerRound) {
        final call = toolCalls[i];
        results[i] = AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content:
              'Tool call skipped: exceeded per-round limit of $maxToolCallsPerRound calls.',
          isError: true,
        );
      } else {
        runnableIndices.add(i);
      }
    }

    final hasSerialOnlyTool = runnableIndices.any(
      (i) => serialOnlyTools.contains(toolCalls[i].name),
    );
    final concurrency = maxConcurrentToolCalls < 1 ? 1 : maxConcurrentToolCalls;
    final runSequentially =
        concurrency == 1 || runnableIndices.length <= 1 || hasSerialOnlyTool;

    Future<AIToolResult> runOne(AIToolCall call) async {
      token?.throwIfCancelled();
      try {
        return await _executeTool(call, token);
      } catch (error) {
        if (error is AIError && error.type == AIErrorType.cancelled) {
          rethrow;
        }
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content: error.toString(),
          isError: true,
        );
      }
    }

    if (runSequentially) {
      for (final index in runnableIndices) {
        results[index] = await runOne(toolCalls[index]);
      }
    } else {
      final workerCount = runnableIndices.length < concurrency
          ? runnableIndices.length
          : concurrency;
      var cursor = 0;
      AIError? cancelledError;

      Future<void> worker() async {
        while (cancelledError == null) {
          if (token?.isCancelled ?? false) {
            cancelledError = const AIError(
              type: AIErrorType.cancelled,
              message: 'Request cancelled',
            );
            return;
          }
          if (cursor >= runnableIndices.length) return;
          final index = runnableIndices[cursor++];
          try {
            results[index] = await runOne(toolCalls[index]);
          } on AIError catch (error) {
            if (error.type == AIErrorType.cancelled) {
              cancelledError ??= error;
              return;
            }
            results[index] = AIToolResult(
              toolCallId: toolCalls[index].id,
              name: toolCalls[index].name,
              content: error.toString(),
              isError: true,
            );
          }
        }
      }

      await Future.wait(
        List<Future<void>>.generate(workerCount, (_) => worker()),
      );
      if (cancelledError != null) {
        throw cancelledError!;
      }
    }

    return [for (final item in results) item!];
  }

  Future<AIToolResult> _executeTool(
    AIToolCall call,
    CancellationToken? token,
  ) {
    token?.throwIfCancelled();
    final future = executor is CancellableToolExecutor
        ? (executor as CancellableToolExecutor).executeCancellable(
            call,
            cancellationToken: token,
          )
        : executor.execute(call);
    if (token == null) return future;
    return raceWithCancellation(future, token);
  }
}
