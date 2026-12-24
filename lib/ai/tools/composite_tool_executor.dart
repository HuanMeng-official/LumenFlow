import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';

/// Merges built-in and MCP tools and routes calls by tool name.
class CompositeToolExecutor implements CancellableToolExecutor {
  CompositeToolExecutor(this.executors);

  final List<AIToolExecutor> executors;

  @override
  List<AIToolDefinition> get tools {
    return [
      for (final executor in executors) ...executor.tools,
    ];
  }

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

    for (final executor in executors) {
      if (executor.tools.any((tool) => tool.name == call.name)) {
        if (executor is CancellableToolExecutor) {
          return executor.executeCancellable(
            call,
            cancellationToken: cancellationToken,
          );
        }
        return executor.execute(call);
      }
    }

    return AIToolResult(
      toolCallId: call.id,
      name: call.name,
      content: 'Unknown tool: ${call.name}',
      isError: true,
    );
  }
}
