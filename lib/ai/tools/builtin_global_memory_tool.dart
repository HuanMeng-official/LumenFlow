import 'dart:convert';

import '../../models/global_memory.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';

typedef GlobalMemorySaveHandler =
    Future<({GlobalMemoryEntry entry, bool replaced})> Function({
      required String content,
      required GlobalMemoryCategory category,
      String? replaceId,
    });

typedef GlobalMemoryForgetHandler =
    Future<GlobalMemoryEntry?> Function({String? id, String? query});

/// 供普通对话模型实时保存/更新/遗忘跨对话全局记忆的内置工具。
class GlobalMemoryTool implements AIToolExecutor {
  GlobalMemoryTool({
    required this.onSave,
    required this.onForget,
  });

  static const String saveToolName = 'builtin__save_global_memory';
  static const String forgetToolName = 'builtin__forget_global_memory';

  static const AIToolDefinition saveDefinition = AIToolDefinition(
    name: saveToolName,
    description:
        'Save or update one durable cross-conversation user memory (stable '
        'profile, response preference, ongoing project/tech stack, or explicit '
        'long-term rule). Use when the user asks you to remember something or '
        'shares a durable preference/fact useful in future separate chats. Do '
        'not save transient one-off questions or small talk. If updating an '
        'existing entry shown in <global_memory>, pass its id in replace_id.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'category': {
          'type': 'string',
          'enum': ['profile', 'preference', 'project', 'constraint', 'other'],
          'description':
              'profile=user background/role, preference=style/format/habits, '
              'project=ongoing projects/tools/stack, constraint=rules/limits, '
              'other=other durable personal fact.',
        },
        'content': {
          'type': 'string',
          'description':
              'Concise, self-contained fact or preference in the user language.',
        },
        'replace_id': {
          'type': 'string',
          'description':
              'Optional existing id from <global_memory> to update in place.',
        },
      },
      'required': ['category', 'content'],
      'additionalProperties': false,
    },
  );

  static const AIToolDefinition forgetDefinition = AIToolDefinition(
    name: forgetToolName,
    description:
        'Delete an outdated or unwanted entry from cross-conversation global '
        'memory when the user asks you to forget something or states a stored '
        'memory is no longer true. Prefer passing the exact id from '
        '<global_memory>; otherwise provide short keywords in query.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'id': {
          'type': 'string',
          'description': 'Exact entry id from <global_memory>, if known.',
        },
        'query': {
          'type': 'string',
          'description': 'Short keywords to locate the memory entry if id is unknown.',
        },
      },
      'additionalProperties': false,
    },
  );

  final GlobalMemorySaveHandler onSave;
  final GlobalMemoryForgetHandler onForget;

  @override
  List<AIToolDefinition> get tools => const [saveDefinition, forgetDefinition];

  @override
  Future<AIToolResult> execute(AIToolCall call) async {
    if (call.name == saveToolName) {
      return _executeSave(call);
    }
    if (call.name == forgetToolName) {
      return _executeForget(call);
    }
    return _error(call, 'Unknown global memory tool: ${call.name}');
  }

  Future<AIToolResult> _executeSave(AIToolCall call) async {
    final rawContent = call.arguments['content'];
    final content = rawContent is String ? rawContent.trim() : '';
    if (content.isEmpty) {
      return _error(call, 'Global memory content is empty.');
    }
    final category = parseGlobalMemoryCategory(call.arguments['category']);
    final rawReplaceId = call.arguments['replace_id'];
    final replaceId = rawReplaceId is String ? rawReplaceId.trim() : null;

    try {
      final result = await onSave(
        content: content,
        category: category,
        replaceId: (replaceId != null && replaceId.isNotEmpty)
            ? replaceId
            : null,
      );
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode({
          'status': result.replaced ? 'updated' : 'saved',
          'id': result.entry.id,
          'category': result.entry.category.name,
          'content': result.entry.content,
        }),
      );
    } catch (error) {
      return _error(call, 'Failed to save global memory: $error');
    }
  }

  Future<AIToolResult> _executeForget(AIToolCall call) async {
    final rawId = call.arguments['id'];
    final rawQuery = call.arguments['query'];
    final id = rawId is String ? rawId.trim() : null;
    final query = rawQuery is String ? rawQuery.trim() : null;
    if ((id == null || id.isEmpty) && (query == null || query.isEmpty)) {
      return _error(call, 'Provide either id or query to forget a memory.');
    }

    try {
      final removed = await onForget(
        id: (id != null && id.isNotEmpty) ? id : null,
        query: (query != null && query.isNotEmpty) ? query : null,
      );
      if (removed == null) {
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content: jsonEncode({'status': 'not_found'}),
        );
      }
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode({
          'status': 'deleted',
          'id': removed.id,
          'content': removed.content,
        }),
      );
    } catch (error) {
      return _error(call, 'Failed to delete global memory: $error');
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
