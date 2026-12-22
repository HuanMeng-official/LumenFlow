import 'dart:io';

import 'package:path/path.dart' as p;

import 'shell_environment.dart';

/// 桌面端 Computer Use（屏幕观察与键鼠控制）运行环境探测结果。
///
/// 安全与平台约束：
/// - 仅在桌面平台（Windows / macOS / Linux）启用；
/// - Android / iOS 永远返回 [isSupported] = `false`，绝不暴露工具定义。
class ComputerUseEnvironment {
  const ComputerUseEnvironment({
    required this.platform,
    required this.backendDisplayName,
    this.screenshotExecutable,
    this.inputExecutable,
    this.textInputExecutable,
    this.clipboardExecutable,
    this.screenshotBackend = '',
    this.inputBackend = '',
    this.textInputBackend = '',
    this.isWayland = false,
  });

  final ShellHostPlatform platform;
  final String backendDisplayName;
  final String? screenshotExecutable;
  final String? inputExecutable;

  /// Linux Wayland 下可选的原生 Unicode 文本输入工具（如 `wtype`）。
  final String? textInputExecutable;

  /// Linux Wayland 下可选的剪贴板工具（如 `wl-copy`，用于无 `wtype` 时的中文粘贴回退）。
  final String? clipboardExecutable;

  final String screenshotBackend;
  final String inputBackend;
  final String textInputBackend;
  final bool isWayland;

  bool get isDesktop => platform.isDesktop;

  bool get isSupported =>
      platform.isDesktop &&
      screenshotExecutable != null &&
      screenshotExecutable!.isNotEmpty &&
      inputExecutable != null &&
      inputExecutable!.isNotEmpty;
}

/// 按当前操作系统探测可用的桌面端 Computer Use 后端。
class ComputerUseEnvironmentDetector {
  static ComputerUseEnvironment? _cached;

  static ComputerUseEnvironment detectCached() => _cached ??= detect();

  static void clearCache() {
    _cached = null;
  }

  static ComputerUseEnvironment detect({
    ShellHostPlatform? platformOverride,
    Map<String, String>? environmentVariables,
    bool Function(String path)? fileExists,
  }) {
    final platform = platformOverride ?? ShellHostPlatform.current();
    if (!platform.isDesktop) {
      return ComputerUseEnvironment(
        platform: platform,
        backendDisplayName: '',
      );
    }

    final env = environmentVariables ?? Platform.environment;
    final exists = fileExists ?? _defaultFileExists;

    switch (platform) {
      case ShellHostPlatform.windows:
        return _detectWindows();
      case ShellHostPlatform.macos:
        return _detectMacOS(exists);
      case ShellHostPlatform.linux:
        return _detectLinux(env, exists);
      case ShellHostPlatform.android:
      case ShellHostPlatform.ios:
      case ShellHostPlatform.other:
        return ComputerUseEnvironment(
          platform: platform,
          backendDisplayName: '',
        );
    }
  }

  static ComputerUseEnvironment _detectWindows() {
    // Windows 端直接通过 dart:ffi 调用系统原生 user32.dll / gdi32.dll，无需外部脚本依赖。
    return const ComputerUseEnvironment(
      platform: ShellHostPlatform.windows,
      backendDisplayName: 'Windows Win32',
      screenshotExecutable: 'user32.dll',
      inputExecutable: 'user32.dll',
      screenshotBackend: 'win32_ffi',
      inputBackend: 'win32_ffi',
    );
  }

  static ComputerUseEnvironment _detectMacOS(
    bool Function(String path) exists,
  ) {
    const screencapture = '/usr/sbin/screencapture';
    const osascript = '/usr/bin/osascript';
    final hasScreenshot = exists(screencapture);
    final hasInput = exists(osascript);

    return ComputerUseEnvironment(
      platform: ShellHostPlatform.macos,
      backendDisplayName: (hasScreenshot && hasInput)
          ? 'macOS CoreGraphics'
          : '',
      screenshotExecutable: hasScreenshot ? screencapture : null,
      inputExecutable: hasInput ? osascript : null,
      screenshotBackend: hasScreenshot ? 'screencapture' : '',
      inputBackend: hasInput ? 'osascript_cg' : '',
    );
  }

  static ComputerUseEnvironment _detectLinux(
    Map<String, String> env,
    bool Function(String path) exists,
  ) {
    final sessionType = (env['XDG_SESSION_TYPE'] ?? '').trim().toLowerCase();
    final waylandDisplay = (env['WAYLAND_DISPLAY'] ?? '').trim();
    final isWayland = sessionType == 'wayland' || waylandDisplay.isNotEmpty;

    final screenshotTools = isWayland
        ? const <({String id, String bin})>[
            (id: 'grim', bin: 'grim'),
            (id: 'spectacle', bin: 'spectacle'),
            (id: 'gnome-screenshot', bin: 'gnome-screenshot'),
            (id: 'scrot', bin: 'scrot'),
            (id: 'import', bin: 'import'),
          ]
        : const <({String id, String bin})>[
            (id: 'scrot', bin: 'scrot'),
            (id: 'import', bin: 'import'),
            (id: 'gnome-screenshot', bin: 'gnome-screenshot'),
            (id: 'spectacle', bin: 'spectacle'),
            (id: 'grim', bin: 'grim'),
          ];

    final inputTools = isWayland
        ? const <({String id, String bin})>[
            (id: 'ydotool', bin: 'ydotool'),
            (id: 'xdotool', bin: 'xdotool'),
          ]
        : const <({String id, String bin})>[
            (id: 'xdotool', bin: 'xdotool'),
            (id: 'ydotool', bin: 'ydotool'),
          ];

    String? screenshotExe;
    String screenshotId = '';
    for (final tool in screenshotTools) {
      final found = _findFirstInPath(tool.bin, env, ':', exists);
      if (found != null) {
        screenshotExe = found;
        screenshotId = tool.id;
        break;
      }
    }

    String? inputExe;
    String inputId = '';
    for (final tool in inputTools) {
      final found = _findFirstInPath(tool.bin, env, ':', exists);
      if (found != null) {
        inputExe = found;
        inputId = tool.id;
        break;
      }
    }

    final wtypeExe = _findFirstInPath('wtype', env, ':', exists);
    final wlCopyExe = _findFirstInPath('wl-copy', env, ':', exists);

    final supported = screenshotExe != null && inputExe != null;
    final displayServer = isWayland ? 'Wayland' : 'X11';
    final inputLabel = (isWayland && inputId == 'ydotool' && wtypeExe != null)
        ? 'ydotool + wtype'
        : inputId;

    return ComputerUseEnvironment(
      platform: ShellHostPlatform.linux,
      backendDisplayName: supported
          ? 'Linux $displayServer ($inputLabel / $screenshotId)'
          : '',
      screenshotExecutable: screenshotExe,
      inputExecutable: inputExe,
      textInputExecutable: wtypeExe,
      clipboardExecutable: wlCopyExe,
      screenshotBackend: screenshotId,
      inputBackend: inputId,
      textInputBackend: wtypeExe != null ? 'wtype' : '',
      isWayland: isWayland,
    );
  }

  static String? _findFirstInPath(
    String binary,
    Map<String, String> env,
    String separator,
    bool Function(String path) exists,
  ) {
    final matches = _findInPath(binary, env, separator, exists);
    return matches.isNotEmpty ? matches.first : null;
  }

  static List<String> _findInPath(
    String binary,
    Map<String, String> env,
    String separator,
    bool Function(String path) exists,
  ) {
    final rawPath = env['PATH'] ?? env['Path'] ?? '';
    if (rawPath.trim().isEmpty) return const [];
    final results = <String>[];
    for (final segment in rawPath.split(separator)) {
      final dir = segment.trim();
      if (dir.isEmpty) continue;
      final candidate = p.join(dir, binary);
      if (exists(candidate)) {
        results.add(candidate);
      }
    }
    return results;
  }

  static bool _defaultFileExists(String path) {
    try {
      return File(path).existsSync();
    } catch (_) {
      return false;
    }
  }
}
