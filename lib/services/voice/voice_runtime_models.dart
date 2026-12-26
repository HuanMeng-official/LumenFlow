import 'dart:io';
import 'dart:typed_data';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'voice_ort_config.dart';

/// 内嵌 `sherpa_onnx` 原生运行时的实时状态与版本信息。
class SherpaRuntimeInfo {
  const SherpaRuntimeInfo({
    required this.isAvailable,
    this.version = '',
    this.onnxruntimeVersion = '',
    this.gitSha1 = '',
    this.gitDate = '',
    this.cpuConfigPath,
    this.error,
    this.asrModelLoaded = false,
    this.ttsModelLoaded = false,
    this.vadModelLoaded = false,
    this.ttsSampleRate = 0,
    this.ttsNumSpeakers = 0,
  });

  final bool isAvailable;
  final String version;
  final String onnxruntimeVersion;
  final String gitSha1;
  final String gitDate;
  final String? cpuConfigPath;
  final String? error;
  final bool asrModelLoaded;
  final bool ttsModelLoaded;
  final bool vadModelLoaded;
  final int ttsSampleRate;
  final int ttsNumSpeakers;

  Map<String, Object?> toMap() => <String, Object?>{
    'isAvailable': isAvailable,
    'version': version,
    'onnxruntimeVersion': onnxruntimeVersion,
    'gitSha1': gitSha1,
    'gitDate': gitDate,
    'cpuConfigPath': cpuConfigPath,
    'error': error,
    'asrModelLoaded': asrModelLoaded,
    'ttsModelLoaded': ttsModelLoaded,
    'vadModelLoaded': vadModelLoaded,
    'ttsSampleRate': ttsSampleRate,
    'ttsNumSpeakers': ttsNumSpeakers,
  };

  factory SherpaRuntimeInfo.fromMap(Map<Object?, Object?> map) {
    return SherpaRuntimeInfo(
      isAvailable: map['isAvailable'] as bool? ?? false,
      version: map['version'] as String? ?? '',
      onnxruntimeVersion: map['onnxruntimeVersion'] as String? ?? '',
      gitSha1: map['gitSha1'] as String? ?? '',
      gitDate: map['gitDate'] as String? ?? '',
      cpuConfigPath: map['cpuConfigPath'] as String?,
      error: map['error'] as String?,
      asrModelLoaded: map['asrModelLoaded'] as bool? ?? false,
      ttsModelLoaded: map['ttsModelLoaded'] as bool? ?? false,
      vadModelLoaded: map['vadModelLoaded'] as bool? ?? false,
      ttsSampleRate: map['ttsSampleRate'] as int? ?? 0,
      ttsNumSpeakers: map['ttsNumSpeakers'] as int? ?? 0,
    );
  }
}

// ASR 配置与结果
enum SherpaAsrModelType { qwen3Asr, senseVoice, paraformer, whisper, transducer }

/// 本地离线语音识别（ASR）模型加载配置。
class SherpaAsrModelConfig {
  const SherpaAsrModelConfig({
    required this.type,
    this.tokensPath = '',
    this.modelPath = '',
    this.convFrontendPath = '',
    this.encoderPath = '',
    this.decoderPath = '',
    this.joinerPath = '',
    this.tokenizerDir = '',
    this.language = '',
    this.hotwords = '',
    this.useInverseTextNormalization = true,
    this.maxTotalLen = 512,
    this.maxNewTokens = 128,
    this.temperature = 1e-6,
    this.topP = 0.8,
    this.seed = 42,
    this.numThreads = 2,
    this.provider = 'cpu',
    this.sampleRate = 16000,
    this.debug = false,
  });

  final SherpaAsrModelType type;
  final String tokensPath;
  final String modelPath;
  final String convFrontendPath;
  final String encoderPath;
  final String decoderPath;
  final String joinerPath;
  final String tokenizerDir;
  final String language;
  final String hotwords;
  final bool useInverseTextNormalization;
  final int maxTotalLen;
  final int maxNewTokens;
  final double temperature;
  final double topP;
  final int seed;
  final int numThreads;
  final String provider;
  final int sampleRate;
  final bool debug;

  /// 校验必需的模型权重与词表文件/目录均存在于磁盘，防止传给 C++ 侧空路径触发崩溃。
  List<String> findMissingFiles() {
    final missing = <String>[];
    final requiredFiles = <String>[];
    switch (type) {
      case SherpaAsrModelType.qwen3Asr:
        requiredFiles
          ..add(convFrontendPath)
          ..add(encoderPath)
          ..add(decoderPath);
        if (tokenizerDir.trim().isEmpty ||
            !Directory(tokenizerDir).existsSync()) {
          missing.add(
            tokenizerDir.trim().isEmpty ? '(empty tokenizerDir)' : tokenizerDir,
          );
        }
      case SherpaAsrModelType.senseVoice:
      case SherpaAsrModelType.paraformer:
        requiredFiles
          ..add(tokensPath)
          ..add(modelPath);
      case SherpaAsrModelType.whisper:
        requiredFiles
          ..add(tokensPath)
          ..add(encoderPath)
          ..add(decoderPath);
      case SherpaAsrModelType.transducer:
        requiredFiles
          ..add(tokensPath)
          ..add(encoderPath)
          ..add(decoderPath)
          ..add(joinerPath);
    }
    for (final path in requiredFiles) {
      if (path.trim().isEmpty || !File(path).existsSync()) {
        missing.add(path.trim().isEmpty ? '(empty path)' : path);
      }
    }
    return missing;
  }

  sherpa.OfflineRecognizerConfig toSherpaConfig({String? resolvedProvider}) {
    final safeThreads = VoiceOrtConfig.normalizeInferenceThreads(numThreads);
    final effectiveProvider = resolvedProvider ?? provider;
    final model = switch (type) {
      SherpaAsrModelType.qwen3Asr => sherpa.OfflineModelConfig(
        qwen3Asr: sherpa.OfflineQwen3AsrModelConfig(
          convFrontend: convFrontendPath,
          encoder: encoderPath,
          decoder: decoderPath,
          tokenizer: tokenizerDir,
          maxTotalLen: maxTotalLen,
          maxNewTokens: maxNewTokens,
          temperature: temperature,
          topP: topP,
          seed: seed,
          hotwords: hotwords,
        ),
        tokens: '',
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
      SherpaAsrModelType.senseVoice => sherpa.OfflineModelConfig(
        senseVoice: sherpa.OfflineSenseVoiceModelConfig(
          model: modelPath,
          language: language,
          useInverseTextNormalization: useInverseTextNormalization,
        ),
        tokens: tokensPath,
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
      SherpaAsrModelType.paraformer => sherpa.OfflineModelConfig(
        paraformer: sherpa.OfflineParaformerModelConfig(model: modelPath),
        tokens: tokensPath,
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
      SherpaAsrModelType.whisper => sherpa.OfflineModelConfig(
        whisper: sherpa.OfflineWhisperModelConfig(
          encoder: encoderPath,
          decoder: decoderPath,
          language: language,
          task: 'transcribe',
        ),
        tokens: tokensPath,
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
      SherpaAsrModelType.transducer => sherpa.OfflineModelConfig(
        transducer: sherpa.OfflineTransducerModelConfig(
          encoder: encoderPath,
          decoder: decoderPath,
          joiner: joinerPath,
        ),
        tokens: tokensPath,
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
    };

    return sherpa.OfflineRecognizerConfig(
      feat: sherpa.FeatureConfig(sampleRate: sampleRate, featureDim: 80),
      model: model,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'type': type.name,
    'tokensPath': tokensPath,
    'modelPath': modelPath,
    'convFrontendPath': convFrontendPath,
    'encoderPath': encoderPath,
    'decoderPath': decoderPath,
    'joinerPath': joinerPath,
    'tokenizerDir': tokenizerDir,
    'language': language,
    'hotwords': hotwords,
    'useInverseTextNormalization': useInverseTextNormalization,
    'maxTotalLen': maxTotalLen,
    'maxNewTokens': maxNewTokens,
    'temperature': temperature,
    'topP': topP,
    'seed': seed,
    'numThreads': numThreads,
    'provider': provider,
    'sampleRate': sampleRate,
    'debug': debug,
  };

  factory SherpaAsrModelConfig.fromMap(Map<Object?, Object?> map) {
    final typeName = map['type'] as String? ?? SherpaAsrModelType.qwen3Asr.name;
    return SherpaAsrModelConfig(
      type: SherpaAsrModelType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => SherpaAsrModelType.qwen3Asr,
      ),
      tokensPath: map['tokensPath'] as String? ?? '',
      modelPath: map['modelPath'] as String? ?? '',
      convFrontendPath: map['convFrontendPath'] as String? ?? '',
      encoderPath: map['encoderPath'] as String? ?? '',
      decoderPath: map['decoderPath'] as String? ?? '',
      joinerPath: map['joinerPath'] as String? ?? '',
      tokenizerDir: map['tokenizerDir'] as String? ?? '',
      language: map['language'] as String? ?? '',
      hotwords: map['hotwords'] as String? ?? '',
      useInverseTextNormalization:
          map['useInverseTextNormalization'] as bool? ?? true,
      maxTotalLen: map['maxTotalLen'] as int? ?? 512,
      maxNewTokens: map['maxNewTokens'] as int? ?? 128,
      temperature: (map['temperature'] as num?)?.toDouble() ?? 1e-6,
      topP: (map['topP'] as num?)?.toDouble() ?? 0.8,
      seed: map['seed'] as int? ?? 42,
      numThreads: map['numThreads'] as int? ?? 2,
      provider: map['provider'] as String? ?? 'cpu',
      sampleRate: map['sampleRate'] as int? ?? 16000,
      debug: map['debug'] as bool? ?? false,
    );
  }
}

/// 离线语音识别结果。
class VoiceTranscriptionResult {
  const VoiceTranscriptionResult({
    required this.text,
    this.language = '',
    this.emotion = '',
    this.event = '',
    this.elapsedMs = 0,
  });

  final String text;
  final String language;
  final String emotion;
  final String event;
  final int elapsedMs;

  Map<String, Object?> toMap() => <String, Object?>{
    'text': text,
    'language': language,
    'emotion': emotion,
    'event': event,
    'elapsedMs': elapsedMs,
  };

  factory VoiceTranscriptionResult.fromMap(Map<Object?, Object?> map) {
    return VoiceTranscriptionResult(
      text: map['text'] as String? ?? '',
      language: map['language'] as String? ?? '',
      emotion: map['emotion'] as String? ?? '',
      event: map['event'] as String? ?? '',
      elapsedMs: map['elapsedMs'] as int? ?? 0,
    );
  }
}

// TTS 配置与结果
enum SherpaTtsModelType { supertonic, zipvoice, kokoro, matcha, vits }

/// 本地离线语音合成（TTS）模型加载配置。
class SherpaTtsModelConfig {
  const SherpaTtsModelConfig({
    required this.type,
    this.tokensPath = '',
    this.modelPath = '',
    this.voicesPath = '',
    this.dataDir = '',
    this.encoderPath = '',
    this.decoderPath = '',
    this.acousticModelPath = '',
    this.vocoderPath = '',
    this.lexiconPath = '',
    this.durationPredictorPath = '',
    this.textEncoderPath = '',
    this.vectorEstimatorPath = '',
    this.ttsJsonPath = '',
    this.unicodeIndexerPath = '',
    this.voiceStylePath = '',
    this.ruleFsts = '',
    this.ruleFars = '',
    this.lang = '',
    this.numThreads = 2,
    this.provider = 'cpu',
    this.maxNumSentences = 1,
    this.silenceScale = 0.2,
    this.debug = false,
  });

  final SherpaTtsModelType type;
  final String tokensPath;
  final String modelPath;
  final String voicesPath;
  final String dataDir;
  final String encoderPath;
  final String decoderPath;
  final String acousticModelPath;
  final String vocoderPath;
  final String lexiconPath;
  final String durationPredictorPath;
  final String textEncoderPath;
  final String vectorEstimatorPath;
  final String ttsJsonPath;
  final String unicodeIndexerPath;
  final String voiceStylePath;
  final String ruleFsts;
  final String ruleFars;
  final String lang;
  final int numThreads;
  final String provider;
  final int maxNumSentences;
  final double silenceScale;
  final bool debug;

  List<String> findMissingFiles() {
    final requiredPaths = <String>[];
    switch (type) {
      case SherpaTtsModelType.supertonic:
        requiredPaths
          ..add(durationPredictorPath)
          ..add(textEncoderPath)
          ..add(vectorEstimatorPath)
          ..add(vocoderPath)
          ..add(ttsJsonPath)
          ..add(unicodeIndexerPath)
          ..add(voiceStylePath);
      case SherpaTtsModelType.zipvoice:
        requiredPaths
          ..add(tokensPath)
          ..add(encoderPath)
          ..add(decoderPath)
          ..add(vocoderPath);
      case SherpaTtsModelType.kokoro:
        requiredPaths
          ..add(tokensPath)
          ..add(modelPath)
          ..add(voicesPath);
      case SherpaTtsModelType.matcha:
        requiredPaths
          ..add(tokensPath)
          ..add(acousticModelPath)
          ..add(vocoderPath);
      case SherpaTtsModelType.vits:
        requiredPaths
          ..add(tokensPath)
          ..add(modelPath);
    }
    final missing = <String>[];
    for (final p in requiredPaths) {
      if (p.trim().isEmpty || !File(p).existsSync()) {
        missing.add(p.trim().isEmpty ? '(empty path)' : p);
      }
    }
    if (type == SherpaTtsModelType.kokoro &&
        dataDir.trim().isNotEmpty &&
        !Directory(dataDir).existsSync()) {
      missing.add(dataDir);
    }
    return missing;
  }

  sherpa.OfflineTtsConfig toSherpaConfig({String? resolvedProvider}) {
    final safeThreads = VoiceOrtConfig.normalizeInferenceThreads(numThreads);
    final effectiveProvider = resolvedProvider ?? provider;
    final model = switch (type) {
      SherpaTtsModelType.supertonic => sherpa.OfflineTtsModelConfig(
        supertonic: sherpa.OfflineTtsSupertonicModelConfig(
          durationPredictor: durationPredictorPath,
          textEncoder: textEncoderPath,
          vectorEstimator: vectorEstimatorPath,
          vocoder: vocoderPath,
          ttsJson: ttsJsonPath,
          unicodeIndexer: unicodeIndexerPath,
          voiceStyle: voiceStylePath,
        ),
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
      SherpaTtsModelType.zipvoice => sherpa.OfflineTtsModelConfig(
        zipvoice: sherpa.OfflineTtsZipVoiceModelConfig(
          tokens: tokensPath,
          encoder: encoderPath,
          decoder: decoderPath,
          vocoder: vocoderPath,
          lexicon: lexiconPath,
        ),
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
      SherpaTtsModelType.kokoro => sherpa.OfflineTtsModelConfig(
        kokoro: sherpa.OfflineTtsKokoroModelConfig(
          model: modelPath,
          voices: voicesPath,
          tokens: tokensPath,
          dataDir: dataDir,
          lexicon: lexiconPath,
          lang: lang,
        ),
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
      SherpaTtsModelType.matcha => sherpa.OfflineTtsModelConfig(
        matcha: sherpa.OfflineTtsMatchaModelConfig(
          acousticModel: acousticModelPath,
          vocoder: vocoderPath,
          tokens: tokensPath,
          lexicon: lexiconPath,
        ),
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
      SherpaTtsModelType.vits => sherpa.OfflineTtsModelConfig(
        vits: sherpa.OfflineTtsVitsModelConfig(
          model: modelPath,
          tokens: tokensPath,
          lexicon: lexiconPath,
        ),
        numThreads: safeThreads,
        provider: effectiveProvider,
        debug: debug,
      ),
    };

    return sherpa.OfflineTtsConfig(
      model: model,
      ruleFsts: ruleFsts,
      ruleFars: ruleFars,
      maxNumSentences: maxNumSentences,
      silenceScale: silenceScale,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'type': type.name,
    'tokensPath': tokensPath,
    'modelPath': modelPath,
    'voicesPath': voicesPath,
    'dataDir': dataDir,
    'encoderPath': encoderPath,
    'decoderPath': decoderPath,
    'acousticModelPath': acousticModelPath,
    'vocoderPath': vocoderPath,
    'lexiconPath': lexiconPath,
    'durationPredictorPath': durationPredictorPath,
    'textEncoderPath': textEncoderPath,
    'vectorEstimatorPath': vectorEstimatorPath,
    'ttsJsonPath': ttsJsonPath,
    'unicodeIndexerPath': unicodeIndexerPath,
    'voiceStylePath': voiceStylePath,
    'ruleFsts': ruleFsts,
    'ruleFars': ruleFars,
    'lang': lang,
    'numThreads': numThreads,
    'provider': provider,
    'maxNumSentences': maxNumSentences,
    'silenceScale': silenceScale,
    'debug': debug,
  };

  factory SherpaTtsModelConfig.fromMap(Map<Object?, Object?> map) {
    final typeName = map['type'] as String? ?? SherpaTtsModelType.supertonic.name;
    return SherpaTtsModelConfig(
      type: SherpaTtsModelType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => SherpaTtsModelType.supertonic,
      ),
      tokensPath: map['tokensPath'] as String? ?? '',
      modelPath: map['modelPath'] as String? ?? '',
      voicesPath: map['voicesPath'] as String? ?? '',
      dataDir: map['dataDir'] as String? ?? '',
      encoderPath: map['encoderPath'] as String? ?? '',
      decoderPath: map['decoderPath'] as String? ?? '',
      acousticModelPath: map['acousticModelPath'] as String? ?? '',
      vocoderPath: map['vocoderPath'] as String? ?? '',
      lexiconPath: map['lexiconPath'] as String? ?? '',
      durationPredictorPath: map['durationPredictorPath'] as String? ?? '',
      textEncoderPath: map['textEncoderPath'] as String? ?? '',
      vectorEstimatorPath: map['vectorEstimatorPath'] as String? ?? '',
      ttsJsonPath: map['ttsJsonPath'] as String? ?? '',
      unicodeIndexerPath: map['unicodeIndexerPath'] as String? ?? '',
      voiceStylePath: map['voiceStylePath'] as String? ?? '',
      ruleFsts: map['ruleFsts'] as String? ?? '',
      ruleFars: map['ruleFars'] as String? ?? '',
      lang: map['lang'] as String? ?? '',
      numThreads: map['numThreads'] as int? ?? 2,
      provider: map['provider'] as String? ?? 'cpu',
      maxNumSentences: map['maxNumSentences'] as int? ?? 1,
      silenceScale: (map['silenceScale'] as num?)?.toDouble() ?? 0.2,
      debug: map['debug'] as bool? ?? false,
    );
  }
}

/// 离线语音合成结果。
class VoiceSynthesisResult {
  const VoiceSynthesisResult({
    required this.samples,
    required this.sampleRate,
    required this.wavBytes,
    this.elapsedMs = 0,
  });

  final Float32List samples;
  final int sampleRate;
  final Uint8List wavBytes;
  final int elapsedMs;

  double get durationSeconds =>
      sampleRate > 0 ? samples.length / sampleRate : 0.0;
}

// VAD 配置与结果
// 本地语音活动检测（Silero VAD）模型配置。
class SherpaVadModelConfig {
  const SherpaVadModelConfig({
    required this.modelPath,
    this.threshold = 0.5,
    this.minSilenceDuration = 0.5,
    this.minSpeechDuration = 0.25,
    this.maxSpeechDuration = 18.0,
    this.windowSize = 512,
    this.sampleRate = 16000,
    this.numThreads = 1,
    this.provider = 'cpu',
    this.bufferSizeInSeconds = 30.0,
    this.debug = false,
  });

  final String modelPath;
  final double threshold;
  final double minSilenceDuration;
  final double minSpeechDuration;
  final double maxSpeechDuration;
  final int windowSize;
  final int sampleRate;
  final int numThreads;
  final String provider;
  final double bufferSizeInSeconds;
  final bool debug;

  List<String> findMissingFiles() {
    if (modelPath.trim().isEmpty || !File(modelPath).existsSync()) {
      return <String>[modelPath.trim().isEmpty ? '(empty path)' : modelPath];
    }
    return const <String>[];
  }

  sherpa.VadModelConfig toSherpaConfig({String? resolvedProvider}) {
    return sherpa.VadModelConfig(
      sileroVad: sherpa.SileroVadModelConfig(
        model: modelPath,
        threshold: threshold,
        minSilenceDuration: minSilenceDuration,
        minSpeechDuration: minSpeechDuration,
        maxSpeechDuration: maxSpeechDuration,
        windowSize: windowSize,
      ),
      sampleRate: sampleRate,
      numThreads: VoiceOrtConfig.vadNumThreads,
      provider: resolvedProvider ?? provider,
      debug: debug,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'modelPath': modelPath,
    'threshold': threshold,
    'minSilenceDuration': minSilenceDuration,
    'minSpeechDuration': minSpeechDuration,
    'maxSpeechDuration': maxSpeechDuration,
    'windowSize': windowSize,
    'sampleRate': sampleRate,
    'numThreads': numThreads,
    'provider': provider,
    'bufferSizeInSeconds': bufferSizeInSeconds,
    'debug': debug,
  };

  factory SherpaVadModelConfig.fromMap(Map<Object?, Object?> map) {
    return SherpaVadModelConfig(
      modelPath: map['modelPath'] as String? ?? '',
      threshold: (map['threshold'] as num?)?.toDouble() ?? 0.5,
      minSilenceDuration:
          (map['minSilenceDuration'] as num?)?.toDouble() ?? 0.5,
      minSpeechDuration:
          (map['minSpeechDuration'] as num?)?.toDouble() ?? 0.25,
      maxSpeechDuration:
          (map['maxSpeechDuration'] as num?)?.toDouble() ?? 18.0,
      windowSize: map['windowSize'] as int? ?? 512,
      sampleRate: map['sampleRate'] as int? ?? 16000,
      numThreads: map['numThreads'] as int? ?? 1,
      provider: map['provider'] as String? ?? 'cpu',
      bufferSizeInSeconds:
          (map['bufferSizeInSeconds'] as num?)?.toDouble() ?? 30.0,
      debug: map['debug'] as bool? ?? false,
    );
  }
}

/// VAD 检测出的单段有效人声片段。
class VoiceSpeechSegment {
  const VoiceSpeechSegment({
    required this.samples,
    required this.startSample,
    required this.sampleRate,
  });

  final Float32List samples;
  final int startSample;
  final int sampleRate;

  double get startSeconds => sampleRate > 0 ? startSample / sampleRate : 0.0;
  double get durationSeconds =>
      sampleRate > 0 ? samples.length / sampleRate : 0.0;
}
