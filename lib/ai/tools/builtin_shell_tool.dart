import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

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

  /// 会话级放行缓存键：严格绑定 Shell 类型、命令类别（git 与普通只读命令隔离）及规范化工作目录，
  /// 防止一次在安全目录中放行只读命令后被模型切换至不可信工作目录或跨命令类别静默执行。
  String get approvalKey {
    final normalizedCwd = p.normalize(p.absolute(workingDirectory)).toLowerCase();
    final tokens = command
        .trim()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    final category =
        tokens.isNotEmpty && tokens.first.toLowerCase() == 'git'
        ? 'git'
        : 'readonly';
    return '${BuiltInShellTool.toolName}:${shell.id}:$category:$normalizedCwd';
  }
}

final RegExp _shellForbiddenAutoApproveChars = RegExp(
  r'''[;&|`><\r\n$\(\)\{\}\[\]'"\\\u2028\u2029\x00-\x1F\x7F]''',
);

/// 仅在零参数时允许自动放行的纯信息查询命令（阻止 GNU `date -f <file>` 读文件、`date -s` / `hostname <new>` 修改状态）。
const Set<String> _safeNoArgShellCommands = <String>{
  'pwd',
  'get-location',
  'gl',
  'date',
  'get-date',
  'whoami',
  'hostname',
  'uname',
};

/// 允许带简单只读选项的目录列表命令（禁止绝对路径、盘符、主目录展开与 `..` 路径穿越）。
const Set<String> _safeReadOnlyListingCommands = <String>{
  'ls',
  'dir',
  'get-childitem',
  'gci',
};

/// 允许带简单命令名参数的定位命令（禁止路径分隔符与穿越）。
const Set<String> _safeLookupCommands = <String>{
  'which',
  'where',
  'get-command',
};

/// 纯输出文本命令（元字符已被 [_shellForbiddenAutoApproveChars] 完全阻断）。
const Set<String> _safePureOutputCommands = <String>{
  'echo',
  'write-output',
};

const Set<String> _safeReadOnlyGitSubcommands = <String>{
  'status',
  'log',
  'diff',
  'show',
  'rev-parse',
  '--version',
};

const Set<String> _unsafeGitFlags = <String>{
  '-c',
  '-C',
  '-p',
  '-G',
  '-S',
  '--git-dir',
  '--work-tree',
  '--exec-path',
  '--upload-pack',
  '--receive-pack',
  '--ext-diff',
  '--external-diff',
  '--output',
  '--no-index',
  '--textconv',
  '--config-env',
  '--paginate',
  '--no-pager',
  '--diff-filter',
  '--word-diff-regex',
  '--pickaxe-regex',
};

bool _hasUnsafePathArgument(String arg) {
  return arg.startsWith('/') ||
      arg.startsWith('~') ||
      arg.contains('..') ||
      arg.contains(':') ||
      arg.contains('\\');
}

/// 判断 Shell 命令是否需要强制逐条人工确认（非严格只读白名单命令一律按高危/破坏性处理）。
///
/// 采用白名单反转策略：仅当命令不含任何元字符、引号、转义、控制字符与 Unicode 行分隔符，
/// 且首词命中显式只读白名单并满足严格参数边界校验（阻止 `date -f` / `git diff --no-index`
/// 任意文件读取及越界路径访问）时返回 false，其余所有命令一律返回 true，
/// 禁止走「本对话允许此工具」自动放行。
bool isDestructiveShellCommand(String command) {
  final trimmed = command.trim();
  if (trimmed.isEmpty) return true;
  if (_shellForbiddenAutoApproveChars.hasMatch(trimmed)) return true;

  final tokens = trimmed
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList(growable: false);
  if (tokens.isEmpty) return true;

  final executable = tokens.first;
  // 拒绝带路径前缀、驱动器号或静态类型调用的命令（如 /bin/rm、./run.sh、C:\...）。
  if (executable.contains('/') ||
      executable.contains('\\') ||
      executable.contains(':')) {
    return true;
  }

  final lowerExe = executable.toLowerCase();
  if (_safeNoArgShellCommands.contains(lowerExe)) {
    return tokens.length != 1;
  }

  if (_safePureOutputCommands.contains(lowerExe)) {
    return false;
  }

  if (_safeReadOnlyListingCommands.contains(lowerExe)) {
    for (var i = 1; i < tokens.length; i++) {
      if (_hasUnsafePathArgument(tokens[i])) {
        return true;
      }
    }
    return false;
  }

  if (_safeLookupCommands.contains(lowerExe)) {
    for (var i = 1; i < tokens.length; i++) {
      final arg = tokens[i];
      if (_hasUnsafePathArgument(arg) || arg.contains('/')) {
        return true;
      }
    }
    return false;
  }

  if (lowerExe == 'git') {
    if (tokens.length < 2) return true;
    final sub = tokens[1].toLowerCase();
    if (!_safeReadOnlyGitSubcommands.contains(sub)) {
      if (sub == 'branch') {
        // 仅允许无修改参数地查看分支列表。
        for (var i = 2; i < tokens.length; i++) {
          final arg = tokens[i];
          final lowerArg = arg.toLowerCase();
          if (_hasUnsafePathArgument(arg) ||
              lowerArg == '-d' ||
              lowerArg == '-m' ||
              lowerArg == '-c' ||
              lowerArg == '-f' ||
              lowerArg.startsWith('--delete') ||
              lowerArg.startsWith('--move') ||
              lowerArg.startsWith('--copy') ||
              lowerArg.startsWith('--force') ||
              lowerArg.startsWith('--set-upstream') ||
              lowerArg.startsWith('--unset-upstream') ||
              !arg.startsWith('-')) {
            return true;
          }
        }
        return false;
      }
      return true;
    }
    for (var i = 2; i < tokens.length; i++) {
      final arg = tokens[i];
      if (_hasUnsafePathArgument(arg)) {
        return true;
      }
      final flagName = arg.contains('=')
          ? arg.substring(0, arg.indexOf('='))
          : arg;
      final lowerFlag = flagName.toLowerCase();
      if (_unsafeGitFlags.contains(flagName) ||
          _unsafeGitFlags.contains(lowerFlag) ||
          flagName.startsWith('-c') ||
          flagName.startsWith('-C') ||
          lowerFlag.startsWith('--output') ||
          lowerFlag.startsWith('--no-index') ||
          lowerFlag.startsWith('--ext-diff') ||
          lowerFlag.startsWith('--external-diff') ||
          lowerFlag.startsWith('--textconv') ||
          lowerFlag.startsWith('--config-env')) {
        return true;
      }
    }
    return false;
  }

  return true;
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
class BuiltInShellTool implements CancellableToolExecutor {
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
  Future<AIToolResult> execute(AIToolCall call) {
    return executeCancellable(call, cancellationToken: cancellationToken);
  }

  @override
  Future<AIToolResult> executeCancellable(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  }) async {
    final effectiveToken = cancellationToken ?? this.cancellationToken;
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

    effectiveToken?.throwIfCancelled();

    final request = ShellCommandRequest(
      shell: shell,
      command: command,
      workingDirectory: cwd,
      timeout: timeout,
    );

    final alreadyAllowed =
        !request.isDestructive &&
        (approvalMemory?.isAllowed(conversationId, request.approvalKey) ??
            false);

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

      effectiveToken?.throwIfCancelled();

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
        approvalMemory?.allow(conversationId, request.approvalKey);
      }
    }

    // 对静默复用的只读 git 命令注入防钩子/防外部差异器参数，避免 .git/config 触发意外执行。
    final effectiveCommand =
        alreadyAllowed &&
            !request.isDestructive &&
            request.command.toLowerCase().startsWith('git ')
        ? 'git -c core.fsmonitor=false -c core.pager=cat -c diff.external= ${request.command.substring(4)}'
        : request.command;

    return _runApprovedProcess(
      call: call,
      request: effectiveCommand == request.command
          ? request
          : ShellCommandRequest(
              shell: request.shell,
              command: effectiveCommand,
              workingDirectory: request.workingDirectory,
              timeout: request.timeout,
            ),
      effectiveToken: effectiveToken,
    );
  }

  Future<AIToolResult> _runApprovedProcess({
    required AIToolCall call,
    required ShellCommandRequest request,
    CancellationToken? effectiveToken,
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

    if (effectiveToken != null) {
      removeCancelListener = effectiveToken.addListener(() {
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

    if (cancelled || (effectiveToken?.isCancelled ?? false)) {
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
    // 若在 maxOutputBytes 边界截断，先检查末尾 UTF-8 序列是否完整；
    // 仅在不完整时剥离残缺尾序列，避免误裁剪完整的 4 字节 UTF-8 字符（如 Emoji）触发乱码回退。
    var sliceEnd = _bytes.length;
    if (truncated && sliceEnd > 0) {
      var contCount = 0;
      var idx = sliceEnd - 1;
      while (idx >= 0 && contCount < 3 && (_bytes[idx] & 0xC0) == 0x80) {
        contCount++;
        idx--;
      }
      if (idx >= 0) {
        final lead = _bytes[idx];
        final int expectedLen;
        if ((lead & 0x80) == 0) {
          expectedLen = 1;
        } else if ((lead & 0xE0) == 0xC0) {
          expectedLen = 2;
        } else if ((lead & 0xF0) == 0xE0) {
          expectedLen = 3;
        } else if ((lead & 0xF8) == 0xF0) {
          expectedLen = 4;
        } else {
          // 孤立续字节或非法首字节，裁剪掉这部分尾部字节。
          expectedLen = -1;
        }
        final actualLen = sliceEnd - idx;
        if (expectedLen < 0 || actualLen < expectedLen) {
          sliceEnd = idx;
        }
      } else {
        sliceEnd = 0;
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
