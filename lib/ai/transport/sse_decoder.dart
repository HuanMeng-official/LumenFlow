class SseEvent {
  final String? event;
  final String data;

  const SseEvent({this.event, required this.data});
}

/// Incremental Server-Sent Events decoder.
///
/// Feed raw text chunks with [add]; complete events (terminated by a blank
/// line) are returned. Call [flush] to emit a trailing event without a final
/// blank line.
class SseDecoder {
  SseDecoder({this.maxBufferChars = 16 * 1024 * 1024});

  final int maxBufferChars;
  final StringBuffer _buffer = StringBuffer();
  bool _pendingCarriageReturn = false;
  bool _endsWithNewline = false;

  List<SseEvent> add(String chunk) {
    if (chunk.isEmpty) return const [];

    final normalized = _normalizeChunk(chunk);
    if (normalized.isEmpty) return const [];

    if (_buffer.length + normalized.length > maxBufferChars) {
      _buffer.clear();
      throw const FormatException('SSE event buffer exceeded size limit');
    }

    final mightHaveDelimiter =
        normalized.contains('\n\n') ||
        (_endsWithNewline && normalized.startsWith('\n'));
    _buffer.write(normalized);
    _endsWithNewline = normalized.endsWith('\n');

    if (!mightHaveDelimiter) {
      return const [];
    }
    return _drain();
  }

  List<SseEvent> flush() {
    if (_pendingCarriageReturn) {
      _pendingCarriageReturn = false;
      _buffer.write('\n');
    }
    if (_buffer.isEmpty) return const [];

    final content = _buffer.toString();
    _buffer.clear();
    _endsWithNewline = false;

    final event = _parse(content);
    return event == null ? const [] : [event];
  }

  String _normalizeChunk(String chunk) {
    var input = chunk;
    if (_pendingCarriageReturn) {
      _pendingCarriageReturn = false;
      if (input.startsWith('\n')) {
        input = input.substring(1);
      }
      input = '\n$input';
    }
    if (input.endsWith('\r')) {
      _pendingCarriageReturn = true;
      input = input.substring(0, input.length - 1);
    }
    if (!input.contains('\r')) {
      return input;
    }
    return input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  }

  List<SseEvent> _drain() {
    final content = _buffer.toString();
    final parts = content.split('\n\n');
    _buffer.clear();

    if (content.endsWith('\n\n')) {
      parts.removeLast();
      _endsWithNewline = false;
    } else {
      final tail = parts.removeLast();
      _buffer.write(tail);
      _endsWithNewline = tail.endsWith('\n');
    }

    final events = <SseEvent>[];
    for (final part in parts) {
      final event = _parse(part);
      if (event != null) {
        events.add(event);
      }
    }
    return events;
  }

  SseEvent? _parse(String block) {
    String? eventName;
    final data = StringBuffer();
    var hasData = false;

    for (final line in block.split('\n')) {
      if (line.isEmpty || line.startsWith(':')) continue;

      if (line.startsWith('event:')) {
        eventName = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        var value = line.substring(5);
        if (value.startsWith(' ')) {
          value = value.substring(1);
        }
        if (hasData) {
          data.write('\n');
        }
        data.write(value);
        hasData = true;
      }
    }

    if (!hasData) return null;
    return SseEvent(event: eventName, data: data.toString());
  }
}
