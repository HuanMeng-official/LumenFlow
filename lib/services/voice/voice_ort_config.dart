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
