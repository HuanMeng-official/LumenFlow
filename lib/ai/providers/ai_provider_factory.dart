import 'chat_completions_profile.dart';
import 'chat_completions_tool_provider.dart';
import 'claude_tool_provider.dart';
import 'gemini_tool_provider.dart';
import 'responses_tool_provider.dart';

/// Single factory mapping every LumenFlow platform type to one of the four
/// unified streaming/tool protocol providers.
class AIProviderFactory {
  const AIProviderFactory._();

  /// Creates the protocol provider for [apiType]. Unknown custom platform types
  /// default to the generic OpenAI Chat Completions profile.
  static AIStreamingProvider create(String apiType) {
    final normalized = apiType.trim().toLowerCase();

    final responsesProfile = ResponsesToolProfiles.forType(normalized);
    if (responsesProfile != null) {
      return ResponsesToolProvider(profile: responsesProfile);
    }

    if (normalized == 'claude') {
      return ClaudeToolProvider();
    }

    if (normalized == 'gemini') {
      return GeminiToolProvider();
    }

    final chatProfile =
        ChatCompletionsProfiles.forType(normalized) ??
        ChatCompletionsProfiles.other;
    return ChatCompletionsToolProvider(profile: chatProfile);
  }

  /// Whether [apiType] supports function/tool calling.
  static bool supportsTools(String apiType) {
    final normalized = apiType.trim().toLowerCase();
    if (normalized == 'claude' || normalized == 'gemini') return true;
    if (ResponsesToolProfiles.supports(normalized)) return true;
    final chatProfile =
        ChatCompletionsProfiles.forType(normalized) ??
        ChatCompletionsProfiles.other;
    return chatProfile.supportsTools;
  }
}
