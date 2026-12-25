import 'dart:async';
import 'dart:convert';

import '../contracts/ai_error.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';
import '../contracts/tool_approval.dart';
import '../transport/http_stream_utils.dart';
import 'mcp_tool_manager.dart';

/// 待用户确认的外部 MCP 工具调用请求。
class McpToolApprovalRequest {
  const McpToolApprovalRequest({
    required this.prefixedName,
    required this.serverId,
    required this.serverName,
    required this.toolName,
    this.toolTitle,
    this.description = '',
    required this.arguments,
    required this.argumentsJson,
    this.annotations,
  });

  final String prefixedName;
  final String serverId;
  final String serverName;
  final String toolName;
  final String? toolTitle;
  final String description;
  final Map<String, dynamic> arguments;
  final String argumentsJson;
  final Map<String, dynamic>? annotations;

  /// 按 MCP 规范：仅当显式声明 destructiveHint == false 或 readOnlyHint == true 时视为非破坏性，
  /// 未标注的非只读工具默认按破坏性处理（每次确认，不写入会话放行缓存）。
  bool get isDestructive {
    final explicit = annotations?['destructiveHint'];
    if (explicit is bool) return explicit;
    return annotations?['readOnlyHint'] != true;
  }

  /// MCP 规范声明为只读且非破坏性操作。
  bool get isReadOnly =>
      annotations?['readOnlyHint'] == true && !isDestructive;

  /// 会话级放行键，按服务器与原始工具名隔离。
  String get approvalKey => 'mcp:$serverId:$toolName';

  /// 格式化用于确认弹窗展示的参数文本。
  String get formattedArguments {
    if (arguments.isNotEmpty) {
      return const JsonEncoder.withIndent('  ').convert(arguments);
    }
    final trimmed = argumentsJson.trim();
    if (trimmed.isEmpty || trimmed == '{}') return '{}';
    return trimmed;
  }
}

/// 每次调用外部 MCP 工具前由 UI 弹出的权限确认回调。
typedef McpApprovalCallback = Future<ToolApprovalDecision> Function(
  McpToolApprovalRequest request,
);

/// 为 [McpToolManager] 叠加统一人工权限确认门的执行器。
///
/// 安全约束：
/// 1. 所有外部 MCP 工具默认先经过用户确认再调用远程/本地 MCP 服务器。
/// 2. 非破坏性工具支持「本对话允许此工具」，权限严格隔离在当前对话与单个工具内。
/// 3. destructiveHint == true 的破坏性工具始终强制每次确认，不写入会话白名单。
class GuardedMcpToolExecutor implements CancellableToolExecutor {
  GuardedMcpToolExecutor({
    required this.manager,
    required this.requestApproval,
    this.approvalMemory,
    this.conversationId,
    this.cancellationToken,
  });

  final McpToolManager manager;
  final McpApprovalCallback requestApproval;
  final ConversationToolApprovalMemory? approvalMemory;
  final String? conversationId;
  final CancellationToken? cancellationToken;
  Future<void> _approvalTail = Future<void>.value();

  Future<ToolApprovalDecision> _requestApprovalSerialized(
    McpToolApprovalRequest request,
    CancellationToken? effectiveToken,
  ) {
    final prev = _approvalTail;
    final completer = Completer<ToolApprovalDecision>();

    Future<void> run() async {
      try {
        effectiveToken?.throwIfCancelled();
        // 在串行临界区内复查审批缓存，避免并行调用同一工具时弹出重复确认框。
        if (!request.isDestructive &&
            (approvalMemory?.isAllowed(conversationId, request.approvalKey) ??
                false)) {
          completer.complete(ToolApprovalDecision.allowOnce);
          return;
        }
        final decision = await raceWithCancellation(
          requestApproval(request),
          effectiveToken,
        );
        if (decision == ToolApprovalDecision.allowForConversation &&
            !request.isDestructive) {
          approvalMemory?.allow(conversationId, request.approvalKey);
        }
        completer.complete(decision);
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    }

    _approvalTail = prev.catchError((Object _) {}).then((_) => run());
    return completer.future;
  }

  @override
  List<AIToolDefinition> get tools => manager.tools;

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

    final info = manager.describeTool(call.name);
    if (info == null) {
      // 严禁在工具元数据缺失（如并发 refresh 期间）时绕过审批门直接放行执行。
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: 'Unknown or unavailable MCP tool: ${call.name}',
        isError: true,
      );
    }

    final request = McpToolApprovalRequest(
      prefixedName: call.name,
      serverId: info.serverId,
      serverName: info.serverName,
      toolName: info.tool.name,
      toolTitle: info.tool.title,
      description: info.tool.description,
      arguments: call.arguments,
      argumentsJson: call.argumentsJson,
      annotations: info.tool.annotations,
    );

    final alreadyAllowed =
        !request.isDestructive &&
        (approvalMemory?.isAllowed(conversationId, request.approvalKey) ??
            false);

    if (!alreadyAllowed) {
      final ToolApprovalDecision decision;
      try {
        decision = await _requestApprovalSerialized(request, effectiveToken);
      } catch (e) {
        if (e is AIError && e.type == AIErrorType.cancelled) {
          rethrow;
        }
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content: 'MCP tool approval failed: $e',
          isError: true,
        );
      }

      effectiveToken?.throwIfCancelled();

      if (decision == ToolApprovalDecision.deny) {
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content:
              'Execution denied by the user. Do not retry this MCP tool call unless the user asks.',
          isError: true,
        );
      }
    }

    return manager.executeCancellable(
      call,
      cancellationToken: effectiveToken,
    );
  }
}
