import '../contracts/ai_error.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';
import 'mcp_client.dart';
import 'mcp_models.dart';

class _ServerResult {
  final McpServerConfig server;
  final McpConnection? connection;
  final List<McpTool> tools;
  final Object? error;

  const _ServerResult({
    required this.server,
    this.connection,
    this.tools = const [],
    this.error,
  });
}

/// 已注册 MCP 工具的元信息（供权限确认门展示服务器名、原始工具名及风险标注）。
class McpToolInvocationInfo {
  const McpToolInvocationInfo({
    required this.serverId,
    required this.serverName,
    required this.tool,
  });

  final String serverId;
  final String serverName;
  final McpTool tool;
}

/// Merges tools from multiple MCP servers and routes executions by prefix.
class McpToolManager implements CancellableToolExecutor {
  McpToolManager({
    required this._servers,
    required this._connectionFactory,
    this.timeout = const Duration(seconds: 20),
  });

  final List<McpServerConfig> _servers;
  final McpConnection Function(McpServerConfig config) _connectionFactory;
  final Duration timeout;

  final Map<String, McpConnection> _connections = {};
  final Map<String, String> _serverNamesById = {};
  final Map<String, McpTool> _toolsByPrefixedName = {};
  final Map<String, String> _serverByPrefixedName = {};
  final Map<String, String> _errors = {};

  List<AIToolDefinition> _definitions = const [];
  int _refreshGeneration = 0;

  Map<String, String> get errors => Map.unmodifiable(_errors);

  @override
  List<AIToolDefinition> get tools => _definitions;

  /// 按带前缀的暴露名称查询对应 MCP 工具及其所属服务器元信息。
  McpToolInvocationInfo? describeTool(String prefixedName) {
    final serverId = _serverByPrefixedName[prefixedName];
    final tool = _toolsByPrefixedName[prefixedName];
    if (serverId == null || tool == null) return null;
    return McpToolInvocationInfo(
      serverId: serverId,
      serverName: _serverNamesById[serverId] ?? serverId,
      tool: tool,
    );
  }

  Future<void> refresh() async {
    final generation = ++_refreshGeneration;

    final enabled = _servers.where((server) => server.enabled).toList();
    final results = await Future.wait(enabled.map(_connect));

    if (generation != _refreshGeneration) {
      for (final result in results) {
        try {
          await result.connection?.close();
        } catch (_) {
          // Ignore cleanup errors for superseded refreshes.
        }
      }
      return;
    }

    // 在临时映射中原子构建新状态，完成后一次性切换并仅关闭被替换的旧连接，
    // 避免刷新期间中断健康服务器上的在途工具调用。
    final nextConnections = <String, McpConnection>{};
    final nextServerNames = <String, String>{};
    final nextToolsByPrefixed = <String, McpTool>{};
    final nextServerByPrefixed = <String, String>{};
    final nextErrors = <String, String>{};
    final supersededConnections = <McpConnection>[];

    for (final result in results) {
      if (result.error != null) {
        nextErrors[result.server.id] = result.error.toString();
        continue;
      }

      final connection = result.connection;
      if (connection == null) continue;
      final duplicate = nextConnections[result.server.id];
      if (duplicate != null && !identical(duplicate, connection)) {
        supersededConnections.add(duplicate);
      }
      nextConnections[result.server.id] = connection;
      nextServerNames[result.server.id] = result.server.name;

      for (final tool in result.tools) {
        var prefixed = _prefix(result.server.id, tool.name);
        var attempt = 0;
        while (nextToolsByPrefixed.containsKey(prefixed)) {
          prefixed = _appendHash(
            _prefix(result.server.id, tool.name),
            '${tool.name}#${attempt++}',
          );
        }
        nextToolsByPrefixed[prefixed] = tool;
        nextServerByPrefixed[prefixed] = result.server.id;
      }
    }

    if (generation != _refreshGeneration) {
      for (final connection in nextConnections.values) {
        try {
          await connection.close();
        } catch (_) {}
      }
      for (final connection in supersededConnections) {
        try {
          await connection.close();
        } catch (_) {}
      }
      return;
    }

    final previousConnections = List<McpConnection>.of(_connections.values);
    _connections
      ..clear()
      ..addAll(nextConnections);
    _serverNamesById
      ..clear()
      ..addAll(nextServerNames);
    _toolsByPrefixedName
      ..clear()
      ..addAll(nextToolsByPrefixed);
    _serverByPrefixedName
      ..clear()
      ..addAll(nextServerByPrefixed);
    _errors
      ..clear()
      ..addAll(nextErrors);
    _definitions = nextToolsByPrefixed.entries
        .map((entry) => entry.value.toDefinition(name: entry.key))
        .toList();

    for (final old in <McpConnection>[
      ...previousConnections,
      ...supersededConnections,
    ]) {
      if (_connections.values.any((active) => identical(active, old))) {
        continue;
      }
      try {
        await old.close();
      } catch (_) {}
    }
  }

  Future<_ServerResult> _connect(McpServerConfig server) async {
    McpConnection? connection;
    try {
      connection = _connectionFactory(server);
      final serverTools =
          await connection.initializeAndListTools().timeout(timeout);
      return _ServerResult(
        server: server,
        connection: connection,
        tools: serverTools,
      );
    } catch (error) {
      try {
        await connection?.close();
      } catch (_) {
        // A failing close must not hide the original error.
      }
      return _ServerResult(server: server, error: error);
    }
  }

  @override
  Future<AIToolResult> execute(AIToolCall call) {
    return executeCancellable(call);
  }

  @override
  Future<AIToolResult> executeCancellable(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();

    final serverId = _serverByPrefixedName[call.name];
    if (serverId == null) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: 'Unknown tool: ${call.name}',
        isError: true,
      );
    }

    final connection = _connections[serverId];
    if (connection == null) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: 'MCP server not connected: $serverId',
        isError: true,
      );
    }

    final originalName = _toolsByPrefixedName[call.name]?.name ?? call.name;
    return executeBoundTool(
      call,
      serverId: serverId,
      originalToolName: originalName,
      cancellationToken: cancellationToken,
    );
  }

  /// 按审批阶段锁定的精确 (serverId, originalToolName) 执行外部 MCP 工具，防止刷新期间名称重映射。
  Future<AIToolResult> executeBoundTool(
    AIToolCall call, {
    required String serverId,
    required String originalToolName,
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();

    final connection = _connections[serverId];
    if (connection == null) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: 'MCP server not connected: $serverId',
        isError: true,
      );
    }

    try {
      final result = await connection.callTool(
        originalToolName,
        call.arguments,
        cancellationToken: cancellationToken,
      );
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: result.content,
        isError: result.isError,
      );
    } on AIError catch (error) {
      if (error.type == AIErrorType.cancelled) {
        rethrow;
      }
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: error.toString(),
        isError: true,
      );
    } catch (error) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: error.toString(),
        isError: true,
      );
    }
  }

  Future<void> dispose() async {
    _refreshGeneration++;
    await _disposeConnections();
  }

  Future<void> _disposeConnections() async {
    for (final connection in _connections.values) {
      try {
        await connection.close();
      } catch (_) {
        // Keep disposing the remaining connections.
      }
    }
    _connections.clear();
    _serverNamesById.clear();
    _toolsByPrefixedName.clear();
    _serverByPrefixedName.clear();
    _definitions = const [];
    _errors.clear();
  }

  String _prefix(String serverId, String toolName) {
    final serverSegment = _serverSegment(serverId);
    final prefix = 'mcp__${serverSegment}__';
    final maxToolLength = 64 - prefix.length;

    var toolPart = _sanitize(toolName);
    if (toolPart.isEmpty) toolPart = 'tool';

    if (toolPart.length > maxToolLength) {
      final suffix = '_${_shortHash(toolName)}';
      final cut = maxToolLength - suffix.length;
      toolPart = cut > 0
          ? '${toolPart.substring(0, cut)}$suffix'
          : suffix;
    }

    return '$prefix$toolPart';
  }

  String _appendHash(String prefixed, String original) {
    final suffix = '_${_shortHash(original)}';
    final base = prefixed.length + suffix.length > 64
        ? prefixed.substring(0, 64 - suffix.length)
        : prefixed;
    return '$base$suffix';
  }

  String _serverSegment(String id) {
    var sanitized = _sanitize(id);
    if (sanitized.isEmpty) sanitized = 'server';
    if (sanitized.length > 20) {
      sanitized = '${sanitized.substring(0, 11)}_${_shortHash(id)}';
    }
    return sanitized;
  }

  String _sanitize(String value) {
    return value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  }

  String _shortHash(String value) {
    var hash = 0x811c9dc5;
    for (final code in value.codeUnits) {
      hash ^= code;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
