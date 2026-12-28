import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart' as path_provider;

import '../l10n/app_localizations.dart';
import 'path_utils.dart';

/// 导出文件的保存结果。
///
/// [locationType] 取值：
/// 1. saved：通过各平台系统保存面板由用户选择的位置（Android SAF / iOS / macOS / Windows / Linux）
/// 2. download：降级直写系统下载目录（仅当当前环境不支持系统保存面板时回退）
/// 3. app：降级直写应用文档目录
/// 4. cancelled：用户取消了保存
class SaveExportResult {
  const SaveExportResult({
    required this.filePath,
    required this.locationType,
  });

  final String filePath;
  final String locationType;

  bool get isCancelled => locationType == 'cancelled';

  /// 是否包含可直接展示给用户的本机文件路径（排除 Android SAF `content://` 等不透明 URI）。
  bool get hasReadableLocalPath =>
      filePath.isNotEmpty &&
      !filePath.startsWith('content://') &&
      !filePath.startsWith('blob:');

  /// 生成适合弹窗提示的保存位置文案：
  /// - Android SAF / iOS 等不透明 URI：展示本地化的“已保存到所选位置”；
  /// - 桌面端 `file://` 本地路径：展示用户实际选定的本机路径。
  String formatSavedMessage(AppLocalizations l10n) {
    if (locationType == 'saved') {
      if (hasReadableLocalPath && !Platform.isIOS) {
        return '${l10n.exportSaved}\n$filePath';
      }
      return l10n.exportSaved;
    }
    if (hasReadableLocalPath) {
      return filePath;
    }
    return l10n.exportSaved;
  }
}

typedef SaveFileDialogInvoker = Future<Uri?> Function({
  required String fileName,
  required Uint8List bytes,
  required String mimeType,
  String? initialDirectory,
});

typedef SaveFileStreamDialogInvoker = Future<Uri?> Function({
  required String fileName,
  required Stream<Uint8List> data,
  required String mimeType,
  String? initialDirectory,
});

/// 测试可替换的保存面板适配层，默认走 `file_picker` 原生系统保存面板。
@visibleForTesting
class FileSavePlatformAdapter {
  const FileSavePlatformAdapter({
    required this.isDesktop,
    required this.isAndroid,
    required this.supportsSaveFileFromStream,
    required this.saveFile,
    required this.saveFileFromStream,
    required this.getDownloadsDirectory,
    required this.getApplicationDocumentsDirectory,
  });

  final bool Function() isDesktop;
  final bool Function() isAndroid;
  final bool Function() supportsSaveFileFromStream;
  final SaveFileDialogInvoker saveFile;
  final SaveFileStreamDialogInvoker saveFileFromStream;
  final Future<Directory?> Function() getDownloadsDirectory;
  final Future<Directory> Function() getApplicationDocumentsDirectory;

  static final FileSavePlatformAdapter system = FileSavePlatformAdapter(
    isDesktop: () => Platform.isWindows || Platform.isLinux || Platform.isMacOS,
    isAndroid: () => Platform.isAndroid,
    supportsSaveFileFromStream: () => FilePicker.supportsSaveFileFromStream,
    saveFile: ({
      required String fileName,
      required Uint8List bytes,
      required String mimeType,
      String? initialDirectory,
    }) => FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      initialDirectory: initialDirectory,
    ),
    saveFileFromStream: ({
      required String fileName,
      required Stream<Uint8List> data,
      required String mimeType,
      String? initialDirectory,
    }) => FilePicker.saveFileFromStream(
      fileName: fileName,
      data: data,
      mimeType: mimeType,
      initialDirectory: initialDirectory,
    ),
    getDownloadsDirectory: path_provider.getDownloadsDirectory,
    getApplicationDocumentsDirectory:
        path_provider.getApplicationDocumentsDirectory,
  );
}

@visibleForTesting
FileSavePlatformAdapter fileSavePlatformAdapter =
    FileSavePlatformAdapter.system;

const int _streamSaveChunkBytes = 2 * 1024 * 1024; // 2 MiB

Stream<Uint8List> _chunkUint8List(Uint8List data) async* {
  if (data.isEmpty) {
    yield Uint8List(0);
    return;
  }
  for (var offset = 0; offset < data.length; offset += _streamSaveChunkBytes) {
    final end = offset + _streamSaveChunkBytes < data.length
        ? offset + _streamSaveChunkBytes
        : data.length;
    yield Uint8List.sublistView(data, offset, end);
  }
}

/// 全五端统一保存导出文件。
///
/// 1. Android：通过系统 SAF（`FilePicker.saveFileFromStream`）分片流式保存，
///    用户可直接存至公共 `Download/`、`Documents/` 或网盘，卸载不丢失且大备份不 OOM；
/// 2. Windows / Linux / macOS：弹出系统原生「另存为」面板（默认定位公共 `Downloads`）；
/// 3. iOS：弹出系统「文件」保存面板；
/// 4. 仅在当前运行环境不支持系统保存面板（抛出 `UnsupportedError` / `MissingPluginException`）时，
///    才回退直写本地下载/文档目录；用户主动取消始终返回 `cancelled`。
Future<SaveExportResult> saveExportBytes({
  required String fileName,
  required List<int> bytes,
}) async {
  final adapter = fileSavePlatformAdapter;
  final safeFileName = sanitizeExportFileName(fileName);
  final data = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  final mimeType = mimeTypeForExportFileName(safeFileName);

  String? initialDirectory;
  if (adapter.isDesktop()) {
    try {
      final downloadsDir = await adapter.getDownloadsDirectory();
      if (downloadsDir != null && await downloadsDir.exists()) {
        initialDirectory = downloadsDir.path;
      }
    } catch (_) {
      initialDirectory = null;
    }
  }

  try {
    final Uri? uri;
    if (adapter.supportsSaveFileFromStream()) {
      uri = await adapter.saveFileFromStream(
        fileName: safeFileName,
        data: _chunkUint8List(data),
        mimeType: mimeType,
        initialDirectory: initialDirectory,
      );
    } else {
      uri = await adapter.saveFile(
        fileName: safeFileName,
        bytes: data,
        mimeType: mimeType,
        initialDirectory: initialDirectory,
      );
    }

    if (uri == null) {
      return const SaveExportResult(filePath: '', locationType: 'cancelled');
    }
    return SaveExportResult(
      filePath: _formatSavedUri(uri),
      locationType: 'saved',
    );
  } on UnsupportedError {
    if (adapter.isAndroid()) rethrow;
  } on MissingPluginException {
    if (adapter.isAndroid()) rethrow;
  }

  // 非 Android 环境且系统保存面板不可用时的最后兜底
  Directory? targetDir;
  String locationType = 'download';
  try {
    targetDir = await adapter.getDownloadsDirectory();
  } catch (_) {
    targetDir = null;
  }

  if (targetDir == null) {
    targetDir = await adapter.getApplicationDocumentsDirectory();
    locationType = 'app';
  }

  if (!await targetDir.exists()) {
    await targetDir.create(recursive: true);
  }

  final targetFile = File(p.join(targetDir.path, safeFileName));
  if (!await PathUtils.isPathWithinDirectory(targetFile.path, targetDir.path)) {
    throw FormatException('Unsafe export file name: $fileName');
  }
  await targetFile.writeAsBytes(data, flush: true);

  return SaveExportResult(
    filePath: targetFile.path,
    locationType: locationType,
  );
}

String _formatSavedUri(Uri uri) {
  if (uri.scheme == 'file') {
    try {
      return uri.toFilePath();
    } catch (_) {
      return uri.path;
    }
  }
  return uri.toString();
}

final RegExp _windowsReservedDeviceName = RegExp(
  r'^(?:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])$',
  caseSensitive: false,
);

/// 规范化导出文件名，拦截路径穿越、控制字符与 Windows 保留设备名。
@visibleForTesting
String sanitizeExportFileName(String rawName) {
  final normalized = rawName.replaceAll('\\', '/');
  var base = p.posix.basename(normalized).trim();
  base = base
      .replaceAll(RegExp(r'[\\/:*?"<>|\u0000-\u001F\u007F]'), '_')
      .replaceAll('..', '_')
      .replaceAll(RegExp(r'[. ]+$'), '')
      .trim();
  if (base.isEmpty || base == '.' || base == '..') {
    return 'lumenflow_export.bin';
  }
  final ext = p.posix.extension(base);
  var stem = p.posix.basenameWithoutExtension(base);
  if (_windowsReservedDeviceName.hasMatch(base.split('.').first)) {
    stem = '_$stem';
    base = '$stem$ext';
  }
  const maxFileNameLength = 200;
  if (base.length > maxFileNameLength) {
    final safeExt = ext.length <= 24 ? ext : '';
    final maxStem = maxFileNameLength - safeExt.length;
    stem = stem.substring(0, stem.length > maxStem ? maxStem : stem.length);
    stem = stem.replaceAll(RegExp(r'[. ]+$'), '');
    if (stem.isEmpty) stem = 'lumenflow_export';
    base = '$stem$safeExt';
  }
  return base;
}

/// 根据导出文件名推导 MIME 类型。
///
/// `.lumenflow` 刻意使用 `application/octet-stream` 而非 `application/zip`，
/// 避免 Android SAF（`ACTION_CREATE_DOCUMENT`）按 MIME 映射自动追加 `.zip` 扩展名。
@visibleForTesting
String mimeTypeForExportFileName(String fileName) {
  switch (p.extension(fileName).toLowerCase()) {
    case '.json':
      return 'application/json';
    case '.lumenflow':
      return 'application/octet-stream';
    case '.zip':
      return 'application/zip';
    case '.pdf':
      return 'application/pdf';
    case '.txt':
    case '.md':
    case '.mmd':
    case '.csv':
    case '.yaml':
    case '.yml':
    case '.toml':
    case '.dart':
    case '.py':
    case '.js':
    case '.jsx':
    case '.ts':
    case '.tsx':
    case '.java':
    case '.kt':
    case '.swift':
    case '.go':
    case '.rs':
    case '.c':
    case '.h':
    case '.cpp':
    case '.hpp':
    case '.cs':
    case '.rb':
    case '.php':
    case '.sh':
    case '.zsh':
    case '.ps1':
    case '.sql':
    case '.css':
    case '.scss':
      return 'text/plain';
    case '.html':
      return 'text/html';
    case '.xml':
      return 'application/xml';
    case '.svg':
      return 'image/svg+xml';
    case '.png':
      return 'image/png';
    case '.jpg':
    case '.jpeg':
      return 'image/jpeg';
    case '.webp':
      return 'image/webp';
    default:
      return 'application/octet-stream';
  }
}
