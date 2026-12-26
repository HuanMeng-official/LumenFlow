import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

import '../settings_service.dart';
import 'sherpa_voice_runtime.dart';
import 'voice_audio_codec.dart';
import 'voice_model_catalog.dart';
import 'voice_model_manager.dart';

enum VoiceRecordingPhase { idle, recording, transcribing }

class VoiceRecordingState {
  const VoiceRecordingState({
    required this.phase,
    this.duration = Duration.zero,
    this.amplitude = 0.0,
    this.error,
  });

  static const VoiceRecordingState idle = VoiceRecordingState(
    phase: VoiceRecordingPhase.idle,
  );

  final VoiceRecordingPhase phase;
  final Duration duration;
  final double amplitude;
  final String? error;

  bool get isRecording => phase == VoiceRecordingPhase.recording;
  bool get isTranscribing => phase == VoiceRecordingPhase.transcribing;
  bool get isBusy => phase != VoiceRecordingPhase.idle;

  VoiceRecordingState copyWith({
    VoiceRecordingPhase? phase,
    Duration? duration,
    double? amplitude,
    String? error,
  }) {
    return VoiceRecordingState(
      phase: phase ?? this.phase,
      duration: duration ?? this.duration,
      amplitude: amplitude ?? this.amplitude,
      error: error,
    );
  }
}

class VoiceModelNotInstalledException implements Exception {
  const VoiceModelNotInstalledException(this.spec);

  final VoiceModelSpec spec;

  @override
  String toString() => 'Voice model ${spec.id} is not installed';
}

class VoicePermissionDeniedException implements Exception {
  const VoicePermissionDeniedException();

  @override
  String toString() => 'Microphone permission denied';
}

/// 跨平台本地语音输入服务。
///
/// 录音采集直接固定为 **16 kHz / 单声道 / 原始 PCM 流** 并实时转为内存 `Float32List`，
/// 与 Silero-VAD 和 Whisper-small (INT8) 的 16 kHz Float32 输入完全对齐，
/// 零临时 WAV 磁盘读写、零多余重采样。
class VoiceInputService {
  VoiceInputService._({
    SherpaVoiceRuntime? runtime,
    VoiceModelManager? modelManager,
    SettingsService? settingsService,
  }) : _runtime = runtime ?? SherpaVoiceRuntime.instance,
       _modelManager = modelManager ?? VoiceModelManager.instance,
       _settingsService = settingsService ?? SettingsService();

  static final VoiceInputService instance = VoiceInputService._();

  static const int targetSampleRate = 16000;
  static const int targetChannels = 1;

  /// Whisper 单次推理窗口硬上限为 30 秒；将每段送入 Whisper 的音频严格限制在 18 秒以内
  /// （Silero-VAD `maxSpeechDuration = 18.0s`，并在无 VAD 时于 15–20 秒区间寻能量低谷切分），
  /// 彻底避免长口述后半段被 Whisper 截断。
  static const double maxAsrSegmentSeconds = 18.0;
  static const double minFallbackSplitSeconds = 15.0;
  static const double maxFallbackSplitSeconds = 20.0;

  /// 单次最长录音采样上限（5 分钟 @ 16 kHz ≈ 19 MB Float32），防止忘关录音导致内存膨胀。
  static const int _maxBufferedSamples = targetSampleRate * 60 * 5;

  final SherpaVoiceRuntime _runtime;
  final VoiceModelManager _modelManager;
  final SettingsService _settingsService;

  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _pcmStreamSub;
  Timer? _durationTimer;
  DateTime? _startedAt;

  final List<Float32List> _floatChunks = <Float32List>[];
  int _totalBufferedSamples = 0;
  Uint8List? _carryBytes;
  int _capturedSampleRate = targetSampleRate;
  int _capturedChannels = targetChannels;
  int _lastAmplitudeEmitMs = 0;
  final Stopwatch _amplitudeClock = Stopwatch();

  final ValueNotifier<VoiceRecordingState> stateNotifier =
      ValueNotifier<VoiceRecordingState>(VoiceRecordingState.idle);

  VoiceRecordingState get state => stateNotifier.value;

  Future<bool> isAsrModelInstalled() async {
    final status = await _modelManager.inspectModel(
      VoiceModelCatalog.whisperSmallAsr,
    );
    return status.isInstalled;
  }

  /// 开始录音（16 kHz / 单声道 PCM 流 -> 直接转换为 Float32 内存缓冲）。
  Future<void> startRecording() async {
    if (state.isBusy) {
      throw StateError('VoiceInputService is already active (${state.phase})');
    }

    final asrStatus = await _modelManager.inspectModel(
      VoiceModelCatalog.whisperSmallAsr,
    );
    if (!asrStatus.isInstalled) {
      throw const VoiceModelNotInstalledException(
        VoiceModelCatalog.whisperSmallAsr,
      );
    }

    final recorder = _recorder ??= AudioRecorder();
    final hasPerm = await recorder.hasPermission();
    if (!hasPerm) {
      throw const VoicePermissionDeniedException();
    }

    _resetBuffers();
    _capturedSampleRate = targetSampleRate;
    _capturedChannels = targetChannels;

    // 监听硬件强制改写采样率/声道事件（常规设备维持 16kHz 单声道不触发重采样）
    await recorder.setOnConfigChanged((adjusted) {
      _capturedSampleRate = adjusted.sampleRate > 0
          ? adjusted.sampleRate
          : targetSampleRate;
      _capturedChannels = adjusted.numChannels > 0
          ? adjusted.numChannels
          : targetChannels;
    });

    final pcmStream = await recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: targetSampleRate,
        numChannels: targetChannels,
        autoGain: true,
        echoCancel: true,
        noiseSuppress: true,
      ),
    );

    _startedAt = DateTime.now();
    _amplitudeClock
      ..reset()
      ..start();
    _lastAmplitudeEmitMs = 0;

    stateNotifier.value = const VoiceRecordingState(
      phase: VoiceRecordingPhase.recording,
    );

    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final started = _startedAt;
      if (started == null || !state.isRecording) return;
      stateNotifier.value = state.copyWith(
        duration: DateTime.now().difference(started),
      );
    });

    await _pcmStreamSub?.cancel();
    _pcmStreamSub = pcmStream.listen(
      _onPcmChunk,
      onError: (_) {},
    );
  }

  void _onPcmChunk(Uint8List rawChunk) {
    if (!state.isRecording || rawChunk.isEmpty) return;

    // 合并上一块遗留的未对齐尾部字节，确保按帧（2 * channels 字节）对齐
    Uint8List aligned;
    final carry = _carryBytes;
    if (carry != null && carry.isNotEmpty) {
      aligned = Uint8List(carry.length + rawChunk.length);
      aligned.setRange(0, carry.length, carry);
      aligned.setRange(carry.length, aligned.length, rawChunk);
      _carryBytes = null;
    } else {
      aligned = rawChunk;
    }

    final frameBytes = 2 * _capturedChannels;
    final remainder = aligned.length % frameBytes;
    final usableLen = aligned.length - remainder;
    if (remainder > 0) {
      _carryBytes = Uint8List.fromList(aligned.sublist(usableLen));
    }
    if (usableLen <= 0) return;

    final slice = usableLen == aligned.length
        ? aligned
        : Uint8List.sublistView(aligned, 0, usableLen);
    final floats = VoiceAudioCodec.pcm16BytesToFloat32(
      slice,
      channels: _capturedChannels,
    );
    if (floats.isEmpty) return;

    final remainingCapacity = _maxBufferedSamples - _totalBufferedSamples;
    if (remainingCapacity > 0) {
      final accepted = floats.length <= remainingCapacity
          ? floats
          : Float32List.sublistView(floats, 0, remainingCapacity);
      _floatChunks.add(accepted);
      _totalBufferedSamples += accepted.length;
    }

    // 直接从当前 Float32 块计算实时 RMS 电平（每 90ms 更新一次 UI，无额外通道轮询）
    final nowMs = _amplitudeClock.elapsedMilliseconds;
    if (nowMs - _lastAmplitudeEmitMs >= 90) {
      _lastAmplitudeEmitMs = nowMs;
      var sumSq = 0.0;
      for (var i = 0; i < floats.length; i++) {
        final s = floats[i];
        sumSq += s * s;
      }
      final rms = math.sqrt(sumSq / floats.length);
      final db = rms > 1e-6 ? 20.0 * math.log(rms) / math.ln10 : -60.0;
      final normalized = ((db + 55.0) / 55.0).clamp(0.0, 1.0);
      stateNotifier.value = state.copyWith(amplitude: normalized);
    }
  }

  /// 停止录音，将内存中的 16 kHz 单声道 Float32 直接送入 Silero-VAD 与 Whisper-small (INT8) 离线转写。
  Future<String> stopAndTranscribe({String hotwords = ''}) async {
    if (!state.isRecording) return '';

    final recorder = _recorder;
    _stopTimers();

    stateNotifier.value = state.copyWith(
      phase: VoiceRecordingPhase.transcribing,
      amplitude: 0.0,
    );

    try {
      await recorder?.stop();
      await _pcmStreamSub?.cancel();
      _pcmStreamSub = null;

      if (_totalBufferedSamples < 1600) {
        // 少于 0.1 秒的音频无需转写
        return '';
      }

      final captured = _mergeBufferedFloat32();
      _resetBuffers();

      // 常规情况下采集端已固定为 16 kHz 单声道 Float32，零重采样直通 VAD 与 Whisper；
      // 仅当硬件驱动强制改写了采样率时才做兜底重采样。
      final samples16k = _capturedSampleRate == targetSampleRate
          ? captured
          : VoiceAudioCodec.resampleMonoFloat32(
              captured,
              fromSampleRate: _capturedSampleRate,
              toSampleRate: targetSampleRate,
            );

      // 按 Silero-VAD（maxSpeechDuration = 18s）或无 VAD 时的 15–20s 低谷切段，
      // 保证送入 Whisper 的每一段严格短于 30 秒窗口上限，逐段转写后拼接。
      final useVad = await _settingsService.getVoiceUseVad();
      final asrChunks = await _segmentSpeechForAsr(
        samples16k,
        useVad: useVad,
      );

      if (_runtime.activeAsrConfig == null) {
        await _modelManager.activateAsrModel(
          VoiceModelCatalog.whisperSmallAsr,
          hotwords: hotwords,
        );
      }

      final transcripts = <String>[];
      for (final chunk in asrChunks) {
        if (chunk.length < 1600) continue;
        final result = await _runtime.transcribeSamples(
          chunk,
          sampleRate: targetSampleRate,
        );
        final text = result.text.trim();
        if (text.isNotEmpty) {
          transcripts.add(text);
        }
      }
      return joinSegmentTranscripts(transcripts);
    } finally {
      _resetBuffers();
      _startedAt = null;
      stateNotifier.value = VoiceRecordingState.idle;
    }
  }

  /// 取消当前录音并立即释放内存缓冲。
  Future<void> cancelRecording() async {
    _stopTimers();
    await _pcmStreamSub?.cancel();
    _pcmStreamSub = null;
    try {
      await _recorder?.cancel();
    } catch (_) {}
    _resetBuffers();
    _startedAt = null;
    stateNotifier.value = VoiceRecordingState.idle;
  }

  Float32List _mergeBufferedFloat32() {
    if (_floatChunks.length == 1) return _floatChunks.first;
    final merged = Float32List(_totalBufferedSamples);
    var offset = 0;
    for (final chunk in _floatChunks) {
      merged.setRange(offset, offset + chunk.length, chunk);
      offset += chunk.length;
    }
    return merged;
  }

  void _resetBuffers() {
    _floatChunks.clear();
    _totalBufferedSamples = 0;
    _carryBytes = null;
  }

  Future<List<Float32List>> _segmentSpeechForAsr(
    Float32List samples16k, {
    required bool useVad,
  }) async {
    if (useVad) {
      try {
        final vadStatus = await _modelManager.inspectModel(
          VoiceModelCatalog.sileroVad,
        );
        if (vadStatus.isInstalled) {
          if (_runtime.activeVadConfig == null) {
            await _modelManager.activateVadModel(VoiceModelCatalog.sileroVad);
          }
          final segments = await _runtime.detectSpeechSegments(
            samples16k,
            sampleRate: targetSampleRate,
          );
          if (segments.isNotEmpty) {
            return packSpeechSegmentsForWindow(
              segments.map((s) => s.samples).toList(growable: false),
              sampleRate: targetSampleRate,
            );
          }
        }
      } catch (_) {
        // VAD 失败时安全回退到能量低谷切段
      }
    }
    return splitAudioForWhisperWindow(
      samples16k,
      sampleRate: targetSampleRate,
    );
  }

  /// 将 Silero-VAD 切出的多段人声打包为严格 `<= maxWindowSeconds`（默认 18s）的批次，
  /// 短停顿相邻段适当合并以保留 Whisper 上下文，超长段自动再按能量低谷二次切分。
  @visibleForTesting
  static List<Float32List> packSpeechSegmentsForWindow(
    List<Float32List> segments, {
    int sampleRate = targetSampleRate,
    double maxWindowSeconds = maxAsrSegmentSeconds,
  }) {
    final maxSamples = (sampleRate * maxWindowSeconds).round();
    final paddingSamples = (sampleRate * 0.15).round(); // 150ms 段间缓冲
    final packed = <Float32List>[];
    final batch = <Float32List>[];
    var batchSamples = 0;

    void flushBatch() {
      if (batch.isEmpty) return;
      if (batch.length == 1) {
        packed.add(batch.first);
      } else {
        final merged = Float32List(batchSamples);
        var offset = 0;
        for (var i = 0; i < batch.length; i++) {
          final seg = batch[i];
          merged.setRange(offset, offset + seg.length, seg);
          offset += seg.length;
          if (i + 1 < batch.length) {
            offset += paddingSamples;
          }
        }
        packed.add(merged);
      }
      batch.clear();
      batchSamples = 0;
    }

    for (final seg in segments) {
      if (seg.isEmpty) continue;
      if (seg.length > maxSamples) {
        flushBatch();
        packed.addAll(
          splitAudioForWhisperWindow(
            seg,
            sampleRate: sampleRate,
            minSeconds: minFallbackSplitSeconds,
            maxSeconds: maxWindowSeconds,
          ),
        );
        continue;
      }
      final added = batch.isEmpty ? seg.length : (paddingSamples + seg.length);
      if (batch.isNotEmpty && batchSamples + added > maxSamples) {
        flushBatch();
      }
      batch.add(seg);
      batchSamples += batch.length == 1 ? seg.length : (paddingSamples + seg.length);
    }
    flushBatch();
    return packed;
  }

  /// 无 VAD 或单段超长时的兜底切分：在 `[minSeconds, maxSeconds]`（默认 15–20s）区间内
  /// 搜索 50ms 能量最低点切分，既避免截断字音，又严格保证单段远低于 Whisper 30s 上限。
  @visibleForTesting
  static List<Float32List> splitAudioForWhisperWindow(
    Float32List samples, {
    int sampleRate = targetSampleRate,
    double minSeconds = minFallbackSplitSeconds,
    double maxSeconds = maxFallbackSplitSeconds,
  }) {
    final maxSamples = (sampleRate * maxSeconds).round();
    if (samples.length <= maxSamples) {
      return <Float32List>[samples];
    }

    final minSamples = (sampleRate * minSeconds).round().clamp(1, maxSamples);
    final windowSize = (sampleRate * 0.05).round().clamp(160, 1600); // 50ms 滑窗
    final chunks = <Float32List>[];
    var start = 0;

    while (start < samples.length) {
      final remaining = samples.length - start;
      if (remaining <= maxSamples) {
        chunks.add(Float32List.sublistView(samples, start, samples.length));
        break;
      }

      final searchFrom = start + minSamples;
      final searchTo = start + maxSamples;
      var bestCut = searchTo;
      var minEnergy = double.infinity;

      for (
        var pos = searchFrom;
        pos + windowSize <= searchTo;
        pos += windowSize
      ) {
        var energy = 0.0;
        for (var i = pos; i < pos + windowSize; i++) {
          final v = samples[i];
          energy += v * v;
        }
        if (energy < minEnergy) {
          minEnergy = energy;
          bestCut = pos + (windowSize ~/ 2);
        }
      }

      chunks.add(Float32List.sublistView(samples, start, bestCut));
      start = bestCut;
    }
    return chunks;
  }

  /// 智能拼接多段 Whisper 转写文本（英文/数字交界补空格，中日韩之间直接衔接）。
  @visibleForTesting
  static String joinSegmentTranscripts(List<String> parts) {
    final buffer = StringBuffer();
    for (final raw in parts) {
      final piece = raw.trim();
      if (piece.isEmpty) continue;
      if (buffer.isEmpty) {
        buffer.write(piece);
        continue;
      }
      final prev = buffer.toString();
      final needsSpace =
          RegExp(r'[A-Za-z0-9.,!?;:]$').hasMatch(prev) &&
          RegExp(r'^[A-Za-z0-9]').hasMatch(piece);
      if (needsSpace) {
        buffer.write(' ');
      }
      buffer.write(piece);
    }
    return buffer.toString().trim();
  }

  void _stopTimers() {
    _durationTimer?.cancel();
    _durationTimer = null;
    _amplitudeClock.stop();
  }

  Future<void> dispose() async {
    await cancelRecording();
    try {
      await _recorder?.dispose();
    } catch (_) {}
    _recorder = null;
  }
}
