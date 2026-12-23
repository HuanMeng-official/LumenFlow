import '../../models/token_usage.dart';
import 'ai_tool.dart';

sealed class AIStreamEvent {
  const AIStreamEvent();
}

class AIReasoningDelta extends AIStreamEvent {
  final String text;

  const AIReasoningDelta(this.text);
}

class AIAnswerDelta extends AIStreamEvent {
  final String text;

  const AIAnswerDelta(this.text);
}

/// Emitted once when a provider has assembled a complete set of tool calls.
class AIToolCallsComplete extends AIStreamEvent {
  final List<AIToolCall> calls;

  const AIToolCallsComplete(this.calls);
}

/// Emitted by the agent loop after a tool has executed.
class AIToolResultEvent extends AIStreamEvent {
  final AIToolCall call;
  final AIToolResult result;

  const AIToolResultEvent({required this.call, required this.result});
}

/// Emitted when a provider reports token usage for a model call.
class AIUsageEvent extends AIStreamEvent {
  final TokenUsage usage;

  const AIUsageEvent(this.usage);
}

/// Emitted when a model generates an image (e.g. GPT Image, DALL-E, Gemini Image, Imagen).
class AIGeneratedImageEvent extends AIStreamEvent {
  final String base64Data;
  final String mimeType;
  final String? revisedPrompt;

  const AIGeneratedImageEvent({
    required this.base64Data,
    this.mimeType = 'image/png',
    this.revisedPrompt,
  });
}
