import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'voice_audio_codec.dart';
import 'voice_ort_config.dart';
import 'voice_runtime_models.dart';

/// 专属后台语音推理 Worker Isolate 入口点。
///
/// 所有 `sherpa_onnx` 原生 FFI 绑定初始化、模型权重加载、ASR 转写、TTS 合成
/// 与 VAD 检测全部在此常驻 Isolate 内串行执行，彻底避免阻塞 Flutter UI 线程，
/// 并集中管理 C++ 堆对象生命周期（切换模型或关闭时自动 `.free()`）。
void sherpaVoiceWorkerEntryPoint(List<Object?> initMessage) {
  final replyPort = initMessage[0]! as SendPort;
  final nativeLibraryDir = initMessage.length > 1
      ? initMessage[1] as String?
      : null;
  final cpuConfigPath = initMessage.length > 2
      ? initMessage[2] as String?
      : null;

  final commandPort = ReceivePort();
  final worker = _SherpaVoiceWorker(
    nativeLibraryDir: nativeLibraryDir,
    cpuConfigPath: cpuConfigPath,
  );

  replyPort.send(commandPort.sendPort);

  commandPort.listen((Object? raw) {
    if (raw is! List || raw.length < 3) return;
    final id = raw[0] as int;
    final op = raw[1] as String;
    final args = raw[2] as List<Object?>;

    if (op == 'shutdown') {
      worker.dispose();
      replyPort.send(<Object?>[id, true, null]);
      commandPort.close();
      return;
    }

    try {
      final result = worker.handle(op, args);
      replyPort.send(<Object?>[id, true, result]);
    } catch (error, stackTrace) {
      replyPort.send(<Object?>[
        id,
        false,
        error.toString(),
        stackTrace.toString(),
      ]);
    }
  });
}

class _SherpaVoiceWorker {
  _SherpaVoiceWorker({this.nativeLibraryDir, this.cpuConfigPath});

  final String? nativeLibraryDir;
  final String? cpuConfigPath;

  bool _bindingsInitialized = false;
  String? _initError;

  sherpa.OfflineRecognizer? _asr;
  int _asrSampleRate = 16000;

  sherpa.OfflineTts? _tts;
  SherpaTtsModelType? _ttsModelType;
  int _ttsSampleRate = 0;
  int _ttsNumSpeakers = 0;

  sherpa.VoiceActivityDetector? _vad;
  int _vadSampleRate = 16000;

  bool _ensureBindings() {
    if (_bindingsInitialized) return true;
    try {
      // Windows 系统自带陈旧的 C:\Windows\System32\onnxruntime.dll (1.10.x)，
      // 在指定 nativeLibraryDir（如测试或非 exe 同目录加载）时先预加载同目录新版
      // onnxruntime.dll，避免 Windows 加载器错命中 System32 旧版。
      if (Platform.isWindows &&
          nativeLibraryDir != null &&
          nativeLibraryDir!.isNotEmpty) {
        final providersDll = File(
          p.join(nativeLibraryDir!, 'onnxruntime_providers_shared.dll'),
        );
        if (providersDll.existsSync()) {
          DynamicLibrary.open(providersDll.path);
        }
        final ortDll = File(p.join(nativeLibraryDir!, 'onnxruntime.dll'));
        if (ortDll.existsSync()) {
          DynamicLibrary.open(ortDll.path);
        }
      }
      sherpa.initBindings(nativeLibraryDir);
      _bindingsInitialized = true;
      _initError = null;
      return true;
    } catch (error) {
      _initError = error.toString();
      return false;
    }
  }

  Object? handle(String op, List<Object?> args) {
    switch (op) {
      case 'probe':
        return _probe().toMap();
      case 'load_asr':
        final config = SherpaAsrModelConfig.fromMap(
          args[0]! as Map<Object?, Object?>,
        );
        return _loadAsr(config).toMap();
      case 'unload_asr':
        _unloadAsr();
        return _buildRuntimeInfo().toMap();
      case 'transcribe':
        final transferable = args[0]! as TransferableTypedData;
        final sampleRate = args[1]! as int;
        return _transcribe(transferable, sampleRate).toMap();
      case 'load_tts':
        final config = SherpaTtsModelConfig.fromMap(
          args[0]! as Map<Object?, Object?>,
        );
        return _loadTts(config).toMap();
      case 'unload_tts':
        _unloadTts();
        return _buildRuntimeInfo().toMap();
      case 'synthesize':
        final text = args[0]! as String;
        final speakerId = args[1]! as int;
        final speed = (args[2]! as num).toDouble();
        final language = args.length > 3 ? args[3] as String? : null;
        final numSteps = args.length > 4 ? (args[4] as int? ?? 5) : 5;
        final refAudioTransfer = args.length > 5
            ? args[5] as TransferableTypedData?
            : null;
        final refSampleRate = args.length > 6 ? (args[6] as int? ?? 0) : 0;
        final refText = args.length > 7 ? (args[7] as String? ?? '') : '';
        return _synthesize(
          text: text,
          speakerId: speakerId,
          speed: speed,
          language: language,
          numSteps: numSteps,
          referenceAudioTransfer: refAudioTransfer,
          referenceSampleRate: refSampleRate,
          referenceText: refText,
        );
      case 'load_vad':
        final config = SherpaVadModelConfig.fromMap(
          args[0]! as Map<Object?, Object?>,
        );
        return _loadVad(config).toMap();
      case 'unload_vad':
        _unloadVad();
        return _buildRuntimeInfo().toMap();
      case 'vad_detect':
        final transferable = args[0]! as TransferableTypedData;
        final sampleRate = args[1]! as int;
        final flush = args[2]! as bool;
        return _vadDetect(transferable, sampleRate, flush: flush);
      case 'vad_reset':
        _vad?.reset();
        return null;
      default:
        throw UnsupportedError('Unknown sherpa voice worker op: $op');
    }
  }

  SherpaRuntimeInfo _probe() {
    _ensureBindings();
    return _buildRuntimeInfo();
  }

  SherpaRuntimeInfo _buildRuntimeInfo() {
    if (!_bindingsInitialized) {
      return SherpaRuntimeInfo(
        isAvailable: false,
        cpuConfigPath: cpuConfigPath,
        error: _initError,
      );
    }
    var version = '';
    var ortVersion = '';
    var gitSha1 = '';
    var gitDate = '';
    try {
      version = sherpa.getVersion();
      ortVersion = sherpa.getOnnxruntimeVersion();
      gitSha1 = sherpa.getGitSha1();
      gitDate = sherpa.getGitDate();
    } catch (_) {
      // 部分测试或裁剪构建可能缺少版本符号，不影响核心可用态。
    }
    return SherpaRuntimeInfo(
      isAvailable: true,
      version: version,
      onnxruntimeVersion: ortVersion,
      gitSha1: gitSha1,
      gitDate: gitDate,
      cpuConfigPath: cpuConfigPath,
      asrModelLoaded: _asr != null,
      ttsModelLoaded: _tts != null,
      vadModelLoaded: _vad != null,
      ttsSampleRate: _ttsSampleRate,
      ttsNumSpeakers: _ttsNumSpeakers,
    );
  }

  SherpaRuntimeInfo _loadAsr(SherpaAsrModelConfig config) {
    if (!_ensureBindings()) {
      throw StateError('sherpa_onnx bindings unavailable: $_initError');
    }
    final missing = config.findMissingFiles();
    if (missing.isNotEmpty) {
      throw StateError('Missing ASR model files: ${missing.join(', ')}');
    }

    final resolvedProvider = VoiceOrtConfig.resolveProviderString(
      config.provider,
      cpuConfigPath: cpuConfigPath,
    );
    // 先释放旧 ASR Session 再创建新 Session，避免两份权重同时驻留内存
    _unloadAsr();
    final next = sherpa.OfflineRecognizer(
      config.toSherpaConfig(resolvedProvider: resolvedProvider),
    );
    _asr = next;
    _asrSampleRate = config.sampleRate;
    return _buildRuntimeInfo();
  }

  void _unloadAsr() {
    final current = _asr;
    _asr = null;
    if (current != null) {
      try {
        current.free();
      } catch (_) {}
    }
  }

  VoiceTranscriptionResult _transcribe(
    TransferableTypedData transferable,
    int sampleRate,
  ) {
    final recognizer = _asr;
    if (recognizer == null) {
      throw StateError('No ASR model is loaded');
    }

    final rawBytes = transferable.materialize().asUint8List();
    var samples = rawBytes.buffer.asFloat32List(
      rawBytes.offsetInBytes,
      rawBytes.lengthInBytes ~/ 4,
    );
    if (samples.isEmpty) {
      return const VoiceTranscriptionResult(text: '');
    }

    final sw = Stopwatch()..start();
    if (sampleRate != _asrSampleRate) {
      samples = VoiceAudioCodec.resampleMonoFloat32(
        samples,
        fromSampleRate: sampleRate,
        toSampleRate: _asrSampleRate,
      );
    }

    final stream = recognizer.createStream();
    try {
      stream.acceptWaveform(samples: samples, sampleRate: _asrSampleRate);
      recognizer.decode(stream);
      final result = recognizer.getResult(stream);
      sw.stop();
      return VoiceTranscriptionResult(
        text: result.text.trim(),
        language: result.lang,
        emotion: result.emotion,
        event: result.event,
        elapsedMs: sw.elapsedMilliseconds,
      );
    } finally {
      stream.free();
    }
  }

  SherpaRuntimeInfo _loadTts(SherpaTtsModelConfig config) {
    if (!_ensureBindings()) {
      throw StateError('sherpa_onnx bindings unavailable: $_initError');
    }
    final missing = config.findMissingFiles();
    if (missing.isNotEmpty) {
      throw StateError('Missing TTS model files: ${missing.join(', ')}');
    }

    final resolvedProvider = VoiceOrtConfig.resolveProviderString(
      config.provider,
      cpuConfigPath: cpuConfigPath,
    );
    // TTS 互斥切换：先释放旧 TTS Session 再加载新模型，杜绝两套 TTS 权重同时占内存
    _unloadTts();
    final next = sherpa.OfflineTts(
      config.toSherpaConfig(resolvedProvider: resolvedProvider),
    );
    _tts = next;
    _ttsModelType = config.type;
    _ttsSampleRate = next.sampleRate;
    _ttsNumSpeakers = next.numSpeakers;
    return _buildRuntimeInfo();
  }

  void _unloadTts() {
    final current = _tts;
    _tts = null;
    _ttsModelType = null;
    _ttsSampleRate = 0;
    _ttsNumSpeakers = 0;
    if (current != null) {
      try {
        current.free();
      } catch (_) {}
    }
  }

  Map<String, Object?> _synthesize({
    required String text,
    required int speakerId,
    required double speed,
    String? language,
    int numSteps = 5,
    TransferableTypedData? referenceAudioTransfer,
    int referenceSampleRate = 0,
    String referenceText = '',
  }) {
    final tts = _tts;
    if (tts == null) {
      throw StateError('No TTS model is loaded');
    }
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return <String, Object?>{
        'samples': TransferableTypedData.fromList(const <Uint8List>[]),
        'wavBytes': TransferableTypedData.fromList(const <Uint8List>[]),
        'sampleRate': _ttsSampleRate,
        'elapsedMs': 0,
      };
    }

    final safeSpeed = speed.clamp(0.5, 2.0);
    final safeSid = _ttsNumSpeakers > 0
        ? speakerId.clamp(0, _ttsNumSpeakers - 1)
        : speakerId.clamp(0, 1024);
    final safeSteps = numSteps.clamp(1, 32);
    final normalizedLang = language?.trim().toLowerCase() ?? '';

    Float32List? referenceSamples;
    if (referenceAudioTransfer != null) {
      final bytes = referenceAudioTransfer.materialize().asUint8List();
      if (bytes.length >= 4) {
        referenceSamples = bytes.buffer.asFloat32List(
          bytes.offsetInBytes,
          bytes.lengthInBytes ~/ 4,
        );
      }
    }

    final sw = Stopwatch()..start();
    final sherpa.GeneratedAudio generated;
    if (_ttsModelType == SherpaTtsModelType.zipvoice ||
        referenceSamples != null) {
      generated = tts.generateWithConfig(
        text: trimmed,
        config: sherpa.OfflineTtsGenerationConfig(
          sid: safeSid,
          speed: safeSpeed,
          numSteps: safeSteps,
          referenceAudio: referenceSamples,
          referenceSampleRate: referenceSampleRate,
          referenceText: referenceText,
          extra: const <String, Object>{'min_char_in_sentence': 10},
        ),
      );
    } else if (_ttsModelType == SherpaTtsModelType.supertonic ||
        normalizedLang.isNotEmpty) {
      generated = tts.generateWithConfig(
        text: trimmed,
        config: sherpa.OfflineTtsGenerationConfig(
          sid: safeSid,
          speed: safeSpeed,
          numSteps: safeSteps,
          extra: normalizedLang.isNotEmpty
              ? <String, Object>{'lang': normalizedLang}
              : const <String, Object>{},
        ),
      );
    } else {
      generated = tts.generate(
        text: trimmed,
        sid: safeSid,
        speed: safeSpeed,
      );
    }
    sw.stop();

    final sampleRate = generated.sampleRate > 0
        ? generated.sampleRate
        : _ttsSampleRate;
    final wavBytes = generated.samples.isEmpty || sampleRate <= 0
        ? Uint8List(0)
        : VoiceAudioCodec.encodeWavPcm16(
            generated.samples,
            sampleRate: sampleRate,
          );

    final sampleBytes = generated.samples.buffer.asUint8List(
      generated.samples.offsetInBytes,
      generated.samples.lengthInBytes,
    );

    return <String, Object?>{
      'samples': TransferableTypedData.fromList(<Uint8List>[sampleBytes]),
      'wavBytes': TransferableTypedData.fromList(<Uint8List>[wavBytes]),
      'sampleRate': sampleRate,
      'elapsedMs': sw.elapsedMilliseconds,
    };
  }

  SherpaRuntimeInfo _loadVad(SherpaVadModelConfig config) {
    if (!_ensureBindings()) {
      throw StateError('sherpa_onnx bindings unavailable: $_initError');
    }
    final missing = config.findMissingFiles();
    if (missing.isNotEmpty) {
      throw StateError('Missing VAD model files: ${missing.join(', ')}');
    }

    final resolvedProvider = VoiceOrtConfig.resolveProviderString(
      config.provider,
      cpuConfigPath: cpuConfigPath,
    );
    final next = sherpa.VoiceActivityDetector(
      config: config.toSherpaConfig(resolvedProvider: resolvedProvider),
      bufferSizeInSeconds: config.bufferSizeInSeconds,
    );
    _unloadVad();
    _vad = next;
    _vadSampleRate = config.sampleRate;
    return _buildRuntimeInfo();
  }

  void _unloadVad() {
    final current = _vad;
    _vad = null;
    if (current != null) {
      try {
        current.free();
      } catch (_) {}
    }
  }

  List<Map<String, Object?>> _vadDetect(
    TransferableTypedData transferable,
    int sampleRate, {
    required bool flush,
  }) {
    final vad = _vad;
    if (vad == null) {
      throw StateError('No VAD model is loaded');
    }

    final rawBytes = transferable.materialize().asUint8List();
    var samples = rawBytes.buffer.asFloat32List(
      rawBytes.offsetInBytes,
      rawBytes.lengthInBytes ~/ 4,
    );
    if (samples.isNotEmpty && sampleRate != _vadSampleRate) {
      samples = VoiceAudioCodec.resampleMonoFloat32(
        samples,
        fromSampleRate: sampleRate,
        toSampleRate: _vadSampleRate,
      );
    }

    final windowSize = vad.config.sileroVad.windowSize;
    if (samples.isNotEmpty) {
      var offset = 0;
      while (offset + windowSize <= samples.length) {
        vad.acceptWaveform(
          Float32List.sublistView(samples, offset, offset + windowSize),
        );
        offset += windowSize;
      }
      if (offset < samples.length) {
        final tail = Float32List(windowSize);
        tail.setRange(0, samples.length - offset, samples, offset);
        vad.acceptWaveform(tail);
      }
    }
    if (flush) {
      vad.flush();
    }

    final segments = <Map<String, Object?>>[];
    while (!vad.isEmpty()) {
      final seg = vad.front();
      vad.pop();
      final bytes = seg.samples.buffer.asUint8List(
        seg.samples.offsetInBytes,
        seg.samples.lengthInBytes,
      );
      segments.add(<String, Object?>{
        'samples': TransferableTypedData.fromList(<Uint8List>[bytes]),
        'startSample': seg.start,
        'sampleRate': _vadSampleRate,
      });
    }
    return segments;
  }

  void dispose() {
    _unloadAsr();
    _unloadTts();
    _unloadVad();
  }
}
