import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

/// 支持的桌面端 Shell 类型。
///
/// 1. Windows 仅允许 PowerShell 7+（pwsh）与 Git Bash（git_bash）。
/// 2. macOS / Linux 允许 zsh 与 bash。
/// 3. Android / iOS 不提供任何 Shell 工具。
enum ShellKind {
  pwsh('pwsh', 'PowerShell 7+'),
  gitBash('git_bash', 'Git Bash'),
  zsh('zsh', 'zsh'),
  bash('bash', 'bash');

  const ShellKind(this.id, this.displayName);

  final String id;
  final String displayName;
}

/// 宿主机平台枚举（支持测试注入覆盖）。
enum ShellHostPlatform {
  windows('Windows'),
  macos('macOS'),
  linux('Linux'),
  android('Android'),
  ios('iOS'),
  other('Other');

  const ShellHostPlatform(this.displayName);

  final String displayName;

  bool get isDesktop =>
      this == ShellHostPlatform.windows ||
      this == ShellHostPlatform.macos ||
      this == ShellHostPlatform.linux;

  static ShellHostPlatform current() {
    if (kIsWeb) return ShellHostPlatform.other;
    if (Platform.isWindows) return ShellHostPlatform.windows;
    if (Platform.isMacOS) return ShellHostPlatform.macos;
    if (Platform.isLinux) return ShellHostPlatform.linux;
    if (Platform.isAndroid) return ShellHostPlatform.android;
    if (Platform.isIOS) return ShellHostPlatform.ios;
    return ShellHostPlatform.other;
  }
}

/// 本机探测到的单个可用 Shell。
class DetectedShell {
  const DetectedShell({
    required this.kind,
    required this.executablePath,
  });

  final ShellKind kind;
  final String executablePath;

  String get id => kind.id;
  String get displayName => kind.displayName;

  /// 构建非交互、单次命令执行参数（直接启动目标 Shell，不经过 cmd.exe）。
  List<String> buildArguments(String command) {
    switch (kind) {
      case ShellKind.pwsh:
        return <String>[
          '-NoLogo',
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          command,
        ];
      case ShellKind.gitBash:
        return <String>['-c', command];
      case ShellKind.zsh:
      case ShellKind.bash:
        return <String>['-c', command];
    }
  }
}

/// 当前平台的 Shell 环境探测结果。
class ShellEnvironment {
  const ShellEnvironment({
    required this.platform,
    required this.shells,
  });

  final ShellHostPlatform platform;
  final List<DetectedShell> shells;

  bool get isDesktop => platform.isDesktop;

  bool get isSupported => platform.isDesktop && shells.isNotEmpty;

  DetectedShell? get defaultShell => shells.isNotEmpty ? shells.first : null;

  DetectedShell? findById(String? id) {
    if (id == null || id.trim().isEmpty) return defaultShell;
    final normalized = id.trim().toLowerCase();
    for (final shell in shells) {
      if (shell.id == normalized) return shell;
    }
    return null;
  }

  String get displaySummary =>
      shells.map((shell) => shell.displayName).join(' / ');
}

typedef FileExistsPredicate = bool Function(String path);

/// 探测当前宿主机平台实际安装的受支持 Shell。
class ShellEnvironmentDetector {
  ShellEnvironmentDetector({
    ShellHostPlatform? platformOverride,
    FileExistsPredicate? fileExists,
    Map<String, String>? environment,
  }) : _platform = platformOverride ?? ShellHostPlatform.current(),
       _fileExists = fileExists ?? _defaultFileExists,
       _environment = environment ?? Platform.environment;

  final ShellHostPlatform _platform;
  final FileExistsPredicate _fileExists;
  final Map<String, String> _environment;

  static ShellEnvironment? _cached;

  /// 返回缓存的本机探测结果；移动端始终返回空列表。
  static ShellEnvironment detectCached() {
    return _cached ??= ShellEnvironmentDetector().detect();
  }

  /// 仅用于测试重置缓存。
  @visibleForTesting
  static void resetCacheForTest() {
    _cached = null;
  }

  static bool _defaultFileExists(String path) {
    if (path.trim().isEmpty) return false;
    try {
      return File(path).existsSync();
    } catch (_) {
      return false;
    }
  }

  ShellEnvironment detect() {
    switch (_platform) {
      case ShellHostPlatform.windows:
        return ShellEnvironment(
          platform: _platform,
          shells: _detectWindowsShells(),
        );
      case ShellHostPlatform.macos:
        return ShellEnvironment(
          platform: _platform,
          shells: _detectUnixShells(preferZsh: true),
        );
      case ShellHostPlatform.linux:
        return ShellEnvironment(
          platform: _platform,
          shells: _detectUnixShells(preferZsh: false),
        );
      case ShellHostPlatform.android:
      case ShellHostPlatform.ios:
      case ShellHostPlatform.other:
        return ShellEnvironment(platform: _platform, shells: const []);
    }
  }

  List<DetectedShell> _detectWindowsShells() {
    final detected = <DetectedShell>[];

    final pwshPath = _findWindowsPwsh();
    if (pwshPath != null) {
      detected.add(
        DetectedShell(kind: ShellKind.pwsh, executablePath: pwshPath),
      );
    }

    final gitBashPath = _findWindowsGitBash();
    if (gitBashPath != null) {
      detected.add(
        DetectedShell(kind: ShellKind.gitBash, executablePath: gitBashPath),
      );
    }

    return List<DetectedShell>.unmodifiable(detected);
  }

  String? _findWindowsPwsh() {
    final candidates = <String>[];

    final programFiles = _envCaseInsensitive('ProgramFiles');
    final programFilesX86 = _envCaseInsensitive('ProgramFiles(x86)');
    final localAppData = _envCaseInsensitive('LOCALAPPDATA');

    // 优先探测标准系统安装路径，降低 PATH 目录优先级劫持风险。
    if (programFiles != null) {
      candidates.add(p.windows.join(programFiles, 'PowerShell', '7', 'pwsh.exe'));
      candidates.add(
        p.windows.join(programFiles, 'PowerShell', '7-preview', 'pwsh.exe'),
      );
    }
    if (programFilesX86 != null) {
      candidates.add(
        p.windows.join(programFilesX86, 'PowerShell', '7', 'pwsh.exe'),
      );
    }
    if (localAppData != null) {
      candidates.add(
        p.windows.join(localAppData, 'Microsoft', 'WindowsApps', 'pwsh.exe'),
      );
    }

    for (final dir in _pathEntries(separator: ';')) {
      candidates.add(p.windows.join(dir, 'pwsh.exe'));
    }

    return _firstExisting(candidates);
  }

  String? _findWindowsGitBash() {
    final candidates = <String>[];

    final programFiles = _envCaseInsensitive('ProgramFiles');
    final programFilesX86 = _envCaseInsensitive('ProgramFiles(x86)');
    final localAppData = _envCaseInsensitive('LOCALAPPDATA');

    for (final base in <String?>[
      programFiles,
      programFilesX86,
      if (localAppData != null) p.windows.join(localAppData, 'Programs'),
    ]) {
      if (base == null || base.isEmpty) continue;
      candidates.add(p.windows.join(base, 'Git', 'bin', 'bash.exe'));
      candidates.add(p.windows.join(base, 'Git', 'usr', 'bin', 'bash.exe'));
    }

    /*
     * 兼容通过 PATH 中 git.exe 或 Git\bin / Git\usr\bin 推导的自定义安装位置，
     * 同时明确排除 Windows System32 / Sysnative / WindowsApps 下的 WSL bash.exe。
     */
    for (final dir in _pathEntries(separator: ';')) {
      final normalizedDir = dir.replaceAll('/', '\\').toLowerCase();
      if (_isExcludedWslPath(normalizedDir)) {
        continue;
      }

      if (normalizedDir.contains(r'\git\')) {
        candidates.add(p.windows.join(dir, 'bash.exe'));
      }

      final gitExe = p.windows.join(dir, 'git.exe');
      if (_fileExists(gitExe)) {
        final parent = p.windows.dirname(dir);
        candidates.add(p.windows.join(parent, 'bin', 'bash.exe'));
        candidates.add(p.windows.join(parent, 'usr', 'bin', 'bash.exe'));
      }
    }

    return _firstExisting(candidates);
  }

  static bool _isExcludedWslPath(String lowerPath) {
    return lowerPath.contains(r'\windows\system32') ||
        lowerPath.contains(r'\windows\sysnative') ||
        lowerPath.contains(r'\windows\syswow64') ||
        lowerPath.contains(r'\microsoft\windowsapps');
  }

  List<DetectedShell> _detectUnixShells({required bool preferZsh}) {
    final userShell = (_environment['SHELL'] ?? '').trim();
    final userBase = userShell.isEmpty ? '' : p.posix.basename(userShell);

    final zshFirst = userBase == 'zsh' || (userBase != 'bash' && preferZsh);
    final order = zshFirst
        ? const <ShellKind>[ShellKind.zsh, ShellKind.bash]
        : const <ShellKind>[ShellKind.bash, ShellKind.zsh];

    final detected = <DetectedShell>[];
    for (final kind in order) {
      final execName = kind == ShellKind.zsh ? 'zsh' : 'bash';
      final candidates = <String>[
        if (userShell.isNotEmpty && userBase == execName) userShell,
        '/bin/$execName',
        '/usr/bin/$execName',
        '/opt/homebrew/bin/$execName',
        '/usr/local/bin/$execName',
        for (final dir in _pathEntries(separator: ':'))
          p.posix.join(dir, execName),
      ];
      final found = _firstExisting(candidates);
      if (found != null) {
        detected.add(DetectedShell(kind: kind, executablePath: found));
      }
    }

    return List<DetectedShell>.unmodifiable(detected);
  }

  String? _firstExisting(List<String> candidates) {
    final seen = <String>{};
    for (final raw in candidates) {
      final candidate = raw.trim();
      if (candidate.isEmpty) continue;
      final key = _platform == ShellHostPlatform.windows
          ? candidate.replaceAll('/', '\\').toLowerCase()
          : candidate;
      if (!seen.add(key)) continue;
      if (_fileExists(candidate)) {
        return candidate;
      }
    }
    return null;
  }

  List<String> _pathEntries({required String separator}) {
    final raw = _envCaseInsensitive('PATH');
    if (raw == null || raw.trim().isEmpty) return const [];
    return raw
        .split(separator)
        .map((entry) => entry.trim().replaceAll('"', ''))
        .where((entry) => entry.isNotEmpty)
        .toList(growable: false);
  }

  String? _envCaseInsensitive(String name) {
    final direct = _environment[name];
    if (direct != null && direct.trim().isNotEmpty) return direct.trim();
    final target = name.toLowerCase();
    for (final entry in _environment.entries) {
      if (entry.key.toLowerCase() == target && entry.value.trim().isNotEmpty) {
        return entry.value.trim();
      }
    }
    return null;
  }
}
