import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/platform_utils.dart';

/// 桌面端剪贴板中读取到的图片字节或复制的文件路径集合。
class DesktopClipboardPayload {
  const DesktopClipboardPayload({
    this.filePaths = const <String>[],
    this.imageBytes,
    this.imageExtension = 'png',
  });

  final List<String> filePaths;
  final Uint8List? imageBytes;
  final String imageExtension;

  bool get hasFiles => filePaths.isNotEmpty;
  bool get hasImage => imageBytes != null && imageBytes!.isNotEmpty;
  bool get hasData => hasFiles || hasImage;
}

/// 桌面端剪贴板贴图/贴文件与系统级文件拖拽桥接服务。
///
/// 通过原生通道 `me.huanmeng.lumenflow/desktop_transfer` 统一接入
/// Windows（Win32 OLE IDropTarget + WIC/Clipboard）、macOS（NSWindow + NSPasteboard）
/// 与 Linux（GTK3 Drag & Drop + GtkClipboard）。
class DesktopTransferService {
  DesktopTransferService._() {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  static final DesktopTransferService instance = DesktopTransferService._();

  static const MethodChannel _channel = MethodChannel(
    'me.huanmeng.lumenflow/desktop_transfer',
  );

  /// 外部文件是否正悬停在窗口上方（用于显示液态玻璃拖放浮层）。
  final ValueNotifier<bool> isDraggingFilesNotifier = ValueNotifier<bool>(
    false,
  );

  final StreamController<List<String>> _droppedFilesController =
      StreamController<List<String>>.broadcast();

  Stream<List<String>> get droppedFilesStream => _droppedFilesController.stream;

  Future<DesktopClipboardPayload?> Function()? _testClipboardReader;

  /// 测试钩子：替换剪贴板读取逻辑，避免单测依赖宿主机真实剪贴板。
  @visibleForTesting
  void setTestClipboardReader(
    Future<DesktopClipboardPayload?> Function()? reader,
  ) {
    _testClipboardReader = reader;
  }

  /// 测试钩子：模拟原生拖拽进入/离开状态。
  @visibleForTesting
  void simulateDragStateForTest(bool isDragging) {
    isDraggingFilesNotifier.value = isDragging;
  }

  /// 测试钩子：模拟原生文件放下事件。
  @visibleForTesting
  void simulateFilesDroppedForTest(List<String> paths) {
    isDraggingFilesNotifier.value = false;
    if (paths.isNotEmpty) {
      _droppedFilesController.add(List<String>.unmodifiable(paths));
    }
  }

  Future<Object?> _handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'onDragEntered':
        isDraggingFilesNotifier.value = true;
      case 'onDragExited':
        isDraggingFilesNotifier.value = false;
      case 'onFilesDropped':
        isDraggingFilesNotifier.value = false;
        final raw = call.arguments;
        if (raw is List) {
          final paths = raw
              .whereType<String>()
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList(growable: false);
          if (paths.isNotEmpty) {
            _droppedFilesController.add(paths);
          }
        }
    }
    return null;
  }

  /// 读取系统剪贴板中的图片字节或已复制文件列表；若剪贴板仅含纯文本则返回 `null`。
  Future<DesktopClipboardPayload?> readClipboardAttachments() async {
    if (_testClipboardReader != null) {
      return _testClipboardReader!();
    }
    if (!isDesktopTargetPlatform) {
      return null;
    }

    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(
        'readClipboardAttachments',
      );
      if (raw == null || raw.isEmpty) {
        return null;
      }

      final rawFiles = raw['files'];
      final filePaths = rawFiles is List
          ? rawFiles
                .whereType<String>()
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList(growable: false)
          : const <String>[];

      final rawImage = raw['imageBytes'];
      final Uint8List? imageBytes = switch (rawImage) {
        Uint8List bytes when bytes.isNotEmpty => bytes,
        List<int> list when list.isNotEmpty => Uint8List.fromList(list),
        _ => null,
      };

      final extRaw = raw['imageExtension'];
      final imageExtension =
          (extRaw is String && extRaw.trim().isNotEmpty)
              ? extRaw.trim().toLowerCase()
              : 'png';

      final payload = DesktopClipboardPayload(
        filePaths: filePaths,
        imageBytes: imageBytes,
        imageExtension: imageExtension,
      );
      return payload.hasData ? payload : null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
