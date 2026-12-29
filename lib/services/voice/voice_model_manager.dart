import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../ai/contracts/cancellation_token.dart';
import '../../utils/path_utils.dart';
import 'sherpa_voice_runtime.dart';
import 'voice_model_catalog.dart';
import 'voice_ort_config.dart';
import 'voice_runtime_models.dart';

enum VoiceModelTransferPhase { downloading, extracting, verifying, completed }

class VoiceModelDownloadProgress {
  const VoiceModelDownloadProgress({
    required this.phase,
    required this.receivedBytes,
    this.totalBytes,
  });

  final VoiceModelTransferPhase phase;
  final int receivedBytes;
  final int? totalBytes;

  double? get fraction {
    final total = totalBytes;
    if (total == null || total <= 0) return null;
    return (receivedBytes / total).clamp(0.0, 1.0);
  }
}

class VoiceModelInstallStatus {
  const VoiceModelInstallStatus({
    required this.spec,
    required this.isInstalled,
    required this.directoryPath,
    this.diskBytes = 0,
    this.missingFiles = const <String>[],
  });

  final VoiceModelSpec spec;
  final bool isInstalled;
  final String directoryPath;
  final int diskBytes;
  final List<String> missingFiles;
}

class VoiceModelCancelledException implements Exception {
  const VoiceModelCancelledException();

  @override
  String toString() => 'Voice model download cancelled';
}

/// 模型文件完整性或传输校验失败（如 SHA-256 摘要不匹配、被劫持为 HTML 页或 Range 偏移异常）。
class VoiceModelIntegrityException implements Exception {
  const VoiceModelIntegrityException(
    this.message, {
    this.fileName,
    this.expectedDigests = const <String>{},
    this.actualDigest,
    this.uri,
  });

  final String message;
  final String? fileName;
  final Set<String> expectedDigests;
  final String? actualDigest;
  final Uri? uri;

  @override
  String toString() => 'VoiceModelIntegrityException: $message';
}

class _PartResumeMeta {
  const _PartResumeMeta({
    required this.url,
    this.etag,
    this.lastModified,
    this.totalBytes,
  });

  final String url;
  final String? etag;
  final String? lastModified;
  final int? totalBytes;

  /// RFC 9110 §13.1.5：`If-Range` 仅允许强 ETag（不能以 `W/` 开头）或 HTTP-date。
  String? get ifRangeHeaderValue {
    final tag = etag?.trim();
    if (tag != null && tag.isNotEmpty && !tag.startsWith('W/')) {
      return tag;
    }
    final modified = lastModified?.trim();
    if (modified != null && modified.isNotEmpty) {
      return modified;
    }
    return null;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'url': url,
    if (etag != null) 'etag': etag,
    if (lastModified != null) 'lastModified': lastModified,
    if (totalBytes != null) 'totalBytes': totalBytes,
  };

  static _PartResumeMeta? fromJson(Object? decoded) {
    if (decoded is! Map) return null;
    final url = decoded['url'];
    if (url is! String || url.isEmpty) return null;
    final etag = decoded['etag'];
    final lastModified = decoded['lastModified'];
    final totalBytes = decoded['totalBytes'];
    return _PartResumeMeta(
      url: url,
      etag: etag is String ? etag : null,
      lastModified: lastModified is String ? lastModified : null,
      totalBytes: totalBytes is int ? totalBytes : null,
    );
  }
}

class _ParsedContentRange {
  const _ParsedContentRange({
    required this.start,
    required this.end,
    this.total,
  });

  final int start;
  final int end;
  final int? total;
}

/// 本地语音模型下载、流式解压、手动导入、完整性校验与磁盘生命周期管理器。
///
/// 安全与稳定性保障：
/// 1. 下载直接流式写入 `.part` 临时文件，配套 `.part.meta.json` 与 `If-Range` / `Content-Range`
///    断点续传校验、HTML 误响应拦截与 `Content-Length` 截断检测；
/// 2. 官方模型源下载后在后台 Isolate 流式计算 SHA-256 摘要，校验失败自动清理坏包并回退下一镜像；
/// 3. `.tar.bz2` 采用 `BZip2Decoder.decodeLazy` + `TarDecoder.decodeStream` 在后台 Isolate
///    逐文件流式落盘（零中间 `.tar` 临时文件，杜绝移动端数百 MB 内存峰值）；
/// 4. 解压严格拦截符号链接、绝对路径、`..` 路径穿越、文件数量超限与解压炸弹；
/// 5. 先解压到隔离暂存目录并校验全部必需权重/目录齐全后再原子切换为正式目录。
class VoiceModelManager {
  VoiceModelManager._({
    Future<String> Function()? modelsRootDirProvider,
    SherpaVoiceRuntime? runtime,
    HttpClient Function()? httpClientFactory,
  }) : _modelsRootDirProvider =
           modelsRootDirProvider ?? PathUtils.getVoiceModelsDirPath,
       _runtime = runtime ?? SherpaVoiceRuntime.instance,
       _httpClientFactory = httpClientFactory ?? HttpClient.new;

  static final VoiceModelManager instance = VoiceModelManager._();

  @visibleForTesting
  factory VoiceModelManager.forTesting({
    required Future<String> Function() modelsRootDirProvider,
    SherpaVoiceRuntime? runtime,
    HttpClient Function()? httpClientFactory,
  }) {
    return VoiceModelManager._(
      modelsRootDirProvider: modelsRootDirProvider,
      runtime: runtime,
      httpClientFactory: httpClientFactory,
    );
  }

  static final RegExp _safeModelIdPattern = RegExp(r'^[a-z0-9][a-z0-9._-]{0,63}$');
  static const int _maxExtractedEntries = 2000;
  static const int _maxExtractedTotalBytes = 4 * 1024 * 1024 * 1024; // 4 GB

  final Future<String> Function() _modelsRootDirProvider;
  final SherpaVoiceRuntime _runtime;
  final HttpClient Function() _httpClientFactory;

  final Set<String> _inFlightModelIds = <String>{};
  final Map<String, CancellationToken> _activeTokens =
      <String, CancellationToken>{};

  /// 所有进行中下载/导入任务的实时进度快照（按 modelId 索引），供 UI 跨页面监听。
  final ValueNotifier<Map<String, VoiceModelDownloadProgress>>
  activeTransfersNotifier =
      ValueNotifier<Map<String, VoiceModelDownloadProgress>>(
        const <String, VoiceModelDownloadProgress>{},
      );

  bool isDownloading(String modelId) => _inFlightModelIds.contains(modelId);

  VoiceModelDownloadProgress? activeTransferFor(String modelId) =>
      activeTransfersNotifier.value[modelId];

  /// 取消指定模型正在进行的下载（保留 `.part` 以便断点续传）。
  void cancelDownload(String modelId) {
    _activeTokens[modelId]?.cancel();
  }

  void _publishTransferProgress(
    String modelId,
    VoiceModelDownloadProgress? progress,
  ) {
    final next = Map<String, VoiceModelDownloadProgress>.of(
      activeTransfersNotifier.value,
    );
    if (progress == null) {
      next.remove(modelId);
    } else {
      next[modelId] = progress;
    }
    activeTransfersNotifier.value = Map.unmodifiable(next);
  }

  static void _assertSafeModelId(String id) {
    if (!_safeModelIdPattern.hasMatch(id)) {
      throw ArgumentError.value(id, 'id', 'Invalid voice model id');
    }
  }

  Future<String> resolveModelDir(String modelId) async {
    _assertSafeModelId(modelId);
    final root = await _modelsRootDirProvider();
    return p.join(root, modelId);
  }

  /// 检查单个模型是否完整安装，并统计其磁盘占用。
  Future<VoiceModelInstallStatus> inspectModel(VoiceModelSpec spec) async {
    final modelDir = await resolveModelDir(spec.id);
    final missing = _findMissingSpecAssets(spec, modelDir);
    final isInstalled = missing.isEmpty;
    final diskBytes = isInstalled ? await _computeDirBytes(Directory(modelDir)) : 0;
    return VoiceModelInstallStatus(
      spec: spec,
      isInstalled: isInstalled,
      directoryPath: modelDir,
      diskBytes: diskBytes,
      missingFiles: missing,
    );
  }

  /// 检查目录中所有内置模型的安装状态。
  Future<List<VoiceModelInstallStatus>> inspectAllModels() async {
    final results = <VoiceModelInstallStatus>[];
    for (final spec in VoiceModelCatalog.all) {
      results.add(await inspectModel(spec));
    }
    return results;
  }

  /// 在后台 Isolate 中以恒定内存（256 KB 分块）流式计算文件的小写十六进制 SHA-256 摘要。
  static Future<String> computeFileSha256(File file) {
    return Isolate.run(() => _computeFileSha256Sync(file.path));
  }

  /// 从指定镜像源（或自定义 URL）流式下载、校验并安装模型。
  ///
  /// [verifySha256] 默认对官方目录下载自动启用（使用 [customUrl] 时默认关闭，除非显式传 `true`）。
  Future<VoiceModelInstallStatus> downloadModel(
    VoiceModelSpec spec, {
    VoiceDownloadSource source = VoiceDownloadSource.modelScope,
    String? customUrl,
    bool? verifySha256,
    void Function(VoiceModelDownloadProgress progress)? onProgress,
    CancellationToken? cancellationToken,
  }) async {
    _assertSafeModelId(spec.id);
    if (!_inFlightModelIds.add(spec.id)) {
      throw StateError('Model ${spec.id} is already being downloaded');
    }

    final rootDir = await _modelsRootDirProvider();
    final stagingRoot = Directory(
      p.join(rootDir, '.staging_${spec.id}_${DateTime.now().microsecondsSinceEpoch}'),
    );
    final partFile = File(p.join(rootDir, '.${spec.id}.download.part'));
    final effectiveToken = cancellationToken ?? CancellationToken();
    _activeTokens[spec.id] = effectiveToken;

    void reportProgress(VoiceModelDownloadProgress progress) {
      _publishTransferProgress(spec.id, progress);
      onProgress?.call(progress);
    }

    final hasCustomUrl = customUrl != null && customUrl.trim().isNotEmpty;
    final shouldVerifySha256 = verifySha256 ?? !hasCustomUrl;

    try {
      if (effectiveToken.isCancelled) {
        throw const VoiceModelCancelledException();
      }
      final candidateUrls = hasCustomUrl
          ? <String>[customUrl.trim()]
          : spec.downloadUrlsFor(source);

      final hasExtras = !hasCustomUrl && spec.extraFiles.isNotEmpty;
      final aggregateTotal = hasExtras ? spec.estimatedBytes : null;
      var completedFileBytes = 0;

      void reportPartProgress(VoiceModelDownloadProgress p) {
        if (!hasExtras || p.phase != VoiceModelTransferPhase.downloading) {
          reportProgress(p);
          return;
        }
        reportProgress(
          VoiceModelDownloadProgress(
            phase: VoiceModelTransferPhase.downloading,
            receivedBytes: completedFileBytes + p.receivedBytes,
            totalBytes: aggregateTotal,
          ),
        );
      }

      await _downloadWithMirrorFallback(
        candidateUrls: candidateUrls,
        partFile: partFile,
        displayFileName: spec.rawFileName ?? '${spec.id}.tar.bz2',
        expectedSha256s: shouldVerifySha256
            ? spec.sha256Digests
            : const <String>{},
        onProgress: reportPartProgress,
        cancellationToken: effectiveToken,
      );
      if (hasExtras && await partFile.exists()) {
        completedFileBytes += await partFile.length();
      }

      if (effectiveToken.isCancelled) {
        throw const VoiceModelCancelledException();
      }

      // 若该模型声明了配套附加文件（例如 Whisper 的 decoder/tokens 或 Matcha 的 vocos/lexicon），
      // 顺带流式下载、校验并合入同一模型文件夹。
      final extraPartFiles = <String, File>{};
      if (hasExtras) {
        for (final extra in spec.extraFiles) {
          if (effectiveToken.isCancelled) {
            throw const VoiceModelCancelledException();
          }
          final extraPart = File(
            p.join(rootDir, '.${spec.id}.${extra.fileName}.download.part'),
          );
          await _downloadWithMirrorFallback(
            candidateUrls: extra.downloadUrlsFor(source),
            partFile: extraPart,
            displayFileName: extra.fileName,
            expectedSha256s: shouldVerifySha256
                ? extra.sha256Digests
                : const <String>{},
            onProgress: reportPartProgress,
            cancellationToken: effectiveToken,
          );
          if (await extraPart.exists()) {
            completedFileBytes += await extraPart.length();
          }
          extraPartFiles[extra.fileName] = extraPart;
        }
      }

      reportProgress(
        const VoiceModelDownloadProgress(
          phase: VoiceModelTransferPhase.extracting,
          receivedBytes: 0,
        ),
      );

      await _installFromArchiveFile(
        spec: spec,
        archiveFile: partFile,
        rootDir: rootDir,
        stagingDir: stagingRoot,
        extraDownloadedFiles: extraPartFiles,
        onProgress: reportProgress,
      );

      // 安装成功后清理全部下载临时包与断点元数据
      await _deletePartAndMeta(partFile);
      for (final extraPart in extraPartFiles.values) {
        await _deletePartAndMeta(extraPart);
      }

      reportProgress(
        const VoiceModelDownloadProgress(
          phase: VoiceModelTransferPhase.completed,
          receivedBytes: 1,
          totalBytes: 1,
        ),
      );

      return await inspectModel(spec);
    } on VoiceModelCancelledException {
      // 保留 .part 与 .meta.json 以便下次点击支持带 If-Range 的安全断点续传
      rethrow;
    } on FormatException {
      // 归档损坏或内容缺失时清理 .part，避免下次重试继续复用坏包
      await _deletePartAndMeta(partFile);
      rethrow;
    } on VoiceModelIntegrityException {
      await _deletePartAndMeta(partFile);
      rethrow;
    } finally {
      _activeTokens.remove(spec.id);
      _inFlightModelIds.remove(spec.id);
      _publishTransferProgress(spec.id, null);
      if (await stagingRoot.exists()) {
        try {
          await stagingRoot.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  /// 从本地已下载的 `.tar.bz2` 归档或单个 `.onnx` 文件直接导入模型（无网络离线导入）。
  ///
  /// 传入 [verifySha256] 为 `true` 时会按目录固定摘要校验归档完整性。
  Future<VoiceModelInstallStatus> importLocalArchive(
    VoiceModelSpec spec,
    File archiveFile, {
    bool verifySha256 = false,
    void Function(VoiceModelDownloadProgress progress)? onProgress,
  }) async {
    _assertSafeModelId(spec.id);
    if (!await archiveFile.exists()) {
      throw FileSystemException('Archive file not found', archiveFile.path);
    }
    if (!_inFlightModelIds.add(spec.id)) {
      throw StateError('Model ${spec.id} is busy');
    }

    final rootDir = await _modelsRootDirProvider();
    final stagingRoot = Directory(
      p.join(rootDir, '.staging_${spec.id}_${DateTime.now().microsecondsSinceEpoch}'),
    );
    void reportProgress(VoiceModelDownloadProgress progress) {
      _publishTransferProgress(spec.id, progress);
      onProgress?.call(progress);
    }

    try {
      if (verifySha256 && spec.hasPinnedDigest) {
        await _verifyFileSha256(
          file: archiveFile,
          expectedDigests: spec.sha256Digests,
          fileName: p.basename(archiveFile.path),
          onProgress: reportProgress,
        );
      }
      reportProgress(
        const VoiceModelDownloadProgress(
          phase: VoiceModelTransferPhase.extracting,
          receivedBytes: 0,
        ),
      );
      await _installFromArchiveFile(
        spec: spec,
        archiveFile: archiveFile,
        rootDir: rootDir,
        stagingDir: stagingRoot,
        onProgress: reportProgress,
      );
      reportProgress(
        const VoiceModelDownloadProgress(
          phase: VoiceModelTransferPhase.completed,
          receivedBytes: 1,
          totalBytes: 1,
        ),
      );
      return await inspectModel(spec);
    } finally {
      _inFlightModelIds.remove(spec.id);
      _publishTransferProgress(spec.id, null);
      if (await stagingRoot.exists()) {
        try {
          await stagingRoot.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  /// 从本地已解压的文件夹导入模型。
  Future<VoiceModelInstallStatus> importLocalDirectory(
    VoiceModelSpec spec,
    Directory sourceDir,
  ) async {
    _assertSafeModelId(spec.id);
    if (!await sourceDir.exists()) {
      throw FileSystemException('Source directory not found', sourceDir.path);
    }
    if (!_inFlightModelIds.add(spec.id)) {
      throw StateError('Model ${spec.id} is busy');
    }

    final rootDir = await _modelsRootDirProvider();
    final stagingRoot = Directory(
      p.join(rootDir, '.staging_${spec.id}_${DateTime.now().microsecondsSinceEpoch}'),
    );
    try {
      final candidateRoot = await _resolveUnwrappedModelDir(sourceDir);
      final missing = _findMissingSpecAssets(spec, candidateRoot.path);
      if (missing.isNotEmpty) {
        throw FormatException(
          'Incomplete model directory for ${spec.id}: missing ${missing.join(', ')}',
        );
      }

      await stagingRoot.create(recursive: true);
      await _copyDirectorySafely(candidateRoot, stagingRoot);
      await _swapIntoFinalDir(spec: spec, rootDir: rootDir, readyDir: stagingRoot);
      return await inspectModel(spec);
    } finally {
      _inFlightModelIds.remove(spec.id);
      if (await stagingRoot.exists()) {
        try {
          await stagingRoot.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  /// 删除已安装的本地模型（若正在运行时中激活，先卸载释放原生文件句柄再删除）。
  Future<void> deleteModel(VoiceModelSpec spec) async {
    _assertSafeModelId(spec.id);
    final rootDir = await _modelsRootDirProvider();
    final targetPath = p.join(rootDir, spec.id);

    // 卸载正在使用该目录的原生句柄，防止 Windows 报文件占用无法删除
    switch (spec.role) {
      case VoiceModelRole.asr:
        if (_runtime.activeAsrConfig != null) {
          await _runtime.unloadAsrModel();
        }
      case VoiceModelRole.tts:
        if (_runtime.activeTtsConfig != null) {
          await _runtime.unloadTtsModel();
        }
      case VoiceModelRole.vad:
        if (_runtime.activeVadConfig != null) {
          await _runtime.unloadVadModel();
        }
    }

    if (!await PathUtils.isPathWithinDirectory(targetPath, rootDir)) {
      throw FormatException('Refusing to delete path outside voice_models: $targetPath');
    }
    final targetDir = Directory(targetPath);
    if (await targetDir.exists()) {
      await targetDir.delete(recursive: true);
    }
    final partFile = File(p.join(rootDir, '.${spec.id}.download.part'));
    await _deletePartAndMeta(partFile);
    for (final extra in spec.extraFiles) {
      final extraPart = File(
        p.join(rootDir, '.${spec.id}.${extra.fileName}.download.part'),
      );
      await _deletePartAndMeta(extraPart);
    }
  }

  /// 加载已安装的 ASR 模型到常驻 `SherpaVoiceRuntime`。
  Future<SherpaRuntimeInfo> activateAsrModel(
    VoiceModelSpec spec, {
    int? numThreads,
    String hotwords = '',
  }) async {
    final status = await inspectModel(spec);
    if (!status.isInstalled) {
      throw StateError(
        'ASR model ${spec.id} is not installed (missing: ${status.missingFiles.join(', ')})',
      );
    }
    return _runtime.loadAsrModel(
      spec.buildAsrConfig(
        status.directoryPath,
        numThreads: numThreads ?? VoiceOrtConfig.recommendedInferenceThreads(),
        hotwords: hotwords,
      ),
    );
  }

  /// 加载已安装的 TTS 模型到常驻 `SherpaVoiceRuntime`。
  Future<SherpaRuntimeInfo> activateTtsModel(
    VoiceModelSpec spec, {
    int? numThreads,
  }) async {
    final status = await inspectModel(spec);
    if (!status.isInstalled) {
      throw StateError(
        'TTS model ${spec.id} is not installed (missing: ${status.missingFiles.join(', ')})',
      );
    }
    return _runtime.loadTtsModel(
      spec.buildTtsConfig(
        status.directoryPath,
        numThreads: numThreads ?? VoiceOrtConfig.recommendedInferenceThreads(),
      ),
    );
  }

  /// 加载已安装的 VAD 模型到常驻 `SherpaVoiceRuntime`。
  Future<SherpaRuntimeInfo> activateVadModel(
    VoiceModelSpec spec, {
    double threshold = 0.5,
    double minSilenceDuration = 0.5,
  }) async {
    final status = await inspectModel(spec);
    if (!status.isInstalled) {
      throw StateError(
        'VAD model ${spec.id} is not installed (missing: ${status.missingFiles.join(', ')})',
      );
    }
    return _runtime.loadVadModel(
      spec.buildVadConfig(
        status.directoryPath,
        threshold: threshold,
        minSilenceDuration: minSilenceDuration,
      ),
    );
  }

  static File _metaFileFor(File partFile) => File('${partFile.path}.meta.json');

  static Future<_PartResumeMeta?> _readResumeMeta(File partFile) async {
    final metaFile = _metaFileFor(partFile);
    if (!await metaFile.exists()) return null;
    try {
      final raw = await metaFile.readAsString();
      return _PartResumeMeta.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  static Future<void> _writeResumeMeta(
    File partFile,
    _PartResumeMeta meta,
  ) async {
    try {
      await _metaFileFor(partFile).writeAsString(jsonEncode(meta.toJson()));
    } catch (_) {}
  }

  static Future<void> _deletePartAndMeta(File partFile) async {
    if (await partFile.exists()) {
      try {
        await partFile.delete();
      } catch (_) {}
    }
    final metaFile = _metaFileFor(partFile);
    if (await metaFile.exists()) {
      try {
        await metaFile.delete();
      } catch (_) {}
    }
  }

  static bool _expectsBinaryPayload({
    required String fileName,
    required Uri uri,
  }) {
    final lowerName = fileName.toLowerCase();
    final lowerPath = uri.path.toLowerCase();
    const binarySuffixes = <String>[
      '.onnx',
      '.tar.bz2',
      '.tbz2',
      '.bz2',
      '.tar',
      '.bin',
    ];
    return binarySuffixes.any(
      (ext) => lowerName.endsWith(ext) || lowerPath.endsWith(ext),
    );
  }

  Future<void> _verifyFileSha256({
    required File file,
    required Set<String> expectedDigests,
    required String fileName,
    Uri? uri,
    void Function(VoiceModelDownloadProgress progress)? onProgress,
  }) async {
    if (expectedDigests.isEmpty) return;

    onProgress?.call(
      const VoiceModelDownloadProgress(
        phase: VoiceModelTransferPhase.verifying,
        receivedBytes: 0,
      ),
    );

    final actualDigest = (await computeFileSha256(file)).toLowerCase();
    final normalizedExpected = expectedDigests
        .map((d) => d.trim().toLowerCase())
        .where((d) => d.isNotEmpty)
        .toSet();
    if (!normalizedExpected.contains(actualDigest)) {
      throw VoiceModelIntegrityException(
        'SHA-256 mismatch for $fileName (actual: $actualDigest)',
        fileName: fileName,
        expectedDigests: normalizedExpected,
        actualDigest: actualDigest,
        uri: uri,
      );
    }
  }

  // 内部下载、流式校验、解压与原子切换
  Future<void> _downloadWithMirrorFallback({
    required List<String> candidateUrls,
    required File partFile,
    required String displayFileName,
    Set<String> expectedSha256s = const <String>{},
    void Function(VoiceModelDownloadProgress progress)? onProgress,
    CancellationToken? cancellationToken,
  }) async {
    Object? lastError;
    StackTrace? lastStack;
    var downloaded = false;

    for (var i = 0; i < candidateUrls.length; i++) {
      if (cancellationToken?.isCancelled ?? false) {
        throw const VoiceModelCancelledException();
      }
      final uri = Uri.parse(candidateUrls[i]);
      if (uri.scheme != 'https' && uri.scheme != 'http') {
        throw FormatException('Unsupported download URL scheme: ${uri.scheme}');
      }

      if (i > 0) {
        await _deletePartAndMeta(partFile);
      }

      var retriedCleanForThisMirror = false;
      while (true) {
        final hadPreexistingPart =
            await partFile.exists() && await partFile.length() > 0;
        try {
          await _downloadToFile(
            uri: uri,
            targetFile: partFile,
            displayFileName: displayFileName,
            onProgress: onProgress,
            cancellationToken: cancellationToken,
          );
          if (cancellationToken?.isCancelled ?? false) {
            throw const VoiceModelCancelledException();
          }
          await _verifyFileSha256(
            file: partFile,
            expectedDigests: expectedSha256s,
            fileName: displayFileName,
            uri: uri,
            onProgress: onProgress,
          );
          downloaded = true;
          break;
        } on VoiceModelCancelledException {
          rethrow;
        } on VoiceModelIntegrityException catch (error, stack) {
          // 校验不通过必须立即清理损坏或被篡改的 .part 与元数据
          await _deletePartAndMeta(partFile);
          // 若本次是复用旧 .part 续传触发校验失败，先在当前镜像从 0 完整重下一次
          if (hadPreexistingPart && !retriedCleanForThisMirror) {
            retriedCleanForThisMirror = true;
            continue;
          }
          lastError = error;
          lastStack = stack;
          if (i + 1 >= candidateUrls.length) {
            rethrow;
          }
          break;
        } catch (error, stack) {
          lastError = error;
          lastStack = stack;
          if (i + 1 >= candidateUrls.length) {
            rethrow;
          }
          break;
        }
      }

      if (downloaded) {
        break;
      }
    }

    if (!downloaded && lastError != null) {
      Error.throwWithStackTrace(lastError, lastStack ?? StackTrace.current);
    }
  }

  Future<void> _downloadToFile({
    required Uri uri,
    required File targetFile,
    required String displayFileName,
    void Function(VoiceModelDownloadProgress progress)? onProgress,
    CancellationToken? cancellationToken,
    bool allowRangeRetry = true,
  }) async {
    await targetFile.parent.create(recursive: true);
    var existingBytes = 0;
    if (await targetFile.exists()) {
      existingBytes = await targetFile.length();
    }
    var resumeMeta = existingBytes > 0 ? await _readResumeMeta(targetFile) : null;
    if (existingBytes > 0 &&
        resumeMeta != null &&
        resumeMeta.url != uri.toString()) {
      // 防止跨镜像/跨 URL 拼接出损坏的混合文件
      await _deletePartAndMeta(targetFile);
      existingBytes = 0;
      resumeMeta = null;
    }

    final client = _httpClientFactory();
    client.connectionTimeout = const Duration(seconds: 30);
    client.idleTimeout = const Duration(seconds: 45);

    StreamSubscription<List<int>>? responseSub;
    IOSink? sink;
    Completer<void>? activeCompleter;
    final removeCancel = cancellationToken?.addListener(() {
      final c = activeCompleter;
      if (c != null && !c.isCompleted) {
        c.completeError(const VoiceModelCancelledException());
      }
      unawaited(responseSub?.cancel());
      client.close(force: true);
    });

    var shouldRestartWithoutRange = false;

    try {
      final request = await client.getUrl(uri);
      request.followRedirects = true;
      request.maxRedirects = 8;
      if (existingBytes > 0) {
        request.headers.set(HttpHeaders.rangeHeader, 'bytes=$existingBytes-');
        final ifRange = resumeMeta?.ifRangeHeaderValue;
        if (ifRange != null) {
          request.headers.set(HttpHeaders.ifRangeHeader, ifRange);
        }
      }
      final response = await request.close();

      if (cancellationToken?.isCancelled ?? false) {
        throw const VoiceModelCancelledException();
      }

      // 若之前 .part 已完整下载，服务端返回 416：核对 Content-Range 总大小一致才复用，
      // 否则说明本地 .part 过期或异常，清空后整包重下一次。
      if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable &&
          existingBytes > 0) {
        final contentRange =
            response.headers.value(HttpHeaders.contentRangeHeader);
        await response.drain<void>();
        final remoteTotal = _parseContentRangeTotal(contentRange);
        if (remoteTotal != null && remoteTotal == existingBytes) {
          onProgress?.call(
            VoiceModelDownloadProgress(
              phase: VoiceModelTransferPhase.downloading,
              receivedBytes: existingBytes,
              totalBytes: existingBytes,
            ),
          );
          return;
        }
        if (allowRangeRetry) {
          shouldRestartWithoutRange = true;
        } else {
          throw HttpException(
            'Download failed with HTTP ${response.statusCode}',
            uri: uri,
          );
        }
      } else {
        final isPartial = response.statusCode == HttpStatus.partialContent;
        if (!isPartial && response.statusCode != HttpStatus.ok) {
          await response.drain<void>();
          throw HttpException(
            'Download failed with HTTP ${response.statusCode}',
            uri: uri,
          );
        }

        // 拦截镜像站或代理返回 200 HTML 错误页冒充二进制权重/压缩包
        final mimeType = response.headers.contentType?.mimeType.toLowerCase();
        if (_expectsBinaryPayload(fileName: displayFileName, uri: uri) &&
            (mimeType == 'text/html' || mimeType == 'application/xhtml+xml')) {
          await response.drain<void>();
          throw VoiceModelIntegrityException(
            'Unexpected HTML response ($mimeType) while downloading $displayFileName',
            fileName: displayFileName,
            uri: uri,
          );
        }

        final contentLength = response.contentLength;
        int? totalBytes;

        if (isPartial) {
          final parsedRange = _parseContentRange(
            response.headers.value(HttpHeaders.contentRangeHeader),
          );
          final rangeStartMismatch =
              parsedRange == null || parsedRange.start != existingBytes;
          final rangeTotalMismatch =
              parsedRange?.total != null &&
              resumeMeta?.totalBytes != null &&
              parsedRange!.total != resumeMeta!.totalBytes;
          if (rangeStartMismatch || rangeTotalMismatch) {
            await response.drain<void>();
            if (allowRangeRetry) {
              shouldRestartWithoutRange = true;
            } else {
              throw VoiceModelIntegrityException(
                'Invalid Content-Range while resuming $displayFileName',
                fileName: displayFileName,
                uri: uri,
              );
            }
          } else {
            totalBytes = parsedRange.total ??
                (contentLength > 0 ? existingBytes + contentLength : null);
          }
        } else {
          totalBytes = contentLength >= 0 ? contentLength : null;
        }

        if (!shouldRestartWithoutRange) {
          final responseEtag = response.headers.value(HttpHeaders.etagHeader);
          final responseLastModified = response.headers.value(
            HttpHeaders.lastModifiedHeader,
          );
          await _writeResumeMeta(
            targetFile,
            _PartResumeMeta(
              url: uri.toString(),
              etag: responseEtag ?? (isPartial ? resumeMeta?.etag : null),
              lastModified: responseLastModified ??
                  (isPartial ? resumeMeta?.lastModified : null),
              totalBytes: totalBytes ??
                  (isPartial ? resumeMeta?.totalBytes : null),
            ),
          );

          var received = isPartial ? existingBytes : 0;

          sink = targetFile.openWrite(
            mode: isPartial ? FileMode.append : FileMode.writeOnly,
          );

          final completer = Completer<void>();
          activeCompleter = completer;
          var lastEmitMs = 0;
          var hasEmittedChunk = false;
          final sw = Stopwatch()..start();

          void emitProgress({bool force = false}) {
            if (onProgress == null) return;
            final nowMs = sw.elapsedMilliseconds;
            if (!force && nowMs - lastEmitMs < 80) return;
            lastEmitMs = nowMs;
            onProgress(
              VoiceModelDownloadProgress(
                phase: VoiceModelTransferPhase.downloading,
                receivedBytes: received,
                totalBytes: totalBytes,
              ),
            );
          }

          emitProgress(force: true);

          responseSub = response.listen(
            (chunk) {
              if (cancellationToken?.isCancelled ?? false) {
                if (!completer.isCompleted) {
                  completer.completeError(const VoiceModelCancelledException());
                }
                unawaited(responseSub?.cancel());
                return;
              }
              sink!.add(chunk);
              received += chunk.length;
              final isFirstChunk = !hasEmittedChunk && received > 0;
              if (isFirstChunk) hasEmittedChunk = true;
              emitProgress(force: isFirstChunk);
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!completer.isCompleted) {
                if (cancellationToken?.isCancelled ?? false) {
                  completer.completeError(const VoiceModelCancelledException());
                } else {
                  completer.completeError(error, stackTrace);
                }
              }
            },
            onDone: () {
              emitProgress(force: true);
              if (!completer.isCompleted) {
                completer.complete();
              }
            },
            cancelOnError: true,
          );

          await completer.future;
          await sink.flush();

          if (totalBytes != null && received != totalBytes) {
            throw HttpException(
              'Incomplete download for $displayFileName: expected $totalBytes bytes, received $received bytes',
              uri: uri,
            );
          }
        }
      }
    } catch (e) {
      if (cancellationToken?.isCancelled ?? false) {
        throw const VoiceModelCancelledException();
      }
      rethrow;
    } finally {
      removeCancel?.call();
      await responseSub?.cancel();
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {}
      }
      client.close(force: true);
    }

    if (shouldRestartWithoutRange) {
      await _deletePartAndMeta(targetFile);
      await _downloadToFile(
        uri: uri,
        targetFile: targetFile,
        displayFileName: displayFileName,
        onProgress: onProgress,
        cancellationToken: cancellationToken,
        allowRangeRetry: false,
      );
    }
  }

  static _ParsedContentRange? _parseContentRange(String? header) {
    if (header == null) return null;
    final match = RegExp(
      r'^bytes\s+(\d+)-(\d+)/(\d+|\*)$',
      caseSensitive: false,
    ).firstMatch(header.trim());
    if (match == null) return null;
    final start = int.tryParse(match.group(1)!);
    final end = int.tryParse(match.group(2)!);
    if (start == null || end == null || end < start) return null;
    final totalToken = match.group(3)!;
    final total = totalToken == '*' ? null : int.tryParse(totalToken);
    return _ParsedContentRange(start: start, end: end, total: total);
  }

  static int? _parseContentRangeTotal(String? header) {
    if (header == null) return null;
    final match = RegExp(r'/(\d+)$').firstMatch(header.trim());
    if (match == null) return null;
    return int.tryParse(match.group(1)!);
  }

  Future<void> _installFromArchiveFile({
    required VoiceModelSpec spec,
    required File archiveFile,
    required String rootDir,
    required Directory stagingDir,
    Map<String, File> extraDownloadedFiles = const <String, File>{},
    void Function(VoiceModelDownloadProgress progress)? onProgress,
  }) async {
    await stagingDir.create(recursive: true);

    final isTarBz2Input =
        spec.archiveFormat == VoiceArchiveFormat.tarBz2 ||
        archiveFile.path.toLowerCase().endsWith('.tar.bz2') ||
        archiveFile.path.toLowerCase().endsWith('.tbz2');

    if (!isTarBz2Input) {
      final destName = spec.rawFileName ?? p.basename(archiveFile.path);
      final destFile = File(p.join(stagingDir.path, destName));
      await archiveFile.copy(destFile.path);
      for (final entry in extraDownloadedFiles.entries) {
        final extraDest = File(p.join(stagingDir.path, entry.key));
        await entry.value.copy(extraDest.path);
      }
      onProgress?.call(
        const VoiceModelDownloadProgress(
          phase: VoiceModelTransferPhase.verifying,
          receivedBytes: 0,
        ),
      );
      final missing = _findMissingSpecAssets(spec, stagingDir.path);
      if (missing.isNotEmpty) {
        throw FormatException(
          'Downloaded file missing expected assets: ${missing.join(', ')}',
        );
      }
      await _swapIntoFinalDir(
        spec: spec,
        rootDir: rootDir,
        readyDir: stagingDir,
      );
      return;
    }

    // 桌面端优先使用系统原生 C/libbz2 的 tar 工具（比纯 Dart 解压快 20–50 倍），
    // 移动端或系统缺少 tar 时自动回退到后台 Isolate 纯 Dart 流式解压。
    final archivePath = archiveFile.path;
    final stagingPath = stagingDir.path;
    final usedNativeTar = await _tryExtractTarBz2WithNativeTar(
      archivePath: archivePath,
      destinationDirPath: stagingPath,
      maxEntries: _maxExtractedEntries,
      maxTotalBytes: _maxExtractedTotalBytes,
    );
    if (!usedNativeTar) {
      await Isolate.run(
        () => _extractTarBz2Safely(
          archivePath: archivePath,
          destinationDirPath: stagingPath,
          maxEntries: _maxExtractedEntries,
          maxTotalBytes: _maxExtractedTotalBytes,
        ),
      );
    }

    onProgress?.call(
      const VoiceModelDownloadProgress(
        phase: VoiceModelTransferPhase.verifying,
        receivedBytes: 0,
      ),
    );

    final unwrapped = await _resolveUnwrappedModelDir(stagingDir);
    for (final entry in extraDownloadedFiles.entries) {
      final destFile = File(p.join(unwrapped.path, entry.key));
      await entry.value.copy(destFile.path);
    }
    final missing = _findMissingSpecAssets(spec, unwrapped.path);
    if (missing.isNotEmpty) {
      throw FormatException(
        'Extracted archive for ${spec.id} is incomplete; missing: ${missing.join(', ')}',
      );
    }

    await _swapIntoFinalDir(
      spec: spec,
      rootDir: rootDir,
      readyDir: unwrapped,
    );
  }

  /// 若解压目录内仅包含单一顶层文件夹（如 `sherpa-onnx-qwen3-asr-.../`），自动剥离这一层。
  Future<Directory> _resolveUnwrappedModelDir(Directory dir) async {
    final children = (await dir.list(followLinks: false).toList())
        .where((e) => !p.basename(e.path).startsWith('.'))
        .toList();
    if (children.length == 1 && children.single is Directory) {
      return children.single as Directory;
    }
    return dir;
  }

  Future<void> _swapIntoFinalDir({
    required VoiceModelSpec spec,
    required String rootDir,
    required Directory readyDir,
  }) async {
    final finalPath = p.join(rootDir, spec.id);
    if (!await PathUtils.isPathWithinDirectory(finalPath, rootDir)) {
      throw FormatException('Unsafe final model path: $finalPath');
    }

    // 若之前已加载同角色模型，先卸载释放句柄以免 Windows 重命名失败
    switch (spec.role) {
      case VoiceModelRole.asr:
        if (_runtime.activeAsrConfig != null) {
          await _runtime.unloadAsrModel();
        }
      case VoiceModelRole.tts:
        if (_runtime.activeTtsConfig != null) {
          await _runtime.unloadTtsModel();
        }
      case VoiceModelRole.vad:
        if (_runtime.activeVadConfig != null) {
          await _runtime.unloadVadModel();
        }
    }

    final finalDir = Directory(finalPath);
    Directory? backupDir;
    if (await finalDir.exists()) {
      final backupPath = p.join(
        rootDir,
        '.backup_${spec.id}_${DateTime.now().microsecondsSinceEpoch}',
      );
      backupDir = await finalDir.rename(backupPath);
    }

    try {
      await readyDir.rename(finalPath);
    } catch (_) {
      // 若切换失败，恢复原已安装模型
      if (backupDir != null && await backupDir.exists()) {
        try {
          await backupDir.rename(finalPath);
        } catch (_) {}
      }
      rethrow;
    }

    if (backupDir != null && await backupDir.exists()) {
      try {
        await backupDir.delete(recursive: true);
      } catch (_) {}
    }
  }

  static List<String> _findMissingSpecAssets(
    VoiceModelSpec spec,
    String modelDir,
  ) {
    final missing = <String>[];
    for (final relFile in spec.requiredFiles) {
      final f = File(p.join(modelDir, relFile));
      if (!f.existsSync()) {
        missing.add(relFile);
      }
    }
    for (final relDir in spec.requiredDirs) {
      final d = Directory(p.join(modelDir, relDir));
      if (!d.existsSync()) {
        missing.add('$relDir/');
      }
    }
    return missing;
  }

  /// 桌面端尝试使用原生 `tar -xjf`（libbz2 C 实现，速度大幅领先纯 Dart BZip2Decoder），
  /// 解压完成后严格审计暂存目录（拦截符号链接、路径越界、条目数与解压炸弹）。
  /// 仅当系统未安装 `tar` 时返回 `false` 回退纯 Dart 解压；若归档非法则直接抛出 `FormatException`。
  static Future<bool> _tryExtractTarBz2WithNativeTar({
    required String archivePath,
    required String destinationDirPath,
    required int maxEntries,
    required int maxTotalBytes,
  }) async {
    if (!(Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
      return false;
    }

    final tarExecutable = Platform.isWindows ? 'tar.exe' : 'tar';
    final ProcessResult result;
    try {
      result = await Process.run(
        tarExecutable,
        <String>['-xjf', archivePath, '-C', destinationDirPath],
        runInShell: false,
      );
    } on ProcessException {
      return false;
    }

    if (result.exitCode != 0) {
      final errText = '${result.stderr}'.trim();
      throw FormatException(
        'Archive extraction failed (tar exit ${result.exitCode})'
        '${errText.isNotEmpty ? ': $errText' : ''}',
      );
    }

    await _auditExtractedDirectory(
      Directory(destinationDirPath),
      maxEntries: maxEntries,
      maxTotalBytes: maxTotalBytes,
    );
    return true;
  }

  static Future<void> _auditExtractedDirectory(
    Directory rootDir, {
    required int maxEntries,
    required int maxTotalBytes,
  }) async {
    final normalizedRoot = p.normalize(p.absolute(rootDir.path));
    var entryCount = 0;
    var totalBytes = 0;

    await for (final entity in rootDir.list(
      recursive: true,
      followLinks: false,
    )) {
      entryCount++;
      if (entryCount > maxEntries) {
        throw FormatException('Archive exceeds max entry limit ($maxEntries)');
      }
      if (await FileSystemEntity.isLink(entity.path)) {
        throw FormatException(
          'Refusing symbolic link in extracted model archive: ${entity.path}',
        );
      }
      final normalized = p.normalize(p.absolute(entity.path));
      if (!p.isWithin(normalizedRoot, normalized)) {
        throw FormatException(
          'Extracted path escapes staging directory: ${entity.path}',
        );
      }
      if (entity is File) {
        totalBytes += await entity.length();
        if (totalBytes > maxTotalBytes) {
          throw FormatException('Archive exceeds max uncompressed size limit');
        }
      }
    }
  }

  static Future<int> _computeDirBytes(Directory dir) async {
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } catch (_) {}
      }
    }
    return total;
  }

  static Future<void> _copyDirectorySafely(
    Directory source,
    Directory dest,
  ) async {
    await for (final entity in source.list(followLinks: false)) {
      if (await FileSystemEntity.isLink(entity.path)) continue;
      final name = p.basename(entity.path);
      if (entity is File) {
        await entity.copy(p.join(dest.path, name));
      } else if (entity is Directory) {
        final childDest = Directory(p.join(dest.path, name));
        await childDest.create(recursive: true);
        await _copyDirectorySafely(entity, childDest);
      }
    }
  }
}

/// 顶层函数供 `Isolate.run` 调用：以 256 KB 分块流式计算文件的小写十六进制 SHA-256 摘要。
String _computeFileSha256Sync(String filePath) {
  final sink = _DigestSink();
  final input = sha256.startChunkedConversion(sink);
  final raf = File(filePath).openSync(mode: FileMode.read);
  try {
    final buffer = Uint8List(256 * 1024);
    while (true) {
      final bytesRead = raf.readIntoSync(buffer);
      if (bytesRead <= 0) break;
      input.add(
        bytesRead == buffer.length
            ? buffer
            : Uint8List.sublistView(buffer, 0, bytesRead),
      );
    }
    input.close();
    final digest = sink.value;
    if (digest == null) {
      throw StateError('Failed to compute SHA-256 digest for $filePath');
    }
    return digest.toString().toLowerCase();
  } finally {
    raf.closeSync();
  }
}

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) {
    value = data;
  }

  @override
  void close() {}
}

/// 顶层函数供 `Isolate.run` 调用：低内存流式解压 `.tar.bz2`，严格拦截路径穿越与符号链接。
void _extractTarBz2Safely({
  required String archivePath,
  required String destinationDirPath,
  required int maxEntries,
  required int maxTotalBytes,
}) {
  final normalizedRoot = p.normalize(p.absolute(destinationDirPath));
  final input = InputFileStream(archivePath, bufferSize: 256 * 1024);
  var entryCount = 0;
  var totalBytes = 0;

  try {
    final lazyTar = BZip2Decoder().decodeLazy(input);
    TarDecoder().decodeStream(
      lazyTar,
      keepEntries: false,
      callback: (ArchiveFile entry) {
        entryCount++;
        if (entryCount > maxEntries) {
          throw FormatException('Archive exceeds max entry limit ($maxEntries)');
        }
        if (entry.isSymbolicLink) {
          throw FormatException(
            'Refusing symbolic link in model archive: ${entry.name}',
          );
        }

        final rawName = entry.name.replaceAll('\\', '/');
        if (rawName.isEmpty || rawName == '.' || rawName == './') {
          return;
        }
        if (rawName.startsWith('/') || RegExp(r'^[A-Za-z]:').hasMatch(rawName)) {
          throw FormatException('Absolute path in model archive: $rawName');
        }
        final segments = rawName
            .split('/')
            .where((s) => s.isNotEmpty && s != '.')
            .toList();
        if (segments.isEmpty) return;
        if (segments.any((s) => s == '..')) {
          throw FormatException('Path traversal in model archive: $rawName');
        }

        final targetPath = p.normalize(p.joinAll([normalizedRoot, ...segments]));
        if (!p.isWithin(normalizedRoot, targetPath)) {
          throw FormatException('Path escapes target directory: $rawName');
        }

        if (entry.isDirectory) {
          Directory(targetPath).createSync(recursive: true);
          return;
        }

        final declaredSize = entry.size;
        if (declaredSize > 0 && totalBytes + declaredSize > maxTotalBytes) {
          throw FormatException('Archive exceeds max uncompressed size limit');
        }

        final outFile = File(targetPath);
        outFile.parent.createSync(recursive: true);
        final output = OutputFileStream(
          outFile.path,
          bufferSize: 256 * 1024,
        );
        try {
          entry.writeContent(output);
        } finally {
          output.closeSync();
        }
        totalBytes += outFile.lengthSync();
        if (totalBytes > maxTotalBytes) {
          throw FormatException('Archive exceeds max uncompressed size limit');
        }
      },
    );
  } finally {
    input.closeSync();
  }
}
