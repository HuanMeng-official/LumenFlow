import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../ai/providers/markdown_image_stream_extractor.dart';
import '../models/attachment.dart';
import '../utils/path_utils.dart';
import 'background_compute_worker.dart';

/// 将 AI 模型生成的图片（Base64）在后台 Isolate 解码并落盘到受管 attachments/ 目录。
///
/// 复用标准 [AttachmentType.image] 附件体系，因此自动享有：
/// 1. SQLite attachments 表持久化（无需额外建表）；
/// 2. 删除会话时自动清理未引用图片文件；
/// 3. 整库备份/跨设备归档/手机连接自动同步与路径重映射。
class GeneratedImageStore {
  GeneratedImageStore._();

  static const int _backgroundThresholdChars = 4096;
  static const int _maxGeneratedImageBytes = 25 * 1024 * 1024;
  static const int _maxBase64Chars = 36 * 1024 * 1024;

  static String _extensionForMime(String? mimeType) {
    final lower = (mimeType ?? '').trim().toLowerCase();
    if (lower.contains('jpeg') || lower.contains('jpg')) return 'jpg';
    if (lower.contains('webp')) return 'webp';
    if (lower.contains('gif')) return 'gif';
    return 'png';
  }

  /// 将 Base64 图片解码并写入受管 attachments/ 目录，返回可直接挂载到消息上的 [Attachment]。
  static Future<Attachment?> saveGeneratedImage({
    required String base64Data,
    String mimeType = 'image/png',
    DateTime? createdAt,
  }) async {
    final trimmed = base64Data.trim();
    if (trimmed.isEmpty || trimmed.length > _maxBase64Chars) return null;

    try {
      final Uint8List bytes = trimmed.length > _backgroundThresholdChars
          ? await BackgroundComputeWorker.instance.decodeBase64(trimmed)
          : Uint8List.fromList(base64Decode(trimmed));
      if (bytes.isEmpty || bytes.length > _maxGeneratedImageBytes) return null;

      final detectedMime = detectRasterImageMimeType(bytes);
      if (detectedMime == null) return null;

      final now = createdAt ?? DateTime.now();
      final ext = _extensionForMime(detectedMime);
      final hashHex = sha256.convert(bytes).toString().substring(0, 16);
      final fileName = 'generated_${now.millisecondsSinceEpoch}_$hashHex.$ext';
      final attachmentsDir = await PathUtils.getAttachmentsDirPath();
      final filePath = p.join(attachmentsDir, fileName);

      final file = File(filePath);
      if (!await file.exists()) {
        await file.writeAsBytes(bytes, flush: true);
      }

      return Attachment(
        id: 'gen_img_${now.microsecondsSinceEpoch}_$hashHex',
        fileName: fileName,
        filePath: filePath,
        type: AttachmentType.image,
        fileSize: bytes.length,
        mimeType: detectedMime,
        createdAt: now,
      );
    } catch (_) {
      return null;
    }
  }
}
