import 'dart:async';
import 'dart:convert';

import '../contracts/ai_content_part.dart';
import '../contracts/ai_error.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';
import '../contracts/tool_approval.dart';
import 'computer_use_driver.dart';
import 'computer_use_environment.dart';

/// 判断 Computer Use 动作是否属于高危键盘/系统快捷键操作。
///
/// 高危动作（如系统组合键 `hotkey`、带回车提交的 `type_text`、以及 Win/Cmd/Enter 单独按键）
/// 可直接唤起运行框或终端执行任意命令，因此必须强制逐次人工确认，禁止命中或写入
/// 「本对话允许此工具」缓存。
bool isHighRiskComputerUseAction(ComputerUseAction action) {
  switch (action.type) {
    case ComputerUseActionType.hotkey:
      return true;
    case ComputerUseActionType.typeText:
      return action.pressEnter;
    case ComputerUseActionType.keyPress:
      final key = (action.key ?? '').trim().toLowerCase();
      return key == 'win' ||
          key == 'super' ||
          key == 'meta' ||
          key == 'cmd' ||
          key == 'command' ||
          key == 'enter' ||
          key == 'return';
    case ComputerUseActionType.screenshot:
    case ComputerUseActionType.cursorPosition:
    case ComputerUseActionType.mouseMove:
    case ComputerUseActionType.leftClick:
    case ComputerUseActionType.doubleClick:
    case ComputerUseActionType.tripleClick:
    case ComputerUseActionType.rightClick:
    case ComputerUseActionType.middleClick:
    case ComputerUseActionType.leftClickDrag:
    case ComputerUseActionType.scroll:
    case ComputerUseActionType.wait:
      return false;
  }
}

/// 待用户确认的桌面端 Computer Use 操作请求。
class ComputerUseApprovalRequest {
  const ComputerUseApprovalRequest({
    required this.action,
    required this.summary,
    required this.detailsJson,
    required this.platformDisplayName,
    this.isHighRisk = false,
  });

  final ComputerUseActionType action;
  final String summary;
  final String detailsJson;
  final String platformDisplayName;

  /// 是否为高危键鼠操作（组合键/提交回车/系统启动键）；为 true 时强制逐次确认。
  final bool isHighRisk;

  bool get isReadOnly => action.isReadOnly;
}

/// Computer Use 执行前的用户授权回调（与终端命令 / MCP 共用统一审批模型）。
typedef ComputerUseApprovalCallback = Future<ToolApprovalDecision> Function(
  ComputerUseApprovalRequest request,
);

/// 桌面端内置 Computer Use 工具（截屏观察 + 鼠标/键盘 GUI 自动化）。
///
/// 安全约束：
/// 1. 仅在桌面平台（Windows / macOS / Linux）且底层驱动可用时暴露工具定义；Android / iOS 永不加载。
/// 2. 执行前必须经过 [requestApproval] 获得用户明确授权（支持「拒绝 / 仅本次允许 / 本对话允许此工具」）。
/// 3. 全程绑定 [CancellationToken]，用户在对话界面点击「停止」可立即中断正在进行的 GUI 自动化。
class BuiltInComputerUseTool implements CancellableToolExecutor {
  BuiltInComputerUseTool({
    required this.environment,
    required this.requestApproval,
    ComputerUseDriver? driver,
    this.approvalMemory,
    this.conversationId,
    this.cancellationToken,
    this.maxScreenshotWidth = defaultMaxScreenshotWidth,
    this.jpegQuality = defaultJpegQuality,
  }) : _driver = driver ?? ProcessComputerUseDriver(environment: environment);

  static const String toolName = 'builtin__computer_use';
  static const int defaultMaxScreenshotWidth = 1280;
  static const int defaultJpegQuality = 80;
  static const int maxTypeTextLength = 4096;

  final ComputerUseEnvironment environment;
  final ComputerUseApprovalCallback requestApproval;
  final ComputerUseDriver _driver;
  final ConversationToolApprovalMemory? approvalMemory;
  final String? conversationId;
  final CancellationToken? cancellationToken;
  final int maxScreenshotWidth;
  final int jpegQuality;

  @override
  List<AIToolDefinition> get tools {
    if (!environment.isSupported) return const [];
    return [
      AIToolDefinition(
        name: toolName,
        description:
            'Observe and operate the local ${environment.platform.displayName} desktop GUI '
            '(${environment.backendDisplayName}). Always start by taking a screenshot to inspect '
            'the current screen and coordinates. All coordinates (x, y) use the pixel space of the '
            'returned screenshot image (imageWidth × imageHeight, scaled from the physical display). '
            'Mutating actions automatically return an updated screenshot by default so you can '
            'verify the result before taking the next step.',
        inputSchema: {
          'type': 'object',
          'properties': {
            'action': {
              'type': 'string',
              'enum': ComputerUseActionType.values
                  .map((e) => e.id)
                  .toList(growable: false),
              'description':
                  'Desktop action to perform. Use "screenshot" first to see the screen.',
            },
            'x': {
              'type': 'integer',
              'description':
                  'Target X coordinate in screenshot image pixels (for click/move/scroll actions).',
            },
            'y': {
              'type': 'integer',
              'description':
                  'Target Y coordinate in screenshot image pixels (for click/move/scroll actions).',
            },
            'start_x': {
              'type': 'integer',
              'description': 'Drag start X coordinate (for left_click_drag).',
            },
            'start_y': {
              'type': 'integer',
              'description': 'Drag start Y coordinate (for left_click_drag).',
            },
            'end_x': {
              'type': 'integer',
              'description': 'Drag end X coordinate (for left_click_drag).',
            },
            'end_y': {
              'type': 'integer',
              'description': 'Drag end Y coordinate (for left_click_drag).',
            },
            'direction': {
              'type': 'string',
              'enum': ['up', 'down', 'left', 'right'],
              'description': 'Scroll direction (for scroll).',
            },
            'amount': {
              'type': 'integer',
              'description': 'Scroll wheel steps between 1 and 20 (default 3).',
            },
            'text': {
              'type': 'string',
              'description':
                  'UTF-8 text to type (for type_text, supports Chinese/English/Unicode).',
            },
            'press_enter': {
              'type': 'boolean',
              'description':
                  'Whether to press Enter immediately after typing text (for type_text).',
            },
            'key': {
              'type': 'string',
              'description':
                  'Single key to press (e.g. Return, Tab, Escape, Backspace, Up, Down, F5).',
            },
            'keys': {
              'type': 'array',
              'items': {'type': 'string'},
              'description':
                  'Key combination to press simultaneously (e.g. ["ctrl", "c"], ["alt", "tab"]).',
            },
            'duration_ms': {
              'type': 'integer',
              'description':
                  'Wait duration in milliseconds between 50 and 10000 (for wait).',
            },
            'include_screenshot': {
              'type': 'boolean',
              'description':
                  'Whether to capture and return an updated screenshot after a GUI action (default true).',
            },
          },
          'required': ['action'],
        },
      ),
    ];
  }

  @override
  Future<AIToolResult> execute(AIToolCall call) {
    return executeCancellable(call, cancellationToken: cancellationToken);
  }

  @override
  Future<AIToolResult> executeCancellable(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  }) async {
    final effectiveToken = cancellationToken ?? this.cancellationToken;
    effectiveToken?.throwIfCancelled();

    if (call.name != toolName) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: 'Unknown computer use tool: ${call.name}',
        isError: true,
      );
    }

    if (!environment.isSupported) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content:
            'Computer Use is only available on supported desktop platforms (Windows, macOS, Linux).',
        isError: true,
      );
    }

    final parsed = _parseAction(call.arguments);
    if (parsed.error != null) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: parsed.error!,
        isError: true,
      );
    }
    final action = parsed.action!;

    final highRisk = isHighRiskComputerUseAction(action);
    final approvalKey = action.type.isReadOnly
        ? '$toolName:read'
        : '$toolName:control';
    final remembered =
        !highRisk &&
        (approvalMemory?.isAllowed(conversationId, approvalKey) ?? false);
    if (!remembered) {
      final approvalReq = ComputerUseApprovalRequest(
        action: action.type,
        summary: _summarizeAction(action),
        detailsJson: const JsonEncoder.withIndent('  ').convert(call.arguments),
        platformDisplayName: environment.backendDisplayName.isNotEmpty
            ? environment.backendDisplayName
            : environment.platform.displayName,
        isHighRisk: highRisk,
      );

      final ToolApprovalDecision decision;
      try {
        decision = await requestApproval(approvalReq);
      } catch (error) {
        if (error is AIError && error.type == AIErrorType.cancelled) {
          rethrow;
        }
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content: 'Computer Use approval failed: $error',
          isError: true,
        );
      }

      effectiveToken?.throwIfCancelled();
      if (decision == ToolApprovalDecision.deny) {
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content: jsonEncode({
            'denied': true,
            'action': action.type.id,
            'message': 'User declined the desktop control action.',
          }),
          isError: true,
        );
      }
      if (decision == ToolApprovalDecision.allowForConversation && !highRisk) {
        approvalMemory?.allow(conversationId, approvalKey);
      }
    }

    final outcome = await _driver.execute(
      action,
      maxWidth: maxScreenshotWidth,
      jpegQuality: jpegQuality,
      cancellationToken: effectiveToken,
    );

    final meta = <String, dynamic>{
      'ok': outcome.ok,
      'action': action.type.id,
      'message': outcome.message,
      'coordinateSpace': 'image_pixels',
      if (outcome.screenWidth != null) 'screenWidth': outcome.screenWidth,
      if (outcome.screenHeight != null) 'screenHeight': outcome.screenHeight,
      if (outcome.imageWidth != null) 'imageWidth': outcome.imageWidth,
      if (outcome.imageHeight != null) 'imageHeight': outcome.imageHeight,
      if (outcome.cursorX != null) 'cursorX': outcome.cursorX,
      if (outcome.cursorY != null) 'cursorY': outcome.cursorY,
      if (outcome.activeWindow.isNotEmpty) 'activeWindow': outcome.activeWindow,
      'hasScreenshot': outcome.screenshot != null,
    };
    final textSummary = jsonEncode(meta);

    final parts = <AIContentPart>[
      AITextPart(textSummary),
      if (outcome.screenshot != null &&
          outcome.screenshot!.base64Data.isNotEmpty)
        AIMediaPart(
          mediaType: AIMediaType.image,
          base64Data: outcome.screenshot!.base64Data,
          mimeType: outcome.screenshot!.mimeType,
          fileName: outcome.screenshot!.mimeType.toLowerCase().contains('png')
              ? 'desktop_screenshot.png'
              : 'desktop_screenshot.jpg',
        ),
    ];

    return AIToolResult(
      toolCallId: call.id,
      name: call.name,
      content: textSummary,
      parts: outcome.screenshot != null ? parts : const [],
      isError: !outcome.ok,
    );
  }

  static ({ComputerUseAction? action, String? error}) _parseAction(
    Map<String, dynamic> args,
  ) {
    final rawAction = args['action']?.toString() ?? '';
    final type = ComputerUseActionType.tryParse(rawAction);
    if (type == null) {
      return (
        action: null,
        error:
            'Invalid or missing "action". Supported actions: ${ComputerUseActionType.values.map((e) => e.id).join(', ')}.',
      );
    }

    int? readInt(String key) {
      final value = args[key];
      if (value is int) return value;
      if (value is num && value.isFinite) return value.round();
      if (value is String) return int.tryParse(value.trim());
      return null;
    }

    final x = readInt('x');
    final y = readInt('y');
    final startX = readInt('start_x');
    final startY = readInt('start_y');
    final endX = readInt('end_x');
    final endY = readInt('end_y');
    final direction = args['direction']?.toString().trim();
    final amount = readInt('amount');
    final text = args['text']?.toString();
    final pressEnter = args['press_enter'] == true;
    final key = args['key']?.toString().trim();
    final rawKeys = args['keys'];
    final keys = rawKeys is List
        ? rawKeys
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList(growable: false)
        : const <String>[];
    final durationMs = readInt('duration_ms');
    final includeScreenshot = args['include_screenshot'] is bool
        ? args['include_screenshot'] as bool
        : true;

    switch (type) {
      case ComputerUseActionType.mouseMove:
      case ComputerUseActionType.leftClick:
      case ComputerUseActionType.doubleClick:
      case ComputerUseActionType.tripleClick:
      case ComputerUseActionType.rightClick:
      case ComputerUseActionType.middleClick:
        if (x == null || y == null) {
          return (
            action: null,
            error: 'Action "${type.id}" requires integer "x" and "y" coordinates.',
          );
        }
      case ComputerUseActionType.leftClickDrag:
        if (startX == null || startY == null || endX == null || endY == null) {
          return (
            action: null,
            error:
                'Action "left_click_drag" requires "start_x", "start_y", "end_x", and "end_y".',
          );
        }
      case ComputerUseActionType.typeText:
        if (text == null || text.isEmpty) {
          return (
            action: null,
            error: 'Action "type_text" requires non-empty "text".',
          );
        }
        if (text.length > maxTypeTextLength) {
          return (
            action: null,
            error:
                'Action "type_text" exceeds maximum length of $maxTypeTextLength characters.',
          );
        }
      case ComputerUseActionType.keyPress:
        if (key == null || key.isEmpty) {
          return (
            action: null,
            error: 'Action "key_press" requires non-empty "key".',
          );
        }
      case ComputerUseActionType.hotkey:
        if (keys.isEmpty) {
          return (
            action: null,
            error: 'Action "hotkey" requires a non-empty "keys" array.',
          );
        }
      case ComputerUseActionType.screenshot:
      case ComputerUseActionType.cursorPosition:
      case ComputerUseActionType.scroll:
      case ComputerUseActionType.wait:
        break;
    }

    return (
      action: ComputerUseAction(
        type: type,
        x: x,
        y: y,
        startX: startX,
        startY: startY,
        endX: endX,
        endY: endY,
        direction: direction,
        amount: amount,
        text: text,
        pressEnter: pressEnter,
        key: key,
        keys: keys,
        durationMs: durationMs,
        includeScreenshot: includeScreenshot,
      ),
      error: null,
    );
  }

  static String _summarizeAction(ComputerUseAction action) {
    switch (action.type) {
      case ComputerUseActionType.screenshot:
        return 'screenshot';
      case ComputerUseActionType.cursorPosition:
        return 'cursor_position';
      case ComputerUseActionType.mouseMove:
        return 'mouse_move (${action.x}, ${action.y})';
      case ComputerUseActionType.leftClick:
        return 'left_click (${action.x}, ${action.y})';
      case ComputerUseActionType.doubleClick:
        return 'double_click (${action.x}, ${action.y})';
      case ComputerUseActionType.tripleClick:
        return 'triple_click (${action.x}, ${action.y})';
      case ComputerUseActionType.rightClick:
        return 'right_click (${action.x}, ${action.y})';
      case ComputerUseActionType.middleClick:
        return 'middle_click (${action.x}, ${action.y})';
      case ComputerUseActionType.leftClickDrag:
        return 'left_click_drag (${action.startX}, ${action.startY}) → (${action.endX}, ${action.endY})';
      case ComputerUseActionType.scroll:
        return 'scroll ${action.direction ?? 'down'} ×${action.amount ?? 3}';
      case ComputerUseActionType.typeText:
        final preview = (action.text ?? '').length > 48
            ? '${action.text!.substring(0, 48)}…'
            : (action.text ?? '');
        return 'type_text "$preview"';
      case ComputerUseActionType.keyPress:
        return 'key_press ${action.key}';
      case ComputerUseActionType.hotkey:
        return 'hotkey ${action.keys.join(' + ')}';
      case ComputerUseActionType.wait:
        return 'wait ${action.durationMs ?? 1000}ms';
    }
  }
}
