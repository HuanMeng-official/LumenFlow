import 'dart:ffi';
import 'dart:io';

final class _WinHttpCurrentUserIEProxyConfig extends Struct {
  @Int32()
  external int fAutoDetect;

  external Pointer<Uint16> lpszAutoConfigUrl;

  external Pointer<Uint16> lpszProxy;

  external Pointer<Uint16> lpszProxyBypass;
}

typedef _WinHttpGetIEProxyConfigNative =
    Int32 Function(Pointer<_WinHttpCurrentUserIEProxyConfig> pProxyConfig);
typedef _WinHttpGetIEProxyConfigDart =
    int Function(Pointer<_WinHttpCurrentUserIEProxyConfig> pProxyConfig);

typedef _GetProcessHeapNative = IntPtr Function();
typedef _GetProcessHeapDart = int Function();

typedef _HeapAllocNative =
    Pointer<Uint8> Function(IntPtr hHeap, Uint32 dwFlags, IntPtr dwBytes);
typedef _HeapAllocDart =
    Pointer<Uint8> Function(int hHeap, int dwFlags, int dwBytes);

typedef _HeapFreeNative =
    Int32 Function(IntPtr hHeap, Uint32 dwFlags, Pointer<Uint8> lpMem);
typedef _HeapFreeDart = int Function(int hHeap, int dwFlags, Pointer<Uint8> lpMem);

typedef _GlobalFreeNative = Pointer<Void> Function(Pointer<Void> hMem);
typedef _GlobalFreeDart = Pointer<Void> Function(Pointer<Void> hMem);

typedef _GetSystemDirectoryWNative =
    Uint32 Function(Pointer<Uint16> lpBuffer, Uint32 uSize);
typedef _GetSystemDirectoryWDart =
    int Function(Pointer<Uint16> lpBuffer, int uSize);

/// Windows WinHTTP 原始系统代理读取结果。
class WindowsRawSystemProxy {
  const WindowsRawSystemProxy({
    this.proxy = '',
    this.bypass = '',
  });

  final String proxy;
  final String bypass;
}

/// 通过 Win32 winhttp.dll 同步读取当前用户的 Windows 系统代理（毫秒内完成，无子进程开销）。
class WindowsSystemProxyReader {
  WindowsSystemProxyReader._() {
    _kernel32 = DynamicLibrary.open('kernel32.dll');
    final getProcessHeap = _kernel32.lookupFunction<
      _GetProcessHeapNative,
      _GetProcessHeapDart
    >('GetProcessHeap');
    _heap = getProcessHeap();
    _heapAlloc = _kernel32.lookupFunction<_HeapAllocNative, _HeapAllocDart>(
      'HeapAlloc',
    );
    _heapFree = _kernel32.lookupFunction<_HeapFreeNative, _HeapFreeDart>(
      'HeapFree',
    );
    _globalFree = _kernel32.lookupFunction<_GlobalFreeNative, _GlobalFreeDart>(
      'GlobalFree',
    );
    final systemDir = _resolveSystemDirectory();
    if (systemDir == null || systemDir.isEmpty) {
      throw StateError('Unable to resolve Windows System32 directory');
    }
    _winhttp = DynamicLibrary.open('$systemDir\\winhttp.dll');
    _getIEProxyConfig = _winhttp.lookupFunction<
      _WinHttpGetIEProxyConfigNative,
      _WinHttpGetIEProxyConfigDart
    >('WinHttpGetIEProxyConfigForCurrentUser');
  }

  String? _resolveSystemDirectory() {
    final getSystemDir = _kernel32.lookupFunction<
      _GetSystemDirectoryWNative,
      _GetSystemDirectoryWDart
    >('GetSystemDirectoryW');
    const maxChars = 1024;
    final rawPtr = _heapAlloc(_heap, _heapZeroMemory, maxChars * 2);
    if (rawPtr == nullptr) return null;
    try {
      final buf = rawPtr.cast<Uint16>();
      final len = getSystemDir(buf, maxChars);
      if (len <= 0 || len >= maxChars) return null;
      return String.fromCharCodes(buf.asTypedList(len));
    } finally {
      _heapFree(_heap, 0, rawPtr);
    }
  }

  static const int _heapZeroMemory = 0x00000008;
  static const int _maxWideChars = 4096;

  static WindowsSystemProxyReader? _instance;
  static bool _initFailed = false;

  late final DynamicLibrary _winhttp;
  late final DynamicLibrary _kernel32;
  late final _WinHttpGetIEProxyConfigDart _getIEProxyConfig;
  late final int _heap;
  late final _HeapAllocDart _heapAlloc;
  late final _HeapFreeDart _heapFree;
  late final _GlobalFreeDart _globalFree;

  /// 读取当前 Windows 用户的 WinINET/WinHTTP 代理配置（非 Windows 平台或读取失败返回 null）。
  static WindowsRawSystemProxy? readCurrentUserProxy() {
    if (!Platform.isWindows || _initFailed) return null;
    try {
      _instance ??= WindowsSystemProxyReader._();
      return _instance!._read();
    } catch (_) {
      _initFailed = true;
      return null;
    }
  }

  WindowsRawSystemProxy? _read() {
    final structBytes = sizeOf<_WinHttpCurrentUserIEProxyConfig>();
    final rawPtr = _heapAlloc(_heap, _heapZeroMemory, structBytes);
    if (rawPtr == nullptr) return null;

    final configPtr = rawPtr.cast<_WinHttpCurrentUserIEProxyConfig>();
    try {
      final ok = _getIEProxyConfig(configPtr);
      if (ok == 0) return null;

      final ref = configPtr.ref;
      final proxy = _readWideString(ref.lpszProxy);
      final bypass = _readWideString(ref.lpszProxyBypass);
      return WindowsRawSystemProxy(proxy: proxy, bypass: bypass);
    } finally {
      final ref = configPtr.ref;
      if (ref.lpszAutoConfigUrl != nullptr) {
        _globalFree(ref.lpszAutoConfigUrl.cast<Void>());
      }
      if (ref.lpszProxy != nullptr) {
        _globalFree(ref.lpszProxy.cast<Void>());
      }
      if (ref.lpszProxyBypass != nullptr) {
        _globalFree(ref.lpszProxyBypass.cast<Void>());
      }
      _heapFree(_heap, 0, rawPtr);
    }
  }

  static String _readWideString(Pointer<Uint16> ptr) {
    if (ptr == nullptr) return '';
    final units = <int>[];
    for (var i = 0; i < _maxWideChars; i++) {
      final codeUnit = ptr[i];
      if (codeUnit == 0) break;
      units.add(codeUnit);
    }
    return String.fromCharCodes(units).trim();
  }
}
