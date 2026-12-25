import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../contracts/ai_content_part.dart';
import '../contracts/ai_error.dart';
import '../contracts/ai_stream_event.dart';
import '../contracts/cancellation_token.dart';
import '../transport/http_stream_utils.dart';

/// ComfyUI 工作流模式。
enum ComfyUiWorkflowMode {
  standard('standard'),
  custom('custom');

  const ComfyUiWorkflowMode(this.id);

  final String id;

  static ComfyUiWorkflowMode fromId(String? id) {
    return id?.trim().toLowerCase() == 'custom' ? custom : standard;
  }
}

/// ComfyUI 图像生成配置。
class ComfyUiConfig {
  const ComfyUiConfig({
    this.baseUrl = defaultBaseUrl,
    this.mode = ComfyUiWorkflowMode.standard,
    this.checkpoint = '',
    this.negativePrompt = '',
    this.width = defaultWidth,
    this.height = defaultHeight,
    this.steps = defaultSteps,
    this.cfg = defaultCfg,
    this.samplerName = defaultSamplerName,
    this.scheduler = defaultScheduler,
    this.customWorkflowJson = '',
  });

  static const String defaultBaseUrl = 'http://127.0.0.1:8188';
  static const int defaultWidth = 1024;
  static const int defaultHeight = 1024;
  static const int defaultSteps = 20;
  static const double defaultCfg = 7.0;
  static const String defaultSamplerName = 'euler';
  static const String defaultScheduler = 'normal';

  static const ComfyUiConfig defaults = ComfyUiConfig();

  final String baseUrl;
  final ComfyUiWorkflowMode mode;
  final String checkpoint;
  final String negativePrompt;
  final int width;
  final int height;
  final int steps;
  final double cfg;
  final String samplerName;
  final String scheduler;
  final String customWorkflowJson;

  bool get hasValidBaseUrl => isValidBaseUrl(baseUrl);

  bool get isConfigured {
    if (!hasValidBaseUrl) return false;
    if (mode == ComfyUiWorkflowMode.custom) {
      return validateApiWorkflowJson(customWorkflowJson) == null;
    }
    return checkpoint.trim().isNotEmpty;
  }

  String get displayLabel {
    if (mode == ComfyUiWorkflowMode.custom) {
      return 'ComfyUI (Workflow)';
    }
    final ckpt = checkpoint.trim();
    return ckpt.isEmpty ? 'ComfyUI' : 'ComfyUI / $ckpt';
  }

  static bool isValidBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
  }

  /// 校验用户提供的自定义工作流是否为有效的 ComfyUI API 格式 JSON。
  /// 返回 null 表示合法；非空字符串为错误原因标识。
  static String? validateApiWorkflowJson(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'empty';
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map) return 'invalid_json';
      if (decoded.isEmpty) return 'empty';
      // ComfyUI 常规「保存」导出的 UI 图格式包含顶层 nodes 列表，无法直接提交给 /prompt。
      if (decoded['nodes'] is List && decoded['links'] is List) {
        return 'ui_format';
      }
      var hasValidNode = false;
      for (final value in decoded.values) {
        if (value is Map &&
            value['class_type'] is String &&
            (value['class_type'] as String).trim().isNotEmpty) {
          hasValidNode = true;
          break;
        }
      }
      return hasValidNode ? null : 'missing_nodes';
    } catch (_) {
      return 'invalid_json';
    }
  }

  ComfyUiConfig copyWith({
    String? baseUrl,
    ComfyUiWorkflowMode? mode,
    String? checkpoint,
    String? negativePrompt,
    int? width,
    int? height,
    int? steps,
    double? cfg,
    String? samplerName,
    String? scheduler,
    String? customWorkflowJson,
  }) {
    return ComfyUiConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      mode: mode ?? this.mode,
      checkpoint: checkpoint ?? this.checkpoint,
      negativePrompt: negativePrompt ?? this.negativePrompt,
      width: width ?? this.width,
      height: height ?? this.height,
      steps: steps ?? this.steps,
      cfg: cfg ?? this.cfg,
      samplerName: samplerName ?? this.samplerName,
      scheduler: scheduler ?? this.scheduler,
      customWorkflowJson: customWorkflowJson ?? this.customWorkflowJson,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'baseUrl': baseUrl.trim(),
      'mode': mode.id,
      'checkpoint': checkpoint.trim(),
      'negativePrompt': negativePrompt.trim(),
      'width': width,
      'height': height,
      'steps': steps,
      'cfg': cfg,
      'samplerName': samplerName.trim().isEmpty
          ? defaultSamplerName
          : samplerName.trim(),
      'scheduler': scheduler.trim().isEmpty
          ? defaultScheduler
          : scheduler.trim(),
      'customWorkflowJson': customWorkflowJson,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  factory ComfyUiConfig.fromJson(Map<String, dynamic> json) {
    int parseInt(Object? raw, int fallback, int min, int max) {
      final value = raw is num
          ? raw.round()
          : int.tryParse(raw?.toString() ?? '');
      if (value == null) return fallback;
      return value.clamp(min, max);
    }

    double parseDouble(Object? raw, double fallback, double min, double max) {
      final value = raw is num
          ? raw.toDouble()
          : double.tryParse(raw?.toString() ?? '');
      if (value == null || !value.isFinite) return fallback;
      return value.clamp(min, max);
    }

    return ComfyUiConfig(
      baseUrl: (json['baseUrl']?.toString().trim().isNotEmpty ?? false)
          ? json['baseUrl'].toString().trim()
          : defaultBaseUrl,
      mode: ComfyUiWorkflowMode.fromId(json['mode']?.toString()),
      checkpoint: json['checkpoint']?.toString().trim() ?? '',
      negativePrompt: json['negativePrompt']?.toString().trim() ?? '',
      width: parseInt(json['width'], defaultWidth, 256, 4096),
      height: parseInt(json['height'], defaultHeight, 256, 4096),
      steps: parseInt(json['steps'], defaultSteps, 1, 150),
      cfg: parseDouble(json['cfg'], defaultCfg, 0.5, 30.0),
      samplerName: (json['samplerName']?.toString().trim().isNotEmpty ?? false)
          ? json['samplerName'].toString().trim()
          : defaultSamplerName,
      scheduler: (json['scheduler']?.toString().trim().isNotEmpty ?? false)
          ? json['scheduler'].toString().trim()
          : defaultScheduler,
      customWorkflowJson: json['customWorkflowJson']?.toString() ?? '',
    );
  }

  static ComfyUiConfig fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return defaults;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return ComfyUiConfig.fromJson(decoded.cast<String, dynamic>());
      }
    } catch (_) {
      // 损坏配置回退至默认值。
    }
    return defaults;
  }
}

/// ComfyUI 原生 HTTP API 客户端（支持拉取模型、参考图上传、工作流注入、轮询取图与中断渲染）。
class ComfyUiImageClient {
  ComfyUiImageClient({
    http.Client? client,
    this.pollInterval = const Duration(milliseconds: 600),
    this.generationTimeout = const Duration(minutes: 6),
    Random? random,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _random = random ?? Random.secure();

  final http.Client _client;
  final bool _ownsClient;
  final Duration pollInterval;
  final Duration generationTimeout;
  final Random _random;
  Future<void>? _pendingInterrupt;

  static const int _maxDownloadedImageBytes = 30 * 1024 * 1024;

  void close() {
    if (!_ownsClient) return;
    final pending = _pendingInterrupt;
    if (pending != null) {
      unawaited(pending.whenComplete(_client.close));
      return;
    }
    _client.close();
  }

  static Uri _resolveEndpoint(
    String baseUrl,
    String path, [
    Map<String, String>? queryParameters,
  ]) {
    final normalized = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final base = Uri.parse(normalized);
    final basePath = base.path.replaceAll(RegExp(r'/+$'), '');
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return base.replace(
      path: '$basePath$cleanPath',
      queryParameters: queryParameters,
    );
  }

  static const int _maxMetadataResponseBytes = 4 * 1024 * 1024;
  static final RegExp _safePromptIdPattern = RegExp(r'^[A-Za-z0-9._-]{1,128}$');

  Future<({int statusCode, Uint8List bytes, Map<String, String> headers})>
  _sendBounded({
    required String method,
    required Uri uri,
    Map<String, String> headers = const {},
    List<int>? bodyBytes,
    required Duration timeout,
    required int maxBytes,
  }) async {
    final req = http.Request(method, uri)..followRedirects = false;
    req.headers.addAll(headers);
    if (bodyBytes != null) {
      req.bodyBytes = bodyBytes;
    }
    final deadline = DateTime.now().add(timeout);
    final streamed = await _client.send(req).timeout(timeout);
    final declared = streamed.contentLength;
    if (declared != null && declared > maxBytes) {
      unawaited(
        streamed.stream.listen((_) {}, onError: (_) {}).cancel().catchError(
          (Object _) {},
        ),
      );
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'ComfyUI response exceeds size limit.',
      );
    }
    final builder = BytesBuilder(copy: false);
    final iterator = StreamIterator<List<int>>(streamed.stream);
    try {
      while (true) {
        final remaining = deadline.difference(DateTime.now());
        if (remaining <= Duration.zero) {
          throw const AIError(
            type: AIErrorType.timeout,
            message: 'ComfyUI response timed out.',
          );
        }
        final hasNext = await iterator.moveNext().timeout(remaining);
        if (!hasNext) break;
        final chunk = iterator.current;
        if (builder.length + chunk.length > maxBytes) {
          throw const AIError(
            type: AIErrorType.invalidResponse,
            message: 'ComfyUI response exceeds size limit.',
          );
        }
        builder.add(chunk);
      }
    } finally {
      unawaited(iterator.cancel().catchError((Object _) {}));
    }
    return (
      statusCode: streamed.statusCode,
      bytes: builder.takeBytes(),
      headers: streamed.headers,
    );
  }

  /// 获取 ComfyUI 已安装的 Checkpoint 模型列表（优先 /models/checkpoints，兼容回退 /object_info/CheckpointLoaderSimple）。
  Future<List<String>> fetchCheckpoints(
    String baseUrl, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    if (!ComfyUiConfig.isValidBaseUrl(baseUrl)) {
      throw const AIError(
        type: AIErrorType.unsupported,
        message: 'Invalid ComfyUI server URL.',
      );
    }

    // 1. 新版 ComfyUI 端点：GET /models/checkpoints
    try {
      final uri = _resolveEndpoint(baseUrl, '/models/checkpoints');
      final response = await _sendBounded(
        method: 'GET',
        uri: uri,
        timeout: timeout,
        maxBytes: _maxMetadataResponseBytes,
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bytes));
        if (decoded is List) {
          final models = decoded
              .map((e) => e?.toString().trim() ?? '')
              .where((e) => e.isNotEmpty)
              .toList(growable: false);
          return models;
        }
      }
    } catch (_) {
      // 回退至经典 /object_info 端点。
    }

    // 2. 经典端点：GET /object_info/CheckpointLoaderSimple
    final infoUri = _resolveEndpoint(
      baseUrl,
      '/object_info/CheckpointLoaderSimple',
    );
    final response = await _sendBounded(
      method: 'GET',
      uri: infoUri,
      timeout: timeout,
      maxBytes: _maxMetadataResponseBytes,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AIError(
        type: AIErrorType.network,
        statusCode: response.statusCode,
        message:
            'Failed to connect to ComfyUI (HTTP ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bytes));
    if (decoded is Map) {
      final loader = decoded['CheckpointLoaderSimple'];
      final input = loader is Map ? loader['input'] : null;
      final requiredMap = input is Map ? input['required'] : null;
      final ckptSpec = requiredMap is Map ? requiredMap['ckpt_name'] : null;
      if (ckptSpec is List && ckptSpec.isNotEmpty && ckptSpec.first is List) {
        return (ckptSpec.first as List)
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
      }
    }
    return const [];
  }

  /// 上传参考图至 ComfyUI input/ 目录（用于自定义工作流图生图）。
  Future<String> uploadReferenceImage(
    String baseUrl,
    AIMediaPart imagePart,
  ) async {
    if (!ComfyUiConfig.isValidBaseUrl(baseUrl)) {
      throw const AIError(
        type: AIErrorType.unsupported,
        message: 'Invalid ComfyUI server URL.',
      );
    }
    final uri = _resolveEndpoint(baseUrl, '/upload/image');
    final bytes = base64Decode(imagePart.base64Data);
    final ext = _extensionForMime(imagePart.mimeType);
    final filename =
        'lumenflow_ref_${DateTime.now().millisecondsSinceEpoch}.$ext';

    final request = http.MultipartRequest('POST', uri)
      ..followRedirects = false
      ..fields['overwrite'] = 'true'
      ..files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: filename,
          contentType: _parseMediaType(imagePart.mimeType),
        ),
      );

    final deadline = DateTime.now().add(const Duration(seconds: 30));
    final streamed = await _client.send(request).timeout(
      const Duration(seconds: 30),
    );
    final uploadBuilder = BytesBuilder(copy: false);
    final uploadIter = StreamIterator<List<int>>(streamed.stream);
    try {
      while (true) {
        final remaining = deadline.difference(DateTime.now());
        if (remaining <= Duration.zero) {
          throw const AIError(
            type: AIErrorType.timeout,
            message: 'ComfyUI image upload timed out.',
          );
        }
        final hasNext = await uploadIter.moveNext().timeout(remaining);
        if (!hasNext) break;
        final chunk = uploadIter.current;
        if (uploadBuilder.length + chunk.length > _maxMetadataResponseBytes) {
          throw const AIError(
            type: AIErrorType.invalidResponse,
            message: 'ComfyUI upload response exceeds size limit.',
          );
        }
        uploadBuilder.add(chunk);
      }
    } finally {
      unawaited(uploadIter.cancel().catchError((Object _) {}));
    }
    final body = utf8.decode(uploadBuilder.takeBytes(), allowMalformed: true);
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw AIError(
        type: AIErrorType.network,
        statusCode: streamed.statusCode,
        message: 'ComfyUI image upload failed (HTTP ${streamed.statusCode}).',
      );
    }
    final decoded = jsonDecode(body);
    if (decoded is Map) {
      final name = decoded['name']?.toString().trim() ?? '';
      final subfolder = decoded['subfolder']?.toString().trim() ?? '';
      if (name.isNotEmpty) {
        return subfolder.isNotEmpty ? '$subfolder/$name' : name;
      }
    }
    return filename;
  }

  /// 提交工作流、轮询完成状态并下载最终生成图片。
  Future<List<AIGeneratedImageEvent>> generateImages({
    required ComfyUiConfig config,
    required String prompt,
    String? negativePrompt,
    String? aspectRatio,
    List<AIMediaPart> referenceImages = const [],
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    if (!config.isConfigured) {
      throw const AIError(
        type: AIErrorType.unsupported,
        message:
            'ComfyUI is not fully configured. Please set a valid server URL and checkpoint or API workflow JSON.',
      );
    }

    String? uploadedImageName;
    if (config.mode == ComfyUiWorkflowMode.custom &&
        referenceImages.isNotEmpty &&
        _workflowAcceptsImage(config.customWorkflowJson)) {
      uploadedImageName = await uploadReferenceImage(
        config.baseUrl,
        referenceImages.first,
      );
      cancellationToken?.throwIfCancelled();
    }

    final seed = _nextSeed();
    final dims = computeDimensions(
      baseWidth: config.width,
      baseHeight: config.height,
      aspectRatio: aspectRatio,
    );
    final effectiveNegative = (negativePrompt != null &&
            negativePrompt.trim().isNotEmpty)
        ? negativePrompt.trim()
        : config.negativePrompt.trim();

    final workflow = buildWorkflowPayload(
      config: config,
      prompt: prompt,
      negativePrompt: effectiveNegative,
      seed: seed,
      width: dims.width,
      height: dims.height,
      explicitAspectRatio:
          aspectRatio != null && aspectRatio.trim().isNotEmpty,
      uploadedImageName: uploadedImageName,
    );

    final clientId =
        'lumenflow_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1 << 20)}';

    final promptUri = _resolveEndpoint(config.baseUrl, '/prompt');
    final submitResp = await _sendBounded(
      method: 'POST',
      uri: promptUri,
      headers: const {'Content-Type': 'application/json'},
      bodyBytes: utf8.encode(
        jsonEncode(<String, Object>{
          'prompt': workflow,
          'client_id': clientId,
        }),
      ),
      timeout: const Duration(seconds: 30),
      maxBytes: _maxMetadataResponseBytes,
    );

    final submitText = utf8.decode(submitResp.bytes, allowMalformed: true);
    if (submitResp.statusCode < 200 || submitResp.statusCode >= 300) {
      throw AIError(
        type: AIErrorType.server,
        statusCode: submitResp.statusCode,
        message: _extractComfyError(submitText, submitResp.statusCode),
      );
    }

    final submitJson = jsonDecode(submitText);
    if (submitJson is! Map) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Unexpected response from ComfyUI /prompt endpoint.',
      );
    }

    final nodeErrors = submitJson['node_errors'];
    if (nodeErrors is Map && nodeErrors.isNotEmpty) {
      throw AIError(
        type: AIErrorType.invalidResponse,
        message: 'ComfyUI workflow validation error: ${jsonEncode(nodeErrors)}',
      );
    }

    final promptId = submitJson['prompt_id']?.toString().trim() ?? '';
    if (promptId.isEmpty || !_safePromptIdPattern.hasMatch(promptId)) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'ComfyUI returned an invalid prompt_id.',
      );
    }

    // 取消时主动调用 ComfyUI /interrupt 停止当前渲染任务；
    // 记录 _pendingInterrupt，确保 close() 在 /interrupt 完成后再关闭主客户端，避免中途被截断。
    var interrupted = false;
    void triggerInterrupt() {
      if (interrupted) return;
      interrupted = true;
      final interruptFuture = () async {
        try {
          final req = http.Request(
            'POST',
            _resolveEndpoint(config.baseUrl, '/interrupt'),
          )..followRedirects = false;
          final resp = await _client
              .send(req)
              .timeout(const Duration(seconds: 3));
          await resp.stream.listen((_) {}, onError: (_) {}).cancel();
        } catch (_) {}
      }();
      _pendingInterrupt = interruptFuture;
      unawaited(
        interruptFuture.whenComplete(() {
          if (identical(_pendingInterrupt, interruptFuture)) {
            _pendingInterrupt = null;
          }
        }),
      );
    }

    final unsubscribe = cancellationToken?.addListener(triggerInterrupt);
    try {
      final historyEntry = await _pollHistoryUntilComplete(
        baseUrl: config.baseUrl,
        promptId: promptId,
        cancellationToken: cancellationToken,
      );

      final imageRefs = _extractOutputImageRefs(historyEntry);
      if (imageRefs.isEmpty) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message:
              'ComfyUI finished executing the workflow but produced no output images.',
        );
      }

      final events = <AIGeneratedImageEvent>[];
      for (final ref in imageRefs) {
        cancellationToken?.throwIfCancelled();
        if (!_isSafeComfyImageRef(ref.filename, ref.subfolder, ref.type)) {
          continue;
        }
        final viewUri = _resolveEndpoint(
          config.baseUrl,
          '/view',
          <String, String>{
            'filename': ref.filename,
            'subfolder': ref.subfolder,
            'type': ref.type,
          },
        );
        final imgResp = await _sendBounded(
          method: 'GET',
          uri: viewUri,
          timeout: const Duration(seconds: 60),
          maxBytes: _maxDownloadedImageBytes,
        );
        if (imgResp.statusCode < 200 || imgResp.statusCode >= 300) {
          continue;
        }
        final bytes = imgResp.bytes;
        if (bytes.isEmpty || bytes.length > _maxDownloadedImageBytes) {
          continue;
        }
        final mime = _detectImageMime(
          bytes,
          contentTypeHeader: imgResp.headers['content-type'],
          filename: ref.filename,
        );
        if (mime == null) continue;
        events.add(
          AIGeneratedImageEvent(
            base64Data: base64Encode(bytes),
            mimeType: mime,
          ),
        );
      }

      return events;
    } finally {
      unsubscribe?.call();
    }
  }

  Future<Map<String, dynamic>> _pollHistoryUntilComplete({
    required String baseUrl,
    required String promptId,
    CancellationToken? cancellationToken,
  }) async {
    final deadline = DateTime.now().add(generationTimeout);
    final historyUri = _resolveEndpoint(
      baseUrl,
      '/history/${Uri.encodeComponent(promptId)}',
    );

    while (true) {
      cancellationToken?.throwIfCancelled();
      if (DateTime.now().isAfter(deadline)) {
        throw const AIError(
          type: AIErrorType.timeout,
          message: 'ComfyUI image generation timed out.',
        );
      }

      try {
        final resp = await _sendBounded(
          method: 'GET',
          uri: historyUri,
          timeout: const Duration(seconds: 10),
          maxBytes: _maxMetadataResponseBytes,
        );
        if (resp.statusCode == 200) {
          final decoded = jsonDecode(
            utf8.decode(resp.bytes, allowMalformed: true),
          );
          if (decoded is Map && decoded[promptId] is Map) {
            final entry = (decoded[promptId] as Map).cast<String, dynamic>();
            final status = entry['status'];
            if (status is Map) {
              final statusStr = status['status_str']?.toString().toLowerCase();
              if (statusStr == 'error') {
                throw AIError(
                  type: AIErrorType.server,
                  message: _extractExecutionError(status),
                );
              }
              final completed = status['completed'] == true;
              final outputs = entry['outputs'];
              if (completed ||
                  statusStr == 'success' ||
                  (outputs is Map && outputs.isNotEmpty)) {
                return entry;
              }
            } else if (entry['outputs'] is Map &&
                (entry['outputs'] as Map).isNotEmpty) {
              return entry;
            }
          }
        }
      } on AIError {
        rethrow;
      } catch (_) {
        // 瞬时轮询网络抖动忽略并继续重试直至超时或取消。
      }

      await raceWithCancellation(
        Future<void>.delayed(pollInterval),
        cancellationToken,
      );
    }
  }

  int _nextSeed() {
    // 48-bit 正整数种子，兼容 JS/JSON 双精度与 ComfyUI 各类采样器。
    final high = _random.nextInt(1 << 20);
    final low = _random.nextInt(1 << 28);
    return (high << 28) | low;
  }

  /// 按基础分辨率面积与宽高比换算为 64 像素对齐的尺寸。
  static ({int width, int height}) computeDimensions({
    required int baseWidth,
    required int baseHeight,
    String? aspectRatio,
  }) {
    final w = baseWidth.clamp(256, 4096);
    final h = baseHeight.clamp(256, 4096);
    if (aspectRatio == null || aspectRatio.trim().isEmpty) {
      return (width: _roundTo64(w), height: _roundTo64(h));
    }

    double? targetRatio;
    switch (aspectRatio.trim()) {
      case '1:1':
        targetRatio = 1.0;
        break;
      case '16:9':
        targetRatio = 16.0 / 9.0;
        break;
      case '9:16':
        targetRatio = 9.0 / 16.0;
        break;
      case '4:3':
        targetRatio = 4.0 / 3.0;
        break;
      case '3:4':
        targetRatio = 3.0 / 4.0;
        break;
    }
    if (targetRatio == null) {
      return (width: _roundTo64(w), height: _roundTo64(h));
    }

    final area = w * h;
    final newW = _roundTo64(sqrt(area * targetRatio).round());
    final newH = _roundTo64(sqrt(area / targetRatio).round());
    return (width: newW.clamp(256, 4096), height: newH.clamp(256, 4096));
  }

  static int _roundTo64(int value) {
    final rounded = ((value + 32) ~/ 64) * 64;
    return rounded < 64 ? 64 : rounded;
  }

  /// 构建最终提交给 ComfyUI /prompt 的 API 格式工作流 Map。
  static Map<String, dynamic> buildWorkflowPayload({
    required ComfyUiConfig config,
    required String prompt,
    required String negativePrompt,
    required int seed,
    required int width,
    required int height,
    bool explicitAspectRatio = false,
    String? uploadedImageName,
  }) {
    if (config.mode == ComfyUiWorkflowMode.standard) {
      return <String, dynamic>{
        '4': {
          'class_type': 'CheckpointLoaderSimple',
          'inputs': {'ckpt_name': config.checkpoint.trim()},
        },
        '5': {
          'class_type': 'EmptyLatentImage',
          'inputs': {'width': width, 'height': height, 'batch_size': 1},
        },
        '6': {
          'class_type': 'CLIPTextEncode',
          'inputs': {
            'text': prompt,
            'clip': ['4', 1],
          },
        },
        '7': {
          'class_type': 'CLIPTextEncode',
          'inputs': {
            'text': negativePrompt,
            'clip': ['4', 1],
          },
        },
        '3': {
          'class_type': 'KSampler',
          'inputs': {
            'seed': seed,
            'steps': config.steps,
            'cfg': config.cfg,
            'sampler_name': config.samplerName,
            'scheduler': config.scheduler,
            'denoise': 1.0,
            'model': ['4', 0],
            'positive': ['6', 0],
            'negative': ['7', 0],
            'latent_image': ['5', 0],
          },
        },
        '8': {
          'class_type': 'VAEDecode',
          'inputs': {
            'samples': ['3', 0],
            'vae': ['4', 2],
          },
        },
        '9': {
          'class_type': 'SaveImage',
          'inputs': {
            'filename_prefix': 'LumenFlow',
            'images': ['8', 0],
          },
        },
      };
    }

    // 自定义 API 工作流模式
    final decoded = jsonDecode(config.customWorkflowJson);
    if (decoded is! Map) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Invalid ComfyUI custom workflow JSON.',
      );
    }
    final workflow = _deepCopyMap(decoded.cast<String, dynamic>());

    var replacedPrompt = false;
    var replacedNegative = false;
    var replacedSeed = false;
    var replacedDimensions = false;
    var replacedImage = false;

    dynamic replacePlaceholders(dynamic node) {
      if (node is Map) {
        final result = <String, dynamic>{};
        node.forEach((key, value) {
          result[key.toString()] = replacePlaceholders(value);
        });
        return result;
      }
      if (node is List) {
        return node.map(replacePlaceholders).toList();
      }
      if (node is String) {
        final trimmed = node.trim();
        if (trimmed == '{{seed}}') {
          replacedSeed = true;
          return seed;
        }
        if (trimmed == '{{width}}') {
          replacedDimensions = true;
          return width;
        }
        if (trimmed == '{{height}}') {
          replacedDimensions = true;
          return height;
        }
        // 单次扫描替换所有占位符，防止 prompt 中字面量 {{image}} / {{negative_prompt}} 触发链式展开。
        final placeholderPattern = RegExp(
          r'\{\{(prompt|negative_prompt|seed|width|height|image)\}\}',
        );
        return node.replaceAllMapped(placeholderPattern, (match) {
          switch (match.group(1)) {
            case 'prompt':
              replacedPrompt = true;
              return prompt;
            case 'negative_prompt':
              replacedNegative = true;
              return negativePrompt;
            case 'seed':
              replacedSeed = true;
              return '$seed';
            case 'width':
              replacedDimensions = true;
              return '$width';
            case 'height':
              replacedDimensions = true;
              return '$height';
            case 'image':
              if (uploadedImageName != null) {
                replacedImage = true;
                return uploadedImageName;
              }
              return match.group(0)!;
            default:
              return match.group(0)!;
          }
        });
      }
      return node;
    }

    final hydrated = (replacePlaceholders(workflow) as Map)
        .cast<String, dynamic>();

    // 若用户未手动填写占位符，则自动识别常见采样器/提示词/种子/图生图节点进行注入。
    if (!replacedPrompt || !replacedNegative) {
      _autoInjectPrompts(
        hydrated,
        prompt: prompt,
        negativePrompt: negativePrompt,
        injectPositive: !replacedPrompt,
        injectNegative: !replacedNegative && negativePrompt.isNotEmpty,
      );
    }
    if (!replacedSeed) {
      _autoInjectSeed(hydrated, seed);
    }
    if (!replacedDimensions && explicitAspectRatio) {
      _autoInjectDimensions(hydrated, width: width, height: height);
    }
    if (!replacedImage && uploadedImageName != null) {
      _autoInjectLoadImage(hydrated, uploadedImageName);
    }

    return hydrated;
  }

  static bool _workflowAcceptsImage(String rawJson) {
    if (rawJson.contains('{{image}}')) return true;
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map) return false;
      for (final value in decoded.values) {
        if (value is Map &&
            (value['class_type']?.toString() ?? '') == 'LoadImage') {
          return true;
        }
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  static void _autoInjectPrompts(
    Map<String, dynamic> workflow, {
    required String prompt,
    required String negativePrompt,
    required bool injectPositive,
    required bool injectNegative,
  }) {
    String? positiveNodeId;
    String? negativeNodeId;

    // 1. 优先从采样器节点追踪 positive / negative / guider 引用链
    for (final entry in workflow.entries) {
      final node = entry.value;
      if (node is! Map) continue;
      final classType = (node['class_type']?.toString() ?? '').toLowerCase();
      final inputs = node['inputs'];
      if (inputs is! Map) continue;

      if (classType.contains('sampler') || classType.contains('guider')) {
        positiveNodeId ??=
            _traceTextNodeId(workflow, inputs['positive']) ??
            _traceTextNodeId(workflow, inputs['conditioning']) ??
            _traceTextNodeId(workflow, inputs['guider']);
        negativeNodeId ??= _traceTextNodeId(workflow, inputs['negative']);
      }
    }

    // 2. 若未能经由采样器定位，则回退查找首个文本编码节点
    if (positiveNodeId == null) {
      for (final entry in workflow.entries) {
        final node = entry.value;
        if (node is! Map) continue;
        if (_isTextPromptNode(node)) {
          positiveNodeId = entry.key;
          break;
        }
      }
    }

    if (injectPositive && positiveNodeId != null) {
      final node = workflow[positiveNodeId];
      if (node is Map) _writePromptToNode(node, prompt);
    }
    if (injectNegative &&
        negativeNodeId != null &&
        negativeNodeId != positiveNodeId) {
      final node = workflow[negativeNodeId];
      if (node is Map) _writePromptToNode(node, negativePrompt);
    }
  }

  static String? _traceTextNodeId(
    Map<String, dynamic> workflow,
    dynamic ref, {
    Set<String>? visited,
  }) {
    if (ref is! List || ref.isEmpty) return null;
    final targetId = ref.first?.toString();
    if (targetId == null || targetId.isEmpty) return null;
    final seen = visited ?? <String>{};
    if (!seen.add(targetId)) return null;

    final node = workflow[targetId];
    if (node is! Map) return null;
    if (_isTextPromptNode(node)) return targetId;

    final inputs = node['inputs'];
    if (inputs is! Map) return null;
    for (final key in const [
      'conditioning',
      'positive',
      'conditioning_1',
      'prompt',
      'text',
    ]) {
      final nested = _traceTextNodeId(workflow, inputs[key], visited: seen);
      if (nested != null) return nested;
    }
    return null;
  }

  static bool _isTextPromptNode(Map<dynamic, dynamic> node) {
    final classType = (node['class_type']?.toString() ?? '').toLowerCase();
    final inputs = node['inputs'];
    if (inputs is! Map) return false;
    if (classType.contains('cliptextencode') ||
        classType.contains('textencode') ||
        classType.contains('prompt')) {
      return inputs['text'] is String ||
          inputs['prompt'] is String ||
          inputs['t5xxl'] is String ||
          inputs['clip_l'] is String;
    }
    return false;
  }

  static void _writePromptToNode(Map<dynamic, dynamic> node, String text) {
    final inputs = node['inputs'];
    if (inputs is! Map) return;
    if (inputs['text'] is String) {
      inputs['text'] = text;
      return;
    }
    if (inputs['prompt'] is String) {
      inputs['prompt'] = text;
      return;
    }
    var wroteFlux = false;
    if (inputs['t5xxl'] is String) {
      inputs['t5xxl'] = text;
      wroteFlux = true;
    }
    if (inputs['clip_l'] is String) {
      inputs['clip_l'] = text;
      wroteFlux = true;
    }
    if (!wroteFlux) {
      inputs['text'] = text;
    }
  }

  static void _autoInjectSeed(Map<String, dynamic> workflow, int seed) {
    for (final value in workflow.values) {
      if (value is! Map) continue;
      final inputs = value['inputs'];
      if (inputs is! Map) continue;
      if (inputs['seed'] is num) {
        inputs['seed'] = seed;
      }
      if (inputs['noise_seed'] is num) {
        inputs['noise_seed'] = seed;
      }
    }
  }

  static void _autoInjectDimensions(
    Map<String, dynamic> workflow, {
    required int width,
    required int height,
  }) {
    for (final value in workflow.values) {
      if (value is! Map) continue;
      final classType = (value['class_type']?.toString() ?? '').toLowerCase();
      if (!classType.contains('emptylatent') &&
          !classType.contains('emptysd3latent') &&
          !classType.contains('emptyflux')) {
        continue;
      }
      final inputs = value['inputs'];
      if (inputs is Map && inputs['width'] is num && inputs['height'] is num) {
        inputs['width'] = width;
        inputs['height'] = height;
      }
    }
  }

  static void _autoInjectLoadImage(
    Map<String, dynamic> workflow,
    String uploadedImageName,
  ) {
    for (final value in workflow.values) {
      if (value is! Map) continue;
      if ((value['class_type']?.toString() ?? '') == 'LoadImage') {
        final inputs = value['inputs'];
        if (inputs is Map) {
          inputs['image'] = uploadedImageName;
          return;
        }
      }
    }
  }

  static List<({String filename, String subfolder, String type})>
  _extractOutputImageRefs(Map<String, dynamic> historyEntry) {
    final outputs = historyEntry['outputs'];
    if (outputs is! Map) return const [];

    final saved = <({String filename, String subfolder, String type})>[];
    final preview = <({String filename, String subfolder, String type})>[];

    for (final nodeOut in outputs.values) {
      if (nodeOut is! Map) continue;
      final images = nodeOut['images'];
      if (images is! List) continue;
      for (final img in images) {
        if (img is! Map) continue;
        final filename = img['filename']?.toString().trim() ?? '';
        if (filename.isEmpty) continue;
        final subfolder = img['subfolder']?.toString().trim() ?? '';
        final type = (img['type']?.toString().trim().isNotEmpty ?? false)
            ? img['type'].toString().trim()
            : 'output';
        final item = (filename: filename, subfolder: subfolder, type: type);
        if (type == 'output') {
          saved.add(item);
        } else {
          preview.add(item);
        }
      }
    }

    return saved.isNotEmpty ? saved : preview;
  }

  static Map<String, dynamic> _deepCopyMap(Map<String, dynamic> source) {
    return (jsonDecode(jsonEncode(source)) as Map).cast<String, dynamic>();
  }

  static String _extractComfyError(String body, int statusCode) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        final error = decoded['error'];
        if (error is Map) {
          final msg = error['message']?.toString() ?? '';
          final details = error['details']?.toString() ?? '';
          if (msg.isNotEmpty) {
            return details.isNotEmpty ? '$msg ($details)' : msg;
          }
        } else if (error is String && error.isNotEmpty) {
          return error;
        }
      }
    } catch (_) {
      // Ignore parse failure.
    }
    return 'ComfyUI request failed (HTTP $statusCode).';
  }

  static String _extractExecutionError(Map<dynamic, dynamic> status) {
    final messages = status['messages'];
    if (messages is List) {
      for (final item in messages) {
        if (item is List && item.length >= 2 && item[0] == 'execution_error') {
          final detail = item[1];
          if (detail is Map) {
            final nodeType = detail['node_type']?.toString() ?? '';
            final excMsg = detail['exception_message']?.toString().trim() ?? '';
            if (excMsg.isNotEmpty) {
              return nodeType.isNotEmpty
                  ? 'ComfyUI node $nodeType error: $excMsg'
                  : 'ComfyUI execution error: $excMsg';
            }
          }
        }
      }
    }
    return 'ComfyUI workflow execution failed.';
  }

  static String _extensionForMime(String mimeType) {
    final lower = mimeType.toLowerCase();
    if (lower.contains('jpeg') || lower.contains('jpg')) return 'jpg';
    if (lower.contains('webp')) return 'webp';
    return 'png';
  }

  static http.MediaType _parseMediaType(String mimeType) {
    final parts = mimeType.split('/');
    if (parts.length == 2 &&
        parts[0].trim().isNotEmpty &&
        parts[1].trim().isNotEmpty) {
      return http.MediaType(parts[0].trim(), parts[1].trim());
    }
    return http.MediaType('image', 'png');
  }

  static const Set<String> _allowedComfyImageTypes = <String>{
    'output',
    'temp',
    'input',
  };

  static bool _isSafeComfyImageRef(
    String filename,
    String subfolder,
    String type,
  ) {
    if (filename.isEmpty ||
        filename.contains('..') ||
        filename.contains('/') ||
        filename.contains('\\')) {
      return false;
    }
    if (subfolder.contains('..') || subfolder.contains('\\')) {
      return false;
    }
    if (type.isNotEmpty && !_allowedComfyImageTypes.contains(type)) {
      return false;
    }
    return true;
  }

  static String? _detectImageMime(
    Uint8List bytes, {
    String? contentTypeHeader,
    String? filename,
  }) {
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return 'image/png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    if (bytes.length >= 6 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38 &&
        (bytes[4] == 0x37 || bytes[4] == 0x39) &&
        bytes[5] == 0x61) {
      return 'image/gif';
    }
    // 严格要求栅格图片魔数匹配，禁止盲信 Content-Type（如 SVG）或文件扩展名。
    return null;
  }
}
