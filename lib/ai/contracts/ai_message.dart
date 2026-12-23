import 'ai_content_part.dart';
import 'ai_tool.dart';

enum AIMessageRole { system, user, assistant, tool }

/// A provider-neutral chat message, including multimodal parts, assistant tool
/// calls, and tool results.
class AIMessage {
  final AIMessageRole role;
  final String content;
  final List<AIContentPart> parts;
  final String? reasoningContent;
  final List<AIToolCall> toolCalls;
  final String? toolCallId;
  final String? name;
  final bool isError;

  const AIMessage._({
    required this.role,
    required this.content,
    this.parts = const [],
    this.reasoningContent,
    this.toolCalls = const [],
    this.toolCallId,
    this.name,
    this.isError = false,
  });

  const AIMessage.system(String content)
      : this._(role: AIMessageRole.system, content: content);

  const AIMessage.user(
    String content, {
    List<AIContentPart> parts = const [],
  }) : this._(role: AIMessageRole.user, content: content, parts: parts);

  const AIMessage.assistant(
    String content, {
    String? reasoningContent,
    List<AIToolCall> toolCalls = const [],
  }) : this._(
          role: AIMessageRole.assistant,
          content: content,
          reasoningContent: reasoningContent,
          toolCalls: toolCalls,
        );

  const AIMessage.tool({
    required String toolCallId,
    required String content,
    List<AIContentPart> parts = const [],
    String? name,
    bool isError = false,
  }) : this._(
          role: AIMessageRole.tool,
          content: content,
          parts: parts,
          toolCallId: toolCallId,
          name: name,
          isError: isError,
        );

  bool get hasMedia => parts.any((part) => part is AIMediaPart);

  /// Returns structured parts when present, or a single [AITextPart] derived
  /// from [content] if non-empty.
  List<AIContentPart> get effectiveParts {
    if (parts.isNotEmpty) return parts;
    if (content.isNotEmpty) return [AITextPart(content)];
    return const [];
  }

  Map<String, dynamic> toOpenAIJson({
    bool includeReasoningContent = false,
    bool omitEmptyReasoning = false,
    bool supportsVideoUrl = false,
    bool supportsFileUrl = false,
    bool supportsInputAudio = false,
  }) {
    final Object serializedContent;
    if (role == AIMessageRole.tool) {
      /*
       * OpenAI Chat Completions 兼容端点普遍要求 role=tool 的 content 为纯字符串，
       * 附带的截图由上层在紧随其后的 user 消息中以 image_url 形式补充发送。
       */
      serializedContent = content;
    } else if (parts.isNotEmpty && hasMedia) {
      serializedContent = _encodeOpenAIParts(
        parts,
        supportsVideoUrl: supportsVideoUrl,
        supportsFileUrl: supportsFileUrl,
        supportsInputAudio: supportsInputAudio,
      );
    } else if (parts.isNotEmpty && content.isEmpty) {
      serializedContent = parts
          .whereType<AITextPart>()
          .map((p) => p.text)
          .where((t) => t.isNotEmpty)
          .join('\n\n');
    } else {
      serializedContent = content;
    }

    final json = <String, dynamic>{
      'role': role.name,
      'content': serializedContent,
    };

    /*
     * DeepSeek/Kimi/MiMo/MiniMax/GLM require reasoning_content to be replayed
     * on assistant tool-call turns (even when empty), and when present on
     * historical reasoning turns; avoid injecting empty "" into plain history
     * for legacy non-thinking models.
     */
    if (includeReasoningContent && role == AIMessageRole.assistant) {
      final reasoning = reasoningContent ?? '';
      final requiredForTools = toolCalls.isNotEmpty && !omitEmptyReasoning;
      if (reasoning.isNotEmpty || requiredForTools) {
        json['reasoning_content'] = reasoning;
      }
    }

    if (toolCalls.isNotEmpty) {
      json['tool_calls'] = toolCalls
          .map((call) => {
                'id': call.id,
                'type': 'function',
                'function': {
                  'name': call.name,
                  'arguments': call.argumentsJson,
                },
              })
          .toList();
    }

    if (toolCallId != null) {
      json['tool_call_id'] = toolCallId;
    }
    if (name != null) {
      json['name'] = name;
    }

    return json;
  }

  static List<Map<String, dynamic>> _encodeOpenAIParts(
    List<AIContentPart> parts, {
    required bool supportsVideoUrl,
    required bool supportsFileUrl,
    required bool supportsInputAudio,
  }) {
    final encoded = <Map<String, dynamic>>[];
    for (final part in parts) {
      switch (part) {
        case AITextPart(:final text):
          if (text.isNotEmpty) {
            encoded.add({'type': 'text', 'text': text});
          }
        case AIMediaPart():
          switch (part.mediaType) {
            case AIMediaType.image:
              encoded.add({
                'type': 'image_url',
                'image_url': {'url': part.effectiveUrl},
              });
            case AIMediaType.video:
              if (supportsVideoUrl) {
                encoded.add({
                  'type': 'video_url',
                  'video_url': {'url': part.effectiveUrl},
                });
              } else {
                encoded.add({
                  'type': 'text',
                  'text':
                      '[Unsupported video attachment: ${part.fileName ?? part.mimeType}]',
                });
              }
            case AIMediaType.pdf:
              if (supportsFileUrl) {
                encoded.add({
                  'type': 'file_url',
                  'file_url': {'url': part.effectiveUrl},
                });
              } else {
                encoded.add({
                  'type': 'text',
                  'text':
                      '[Unsupported PDF attachment: ${part.fileName ?? part.mimeType}]',
                });
              }
            case AIMediaType.audio:
              if (supportsInputAudio) {
                final format = _audioFormat(part.mimeType, part.fileName);
                encoded.add({
                  'type': 'input_audio',
                  'input_audio': {
                    'data': part.base64Data,
                    'format': format,
                  },
                });
              } else {
                encoded.add({
                  'type': 'text',
                  'text':
                      '[Unsupported audio attachment: ${part.fileName ?? part.mimeType}]',
                });
              }
          }
      }
    }
    return encoded;
  }

  static String _audioFormat(String mimeType, String? fileName) {
    final lowerMime = mimeType.toLowerCase();
    if (lowerMime.contains('wav')) return 'wav';
    if (lowerMime.contains('mp3') || lowerMime.contains('mpeg')) return 'mp3';
    if (lowerMime.contains('ogg')) return 'ogg';
    if (lowerMime.contains('flac')) return 'flac';
    if (lowerMime.contains('aac')) return 'aac';
    final name = (fileName ?? '').toLowerCase();
    if (name.endsWith('.wav')) return 'wav';
    if (name.endsWith('.mp3')) return 'mp3';
    if (name.endsWith('.m4a')) return 'm4a';
    return 'wav';
  }
}
