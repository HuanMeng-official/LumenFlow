import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../contracts/ai_error.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';
import '../contracts/tool_approval.dart';
import 'shell_environment.dart';

/// 待用户确认的终端命令执行请求。
class ShellCommandRequest {
  const ShellCommandRequest({
    required this.shell,
    required this.command,
    required this.workingDirectory,
    required this.timeout,
  });

  final DetectedShell shell;
  final String command;
  final String workingDirectory;
  final Duration timeout;

  /// 是否为高危/修改/含管道重定向/含命令拼接的 Shell 命令。
  ///
  /// 命中时强制逐条人工确认，不写入也不命中「本对话允许此工具」缓存。
  bool get isDestructive => isDestructiveShellCommand(command);
}

final RegExp _shellMetaCharsPattern = RegExp(r'[;&|`><\r\n]|\$\(|\$\{');
final RegExp _destructiveShellCommandPattern = RegExp(
  r'(?:^|\s)(?:rm|rmdir|del|erase|rd|remove-item|ri|mv|move-item|cp|copy-item|chmod|chown|icacls|takeown|sudo|su|doas|curl|wget|invoke-webrequest|invoke-restmethod|iwr|irm|powershell|pwsh|cmd(?:\.exe)?|bash|sh|zsh|python\d*|node|npm|npx|pip\d*|cargo|reg|regedit|net|netsh|sc|schtasks|at|crontab|systemctl|service|shutdown|reboot|halt|kill|pkill|killall|taskkill|stop-process|dd|mkfs|fdisk|diskpart|format|setx|export|set-content|out-file|add-content|new-item|tee|git\s+(?:push|reset|clean|checkout|rebase|merge|commit|add|rm|branch\s+-[dD]|config)|docker|kubectl)\b',
  caseSensitive: false,
);

/// 判断 Shell 命令是否具有潜在破坏性、写入副作用、网络外连或复合元字符。
bool isDestructiveShellCommand(String command) {
  final trimmed = command.trim();
  if (trimmed.isEmpty) return true;
  if (_shellMetaCharsPattern.hasMatch(trimmed)) return true;
  if (_destructiveShellCommandPattern.hasMatch(trimmed)) return true;
  return false;
}

/// 每次执行命令前由 UI 弹出的用户确认回调。
///
/// 返回 [ToolApprovalDecision.allowOnce] 或 [ToolApprovalDecision.allowForConversation]
/// 表示用户明确放行，返回 [ToolApprovalDecision.deny] 表示拒绝。
typedef ShellApprovalCallback = Future<ToolApprovalDecision> Function(
  ShellCommandRequest request,
);

typedef ShellProcessStarter = Future<Process> Function(
  String executable,
  List<String> arguments, {
  String? workingDirectory,
  bool runInShell,
});

typedef ShellProcessKiller = Future<void> Function(
  Process process,
  ShellHostPlatform platform,
);

/// 桌面端内置终端执行工具。
///
/// 安全约束：
/// 1. 仅在桌面平台（Windows / macOS / Linux）且探测到受支持 Shell 时暴露工具定义。
/// 2. Windows 仅允许 PowerShell 7+ (pwsh) 与 Git Bash (git_bash)。
/// 3. 每次执行前必须经过 [requestApproval] 获得用户明确允许，再通过 Process.start 启动。
/// 4. 绑定 [CancellationToken]、执行超时上限与输出字节截断，防止僵死进程或内存溢出。
class BuiltInShellTool implements AIToolExecutor {
  BuiltInShellTool({
    required this.environment,
    required this.requestApproval,
    this.approvalMemory,
    this.conversationId,
    this.cancellationToken,
    String? defaultWorkingDirectory,
    ShellProcessStarter? processStarter,
    ShellProcessKiller? processKiller,
    bool Function(String path)? directoryExists,
    this.maxOutputBytes = defaultMaxOutputBytes,
  }) : _defaultWorkingDirectory =
           defaultWorkingDirectory ?? resolveDefaultWorkingDirectory(),
       _processStarter = processStarter ?? _defaultProcessStarter,
       _processKiller = processKiller ?? _defaultProcessKiller,
       _directoryExists = directoryExists ?? _defaultDirectoryExists;

  static const String toolName = 'builtin__run_shell';
  static const int defaultTimeoutSeconds = 30;
  static const int minTimeoutSeconds = 1;
  static const int maxTimeoutSeconds = 120;
  static const int defaultMaxOutputBytes = 32 * 1024;

  final ShellEnvironment environment;
  final ShellApprovalCallback requestApproval;
  final ConversationToolApprovalMemory? approvalMemory;
  final String? conversationId;
  final CancellationToken? cancellationToken;
  final String _defaultWorkingDirectory;
  final ShellProcessStarter _processStarter;
  final ShellProcessKiller _processKiller;
  final bool Function(String path) _directoryExists;
  final int maxOutputBytes;

  static String resolveDefaultWorkingDirectory() {
    final env = Platform.environment;
    final home = Platform.isWindows
        ? (env['USERPROFILE'] ?? env['HOME'])
        : env['HOME'];
    if (home != null && home.trim().isNotEmpty) {
      try {
        if (Directory(home.trim()).existsSync()) {
          return home.trim();
        }
      } catch (_) {
        // Fallback to current directory below.
      }
    }
    return Directory.current.path;
  }

  static Future<Process> _defaultProcessStarter(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    bool runInShell = false,
  }) {
    return Process.start(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      runInShell: runInShell,
    );
  }

  static bool _defaultDirectoryExists(String path) {
    if (path.trim().isEmpty) return false;
    try {
      return Directory(path).existsSync();
    } catch (_) {
      return false;
    }
  }

  static Future<void> _defaultProcessKiller(
    Process process,
    ShellHostPlatform platform,
  ) async {
    if (platform == ShellHostPlatform.windows) {
      try {
        await Process.run(
          'taskkill',
          <String>['/T', '/F', '/PID', '${process.pid}'],
          runInShell: false,
        ).timeout(const Duration(seconds: 3));
      } catch (_) {
        // Best-effort process tree termination; fall through to direct kill.
      }
    } else if (platform == ShellHostPlatform.macos ||
        platform == ShellHostPlatform.linux) {
      try {
        await Process.run(
          'pkill',
          <String>['-KILL', '-P', '${process.pid}'],
          runInShell: false,
        ).timeout(const Duration(seconds: 2));
      } catch (_) {
        // Best-effort child process termination on Unix.
      }
    }
    try {
      process.kill(ProcessSignal.sigkill);
    } catch (_) {
      try {
        process.kill();
      } catch (_) {
        // Process already exited.
      }
    }
  }

  AIToolDefinition? get definition {
    if (!environment.isSupported) return null;
    final shellIds = environment.shells.map((s) => s.id).toList(growable: false);
    final shellSummary = environment.shells
        .map((s) => '${s.id} (${s.displayName})')
        .join(', ');
    final defaultId = environment.defaultShell!.id;

    return AIToolDefinition(
      name: toolName,
      description:
          'Execute a local shell command on the user\'s ${environment.platform.displayName} '
          'desktop machine. Available shells: $shellSummary (default: $defaultId). '
          'Default working directory: $_defaultWorkingDirectory. '
          'Every command requires explicit user confirmation before execution; '
          'keep commands minimal, safe, and platform-appropriate.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'command': {
            'type': 'string',
            'description':
                'Exact command string to run in the selected shell. Must be non-empty.',
          },
          'shell': {
            'type': 'string',
            'enum': shellIds,
            'description':
                'Target shell to execute the command. Defaults to "$defaultId".',
          },
          'working_directory': {
            'type': 'string',
            'description':
                'Optional existing working directory path. Defaults to "$_defaultWorkingDirectory".',
          },
          'timeout_seconds': {
            'type': 'integer',
            'description':
                'Optional timeout in seconds ($minTimeoutSeconds-$maxTimeoutSeconds, default $defaultTimeoutSeconds).',
          },
        },
        'required': ['command'],
      },
    );
  }

  @override
  List<AIToolDefinition> get tools {
    final def = definition;
    return def == null ? const [] : <AIToolDefinition>[def];
  }

  @override
  Future<AIToolResult> execute(AIToolCall call) async {
    if (!environment.isSupported) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: 'Shell tool is unavailable on ${environment.platform.displayName}.',
        isError: true,
      );
    }

    final command = call.arguments['command']?.toString().trim() ?? '';
    if (command.isEmpty) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: 'Missing required argument: command must be a non-empty string.',
        isError: true,
      );
    }

    final rawShell = call.arguments['shell']?.toString().trim();
    final shell = environment.findById(rawShell);
    if (shell == null) {
      final allowed = environment.shells.map((s) => s.id).join(', ');
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content:
            'Unsupported shell "$rawShell" on ${environment.platform.displayName}. '
            'Allowed shells: $allowed.',
        isError: true,
      );
    }

    final rawCwd = call.arguments['working_directory']?.toString().trim();
    final cwd = (rawCwd == null || rawCwd.isEmpty)
        ? _defaultWorkingDirectory
        : rawCwd;
    if (!_directoryExists(cwd)) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: 'Working directory does not exist: $cwd',
        isError: true,
      );
    }

    final rawTimeout = call.arguments['timeout_seconds'];
    final parsedTimeout = (rawTimeout is num && rawTimeout.isFinite)
        ? rawTimeout.toInt()
        : int.tryParse(rawTimeout?.toString() ?? '') ?? defaultTimeoutSeconds;
    final timeoutSeconds = parsedTimeout.clamp(
      minTimeoutSeconds,
      maxTimeoutSeconds,
    );
    final timeout = Duration(seconds: timeoutSeconds);

    cancellationToken?.throwIfCancelled();

    final request = ShellCommandRequest(
      shell: shell,
      command: command,
      workingDirectory: cwd,
      timeout: timeout,
    );

    final alreadyAllowed =
        !request.isDestructive &&
        (approvalMemory?.isAllowed(conversationId, toolName) ?? false);

    if (!alreadyAllowed) {
      final ToolApprovalDecision decision;
      try {
        decision = await requestApproval(request);
      } catch (e) {
        if (e is AIError && e.type == AIErrorType.cancelled) {
          rethrow;
        }
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content: 'Shell command approval failed: $e',
          isError: true,
        );
      }

      cancellationToken?.throwIfCancelled();

      if (decision == ToolApprovalDecision.deny) {
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content:
              'Execution denied by the user. Do not retry this command unless the user asks.',
          isError: true,
        );
      }

      if (decision == ToolApprovalDecision.allowForConversation &&
          !request.isDestructive) {
        approvalMemory?.allow(conversationId, toolName);
      }
    }

    return _runApprovedProcess(call: call, request: request);
  }

  Future<AIToolResult> _runApprovedProcess({
    required AIToolCall call,
    required ShellCommandRequest request,
  }) async {
    Process process;
    try {
      process = await _processStarter(
        request.shell.executablePath,
        request.shell.buildArguments(request.command),
        workingDirectory: request.workingDirectory,
        runInShell: false,
      );
      // 立即关闭标准输入，避免等待 stdin 的交互命令无限阻塞至超时。
      try {
        unawaited(process.stdin.close().catchError((Object _) {}));
      } catch (_) {}
    } catch (e) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content:
            'Failed to start ${request.shell.displayName} (${request.shell.executablePath}): $e',
        isError: true,
      );
    }

    final stdoutCollector = _BoundedByteCollector(maxOutputBytes);
    final stderrCollector = _BoundedByteCollector(maxOutputBytes);

    final stdoutSub = process.stdout.listen(
      stdoutCollector.add,
      onError: (_) {},
      cancelOnError: false,
    );
    final stderrSub = process.stderr.listen(
      stderrCollector.add,
      onError: (_) {},
      cancelOnError: false,
    );

    var timedOut = false;
    var cancelled = false;
    Timer? timeoutTimer;
    void Function()? removeCancelListener;

    Future<void> terminateProcess() async {
      await _processKiller(process, environment.platform);
    }

    timeoutTimer = Timer(request.timeout, () {
      timedOut = true;
      unawaited(terminateProcess());
    });

    if (cancellationToken != null) {
      removeCancelListener = cancellationToken!.addListener(() {
        cancelled = true;
        unawaited(terminateProcess());
      });
    }

    int exitCode;
    try {
      exitCode = await process.exitCode;
    } finally {
      timeoutTimer.cancel();
      removeCancelListener?.call();
      await Future.wait<void>([
        stdoutSub.asFuture<void>().timeout(
          const Duration(milliseconds: 500),
          onTimeout: () => stdoutSub.cancel(),
        ),
        stderrSub.asFuture<void>().timeout(
          const Duration(milliseconds: 500),
          onTimeout: () => stderrSub.cancel(),
        ),
      ]).catchError((_) => const <void>[]);
    }

    if (cancelled || (cancellationToken?.isCancelled ?? false)) {
      throw const AIError(
        type: AIErrorType.cancelled,
        message: 'Request cancelled',
      );
    }

    final stdoutText = stdoutCollector.decode();
    final stderrText = stderrCollector.decode();

    final buffer = StringBuffer()
      ..writeln('shell: ${request.shell.displayName} (${request.shell.id})')
      ..writeln('working_directory: ${request.workingDirectory}')
      ..writeln('exit_code: $exitCode');

    if (timedOut) {
      buffer.writeln(
        'status: timed out after ${request.timeout.inSeconds} seconds',
      );
    }

    if (stdoutText.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('--- stdout ---')
        ..writeln(stdoutText);
      if (stdoutCollector.truncated) {
        buffer.writeln('[stdout truncated at $maxOutputBytes bytes]');
      }
    }

    if (stderrText.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('--- stderr ---')
        ..writeln(stderrText);
      if (stderrCollector.truncated) {
        buffer.writeln('[stderr truncated at $maxOutputBytes bytes]');
      }
    }

    if (stdoutText.isEmpty && stderrText.isEmpty && !timedOut) {
      buffer
        ..writeln()
        ..writeln('(no output)');
    }

    return AIToolResult(
      toolCallId: call.id,
      name: call.name,
      content: buffer.toString().trimRight(),
      isError: timedOut || exitCode != 0,
    );
  }
}

class _BoundedByteCollector {
  _BoundedByteCollector(this.maxBytes);

  final int maxBytes;
  final List<int> _bytes = <int>[];
  bool truncated = false;

  void add(List<int> chunk) {
    if (chunk.isEmpty) return;
    final remaining = maxBytes - _bytes.length;
    if (remaining <= 0) {
      truncated = true;
      return;
    }
    if (chunk.length <= remaining) {
      _bytes.addAll(chunk);
    } else {
      _bytes.addAll(chunk.sublist(0, remaining));
      truncated = true;
    }
  }

  String decode() {
    if (_bytes.isEmpty) return '';
    // 若在 maxOutputBytes 边界截断，先剥离末尾可能被劈开的不完整 UTF-8 尾字节（最多 3 字节），
    // 防止误触发 FormatException 回退到 Windows CP1252/GBK 造成整段中文输出乱码。
    var sliceEnd = _bytes.length;
    if (truncated) {
      var trim = 0;
      while (trim < 3 && sliceEnd > 0) {
        final b = _bytes[sliceEnd - 1];
        if ((b & 0xC0) == 0x80) {
          // UTF-8 续字节 10xxxxxx
          sliceEnd--;
          trim++;
        } else if ((b & 0x80) != 0) {
          // UTF-8 多字节起始字节 11xxxxxx（无足够续字节）
          sliceEnd--;
          break;
        } else {
          break;
        }
      }
    }
    final view = sliceEnd == _bytes.length ? _bytes : _bytes.sublist(0, sliceEnd);
    try {
      return utf8.decode(view, allowMalformed: false).trimRight();
    } on FormatException {
      try {
        return systemEncoding.decode(_bytes).trimRight();
      } catch (_) {
        return utf8.decode(_bytes, allowMalformed: true).trimRight();
      }
    }
  }
}
