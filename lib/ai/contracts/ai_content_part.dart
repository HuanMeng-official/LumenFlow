/// Provider-neutral media categories supported across multimodal AI protocols.
enum AIMediaType {
  image,
  pdf,
  audio,
  video,
}

/// A single structured content block inside an [AIMessage].
sealed class AIContentPart {
  const AIContentPart();
}

/// Plain text segment.
class AITextPart extends AIContentPart {
  const AITextPart(this.text);

  final String text;
}

/// Binary media payload (image, PDF document, audio, or video).
class AIMediaPart extends AIContentPart {
  const AIMediaPart({
    required this.mediaType,
    required this.mimeType,
    required this.base64Data,
    this.url,
    this.fileName,
  });

  final AIMediaType mediaType;
  final String mimeType;

  /// Raw base64 payload without a `data:...;base64,` prefix.
  final String base64Data;

  /// Optional remote HTTP(S) URL if available.
  final String? url;

  /// Optional original filename (used for PDF `input_file` / fallback notices).
  final String? fileName;

  bool get hasHttpUrl {
    final value = url;
    return value != null &&
        (value.startsWith('http://') || value.startsWith('https://'));
  }

  String get dataUrl => 'data:$mimeType;base64,$base64Data';

  String get effectiveUrl => hasHttpUrl ? url! : dataUrl;
}
