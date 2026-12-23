import '../contracts/ai_request.dart';

typedef ChatFieldsBuilder = Map<String, dynamic> Function(AIRequest request);
typedef ChatTemperatureBuilder = double? Function(AIRequest request);
typedef ChatHeadersBuilder = Map<String, String> Function(AIRequest request);
typedef ChatReasoningReader = String? Function(Map<String, dynamic> delta);

String? defaultReasoningReader(Map<String, dynamic> delta) {
  final reasoning = delta['reasoning'];
  if (reasoning is String && reasoning.isNotEmpty) return reasoning;

  final content = delta['reasoning_content'];
  if (content is String && content.isNotEmpty) return content;

  return null;
}

/// Per-platform quirks for the OpenAI Chat Completions protocol.
class ChatCompletionsProfile {
  final String id;
  final String path;
  final String tokenField;
  final bool supportsTools;
  final ChatFieldsBuilder? thinkingFieldsBuilder;
  final ChatFieldsBuilder? extraFieldsBuilder;
  final ChatTemperatureBuilder? temperatureBuilder;
  final ChatHeadersBuilder? headersBuilder;
  final ChatReasoningReader? reasoningReader;

  /// Whether assistant history must replay reasoning_content.
  final bool replaysReasoningContent;

  /// When true, only replay reasoning_content if non-empty (safer for
  /// multi-model aggregators / generic OpenAI-compatible servers).
  final bool omitEmptyReasoningReplay;

  /// Some providers reject tool_choice while thinking is enabled.
  final bool supportsToolChoiceWithThinking;

  /// Whether streaming requests can send stream_options: {include_usage: true}.
  final bool supportsStreamUsageOption;

  /// Multimodal capability flags for OpenAI Chat Completions variants.
  final bool supportsVideoUrl;
  final bool supportsFileUrl;
  final bool supportsInputAudio;

  const ChatCompletionsProfile({
    required this.id,
    this.path = '/chat/completions',
    this.tokenField = 'max_tokens',
    this.supportsTools = true,
    this.thinkingFieldsBuilder,
    this.extraFieldsBuilder,
    this.temperatureBuilder,
    this.headersBuilder,
    this.reasoningReader,
    this.replaysReasoningContent = false,
    this.omitEmptyReasoningReplay = false,
    this.supportsToolChoiceWithThinking = true,
    this.supportsStreamUsageOption = true,
    this.supportsVideoUrl = false,
    this.supportsFileUrl = false,
    this.supportsInputAudio = false,
  });

  Map<String, dynamic> thinkingFields(AIRequest request) {
    return thinkingFieldsBuilder?.call(request) ?? const {};
  }

  Map<String, dynamic> extraFields(AIRequest request) {
    return extraFieldsBuilder?.call(request) ?? const {};
  }

  double? temperature(AIRequest request) {
    if (temperatureBuilder != null) {
      return temperatureBuilder!(request);
    }
    return request.temperature;
  }

  Map<String, String> extraHeaders(AIRequest request) {
    return headersBuilder?.call(request) ?? const {};
  }

  String? reasoningDelta(Map<String, dynamic> delta) {
    return (reasoningReader ?? defaultReasoningReader)(delta);
  }
}

Map<String, dynamic> _deepSeekThinking(AIRequest request) {
  return {
    if (request.thinkingMode) 'reasoning_effort': 'high',
    'thinking': {'type': request.thinkingMode ? 'enabled' : 'disabled'},
  };
}

bool _isKimiFixedTemperatureModel(String model) {
  final lower = model.toLowerCase();
  return lower.startsWith('kimi-k3') ||
      lower.startsWith('kimi-k2.5') ||
      lower.startsWith('kimi-k2.6') ||
      lower.startsWith('kimi-k2.7') ||
      lower.contains('kimi-k2-thinking');
}

Map<String, dynamic> _kimiThinking(AIRequest request) {
  if (request.model.toLowerCase().startsWith('kimi-k3')) {
    return {
      'reasoning_effort': request.thinkingMode ? 'high' : 'low',
    };
  }
  return {
    'thinking': {'type': request.thinkingMode ? 'enabled' : 'disabled'},
  };
}

double? _kimiTemperature(AIRequest request) {
  /*
   * Kimi K2.5+/K3 models reject custom temperature values with 400
   * invalid_request_error; omitting temperature lets the server apply the
   * model's required value.
   */
  if (_isKimiFixedTemperatureModel(request.model)) {
    return null;
  }
  return request.temperature;
}

Map<String, dynamic> _minimaxThinking(AIRequest request) {
  final lower = request.model.toLowerCase();
  if (lower.startsWith('minimax-m3') || lower.startsWith('minimax-m4')) {
    return {
      'thinking': {'type': 'adaptive'},
      'reasoning_effort': request.thinkingMode ? 'high' : 'low',
      'reasoning_split': true,
    };
  }
  return request.thinkingMode ? const {'reasoning_split': true} : const {};
}

double _minimaxTemperature(AIRequest request) {
  // MiniMax OpenAI-compatible API requires temperature in (0.0, 1.0].
  if (request.temperature <= 0) return 0.01;
  if (request.temperature > 1.0) return 1.0;
  return request.temperature;
}

String? _minimaxReasoning(Map<String, dynamic> delta) {
  final standard = defaultReasoningReader(delta);
  if (standard != null) return standard;

  final details = delta['reasoning_details'];
  if (details is List && details.isNotEmpty) {
    final buffer = StringBuffer();
    for (final item in details) {
      if (item is Map) {
        final text = item['text'];
        if (text is String && text.isNotEmpty) {
          buffer.write(text);
        }
      }
    }
    if (buffer.isNotEmpty) return buffer.toString();
  }
  return null;
}

bool _isZhipuAlwaysThinkingModel(String model) {
  return RegExp(r'^glm-(5\.[3-9]|[6-9])', caseSensitive: false).hasMatch(model);
}

Map<String, dynamic> _zhipuThinking(AIRequest request) {
  if (_isZhipuAlwaysThinkingModel(request.model)) {
    return {
      'thinking': {'type': 'enabled'},
      'reasoning_effort': request.thinkingMode ? 'high' : 'low',
    };
  }
  return {
    'thinking': {'type': request.thinkingMode ? 'enabled' : 'disabled'},
  };
}

double _zhipuTemperature(AIRequest request) {
  // Zhipu BigModel API requires temperature in [0.0, 1.0].
  return request.temperature.clamp(0.0, 1.0).toDouble();
}

Map<String, dynamic> _siliconFlowThinking(AIRequest request) {
  return {
    'enable_thinking': request.thinkingMode,
    if (request.thinkingMode) 'thinking_budget': 4096,
  };
}

Map<String, dynamic> _otherThinking(AIRequest request) {
  /*
   * Generic OpenAI-compatible gateways often reject non-standard fields in
   * default mode; only send enable_thinking when the user explicitly opts in.
   */
  if (!request.thinkingMode) return const {};
  return const {'enable_thinking': true};
}

Map<String, dynamic> _samplingFields(AIRequest request) {
  return const {
    'top_p': 0.7,
    'top_k': 50,
  };
}

Map<String, dynamic> _mimoThinking(AIRequest request) {
  return {
    'thinking': {'type': request.thinkingMode ? 'enabled' : 'disabled'},
  };
}

Map<String, String> _mimoHeaders(AIRequest request) {
  if (request.apiKey.isEmpty) return const {};
  return {'api-key': request.apiKey};
}

class ChatCompletionsProfiles {
  static final ChatCompletionsProfile deepseek = ChatCompletionsProfile(
    id: 'deepseek',
    thinkingFieldsBuilder: _deepSeekThinking,
    replaysReasoningContent: true,
    supportsToolChoiceWithThinking: false,
  );

  static final ChatCompletionsProfile kimi = ChatCompletionsProfile(
    id: 'kimi',
    thinkingFieldsBuilder: _kimiThinking,
    temperatureBuilder: _kimiTemperature,
    replaysReasoningContent: true,
  );

  static final ChatCompletionsProfile minimax = ChatCompletionsProfile(
    id: 'minimax',
    tokenField: 'max_completion_tokens',
    thinkingFieldsBuilder: _minimaxThinking,
    temperatureBuilder: _minimaxTemperature,
    reasoningReader: _minimaxReasoning,
    replaysReasoningContent: true,
  );

  static final ChatCompletionsProfile zhipu = ChatCompletionsProfile(
    id: 'zhipu',
    thinkingFieldsBuilder: _zhipuThinking,
    temperatureBuilder: _zhipuTemperature,
    replaysReasoningContent: true,
    supportsVideoUrl: true,
    supportsFileUrl: true,
  );

  static final ChatCompletionsProfile siliconflow = ChatCompletionsProfile(
    id: 'siliconflow',
    thinkingFieldsBuilder: _siliconFlowThinking,
    extraFieldsBuilder: _samplingFields,
    replaysReasoningContent: true,
    omitEmptyReasoningReplay: true,
  );

  static final ChatCompletionsProfile other = ChatCompletionsProfile(
    id: 'other',
    thinkingFieldsBuilder: _otherThinking,
    replaysReasoningContent: true,
    omitEmptyReasoningReplay: true,
  );

  static final ChatCompletionsProfile xiaomimimo = ChatCompletionsProfile(
    id: 'xiaomimimo',
    tokenField: 'max_completion_tokens',
    thinkingFieldsBuilder: _mimoThinking,
    headersBuilder: _mimoHeaders,
    replaysReasoningContent: true,
  );

  static ChatCompletionsProfile? forType(String type) {
    switch (type) {
      case 'deepseek':
        return deepseek;
      case 'kimi':
        return kimi;
      case 'minimax':
        return minimax;
      case 'zhipu':
        return zhipu;
      case 'siliconflow':
        return siliconflow;
      case 'other':
        return other;
      case 'xiaomimimo':
        return xiaomimimo;
      default:
        return null;
    }
  }
}
