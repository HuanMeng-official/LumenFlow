import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:isolate';

typedef _PlaySoundWNative =
    ffi.Int32 Function(
      ffi.Pointer<ffi.Uint16> pszSound,
      ffi.Pointer<ffi.Void> hmod,
      ffi.Uint32 fdwSound,
    );
typedef _PlaySoundWDart =
    int Function(
      ffi.Pointer<ffi.Uint16> pszSound,
      ffi.Pointer<ffi.Void> hmod,
      int fdwSound,
    );

typedef _GetProcessHeapNative = ffi.Pointer<ffi.Void> Function();
typedef _GetProcessHeapDart = ffi.Pointer<ffi.Void> Function();

typedef _HeapAllocNative =
    ffi.Pointer<ffi.Void> Function(
      ffi.Pointer<ffi.Void> hHeap,
      ffi.Uint32 dwFlags,
      ffi.IntPtr dwBytes,
    );
typedef _HeapAllocDart =
    ffi.Pointer<ffi.Void> Function(
      ffi.Pointer<ffi.Void> hHeap,
      int dwFlags,
      int dwBytes,
    );

typedef _HeapFreeNative =
    ffi.Int32 Function(
      ffi.Pointer<ffi.Void> hHeap,
      ffi.Uint32 dwFlags,
      ffi.Pointer<ffi.Void> lpMem,
    );
typedef _HeapFreeDart =
    int Function(
      ffi.Pointer<ffi.Void> hHeap,
      int dwFlags,
      ffi.Pointer<ffi.Void> lpMem,
    );

const int _sndSync = 0x00000000;
const int _sndNodefault = 0x00000002;
const int _sndPurge = 0x00000040;
const int _sndFilename = 0x00020000;
const int _heapZeroMemory = 0x00000008;

/// Windows 原生 WinMM (`winmm.dll`) WAV 播放器。
///
/// 绕过 `audioplayers_windows` 中 Media Foundation 回调在非平台线程发 EventChannel 消息
/// 导致的 Flutter `shell.cc(1197)` 线程报错与崩溃问题，无任何第三方插件或通道开销。
class Win32WavPlayer {
  Win32WavPlayer._();

  static _PlaySoundWDart? _playSoundW;

  static _PlaySoundWDart _lookupPlaySound() {
    final cached = _playSoundW;
    if (cached != null) return cached;
    final winmm = ffi.DynamicLibrary.open('winmm.dll');
    final fn = winmm.lookupFunction<_PlaySoundWNative, _PlaySoundWDart>(
      'PlaySoundW',
    );
    _playSoundW = fn;
    return fn;
  }

  /// 在后台 Isolate 中同步播放指定 WAV 文件（不阻塞 UI 线程，支持被 [stop] 立即打断）。
  static Future<void> playFile(String wavFilePath) {
    if (!Platform.isWindows) {
      throw UnsupportedError('Win32WavPlayer is only supported on Windows');
    }
    return Isolate.run(() => _playFileBlocking(wavFilePath));
  }

  /// 立即停止当前正在播放的 WinMM WAV 声音并唤醒阻塞中的 [playFile] Isolate。
  static void stop() {
    if (!Platform.isWindows) return;
    try {
      final playSound = _lookupPlaySound();
      playSound(ffi.nullptr, ffi.nullptr, _sndPurge);
    } catch (_) {}
  }

  static void _playFileBlocking(String wavFilePath) {
    final winmm = ffi.DynamicLibrary.open('winmm.dll');
    final kernel32 = ffi.DynamicLibrary.open('kernel32.dll');

    final playSound = winmm.lookupFunction<_PlaySoundWNative, _PlaySoundWDart>(
      'PlaySoundW',
    );
    final getProcessHeap = kernel32
        .lookupFunction<_GetProcessHeapNative, _GetProcessHeapDart>(
          'GetProcessHeap',
        );
    final heapAlloc = kernel32.lookupFunction<_HeapAllocNative, _HeapAllocDart>(
      'HeapAlloc',
    );
    final heapFree = kernel32.lookupFunction<_HeapFreeNative, _HeapFreeDart>(
      'HeapFree',
    );

    final codeUnits = wavFilePath.codeUnits;
    final byteLen = (codeUnits.length + 1) * 2;
    final heap = getProcessHeap();
    final rawPtr = heapAlloc(heap, _heapZeroMemory, byteLen);
    if (rawPtr == ffi.nullptr) {
      throw StateError('HeapAlloc failed for WAV path');
    }
    try {
      final utf16Ptr = rawPtr.cast<ffi.Uint16>();
      final view = utf16Ptr.asTypedList(codeUnits.length + 1);
      for (var i = 0; i < codeUnits.length; i++) {
        view[i] = codeUnits[i];
      }
      view[codeUnits.length] = 0;
      playSound(utf16Ptr, ffi.nullptr, _sndFilename | _sndSync | _sndNodefault);
    } finally {
      heapFree(heap, 0, rawPtr);
    }
  }
}
