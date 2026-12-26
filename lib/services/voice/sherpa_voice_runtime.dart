import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import 'sherpa_voice_worker.dart';
import 'voice_audio_codec.dart';
import 'voice_ort_config.dart';
import 'voice_runtime_models.dart';

/// 本地离线语音运行时门面（封装内嵌 `sherpa_onnx` 原生库与常驻后台 Worker Isolate）。
///
/// 职责：
/// 1. 懒启动并保活独立语音推理 Isolate，彻底将模型加载、ASR、TTS 与 VAD 从 UI 线程卸载；
/// 2. 提供运行时健康探测（`probeRuntime`），返回内嵌 `sherpa-onnx` 与 `onnxruntime` 版本号；
/// 3. 统一管理本地 ASR / TTS / VAD 模型的加载、热切换、卸载与异常崩溃后的自愈重启。
class SherpaVoiceRuntime {
  SherpaVoiceRuntime._([this._nativeLibraryDir, this._cpuConfigDirectoryPath]);

  static final SherpaVoiceRuntime instance = SherpaVoiceRuntime._();

  @visibleForTesting
  factory SherpaVoiceRuntime.forTesting({
    String? nativeLibraryDir,
    String? cpuConfigDirectoryPath,
  }) {
    return SherpaVoiceRuntime._(nativeLibraryDir, cpuConfigDirectoryPath);
  }

  final String? _nativeLibraryDir;
  final String? _cpuConfigDirectoryPath;

  Isolate? _workerIsolate;
  SendPort? _workerSendPort;
  ReceivePort? _receivePort;
  ReceivePort? _exitPort;
  Future<void>? _spawnFuture;

  int _generation = 0;
  int _nextRequestId = 1;
  final Map<int, Completer<Object?>> _pending = <int, Completer<Object?>>{};

  SherpaRuntimeInfo? _lastInfo;
  SherpaAsrModelConfig? _activeAsrConfig;
  SherpaTtsModelConfig? _activeTtsConfig;
  SherpaVadModelConfig? _activeVadConfig;

  /// 最近一次已知的运行时状态快照。
  SherpaRuntimeInfo? get lastInfo => _lastInfo;
  SherpaAsrModelConfig? get activeAsrConfig => _activeAsrConfig;
  SherpaTtsModelConfig? get activeTtsConfig => _activeTtsConfig;
  SherpaVadModelConfig? get activeVadConfig => _activeVadConfig;

  Future<void> _ensureWorkerStarted() {
    if (_workerSendPort != null) return Future<void>.value();
    final inFlight = _spawnFuture;
    if (inFlight != null) return inFlight;

    final future = _spawnWorker();
    _spawnFuture = future;
    return future.whenComplete(() {
      if (identical(_spawnFuture, future)) {
        _spawnFuture = null;
      }
    });
  }

  Future<void> _spawnWorker() async {
    final gen = ++_generation;
    final receivePort = ReceivePort();
    final exitPort = ReceivePort();
    final readyCompleter = Completer<SendPort>();

    receivePort.listen((Object? message) {
      if (gen != _generation) return;
      if (message is SendPort && !readyCompleter.isCompleted) {
        readyCompleter.complete(message);
        return;
      }
      if (message is List && message.length >= 3) {
        final id = message[0] as int;
        final ok = message[1] as bool;
        final completer = _pending.remove(id);
        if (completer == null || completer.isCompleted) return;
        if (ok) {
          completer.complete(message[2]);
        } else {
          final errText = message[2]?.toString() ?? 'Sherpa voice worker error';
          final stackText = message.length > 3 ? message[3]?.toString() : null;
          completer.completeError(
            StateError(errText),
            stackText != null && stackText.isNotEmpty
                ? StackTrace.fromString(stackText)
                : StackTrace.current,
          );
        }
      }
    });

    exitPort.listen((_) {
      if (gen != _generation) return;
      _resetAfterCrash('Sherpa voice worker exited unexpectedly');
    });

    String? cpuConfigPath;
    try {
      cpuConfigPath = await VoiceOrtConfig.ensureCpuConfigFile(
        directoryPath: _cpuConfigDirectoryPath,
      );
    } catch (_) {
      cpuConfigPath = null;
    }

    try {
      final isolate = await Isolate.spawn<List<Object?>>(
        sherpaVoiceWorkerEntryPoint,
        <Object?>[receivePort.sendPort, _nativeLibraryDir, cpuConfigPath],
        onExit: exitPort.sendPort,
        debugName: 'LumenFlowSherpaVoiceWorker',
      );
      final sendPort = await readyCompleter.future.timeout(
        const Duration(seconds: 15),
      );
      if (gen != _generation) {
        isolate.kill(priority: Isolate.immediate);
        receivePort.close();
        exitPort.close();
        throw StateError('Sherpa voice runtime was disposed during startup');
      }
      _workerIsolate = isolate;
      _workerSendPort = sendPort;
      _receivePort = receivePort;
      _exitPort = exitPort;
    } catch (error) {
      receivePort.close();
      exitPort.close();
      rethrow;
    }
  }

  void _resetAfterCrash(String reason) {
    _workerIsolate = null;
    _workerSendPort = null;
    _receivePort?.close();
    _receivePort = null;
    _exitPort?.close();
    _exitPort = null;
    _activeAsrConfig = null;
    _activeTtsConfig = null;
    _activeVadConfig = null;
    final pending = Map<int, Completer<Object?>>.of(_pending);
    _pending.clear();
    for (final completer in pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(StateError(reason));
      }
    }
  }

  Future<T> _invoke<T>(String op, [List<Object?> args = const <Object?>[]]) async {
    await _ensureWorkerStarted();
    final port = _workerSendPort;
    if (port == null) {
      throw StateError('Sherpa voice worker is not running');
    }
    final id = _nextRequestId++;
    final completer = Completer<Object?>();
    _pending[id] = completer;
    port.send(<Object?>[id, op, args]);
    final result = await completer.future;
    return result as T;
  }

  /// 探测内嵌 `sherpa_onnx` 原生库可用性与版本号。
  Future<SherpaRuntimeInfo> probeRuntime() async {
    final map = await _invoke<Map<Object?, Object?>>('probe');
    final info = SherpaRuntimeInfo.fromMap(map);
    _lastInfo = info;
    return info;
  }

  /// 加载（或热切换）本地离线 ASR 模型。
  Future<SherpaRuntimeInfo> loadAsrModel(SherpaAsrModelConfig config) async {
    final map = await _invoke<Map<Object?, Object?>>(
      'load_asr',
      <Object?>[config.toMap()],
    );
    final info = SherpaRuntimeInfo.fromMap(map);
    _lastInfo = info;
    _activeAsrConfig = config;
    return info;
  }

  /// 卸载当前 ASR 模型以释放内存。
  Future<SherpaRuntimeInfo> unloadAsrModel() async {
    if (_workerSendPort == null) {
      _activeAsrConfig = null;
      return _lastInfo ?? const SherpaRuntimeInfo(isAvailable: false);
    }
    final map = await _invoke<Map<Object?, Object?>>('unload_asr');
    final info = SherpaRuntimeInfo.fromMap(map);
    _lastInfo = info;
    _activeAsrConfig = null;
    return info;
  }

  /// 将单声道 Float32 音频转写为文本（自动按需重采样至模型采样率）。
  Future<VoiceTranscriptionResult> transcribeSamples(
    Float32List samples, {
    int sampleRate = 16000,
  }) async {
    if (samples.isEmpty) {
      return const VoiceTranscriptionResult(text: '');
    }
    final bytes = samples.buffer.asUint8List(
      samples.offsetInBytes,
      samples.lengthInBytes,
    );
    final transferable = TransferableTypedData.fromList(<Uint8List>[bytes]);
    final map = await _invoke<Map<Object?, Object?>>(
      'transcribe',
      <Object?>[transferable, sampleRate],
    );
    return VoiceTranscriptionResult.fromMap(map);
  }

  /// 将小端 PCM16 字节流转写为文本。
  Future<VoiceTranscriptionResult> transcribePcm16(
    Uint8List pcmBytes, {
    int sampleRate = 16000,
    int channels = 1,
  }) {
    final samples = VoiceAudioCodec.pcm16BytesToFloat32(
      pcmBytes,
      channels: channels,
    );
    return transcribeSamples(samples, sampleRate: sampleRate);
  }

  /// 将 WAV 文件字节流转写为文本。
  Future<VoiceTranscriptionResult> transcribeWav(Uint8List wavBytes) {
    final decoded = VoiceAudioCodec.decodeWav(wavBytes);
    return transcribeSamples(decoded.samples, sampleRate: decoded.sampleRate);
  }

  /// 加载（或热切换）本地离线 TTS 模型。
  Future<SherpaRuntimeInfo> loadTtsModel(SherpaTtsModelConfig config) async {
    final map = await _invoke<Map<Object?, Object?>>(
      'load_tts',
      <Object?>[config.toMap()],
    );
    final info = SherpaRuntimeInfo.fromMap(map);
    _lastInfo = info;
    _activeTtsConfig = config;
    return info;
  }

  /// 卸载当前 TTS 模型以释放内存。
  Future<SherpaRuntimeInfo> unloadTtsModel() async {
    if (_workerSendPort == null) {
      _activeTtsConfig = null;
      return _lastInfo ?? const SherpaRuntimeInfo(isAvailable: false);
    }
    final map = await _invoke<Map<Object?, Object?>>('unload_tts');
    final info = SherpaRuntimeInfo.fromMap(map);
    _lastInfo = info;
    _activeTtsConfig = null;
    return info;
  }

  /// 使用当前已加载的本地 TTS 模型将文本合成为 Float32 采样与 WAV 字节流。
  ///
  /// - Supertonic 3：可通过 [language]（31 门语种）与 [numSteps] 控制语种与采样步数；
  /// - ZipVoice-Distill：可通过 [referenceAudio] / [referenceSampleRate] / [referenceText] 与 [numSteps] 实现零样本声音克隆。
  Future<VoiceSynthesisResult> synthesize(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
    String? language,
    int numSteps = 5,
    Float32List? referenceAudio,
    int referenceSampleRate = 0,
    String referenceText = '',
  }) async {
    TransferableTypedData? refTransfer;
    if (referenceAudio != null && referenceAudio.isNotEmpty) {
      final refBytes = referenceAudio.buffer.asUint8List(
        referenceAudio.offsetInBytes,
        referenceAudio.lengthInBytes,
      );
      refTransfer = TransferableTypedData.fromList(<Uint8List>[refBytes]);
    }
    final map = await _invoke<Map<Object?, Object?>>(
      'synthesize',
      <Object?>[
        text,
        speakerId,
        speed,
        language,
        numSteps,
        refTransfer,
        referenceSampleRate,
        referenceText,
      ],
    );
    final sampleBytes = (map['samples']! as TransferableTypedData)
        .materialize()
        .asUint8List();
    final samples = sampleBytes.isEmpty
        ? Float32List(0)
        : sampleBytes.buffer.asFloat32List(
            sampleBytes.offsetInBytes,
            sampleBytes.lengthInBytes ~/ 4,
          );
    final wavBytes = (map['wavBytes']! as TransferableTypedData)
        .materialize()
        .asUint8List();
    final sampleRate = map['sampleRate'] as int? ?? 0;
    final elapsedMs = map['elapsedMs'] as int? ?? 0;
    return VoiceSynthesisResult(
      samples: samples,
      sampleRate: sampleRate,
      wavBytes: wavBytes,
      elapsedMs: elapsedMs,
    );
  }

  /// 加载本地 VAD（语音活动检测）模型。
  Future<SherpaRuntimeInfo> loadVadModel(SherpaVadModelConfig config) async {
    final map = await _invoke<Map<Object?, Object?>>(
      'load_vad',
      <Object?>[config.toMap()],
    );
    final info = SherpaRuntimeInfo.fromMap(map);
    _lastInfo = info;
    _activeVadConfig = config;
    return info;
  }

  /// 卸载当前 VAD 模型。
  Future<SherpaRuntimeInfo> unloadVadModel() async {
    if (_workerSendPort == null) {
      _activeVadConfig = null;
      return _lastInfo ?? const SherpaRuntimeInfo(isAvailable: false);
    }
    final map = await _invoke<Map<Object?, Object?>>('unload_vad');
    final info = SherpaRuntimeInfo.fromMap(map);
    _lastInfo = info;
    _activeVadConfig = null;
    return info;
  }

  /// 送入一段音频检测有效人声片段。
  Future<List<VoiceSpeechSegment>> detectSpeechSegments(
    Float32List samples, {
    int sampleRate = 16000,
    bool flush = true,
  }) async {
    final bytes = samples.buffer.asUint8List(
      samples.offsetInBytes,
      samples.lengthInBytes,
    );
    final transferable = TransferableTypedData.fromList(<Uint8List>[bytes]);
    final rawList = await _invoke<List<Object?>>(
      'vad_detect',
      <Object?>[transferable, sampleRate, flush],
    );
    return rawList
        .cast<Map<Object?, Object?>>()
        .map((item) {
          final segBytes = (item['samples']! as TransferableTypedData)
              .materialize()
              .asUint8List();
          final segSamples = segBytes.isEmpty
              ? Float32List(0)
              : segBytes.buffer.asFloat32List(
                  segBytes.offsetInBytes,
                  segBytes.lengthInBytes ~/ 4,
                );
          return VoiceSpeechSegment(
            samples: segSamples,
            startSample: item['startSample'] as int? ?? 0,
            sampleRate: item['sampleRate'] as int? ?? 16000,
          );
        })
        .toList(growable: false);
  }

  /// 重置 VAD 内部滑动状态（开始新一轮录音前调用）。
  Future<void> resetVad() async {
    if (_workerSendPort == null) return;
    await _invoke<void>('vad_reset');
  }

  /// 关闭后台语音 Worker Isolate 并释放所有原生 C++ 模型句柄。
  Future<void> dispose() async {
    final port = _workerSendPort;
    final isolate = _workerIsolate;
    final receivePort = _receivePort;
    final exitPort = _exitPort;

    if (port != null) {
      try {
        await _invoke<void>('shutdown').timeout(const Duration(seconds: 3));
      } catch (_) {}
    }

    _generation++;
    _workerSendPort = null;
    _workerIsolate = null;
    _receivePort = null;
    _exitPort = null;
    _activeAsrConfig = null;
    _activeTtsConfig = null;
    _activeVadConfig = null;

    receivePort?.close();
    exitPort?.close();
    isolate?.kill(priority: Isolate.immediate);

    final pending = Map<int, Completer<Object?>>.of(_pending);
    _pending.clear();
    for (final completer in pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('Sherpa voice runtime disposed'));
      }
    }
  }
}
