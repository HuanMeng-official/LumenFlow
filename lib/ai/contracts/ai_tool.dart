import 'dart:convert';

import 'ai_content_part.dart';

/// Tool exposed to the model.
class AIToolDefinition {
  final String name;
  final String description;
  final Map<String, dynamic> inputSchema;

  const AIToolDefinition({
    required this.name,
    required this.description,
    required this.inputSchema,
  });

  Map<String, dynamic> toOpenAIJson() {
    return {
      'type': 'function',
      'function': {
        'name': name,
        'description': description,
        'parameters': inputSchema,
      },
    };
  }
}

/// A tool invocation requested by the model.
class AIToolCall {
  final String id;
  final String name;
  final String argumentsJson;

  /// Provider-side item id (for example OpenAI Responses `fc_...`). This is
  /// distinct from [id], which maps to the provider's `call_id`.
  final String? providerItemId;

  const AIToolCall({
    required this.id,
    required this.name,
    required this.argumentsJson,
    this.providerItemId,
  });

  Map<String, dynamic> get arguments {
    if (argumentsJson.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(argumentsJson);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Invalid or partial JSON is treated as no arguments.
    }
    return const {};
  }
}

/// The result of executing a tool.
class AIToolResult {
  final String toolCallId;
  final String name;
  final String content;
  final List<AIContentPart> parts;
  final bool isError;

  const AIToolResult({
    required this.toolCallId,
    required this.name,
    required this.content,
    this.parts = const [],
    this.isError = false,
  });

  bool get hasMedia => parts.any((part) => part is AIMediaPart);
}
