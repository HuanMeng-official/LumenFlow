import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../contracts/cancellation_token.dart';
import 'computer_use_driver.dart';

final class _WinPoint extends Struct {
  @Int32()
  external int x;

  @Int32()
  external int y;
}

typedef _SetProcessDPIAwareNative = Int32 Function();
typedef _SetProcessDPIAwareDart = int Function();

typedef _GetSystemMetricsNative = Int32 Function(Int32 nIndex);
typedef _GetSystemMetricsDart = int Function(int nIndex);

typedef _SetCursorPosNative = Int32 Function(Int32 x, Int32 y);
typedef _SetCursorPosDart = int Function(int x, int y);

typedef _GetCursorPosNative = Int32 Function(Pointer<_WinPoint> lpPoint);
typedef _GetCursorPosDart = int Function(Pointer<_WinPoint> lpPoint);

typedef _MouseEventNative = Void Function(
  Uint32 dwFlags,
  Uint32 dx,
  Uint32 dy,
  Int32 dwData,
  IntPtr dwExtraInfo,
);
typedef _MouseEventDart = void Function(
  int dwFlags,
  int dx,
  int dy,
  int dwData,
  int dwExtraInfo,
);

typedef _SendInputNative = Uint32 Function(
  Uint32 cInputs,
  Pointer<Uint8> pInputs,
  Int32 cbSize,
);
typedef _SendInputDart = int Function(
  int cInputs,
  Pointer<Uint8> pInputs,
  int cbSize,
);

typedef _GetForegroundWindowNative = IntPtr Function();
typedef _GetForegroundWindowDart = int Function();

typedef _GetWindowTextWNative = Int32 Function(
  IntPtr hWnd,
  Pointer<Uint16> lpString,
  Int32 nMaxCount,
);
typedef _GetWindowTextWDart = int Function(
  int hWnd,
  Pointer<Uint16> lpString,
  int nMaxCount,
);

typedef _GetDCNative = IntPtr Function(IntPtr hWnd);
typedef _GetDCDart = int Function(int hWnd);

typedef _ReleaseDCNative = Int32 Function(IntPtr hWnd, IntPtr hDC);
typedef _ReleaseDCDart = int Function(int hWnd, int hDC);

typedef _CreateCompatibleDCNative = IntPtr Function(IntPtr hdc);
typedef _CreateCompatibleDCDart = int Function(int hdc);

typedef _CreateCompatibleBitmapNative = IntPtr Function(
  IntPtr hdc,
  Int32 cx,
  Int32 cy,
);
typedef _CreateCompatibleBitmapDart = int Function(int hdc, int cx, int cy);

typedef _SelectObjectNative = IntPtr Function(IntPtr hdc, IntPtr h);
typedef _SelectObjectDart = int Function(int hdc, int h);

typedef _BitBltNative = Int32 Function(
  IntPtr hdc,
  Int32 x,
  Int32 y,
  Int32 cx,
  Int32 cy,
  IntPtr hdcSrc,
  Int32 x1,
  Int32 y1,
  Uint32 rop,
);
typedef _BitBltDart = int Function(
  int hdc,
  int x,
  int y,
  int cx,
  int cy,
  int hdcSrc,
  int x1,
  int y1,
  int rop,
);

typedef _GetDIBitsNative = Int32 Function(
  IntPtr hdc,
  IntPtr hbm,
  Uint32 start,
  Uint32 cLines,
  Pointer<Uint8> lpvBits,
  Pointer<Uint8> lpbmi,
  Uint32 usage,
);
typedef _GetDIBitsDart = int Function(
  int hdc,
  int hbm,
  int start,
  int cLines,
  Pointer<Uint8> lpvBits,
  Pointer<Uint8> lpbmi,
  int usage,
);

typedef _DeleteObjectNative = Int32 Function(IntPtr ho);
typedef _DeleteObjectDart = int Function(int ho);

typedef _DeleteDCNative = Int32 Function(IntPtr hdc);
typedef _DeleteDCDart = int Function(int hdc);

typedef _GetProcessHeapNative = IntPtr Function();
typedef _GetProcessHeapDart = int Function();

typedef _HeapAllocNative = Pointer<Uint8> Function(
  IntPtr hHeap,
  Uint32 dwFlags,
  IntPtr dwBytes,
);
typedef _HeapAllocDart = Pointer<Uint8> Function(
  int hHeap,
  int dwFlags,
  int dwBytes,
);

typedef _HeapFreeNative = Int32 Function(
  IntPtr hHeap,
  Uint32 dwFlags,
  Pointer<Uint8> lpMem,
);
typedef _HeapFreeDart = int Function(
  int hHeap,
  int dwFlags,
  Pointer<Uint8> lpMem,
);

/// 基于 dart:ffi 直连 Win32 (user32.dll / gdi32.dll / kernel32.dll) 的
/// Windows 桌面 Computer Use 驱动。
///
/// 优势：
/// 1. 进程内直接调用标准 Win32 API，无需拉起外部脚本进程，无 PowerShell/AMSI 误报；
/// 2. 毫秒级截屏与键鼠注入，支持 DPI 感知坐标映射与 Unicode（含中文）文本输入。
class WindowsComputerUseFfi {
  WindowsComputerUseFfi._() {
    _user32 = DynamicLibrary.open('user32.dll');
    _gdi32 = DynamicLibrary.open('gdi32.dll');
    _kernel32 = DynamicLibrary.open('kernel32.dll');

    _setProcessDPIAware = _user32
        .lookupFunction<_SetProcessDPIAwareNative, _SetProcessDPIAwareDart>(
          'SetProcessDPIAware',
        );
    _getSystemMetrics = _user32
        .lookupFunction<_GetSystemMetricsNative, _GetSystemMetricsDart>(
          'GetSystemMetrics',
        );
    _setCursorPos = _user32
        .lookupFunction<_SetCursorPosNative, _SetCursorPosDart>('SetCursorPos');
    _getCursorPos = _user32
        .lookupFunction<_GetCursorPosNative, _GetCursorPosDart>('GetCursorPos');
    _mouseEvent = _user32.lookupFunction<_MouseEventNative, _MouseEventDart>(
      'mouse_event',
    );
    _sendInput = _user32.lookupFunction<_SendInputNative, _SendInputDart>(
      'SendInput',
    );
    _getForegroundWindow = _user32
        .lookupFunction<_GetForegroundWindowNative, _GetForegroundWindowDart>(
          'GetForegroundWindow',
        );
    _getWindowTextW = _user32
        .lookupFunction<_GetWindowTextWNative, _GetWindowTextWDart>(
          'GetWindowTextW',
        );
    _getDC = _user32.lookupFunction<_GetDCNative, _GetDCDart>('GetDC');
    _releaseDC = _user32.lookupFunction<_ReleaseDCNative, _ReleaseDCDart>(
      'ReleaseDC',
    );

    _createCompatibleDC = _gdi32
        .lookupFunction<_CreateCompatibleDCNative, _CreateCompatibleDCDart>(
          'CreateCompatibleDC',
        );
    _createCompatibleBitmap = _gdi32
        .lookupFunction<
          _CreateCompatibleBitmapNative,
          _CreateCompatibleBitmapDart
        >('CreateCompatibleBitmap');
    _selectObject = _gdi32
        .lookupFunction<_SelectObjectNative, _SelectObjectDart>('SelectObject');
    _bitBlt = _gdi32.lookupFunction<_BitBltNative, _BitBltDart>('BitBlt');
    _getDIBits = _gdi32.lookupFunction<_GetDIBitsNative, _GetDIBitsDart>(
      'GetDIBits',
    );
    _deleteObject = _gdi32
        .lookupFunction<_DeleteObjectNative, _DeleteObjectDart>('DeleteObject');
    _deleteDC = _gdi32.lookupFunction<_DeleteDCNative, _DeleteDCDart>(
      'DeleteDC',
    );

    _getProcessHeap = _kernel32
        .lookupFunction<_GetProcessHeapNative, _GetProcessHeapDart>(
          'GetProcessHeap',
        );
    _heapAlloc = _kernel32.lookupFunction<_HeapAllocNative, _HeapAllocDart>(
      'HeapAlloc',
    );
    _heapFree = _kernel32.lookupFunction<_HeapFreeNative, _HeapFreeDart>(
      'HeapFree',
    );
    _heap = _getProcessHeap();

    // 确保主屏幕尺寸与光标坐标与物理显示像素一致。
    try {
      _setProcessDPIAware();
    } catch (_) {}
  }

  static WindowsComputerUseFfi? _instance;
  static WindowsComputerUseFfi get instance =>
      _instance ??= WindowsComputerUseFfi._();

  late final DynamicLibrary _user32;
  late final DynamicLibrary _gdi32;
  late final DynamicLibrary _kernel32;
  late final int _heap;

  late final _SetProcessDPIAwareDart _setProcessDPIAware;
  late final _GetSystemMetricsDart _getSystemMetrics;
  late final _SetCursorPosDart _setCursorPos;
  late final _GetCursorPosDart _getCursorPos;
  late final _MouseEventDart _mouseEvent;
  late final _SendInputDart _sendInput;
  late final _GetForegroundWindowDart _getForegroundWindow;
  late final _GetWindowTextWDart _getWindowTextW;
  late final _GetDCDart _getDC;
  late final _ReleaseDCDart _releaseDC;

  late final _CreateCompatibleDCDart _createCompatibleDC;
  late final _CreateCompatibleBitmapDart _createCompatibleBitmap;
  late final _SelectObjectDart _selectObject;
  late final _BitBltDart _bitBlt;
  late final _GetDIBitsDart _getDIBits;
  late final _DeleteObjectDart _deleteObject;
  late final _DeleteDCDart _deleteDC;

  late final _GetProcessHeapDart _getProcessHeap;
  late final _HeapAllocDart _heapAlloc;
  late final _HeapFreeDart _heapFree;

  static const int _heapZeroMemory = 0x00000008;
  static const int _smCxScreen = 0;
  static const int _smCyScreen = 1;
  static const int _srccopy = 0x00CC0020;
  static const int _dibRgbColors = 0;

  static const int _mouseEventLeftDown = 0x0002;
  static const int _mouseEventLeftUp = 0x0004;
  static const int _mouseEventRightDown = 0x0008;
  static const int _mouseEventRightUp = 0x0010;
  static const int _mouseEventMiddleDown = 0x0020;
  static const int _mouseEventMiddleUp = 0x0040;
  static const int _mouseEventWheel = 0x0800;
  static const int _mouseEventHWheel = 0x1000;

  static const int _inputKeyboard = 1;
  static const int _keyEventKeyUp = 0x0002;
  static const int _keyEventUnicode = 0x0004;

  Pointer<Uint8> _allocZeroed(int bytes) {
    final ptr = _heapAlloc(_heap, _heapZeroMemory, bytes);
    if (ptr == nullptr) {
      throw StateError('Win32 HeapAlloc failed for $bytes bytes');
    }
    return ptr;
  }

  void _free(Pointer<Uint8> ptr) {
    if (ptr != nullptr) {
      _heapFree(_heap, 0, ptr);
    }
  }

  Future<ComputerUseActionOutcome> execute(
    ComputerUseAction action, {
    int maxWidth = 1280,
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();

    final screenW = _getSystemMetrics(_smCxScreen);
    final screenH = _getSystemMetrics(_smCyScreen);
    if (screenW <= 0 || screenH <= 0) {
      return const ComputerUseActionOutcome(
        ok: false,
        message: 'Unable to determine Windows screen dimensions.',
      );
    }

    final imgW = screenW > maxWidth ? maxWidth : screenW;
    final imgH = screenW > maxWidth
        ? (screenH * (maxWidth / screenW)).round().clamp(1, screenH)
        : screenH;

    int mapX(int x) =>
        (x * (screenW / imgW)).round().clamp(0, screenW - 1);
    int mapY(int y) =>
        (y * (screenH / imgH)).round().clamp(0, screenH - 1);

    var message = 'Executed ${action.type.id} successfully.';
    switch (action.type) {
      case ComputerUseActionType.screenshot:
        message = 'Captured screenshot.';
      case ComputerUseActionType.cursorPosition:
        message = 'Cursor position retrieved.';
      case ComputerUseActionType.mouseMove:
        _setCursorPos(mapX(action.x ?? 0), mapY(action.y ?? 0));
      case ComputerUseActionType.leftClick:
        _setCursorPos(mapX(action.x ?? 0), mapY(action.y ?? 0));
        _mouseEvent(_mouseEventLeftDown, 0, 0, 0, 0);
        _mouseEvent(_mouseEventLeftUp, 0, 0, 0, 0);
      case ComputerUseActionType.doubleClick:
        _setCursorPos(mapX(action.x ?? 0), mapY(action.y ?? 0));
        for (var i = 0; i < 2; i++) {
          _mouseEvent(_mouseEventLeftDown, 0, 0, 0, 0);
          _mouseEvent(_mouseEventLeftUp, 0, 0, 0, 0);
          if (i == 0) {
            await Future<void>.delayed(const Duration(milliseconds: 55));
          }
        }
      case ComputerUseActionType.tripleClick:
        _setCursorPos(mapX(action.x ?? 0), mapY(action.y ?? 0));
        for (var i = 0; i < 3; i++) {
          _mouseEvent(_mouseEventLeftDown, 0, 0, 0, 0);
          _mouseEvent(_mouseEventLeftUp, 0, 0, 0, 0);
          if (i < 2) {
            await Future<void>.delayed(const Duration(milliseconds: 45));
          }
        }
      case ComputerUseActionType.rightClick:
        _setCursorPos(mapX(action.x ?? 0), mapY(action.y ?? 0));
        _mouseEvent(_mouseEventRightDown, 0, 0, 0, 0);
        _mouseEvent(_mouseEventRightUp, 0, 0, 0, 0);
      case ComputerUseActionType.middleClick:
        _setCursorPos(mapX(action.x ?? 0), mapY(action.y ?? 0));
        _mouseEvent(_mouseEventMiddleDown, 0, 0, 0, 0);
        _mouseEvent(_mouseEventMiddleUp, 0, 0, 0, 0);
      case ComputerUseActionType.leftClickDrag:
        final sx = mapX(action.startX ?? 0);
        final sy = mapY(action.startY ?? 0);
        final ex = mapX(action.endX ?? 0);
        final ey = mapY(action.endY ?? 0);
        _setCursorPos(sx, sy);
        await Future<void>.delayed(const Duration(milliseconds: 25));
        _mouseEvent(_mouseEventLeftDown, 0, 0, 0, 0);
        try {
          const steps = 12;
          for (var i = 1; i <= steps; i++) {
            cancellationToken?.throwIfCancelled();
            final nx = (sx + (ex - sx) * (i / steps)).round();
            final ny = (sy + (ey - sy) * (i / steps)).round();
            _setCursorPos(nx, ny);
            await Future<void>.delayed(const Duration(milliseconds: 12));
          }
        } finally {
          _mouseEvent(_mouseEventLeftUp, 0, 0, 0, 0);
        }
      case ComputerUseActionType.scroll:
        if (action.x != null && action.y != null) {
          _setCursorPos(mapX(action.x!), mapY(action.y!));
        }
        final amt = (action.amount ?? 3).clamp(1, 20);
        final delta = 120 * amt;
        switch ((action.direction ?? 'down').toLowerCase()) {
          case 'up':
            _mouseEvent(_mouseEventWheel, 0, 0, delta, 0);
          case 'right':
            _mouseEvent(_mouseEventHWheel, 0, 0, delta, 0);
          case 'left':
            _mouseEvent(_mouseEventHWheel, 0, 0, -delta, 0);
          default:
            _mouseEvent(_mouseEventWheel, 0, 0, -delta, 0);
        }
      case ComputerUseActionType.typeText:
        await _typeUnicode(
          action.text ?? '',
          cancellationToken: cancellationToken,
        );
        if (action.pressEnter) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          _sendVirtualKey(0x0D, keyUp: false);
          _sendVirtualKey(0x0D, keyUp: true);
        }
      case ComputerUseActionType.keyPress:
        final rawKey = (action.key ?? '').trim();
        final vk = _resolveVirtualKey(rawKey);
        if (vk > 0) {
          _sendVirtualKey(vk, keyUp: false);
          _sendVirtualKey(vk, keyUp: true);
        } else if (rawKey.runes.length == 1) {
          await _typeUnicode(rawKey, cancellationToken: cancellationToken);
        } else {
          return ComputerUseActionOutcome(
            ok: false,
            message: 'Unsupported key_press key on Windows: "$rawKey".',
            screenWidth: screenW,
            screenHeight: screenH,
            imageWidth: imgW,
            imageHeight: imgH,
          );
        }
      case ComputerUseActionType.hotkey:
        final vks = <int>[];
        for (final k in action.keys) {
          final vk = _resolveVirtualKey(k);
          if (vk <= 0) {
            return ComputerUseActionOutcome(
              ok: false,
              message: 'Unsupported hotkey key on Windows: "$k".',
              screenWidth: screenW,
              screenHeight: screenH,
              imageWidth: imgW,
              imageHeight: imgH,
            );
          }
          vks.add(vk);
        }
        final pressed = <int>[];
        try {
          for (final vk in vks) {
            cancellationToken?.throwIfCancelled();
            _sendVirtualKey(vk, keyUp: false);
            pressed.add(vk);
            await Future<void>.delayed(const Duration(milliseconds: 12));
          }
        } finally {
          for (var i = pressed.length - 1; i >= 0; i--) {
            _sendVirtualKey(pressed[i], keyUp: true);
          }
        }
      case ComputerUseActionType.wait:
        break;
    }

    if (!action.type.isReadOnly) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    cancellationToken?.throwIfCancelled();

    final cursor = _queryCursorPos();
    final cursorImgX = (cursor.x * (imgW / screenW)).round().clamp(0, imgW - 1);
    final cursorImgY = (cursor.y * (imgH / screenH)).round().clamp(0, imgH - 1);
    final activeWindow = _queryActiveWindowTitle();

    final shouldCapture =
        action.type == ComputerUseActionType.screenshot ||
        (!action.type.isReadOnly && action.includeScreenshot);

    ComputerUseScreenshot? screenshot;
    if (shouldCapture) {
      // 在已初始化的单例上执行轻量 GDI BitBlt 抓取原始 BGRA，再把像素转交后台 Isolate 做缩放/PNG/Base64，
      // 避免在临时 Isolate 中反复 DynamicLibrary.open 泄漏 DLL 引用计数。
      final rawBgra = _captureScreenBgra(screenW: screenW, screenH: screenH);
      final transferable = TransferableTypedData.fromList(<Uint8List>[rawBgra]);
      final pngBase64 = await Isolate.run(
        () => _encodeBgraToPngBase64InIsolate(
          transferable: transferable,
          screenW: screenW,
          screenH: screenH,
          targetW: imgW,
          targetH: imgH,
        ),
      );
      cancellationToken?.throwIfCancelled();
      screenshot = ComputerUseScreenshot(
        base64Data: pngBase64,
        mimeType: 'image/png',
        screenWidth: screenW,
        screenHeight: screenH,
        imageWidth: imgW,
        imageHeight: imgH,
        cursorX: cursorImgX,
        cursorY: cursorImgY,
        activeWindow: activeWindow,
      );
    }

    return ComputerUseActionOutcome(
      ok: true,
      message: message,
      screenWidth: screenW,
      screenHeight: screenH,
      imageWidth: imgW,
      imageHeight: imgH,
      cursorX: cursorImgX,
      cursorY: cursorImgY,
      activeWindow: activeWindow,
      screenshot: screenshot,
    );
  }

  ({int x, int y}) _queryCursorPos() {
    final buf = _allocZeroed(sizeOf<_WinPoint>());
    try {
      final ptPtr = buf.cast<_WinPoint>();
      _getCursorPos(ptPtr);
      return (x: ptPtr.ref.x, y: ptPtr.ref.y);
    } finally {
      _free(buf);
    }
  }

  String _queryActiveWindowTitle() {
    final hwnd = _getForegroundWindow();
    if (hwnd == 0) return '';
    const maxChars = 512;
    final buf = _allocZeroed(maxChars * 2);
    try {
      final ptr16 = buf.cast<Uint16>();
      final len = _getWindowTextW(hwnd, ptr16, maxChars);
      if (len <= 0) return '';
      final units = ptr16.asTypedList(len);
      return String.fromCharCodes(units);
    } finally {
      _free(buf);
    }
  }

  void _sendVirtualKey(int vk, {required bool keyUp}) {
    final is64 = sizeOf<IntPtr>() == 8;
    final structSize = is64 ? 40 : 28;
    final unionOffset = is64 ? 8 : 4;
    final ptr = _allocZeroed(structSize);
    try {
      final bd = ByteData.sublistView(ptr.asTypedList(structSize));
      bd.setUint32(0, _inputKeyboard, Endian.little);
      bd.setUint16(unionOffset, vk, Endian.little);
      bd.setUint16(unionOffset + 2, 0, Endian.little);
      bd.setUint32(
        unionOffset + 4,
        keyUp ? _keyEventKeyUp : 0,
        Endian.little,
      );
      _sendInput(1, ptr, structSize);
    } finally {
      _free(ptr);
    }
  }

  Future<void> _typeUnicode(
    String text, {
    CancellationToken? cancellationToken,
  }) async {
    if (text.isEmpty) return;
    final is64 = sizeOf<IntPtr>() == 8;
    final structSize = is64 ? 40 : 28;
    final unionOffset = is64 ? 8 : 4;
    final ptr = _allocZeroed(structSize * 2);
    try {
      final bytes = ptr.asTypedList(structSize * 2);
      final bd = ByteData.sublistView(bytes);
      var sent = 0;
      for (final unit in text.codeUnits) {
        cancellationToken?.throwIfCancelled();
        if (unit == 0x0D) continue;
        if (unit == 0x0A) {
          _sendVirtualKey(0x0D, keyUp: false);
          _sendVirtualKey(0x0D, keyUp: true);
          sent++;
          continue;
        }
        bytes.fillRange(0, bytes.length, 0);
        // Key down (KEYEVENTF_UNICODE)
        bd.setUint32(0, _inputKeyboard, Endian.little);
        bd.setUint16(unionOffset, 0, Endian.little);
        bd.setUint16(unionOffset + 2, unit, Endian.little);
        bd.setUint32(unionOffset + 4, _keyEventUnicode, Endian.little);
        // Key up (KEYEVENTF_UNICODE | KEYEVENTF_KEYUP)
        bd.setUint32(structSize, _inputKeyboard, Endian.little);
        bd.setUint16(structSize + unionOffset, 0, Endian.little);
        bd.setUint16(structSize + unionOffset + 2, unit, Endian.little);
        bd.setUint32(
          structSize + unionOffset + 4,
          _keyEventUnicode | _keyEventKeyUp,
          Endian.little,
        );
        _sendInput(2, ptr, structSize);
        sent++;
        if (sent % 32 == 0) {
          await Future<void>.delayed(Duration.zero);
        }
      }
    } finally {
      _free(ptr);
    }
  }

  Uint8List _captureScreenBgra({
    required int screenW,
    required int screenH,
  }) {
    final screenDc = _getDC(0);
    if (screenDc == 0) {
      throw StateError('Win32 GetDC(0) failed');
    }
    var memDc = 0;
    var bitmap = 0;
    var oldObj = 0;
    Pointer<Uint8> bmiPtr = nullptr;
    Pointer<Uint8> pixelPtr = nullptr;
    try {
      memDc = _createCompatibleDC(screenDc);
      if (memDc == 0) {
        throw StateError('Win32 CreateCompatibleDC failed');
      }
      bitmap = _createCompatibleBitmap(screenDc, screenW, screenH);
      if (bitmap == 0) {
        throw StateError('Win32 CreateCompatibleBitmap failed');
      }
      oldObj = _selectObject(memDc, bitmap);
      if (oldObj == 0 || oldObj == -1) {
        oldObj = 0;
        throw StateError('Win32 SelectObject failed');
      }
      final bltOk = _bitBlt(
        memDc,
        0,
        0,
        screenW,
        screenH,
        screenDc,
        0,
        0,
        _srccopy,
      );
      if (bltOk == 0) {
        throw StateError(
          'Win32 BitBlt failed (desktop may be locked or on a secure UAC screen)',
        );
      }

      bmiPtr = _allocZeroed(40);
      final bmi = ByteData.sublistView(bmiPtr.asTypedList(40));
      bmi.setInt32(0, 40, Endian.little); // biSize
      bmi.setInt32(4, screenW, Endian.little); // biWidth
      bmi.setInt32(8, -screenH, Endian.little); // biHeight (top-down)
      bmi.setInt16(12, 1, Endian.little); // biPlanes
      bmi.setInt16(14, 32, Endian.little); // biBitCount (BGRA)
      bmi.setInt32(16, 0, Endian.little); // BI_RGB

      final rawByteCount = screenW * screenH * 4;
      pixelPtr = _allocZeroed(rawByteCount);
      final lines = _getDIBits(
        memDc,
        bitmap,
        0,
        screenH,
        pixelPtr,
        bmiPtr,
        _dibRgbColors,
      );
      if (lines == 0) {
        throw StateError('Win32 GetDIBits failed');
      }

      return Uint8List.fromList(pixelPtr.asTypedList(rawByteCount));
    } finally {
      _free(pixelPtr);
      _free(bmiPtr);
      if (oldObj != 0 && memDc != 0) _selectObject(memDc, oldObj);
      if (bitmap != 0) _deleteObject(bitmap);
      if (memDc != 0) _deleteDC(memDc);
      _releaseDC(0, screenDc);
    }
  }

  // 将 32 位 BGRA 屏幕像素等比缩放到 [dstW] × [dstH]，并按 PNG Filter=0 打包为 RGB 扫描行。
  static Uint8List _downsampleBgraToPngScanlines({
    required Uint8List srcBgra,
    required int srcW,
    required int srcH,
    required int dstW,
    required int dstH,
  }) {
    final rowStride = 1 + dstW * 3;
    final out = Uint8List(dstH * rowStride);
    final xScale = srcW / dstW;
    final yScale = srcH / dstH;

    for (var y = 0; y < dstH; y++) {
      final sy = (y * yScale).floor().clamp(0, srcH - 1);
      final srcRowOffset = sy * srcW * 4;
      var dstOffset = y * rowStride;
      out[dstOffset++] = 0; // PNG filter type: None
      for (var x = 0; x < dstW; x++) {
        final sx = (x * xScale).floor().clamp(0, srcW - 1);
        final p = srcRowOffset + sx * 4;
        out[dstOffset++] = srcBgra[p + 2]; // R
        out[dstOffset++] = srcBgra[p + 1]; // G
        out[dstOffset++] = srcBgra[p]; // B
      }
    }
    return out;
  }

  static String _encodeBgraToPngBase64InIsolate({
    required TransferableTypedData transferable,
    required int screenW,
    required int screenH,
    required int targetW,
    required int targetH,
  }) {
    final srcBgra = transferable.materialize().asUint8List();
    final rgbRows = _downsampleBgraToPngScanlines(
      srcBgra: srcBgra,
      srcW: screenW,
      srcH: screenH,
      dstW: targetW,
      dstH: targetH,
    );
    final pngBytes = _encodeRgbPng(targetW, targetH, rgbRows);
    return base64Encode(pngBytes);
  }

  static final ZLibCodec _fastZlib = ZLibCodec(level: 3);

  static Uint8List _encodeRgbPng(int width, int height, Uint8List scanlines) {
    final out = BytesBuilder(copy: false);
    // PNG signature
    out.add(const [137, 80, 78, 71, 13, 10, 26, 10]);

    // IHDR (8-bit RGB, color type 2)
    final ihdr = ByteData(13)
      ..setUint32(0, width, Endian.big)
      ..setUint32(4, height, Endian.big)
      ..setUint8(8, 8)
      ..setUint8(9, 2)
      ..setUint8(10, 0)
      ..setUint8(11, 0)
      ..setUint8(12, 0);
    _writePngChunk(out, 'IHDR', ihdr.buffer.asUint8List());

    // IDAT (level 3 在后台 Isolate 兼顾编码速度与体积)
    final compressed = Uint8List.fromList(_fastZlib.encode(scanlines));
    _writePngChunk(out, 'IDAT', compressed);

    // IEND
    _writePngChunk(out, 'IEND', Uint8List(0));
    return out.toBytes();
  }

  static void _writePngChunk(
    BytesBuilder out,
    String type,
    Uint8List data,
  ) {
    final lenBytes = ByteData(4)..setUint32(0, data.length, Endian.big);
    final typeBytes = ascii.encode(type);
    out.add(lenBytes.buffer.asUint8List());
    out.add(typeBytes);
    out.add(data);
    final crc = _crc32(typeBytes, data);
    final crcBytes = ByteData(4)..setUint32(0, crc, Endian.big);
    out.add(crcBytes.buffer.asUint8List());
  }

  static final List<int> _crcTable = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);
    }
    return c;
  }, growable: false);

  static int _crc32(List<int> typeBytes, Uint8List data) {
    var crc = 0xFFFFFFFF;
    for (final b in typeBytes) {
      crc = _crcTable[(crc ^ b) & 0xFF] ^ (crc >>> 8);
    }
    for (final b in data) {
      crc = _crcTable[(crc ^ b) & 0xFF] ^ (crc >>> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  static int _resolveVirtualKey(String name) {
    final k = name.trim().toLowerCase();
    switch (k) {
      case 'ctrl':
      case 'control':
        return 0x11;
      case 'alt':
      case 'option':
        return 0x12;
      case 'shift':
        return 0x10;
      case 'win':
      case 'super':
      case 'meta':
      case 'cmd':
      case 'command':
        return 0x5B;
      case 'enter':
      case 'return':
        return 0x0D;
      case 'tab':
        return 0x09;
      case 'esc':
      case 'escape':
        return 0x1B;
      case 'space':
        return 0x20;
      case 'backspace':
        return 0x08;
      case 'delete':
      case 'del':
        return 0x2E;
      case 'insert':
        return 0x2D;
      case 'home':
        return 0x24;
      case 'end':
        return 0x23;
      case 'pageup':
      case 'page_up':
        return 0x21;
      case 'pagedown':
      case 'page_down':
        return 0x22;
      case 'left':
        return 0x25;
      case 'up':
        return 0x26;
      case 'right':
        return 0x27;
      case 'down':
        return 0x28;
      case 'f1':
        return 0x70;
      case 'f2':
        return 0x71;
      case 'f3':
        return 0x72;
      case 'f4':
        return 0x73;
      case 'f5':
        return 0x74;
      case 'f6':
        return 0x75;
      case 'f7':
        return 0x76;
      case 'f8':
        return 0x77;
      case 'f9':
        return 0x78;
      case 'f10':
        return 0x79;
      case 'f11':
        return 0x7A;
      case 'f12':
        return 0x7B;
      default:
        if (k.length == 1) {
          final code = k.toUpperCase().codeUnitAt(0);
          if ((code >= 0x41 && code <= 0x5A) ||
              (code >= 0x30 && code <= 0x39)) {
            return code;
          }
        }
        return 0;
    }
  }
}
