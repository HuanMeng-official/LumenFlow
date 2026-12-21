import 'dart:convert';

import '../../models/global_memory.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';

typedef CrossChatRecallHandler =
    Future<CrossChatRecallResult> Function(String query);

/// 供普通对话模型按需检索其他历史普通对话的内置工具。
class CrossChatRecallTool implements AIToolExecutor {
  CrossChatRecallTool({required this.handler});

  static const String toolName = 'builtin__recall_other_chats';

  static const AIToolDefinition definition = AIToolDefinition(
    name: toolName,
    description:
        'Search messages and summaries from the user\'s other past normal '
        'conversations (excluding the current chat and excluding roleplay '
        'chats). Use only when the user refers to something discussed in a '
        'previous conversation that is not in the current context or '
        '<global_memory>. Pass 1-5 short keywords or an exact phrase. If '
        'nothing is found, say so honestly; do not invent.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'query': {
          'type': 'string',
          'description': '1-5 short keywords or an exact phrase.',
        },
      },
      'required': ['query'],
      'additionalProperties': false,
    },
  );

  final CrossChatRecallHandler handler;

  @override
  List<AIToolDefinition> get tools => const [definition];

  @override
  Future<AIToolResult> execute(AIToolCall call) async {
    final rawQuery = call.arguments['query'];
    final query = rawQuery is String ? rawQuery.trim() : '';
    if (query.isEmpty) {
      return _error(call, 'Cross-chat recall query is empty.');
    }

    try {
      final result = await handler(query);
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode(result.toJson()),
      );
    } catch (error) {
      return _error(call, 'Cross-chat recall failed: $error');
    }
  }

  static AIToolResult _error(AIToolCall call, String message) {
    return AIToolResult(
      toolCallId: call.id,
      name: call.name,
      content: jsonEncode({'status': 'error', 'message': message}),
      isError: true,
    );
  }
}
