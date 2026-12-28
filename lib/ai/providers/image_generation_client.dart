import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../models/token_usage.dart';
import '../contracts/ai_content_part.dart';
import '../contracts/ai_error.dart';
import '../contracts/ai_message.dart';
import '../contracts/ai_request.dart';
import '../contracts/ai_stream_event.dart';
import '../contracts/cancellation_token.dart';
import '../transport/http_stream_utils.dart';
import '../transport/ssrf_guard.dart';
import 'markdown_image_stream_extractor.dart' show detectRasterImageMimeType;

const int _maxGeneratedImageDownloadBytes = 25 * 1024 * 1024;
const Duration _defaultImageRequestTimeout = Duration(minutes: 4);

/// 识别 OpenAI 及兼容平台的专用生图模型（需调用 /images/generations 或 /images/edits）。
///
/// 自动兼容聚合中转站的供应商前缀（例如 OAI/gpt-image-1、openai/dall-e-3）。
bool isDedicatedOpenAiImageModel(String model) {
  final base = _extractBaseModelName(model);
  if (base.isEmpty) return false;
  return RegExp(
    r'^(gpt-image|dall-e|grok-2-image|grok-imagine-image|cogview|kolors|flux|sdxl|stable-diffusion|recraft|ideogram|qwen-image|wanx|seedream|jimeng)',
  ).hasMatch(base);
}

/// 识别 Google Imagen 专用生图模型（需调用 /models/{model}:predict）。
bool isGeminiImagenModel(String model) {
  final base = _extractBaseModelName(model);
  return base.startsWith('imagen-') || base == 'imagen';
}

/// 识别 Google Gemini 原生多模态生图模型（Interactions API 传入 response_modalities: ['text', 'image']）。
bool isGeminiNativeImageModel(String model) {
  final base = _extractBaseModelName(model);
  if (base.isEmpty || isGeminiImagenModel(base)) return false;
  return base.contains('-image') ||
      base.contains('image-generation') ||
      base.contains('nano-banana');
}

/// 判断给定模型名是否为任意已知的生图模型（含专用生图接口、Gemini 原生生图及中转站 Chat 生图模型）。
bool isKnownImageGenerationModel(String model) {
  final base = _extractBaseModelName(model);
  if (base.isEmpty) return false;
  return isDedicatedOpenAiImageModel(base) ||
      isGeminiImagenModel(base) ||
      isGeminiNativeImageModel(base) ||
      base.contains('gpt-4o-image') ||
      base.contains('sora_image') ||
      base.contains('sora-image') ||
      base.contains('midjourney') ||
      base.startsWith('mj_') ||
      base.startsWith('mj-');
}

String _stripModelPrefix(String model) {
  final trimmed = model.trim();
  if (trimmed.startsWith('models/')) {
    return trimmed.substring('models/'.length);
  }
  return trimmed;
}

String _extractBaseModelName(String model) {
  final stripped = _stripModelPrefix(model).toLowerCase();
  if (stripped.isEmpty) return '';
  final slash = stripped.lastIndexOf('/');
  return slash >= 0 ? stripped.substring(slash + 1) : stripped;
}

/// 解析 data:image/png;base64,... 形式的内联图片 URI。
({String base64Data, String mimeType})? parseImageDataUri(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final trimmed = raw.trim();
  if (!trimmed.startsWith('data:')) return null;
  final commaIndex = trimmed.indexOf(',');
  if (commaIndex <= 5) return null;
  final header = trimmed.substring(5, commaIndex).toLowerCase();
  if (!header.contains(';base64')) return null;
  final mime = header.split(';').first.trim();
  if (!mime.startsWith('image/')) return null;
  final data = trimmed.substring(commaIndex + 1).trim();
  if (data.isEmpty) return null;
  return (base64Data: data, mimeType: mime);
}

/// 根据 OpenAI output_format 字段推断图片 MIME 类型。
String mimeTypeFromOutputFormat(String? outputFormat, {String fallback = 'image/png'}) {
  final normalized = (outputFormat ?? '').trim().toLowerCase();
  switch (normalized) {
    case 'jpg':
    case 'jpeg':
      return 'image/jpeg';
    case 'webp':
      return 'image/webp';
    case 'png':
      return 'image/png';
    default:
      return fallback;
  }
}

/// 提取最近一条用户消息的文本提示词与附带的参考图片（用于图生图/图片编辑）。
({String prompt, List<AIMediaPart> referenceImages}) extractImagePromptAndRefs(
  List<AIMessage> messages,
) {
  for (var i = messages.length - 1; i >= 0; i--) {
    final msg = messages[i];
    if (msg.role != AIMessageRole.user) continue;
    final refs = <AIMediaPart>[];
    for (final part in msg.parts) {
      if (part is AIMediaPart &&
          part.mediaType == AIMediaType.image &&
          part.base64Data.isNotEmpty) {
        refs.add(part);
      }
    }
    final prompt = msg.content.trim();
    return (
      prompt: prompt.isNotEmpty ? prompt : 'Generate an image based on the reference.',
      referenceImages: refs,
    );
  }
  return (prompt: '', referenceImages: const <AIMediaPart>[]);
}

/// OpenAI 及兼容网关的 /images/generations 与 /images/edits 客户端。
class OpenAiImagesApiClient {
  OpenAiImagesApiClient({
    http.Client Function()? clientFactory,
    this.timeout = _defaultImageRequestTimeout,
  }) : _clientFactory = clientFactory ?? http.Client.new,
       _hasCustomClientFactory = clientFactory != null;

  final http.Client Function() _clientFactory;
  final bool _hasCustomClientFactory;
  final Duration timeout;

  static bool _isGptImageFamily(String model) {
    return _extractBaseModelName(model).startsWith('gpt-image');
  }

  static bool _supportsEdits(String model) {
    final base = _extractBaseModelName(model);
    return base.startsWith('gpt-image') || base == 'dall-e-2';
  }

  static Uri resolveImagesUri(String endpoint, {required bool isEdit}) {
    final raw = endpoint.trim();
    if (raw.isEmpty) {
      throw const AIError(
        type: AIErrorType.unsupported,
        message: 'API endpoint is empty',
      );
    }
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Invalid API endpoint',
      );
    }

    var path = uri.path;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    for (final suffix in const [
      '/chat/completions',
      '/responses',
      '/images/generations',
      '/images/edits',
    ]) {
      if (path.endsWith(suffix)) {
        path = path.substring(0, path.length - suffix.length);
        break;
      }
    }
    final targetSuffix = isEdit ? '/images/edits' : '/images/generations';
    if (path.isEmpty) {
      path = '/v1$targetSuffix';
    } else if (path.endsWith('/v1') ||
        RegExp(r'/v\d+$').hasMatch(path) ||
        path.contains('/v1/')) {
      path = '$path$targetSuffix';
    } else {
      path = '$path/v1$targetSuffix';
    }
    return uri.replace(path: path);
  }

  Stream<AIStreamEvent> stream(
    AIRequest request, {
    Map<String, String> extraHeaders = const {},
  }) async* {
    request.cancellationToken?.throwIfCancelled();

    final extracted = extractImagePromptAndRefs(request.messages);
    if (extracted.prompt.isEmpty) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Image generation prompt is empty',
      );
    }

    final useEdit =
        extracted.referenceImages.isNotEmpty && _supportsEdits(request.model);
    final uri = resolveImagesUri(request.endpoint, isEdit: useEdit);
    final isGptImage = _isGptImageFamily(request.model);
    final requestedModeration = request.imageModeration?.trim().toLowerCase();
    /*
     * 严格仅对 gpt-image-* 发送 moderation 参数，且仅在明确设置为 'low' 时透传，
     * 绝不影响 dall-e-*、grok-2-image、flux、kolors、Gemini 等任何其他模型。
     */
    final initialModeration =
        (isGptImage && requestedModeration == 'low') ? 'low' : null;

    final client = _clientFactory();
    final removeCancel = request.cancellationToken?.addListener(client.close);
    try {
      http.BaseRequest buildHttpRequest({required String? moderation}) {
        final http.BaseRequest req;
        if (useEdit) {
          final multipart = http.MultipartRequest('POST', uri)
            ..followRedirects = false
            ..fields['model'] = request.model
            ..fields['prompt'] = extracted.prompt
            ..fields['n'] = '1';
          if (request.imageSize != null && request.imageSize!.trim().isNotEmpty) {
            multipart.fields['size'] = request.imageSize!.trim();
          }
          if (!isGptImage) {
            multipart.fields['response_format'] = 'b64_json';
          }
          if (moderation != null) {
            multipart.fields['moderation'] = moderation;
          }
          final fieldName =
              isGptImage && extracted.referenceImages.length > 1
              ? 'image[]'
              : 'image';
          for (var i = 0; i < extracted.referenceImages.length; i++) {
            final img = extracted.referenceImages[i];
            final bytes = base64Decode(img.base64Data);
            final ext = _extensionForMime(img.mimeType);
            multipart.files.add(
              http.MultipartFile.fromBytes(
                fieldName,
                bytes,
                filename: 'reference_$i.$ext',
                contentType: _parseMediaType(img.mimeType),
              ),
            );
          }
          req = multipart;
        } else {
          final jsonReq = http.Request('POST', uri)..followRedirects = false;
          jsonReq.headers['Content-Type'] = 'application/json';
          final body = <String, dynamic>{
            'model': request.model,
            'prompt': extracted.prompt,
            'n': 1,
            if (request.imageSize != null && request.imageSize!.trim().isNotEmpty)
              'size': request.imageSize!.trim(),
            if (!isGptImage) 'response_format': 'b64_json',
            'moderation': ?moderation,
          };
          jsonReq.body = jsonEncode(body);
          req = jsonReq;
        }

        req.headers['Accept'] = 'application/json';
        if (request.apiKey.isNotEmpty) {
          req.headers['Authorization'] = 'Bearer ${request.apiKey}';
        }
        req.headers.addAll(extraHeaders);
        req.headers.addAll(request.headers);
        return req;
      }

      var response = await raceWithCancellation(
        client.send(buildHttpRequest(moderation: initialModeration)).timeout(timeout),
        request.cancellationToken,
      );

      var rawBody = await readBoundedUtf8Stream(
        response.stream,
        timeout: timeout,
        token: request.cancellationToken,
        maxBytes: 64 * 1024 * 1024,
      );

      // 若个别第三方中转站不识别 moderation 参数返回 400，自动去掉该参数重试一次，确保不中断生图。
      if (response.statusCode == 400 &&
          initialModeration != null &&
          rawBody.toLowerCase().contains('moderation')) {
        response = await raceWithCancellation(
          client.send(buildHttpRequest(moderation: null)).timeout(timeout),
          request.cancellationToken,
        );
        rawBody = await readBoundedUtf8Stream(
          response.stream,
          timeout: timeout,
          token: request.cancellationToken,
          maxBytes: 64 * 1024 * 1024,
        );
      }

      if (response.statusCode != 200) {
        throw _errorFromHttp(response.statusCode, rawBody);
      }

      final decoded = jsonDecode(rawBody);
      if (decoded is! Map) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message: 'Invalid image generation response',
        );
      }
      final map = decoded.cast<String, dynamic>();
      if (map['error'] != null) {
        throw _errorFromPayload(map['error']);
      }

      final outputMime = mimeTypeFromOutputFormat(
        map['output_format']?.toString(),
      );
      final dataList = map['data'];
      if (dataList is! List || dataList.isEmpty) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message: 'Image generation response contains no images',
        );
      }

      var emittedAny = false;
      for (final item in dataList) {
        if (item is! Map) continue;
        final itemMap = item.cast<String, dynamic>();
        final revisedPrompt = itemMap['revised_prompt']?.toString().trim();
        final b64 = itemMap['b64_json']?.toString().trim();
        if (b64 != null && b64.isNotEmpty) {
          emittedAny = true;
          yield AIGeneratedImageEvent(
            base64Data: b64,
            mimeType: outputMime,
            revisedPrompt: (revisedPrompt != null && revisedPrompt.isNotEmpty)
                ? revisedPrompt
                : null,
          );
          continue;
        }
        final url = itemMap['url']?.toString().trim();
        if (url != null && url.isNotEmpty) {
          final downloaded = await _downloadImageUrl(
            client,
            url,
            request.cancellationToken,
            requestEndpoint: request.endpoint,
          );
          if (downloaded != null) {
            emittedAny = true;
            yield AIGeneratedImageEvent(
              base64Data: downloaded.base64Data,
              mimeType: downloaded.mimeType,
              revisedPrompt: (revisedPrompt != null && revisedPrompt.isNotEmpty)
                  ? revisedPrompt
                  : null,
            );
          }
        }
      }

      if (!emittedAny) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message: 'Image generation response did not contain image data',
        );
      }

      final usage = TokenUsage.fromProviderMap(map['usage']);
      if (usage != null && usage.hasData) {
        yield AIUsageEvent(usage);
      }
    } on AIError {
      rethrow;
    } on TimeoutException catch (error) {
      throw AIError(
        type: AIErrorType.timeout,
        message: 'Image generation timed out',
        cause: error,
      );
    } on SocketException catch (error) {
      throw AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    } catch (error) {
      throw AIError(
        type: AIErrorType.invalidResponse,
        message: error.toString(),
        cause: error,
      );
    } finally {
      removeCancel?.call();
      client.close();
    }
  }

  Future<({String base64Data, String mimeType})?> _downloadImageUrl(
    http.Client client,
    String rawUrl,
    CancellationToken? token, {
    String requestEndpoint = '',
  }) async {
    var currentUri = Uri.tryParse(rawUrl.trim());
    if (currentUri == null ||
        (currentUri.scheme != 'http' && currentUri.scheme != 'https')) {
      return null;
    }

    final endpointOrigin = Uri.tryParse(requestEndpoint.trim());
    final validEndpointOrigin =
        endpointOrigin != null &&
        (endpointOrigin.scheme == 'http' || endpointOrigin.scheme == 'https') &&
        endpointOrigin.host.isNotEmpty
        ? endpointOrigin
        : null;
    final startedOnEndpointOrigin =
        validEndpointOrigin != null &&
        SsrfGuard.isSameOrigin(currentUri, validEndpointOrigin);

    const maxRedirects = 5;
    final deadline = DateTime.now().add(timeout);
    final downloadClient = _hasCustomClientFactory
        ? client
        : SsrfGuard.createPinnedHttpClient(
            allowedOrigin: startedOnEndpointOrigin ? validEndpointOrigin : null,
          );
    final ownsDownloadClient = !_hasCustomClientFactory;
    final removeDownloadCancel = ownsDownloadClient && token is CancellationToken
        ? token.addListener(downloadClient.close)
        : null;
    try {
      http.StreamedResponse? resp;

      for (var hop = 0; hop <= maxRedirects; hop++) {
        final allowed = await SsrfGuard.isUriAllowed(
          currentUri!,
          allowedOrigin: startedOnEndpointOrigin ? validEndpointOrigin : null,
        );
        if (!allowed) {
          return null;
        }
        final remaining = deadline.difference(DateTime.now());
        if (remaining <= Duration.zero) {
          throw const AIError(
            type: AIErrorType.timeout,
            message: 'Generated image download timed out',
          );
        }

        final req = http.Request('GET', currentUri)..followRedirects = false;
        final candidate = await raceWithCancellation(
          downloadClient.send(req).timeout(remaining),
          token,
        );
        if (candidate.statusCode == 301 ||
            candidate.statusCode == 302 ||
            candidate.statusCode == 303 ||
            candidate.statusCode == 307 ||
            candidate.statusCode == 308) {
          final location = candidate.headers['location']?.trim() ?? '';
          drainAndIgnore(candidate.stream);
          if (location.isEmpty || hop == maxRedirects) return null;
          final Uri nextUri;
          try {
            nextUri = currentUri.resolve(location);
          } on FormatException {
            return null;
          }
          if (nextUri.scheme != 'http' && nextUri.scheme != 'https') {
            return null;
          }
          currentUri = nextUri;
          continue;
        }
        resp = candidate;
        break;
      }

      if (resp == null) return null;
      if (resp.statusCode != 200) {
        drainAndIgnore(resp.stream);
        return null;
      }

      final bytesBuilder = BytesBuilder(copy: false);
      final iterator = StreamIterator<List<int>>(resp.stream);
      try {
        while (true) {
          final remaining = deadline.difference(DateTime.now());
          if (remaining <= Duration.zero) {
            throw const AIError(
              type: AIErrorType.timeout,
              message: 'Generated image download timed out',
            );
          }
          final hasNext = await raceWithCancellation(
            iterator.moveNext().timeout(remaining),
            token,
          );
          if (!hasNext) break;
          final chunk = iterator.current;
          if (bytesBuilder.length + chunk.length >
              _maxGeneratedImageDownloadBytes) {
            throw const AIError(
              type: AIErrorType.invalidResponse,
              message: 'Generated image exceeds 25 MB limit',
            );
          }
          bytesBuilder.add(chunk);
        }
      } finally {
        unawaited(iterator.cancel().catchError((Object _) {}));
      }

      final bytes = bytesBuilder.takeBytes();
      if (bytes.isEmpty) return null;
      // 严格校验栅格图片魔数，防止中转站返回 HTML/JSON 内网响应被伪装为 image/png 落盘。
      final detectedMime = detectRasterImageMimeType(bytes);
      if (detectedMime == null) return null;
      return (base64Data: base64Encode(bytes), mimeType: detectedMime);
    } finally {
      removeDownloadCancel?.call();
      if (ownsDownloadClient) {
        downloadClient.close();
      }
    }
  }
}

/// Google Gemini Imagen :predict 端点客户端（imagen-3* / imagen-4*）。
class GeminiImagenApiClient {
  GeminiImagenApiClient({
    http.Client Function()? clientFactory,
    this.timeout = _defaultImageRequestTimeout,
  }) : _clientFactory = clientFactory ?? http.Client.new;

  final http.Client Function() _clientFactory;
  final Duration timeout;

  static Uri resolvePredictUri(String endpoint, String model) {
    final raw = endpoint.trim();
    if (raw.isEmpty) {
      throw const AIError(
        type: AIErrorType.unsupported,
        message: 'API endpoint is empty',
      );
    }
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Invalid API endpoint',
      );
    }
    var path = uri.path;
    final modelsIndex = path.indexOf('/models/');
    if (modelsIndex >= 0) {
      path = path.substring(0, modelsIndex);
    }
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    if (path.endsWith('/interactions')) {
      path = path.substring(0, path.length - '/interactions'.length);
    }
    if (path.endsWith('/models')) {
      path = path.substring(0, path.length - '/models'.length);
    }
    final normalizedModel = Uri.encodeComponent(_stripModelPrefix(model));
    return uri.replace(path: '$path/models/$normalizedModel:predict');
  }

  Stream<AIStreamEvent> stream(AIRequest request) async* {
    request.cancellationToken?.throwIfCancelled();

    final extracted = extractImagePromptAndRefs(request.messages);
    if (extracted.prompt.isEmpty) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Image generation prompt is empty',
      );
    }

    final uri = resolvePredictUri(request.endpoint, request.model);
    final client = _clientFactory();
    final removeCancel = request.cancellationToken?.addListener(client.close);
    try {
      final httpRequest = http.Request('POST', uri)..followRedirects = false;
      httpRequest.headers['Content-Type'] = 'application/json';
      httpRequest.headers['Accept'] = 'application/json';
      if (request.apiKey.isNotEmpty) {
        httpRequest.headers['x-goog-api-key'] = request.apiKey;
      }
      httpRequest.headers.addAll(request.headers);
      httpRequest.body = jsonEncode({
        'instances': [
          {'prompt': extracted.prompt},
        ],
        'parameters': {'sampleCount': 1},
      });

      final response = await raceWithCancellation(
        client.send(httpRequest).timeout(timeout),
        request.cancellationToken,
      );
      final rawBody = await readBoundedUtf8Stream(
        response.stream,
        timeout: timeout,
        token: request.cancellationToken,
        maxBytes: 64 * 1024 * 1024,
      );
      if (response.statusCode != 200) {
        throw _errorFromHttp(response.statusCode, rawBody);
      }

      final decoded = jsonDecode(rawBody);
      if (decoded is! Map) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message: 'Invalid Imagen response',
        );
      }
      final map = decoded.cast<String, dynamic>();
      if (map['error'] != null) {
        throw _errorFromPayload(map['error']);
      }

      final predictions = map['predictions'];
      if (predictions is! List || predictions.isEmpty) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message: 'Imagen response contains no predictions',
        );
      }

      var emittedAny = false;
      for (final pred in predictions) {
        if (pred is! Map) continue;
        final b64 = pred['bytesBase64Encoded']?.toString().trim();
        if (b64 == null || b64.isEmpty) continue;
        final mime = pred['mimeType']?.toString().trim();
        emittedAny = true;
        yield AIGeneratedImageEvent(
          base64Data: b64,
          mimeType: (mime != null && mime.isNotEmpty) ? mime : 'image/png',
        );
      }

      if (!emittedAny) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message: 'Imagen response did not contain image bytes',
        );
      }
    } on AIError {
      rethrow;
    } on TimeoutException catch (error) {
      throw AIError(
        type: AIErrorType.timeout,
        message: 'Image generation timed out',
        cause: error,
      );
    } on SocketException catch (error) {
      throw AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw AIError(
        type: AIErrorType.network,
        message: error.message,
        cause: error,
      );
    } catch (error) {
      throw AIError(
        type: AIErrorType.invalidResponse,
        message: error.toString(),
        cause: error,
      );
    } finally {
      removeCancel?.call();
      client.close();
    }
  }
}

AIError _errorFromHttp(int statusCode, String rawBody) {
  String message = 'Image generation failed ($statusCode)';
  try {
    final decoded = jsonDecode(rawBody);
    if (decoded is Map) {
      final err = decoded['error'];
      if (err is Map && err['message'] != null) {
        message = err['message'].toString();
      } else if (decoded['message'] != null) {
        message = decoded['message'].toString();
      }
    }
  } catch (_) {
    final trimmed = rawBody.trim();
    if (trimmed.isNotEmpty) {
      message = trimmed.length > 300 ? '${trimmed.substring(0, 300)}...' : trimmed;
    }
  }
  final AIErrorType type;
  if (statusCode == 401 || statusCode == 403) {
    type = AIErrorType.authentication;
  } else if (statusCode == 429) {
    type = AIErrorType.rateLimit;
  } else if (statusCode >= 500) {
    type = AIErrorType.server;
  } else {
    type = AIErrorType.invalidResponse;
  }
  return AIError(type: type, message: message, statusCode: statusCode);
}

AIError _errorFromPayload(dynamic error) {
  if (error is Map) {
    final message = error['message']?.toString() ?? 'Image generation error';
    final code = error['code'] is num ? (error['code'] as num).toInt() : null;
    return AIError(
      type: code == 401 || code == 403
          ? AIErrorType.authentication
          : code == 429
          ? AIErrorType.rateLimit
          : (code != null && code >= 500)
          ? AIErrorType.server
          : AIErrorType.invalidResponse,
      message: message,
      statusCode: code,
    );
  }
  return AIError(type: AIErrorType.invalidResponse, message: error.toString());
}

String _extensionForMime(String mimeType) {
  final lower = mimeType.trim().toLowerCase();
  if (lower.contains('jpeg') || lower.contains('jpg')) return 'jpg';
  if (lower.contains('webp')) return 'webp';
  return 'png';
}

http.MediaType _parseMediaType(String mimeType) {
  final parts = mimeType.split('/');
  if (parts.length == 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
    return http.MediaType(parts[0].trim(), parts[1].trim());
  }
  return http.MediaType('image', 'png');
}
