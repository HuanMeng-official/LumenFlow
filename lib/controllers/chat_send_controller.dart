import 'dart:async';

import '../models/attachment.dart';
import '../models/message.dart';
import '../models/token_usage.dart';
import '../services/computer_use_preview_store.dart';
import '../services/conversation_service.dart';
import '../services/generated_image_store.dart';
import '../utils/reasoning_duration.dart';

/// Owns one streaming AI send: append the placeholder, consume chunks,
/// persist intermediate/final states, and ignore events after finalization.
class ChatSendController {
  ChatSendController({
    required this._conversationService,
    required this._conversationId,
    required this._initialMessage,
    required List<Message> history,
    required this._openStream,
    required this._onUpdate,
    required this._onComplete,
    required this._onError,
    required this._onStopped,
    this.onToolEvent,
    required this._errorContentBuilder,
    required this._emptyResponseContent,
    this._persistInterval = const Duration(milliseconds: 1500),
    this._reasoningTickInterval = const Duration(milliseconds: 250),
    DateTime Function()? clock,
    String initialAnswer = '',
    String initialReasoning = '',
    int? initialReasoningDurationMs,
    TokenUsage? initialTokenUsage,
    this._appendInitialMessage = true,
  }) : _answer = StringBuffer(initialAnswer),
       _reasoning = StringBuffer(initialReasoning),
       _cachedAnswer = initialAnswer,
       _cachedReasoning = initialReasoning.isEmpty ? null : initialReasoning,
       _toolCalls = List<MessageToolCall>.from(_initialMessage.toolCalls),
       _toolCallsSnapshot = List<MessageToolCall>.unmodifiable(
         _initialMessage.toolCalls,
       ),
       _attachments = List<Attachment>.from(_initialMessage.attachments),
       _attachmentsSnapshot = List<Attachment>.unmodifiable(
         _initialMessage.attachments,
       ),
       _tokenUsage = initialTokenUsage,
       _clock = clock ?? DateTime.now,
       _accumulatedReasoningMs =
           initialReasoningDurationMs != null && initialReasoningDurationMs >= 0
               ? initialReasoningDurationMs
               : 0,
       _hasReasoningTiming =
           initialReasoningDurationMs != null && initialReasoningDurationMs >= 0;

  final ConversationService _conversationService;
  final String _conversationId;
  final Message _initialMessage;
  final Stream<Map<String, dynamic>> Function() _openStream;
  final void Function(Message message) _onUpdate;
  final FutureOr<void> Function(Message message) _onComplete;
  final FutureOr<void> Function(Message message) _onError;
  final FutureOr<void> Function(Message message) _onStopped;
  final void Function(Map<String, dynamic> event)? onToolEvent;
  final String Function(Object error) _errorContentBuilder;
  final String _emptyResponseContent;
  final Duration _persistInterval;
  final Duration _reasoningTickInterval;
  final DateTime Function() _clock;
  final bool _appendInitialMessage;

  final StringBuffer _answer;
  final StringBuffer _reasoning;
  String? _cachedAnswer;
  String? _cachedReasoning;
  final List<MessageToolCall> _toolCalls;
  List<MessageToolCall> _toolCallsSnapshot;
  final List<Attachment> _attachments;
  List<Attachment> _attachmentsSnapshot;
  final List<Future<void>> _pendingImageSaves = <Future<void>>[];
  final Set<String> _prunedPreviewPaths = <String>{};
  int _receivedImages = 0;
  TokenUsage? _tokenUsage;

  StreamSubscription<Map<String, dynamic>>? _subscription;
  Timer? _persistTimer;
  Timer? _reasoningTickTimer;
  DateTime? _lastPersistAt;
  DateTime? _reasoningSpanStart;
  int _accumulatedReasoningMs;
  bool _hasReasoningTiming;
  int? _lastEmittedReasoningSecond;
  Message? _pendingPersist;
  bool _started = false;
  bool _finalized = false;
  bool _disposed = false;
  bool _active = true;
  int _receivedChunks = 0;
  Future<void>? _inFlightPersist;
  Future<void>? _finalizeFuture;

  bool get isActive => _active && !_finalized;

  /// History excludes the trailing current-user message and AI placeholder.
  static List<Message> buildHistory(List<Message> messages) {
    if (messages.length < 2) return const [];
    return messages.sublist(0, messages.length - 2);
  }

  /// Drops the target AI message and every later turn so regenerate resends
  /// the preceding user turn without appending a new answer out of order.
  static List<Message> truncateForRegenerate(
    List<Message> messages,
    String aiMessageId,
  ) {
    final index = messages.indexWhere((message) => message.id == aiMessageId);
    if (index == -1) return List<Message>.from(messages);
    return messages.sublist(0, index);
  }

  Future<void> start() async {
    if (_started || _finalized) return;
    _started = true;

    if (_appendInitialMessage && !_finalized) {
      final appendFuture = _conversationService.appendMessage(
        _conversationId,
        _initialMessage,
      );
      _inFlightPersist = appendFuture;
      try {
        await appendFuture;
      } finally {
        if (identical(_inFlightPersist, appendFuture)) {
          _inFlightPersist = null;
        }
      }
    }

    if (_finalized) return;

    try {
      _subscription = _openStream().listen(
        _handleChunk,
        onError: _handleError,
        onDone: _handleDone,
        cancelOnError: true,
      );
    } catch (error) {
      await _finalizeError(error);
    }
  }

  void _handleChunk(Map<String, dynamic> chunk) {
    if (!_active || _finalized) return;

    final type = chunk['type'] as String?;
    if (type == 'tool_call') {
      _pauseReasoningTimer();
      _toolCalls.add(
        MessageToolCall(
          id: chunk['id'] as String? ?? '',
          name: chunk['name'] as String? ?? '',
          argumentsJson: chunk['arguments'] as String? ?? '',
          running: true,
        ),
      );
      _emitToolUpdate();
      onToolEvent?.call(chunk);
      return;
    }
    if (type == 'tool_result') {
      _pauseReasoningTimer();
      final id = chunk['id'] as String? ?? '';
      final name = chunk['name'] as String? ?? '';
      var index = id.isEmpty
          ? -1
          : _toolCalls.indexWhere((call) => call.id == id);
      if (index == -1) {
        index = _toolCalls.lastIndexWhere(
          (call) => call.name == name && call.running,
        );
      }
      if (index == -1) {
        index = _toolCalls.lastIndexWhere((call) => call.name == name);
      }
      final result = chunk['content'] as String? ?? '';
      final isError = chunk['isError'] as bool? ?? false;
      final previewImageBase64 = chunk['previewImageBase64'] as String?;
      final previewMimeType = chunk['previewMimeType'] as String?;
      if (index == -1) {
        _toolCalls.add(
          MessageToolCall(
            id: id,
            name: name,
            result: result,
            isError: isError,
            previewImageBase64: previewImageBase64,
            previewMimeType: previewMimeType,
          ),
        );
        index = _toolCalls.length - 1;
      } else {
        _toolCalls[index] = _toolCalls[index].copyWith(
          result: result,
          isError: isError,
          running: false,
          previewImageBase64: previewImageBase64,
          previewMimeType: previewMimeType,
        );
      }
      _pruneOldPreviewImages();
      _emitToolUpdate();
      if (previewImageBase64 != null && previewImageBase64.isNotEmpty) {
        unawaited(
          _externalizeToolCallPreview(
            callId: id,
            fallbackIndex: index,
            base64Data: previewImageBase64,
            mimeType: previewMimeType,
          ),
        );
      }
      onToolEvent?.call(chunk);
      return;
    }
    if (type == 'tool_status') {
      onToolEvent?.call(chunk);
      return;
    }
    if (type == 'usage') {
      final incoming = TokenUsage.fromJson(chunk['usage']);
      if (incoming != null && incoming.hasData) {
        _tokenUsage = TokenUsage.combine(_tokenUsage, incoming);
      }
      return;
    }
    if (type == 'image') {
      _pauseReasoningTimer();
      final base64Data = (chunk['base64'] ?? chunk['data'])?.toString() ?? '';
      if (base64Data.isEmpty) return;
      final mimeType = chunk['mimeType']?.toString() ?? 'image/png';
      _receivedImages++;
      _receivedChunks++;
      late final Future<void> saveFuture;
      saveFuture = GeneratedImageStore.saveGeneratedImage(
        base64Data: base64Data,
        mimeType: mimeType,
        createdAt: _clock(),
      ).then((attachment) {
        if (attachment == null || _disposed) return;
        _attachments.add(attachment);
        _attachmentsSnapshot = List<Attachment>.unmodifiable(_attachments);
        if (!_finalized) {
          final updated = _build(MessageStatus.sending);
          _onUpdate(updated);
          _schedulePersist(updated);
        }
      }).catchError((Object _) {}).whenComplete(() {
        _pendingImageSaves.remove(saveFuture);
      });
      _pendingImageSaves.add(saveFuture);
      return;
    }

    _receivedChunks++;
    final content = chunk['content'] as String? ?? '';

    if (type == 'reasoning') {
      _startReasoningTimer();
      _reasoning.write(content);
      _cachedReasoning = null;
      final durationMs = _currentReasoningDurationMs();
      if (durationMs != null) {
        _lastEmittedReasoningSecond = roundReasoningDurationSeconds(durationMs);
      }
    } else {
      _pauseReasoningTimer();
      _answer.write(content);
      _cachedAnswer = null;
    }

    final message = _build(MessageStatus.sending);
    _onUpdate(message);
    _schedulePersist(message);
  }

  Future<void> _handleDone() async {
    if (!_active || _finalized) return;

    _pauseReasoningTimer();

    if (_receivedChunks == 0 && _toolCalls.isEmpty && _receivedImages == 0) {
      await _finalizeError(null, empty: true);
      return;
    }

    await _finalize(_build(MessageStatus.sent), _onComplete);
  }

  void _handleError(Object error, StackTrace stackTrace) {
    if (!_active || _finalized) return;
    _pauseReasoningTimer();
    unawaited(_finalizeError(error));
  }

  Future<void> stop() async {
    if (_finalized) {
      final pending = _finalizeFuture;
      if (pending != null) {
        await pending;
      }
      return;
    }
    if (!_active) return;

    _active = false;
    _pauseReasoningTimer();
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) {
      /*
       * Do not await cancellation: the upstream may be suspended in a slow
       * tool call. The UI must stop immediately; late events are ignored.
       */
      unawaited(subscription.cancel());
    }
    await _finalize(_build(MessageStatus.stopped), _onStopped);
  }

  Future<void> dispose() async {
    _disposed = true;
    _active = false;
    _finalized = true;
    _pauseReasoningTimer();
    _persistTimer?.cancel();
    _persistTimer = null;
    _pendingPersist = null;
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> _finalizeError(Object? error, {bool empty = false}) async {
    if (_finalized) return;

    _pauseReasoningTimer();

    final errorContent = empty
        ? _emptyResponseContent
        : _errorContentBuilder(error ?? 'Unknown error');
    final content = _answer.isEmpty
        ? errorContent
        : '${_answer.toString()}\n\n$errorContent';

    final message = _buildMessage(
      content,
      _reasoning.isEmpty ? null : _reasoning.toString(),
      MessageStatus.error,
    );
    await _finalize(message, _onError);
  }

  Future<void> _finalize(
    Message message,
    FutureOr<void> Function(Message message) callback,
  ) {
    if (_finalized) {
      return _finalizeFuture ?? Future<void>.value();
    }

    _finalized = true;
    _active = false;
    _pauseReasoningTimer();
    _persistTimer?.cancel();
    _persistTimer = null;
    _pendingPersist = null;

    final future = () async {
      await _subscription?.cancel();
      _subscription = null;

      if (_pendingImageSaves.isNotEmpty) {
        await Future.wait(List<Future<void>>.from(_pendingImageSaves));
      }

      final pendingPersist = _inFlightPersist;
      if (pendingPersist != null) {
        try {
          await pendingPersist;
        } catch (_) {}
      }

      final hydratedMessage =
          identical(message.attachments, _attachmentsSnapshot)
          ? message
          : message.copyWith(attachments: _attachmentsSnapshot);

      final externalizedMessage =
          await ComputerUsePreviewStore.externalizeMessage(hydratedMessage);

      try {
        await _conversationService.updateMessage(
          _conversationId,
          externalizedMessage,
        );
      } catch (_) {
        // Final persistence is best-effort; the UI callback still runs.
      }

      if (_prunedPreviewPaths.isNotEmpty) {
        final pruned = List<String>.from(_prunedPreviewPaths);
        _prunedPreviewPaths.clear();
        unawaited(
          _conversationService
              .cleanupUnreferencedPreviews(pruned)
              .catchError((Object _) {}),
        );
      }

      if (!_disposed) {
        await callback(externalizedMessage);
      }
    }();
    _finalizeFuture = future;
    return future;
  }

  static const int _maxRetainedPreviewFrames = 12;

  Future<void> _externalizeToolCallPreview({
    required String callId,
    required int fallbackIndex,
    required String base64Data,
    String? mimeType,
  }) async {
    final savedPath = await ComputerUsePreviewStore.saveBase64Preview(
      base64Data: base64Data,
      mimeType: mimeType,
    );
    if (savedPath == null) return;
    if (_disposed || _finalized) {
      unawaited(
        _conversationService
            .cleanupUnreferencedPreviews(<String>[savedPath])
            .catchError((Object _) {}),
      );
      return;
    }

    var idx = callId.isEmpty
        ? -1
        : _toolCalls.indexWhere((call) => call.id == callId);
    if (idx == -1 && fallbackIndex >= 0 && fallbackIndex < _toolCalls.length) {
      idx = fallbackIndex;
    }
    if (idx == -1) {
      _prunedPreviewPaths.add(savedPath);
      return;
    }
    final current = _toolCalls[idx];
    if (current.previewImageBase64 != base64Data) {
      _prunedPreviewPaths.add(savedPath);
      return;
    }

    _toolCalls[idx] = current.copyWith(
      previewImagePath: savedPath,
      clearPreviewBase64: true,
    );
    _toolCallsSnapshot = List<MessageToolCall>.unmodifiable(_toolCalls);
  }

  void _pruneOldPreviewImages() {
    var retained = 0;
    for (var i = _toolCalls.length - 1; i >= 0; i--) {
      if (!_toolCalls[i].hasPreviewImage) continue;
      retained++;
      if (retained > _maxRetainedPreviewFrames) {
        final existingPath = _toolCalls[i].previewImagePath;
        if (existingPath != null && existingPath.isNotEmpty) {
          _prunedPreviewPaths.add(existingPath);
        }
        _toolCalls[i] = _toolCalls[i].copyWith(clearPreviewImage: true);
      }
    }
  }

  void _emitToolUpdate() {
    _toolCallsSnapshot = List<MessageToolCall>.unmodifiable(_toolCalls);
    final message = _build(MessageStatus.sending);
    _onUpdate(message);
    _schedulePersist(message);
  }

  Message _build(MessageStatus status) {
    final answerStr = _cachedAnswer ??= _answer.toString();
    final reasoningStr = _reasoning.isEmpty
        ? null
        : (_cachedReasoning ??= _reasoning.toString());
    return _buildMessage(answerStr, reasoningStr, status);
  }

  void _startReasoningTimer() {
    _hasReasoningTiming = true;
    if (_reasoningSpanStart != null) return;
    _reasoningSpanStart = _clock();
    if (_reasoningTickInterval > Duration.zero) {
      _reasoningTickTimer?.cancel();
      _reasoningTickTimer = Timer.periodic(
        _reasoningTickInterval,
        (_) => _onReasoningTick(),
      );
    }
  }

  void _onReasoningTick() {
    if (!_active || _finalized || _reasoningSpanStart == null) {
      _reasoningTickTimer?.cancel();
      _reasoningTickTimer = null;
      return;
    }
    final durationMs = _currentReasoningDurationMs();
    if (durationMs == null) return;
    final rounded = roundReasoningDurationSeconds(durationMs);
    if (rounded != _lastEmittedReasoningSecond) {
      _lastEmittedReasoningSecond = rounded;
      _onUpdate(_build(MessageStatus.sending));
    }
  }

  void _pauseReasoningTimer() {
    _reasoningTickTimer?.cancel();
    _reasoningTickTimer = null;
    final start = _reasoningSpanStart;
    if (start == null) return;
    _reasoningSpanStart = null;
    final elapsed = _clock().difference(start).inMilliseconds;
    if (elapsed > 0) {
      _accumulatedReasoningMs += elapsed;
    }
  }

  int? _currentReasoningDurationMs() {
    if (!_hasReasoningTiming) return null;
    final start = _reasoningSpanStart;
    if (start == null) return _accumulatedReasoningMs;
    final elapsed = _clock().difference(start).inMilliseconds;
    return _accumulatedReasoningMs + (elapsed > 0 ? elapsed : 0);
  }

  Message _buildMessage(
    String content,
    String? reasoning,
    MessageStatus status,
  ) {
    var variants = _initialMessage.variants;
    var activeVariantIndex = _initialMessage.activeVariantIndex;
    final toolCalls = _toolCallsSnapshot;
    final reasoningDurationMs =
        reasoning == null || reasoning.isEmpty ? null : _currentReasoningDurationMs();

    if (variants.isNotEmpty) {
      final updated = List<MessageVariant>.from(variants);
      final index = activeVariantIndex.clamp(0, updated.length - 1);
      updated[index] = MessageVariant(
        content: content,
        reasoningContent: reasoning,
        reasoningDurationMs: reasoningDurationMs,
        tokenUsage: _tokenUsage,
        timestamp: _initialMessage.timestamp,
        status: status,
        attachments: _attachmentsSnapshot,
        toolCalls: toolCalls,
      );
      variants = updated;
      activeVariantIndex = index;
    }

    return Message(
      id: _initialMessage.id,
      content: content,
      reasoningContent: reasoning,
      reasoningDurationMs: reasoningDurationMs,
      tokenUsage: _tokenUsage,
      isUser: _initialMessage.isUser,
      timestamp: _initialMessage.timestamp,
      status: status,
      attachments: _attachmentsSnapshot,
      variants: variants,
      activeVariantIndex: activeVariantIndex,
      toolCalls: toolCalls,
    );
  }

  void _schedulePersist(Message message) {
    if (_finalized) return;

    final now = DateTime.now();
    final last = _lastPersistAt;

    /*
     * Leading edge: persist the first chunk immediately and at most one write
     * per interval thereafter. A trailing debounce would never fire during
     * continuous token streaming.
     */
    if (last == null || now.difference(last) >= _persistInterval) {
      _lastPersistAt = now;
      _persistTimer?.cancel();
      _persistTimer = null;
      _pendingPersist = null;
      _persist(message);
      return;
    }

    _pendingPersist = message;
    _persistTimer ??= Timer(_persistInterval - now.difference(last), () {
      _persistTimer = null;
      final pending = _pendingPersist;
      if (pending == null || _finalized) return;
      _pendingPersist = null;
      _lastPersistAt = DateTime.now();
      _persist(pending);
    });
  }

  void _persist(Message message) {
    final previous = _inFlightPersist;
    late final Future<void> next;
    next = (previous ?? Future<void>.value())
        .catchError((Object _) {})
        .then((_) async {
          if (_finalized) return;
          try {
            await _conversationService.updateMessage(_conversationId, message);
          } catch (_) {
            // Intermediate persistence failures are non-fatal.
          }
        })
        .whenComplete(() {
          if (identical(_inFlightPersist, next)) {
            _inFlightPersist = null;
          }
        });
    _inFlightPersist = next;
    unawaited(next);
  }
}
