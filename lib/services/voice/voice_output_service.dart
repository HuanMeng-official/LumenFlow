import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../settings_service.dart';
import 'sherpa_voice_runtime.dart';
import 'voice_audio_codec.dart';
import 'voice_input_service.dart' show VoiceModelNotInstalledException;
import 'voice_model_catalog.dart';
import 'voice_model_manager.dart';
import 'voice_runtime_models.dart';
import 'voice_text_processor.dart';
import 'win32_wav_player.dart';

enum VoicePlaybackPhase { idle, synthesizing, playing }

class VoicePlaybackState {
  const VoicePlaybackState({
    required this.phase,
    this.activeMessageId,
    this.currentChunkIndex = 0,
    this.totalChunks = 0,
  });

  static const VoicePlaybackState idle = VoicePlaybackState(
    phase: VoicePlaybackPhase.idle,
  );

  final VoicePlaybackPhase phase;
  final String? activeMessageId;
  final int currentChunkIndex;
  final int totalChunks;

  bool get isIdle => phase == VoicePlaybackPhase.idle;
  bool get isActive => phase != VoicePlaybackPhase.idle;

  bool isActiveFor(String messageId) =>
      isActive && activeMessageId == messageId;
}

/// 跨平台本地语音播报服务（Markdown 清洗 -> 智能分句 -> 自动语种识别 -> Supertonic 3 预取流式合成 + `audioplayers` 播放）。
class VoiceOutputService {
  VoiceOutputService._({
    SherpaVoiceRuntime? runtime,
    VoiceModelManager? modelManager,
    SettingsService? settingsService,
  }) : _runtime = runtime ?? SherpaVoiceRuntime.instance,
       _modelManager = modelManager ?? VoiceModelManager.instance,
       _settingsService = settingsService ?? SettingsService();

  static final VoiceOutputService instance = VoiceOutputService._();

  final SherpaVoiceRuntime _runtime;
  final VoiceModelManager _modelManager;
  final SettingsService _settingsService;

  AudioPlayer? _player;
  int _generation = 0;
  String? _loadedTtsModelId;
  String? _cachedLexiconPath;
  Set<String>? _cachedEnglishLexicon;
  Completer<void>? _chunkCompleteCompleter;
  StreamSubscription<void>? _completeSub;
  final Set<String> _activeTempFiles = <String>{};

  final ValueNotifier<VoicePlaybackState> stateNotifier =
      ValueNotifier<VoicePlaybackState>(VoicePlaybackState.idle);

  VoicePlaybackState get state => stateNotifier.value;

  Future<bool> isTtsModelInstalled() async {
    final matcha = await _modelManager.inspectModel(
      VoiceModelCatalog.matchaZhEnTts,
    );
    if (matcha.isInstalled) return true;
    final supertonic = await _modelManager.inspectModel(
      VoiceModelCatalog.supertonic3Tts,
    );
    return supertonic.isInstalled;
  }

  /// 按当前语种选择最合适的已安装 TTS 模型（中文走 Matcha ZH/EN，其他 31 语种优先 Supertonic 3，英文可自动兼容两者）。
  VoiceModelSpec _resolveTtsModelForLanguage({
    required String lang,
    required bool hasMatcha,
    required bool hasSupertonic,
  }) {
    if (lang == 'zh') {
      if (hasMatcha) return VoiceModelCatalog.matchaZhEnTts;
      throw const VoiceModelNotInstalledException(
        VoiceModelCatalog.matchaZhEnTts,
      );
    }
    if (VoiceModelCatalog.supertonicSupportedLanguages.contains(lang)) {
      if (hasSupertonic) return VoiceModelCatalog.supertonic3Tts;
      if (lang == 'en' && hasMatcha) {
        return VoiceModelCatalog.matchaZhEnTts;
      }
      throw const VoiceModelNotInstalledException(
        VoiceModelCatalog.supertonic3Tts,
      );
    }
    if (hasSupertonic) return VoiceModelCatalog.supertonic3Tts;
    if (hasMatcha) return VoiceModelCatalog.matchaZhEnTts;
    throw const VoiceModelNotInstalledException(
      VoiceModelCatalog.supertonic3Tts,
    );
  }

  Future<Set<String>?> _loadEnglishLexicon(String modelDir) async {
    final lexiconPath = p.join(modelDir, 'lexicon-en-us.txt');
    if (_cachedLexiconPath == lexiconPath && _cachedEnglishLexicon != null) {
      return _cachedEnglishLexicon;
    }
    final file = File(lexiconPath);
    if (!await file.exists()) return null;
    try {
      final words = await Isolate.run(() {
        final content = File(lexiconPath).readAsStringSync();
        return VoiceTextProcessor.parseLexiconWords(content);
      });
      _cachedLexiconPath = lexiconPath;
      _cachedEnglishLexicon = words;
      return words;
    } catch (_) {
      return null;
    }
  }

  /// 朗读指定消息；若当前正在朗读同一条消息，则再次调用立即停止（toggle 语义）。
  Future<void> speakMessage({
    required String messageId,
    required String markdownText,
    String? fallbackLocale,
  }) async {
    if (state.isActiveFor(messageId)) {
      await stop();
      return;
    }

    final matchaStatus = await _modelManager.inspectModel(
      VoiceModelCatalog.matchaZhEnTts,
    );
    final supertonicStatus = await _modelManager.inspectModel(
      VoiceModelCatalog.supertonic3Tts,
    );
    final hasMatcha = matchaStatus.isInstalled;
    final hasSupertonic = supertonicStatus.isInstalled;

    final cleaned = VoiceTextProcessor.prepareForSpeech(markdownText);
    final chunks = VoiceTextProcessor.splitIntoSpeechChunks(cleaned);
    if (chunks.isEmpty) return;

    final effectiveLocale =
        fallbackLocale ?? await _settingsService.getLocale();
    final firstLang = VoiceModelCatalog.detectLanguageForSpeech(
      chunks.first,
      fallbackLocale: effectiveLocale,
    );
    // 先校验首句所需 TTS 模型是否已安装，缺失时直接抛出明确提示
    _resolveTtsModelForLanguage(
      lang: firstLang,
      hasMatcha: hasMatcha,
      hasSupertonic: hasSupertonic,
    );

    await stop();
    final gen = ++_generation;

    final speed = await _settingsService.getVoiceTtsSpeed();
    final speakerId = await _settingsService.getVoiceTtsSpeakerId();
    final numSteps = await _settingsService.getVoiceTtsNumSteps();

    stateNotifier.value = VoicePlaybackState(
      phase: VoicePlaybackPhase.synthesizing,
      activeMessageId: messageId,
      currentChunkIndex: 0,
      totalChunks: chunks.length,
    );

    try {
      Future<void> ensureModelLoaded(VoiceModelSpec spec) async {
        if (_runtime.activeTtsConfig != null && _loadedTtsModelId == spec.id) {
          return;
        }
        await _modelManager.activateTtsModel(spec);
        _loadedTtsModelId = spec.id;
      }

      Future<VoiceSynthesisResult> synthesizeChunk(int idx) async {
        final chunkText = chunks[idx];
        final lang = VoiceModelCatalog.detectLanguageForSpeech(
          chunkText,
          fallbackLocale: effectiveLocale,
        );
        final spec = _resolveTtsModelForLanguage(
          lang: lang,
          hasMatcha: hasMatcha,
          hasSupertonic: hasSupertonic,
        );
        await ensureModelLoaded(spec);
        if (gen != _generation) {
          return VoiceSynthesisResult(
            samples: Float32List(0),
            sampleRate: 16000,
            wavBytes: Uint8List(0),
          );
        }

        if (spec.ttsType == SherpaTtsModelType.matcha) {
          final lexiconWords = await _loadEnglishLexicon(
            matchaStatus.directoryPath,
          );
          if (gen != _generation) {
            return VoiceSynthesisResult(
              samples: Float32List(0),
              sampleRate: 16000,
              wavBytes: Uint8List(0),
            );
          }
          final normalizedChunk = VoiceTextProcessor.normalizeForLexiconTts(
            chunkText,
            knownEnglishWords: lexiconWords,
          );
          return _runtime.synthesize(
            normalizedChunk,
            speakerId: 0,
            speed: speed,
          );
        }

        final supertonicLang =
            VoiceModelCatalog.resolveSupertonicLanguage(lang) ?? 'en';
        return _runtime.synthesize(
          chunkText,
          speakerId: speakerId,
          speed: speed,
          language: supertonicLang,
          numSteps: numSteps,
        );
      }

      // 流水线预取：播放第 i 句的同时在后台 Worker Isolate 预合成第 i+1 句，降低句间停顿
      Future<VoiceSynthesisResult>? nextSynthesis = synthesizeChunk(0);

      for (var i = 0; i < chunks.length; i++) {
        if (gen != _generation) return;

        stateNotifier.value = VoicePlaybackState(
          phase: VoicePlaybackPhase.synthesizing,
          activeMessageId: messageId,
          currentChunkIndex: i,
          totalChunks: chunks.length,
        );

        final currentFuture = nextSynthesis!;
        nextSynthesis = null;
        final ttsResult = await currentFuture;
        if (gen != _generation) return;

        // 若下一句与本句使用同一套 TTS 模型，播放本句时后台立即预合成下一句；
        // 若需要跨语言切换另一套 TTS，则等本句播完后再由 _loadTts 先释放旧 Session 再加载新模型，避免两套 TTS 并存。
        if (i + 1 < chunks.length) {
          final nextLang = VoiceModelCatalog.detectLanguageForSpeech(
            chunks[i + 1],
            fallbackLocale: effectiveLocale,
          );
          try {
            final nextSpec = _resolveTtsModelForLanguage(
              lang: nextLang,
              hasMatcha: hasMatcha,
              hasSupertonic: hasSupertonic,
            );
            if (nextSpec.id == _loadedTtsModelId) {
              nextSynthesis = synthesizeChunk(i + 1);
              unawaited(nextSynthesis.then<void>((_) {}, onError: (_) {}));
            }
          } catch (_) {
            // 下一句缺失对应模型时延后到下一轮再显式报错
          }
        }

        if (ttsResult.samples.isEmpty) continue;

        stateNotifier.value = VoicePlaybackState(
          phase: VoicePlaybackPhase.playing,
          activeMessageId: messageId,
          currentChunkIndex: i,
          totalChunks: chunks.length,
        );

        await _playSamples(ttsResult, gen);

        if (i + 1 < chunks.length && nextSynthesis == null && gen == _generation) {
          nextSynthesis = synthesizeChunk(i + 1);
        }
      }
    } finally {
      if (gen == _generation) {
        stateNotifier.value = VoicePlaybackState.idle;
      }
    }
  }

  /// 试听单句示例（用于设置页快速验证音色、语速与扩散步数）。
  Future<void> speakSample(String text, {String? fallbackLocale}) {
    return speakMessage(
      messageId: '__voice_settings_sample__',
      markdownText: text,
      fallbackLocale: fallbackLocale,
    );
  }

  /// 立即停止当前播报并释放音频焦点与临时 WAV 文件。
  Future<void> stop() async {
    _generation++;
    final pending = _chunkCompleteCompleter;
    _chunkCompleteCompleter = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }
    if (Platform.isWindows) {
      Win32WavPlayer.stop();
    } else {
      try {
        await _player?.stop();
      } catch (_) {}
    }
    stateNotifier.value = VoicePlaybackState.idle;
    await _cleanupTempFiles();
  }

  Future<void> _playSamples(VoiceSynthesisResult result, int gen) async {
    if (gen != _generation) return;

    final wavBytes = result.wavBytes.isNotEmpty
        ? result.wavBytes
        : VoiceAudioCodec.encodeWavPcm16(
            result.samples,
            sampleRate: result.sampleRate,
          );
    final tempPath = p.join(
      Directory.systemTemp.path,
      'lumen_voice_out_${gen}_${DateTime.now().microsecondsSinceEpoch}.wav',
    );
    final tempFile = File(tempPath);
    await tempFile.writeAsBytes(wavBytes, flush: true);
    _activeTempFiles.add(tempPath);

    try {
      if (gen != _generation) return;

      // Windows 平台使用原生 WinMM (PlaySoundW) 播放 WAV，彻底避开 audioplayers_windows
      // 在非平台线程发送 EventChannel 消息引发的 Flutter 线程报错与闪退。
      if (Platform.isWindows) {
        final expectedMs = ((result.durationSeconds * 1000).ceil() + 8000)
            .clamp(10000, 180000);
        await Win32WavPlayer.playFile(tempPath).timeout(
          Duration(milliseconds: expectedMs),
          onTimeout: () => Win32WavPlayer.stop(),
        );
        return;
      }

      final player = _ensurePlayer();
      final completer = Completer<void>();
      _chunkCompleteCompleter = completer;

      await player.play(DeviceFileSource(tempPath));
      if (gen != _generation) {
        await player.stop();
        return;
      }

      // 增加安全超时兜底（音频时长 + 8 秒），避免平台播放事件丢失导致永久挂起
      final expectedMs = ((result.durationSeconds * 1000).ceil() + 8000).clamp(
        10000,
        180000,
      );
      await completer.future.timeout(
        Duration(milliseconds: expectedMs),
        onTimeout: () {},
      );
    } finally {
      _chunkCompleteCompleter = null;
      _activeTempFiles.remove(tempPath);
      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}
    }
  }

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;

    final player = AudioPlayer(playerId: 'lumen_local_tts');
    _completeSub = player.onPlayerComplete.listen((_) {
      final pending = _chunkCompleteCompleter;
      if (pending != null && !pending.isCompleted) {
        pending.complete();
      }
    });
    _player = player;
    return player;
  }

  Future<void> _cleanupTempFiles() async {
    final paths = List<String>.of(_activeTempFiles);
    _activeTempFiles.clear();
    for (final path in paths) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
  }

  Future<void> dispose() async {
    await stop();
    await _completeSub?.cancel();
    _completeSub = null;
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}
