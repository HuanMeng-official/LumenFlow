import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../contracts/ai_error.dart';
import '../contracts/cancellation_token.dart';
import 'computer_use_environment.dart';
import 'shell_environment.dart';
import 'windows_computer_use_ffi.dart';

/// Computer Use 支持的动作类型。
enum ComputerUseActionType {
  screenshot('screenshot'),
  cursorPosition('cursor_position'),
  mouseMove('mouse_move'),
  leftClick('left_click'),
  doubleClick('double_click'),
  tripleClick('triple_click'),
  rightClick('right_click'),
  middleClick('middle_click'),
  leftClickDrag('left_click_drag'),
  scroll('scroll'),
  typeText('type_text'),
  keyPress('key_press'),
  hotkey('hotkey'),
  wait('wait');

  const ComputerUseActionType(this.id);

  final String id;

  bool get isReadOnly =>
      this == ComputerUseActionType.screenshot ||
      this == ComputerUseActionType.cursorPosition ||
      this == ComputerUseActionType.wait;

  static ComputerUseActionType? tryParse(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final value in ComputerUseActionType.values) {
      if (value.id == normalized) return value;
    }
    return null;
  }
}

/// 一次结构化的桌面控制动作。
class ComputerUseAction {
  const ComputerUseAction({
    required this.type,
    this.x,
    this.y,
    this.startX,
    this.startY,
    this.endX,
    this.endY,
    this.direction,
    this.amount,
    this.text,
    this.pressEnter = false,
    this.key,
    this.keys = const [],
    this.durationMs,
    this.includeScreenshot = true,
  });

  final ComputerUseActionType type;
  final int? x;
  final int? y;
  final int? startX;
  final int? startY;
  final int? endX;
  final int? endY;
  final String? direction;
  final int? amount;
  final String? text;
  final bool pressEnter;
  final String? key;
  final List<String> keys;
  final int? durationMs;
  final bool includeScreenshot;

  Map<String, dynamic> toPayload({int maxWidth = 1280, int jpegQuality = 80}) {
    return <String, dynamic>{
      'action': type.id,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (startX != null) 'startX': startX,
      if (startY != null) 'startY': startY,
      if (endX != null) 'endX': endX,
      if (endY != null) 'endY': endY,
      if (direction != null) 'direction': direction,
      if (amount != null) 'amount': amount,
      if (text != null) 'text': text,
      if (pressEnter) 'pressEnter': true,
      if (key != null) 'key': key,
      if (keys.isNotEmpty) 'keys': keys,
      if (durationMs != null) 'durationMs': durationMs,
      'maxWidth': maxWidth,
      'jpegQuality': jpegQuality,
    };
  }
}

/// 桌面屏幕截图与元信息（坐标空间以 [imageWidth] × [imageHeight] 为准）。
class ComputerUseScreenshot {
  const ComputerUseScreenshot({
    required this.base64Data,
    required this.mimeType,
    required this.screenWidth,
    required this.screenHeight,
    required this.imageWidth,
    required this.imageHeight,
    this.cursorX,
    this.cursorY,
    this.activeWindow = '',
  });

  final String base64Data;
  final String mimeType;
  final int screenWidth;
  final int screenHeight;
  final int imageWidth;
  final int imageHeight;
  final int? cursorX;
  final int? cursorY;
  final String activeWindow;
}

/// 单次 Computer Use 动作执行结果。
class ComputerUseActionOutcome {
  const ComputerUseActionOutcome({
    required this.ok,
    required this.message,
    this.screenWidth,
    this.screenHeight,
    this.imageWidth,
    this.imageHeight,
    this.cursorX,
    this.cursorY,
    this.activeWindow = '',
    this.screenshot,
  });

  final bool ok;
  final String message;
  final int? screenWidth;
  final int? screenHeight;
  final int? imageWidth;
  final int? imageHeight;
  final int? cursorX;
  final int? cursorY;
  final String activeWindow;
  final ComputerUseScreenshot? screenshot;
}

/// 桌面端 Computer Use 底层驱动抽象（便于单测注入与跨平台实现）。
abstract class ComputerUseDriver {
  Future<ComputerUseActionOutcome> execute(
    ComputerUseAction action, {
    int maxWidth = 1280,
    int jpegQuality = 80,
    CancellationToken? cancellationToken,
  });
}

/// 基于各桌面操作系统原生接口实现的 Computer Use 驱动。
///
/// 1. Windows：通过 dart:ffi 直连系统原生 user32.dll / gdi32.dll (SetProcessDPIAware /
///   SendInput / SetCursorPos / mouse_event / GetForegroundWindow / BitBlt + GetDIBits)，
///   进程内零外部脚本、毫秒级响应且无 PowerShell/AMSI 误报。
/// 2. macOS：通过 /usr/sbin/screencapture + /usr/bin/sips 截屏，通过 JXA CoreGraphics
///   (CGEvent) 注入键鼠事件，并采用 NSPasteboard 保存/粘贴/还原机制完整支持中文与全部 Unicode 输入。
/// 3. Linux：完整支持 X11（xdotool + scrot/import）与 Wayland（ydotool + wtype/wl-copy + grim）。
class ProcessComputerUseDriver implements ComputerUseDriver {
  ProcessComputerUseDriver({
    required this.environment,
    this.actionTimeout = const Duration(seconds: 20),
  });

  final ComputerUseEnvironment environment;
  final Duration actionTimeout;

  // 最近一次在 Linux 下观测到的真实屏幕分辨率（供无 xdotool 的 Wayland 坐标映射复用）。
  int? _lastLinuxScreenWidth;
  int? _lastLinuxScreenHeight;

  @override
  Future<ComputerUseActionOutcome> execute(
    ComputerUseAction action, {
    int maxWidth = 1280,
    int jpegQuality = 80,
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();

    if (action.type == ComputerUseActionType.wait) {
      final ms = (action.durationMs ?? 1000).clamp(50, 10000);
      await _delayWithCancellation(Duration(milliseconds: ms), cancellationToken);
      if (!action.includeScreenshot) {
        return ComputerUseActionOutcome(
          ok: true,
          message: 'Waited ${ms}ms.',
        );
      }
      return execute(
        const ComputerUseAction(type: ComputerUseActionType.screenshot),
        maxWidth: maxWidth,
        jpegQuality: jpegQuality,
        cancellationToken: cancellationToken,
      );
    }

    if (!environment.isSupported) {
      return const ComputerUseActionOutcome(
        ok: false,
        message: 'Computer Use is not available on this platform.',
      );
    }

    switch (environment.platform) {
      case ShellHostPlatform.windows:
        return _executeWindows(
          action,
          maxWidth: maxWidth,
          jpegQuality: jpegQuality,
          cancellationToken: cancellationToken,
        );
      case ShellHostPlatform.macos:
        return _executeMacOS(
          action,
          maxWidth: maxWidth,
          jpegQuality: jpegQuality,
          cancellationToken: cancellationToken,
        );
      case ShellHostPlatform.linux:
        return _executeLinux(
          action,
          maxWidth: maxWidth,
          jpegQuality: jpegQuality,
          cancellationToken: cancellationToken,
        );
      case ShellHostPlatform.android:
      case ShellHostPlatform.ios:
      case ShellHostPlatform.other:
        return const ComputerUseActionOutcome(
          ok: false,
          message: 'Computer Use is only supported on desktop platforms.',
        );
    }
  }

  Future<ComputerUseActionOutcome> _executeWindows(
    ComputerUseAction action, {
    required int maxWidth,
    required int jpegQuality,
    CancellationToken? cancellationToken,
  }) {
    return WindowsComputerUseFfi.instance.execute(
      action,
      maxWidth: maxWidth,
      cancellationToken: cancellationToken,
    );
  }

  Future<ComputerUseActionOutcome> _executeMacOS(
    ComputerUseAction action, {
    required int maxWidth,
    required int jpegQuality,
    CancellationToken? cancellationToken,
  }) async {
    String activeWindow = '';
    int? cursorX;
    int? cursorY;
    int? logicalScreenW;
    int? logicalScreenH;

    // 始终通过 JXA 获取前台应用名与光标坐标（或在非纯截屏动作时执行键鼠注入）。
    final payload = action.toPayload(
      maxWidth: maxWidth,
      jpegQuality: jpegQuality,
    );
    final inputResult = await _runHelperProcess(
      environment.inputExecutable!,
      const ['-l', 'JavaScript', '-e', _macOsJxaInputScript],
      stdinJson: jsonEncode(payload),
      cancellationToken: cancellationToken,
    );
    if (inputResult.exitCode != 0 &&
        action.type != ComputerUseActionType.screenshot) {
      final err = inputResult.stderr.trim().isNotEmpty
          ? inputResult.stderr.trim()
          : inputResult.stdout.trim();
      return ComputerUseActionOutcome(
        ok: false,
        message:
            'macOS Computer Use action failed (ensure Accessibility permission is granted): $err',
      );
    }

    if (inputResult.exitCode == 0) {
      final parsed = _parseHelperJsonResponse(inputResult.stdout);
      if (!parsed.ok && action.type != ComputerUseActionType.screenshot) {
        return parsed;
      }
      activeWindow = parsed.activeWindow;
      cursorX = parsed.cursorX;
      cursorY = parsed.cursorY;
      logicalScreenW = parsed.screenWidth;
      logicalScreenH = parsed.screenHeight;
      if (action.type == ComputerUseActionType.cursorPosition ||
          (!action.type.isReadOnly && !action.includeScreenshot)) {
        return parsed;
      }
    }

    if (!action.type.isReadOnly) {
      await _delayWithCancellation(
        const Duration(milliseconds: 250),
        cancellationToken,
      );
    }

    // 截屏：使用系统自带 screencapture + sips 缩放为 JPEG。
    final tmpDir = await Directory.systemTemp.createTemp('lf_cu_');
    try {
      final rawFile = File('${tmpDir.path}/capture.jpg');
      final cap = await _runHelperProcess(
        environment.screenshotExecutable!,
        ['-x', '-t', 'jpg', rawFile.path],
        cancellationToken: cancellationToken,
      );
      if (cap.exitCode != 0 || !await rawFile.exists()) {
        return ComputerUseActionOutcome(
          ok: false,
          message:
              'macOS screenshot failed (ensure Screen Recording permission is granted): ${cap.stderr.trim()}',
        );
      }

      final infoRes = await _runHelperProcess(
        '/usr/bin/sips',
        ['-g', 'pixelWidth', '-g', 'pixelHeight', rawFile.path],
        cancellationToken: cancellationToken,
      );
      final rawPixelW =
          _parseSipsMetric(infoRes.stdout, 'pixelWidth') ??
          logicalScreenW ??
          1280;
      final rawPixelH =
          _parseSipsMetric(infoRes.stdout, 'pixelHeight') ??
          logicalScreenH ??
          720;
      final reportW = logicalScreenW ?? rawPixelW;
      final reportH = logicalScreenH ?? rawPixelH;
      final targetImgW = reportW > maxWidth ? maxWidth : reportW;
      var imgW = rawPixelW;
      var imgH = rawPixelH;
      if (rawPixelW > targetImgW && targetImgW > 0) {
        await _runHelperProcess(
          '/usr/bin/sips',
          ['--resampleWidth', '$targetImgW', rawFile.path],
          cancellationToken: cancellationToken,
        );
        final resizedInfo = await _runHelperProcess(
          '/usr/bin/sips',
          ['-g', 'pixelWidth', '-g', 'pixelHeight', rawFile.path],
          cancellationToken: cancellationToken,
        );
        imgW =
            _parseSipsMetric(resizedInfo.stdout, 'pixelWidth') ?? targetImgW;
        imgH = _parseSipsMetric(resizedInfo.stdout, 'pixelHeight') ??
            (rawPixelH * targetImgW / rawPixelW).round();
      }
      final bytes = await rawFile.readAsBytes();
      final screenshot = ComputerUseScreenshot(
        base64Data: base64Encode(bytes),
        mimeType: 'image/jpeg',
        screenWidth: reportW,
        screenHeight: reportH,
        imageWidth: imgW,
        imageHeight: imgH,
        cursorX: cursorX,
        cursorY: cursorY,
        activeWindow: activeWindow,
      );
      return ComputerUseActionOutcome(
        ok: true,
        message: 'Executed ${action.type.id} successfully.',
        screenWidth: reportW,
        screenHeight: reportH,
        imageWidth: imgW,
        imageHeight: imgH,
        cursorX: cursorX,
        cursorY: cursorY,
        activeWindow: activeWindow,
        screenshot: screenshot,
      );
    } finally {
      if (await tmpDir.exists()) {
        await tmpDir.delete(recursive: true);
      }
    }
  }

  Future<ComputerUseActionOutcome> _executeLinux(
    ComputerUseAction action, {
    required int maxWidth,
    required int jpegQuality,
    CancellationToken? cancellationToken,
  }) async {
    final inputExe = environment.inputExecutable!;
    final isXdotool = environment.inputBackend == 'xdotool';
    final isYdotool = environment.inputBackend == 'ydotool';

    var screenW = _lastLinuxScreenWidth ?? 1920;
    var screenH = _lastLinuxScreenHeight ?? 1080;
    if (isXdotool) {
      final geom = await _runHelperProcess(
        inputExe,
        const ['getdisplaygeometry'],
        cancellationToken: cancellationToken,
      );
      if (geom.exitCode == 0) {
        final parts = geom.stdout.trim().split(RegExp(r'\s+'));
        if (parts.length >= 2) {
          screenW = int.tryParse(parts[0]) ?? screenW;
          screenH = int.tryParse(parts[1]) ?? screenH;
          _lastLinuxScreenWidth = screenW;
          _lastLinuxScreenHeight = screenH;
        }
      }
    } else if (_lastLinuxScreenWidth == null &&
        action.type != ComputerUseActionType.screenshot) {
      // Wayland 首次动作前若未知屏幕分辨率，先静默采一次截屏读出真实尺寸以保证坐标精准映射。
      final probe = await _captureLinuxScreenshot(
        jpegQuality: jpegQuality,
        fallbackW: screenW,
        fallbackH: screenH,
        cancellationToken: cancellationToken,
      );
      if (probe != null) {
        screenW = probe.screenWidth;
        screenH = probe.screenHeight;
        _lastLinuxScreenWidth = screenW;
        _lastLinuxScreenHeight = screenH;
      }
    }

    if (screenW <= 0 || screenH <= 0) {
      return const ComputerUseActionOutcome(
        ok: false,
        message: 'Unable to determine valid Linux screen dimensions.',
      );
    }

    // Linux 截屏直接按原始分辨率返回，坐标映射为 1:1 物理像素（安全夹紧到屏幕范围）。
    int mapX(int x) => x.clamp(0, screenW - 1);
    int mapY(int y) => y.clamp(0, screenH - 1);

    if (action.type == ComputerUseActionType.cursorPosition) {
      if (!isXdotool) {
        return ComputerUseActionOutcome(
          ok: true,
          message: 'Wayland screen dimensions retrieved.',
          screenWidth: screenW,
          screenHeight: screenH,
          imageWidth: screenW,
          imageHeight: screenH,
        );
      }
      final loc = await _runHelperProcess(
        inputExe,
        const ['getmouselocation', '--shell'],
        cancellationToken: cancellationToken,
      );
      final cx = _parseShellVar(loc.stdout, 'X');
      final cy = _parseShellVar(loc.stdout, 'Y');
      return ComputerUseActionOutcome(
        ok: true,
        message: 'Cursor position retrieved.',
        screenWidth: screenW,
        screenHeight: screenH,
        imageWidth: screenW,
        imageHeight: screenH,
        cursorX: cx,
        cursorY: cy,
      );
    }

    if (action.type != ComputerUseActionType.screenshot) {
      if (isXdotool) {
        final commandBatches = _buildXdotoolCommands(action, mapX, mapY);
        if (commandBatches.isEmpty &&
            (action.type == ComputerUseActionType.keyPress ||
                action.type == ComputerUseActionType.hotkey)) {
          return ComputerUseActionOutcome(
            ok: false,
            message:
                'Unsupported X11 key in ${action.type.id}: ${action.type == ComputerUseActionType.hotkey ? action.keys.join("+") : action.key}',
          );
        }
        for (final args in commandBatches) {
          if (args.isEmpty) continue;
          final res = await _runHelperProcess(
            inputExe,
            args,
            cancellationToken: cancellationToken,
          );
          if (res.exitCode != 0) {
            return ComputerUseActionOutcome(
              ok: false,
              message: 'xdotool failed: ${res.stderr.trim()}',
            );
          }
        }
      } else if (isYdotool) {
        final err = await _executeLinuxWaylandAction(
          action: action,
          ydotoolExe: inputExe,
          mapX: mapX,
          mapY: mapY,
          cancellationToken: cancellationToken,
        );
        if (err != null) {
          return ComputerUseActionOutcome(ok: false, message: err);
        }
      } else {
        return ComputerUseActionOutcome(
          ok: false,
          message: 'Unsupported Linux input backend: ${environment.inputBackend}',
        );
      }

      if (!action.includeScreenshot) {
        return ComputerUseActionOutcome(
          ok: true,
          message: 'Executed ${action.type.id} successfully.',
          screenWidth: screenW,
          screenHeight: screenH,
          imageWidth: screenW,
          imageHeight: screenH,
        );
      }
      await _delayWithCancellation(
        const Duration(milliseconds: 250),
        cancellationToken,
      );
    }

    final screenshot = await _captureLinuxScreenshot(
      jpegQuality: jpegQuality,
      fallbackW: screenW,
      fallbackH: screenH,
      cancellationToken: cancellationToken,
    );
    if (screenshot == null) {
      return const ComputerUseActionOutcome(
        ok: false,
        message: 'Linux screenshot failed.',
      );
    }
    _lastLinuxScreenWidth = screenshot.screenWidth;
    _lastLinuxScreenHeight = screenshot.screenHeight;

    return ComputerUseActionOutcome(
      ok: true,
      message: 'Executed ${action.type.id} successfully.',
      screenWidth: screenshot.screenWidth,
      screenHeight: screenshot.screenHeight,
      imageWidth: screenshot.imageWidth,
      imageHeight: screenshot.imageHeight,
      screenshot: screenshot,
    );
  }

  Future<String?> _executeLinuxWaylandAction({
    required ComputerUseAction action,
    required String ydotoolExe,
    required int Function(int) mapX,
    required int Function(int) mapY,
    CancellationToken? cancellationToken,
  }) async {
    /*
     * 1. 文本输入：Wayland 优先用 wtype（原生完整支持中文/CJK/Emoji），
     *    若未安装 wtype 且包含非 ASCII 字符并有 wl-copy，则走剪贴板粘贴（Ctrl+V），
     *    最后回退到 ydotool type。
     */
    if (action.type == ComputerUseActionType.typeText) {
      final text = action.text ?? '';
      if (environment.textInputExecutable != null &&
          environment.textInputBackend == 'wtype') {
        final wtypeArgs = <String>[
          if (text.isNotEmpty) ...['--', text],
        ];
        final res = await _runHelperProcess(
          environment.textInputExecutable!,
          wtypeArgs,
          cancellationToken: cancellationToken,
        );
        if (res.exitCode != 0) {
          return 'wtype failed: ${res.stderr.trim()}';
        }
        if (action.pressEnter) {
          final enterRes = await _runHelperProcess(
            environment.textInputExecutable!,
            const ['-k', 'Return'],
            cancellationToken: cancellationToken,
          );
          if (enterRes.exitCode != 0) {
            await _runHelperProcess(
              ydotoolExe,
              const ['key', '28:1', '28:0'],
              cancellationToken: cancellationToken,
            );
          }
        }
        return null;
      }

      final hasNonAscii = text.codeUnits.any((c) => c > 127 || c == 10);
      if (hasNonAscii && environment.clipboardExecutable != null) {
        // wl-copy 会 fork 后台守护进程继承 stdout/stderr 管道，退出后不可阻塞等待 EOF。
        final copyRes = await _runHelperProcess(
          environment.clipboardExecutable!,
          const [],
          stdinJson: text,
          detachOutputAfterExit: true,
          cancellationToken: cancellationToken,
        );
        if (copyRes.exitCode == 0) {
          // Linux evdev: KEY_LEFTCTRL(29) + KEY_V(47)
          final pasteRes = await _runHelperProcess(
            ydotoolExe,
            const ['key', '29:1', '47:1', '47:0', '29:0'],
            cancellationToken: cancellationToken,
          );
          if (pasteRes.exitCode != 0) {
            return 'ydotool paste failed (ensure ydotoold daemon is running): ${pasteRes.stderr.trim()}';
          }
          if (action.pressEnter) {
            await _runHelperProcess(
              ydotoolExe,
              const ['key', '28:1', '28:0'],
              cancellationToken: cancellationToken,
            );
          }
          return null;
        }
      }
    }

    // 2. 其余全部鼠标/滚轮/按键/组合键及 ASCII 文本输入走 ydotool（evdev uinput）。
    final commands = buildYdotoolCommands(action, mapX, mapY);
    if (commands.isEmpty &&
        (action.type == ComputerUseActionType.keyPress ||
            action.type == ComputerUseActionType.hotkey)) {
      return 'Unsupported Wayland key in ${action.type.id}: ${action.type == ComputerUseActionType.hotkey ? action.keys.join("+") : action.key}';
    }
    var leftButtonHeld = false;
    try {
      for (final args in commands) {
        final res = await _runHelperProcess(
          ydotoolExe,
          args,
          cancellationToken: cancellationToken,
        );
        if (args.length == 2 && args[0] == 'click' && args[1] == '0x40' && res.exitCode == 0) {
          leftButtonHeld = true;
        } else if (args.length == 2 && args[0] == 'click' && args[1] == '0x80') {
          leftButtonHeld = false;
        }
        if (res.exitCode != 0) {
          return 'ydotool failed (ensure ydotoold daemon is running): ${res.stderr.trim()}';
        }
      }
    } finally {
      if (leftButtonHeld) {
        try {
          await _runHelperProcess(
            ydotoolExe,
            const ['click', '0x80'],
            cancellationToken: null,
          );
        } catch (_) {}
      }
    }
    return null;
  }

  /// 构建 Linux Wayland ydotool 子命令序列（纯函数，便于单元测试）。
  @visibleForTesting
  static List<List<String>> buildYdotoolCommands(
    ComputerUseAction action,
    int Function(int) mapX,
    int Function(int) mapY,
  ) {
    switch (action.type) {
      case ComputerUseActionType.mouseMove:
        return [
          [
            'mousemove',
            '--absolute',
            '-x',
            '${mapX(action.x ?? 0)}',
            '-y',
            '${mapY(action.y ?? 0)}',
          ],
        ];
      case ComputerUseActionType.leftClick:
        return [
          [
            'mousemove',
            '--absolute',
            '-x',
            '${mapX(action.x ?? 0)}',
            '-y',
            '${mapY(action.y ?? 0)}',
          ],
          const ['click', '0xC0'],
        ];
      case ComputerUseActionType.doubleClick:
        return [
          [
            'mousemove',
            '--absolute',
            '-x',
            '${mapX(action.x ?? 0)}',
            '-y',
            '${mapY(action.y ?? 0)}',
          ],
          const ['click', '--repeat', '2', '--next-delay', '60', '0xC0'],
        ];
      case ComputerUseActionType.tripleClick:
        return [
          [
            'mousemove',
            '--absolute',
            '-x',
            '${mapX(action.x ?? 0)}',
            '-y',
            '${mapY(action.y ?? 0)}',
          ],
          const ['click', '--repeat', '3', '--next-delay', '50', '0xC0'],
        ];
      case ComputerUseActionType.rightClick:
        return [
          [
            'mousemove',
            '--absolute',
            '-x',
            '${mapX(action.x ?? 0)}',
            '-y',
            '${mapY(action.y ?? 0)}',
          ],
          const ['click', '0xC1'],
        ];
      case ComputerUseActionType.middleClick:
        return [
          [
            'mousemove',
            '--absolute',
            '-x',
            '${mapX(action.x ?? 0)}',
            '-y',
            '${mapY(action.y ?? 0)}',
          ],
          const ['click', '0xC2'],
        ];
      case ComputerUseActionType.leftClickDrag:
        return [
          [
            'mousemove',
            '--absolute',
            '-x',
            '${mapX(action.startX ?? 0)}',
            '-y',
            '${mapY(action.startY ?? 0)}',
          ],
          const ['click', '0x40'], // left button down
          [
            'mousemove',
            '--absolute',
            '-x',
            '${mapX(action.endX ?? 0)}',
            '-y',
            '${mapY(action.endY ?? 0)}',
          ],
          const ['click', '0x80'], // left button up
        ];
      case ComputerUseActionType.scroll:
        final amt = (action.amount ?? 3).clamp(1, 20);
        final dir = (action.direction ?? 'down').toLowerCase();
        final dx = dir == 'right' ? amt : (dir == 'left' ? -amt : 0);
        final dy = dir == 'up' ? amt : (dir == 'down' ? -amt : 0);
        return [
          if (action.x != null && action.y != null)
            [
              'mousemove',
              '--absolute',
              '-x',
              '${mapX(action.x!)}',
              '-y',
              '${mapY(action.y!)}',
            ],
          ['mousemove', '-w', '-x', '$dx', '-y', '$dy'],
        ];
      case ComputerUseActionType.typeText:
        return [
          ['type', '--', action.text ?? ''],
          if (action.pressEnter) const ['key', '28:1', '28:0'],
        ];
      case ComputerUseActionType.keyPress:
        final code = resolveLinuxEvdevKeyCode(action.key ?? '');
        if (code == null) return const [];
        return [
          ['key', '$code:1', '$code:0'],
        ];
      case ComputerUseActionType.hotkey:
        if (action.keys.isEmpty) return const [];
        final codes = <int>[];
        for (final k in action.keys) {
          final code = resolveLinuxEvdevKeyCode(k);
          if (code == null) return const [];
          codes.add(code);
        }
        return [
          [
            'key',
            for (final c in codes) '$c:1',
            for (final c in codes.reversed) '$c:0',
          ],
        ];
      case ComputerUseActionType.screenshot:
      case ComputerUseActionType.cursorPosition:
      case ComputerUseActionType.wait:
        return const [];
    }
  }

  /// Linux input-event-codes.h 标准 evdev 键码映射（供 Wayland ydotool key 使用）。
  @visibleForTesting
  static int? resolveLinuxEvdevKeyCode(String raw) {
    final k = raw.trim().toLowerCase();
    const map = <String, int>{
      'esc': 1,
      'escape': 1,
      '1': 2,
      '2': 3,
      '3': 4,
      '4': 5,
      '5': 6,
      '6': 7,
      '7': 8,
      '8': 9,
      '9': 10,
      '0': 11,
      '-': 12,
      'minus': 12,
      '=': 13,
      'equal': 13,
      '+': 78,
      'plus': 78,
      'backspace': 14,
      'tab': 15,
      'q': 16,
      'w': 17,
      'e': 18,
      'r': 19,
      't': 20,
      'y': 21,
      'u': 22,
      'i': 23,
      'o': 24,
      'p': 25,
      '[': 26,
      ']': 27,
      'enter': 28,
      'return': 28,
      'ctrl': 29,
      'control': 29,
      'a': 30,
      's': 31,
      'd': 32,
      'f': 33,
      'g': 34,
      'h': 35,
      'j': 36,
      'k': 37,
      'l': 38,
      ';': 39,
      "'": 40,
      '`': 41,
      'shift': 42,
      r'\': 43,
      'z': 44,
      'x': 45,
      'c': 46,
      'v': 47,
      'b': 48,
      'n': 49,
      'm': 50,
      ',': 51,
      '.': 52,
      '/': 53,
      'alt': 56,
      'option': 56,
      'space': 57,
      'f1': 59,
      'f2': 60,
      'f3': 61,
      'f4': 62,
      'f5': 63,
      'f6': 64,
      'f7': 65,
      'f8': 66,
      'f9': 67,
      'f10': 68,
      'f11': 87,
      'f12': 88,
      'home': 102,
      'up': 103,
      'pageup': 104,
      'page_up': 104,
      'left': 105,
      'right': 106,
      'end': 107,
      'down': 108,
      'pagedown': 109,
      'page_down': 109,
      'insert': 110,
      'delete': 111,
      'del': 111,
      'win': 125,
      'super': 125,
      'meta': 125,
      'cmd': 125,
      'command': 125,
    };
    return map[k];
  }

  Future<ComputerUseScreenshot?> _captureLinuxScreenshot({
    required int jpegQuality,
    required int fallbackW,
    required int fallbackH,
    CancellationToken? cancellationToken,
  }) async {
    final tmpDir = await Directory.systemTemp.createTemp('lf_cu_');
    try {
      final isPngOnly =
          environment.screenshotBackend == 'gnome-screenshot' ||
          environment.screenshotBackend == 'spectacle';
      final ext = isPngOnly ? 'png' : 'jpg';
      final mime = isPngOnly ? 'image/png' : 'image/jpeg';
      final outPath = '${tmpDir.path}/capture.$ext';
      final shotExe = environment.screenshotExecutable!;
      final List<String> shotArgs;
      switch (environment.screenshotBackend) {
        case 'scrot':
          shotArgs = ['-q', '$jpegQuality', outPath];
        case 'grim':
          shotArgs = ['-t', 'jpeg', '-q', '$jpegQuality', outPath];
        case 'import':
          shotArgs = ['-window', 'root', '-quality', '$jpegQuality', outPath];
        case 'gnome-screenshot':
          shotArgs = ['-f', outPath];
        case 'spectacle':
          shotArgs = ['-b', '-n', '-o', outPath];
        default:
          shotArgs = [outPath];
      }
      final shot = await _runHelperProcess(
        shotExe,
        shotArgs,
        cancellationToken: cancellationToken,
      );
      final file = File(outPath);
      if (shot.exitCode != 0 || !await file.exists()) {
        return null;
      }
      final bytes = await file.readAsBytes();
      final dims = readImageDimensions(bytes);
      final w = dims?.width ?? fallbackW;
      final h = dims?.height ?? fallbackH;
      return ComputerUseScreenshot(
        base64Data: base64Encode(bytes),
        mimeType: mime,
        screenWidth: w,
        screenHeight: h,
        imageWidth: w,
        imageHeight: h,
      );
    } finally {
      if (await tmpDir.exists()) {
        await tmpDir.delete(recursive: true);
      }
    }
  }

  /// 从 PNG 或 JPEG 字节头直接解析真实图像宽高（零外部依赖，兼容全部 Wayland 合成器）。
  @visibleForTesting
  static ({int width, int height})? readImageDimensions(Uint8List bytes) {
    // PNG: 8-byte signature + IHDR length(4) + 'IHDR'(4) + width(4) + height(4)
    if (bytes.length >= 24 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      final bd = ByteData.sublistView(bytes, 16, 24);
      final w = bd.getUint32(0, Endian.big);
      final h = bd.getUint32(4, Endian.big);
      if (w > 0 && h > 0) return (width: w, height: h);
      return null;
    }

    // JPEG: SOI (FF D8), scan markers for SOF0..SOF3 (FF C0..C3)
    if (bytes.length >= 4 && bytes[0] == 0xFF && bytes[1] == 0xD8) {
      var offset = 2;
      while (offset + 9 < bytes.length) {
        if (bytes[offset] != 0xFF) {
          offset++;
          continue;
        }
        while (offset < bytes.length && bytes[offset] == 0xFF) {
          offset++;
        }
        if (offset >= bytes.length) break;
        final marker = bytes[offset++];
        if (marker == 0xD9 || marker == 0xDA) break; // EOI / SOS
        if (offset + 2 > bytes.length) break;
        final segLen = (bytes[offset] << 8) | bytes[offset + 1];
        if (segLen < 2 || offset + segLen > bytes.length) break;
        final isSof =
            marker == 0xC0 ||
            marker == 0xC1 ||
            marker == 0xC2 ||
            marker == 0xC3;
        if (isSof && offset + 7 < bytes.length) {
          final h = (bytes[offset + 3] << 8) | bytes[offset + 4];
          final w = (bytes[offset + 5] << 8) | bytes[offset + 6];
          if (w > 0 && h > 0) return (width: w, height: h);
        }
        offset += segLen;
      }
    }
    return null;
  }

  List<List<String>> _buildXdotoolCommands(
    ComputerUseAction action,
    int Function(int) mapX,
    int Function(int) mapY,
  ) {
    if (action.type == ComputerUseActionType.typeText) {
      return [
        // 必须插入 `--` 终止选项解析，防止以 `--file=` 等开头的文本触发 xdotool 参数注入读取任意本地文件。
        ['type', '--clearmodifiers', '--delay', '12', '--', action.text ?? ''],
        if (action.pressEnter) const ['key', '--', 'Return'],
      ];
    }
    final args = _buildXdotoolArgs(action, mapX, mapY);
    return args.isEmpty ? const [] : [args];
  }

  List<String> _buildXdotoolArgs(
    ComputerUseAction action,
    int Function(int) mapX,
    int Function(int) mapY,
  ) {
    switch (action.type) {
      case ComputerUseActionType.mouseMove:
        return ['mousemove', '${mapX(action.x ?? 0)}', '${mapY(action.y ?? 0)}'];
      case ComputerUseActionType.leftClick:
        return [
          'mousemove',
          '${mapX(action.x ?? 0)}',
          '${mapY(action.y ?? 0)}',
          'click',
          '1',
        ];
      case ComputerUseActionType.doubleClick:
        return [
          'mousemove',
          '${mapX(action.x ?? 0)}',
          '${mapY(action.y ?? 0)}',
          'click',
          '--repeat',
          '2',
          '1',
        ];
      case ComputerUseActionType.tripleClick:
        return [
          'mousemove',
          '${mapX(action.x ?? 0)}',
          '${mapY(action.y ?? 0)}',
          'click',
          '--repeat',
          '3',
          '1',
        ];
      case ComputerUseActionType.rightClick:
        return [
          'mousemove',
          '${mapX(action.x ?? 0)}',
          '${mapY(action.y ?? 0)}',
          'click',
          '3',
        ];
      case ComputerUseActionType.middleClick:
        return [
          'mousemove',
          '${mapX(action.x ?? 0)}',
          '${mapY(action.y ?? 0)}',
          'click',
          '2',
        ];
      case ComputerUseActionType.leftClickDrag:
        return [
          'mousemove',
          '${mapX(action.startX ?? 0)}',
          '${mapY(action.startY ?? 0)}',
          'mousedown',
          '1',
          'mousemove',
          '${mapX(action.endX ?? 0)}',
          '${mapY(action.endY ?? 0)}',
          'mouseup',
          '1',
        ];
      case ComputerUseActionType.scroll:
        final btn = switch ((action.direction ?? 'down').toLowerCase()) {
          'up' => '4',
          'left' => '6',
          'right' => '7',
          _ => '5',
        };
        final amt = (action.amount ?? 3).clamp(1, 20);
        return [
          if (action.x != null && action.y != null) ...[
            'mousemove',
            '${mapX(action.x!)}',
            '${mapY(action.y!)}',
          ],
          'click',
          '--repeat',
          '$amt',
          btn,
        ];
      case ComputerUseActionType.typeText:
        return [
          'type',
          '--clearmodifiers',
          '--delay',
          '12',
          '--',
          action.text ?? '',
        ];
      case ComputerUseActionType.keyPress:
        final key = _normalizeX11Key(action.key ?? 'Return');
        return key.isEmpty ? const [] : ['key', '--', key];
      case ComputerUseActionType.hotkey:
        if (action.keys.isEmpty) return const [];
        final parts = <String>[];
        for (final k in action.keys) {
          final normalized = _normalizeX11Key(k);
          if (normalized.isEmpty) return const [];
          parts.add(normalized);
        }
        return ['key', '--', parts.join('+')];
      case ComputerUseActionType.screenshot:
      case ComputerUseActionType.cursorPosition:
      case ComputerUseActionType.wait:
        return const [];
    }
  }

  static String _normalizeX11Key(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'ctrl':
      case 'control':
        return 'ctrl';
      case 'alt':
      case 'option':
        return 'alt';
      case 'shift':
        return 'shift';
      case 'win':
      case 'super':
      case 'meta':
      case 'cmd':
      case 'command':
        return 'super';
      case 'enter':
      case 'return':
        return 'Return';
      case 'esc':
      case 'escape':
        return 'Escape';
      case 'tab':
        return 'Tab';
      case 'backspace':
        return 'BackSpace';
      case 'delete':
      case 'del':
        return 'Delete';
      case 'space':
        return 'space';
      case 'up':
        return 'Up';
      case 'down':
        return 'Down';
      case 'left':
        return 'Left';
      case 'right':
        return 'Right';
      case 'home':
        return 'Home';
      case 'end':
        return 'End';
      case 'pageup':
      case 'page_up':
        return 'Prior';
      case 'pagedown':
      case 'page_down':
        return 'Next';
      case '+':
      case 'plus':
        return 'plus';
      case '-':
      case 'minus':
        return 'minus';
      case '=':
      case 'equal':
        return 'equal';
      default:
        final trimmed = raw.trim();
        // 严格白名单校验 X11 keysym，阻断 `--delay=`/`--window=` 等选项注入。
        return RegExp(r'^[A-Za-z0-9_]+$').hasMatch(trimmed) ? trimmed : '';
    }
  }

  static int? _parseSipsMetric(String output, String key) {
    final match = RegExp('$key:\\s*(\\d+)').firstMatch(output);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  static int? _parseShellVar(String output, String key) {
    final match = RegExp('^$key=(\\d+)', multiLine: true).firstMatch(output);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  ComputerUseActionOutcome _parseHelperJsonResponse(String stdoutText) {
    final trimmed = stdoutText.trim();
    if (trimmed.isEmpty) {
      return const ComputerUseActionOutcome(
        ok: false,
        message: 'Computer Use helper returned empty output.',
      );
    }

    Map<String, dynamic>? map;
    for (final line in trimmed.split(RegExp(r'\r?\n')).reversed) {
      final candidate = line.trim();
      if (!candidate.startsWith('{')) continue;
      try {
        final decoded = jsonDecode(candidate);
        if (decoded is Map<String, dynamic>) {
          map = decoded;
          break;
        }
      } catch (_) {}
    }

    if (map == null) {
      return ComputerUseActionOutcome(
        ok: false,
        message: 'Unable to parse Computer Use helper response: $trimmed',
      );
    }

    final ok = map['ok'] == true;
    final message = map['message']?.toString() ?? (ok ? 'OK' : 'Failed');
    final screenW = (map['screenWidth'] as num?)?.toInt();
    final screenH = (map['screenHeight'] as num?)?.toInt();
    final imageW = (map['imageWidth'] as num?)?.toInt();
    final imageH = (map['imageHeight'] as num?)?.toInt();
    final cursorX = (map['cursorX'] as num?)?.toInt();
    final cursorY = (map['cursorY'] as num?)?.toInt();
    final activeWindow = map['activeWindow']?.toString() ?? '';
    final imageBase64 = map['imageBase64']?.toString() ?? '';

    ComputerUseScreenshot? screenshot;
    if (imageBase64.isNotEmpty &&
        screenW != null &&
        screenH != null &&
        imageW != null &&
        imageH != null) {
      screenshot = ComputerUseScreenshot(
        base64Data: imageBase64,
        mimeType: map['mimeType']?.toString() ?? 'image/jpeg',
        screenWidth: screenW,
        screenHeight: screenH,
        imageWidth: imageW,
        imageHeight: imageH,
        cursorX: cursorX,
        cursorY: cursorY,
        activeWindow: activeWindow,
      );
    }

    return ComputerUseActionOutcome(
      ok: ok,
      message: message,
      screenWidth: screenW,
      screenHeight: screenH,
      imageWidth: imageW,
      imageHeight: imageH,
      cursorX: cursorX,
      cursorY: cursorY,
      activeWindow: activeWindow,
      screenshot: screenshot,
    );
  }

  static const int _maxHelperOutputBytes = 256 * 1024;

  Future<({int exitCode, String stdout, String stderr})> _runHelperProcess(
    String executable,
    List<String> arguments, {
    String? stdinJson,
    bool detachOutputAfterExit = false,
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();

    final process = await Process.start(executable, arguments);
    var cancelled = false;
    final removeCancel = cancellationToken?.addListener(() {
      cancelled = true;
      try {
        process.kill(ProcessSignal.sigkill);
      } catch (_) {}
    });

    final stdoutBuf = BytesBuilder(copy: false);
    final stderrBuf = BytesBuilder(copy: false);
    final stdoutSub = process.stdout.listen(
      (chunk) {
        final remaining = _maxHelperOutputBytes - stdoutBuf.length;
        if (remaining <= 0) return;
        stdoutBuf.add(
          chunk.length <= remaining ? chunk : chunk.sublist(0, remaining),
        );
      },
      onError: (_) {},
      cancelOnError: false,
    );
    final stderrSub = process.stderr.listen(
      (chunk) {
        final remaining = _maxHelperOutputBytes - stderrBuf.length;
        if (remaining <= 0) return;
        stderrBuf.add(
          chunk.length <= remaining ? chunk : chunk.sublist(0, remaining),
        );
      },
      onError: (_) {},
      cancelOnError: false,
    );

    try {
      try {
        if (stdinJson != null) {
          process.stdin.write(stdinJson);
        }
        await process.stdin.close().timeout(const Duration(seconds: 3));
      } catch (_) {
        // 目标进程可能提前退出导致 broken pipe，忽略后继续收集退出码。
      }

      final exitCode = await process.exitCode.timeout(
        actionTimeout,
        onTimeout: () {
          try {
            process.kill(ProcessSignal.sigkill);
          } catch (_) {}
          return -1;
        },
      );

      final drainWait = detachOutputAfterExit
          ? const Duration(milliseconds: 50)
          : const Duration(milliseconds: 500);
      await Future.wait<void>([
        stdoutSub.asFuture<void>().timeout(
          drainWait,
          onTimeout: () => stdoutSub.cancel(),
        ),
        stderrSub.asFuture<void>().timeout(
          drainWait,
          onTimeout: () => stderrSub.cancel(),
        ),
      ]).catchError((Object _) => const <void>[]);

      if (cancelled || (cancellationToken?.isCancelled ?? false)) {
        throw const AIError(
          type: AIErrorType.cancelled,
          message: 'Computer Use action cancelled by user.',
        );
      }
      final out = utf8.decode(stdoutBuf.takeBytes(), allowMalformed: true);
      final err = utf8.decode(stderrBuf.takeBytes(), allowMalformed: true);
      return (exitCode: exitCode, stdout: out, stderr: err);
    } finally {
      removeCancel?.call();
      unawaited(stdoutSub.cancel().catchError((Object _) {}));
      unawaited(stderrSub.cancel().catchError((Object _) {}));
    }
  }

  Future<void> _delayWithCancellation(
    Duration duration,
    CancellationToken? cancellationToken,
  ) async {
    if (cancellationToken == null) {
      await Future<void>.delayed(duration);
      return;
    }
    cancellationToken.throwIfCancelled();
    final completer = Completer<void>();
    final timer = Timer(duration, () {
      if (!completer.isCompleted) completer.complete();
    });
    final remove = cancellationToken.addListener(() {
      timer.cancel();
      if (!completer.isCompleted) {
        completer.completeError(
          const AIError(
            type: AIErrorType.cancelled,
            message: 'Computer Use wait cancelled by user.',
          ),
        );
      }
    });
    try {
      await completer.future;
    } finally {
      timer.cancel();
      remove();
    }
  }

  /*
   * macOS JXA CoreGraphics + AppKit 键鼠输入与前台窗口探测脚本（仅在 macOS 执行）。
   *
   * 1. 文本输入：中文 / Unicode / 多行文本使用 NSPasteboard 备份 → Cmd+V 粘贴 → 还原剪贴板，
   *   在所有 macOS 原生应用与浏览器中稳定输入中文、日文、韩文与 Emoji。
   * 2. 前台应用名：通过 NSWorkspace.sharedWorkspace.frontmostApplication.localizedName 返回。
   */
  @visibleForTesting
  static const String macOsJxaInputScript = _macOsJxaInputScript;

  static const String _macOsJxaInputScript = r'''
ObjC.import('CoreGraphics');
ObjC.import('Foundation');
ObjC.import('AppKit');

const stdinData = $.NSFileHandle.fileHandleWithStandardInput.readDataToEndOfFile;
const raw = ObjC.unwrap($.NSString.alloc.initWithDataEncoding(stdinData, $.NSUTF8StringEncoding));
const req = JSON.parse(raw || '{}');
const bounds = $.CGDisplayBounds($.CGMainDisplayID());
const screenW = Math.round(bounds.size.width);
const screenH = Math.round(bounds.size.height);
const maxW = req.maxWidth || 1280;
const imgW = screenW > maxW ? maxW : screenW;
const imgH = screenW > maxW ? Math.round(screenH * (maxW / screenW)) : screenH;
const mapX = (x) => Math.max(0, Math.min(screenW - 1, Math.round((x || 0) * (screenW / imgW))));
const mapY = (y) => Math.max(0, Math.min(screenH - 1, Math.round((y || 0) * (screenH / imgH))));

const postMouse = (type, x, y, btn, clicks) => {
  const pt = $.CGPointMake(x, y);
  const ev = $.CGEventCreateMouseEvent(null, type, pt, btn);
  if (clicks > 1) $.CGEventSetIntegerValueField(ev, $.kCGMouseEventClickState, clicks);
  $.CGEventPost($.kCGHIDEventTap, ev);
};

const postKeyCode = (code, flags) => {
  const down = $.CGEventCreateKeyboardEvent(null, code, true);
  if (flags) $.CGEventSetFlags(down, flags);
  $.CGEventPost($.kCGHIDEventTap, down);
  const up = $.CGEventCreateKeyboardEvent(null, code, false);
  if (flags) $.CGEventSetFlags(up, flags);
  $.CGEventPost($.kCGHIDEventTap, up);
};

const pasteUnicodeText = (text) => {
  const pb = $.NSPasteboard.generalPasteboard;
  const prevStr = pb.stringForType($.NSPasteboardTypeString);
  const hadPrev = prevStr && !prevStr.isNil();
  const saved = hadPrev ? ObjC.unwrap(prevStr) : null;
  pb.clearContents;
  pb.setStringForType($(text), $.NSPasteboardTypeString);
  // KeyCode 9 = 'V' with Command modifier
  postKeyCode(9, $.kCGEventFlagMaskCommand);
  delay(0.09);
  if (saved !== null) {
    pb.clearContents;
    pb.setStringForType($(saved), $.NSPasteboardTypeString);
  }
};

const keyCodes = {
  enter: 36, return: 36, tab: 48, space: 49, backspace: 51,
  escape: 53, esc: 53, delete: 117, del: 117,
  home: 115, end: 119, pageup: 116, page_up: 116, pagedown: 121, page_down: 121,
  left: 123, right: 124, down: 125, up: 126,
  f1: 122, f2: 120, f3: 99, f4: 118, f5: 96, f6: 97,
  f7: 98, f8: 100, f9: 101, f10: 109, f11: 103, f12: 111
};

const act = req.action;
if (act === 'mouse_move') {
  postMouse($.kCGEventMouseMoved, mapX(req.x), mapY(req.y), $.kCGMouseButtonLeft, 1);
} else if (act === 'left_click' || act === 'double_click' || act === 'triple_click') {
  const count = act === 'triple_click' ? 3 : (act === 'double_click' ? 2 : 1);
  const mx = mapX(req.x), my = mapY(req.y);
  for (let i = 1; i <= count; i++) {
    postMouse($.kCGEventLeftMouseDown, mx, my, $.kCGMouseButtonLeft, i);
    postMouse($.kCGEventLeftMouseUp, mx, my, $.kCGMouseButtonLeft, i);
  }
} else if (act === 'right_click') {
  const mx = mapX(req.x), my = mapY(req.y);
  postMouse($.kCGEventRightMouseDown, mx, my, $.kCGMouseButtonRight, 1);
  postMouse($.kCGEventRightMouseUp, mx, my, $.kCGMouseButtonRight, 1);
} else if (act === 'middle_click') {
  const mx = mapX(req.x), my = mapY(req.y);
  postMouse($.kCGEventOtherMouseDown, mx, my, $.kCGMouseButtonCenter, 1);
  postMouse($.kCGEventOtherMouseUp, mx, my, $.kCGMouseButtonCenter, 1);
} else if (act === 'left_click_drag') {
  const sx = mapX(req.startX), sy = mapY(req.startY);
  const ex = mapX(req.endX), ey = mapY(req.endY);
  postMouse($.kCGEventLeftMouseDown, sx, sy, $.kCGMouseButtonLeft, 1);
  postMouse($.kCGEventLeftMouseDragged, ex, ey, $.kCGMouseButtonLeft, 1);
  postMouse($.kCGEventLeftMouseUp, ex, ey, $.kCGMouseButtonLeft, 1);
} else if (act === 'scroll') {
  if (req.x != null && req.y != null) {
    postMouse($.kCGEventMouseMoved, mapX(req.x), mapY(req.y), $.kCGMouseButtonLeft, 1);
  }
  const amt = Math.max(1, Math.min(20, req.amount || 3));
  const dir = (req.direction || 'down').toLowerCase();
  const dy = dir === 'up' ? amt : (dir === 'down' ? -amt : 0);
  const dx = dir === 'right' ? amt : (dir === 'left' ? -amt : 0);
  const ev = $.CGEventCreateScrollWheelEvent(null, $.kCGScrollEventUnitLine, 2, dy, dx);
  $.CGEventPost($.kCGHIDEventTap, ev);
} else if (act === 'type_text') {
  const txt = String(req.text || '');
  const isSimpleAscii = /^[\x20-\x7E]+$/.test(txt);
  if (isSimpleAscii && txt.length <= 64) {
    Application('System Events').keystroke(txt);
  } else if (txt.length > 0) {
    // 非 ASCII（中文/日文/韩文/Emoji）或长文本/换行走剪贴板粘贴并还原原剪贴板
    pasteUnicodeText(txt);
  }
  if (req.pressEnter) postKeyCode(36, 0);
} else if (act === 'key_press' || act === 'hotkey') {
  const se = Application('System Events');
  const keys = act === 'hotkey' ? (req.keys || []) : [req.key || ''];
  const mods = [];
  let cgFlags = 0;
  let mainKey = '';
  for (const k of keys) {
    const low = String(k).toLowerCase();
    if (low === 'cmd' || low === 'command' || low === 'meta' || low === 'super') {
      mods.push('command down');
      cgFlags |= $.kCGEventFlagMaskCommand;
    } else if (low === 'ctrl' || low === 'control') {
      mods.push('control down');
      cgFlags |= $.kCGEventFlagMaskControl;
    } else if (low === 'alt' || low === 'option') {
      mods.push('option down');
      cgFlags |= $.kCGEventFlagMaskAlternate;
    } else if (low === 'shift') {
      mods.push('shift down');
      cgFlags |= $.kCGEventFlagMaskShift;
    } else {
      mainKey = low;
    }
  }
  if (keyCodes[mainKey] != null) {
    postKeyCode(keyCodes[mainKey], cgFlags);
  } else if (mainKey && mainKey.length === 1) {
    se.keystroke(mainKey, mods.length ? { using: mods } : {});
  } else {
    throw new Error('Unsupported macOS key in ' + act + ': ' + keys.join('+'));
  }
}

const curEv = $.CGEventCreate(null);
const curPt = $.CGEventGetLocation(curEv);
let frontAppName = '';
try {
  const frontApp = $.NSWorkspace.sharedWorkspace.frontmostApplication;
  if (frontApp && !frontApp.isNil()) {
    frontAppName = ObjC.unwrap(frontApp.localizedName) || '';
  }
} catch (e) {}

JSON.stringify({
  ok: true,
  message: 'Executed ' + act + ' successfully.',
  screenWidth: screenW,
  screenHeight: screenH,
  imageWidth: imgW,
  imageHeight: imgH,
  cursorX: Math.round(curPt.x * (imgW / screenW)),
  cursorY: Math.round(curPt.y * (imgH / screenH)),
  activeWindow: frontAppName
});
''';
}
