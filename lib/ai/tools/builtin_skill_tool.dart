import 'dart:convert';

import '../../models/agent_skill.dart';
import '../../services/skill_service.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';

/// 供 AI 按需加载已启用技能（SKILL.md）及其附带参考文档的内置工具。
///
/// 采用渐进式披露模式：
/// 1. builtin__load_skill：读取指定技能的完整 SKILL.md 指令与附带文档列表；
/// 2. builtin__read_skill_resource：读取该技能目录下的某份只读纯文本文档。
class BuiltInSkillTool implements AIToolExecutor {
  BuiltInSkillTool({
    required this.skillService,
    required List<AgentSkill> enabledSkills,
  }) : _enabledSkills = List<AgentSkill>.unmodifiable(
         enabledSkills.where((s) => s.enabled),
       );

  static const String loadSkillToolName = 'builtin__load_skill';
  static const String readResourceToolName = 'builtin__read_skill_resource';

  static const int defaultSkillMaxChars = 24000;
  static const int defaultResourceMaxChars = 20000;
  static const int maxCharsLimit = 50000;

  static const AIToolDefinition loadSkillDefinition = AIToolDefinition(
    name: loadSkillToolName,
    description:
        'Load the full SKILL.md instructions and resource file list of an '
        'enabled user skill from the Available Skills catalog. Use start and '
        'max_chars to paginate very long skills.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'name': {
          'type': 'string',
          'description':
              'The skill name or id from the Available Skills catalog.',
        },
        'start': {
          'type': 'integer',
          'description':
              'Optional zero-based character offset. Defaults to 0.',
        },
        'max_chars': {
          'type': 'integer',
          'description':
              'Maximum characters to return (1 to $maxCharsLimit). '
              'Defaults to $defaultSkillMaxChars.',
        },
      },
      'required': ['name'],
    },
  );

  static const AIToolDefinition readResourceDefinition = AIToolDefinition(
    name: readResourceToolName,
    description:
        'Read a supporting text resource file (such as references or templates) '
        'bundled inside an enabled skill directory. Only paths listed in the '
        'skill\'s resources array can be read.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'skill': {
          'type': 'string',
          'description': 'The skill name or id.',
        },
        'path': {
          'type': 'string',
          'description':
              'Relative file path inside the skill directory, e.g. '
              '"references/guide.md".',
        },
        'start': {
          'type': 'integer',
          'description':
              'Optional zero-based character offset. Defaults to 0.',
        },
        'max_chars': {
          'type': 'integer',
          'description':
              'Maximum characters to return (1 to $maxCharsLimit). '
              'Defaults to $defaultResourceMaxChars.',
        },
      },
      'required': ['skill', 'path'],
    },
  );

  final SkillService skillService;
  final List<AgentSkill> _enabledSkills;

  bool get _hasAnyResources =>
      _enabledSkills.any((skill) => skill.resourcePaths.isNotEmpty);

  @override
  List<AIToolDefinition> get tools {
    if (_enabledSkills.isEmpty) return const [];
    return [
      loadSkillDefinition,
      if (_hasAnyResources) readResourceDefinition,
    ];
  }

  @override
  Future<AIToolResult> execute(AIToolCall call) async {
    switch (call.name) {
      case loadSkillToolName:
        return _executeLoadSkill(call);
      case readResourceToolName:
        return _executeReadResource(call);
      default:
        return _error(call, 'Unknown skill tool: ${call.name}');
    }
  }

  Future<AIToolResult> _executeLoadSkill(AIToolCall call) async {
    final query = call.arguments['name']?.toString().trim() ?? '';
    if (query.isEmpty) {
      return _error(call, 'name is required');
    }

    final skill = _resolveSkill(query);
    if (skill == null) {
      final available = _enabledSkills
          .map((s) => '${s.name} (${s.id})')
          .join(', ');
      return _error(
        call,
        'Unknown or disabled skill "$query". Available skills: $available.',
      );
    }

    try {
      final start = _readOptionalInt(call.arguments['start'], 'start') ?? 0;
      if (start < 0) {
        throw const FormatException('start must be at least 0.');
      }
      final maxChars =
          _readOptionalInt(call.arguments['max_chars'], 'max_chars') ??
          defaultSkillMaxChars;
      if (maxChars < 1 || maxChars > maxCharsLimit) {
        throw const FormatException(
          'max_chars must be between 1 and $maxCharsLimit.',
        );
      }

      final markdown = await skillService.readSkillMarkdown(skill.id);
      final total = markdown.length;
      final bounds = _safeUtf16SliceBounds(markdown, start, maxChars);
      final effectiveStart = bounds.start;
      final end = bounds.end;
      final slice = markdown.substring(effectiveStart, end);
      final hasMore = end < total;

      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode({
          'id': skill.id,
          'name': skill.name,
          'description': skill.description,
          'resources': skill.resourcePaths,
          'start': effectiveStart,
          'content': slice,
          'total_characters': total,
          'has_more': hasMore,
          'next_start': hasMore ? end : null,
        }),
      );
    } on FormatException catch (error) {
      return _error(call, error.message);
    } catch (error) {
      return _error(call, error.toString());
    }
  }

  Future<AIToolResult> _executeReadResource(AIToolCall call) async {
    final skillQuery = call.arguments['skill']?.toString().trim() ?? '';
    final path = call.arguments['path']?.toString().trim() ?? '';
    if (skillQuery.isEmpty) {
      return _error(call, 'skill is required');
    }
    if (path.isEmpty) {
      return _error(call, 'path is required');
    }

    final skill = _resolveSkill(skillQuery);
    if (skill == null) {
      final available = _enabledSkills
          .map((s) => '${s.name} (${s.id})')
          .join(', ');
      return _error(
        call,
        'Unknown or disabled skill "$skillQuery". Available skills: $available.',
      );
    }

    try {
      final start = _readOptionalInt(call.arguments['start'], 'start') ?? 0;
      if (start < 0) {
        throw const FormatException('start must be at least 0.');
      }
      final maxChars =
          _readOptionalInt(call.arguments['max_chars'], 'max_chars') ??
          defaultResourceMaxChars;
      if (maxChars < 1 || maxChars > maxCharsLimit) {
        throw const FormatException(
          'max_chars must be between 1 and $maxCharsLimit.',
        );
      }

      final text = await skillService.readSkillResource(skill, path);
      final total = text.length;
      final bounds = _safeUtf16SliceBounds(text, start, maxChars);
      final effectiveStart = bounds.start;
      final end = bounds.end;
      final slice = text.substring(effectiveStart, end);
      final hasMore = end < total;

      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode({
          'skill': skill.id,
          'path': path.replaceAll('\\', '/'),
          'start': effectiveStart,
          'content': slice,
          'total_characters': total,
          'has_more': hasMore,
          'next_start': hasMore ? end : null,
        }),
      );
    } on FormatException catch (error) {
      return _error(call, error.message);
    } catch (error) {
      return _error(call, error.toString());
    }
  }

  AgentSkill? _resolveSkill(String query) {
    final lower = query.toLowerCase();
    for (final skill in _enabledSkills) {
      if (skill.id.toLowerCase() == lower) return skill;
    }
    for (final skill in _enabledSkills) {
      if (skill.name.toLowerCase() == lower) return skill;
    }
    return null;
  }

  static int? _readOptionalInt(Object? raw, String key) {
    if (raw == null) return null;
    if (raw is int) return raw;
    if (raw is num) {
      if (raw % 1 != 0) {
        throw FormatException('$key must be an integer.');
      }
      return raw.toInt();
    }
    if (raw is String) {
      final parsed = int.tryParse(raw.trim());
      if (parsed != null) return parsed;
    }
    throw FormatException('$key must be an integer.');
  }

  static ({int start, int end}) _safeUtf16SliceBounds(
    String text,
    int start,
    int maxChars,
  ) {
    final total = text.length;
    var effectiveStart = start > total ? total : start;
    if (effectiveStart > 0 &&
        effectiveStart < total &&
        text.codeUnitAt(effectiveStart) >= 0xDC00 &&
        text.codeUnitAt(effectiveStart) <= 0xDFFF) {
      effectiveStart++;
    }
    var end = effectiveStart + maxChars > total
        ? total
        : effectiveStart + maxChars;
    if (end > effectiveStart &&
        end < total &&
        text.codeUnitAt(end - 1) >= 0xD800 &&
        text.codeUnitAt(end - 1) <= 0xDBFF &&
        text.codeUnitAt(end) >= 0xDC00 &&
        text.codeUnitAt(end) <= 0xDFFF) {
      end--;
    }
    if (end == effectiveStart && effectiveStart + 2 <= total) {
      end = effectiveStart + 2;
    }
    return (start: effectiveStart, end: end);
  }

  static AIToolResult _error(AIToolCall call, String message) {
    return AIToolResult(
      toolCallId: call.id,
      name: call.name,
      content: jsonEncode({'error': message}),
      isError: true,
    );
  }
}
