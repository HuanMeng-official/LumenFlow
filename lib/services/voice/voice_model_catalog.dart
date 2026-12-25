import 'package:path/path.dart' as p;

import 'voice_runtime_models.dart';

enum VoiceModelRole { asr, tts, vad }

enum VoiceArchiveFormat { tarBz2, rawFile }

enum VoiceDownloadSource { modelScope, github }

/// 单个可下载/可导入的本地语音模型规格描述。
class VoiceModelSpec {
  const VoiceModelSpec({
    required this.id,
    required this.name,
    required this.role,
    required this.archiveFormat,
    required this.downloadUrls,
    required this.estimatedBytes,
    required this.supportedLanguages,
    required this.requiredFiles,
    this.requiredDirs = const <String>[],
    this.rawFileName,
    this.asrType,
    this.ttsType,
    this.isRecommended = false,
  });

  final String id;
  final String name;
  final VoiceModelRole role;
  final VoiceArchiveFormat archiveFormat;
  final Map<VoiceDownloadSource, String> downloadUrls;
  final int estimatedBytes;
  final List<String> supportedLanguages;
  final List<String> requiredFiles;
  final List<String> requiredDirs;
  final String? rawFileName;
  final SherpaAsrModelType? asrType;
  final SherpaTtsModelType? ttsType;
  final bool isRecommended;

  String downloadUrlFor(VoiceDownloadSource source) {
    return downloadUrls[source] ?? downloadUrls.values.first;
  }

  /// 按已安装目录构建 ASR 加载配置。
  SherpaAsrModelConfig buildAsrConfig(
    String modelDir, {
    int numThreads = 2,
    String hotwords = '',
  }) {
    if (role != VoiceModelRole.asr) {
      throw StateError('Model $id is not an ASR model');
    }
    switch (asrType) {
      case SherpaAsrModelType.qwen3Asr:
        return SherpaAsrModelConfig(
          type: SherpaAsrModelType.qwen3Asr,
          convFrontendPath: p.join(modelDir, 'conv_frontend.onnx'),
          encoderPath: p.join(modelDir, 'encoder.int8.onnx'),
          decoderPath: p.join(modelDir, 'decoder.int8.onnx'),
          tokenizerDir: p.join(modelDir, 'tokenizer'),
          hotwords: hotwords,
          numThreads: numThreads,
        );
      default:
        throw UnsupportedError('Unsupported ASR spec type: $asrType');
    }
  }

  /// 按已安装目录构建 TTS 加载配置。
  SherpaTtsModelConfig buildTtsConfig(
    String modelDir, {
    int numThreads = 2,
  }) {
    if (role != VoiceModelRole.tts) {
      throw StateError('Model $id is not a TTS model');
    }
    switch (ttsType) {
      case SherpaTtsModelType.supertonic:
        return SherpaTtsModelConfig(
          type: SherpaTtsModelType.supertonic,
          durationPredictorPath: p.join(
            modelDir,
            'duration_predictor.int8.onnx',
          ),
          textEncoderPath: p.join(modelDir, 'text_encoder.int8.onnx'),
          vectorEstimatorPath: p.join(modelDir, 'vector_estimator.int8.onnx'),
          vocoderPath: p.join(modelDir, 'vocoder.int8.onnx'),
          ttsJsonPath: p.join(modelDir, 'tts.json'),
          unicodeIndexerPath: p.join(modelDir, 'unicode_indexer.bin'),
          voiceStylePath: p.join(modelDir, 'voice.bin'),
          numThreads: numThreads,
        );
      default:
        throw UnsupportedError('Unsupported TTS spec type: $ttsType');
    }
  }

  /// 按已安装目录构建 VAD 加载配置。
  SherpaVadModelConfig buildVadConfig(
    String modelDir, {
    double threshold = 0.5,
    double minSilenceDuration = 0.5,
  }) {
    if (role != VoiceModelRole.vad) {
      throw StateError('Model $id is not a VAD model');
    }
    return SherpaVadModelConfig(
      modelPath: p.join(modelDir, rawFileName ?? 'silero_vad.onnx'),
      threshold: threshold,
      minSilenceDuration: minSilenceDuration,
    );
  }
}

/// 内置多语言离线语音模型目录（Qwen3-ASR 0.6B + Supertonic 3 + Silero VAD）。
class VoiceModelCatalog {
  VoiceModelCatalog._();

  static const String qwen3AsrId = 'qwen3-asr-0.6b-int8';
  static const String supertonic3TtsId = 'supertonic-3-tts-int8';
  static const String sileroVadId = 'silero-vad';

  static const VoiceModelSpec qwen3Asr = VoiceModelSpec(
    id: qwen3AsrId,
    name: 'Qwen3-ASR 0.6B (INT8)',
    role: VoiceModelRole.asr,
    archiveFormat: VoiceArchiveFormat.tarBz2,
    downloadUrls: <VoiceDownloadSource, String>{
      VoiceDownloadSource.modelScope:
          'https://modelscope.cn/models/csukuangfj/asr-models/resolve/master/sherpa-onnx-qwen3-asr-0.6B-int8-2026-03-25.tar.bz2',
      VoiceDownloadSource.github:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-qwen3-asr-0.6B-int8-2026-03-25.tar.bz2',
    },
    estimatedBytes: 620 * 1024 * 1024,
    supportedLanguages: <String>[
      'zh',
      'en',
      'ja',
      'ko',
      'es',
      'fr',
      'de',
      'pt',
      'ru',
      'ar',
    ],
    requiredFiles: <String>[
      'conv_frontend.onnx',
      'encoder.int8.onnx',
      'decoder.int8.onnx',
    ],
    requiredDirs: <String>['tokenizer'],
    asrType: SherpaAsrModelType.qwen3Asr,
    isRecommended: true,
  );

  static const VoiceModelSpec supertonic3Tts = VoiceModelSpec(
    id: supertonic3TtsId,
    name: 'Supertonic 3 TTS (INT8)',
    role: VoiceModelRole.tts,
    archiveFormat: VoiceArchiveFormat.tarBz2,
    downloadUrls: <VoiceDownloadSource, String>{
      VoiceDownloadSource.modelScope:
          'https://modelscope.cn/models/csukuangfj/tts-models/resolve/master/sherpa-onnx-supertonic-3-tts-int8-2026-05-11.tar.bz2',
      VoiceDownloadSource.github:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/sherpa-onnx-supertonic-3-tts-int8-2026-05-11.tar.bz2',
    },
    estimatedBytes: 180 * 1024 * 1024,
    supportedLanguages: <String>[
      'zh',
      'en',
      'ja',
      'ko',
      'es',
      'fr',
      'de',
      'pt',
      'ru',
      'ar',
    ],
    requiredFiles: <String>[
      'duration_predictor.int8.onnx',
      'text_encoder.int8.onnx',
      'vector_estimator.int8.onnx',
      'vocoder.int8.onnx',
      'tts.json',
      'unicode_indexer.bin',
      'voice.bin',
    ],
    ttsType: SherpaTtsModelType.supertonic,
    isRecommended: true,
  );

  static const VoiceModelSpec sileroVad = VoiceModelSpec(
    id: sileroVadId,
    name: 'Silero VAD',
    role: VoiceModelRole.vad,
    archiveFormat: VoiceArchiveFormat.rawFile,
    rawFileName: 'silero_vad.onnx',
    downloadUrls: <VoiceDownloadSource, String>{
      VoiceDownloadSource.modelScope:
          'https://modelscope.cn/models/csukuangfj/asr-models/resolve/master/silero_vad.onnx',
      VoiceDownloadSource.github:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad.onnx',
    },
    estimatedBytes: 2300 * 1024,
    supportedLanguages: <String>['all'],
    requiredFiles: <String>['silero_vad.onnx'],
    isRecommended: true,
  );

  static const List<VoiceModelSpec> all = <VoiceModelSpec>[
    qwen3Asr,
    supertonic3Tts,
    sileroVad,
  ];

  static VoiceModelSpec? findById(String id) {
    for (final spec in all) {
      if (spec.id == id) return spec;
    }
    return null;
  }

  static List<VoiceModelSpec> byRole(VoiceModelRole role) =>
      all.where((m) => m.role == role).toList(growable: false);

  /// 将 LumenFlow 应用 locale 代码映射为 Supertonic 3 识别的语言代码。
  static String resolveSupertonicLanguage(String localeCode) {
    final normalized = localeCode.trim().toLowerCase().split(RegExp(r'[-_]')).first;
    switch (normalized) {
      case 'zh':
      case 'lzh':
        return 'zh';
      case 'en':
      case 'ja':
      case 'ko':
      case 'es':
      case 'fr':
      case 'de':
      case 'pt':
      case 'ru':
      case 'ar':
        return normalized;
      default:
        return 'en';
    }
  }

  /// 根据待朗读文本的文字脚本自动推断语种（用于多语言混排回答时自动切语种），
  /// 无法区分（如拉丁语系）时回退到 [fallbackLocale]。
  static String detectLanguageForSpeech(
    String text, {
    String fallbackLocale = 'zh',
  }) {
    var cjk = 0;
    var kana = 0;
    var hangul = 0;
    var cyrillic = 0;
    var arabic = 0;
    var latin = 0;

    for (final rune in text.runes) {
      if ((rune >= 0x3040 && rune <= 0x30FF) ||
          (rune >= 0x31F0 && rune <= 0x31FF)) {
        kana++;
      } else if ((rune >= 0xAC00 && rune <= 0xD7AF) ||
          (rune >= 0x1100 && rune <= 0x11FF)) {
        hangul++;
      } else if ((rune >= 0x4E00 && rune <= 0x9FFF) ||
          (rune >= 0x3400 && rune <= 0x4DBF)) {
        cjk++;
      } else if (rune >= 0x0400 && rune <= 0x04FF) {
        cyrillic++;
      } else if (rune >= 0x0600 && rune <= 0x06FF) {
        arabic++;
      } else if ((rune >= 0x41 && rune <= 0x5A) ||
          (rune >= 0x61 && rune <= 0x7A)) {
        latin++;
      }
    }

    if (kana > 0 && kana * 4 >= cjk) return 'ja';
    if (hangul > 0 && hangul >= cjk) return 'ko';
    if (arabic > 0 && arabic >= latin) return 'ar';
    if (cyrillic > 0 && cyrillic >= latin) return 'ru';
    if (cjk > 0) return 'zh';

    final fallback = resolveSupertonicLanguage(fallbackLocale);
    if (latin > 0) {
      const latinLocales = <String>{'en', 'es', 'fr', 'de', 'pt'};
      return latinLocales.contains(fallback) ? fallback : 'en';
    }
    return fallback;
  }
}
