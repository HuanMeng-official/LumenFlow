import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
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

/// 跨平台本地语音输入服务（`record` 麦克风采集 -> 可选 Silero VAD 静音裁剪 -> Qwen3-ASR 离线转写）。
class VoiceInputService {
  VoiceInputService._({
    SherpaVoiceRuntime? runtime,
    VoiceModelManager? modelManager,
    SettingsService? settingsService,
  }) : _runtime = runtime ?? SherpaVoiceRuntime.instance,
       _modelManager = modelManager ?? VoiceModelManager.instance,
       _settingsService = settingsService ?? SettingsService();

  static final VoiceInputService instance = VoiceInputService._();

  final SherpaVoiceRuntime _runtime;
  final VoiceModelManager _modelManager;
  final SettingsService _settingsService;

  AudioRecorder? _recorder;
  StreamSubscription<Amplitude>? _amplitudeSub;
  Timer? _durationTimer;
  DateTime? _startedAt;
  String? _currentRecordingPath;

  final ValueNotifier<VoiceRecordingState> stateNotifier =
      ValueNotifier<VoiceRecordingState>(VoiceRecordingState.idle);

  VoiceRecordingState get state => stateNotifier.value;

  Future<bool> isAsrModelInstalled() async {
    final status = await _modelManager.inspectModel(VoiceModelCatalog.qwen3Asr);
    return status.isInstalled;
  }

  /// 开始录音（16 kHz 单声道 WAV，匹配 Qwen3-ASR / Silero VAD 输入格式）。
  Future<void> startRecording() async {
    if (state.isBusy) {
      throw StateError('VoiceInputService is already active (${state.phase})');
    }

    final asrStatus = await _modelManager.inspectModel(
      VoiceModelCatalog.qwen3Asr,
    );
    if (!asrStatus.isInstalled) {
      throw const VoiceModelNotInstalledException(VoiceModelCatalog.qwen3Asr);
    }

    final recorder = _recorder ??= AudioRecorder();
    final hasPerm = await recorder.hasPermission();
    if (!hasPerm) {
      throw const VoicePermissionDeniedException();
    }

    final filePath = p.join(
      Directory.systemTemp.path,
      'lumen_voice_in_${DateTime.now().microsecondsSinceEpoch}.wav',
    );
    _currentRecordingPath = filePath;

    await recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
        autoGain: true,
        echoCancel: true,
        noiseSuppress: true,
      ),
      path: filePath,
    );

    _startedAt = DateTime.now();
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

    await _amplitudeSub?.cancel();
    _amplitudeSub = recorder
        .onAmplitudeChanged(const Duration(milliseconds: 90))
        .listen(
          (amp) {
            if (!state.isRecording) return;
            // dBFS 典型区间 [-55, 0] 归一化为 [0, 1]
            final normalized = ((amp.current + 55.0) / 55.0).clamp(0.0, 1.0);
            stateNotifier.value = state.copyWith(amplitude: normalized);
          },
          onError: (_) {},
        );
  }

  /// 停止录音并在后台 Isolate 中使用 Qwen3-ASR 完成离线转写。
  Future<String> stopAndTranscribe({String hotwords = ''}) async {
    if (!state.isRecording) return '';

    final recorder = _recorder;
    final recordedPath = _currentRecordingPath;
    _stopTimersAndListeners();

    stateNotifier.value = state.copyWith(
      phase: VoiceRecordingPhase.transcribing,
      amplitude: 0.0,
    );

    String? outputPath;
    try {
      outputPath = await recorder?.stop() ?? recordedPath;
      if (outputPath == null || outputPath.isEmpty) {
        return '';
      }

      final wavFile = File(outputPath);
      if (!await wavFile.exists()) {
        return '';
      }
      final wavBytes = await wavFile.readAsBytes();
      if (wavBytes.length <= 44) {
        return '';
      }

      final decoded = VoiceAudioCodec.decodeWav(wavBytes);
      var samples16k = decoded.sampleRate == 16000
          ? decoded.samples
          : VoiceAudioCodec.resampleMonoFloat32(
              decoded.samples,
              fromSampleRate: decoded.sampleRate,
              toSampleRate: 16000,
            );

      if (samples16k.length < 1600) {
        // 少于 0.1 秒的音频无需转写
        return '';
      }

      // 如开启 VAD 且 Silero VAD 模型已安装，先裁掉首尾长静音段
      final useVad = await _settingsService.getVoiceUseVad();
      if (useVad) {
        samples16k = await _tryTrimWithVad(samples16k);
      }

      if (_runtime.activeAsrConfig == null) {
        await _modelManager.activateAsrModel(
          VoiceModelCatalog.qwen3Asr,
          hotwords: hotwords,
        );
      }

      final result = await _runtime.transcribeSamples(
        samples16k,
        sampleRate: 16000,
      );
      return result.text.trim();
    } finally {
      _currentRecordingPath = null;
      _startedAt = null;
      stateNotifier.value = VoiceRecordingState.idle;
      await _safeDeleteFile(outputPath ?? recordedPath);
    }
  }

  /// 取消当前录音并立即清理临时音频文件。
  Future<void> cancelRecording() async {
    final recordedPath = _currentRecordingPath;
    _stopTimersAndListeners();
    try {
      await _recorder?.cancel();
    } catch (_) {}
    _currentRecordingPath = null;
    _startedAt = null;
    stateNotifier.value = VoiceRecordingState.idle;
    await _safeDeleteFile(recordedPath);
  }

  Future<Float32List> _tryTrimWithVad(Float32List samples16k) async {
    try {
      final vadStatus = await _modelManager.inspectModel(
        VoiceModelCatalog.sileroVad,
      );
      if (!vadStatus.isInstalled) return samples16k;

      if (_runtime.activeVadConfig == null) {
        await _modelManager.activateVadModel(VoiceModelCatalog.sileroVad);
      }
      final segments = await _runtime.detectSpeechSegments(
        samples16k,
        sampleRate: 16000,
      );
      if (segments.isEmpty) {
        // 若 VAD 未检出语音段（如音量偏小），回退原音频由 Qwen3-ASR 兜底
        return samples16k;
      }

      const paddingSamples = 2400; // 每段间插入 150ms 静音缓冲
      final totalLen = segments.fold<int>(
        0,
        (acc, seg) => acc + seg.samples.length + paddingSamples,
      );
      final merged = Float32List(totalLen);
      var offset = 0;
      for (final seg in segments) {
        merged.setRange(offset, offset + seg.samples.length, seg.samples);
        offset += seg.samples.length + paddingSamples;
      }
      return merged;
    } catch (_) {
      return samples16k;
    }
  }

  void _stopTimersAndListeners() {
    _durationTimer?.cancel();
    _durationTimer = null;
    unawaited(_amplitudeSub?.cancel());
    _amplitudeSub = null;
  }

  Future<void> _safeDeleteFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  Future<void> dispose() async {
    await cancelRecording();
    try {
      await _recorder?.dispose();
    } catch (_) {}
    _recorder = null;
  }
}
