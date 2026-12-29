import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../ai/tools/attachment_tool_context.dart';
import '../ai/tools/builtin_calculator_tool.dart';
import '../ai/tools/builtin_cross_chat_recall_tool.dart';
import '../ai/tools/builtin_currency_convert_tool.dart';
import '../ai/tools/builtin_date_math_tool.dart';
import '../ai/tools/builtin_global_memory_tool.dart';
import '../ai/tools/builtin_image_generation_tool.dart';
import '../ai/tools/builtin_location_tool.dart';
import '../ai/tools/builtin_lunar_calendar_tool.dart';
import '../ai/tools/builtin_weather_tool.dart';
import '../ai/tools/builtin_memory_note_tool.dart';
import '../ai/tools/builtin_memory_recall_tool.dart';
import '../ai/tools/builtin_computer_use_tool.dart';
import '../ai/tools/builtin_shell_tool.dart';
import '../ai/tools/builtin_skill_tool.dart';
import '../ai/tools/builtin_text_tools.dart';
import '../ai/tools/builtin_time_tool.dart';
import '../ai/tools/builtin_unit_convert_tool.dart';
import '../ai/tools/builtin_user_profile_tool.dart';
import '../ai/tools/builtin_web_search_tool.dart';
import '../l10n/app_localizations.dart';
import '../models/message.dart';

/// 工具调用卡片头部展示信息（专属图标、本地化名称与一句话参数摘要）。
class ToolCallPresentation {
  final String title;
  final String? summary;
  final IconData icon;
  final bool showsRawNameInDetails;

  const ToolCallPresentation({
    required this.title,
    this.summary,
    required this.icon,
    this.showsRawNameInDetails = false,
  });
}

/// 将工具调用映射为用户友好的本地化名称、图标与精简参数摘要。
///
/// 同时兼容新版 builtin__* 名称与历史会话中持久化过的旧无前缀名称。
ToolCallPresentation describeToolCall(
  MessageToolCall call,
  AppLocalizations l10n,
) {
  final args = _tryDecodeArguments(call.argumentsJson);

  switch (call.name) {
    case BuiltInWebSearchTool.toolName:
      return ToolCallPresentation(
        title: l10n.toolNameWebSearch,
        summary: _truncate(_stringArg(args, 'query')),
        icon: CupertinoIcons.search,
        showsRawNameInDetails: true,
      );
    case BuiltInWebFetchTool.toolName:
      return ToolCallPresentation(
        title: l10n.toolNameWebFetch,
        summary: _formatUrlHost(_stringArg(args, 'url')),
        icon: CupertinoIcons.globe,
        showsRawNameInDetails: true,
      );
    case BuiltInShellTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinShell,
        summary: _truncate(_stringArg(args, 'command')),
        icon: CupertinoIcons.chevron_right_square,
        showsRawNameInDetails: true,
      );
    case BuiltInComputerUseTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinComputerUse,
        summary: _truncate(_stringArg(args, 'action')),
        icon: CupertinoIcons.desktopcomputer,
        showsRawNameInDetails: true,
      );
    case BuiltInImageGenerationTool.toolName:
      return ToolCallPresentation(
        title: l10n.imageGenerationSection,
        summary: _truncate(_stringArg(args, 'prompt')),
        icon: CupertinoIcons.photo,
        showsRawNameInDetails: true,
      );
    case BuiltInTimeTool.toolName:
      return ToolCallPresentation(
        title: l10n.toolNameGetTime,
        summary: _truncate(_stringArg(args, 'timezone')),
        icon: CupertinoIcons.clock,
        showsRawNameInDetails: true,
      );
    case BuiltInCalculatorTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinCalculator,
        summary: _truncate(_stringArg(args, 'expression')),
        icon: CupertinoIcons.plus_slash_minus,
        showsRawNameInDetails: true,
      );
    case BuiltInDateMathTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinDateMath,
        summary: _formatDateMathSummary(args),
        icon: CupertinoIcons.calendar,
        showsRawNameInDetails: true,
      );
    case BuiltInLunarCalendarTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinLunarCalendar,
        summary: _formatLunarSummary(args),
        icon: CupertinoIcons.moon_stars,
        showsRawNameInDetails: true,
      );
    case BuiltInUnitConvertTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinUnitConvert,
        summary: _formatConversionSummary(args),
        icon: CupertinoIcons.arrow_right_arrow_left,
        showsRawNameInDetails: true,
      );
    case BuiltInCurrencyConvertTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinCurrencyConvert,
        summary: _formatCurrencySummary(args),
        icon: CupertinoIcons.money_dollar_circle,
        showsRawNameInDetails: true,
      );
    case BuiltInLocationTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinLocation,
        summary: _formatLocationSummary(args),
        icon: CupertinoIcons.location_fill,
        showsRawNameInDetails: true,
      );
    case BuiltInWeatherTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinWeather,
        summary: _formatWeatherSummary(args),
        icon: CupertinoIcons.cloud_sun_fill,
        showsRawNameInDetails: true,
      );
    case BuiltInTextCompareTool.toolName:
      return ToolCallPresentation(
        title: l10n.toolNameTextCompare,
        icon: CupertinoIcons.doc_on_doc,
        showsRawNameInDetails: true,
      );
    case BuiltInTextStatsTool.toolName:
      return ToolCallPresentation(
        title: l10n.toolNameTextStats,
        icon: CupertinoIcons.chart_bar,
        showsRawNameInDetails: true,
      );
    case BuiltInUserProfileTool.toolName:
      return ToolCallPresentation(
        title: l10n.builtinUserProfile,
        icon: CupertinoIcons.person_crop_circle,
        showsRawNameInDetails: true,
      );
    case attachmentReadToolName:
      return ToolCallPresentation(
        title: l10n.toolNameReadAttachment,
        summary: _truncate(_stringArg(args, 'id')),
        icon: CupertinoIcons.paperclip,
        showsRawNameInDetails: true,
      );
    case MemoryNoteTool.toolName:
    case 'remember_note':
      return ToolCallPresentation(
        title: l10n.memoryNoteToolName,
        summary: _truncate(_stringArg(args, 'text')),
        icon: CupertinoIcons.bookmark,
        showsRawNameInDetails: true,
      );
    case MemoryRecallTool.toolName:
    case 'recall':
      return ToolCallPresentation(
        title: l10n.memoryRecallToolName,
        summary: _truncate(_stringArg(args, 'query')),
        icon: CupertinoIcons.time,
        showsRawNameInDetails: true,
      );
    case GlobalMemoryTool.saveToolName:
    case 'save_global_memory':
      return ToolCallPresentation(
        title: l10n.toolNameSaveGlobalMemory,
        summary: _truncate(_stringArg(args, 'content')),
        icon: CupertinoIcons.bookmark_fill,
        showsRawNameInDetails: true,
      );
    case GlobalMemoryTool.forgetToolName:
    case 'forget_global_memory':
      return ToolCallPresentation(
        title: l10n.toolNameForgetGlobalMemory,
        summary: _truncate(
          _stringArg(args, 'query') ?? _stringArg(args, 'id'),
        ),
        icon: CupertinoIcons.trash,
        showsRawNameInDetails: true,
      );
    case CrossChatRecallTool.toolName:
    case 'recall_other_chats':
      return ToolCallPresentation(
        title: l10n.toolNameRecallOtherChats,
        summary: _truncate(_stringArg(args, 'query')),
        icon: CupertinoIcons.chat_bubble_2,
        showsRawNameInDetails: true,
      );
    case BuiltInSkillTool.loadSkillToolName:
      return ToolCallPresentation(
        title: l10n.toolNameLoadSkill,
        summary: _truncate(_stringArg(args, 'name')),
        icon: CupertinoIcons.wand_stars,
        showsRawNameInDetails: true,
      );
    case BuiltInSkillTool.readResourceToolName:
      return ToolCallPresentation(
        title: l10n.toolNameReadSkillResource,
        summary: _truncate(
          _stringArg(args, 'path') ?? _stringArg(args, 'name'),
        ),
        icon: CupertinoIcons.book,
        showsRawNameInDetails: true,
      );
    default:
      return _describeExternalTool(call.name);
  }
}

ToolCallPresentation _describeExternalTool(String rawName) {
  if (rawName.startsWith('mcp__')) {
    final segments = rawName
        .substring(5)
        .split('__')
        .where((s) => s.isNotEmpty)
        .toList();
    if (segments.length >= 2) {
      return ToolCallPresentation(
        title: segments.sublist(1).join(' / '),
        summary: segments.first,
        icon: CupertinoIcons.cube,
        showsRawNameInDetails: true,
      );
    }
  }
  return ToolCallPresentation(
    title: rawName,
    icon: CupertinoIcons.wrench,
  );
}

Map<String, dynamic> _tryDecodeArguments(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return const {};
  try {
    final decoded = jsonDecode(trimmed);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return decoded.cast<String, dynamic>();
  } catch (_) {
    // 流式阶段参数 JSON 可能尚未闭合，安全忽略
  }
  return const {};
}

String? _stringArg(Map<String, dynamic> args, String key) {
  final value = args[key];
  if (value == null) return null;
  final text = value.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  return text.isEmpty ? null : text;
}

String? _truncate(String? raw, {int maxChars = 40}) {
  if (raw == null || raw.isEmpty) return null;
  if (raw.characters.length <= maxChars) return raw;
  return '${raw.characters.take(maxChars).toString().trimRight()}…';
}

String? _formatUrlHost(String? rawUrl) {
  if (rawUrl == null || rawUrl.isEmpty) return null;
  final uri = Uri.tryParse(rawUrl);
  if (uri != null && uri.host.isNotEmpty) {
    final host = uri.host.startsWith('www.') ? uri.host.substring(4) : uri.host;
    return _truncate(host, maxChars: 38);
  }
  return _truncate(rawUrl, maxChars: 38);
}

String? _formatConversionSummary(Map<String, dynamic> args) {
  final value = _stringArg(args, 'value');
  final from = _stringArg(args, 'from');
  final to = _stringArg(args, 'to');
  if (from == null || to == null) return null;
  final prefix = value != null ? '$value ' : '';
  return _truncate('$prefix$from → $to');
}

String? _formatCurrencySummary(Map<String, dynamic> args) {
  final amount = _stringArg(args, 'amount');
  final from = _stringArg(args, 'from')?.toUpperCase();
  final to = _stringArg(args, 'to')?.toUpperCase();
  if (from == null || to == null) return null;
  final prefix = amount != null ? '$amount ' : '';
  return _truncate('$prefix$from → $to');
}

String? _formatLocationSummary(Map<String, dynamic> args) {
  final query = _stringArg(args, 'query');
  if (query != null) return _truncate(query);
  final lat = _stringArg(args, 'latitude');
  final lon = _stringArg(args, 'longitude');
  if (lat != null && lon != null) {
    return _truncate('$lat, $lon');
  }
  return _truncate(_stringArg(args, 'action'));
}

String? _formatWeatherSummary(Map<String, dynamic> args) {
  final location = _stringArg(args, 'location');
  if (location != null) return _truncate(location);
  final lat = _stringArg(args, 'latitude');
  final lon = _stringArg(args, 'longitude');
  if (lat != null && lon != null) {
    return _truncate('$lat, $lon');
  }
  return null;
}

String? _formatDateMathSummary(Map<String, dynamic> args) {
  final start = _stringArg(args, 'start_date') ?? _stringArg(args, 'date');
  final end = _stringArg(args, 'end_date');
  if (start != null && end != null) {
    return _truncate('$start → $end');
  }
  return _truncate(start ?? _stringArg(args, 'operation'));
}

String? _formatLunarSummary(Map<String, dynamic> args) {
  final date = _stringArg(args, 'date');
  if (date != null) return _truncate(date);
  final year = _stringArg(args, 'year');
  final month = _stringArg(args, 'month');
  final day = _stringArg(args, 'day');
  if (year != null && month != null && day != null) {
    return _truncate('$year-$month-$day');
  }
  return null;
}
