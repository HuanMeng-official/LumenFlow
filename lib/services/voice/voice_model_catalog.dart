import 'dart:io';

import 'package:path/path.dart' as p;

import 'voice_runtime_models.dart';

enum VoiceModelRole { asr, tts, vad }

enum VoiceArchiveFormat { tarBz2, rawFile }

enum VoiceDownloadSource { modelScope, github }

/// 随主模型包一同下载到模型目录内的配套单文件（例如 Whisper 的 decoder/tokens 或 Matcha 的 Vocos 声码器与英文词典）。
class VoiceModelExtraFile {
  const VoiceModelExtraFile({
    required this.fileName,
    required this.downloadUrls,
    required this.estimatedBytes,
    this.sha256Digests = const <String>{},
  });

  final String fileName;
  final Map<VoiceDownloadSource, List<String>> downloadUrls;
  final int estimatedBytes;

  /// 官方允许的小写十六进制 SHA-256 校验摘要集合（为空表示未固定摘要）。
  final Set<String> sha256Digests;

  bool get hasPinnedDigest => sha256Digests.isNotEmpty;

  List<String> downloadUrlsFor(VoiceDownloadSource source) {
    final candidates = downloadUrls[source];
    if (candidates != null && candidates.isNotEmpty) {
      return candidates;
    }
    return downloadUrls.values.first;
  }
}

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
    this.extraFiles = const <VoiceModelExtraFile>[],
    this.sha256Digests = const <String>{},
    this.rawFileName,
    this.asrType,
    this.ttsType,
    this.isRecommended = false,
  });

  final String id;
  final String name;
  final VoiceModelRole role;
  final VoiceArchiveFormat archiveFormat;
  final Map<VoiceDownloadSource, List<String>> downloadUrls;
  final int estimatedBytes;
  final List<String> supportedLanguages;
  final List<String> requiredFiles;
  final List<String> requiredDirs;
  final List<VoiceModelExtraFile> extraFiles;

  /// 主下载文件（归档或单文件）官方允许的小写十六进制 SHA-256 校验摘要集合。
  final Set<String> sha256Digests;
  final String? rawFileName;
  final SherpaAsrModelType? asrType;
  final SherpaTtsModelType? ttsType;
  final bool isRecommended;

  bool get hasPinnedDigest => sha256Digests.isNotEmpty;

  List<String> downloadUrlsFor(VoiceDownloadSource source) {
    final candidates = downloadUrls[source];
    if (candidates != null && candidates.isNotEmpty) {
      return candidates;
    }
    return downloadUrls.values.first;
  }

  String downloadUrlFor(VoiceDownloadSource source) {
    return downloadUrlsFor(source).first;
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
      case SherpaAsrModelType.whisper:
        return SherpaAsrModelConfig(
          type: SherpaAsrModelType.whisper,
          encoderPath: p.join(modelDir, 'small-encoder.int8.onnx'),
          decoderPath: p.join(modelDir, 'small-decoder.int8.onnx'),
          tokensPath: p.join(modelDir, 'small-tokens.txt'),
          language: '',
          numThreads: numThreads,
        );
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
      case SherpaTtsModelType.matcha:
        final lexicons = <String>[
          p.join(modelDir, 'lexicon.txt'),
          p.join(modelDir, 'lexicon-en-us.txt'),
        ].where((path) => File(path).existsSync()).toList(growable: false);
        final ruleFsts = <String>[
          p.join(modelDir, 'phone-zh.fst'),
          p.join(modelDir, 'date-zh.fst'),
          p.join(modelDir, 'number-zh.fst'),
        ].where((path) => File(path).existsSync()).toList(growable: false);
        return SherpaTtsModelConfig(
          type: SherpaTtsModelType.matcha,
          acousticModelPath: p.join(modelDir, 'model-steps-3.onnx'),
          vocoderPath: p.join(modelDir, 'vocos-16khz-univ.onnx'),
          tokensPath: p.join(modelDir, 'tokens.txt'),
          lexiconPath: lexicons.join(','),
          ruleFsts: ruleFsts.join(','),
          numThreads: numThreads,
        );
      case SherpaTtsModelType.zipvoice:
        final lexicons = <String>[
          p.join(modelDir, 'lexicon.txt'),
          p.join(modelDir, 'lexicon-en-us.txt'),
        ].where((path) => File(path).existsSync()).toList(growable: false);
        return SherpaTtsModelConfig(
          type: SherpaTtsModelType.zipvoice,
          tokensPath: p.join(modelDir, 'tokens.txt'),
          encoderPath: p.join(modelDir, 'encoder.int8.onnx'),
          decoderPath: p.join(modelDir, 'decoder.int8.onnx'),
          vocoderPath: p.join(modelDir, 'vocos_24khz.onnx'),
          lexiconPath: lexicons.join(','),
          numThreads: numThreads,
        );
      case SherpaTtsModelType.kokoro:
        final lexicons = <String>[
          p.join(modelDir, 'lexicon-us-en.txt'),
          p.join(modelDir, 'lexicon-zh.txt'),
        ].where((path) => File(path).existsSync()).toList(growable: false);
        final ruleFsts = <String>[
          p.join(modelDir, 'phone-zh.fst'),
          p.join(modelDir, 'date-zh.fst'),
          p.join(modelDir, 'number-zh.fst'),
        ].where((path) => File(path).existsSync()).toList(growable: false);
        return SherpaTtsModelConfig(
          type: SherpaTtsModelType.kokoro,
          modelPath: p.join(modelDir, 'model.int8.onnx'),
          voicesPath: p.join(modelDir, 'voices.bin'),
          tokensPath: p.join(modelDir, 'tokens.txt'),
          dataDir: p.join(modelDir, 'espeak-ng-data'),
          lexiconPath: lexicons.join(','),
          ruleFsts: ruleFsts.join(','),
          numThreads: numThreads,
        );
      default:
        throw UnsupportedError('Unsupported TTS spec type: $ttsType');
    }
  }

  /// 按已安装目录构建 VAD 加载配置（默认最大语音段 18 秒，配合 Whisper 30 秒窗口上限防截断）。
  SherpaVadModelConfig buildVadConfig(
    String modelDir, {
    double threshold = 0.5,
    double minSilenceDuration = 0.5,
    double maxSpeechDuration = 18.0,
  }) {
    if (role != VoiceModelRole.vad) {
      throw StateError('Model $id is not a VAD model');
    }
    return SherpaVadModelConfig(
      modelPath: p.join(modelDir, rawFileName ?? 'silero_vad.onnx'),
      threshold: threshold,
      minSilenceDuration: minSilenceDuration,
      maxSpeechDuration: maxSpeechDuration,
    );
  }
}

/// 内置多语言离线语音模型目录（Qwen3-ASR 0.6B + Supertonic 3 + Silero VAD）。
class VoiceModelCatalog {
  VoiceModelCatalog._();

  static const String whisperSmallAsrId = 'whisper-small-int8';
  static const String matchaZhEnTtsId = 'matcha-icefall-zh-en';
  static const String supertonic3TtsId = 'supertonic-3-tts-int8';
  static const String sileroVadId = 'silero-vad';

  /// Supertonic 3 官方支持的全部语种代码（31 语种，不含中文 `zh`）。
  static const Set<String> supertonicSupportedLanguages = <String>{
    'en',
    'ko',
    'ja',
    'ar',
    'bg',
    'cs',
    'da',
    'de',
    'el',
    'es',
    'et',
    'fi',
    'fr',
    'hi',
    'hr',
    'hu',
    'id',
    'it',
    'lt',
    'lv',
    'nl',
    'pl',
    'pt',
    'ro',
    'ru',
    'sk',
    'sl',
    'sv',
    'tr',
    'uk',
    'vi',
  };

  static const VoiceModelSpec whisperSmallAsr = VoiceModelSpec(
    id: whisperSmallAsrId,
    name: 'Whisper Small (INT8)',
    role: VoiceModelRole.asr,
    archiveFormat: VoiceArchiveFormat.rawFile,
    rawFileName: 'small-encoder.int8.onnx',
    downloadUrls: <VoiceDownloadSource, List<String>>{
      VoiceDownloadSource.modelScope: <String>[
        'https://hf-mirror.com/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-encoder.int8.onnx',
        'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-encoder.int8.onnx',
      ],
      VoiceDownloadSource.github: <String>[
        'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-encoder.int8.onnx',
      ],
    },
    sha256Digests: <String>{
      '4cbe7b22fa9026b843b60a68640c747de05bafb1a11b57edc0e66c232d9f33a9',
    },
    extraFiles: <VoiceModelExtraFile>[
      VoiceModelExtraFile(
        fileName: 'small-decoder.int8.onnx',
        downloadUrls: <VoiceDownloadSource, List<String>>{
          VoiceDownloadSource.modelScope: <String>[
            'https://hf-mirror.com/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-decoder.int8.onnx',
            'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-decoder.int8.onnx',
          ],
          VoiceDownloadSource.github: <String>[
            'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-decoder.int8.onnx',
          ],
        },
        sha256Digests: <String>{
          'acad50b5c782696e91b55914cc5ab4f756f1532f76e22aa6fc615f39fb69a8ee',
        },
        estimatedBytes: 262226114,
      ),
      VoiceModelExtraFile(
        fileName: 'small-tokens.txt',
        downloadUrls: <VoiceDownloadSource, List<String>>{
          VoiceDownloadSource.modelScope: <String>[
            'https://hf-mirror.com/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-tokens.txt',
            'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-tokens.txt',
          ],
          VoiceDownloadSource.github: <String>[
            'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-tokens.txt',
          ],
        },
        sha256Digests: <String>{
          'b34b360dbb493e781e479794586d661700670d65564001f23024971d1f2fa126',
        },
        estimatedBytes: 816730,
      ),
    ],
    estimatedBytes: 112442483 + 262226114 + 816730,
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
      'small-encoder.int8.onnx',
      'small-decoder.int8.onnx',
      'small-tokens.txt',
    ],
    asrType: SherpaAsrModelType.whisper,
    isRecommended: true,
  );

  static const VoiceModelSpec matchaZhEnTts = VoiceModelSpec(
    id: matchaZhEnTtsId,
    name: 'Matcha ZH/EN TTS',
    role: VoiceModelRole.tts,
    archiveFormat: VoiceArchiveFormat.tarBz2,
    downloadUrls: <VoiceDownloadSource, List<String>>{
      VoiceDownloadSource.modelScope: <String>[
        'https://gh-proxy.com/https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/matcha-icefall-zh-en.tar.bz2',
        'https://ghproxy.net/https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/matcha-icefall-zh-en.tar.bz2',
        'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/matcha-icefall-zh-en.tar.bz2',
      ],
      VoiceDownloadSource.github: <String>[
        'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/matcha-icefall-zh-en.tar.bz2',
      ],
    },
    sha256Digests: <String>{
      '271b804af570400d3bcdcb53bf6e53cc9f75180ee763b9f13eb5eaf2b0d086ef',
    },
    extraFiles: <VoiceModelExtraFile>[
      VoiceModelExtraFile(
        fileName: 'vocos-16khz-univ.onnx',
        downloadUrls: <VoiceDownloadSource, List<String>>{
          VoiceDownloadSource.modelScope: <String>[
            'https://gh-proxy.com/https://github.com/k2-fsa/sherpa-onnx/releases/download/vocoder-models/vocos-16khz-univ.onnx',
            'https://ghproxy.net/https://github.com/k2-fsa/sherpa-onnx/releases/download/vocoder-models/vocos-16khz-univ.onnx',
            'https://github.com/k2-fsa/sherpa-onnx/releases/download/vocoder-models/vocos-16khz-univ.onnx',
          ],
          VoiceDownloadSource.github: <String>[
            'https://github.com/k2-fsa/sherpa-onnx/releases/download/vocoder-models/vocos-16khz-univ.onnx',
          ],
        },
        sha256Digests: <String>{
          'b599142a1fb8ff03de3e84ac35ff537c619e56f4267a6fe894851a42844acf9e',
        },
        estimatedBytes: 53882848,
      ),
      VoiceModelExtraFile(
        fileName: 'lexicon-en-us.txt',
        downloadUrls: <VoiceDownloadSource, List<String>>{
          VoiceDownloadSource.modelScope: <String>[
            'https://gh-proxy.com/https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/lexicon-en-us.txt',
            'https://ghproxy.net/https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/lexicon-en-us.txt',
            'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/lexicon-en-us.txt',
          ],
          VoiceDownloadSource.github: <String>[
            'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/lexicon-en-us.txt',
          ],
        },
        sha256Digests: <String>{
          '8b67ae549a465eee78f92ecb74644ad90c3c58ce65f19c68baf85878a10ef73a',
        },
        estimatedBytes: 6305773,
      ),
    ],
    estimatedBytes: 79033838 + 53882848 + 6305773,
    supportedLanguages: <String>['zh', 'en'],
    requiredFiles: <String>[
      'model-steps-3.onnx',
      'tokens.txt',
      'lexicon.txt',
      'vocos-16khz-univ.onnx',
      'lexicon-en-us.txt',
    ],
    ttsType: SherpaTtsModelType.matcha,
    isRecommended: true,
  );

  static const VoiceModelSpec supertonic3Tts = VoiceModelSpec(
    id: supertonic3TtsId,
    name: 'Supertonic 3 TTS (INT8)',
    role: VoiceModelRole.tts,
    archiveFormat: VoiceArchiveFormat.tarBz2,
    downloadUrls: <VoiceDownloadSource, List<String>>{
      VoiceDownloadSource.modelScope: <String>[
        'https://modelscope.cn/models/csukuangfj/tts-models/resolve/master/sherpa-onnx-supertonic-3-tts-int8-2026-05-11.tar.bz2',
        'https://gh-proxy.com/https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/sherpa-onnx-supertonic-3-tts-int8-2026-05-11.tar.bz2',
        'https://ghproxy.net/https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/sherpa-onnx-supertonic-3-tts-int8-2026-05-11.tar.bz2',
      ],
      VoiceDownloadSource.github: <String>[
        'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/sherpa-onnx-supertonic-3-tts-int8-2026-05-11.tar.bz2',
      ],
    },
    sha256Digests: <String>{
      '82fa96f91c4ef8abaae3a14a3f4153facf88bed821d1f7331cec2700f432c427',
    },
    estimatedBytes: 128774318,
    supportedLanguages: <String>[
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
    name: 'Silero VAD v5',
    role: VoiceModelRole.vad,
    archiveFormat: VoiceArchiveFormat.rawFile,
    rawFileName: 'silero_vad.onnx',
    downloadUrls: <VoiceDownloadSource, List<String>>{
      VoiceDownloadSource.modelScope: <String>[
        'https://modelscope.cn/models/pengzhendong/silero-vad/resolve/master/silero_vad.onnx',
        'https://gh-proxy.com/https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad_v5.onnx',
        'https://ghproxy.net/https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad_v5.onnx',
      ],
      VoiceDownloadSource.github: <String>[
        'https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad_v5.onnx',
      ],
    },
    sha256Digests: <String>{
      // ModelScope pengzhendong/silero-vad silero_vad.onnx (2,327,524 B)
      '2623a2953f6ff3d2c1e61740c6cdb7168133479b267dfef114a4a3cc5bdd788f',
      // GitHub k2-fsa/sherpa-onnx asr-models silero_vad_v5.onnx (2,313,101 B)
      '6b99cbfd39246b6706f98ec13c7c50c6b299181f2474fa05cbc8046acc274396',
    },
    estimatedBytes: 2327524,
    supportedLanguages: <String>['all'],
    requiredFiles: <String>['silero_vad.onnx'],
    isRecommended: true,
  );

  static const List<VoiceModelSpec> all = <VoiceModelSpec>[
    whisperSmallAsr,
    matchaZhEnTts,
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

  /// 将 LumenFlow 应用 locale 代码归一化为语种标识（保留 `zh`，`lzh` 映射为 `zh`）。
  static String normalizeSpeechLocale(String localeCode) {
    final normalized =
        localeCode.trim().toLowerCase().split(RegExp(r'[-_]')).first;
    if (normalized == 'lzh') return 'zh';
    if (normalized.isEmpty) return 'en';
    return normalized;
  }

  /// 将 locale 映射为 Supertonic 3 合法语言代码；若为中文或不支持的语种则返回 `null`。
  static String? resolveSupertonicLanguage(String localeCode) {
    final normalized = normalizeSpeechLocale(localeCode);
    if (supertonicSupportedLanguages.contains(normalized)) {
      return normalized;
    }
    return null;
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

    final fallback = normalizeSpeechLocale(fallbackLocale);
    if (latin > 0) {
      const latinLocales = <String>{'en', 'es', 'fr', 'de', 'pt'};
      return latinLocales.contains(fallback) ? fallback : 'en';
    }
    return fallback;
  }
}
