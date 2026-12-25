import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../contracts/ai_stream_event.dart';
import '../contracts/cancellation_token.dart';
import '../transport/http_stream_utils.dart';
import '../transport/ssrf_guard.dart';
import 'image_generation_support.dart';

const int _maxRelayImageBytes = 25 * 1024 * 1024;
const Duration _relayImageDownloadTimeout = Duration(seconds: 30);
const int _maxRelayImageRedirects = 5;

/// 识别常见中转站（New-API / One-API / OpenRouter 等）通过 /chat/completions 或
/// /responses 在 Markdown 正文中吐图的生图模型名。
bool isRelayChatImageModel(String model) {
  final lower = model.trim().toLowerCase();
  if (lower.isEmpty) return false;
  return lower.contains('-image') ||
      lower.contains('_image') ||
      lower.contains('image-generation') ||
      lower.contains('nano-banana') ||
      lower.contains('sora_image') ||
      lower.contains('sora-image') ||
      lower.contains('midjourney') ||
      lower.startsWith('mj_') ||
      lower.startsWith('mj-') ||
      isDedicatedOpenAiImageModel(lower) ||
      isGeminiImagenModel(lower);
}

/// 校验字节流是否为真实栅格图片（PNG / JPEG / WebP / GIF），自动排除 SVG 徽章等非生图资源。
String? detectRasterImageMimeType(Uint8List bytes) {
  if (bytes.length < 12) return null;
  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A) {
    return 'image/png';
  }
  // JPEG: FF D8 FF
  if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  // WebP: RIFF....WEBP
  if (bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  // GIF: GIF87a / GIF89a
  if (bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38 &&
      (bytes[4] == 0x37 || bytes[4] == 0x39) &&
      bytes[5] == 0x61) {
    return 'image/gif';
  }
  return null;
}

bool _looksLikeImageUrl(Uri uri) {
  final path = uri.path.toLowerCase();
  return path.endsWith('.png') ||
      path.endsWith('.jpg') ||
      path.endsWith('.jpeg') ||
      path.endsWith('.webp') ||
      path.endsWith('.gif');
}

Uri? _parseEndpointOrigin(String requestEndpoint) {
  final uri = Uri.tryParse(requestEndpoint.trim());
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    return null;
  }
  return uri;
}

Future<bool> _isOriginAllowedForImageDownload(
  Uri imageUri, {
  Uri? allowedOrigin,
}) {
  return SsrfGuard.isUriAllowed(imageUri, allowedOrigin: allowedOrigin);
}

/// 包装上游流式事件，拦截中转站文本流中夹带的 Markdown 图像。
///
/// 1. 内联 Base64 Data URI 图像：流式边收边缓冲，避免大段 Base64 文本刷屏，
///    收完后直接转为 [AIGeneratedImageEvent]。
/// 2. 远程 HTTPS 图像链接：仅在生图模型或与当前 API 端点同源（同协议/主机/端口）的地址下
///    自动下载并校验栅格魔数（PNG/JPEG/WebP/GIF），避免普通对话模型被间接提示词注入诱导静默外发或跨端口 SSRF。
Stream<AIStreamEvent> interceptRelayMarkdownImages(
  Stream<AIStreamEvent> source, {
  required String model,
  required String endpoint,
  http.Client Function()? clientFactory,
  CancellationToken? cancellationToken,
}) async* {
  final isRelayImageModel = isRelayChatImageModel(model);
  final endpointOrigin = _parseEndpointOrigin(endpoint);
  final extractor = _MarkdownImageStreamBuffer(
    allowRemoteUrlsWithoutExtension: isRelayImageModel,
    allowThirdPartyRemoteUrls: isRelayImageModel,
    allowedRemoteOrigin: endpointOrigin,
  );

  Future<List<AIStreamEvent>> resolveSegments(
    List<_ExtractedSegment> segments,
  ) async {
    final out = <AIStreamEvent>[];
    for (final seg in segments) {
      switch (seg) {
        case _TextSegment(:final text):
          if (text.isNotEmpty) {
            out.add(AIAnswerDelta(text));
          }
        case _Base64ImageSegment(:final base64Data, :final mimeType):
          out.add(
            AIGeneratedImageEvent(
              base64Data: base64Data,
              mimeType: mimeType,
            ),
          );
        case _RemoteImageSegment(:final url, :final rawMarkdown):
          final downloaded = await _downloadRelayImage(
            url: url,
            requestEndpoint: endpoint,
            clientFactory: clientFactory,
            cancellationToken: cancellationToken,
          );
          if (downloaded != null) {
            out.add(
              AIGeneratedImageEvent(
                base64Data: downloaded.base64Data,
                mimeType: downloaded.mimeType,
              ),
            );
          } else {
            out.add(AIAnswerDelta(rawMarkdown));
          }
      }
    }
    return out;
  }

  await for (final event in source) {
    if (event is AIAnswerDelta) {
      final segments = extractor.add(event.text);
      for (final resolved in await resolveSegments(segments)) {
        yield resolved;
      }
    } else {
      // 在切换为工具调用或其它事件前不提前破坏正在拼接的 data URI，但文本结束会统一 flush。
      yield event;
    }
  }

  final tailSegments = extractor.flush();
  for (final resolved in await resolveSegments(tailSegments)) {
    yield resolved;
  }
}

Future<({String base64Data, String mimeType})?> _downloadRelayImage({
  required String url,
  required String requestEndpoint,
  http.Client Function()? clientFactory,
  CancellationToken? cancellationToken,
}) async {
  var currentUri = Uri.tryParse(url.trim());
  if (currentUri == null ||
      (currentUri.scheme != 'http' && currentUri.scheme != 'https')) {
    return null;
  }

  final endpointOrigin = _parseEndpointOrigin(requestEndpoint);
  // 仅当初始链接本身与当前 API 端点同源时才允许同源重定向，禁止外部域名 302 重定向回私网端点。
  final startedOnEndpointOrigin =
      endpointOrigin != null &&
      SsrfGuard.isSameOrigin(currentUri, endpointOrigin);

  final deadline = DateTime.now().add(_relayImageDownloadTimeout);
  final client =
      clientFactory?.call() ??
      SsrfGuard.createPinnedHttpClient(
        allowedOrigin: startedOnEndpointOrigin ? endpointOrigin : null,
      );
  final removeCancel = cancellationToken?.addListener(client.close);
  try {
    http.StreamedResponse? resp;
    for (var hop = 0; hop <= _maxRelayImageRedirects; hop++) {
      final allowed = await _isOriginAllowedForImageDownload(
        currentUri!,
        allowedOrigin: startedOnEndpointOrigin ? endpointOrigin : null,
      );
      if (!allowed) {
        return null;
      }
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) return null;

      final req = http.Request('GET', currentUri)..followRedirects = false;
      final candidate = await raceWithCancellation(
        client.send(req).timeout(remaining),
        cancellationToken,
      );
      if (candidate.statusCode == 301 ||
          candidate.statusCode == 302 ||
          candidate.statusCode == 303 ||
          candidate.statusCode == 307 ||
          candidate.statusCode == 308) {
        final location = candidate.headers['location']?.trim() ?? '';
        drainAndIgnore(candidate.stream);
        if (location.isEmpty || hop == _maxRelayImageRedirects) return null;
        final Uri nextUri;
        try {
          nextUri = currentUri.resolve(location);
        } on FormatException {
          return null;
        }
        if (nextUri.scheme != 'http' && nextUri.scheme != 'https') return null;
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
    final contentType = (resp.headers['content-type'] ?? '')
        .split(';')
        .first
        .trim()
        .toLowerCase();
    if (contentType.contains('svg') ||
        (contentType.isNotEmpty &&
            !contentType.startsWith('image/') &&
            contentType != 'application/octet-stream')) {
      drainAndIgnore(resp.stream);
      return null;
    }

    final bytesBuilder = BytesBuilder(copy: false);
    final iterator = StreamIterator<List<int>>(resp.stream);
    try {
      while (true) {
        final remaining = deadline.difference(DateTime.now());
        if (remaining <= Duration.zero) return null;
        final hasNext = await raceWithCancellation(
          iterator.moveNext().timeout(remaining),
          cancellationToken,
        );
        if (!hasNext) break;
        final chunk = iterator.current;
        if (bytesBuilder.length + chunk.length > _maxRelayImageBytes) {
          return null;
        }
        bytesBuilder.add(chunk);
      }
    } finally {
      unawaited(iterator.cancel().catchError((Object _) {}));
    }

    final bytes = bytesBuilder.takeBytes();
    final detectedMime = detectRasterImageMimeType(bytes);
    if (detectedMime == null) return null;
    return (base64Data: base64Encode(bytes), mimeType: detectedMime);
  } catch (_) {
    return null;
  } finally {
    removeCancel?.call();
    client.close();
  }
}

sealed class _ExtractedSegment {
  const _ExtractedSegment();
}

class _TextSegment extends _ExtractedSegment {
  const _TextSegment(this.text);
  final String text;
}

class _Base64ImageSegment extends _ExtractedSegment {
  const _Base64ImageSegment({
    required this.base64Data,
    required this.mimeType,
  });
  final String base64Data;
  final String mimeType;
}

class _RemoteImageSegment extends _ExtractedSegment {
  const _RemoteImageSegment({
    required this.url,
    required this.rawMarkdown,
  });
  final String url;
  final String rawMarkdown;
}

/*
 * 零延迟普通文本透传与有状态 Markdown 图片流式提取器。
 * 自动追踪反引号或波浪线代码围栏与行内代码段，不误伤示例代码里的图片语法。
 */
class _MarkdownImageStreamBuffer {
  _MarkdownImageStreamBuffer({
    required this.allowRemoteUrlsWithoutExtension,
    required this.allowThirdPartyRemoteUrls,
    required this.allowedRemoteOrigin,
  });

  final bool allowRemoteUrlsWithoutExtension;
  final bool allowThirdPartyRemoteUrls;
  final Uri? allowedRemoteOrigin;

  final StringBuffer _pending = StringBuffer();
  final StringBuffer _activeDataUriBuf = StringBuffer();
  bool _bufferingDataUri = false;
  int _activeDataUriUrlOffset = 0;
  bool _inFencedCode = false;
  String _fenceChar = '';
  int _fenceLen = 0;
  bool _atLineStart = true;
  bool _inInlineCode = false;
  int _inlineCodeTicks = 0;

  // 允许单张 Base64 data URI 最多 32 MB 文本，避免异常超长无闭合括号导致内存无限增长。
  static const int _maxPendingImageTokenChars = 32 * 1024 * 1024;
  static final RegExp _fencePrefixPattern = RegExp(r'[ \t]{0,3}(`{3,}|~{3,})');
  static final RegExp _partialFenceTailPattern = RegExp(r'^[ \t]{0,3}(`{1,2}|~{1,2})$');

  List<_ExtractedSegment> add(String chunk) {
    if (chunk.isEmpty) return const [];
    // O(N) 增量路径：正在缓冲大体积 data:image/... 时仅扫描新分片中的闭合 `)`，
    // 彻底避免每帧对数 MB 缓冲区重复 toString()、重扫与重建造成的 O(N^2) CPU/内存爆炸。
    if (_bufferingDataUri) {
      final closeIdx = chunk.indexOf(')');
      if (closeIdx == -1) {
        _activeDataUriBuf.write(chunk);
        if (_activeDataUriBuf.length > _maxPendingImageTokenChars) {
          final overflowText = _activeDataUriBuf.toString();
          _activeDataUriBuf.clear();
          _bufferingDataUri = false;
          _activeDataUriUrlOffset = 0;
          _atLineStart = overflowText.endsWith('\n');
          return <_ExtractedSegment>[_TextSegment(overflowText)];
        }
        return const [];
      }
      _activeDataUriBuf.write(chunk.substring(0, closeIdx + 1));
      final rawToken = _activeDataUriBuf.toString();
      final urlOffset = _activeDataUriUrlOffset;
      _activeDataUriBuf.clear();
      _bufferingDataUri = false;
      _activeDataUriUrlOffset = 0;

      final out = <_ExtractedSegment>[];
      final rawTarget = rawToken
          .substring(urlOffset, rawToken.length - 1)
          .trim();
      final compactDataUri = rawTarget.replaceAll(RegExp(r'\s+'), '');
      final parsedDataUri = parseImageDataUri(compactDataUri);
      if (parsedDataUri != null && _isValidInlineRasterBase64(parsedDataUri.base64Data)) {
        out.add(
          _Base64ImageSegment(
            base64Data: parsedDataUri.base64Data,
            mimeType: parsedDataUri.mimeType,
          ),
        );
        _atLineStart = false;
      } else {
        out.add(_TextSegment(rawToken));
        _atLineStart = rawToken.endsWith('\n');
      }

      final remainder = chunk.substring(closeIdx + 1);
      if (remainder.isNotEmpty) {
        _pending.write(remainder);
        out.addAll(_drain(isFinal: false));
      }
      return out;
    }

    _pending.write(chunk);
    return _drain(isFinal: false);
  }

  List<_ExtractedSegment> flush() {
    final out = <_ExtractedSegment>[];
    if (_bufferingDataUri) {
      final unclosed = _activeDataUriBuf.toString();
      _activeDataUriBuf.clear();
      _bufferingDataUri = false;
      _activeDataUriUrlOffset = 0;
      if (unclosed.isNotEmpty) {
        out.add(_TextSegment(unclosed));
      }
    }
    out.addAll(_drain(isFinal: true));
    return out;
  }

  static bool _isValidInlineRasterBase64(String base64Data) {
    final prefixLen = base64Data.length < 32 ? base64Data.length : 32;
    final alignedLen = prefixLen - (prefixLen % 4);
    if (alignedLen < 16) return false;
    try {
      final headerBytes = base64Decode(base64Data.substring(0, alignedLen));
      return detectRasterImageMimeType(headerBytes) != null;
    } catch (_) {
      return false;
    }
  }

  List<_ExtractedSegment> _drain({required bool isFinal}) {
    final text = _pending.toString();
    if (text.isEmpty) return const [];

    final out = <_ExtractedSegment>[];
    final plain = StringBuffer();
    var i = 0;

    void flushPlain() {
      if (plain.isNotEmpty) {
        out.add(_TextSegment(plain.toString()));
        plain.clear();
      }
    }

    while (i < text.length) {
      // 1. 追踪行首代码围栏开关
      if (_atLineStart && !_inInlineCode) {
        // 若剩余尾部仅有 1 至 2 个围栏起始字符且未结束，等待下一片段确认是否为完整围栏。
        final remain = text.length - i;
        if (!isFinal && remain < 4) {
          final tail = text.substring(i);
          if (_partialFenceTailPattern.hasMatch(tail)) {
            break;
          }
        }
        final fenceMatch = _fencePrefixPattern.matchAsPrefix(text, i);
        if (fenceMatch != null) {
          final marker = fenceMatch.group(1)!;
          if (!_inFencedCode) {
            _inFencedCode = true;
            _fenceChar = marker[0];
            _fenceLen = marker.length;
          } else if (marker[0] == _fenceChar && marker.length >= _fenceLen) {
            // 只要闭合围栏行后方全是空白或换行即退出代码围栏
            final nl = text.indexOf('\n', fenceMatch.end);
            if (nl == -1 && !isFinal) {
              break;
            }
            final restEnd = nl == -1 ? text.length : nl;
            if (text.substring(fenceMatch.end, restEnd).trim().isEmpty) {
              _inFencedCode = false;
              _fenceChar = '';
              _fenceLen = 0;
            }
          }
          plain.write(text.substring(i, fenceMatch.end));
          i = fenceMatch.end;
          _atLineStart = false;
          continue;
        }
      }

      final ch = text.codeUnitAt(i);

      if (_inFencedCode) {
        plain.writeCharCode(ch);
        _atLineStart = ch == 0x0A /* \n */;
        i++;
        continue;
      }

      // 2. 追踪行内反引号代码段
      if (ch == 0x60 /* ` */) {
        var runEnd = i;
        while (runEnd < text.length && text.codeUnitAt(runEnd) == 0x60) {
          runEnd++;
        }
        if (!isFinal && runEnd == text.length) {
          break;
        }
        final tickLen = runEnd - i;
        if (!_inInlineCode) {
          _inInlineCode = true;
          _inlineCodeTicks = tickLen;
        } else if (tickLen == _inlineCodeTicks) {
          _inInlineCode = false;
          _inlineCodeTicks = 0;
        }
        plain.write(text.substring(i, runEnd));
        i = runEnd;
        _atLineStart = false;
        continue;
      }

      if (_inInlineCode) {
        plain.writeCharCode(ch);
        _atLineStart = ch == 0x0A;
        i++;
        continue;
      }

      // 3. 检测潜在 Markdown 图片前缀 ![
      if (ch == 0x21 /* ! */) {
        if (i + 1 >= text.length) {
          if (!isFinal) break;
          plain.writeCharCode(ch);
          i++;
          _atLineStart = false;
          continue;
        }
        if (text.codeUnitAt(i + 1) == 0x5B /* [ */) {
          final probe = _probeMarkdownImage(text, i, isFinal: isFinal);
          if (probe.enterDataUriBuffer) {
            flushPlain();
            _bufferingDataUri = true;
            _activeDataUriBuf
              ..clear()
              ..write(text.substring(i));
            _activeDataUriUrlOffset = probe.urlOffset;
            _pending.clear();
            return out;
          }
          if (probe.needMoreData) {
            break;
          }
          if (probe.segment != null) {
            flushPlain();
            out.add(probe.segment!);
            i = probe.endIndex;
            _atLineStart = false;
            continue;
          }
        }
      }

      plain.writeCharCode(ch);
      _atLineStart = ch == 0x0A;
      i++;
    }

    flushPlain();
    _pending.clear();
    if (i < text.length) {
      _pending.write(text.substring(i));
    }
    return out;
  }

  ({
    bool needMoreData,
    bool enterDataUriBuffer,
    int urlOffset,
    _ExtractedSegment? segment,
    int endIndex,
  })
  _probeMarkdownImage(
    String text,
    int start, {
    required bool isFinal,
  }) {
    // 查找 alt 闭合 ]（Markdown 图片 alt 不应跨行且一般很短）。
    final closeBracket = text.indexOf(']', start + 2);
    if (closeBracket == -1) {
      final nl = text.indexOf('\n', start + 2);
      if (nl != -1 || text.length - start > 512 || isFinal) {
        return (
          needMoreData: false,
          enterDataUriBuffer: false,
          urlOffset: 0,
          segment: null,
          endIndex: start,
        );
      }
      return (
        needMoreData: true,
        enterDataUriBuffer: false,
        urlOffset: 0,
        segment: null,
        endIndex: start,
      );
    }

    // 紧随 ] 之后必须是 (。
    if (closeBracket + 1 >= text.length) {
      if (!isFinal) {
        return (
          needMoreData: true,
          enterDataUriBuffer: false,
          urlOffset: 0,
          segment: null,
          endIndex: start,
        );
      }
      return (
        needMoreData: false,
        enterDataUriBuffer: false,
        urlOffset: 0,
        segment: null,
        endIndex: start,
      );
    }
    if (text.codeUnitAt(closeBracket + 1) != 0x28 /* ( */) {
      return (
        needMoreData: false,
        enterDataUriBuffer: false,
        urlOffset: 0,
        segment: null,
        endIndex: start,
      );
    }

    final urlStart = closeBracket + 2;
    final urlPrefix = text.substring(
      urlStart,
      (urlStart + 16).clamp(urlStart, text.length),
    );
    final lowerPrefix = urlPrefix.toLowerCase();

    // 只有明显可能是 data:image/ 或 http(s):// 时才继续缓冲等待闭合 )。
    final couldBeDataUri =
        'data:image/'.startsWith(lowerPrefix) ||
        lowerPrefix.startsWith('data:image/');
    final couldBeHttpUrl =
        'https://'.startsWith(lowerPrefix) ||
        'http://'.startsWith(lowerPrefix) ||
        lowerPrefix.startsWith('https://') ||
        lowerPrefix.startsWith('http://');
    if (!couldBeDataUri && !couldBeHttpUrl) {
      return (
        needMoreData: false,
        enterDataUriBuffer: false,
        urlOffset: 0,
        segment: null,
        endIndex: start,
      );
    }

    final closeParen = text.indexOf(')', urlStart);
    if (closeParen == -1) {
      final tokenLen = text.length - start;
      if (isFinal || tokenLen > _maxPendingImageTokenChars) {
        return (
          needMoreData: false,
          enterDataUriBuffer: false,
          urlOffset: 0,
          segment: null,
          endIndex: start,
        );
      }
      if (lowerPrefix.startsWith('data:image/')) {
        return (
          needMoreData: true,
          enterDataUriBuffer: true,
          urlOffset: urlStart - start,
          segment: null,
          endIndex: start,
        );
      }
      // http URL 不可能包含换行符；若遇到空白/换行说明不是合法图片链接，立刻放行。
      if (couldBeHttpUrl && !couldBeDataUri) {
        final tail = text.substring(urlStart);
        if (tail.contains('\n') || tail.contains(' ') || tail.length > 4096) {
          return (
            needMoreData: false,
            enterDataUriBuffer: false,
            urlOffset: 0,
            segment: null,
            endIndex: start,
          );
        }
      }
      return (
        needMoreData: true,
        enterDataUriBuffer: false,
        urlOffset: 0,
        segment: null,
        endIndex: start,
      );
    }

    final rawMarkdown = text.substring(start, closeParen + 1);
    final rawTarget = text.substring(urlStart, closeParen).trim();
    if (rawTarget.isEmpty) {
      return (
        needMoreData: false,
        enterDataUriBuffer: false,
        urlOffset: 0,
        segment: null,
        endIndex: start,
      );
    }

    if (rawTarget.toLowerCase().startsWith('data:image/')) {
      final compactDataUri = rawTarget.replaceAll(RegExp(r'\s+'), '');
      final parsedDataUri = parseImageDataUri(compactDataUri);
      if (parsedDataUri != null &&
          _isValidInlineRasterBase64(parsedDataUri.base64Data)) {
        return (
          needMoreData: false,
          enterDataUriBuffer: false,
          urlOffset: 0,
          segment: _Base64ImageSegment(
            base64Data: parsedDataUri.base64Data,
            mimeType: parsedDataUri.mimeType,
          ),
          endIndex: closeParen + 1,
        );
      }
      return (
        needMoreData: false,
        enterDataUriBuffer: false,
        urlOffset: 0,
        segment: null,
        endIndex: start,
      );
    }

    // 支持带可选标题的 Markdown 图像链接语法。
    final target = rawTarget.split(RegExp(r'\s+')).first.trim();
    final uri = Uri.tryParse(target);
    final normalizedHost = uri == null
        ? ''
        : SsrfGuard.normalizeHost(uri.host);
    final originEligible =
        allowThirdPartyRemoteUrls ||
        (uri != null &&
            allowedRemoteOrigin != null &&
            SsrfGuard.isSameOrigin(uri, allowedRemoteOrigin!));
    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        normalizedHost.isNotEmpty &&
        originEligible &&
        (allowRemoteUrlsWithoutExtension || _looksLikeImageUrl(uri))) {
      return (
        needMoreData: false,
        enterDataUriBuffer: false,
        urlOffset: 0,
        segment: _RemoteImageSegment(url: target, rawMarkdown: rawMarkdown),
        endIndex: closeParen + 1,
      );
    }

    return (
      needMoreData: false,
      enterDataUriBuffer: false,
      urlOffset: 0,
      segment: null,
      endIndex: start,
    );
  }
}
