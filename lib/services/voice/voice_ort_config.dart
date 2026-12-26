import 'dart:io';

import 'package:path/path.dart' as p;

import '../../utils/path_utils.dart';

/// ONNX Runtime 1.28.2 CPU 会话配置管理（生成并挂载 `cpu.config`）。
///
/// 通过 `sherpa-onnx` 的 `provider = "cpu:<cpu.config 路径>"` 语法注入底层 ORT
/// `SessionOptions`，抑制 ARM64（arm64-v8a）权重预打包 / KleidiAI 引发的内存膨胀，
/// 并关闭 CPU Memory Arena 残留。
class VoiceOrtConfig {
  VoiceOrtConfig._();

  static const String fileName = 'cpu.config';

  /// Silero-VAD 固定单线程，避免抢占推理核与 UI 线程。
  static const int vadNumThreads = 1;

  /// Whisper-small (INT8) 与本地 TTS 推理线程区间（手机端控制在 2–4 线程，
  /// 避免调度到能效小核导致同步开销大于并行收益）。
  static const int minInferenceThreads = 2;
  static const int maxInferenceThreads = 4;

  /// 根据当前设备核心数返回推荐的 ASR / TTS 推理线程数（严格落在 2–4 之间）。
  static int recommendedInferenceThreads({int? processorCount}) {
    final cores = processorCount ?? Platform.numberOfProcessors;
    return (cores ~/ 2).clamp(minInferenceThreads, maxInferenceThreads);
  }

  /// 限制调用方传入的 ASR / TTS 线程数，移动端强制收敛至 2–4 线程。
  static int normalizeInferenceThreads(int requested, {bool? isMobile}) {
    final mobile = isMobile ?? (Platform.isAndroid || Platform.isIOS);
    if (mobile) {
      return requested.clamp(minInferenceThreads, maxInferenceThreads);
    }
    return requested.clamp(1, maxInferenceThreads);
  }

  static const String defaultCpuConfigContent = '''
SessionConfig.session.disable_prepacking=1
SessionConfig.mlas.disable_kleidiai=1

EnableCpuMemArena=0
EnableMemPattern=0
''';

  /// 确保受管语音模型目录下的 `cpu.config` 已落盘且与最新配置一致，返回其绝对路径。
  static Future<String> ensureCpuConfigFile({String? directoryPath}) async {
    final baseDir = directoryPath ?? await PathUtils.getVoiceModelsDirPath();
    final dir = Directory(baseDir);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final file = File(p.join(dir.path, fileName));
    String? existing;
    if (await file.exists()) {
      try {
        existing = await file.readAsString();
      } catch (_) {
        existing = null;
      }
    }
    if (existing != defaultCpuConfigContent) {
      await file.writeAsString(defaultCpuConfigContent, flush: true);
    }
    return file.path;
  }

  /// 将默认的 `cpu` provider 解析为 `cpu:<cpu.config 绝对路径>`；
  /// 若调用方已显式指定非 cpu provider 或自定义配置文件，则保持原值。
  static String resolveProviderString(
    String provider, {
    required String? cpuConfigPath,
  }) {
    final trimmed = provider.trim();
    if (cpuConfigPath == null || cpuConfigPath.isEmpty) {
      return trimmed.isEmpty ? 'cpu' : trimmed;
    }
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'cpu') {
      return 'cpu:$cpuConfigPath';
    }
    return trimmed;
  }
}
