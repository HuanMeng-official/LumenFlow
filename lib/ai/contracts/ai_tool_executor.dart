import 'ai_tool.dart';
import 'cancellation_token.dart';

abstract class AIToolExecutor {
  List<AIToolDefinition> get tools;

  Future<AIToolResult> execute(AIToolCall call);
}

/// 支持感知取消令牌的工具执行器接口。
abstract class CancellableToolExecutor implements AIToolExecutor {
  Future<AIToolResult> executeCancellable(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  });
}
