import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../models/conversation.dart';
import '../models/message.dart';
import '../utils/path_utils.dart';
import 'background_compute_worker.dart';

/// 管理 Computer Use 桌面截屏预览的受管磁盘存储。
///
/// 设计目标：
/// - 截屏字节按内容 SHA-256 去重落盘到 `<appDataDir>/computer_use_previews/`，
///   SQLite 的 `messages.tool_calls` JSON 仅保存轻量本地路径 `previewImagePath`，
///   彻底避免单条消息膨胀到数 MB Base64 拖慢加载、反序列化与内存占用；
/// - 大图 Base64 编解码走常驻后台 [BackgroundComputeWorker]，不阻塞 UI 线程；
/// - 跨设备归档/手机连接导出时自动回填内联 `previewImageBase64` 并剥离宿主本地路径，
///   对端导入时再自动落盘到对端本地目录。
class ComputerUsePreviewStore {
  ComputerUsePreviewStore._();

  static const int _backgroundThresholdBytes = 4096;

  static String _extensionForMime(String? mimeType) {
    final normalized = (mimeType ?? '').trim().toLowerCase();
    if (normalized.contains('jpeg') || normalized.contains('jpg')) {
      return 'jpg';
    }
    if (normalized.contains('webp')) {
      return 'webp';
    }
    return 'png';
  }

  /// 将 Base64 截屏解码并按内容哈希去重写入受管目录，返回绝对文件路径；失败返回 null。
  static Future<String?> saveBase64Preview({
    required String base64Data,
    String? mimeType,
  }) async {
    final trimmed = base64Data.trim();
    if (trimmed.isEmpty) return null;

    try {
      final Uint8List bytes = trimmed.length > _backgroundThresholdBytes
          ? await BackgroundComputeWorker.instance.decodeBase64(trimmed)
          : Uint8List.fromList(base64Decode(trimmed));
      if (bytes.isEmpty) return null;

      final dirPath = await PathUtils.getComputerUsePreviewsDirPath();
      final hashHex = sha256.convert(bytes).toString().substring(0, 24);
      final ext = _extensionForMime(mimeType);
      final targetPath = p.join(dirPath, 'cu_$hashHex.$ext');
      final file = File(targetPath);
      if (!await file.exists()) {
        await file.writeAsBytes(bytes, flush: false);
      }
      return targetPath;
    } catch (_) {
      return null;
    }
  }

  /// 将单条消息中仍内联 `previewImageBase64` 的工具调用外置到磁盘，并清空内联 Base64。
  static Future<Message> externalizeMessage(Message message) async {
    if (message.toolCalls.isEmpty) return message;
    final hasInline = message.toolCalls.any(
      (call) =>
          call.previewImageBase64 != null &&
          call.previewImageBase64!.isNotEmpty,
    );
    if (!hasInline) return message;

    var changed = false;
    final updatedCalls = <MessageToolCall>[];
    for (final call in message.toolCalls) {
      final b64 = call.previewImageBase64;
      if (b64 == null || b64.isEmpty) {
        updatedCalls.add(call);
        continue;
      }
      if (call.previewImagePath != null &&
          call.previewImagePath!.isNotEmpty &&
          await File(call.previewImagePath!).exists()) {
        updatedCalls.add(call.copyWith(clearPreviewBase64: true));
        changed = true;
        continue;
      }
      final savedPath = await saveBase64Preview(
        base64Data: b64,
        mimeType: call.previewMimeType,
      );
      if (savedPath != null) {
        updatedCalls.add(
          call.copyWith(
            previewImagePath: savedPath,
            clearPreviewBase64: true,
          ),
        );
        changed = true;
      } else {
        updatedCalls.add(call);
      }
    }
    return changed ? message.copyWith(toolCalls: updatedCalls) : message;
  }

  /// 将整个会话中内联 Base64 的预览截屏外置落盘。
  static Future<Conversation> externalizeConversation(
    Conversation conversation,
  ) async {
    if (conversation.messages.isEmpty) return conversation;
    var changed = false;
    final updatedMessages = <Message>[];
    for (final message in conversation.messages) {
      final next = await externalizeMessage(message);
      if (!identical(next, message)) changed = true;
      updatedMessages.add(next);
    }
    return changed
        ? conversation.copyWith(messages: updatedMessages)
        : conversation;
  }

  /// 为跨设备同步/归档导出准备会话：将本地 `previewImagePath` 转为内联 Base64 并剥离本机路径。
  static Future<Conversation> inlineConversationForExport(
    Conversation conversation,
  ) async {
    if (conversation.messages.isEmpty) return conversation;
    var changed = false;
    final updatedMessages = <Message>[];
    for (final message in conversation.messages) {
      if (message.toolCalls.isEmpty) {
        updatedMessages.add(message);
        continue;
      }
      final hasDiskPreview = message.toolCalls.any(
        (call) =>
            call.previewImagePath != null && call.previewImagePath!.isNotEmpty,
      );
      if (!hasDiskPreview) {
        updatedMessages.add(message);
        continue;
      }

      var msgChanged = false;
      final updatedCalls = <MessageToolCall>[];
      for (final call in message.toolCalls) {
        final previewPath = call.previewImagePath;
        if (previewPath == null || previewPath.isEmpty) {
          updatedCalls.add(call);
          continue;
        }
        String? b64 = call.previewImageBase64;
        if (b64 == null || b64.isEmpty) {
          try {
            final file = File(previewPath);
            if (await file.exists()) {
              final bytes = await file.readAsBytes();
              if (bytes.isNotEmpty) {
                b64 = bytes.length > _backgroundThresholdBytes
                    ? await BackgroundComputeWorker.instance.encodeBase64(bytes)
                    : base64Encode(bytes);
              }
            }
          } catch (_) {
            b64 = null;
          }
        }
        updatedCalls.add(
          call.copyWith(
            previewImageBase64: b64,
            clearPreviewPath: true,
          ),
        );
        msgChanged = true;
      }

      if (msgChanged) {
        changed = true;
        updatedMessages.add(message.copyWith(toolCalls: updatedCalls));
      } else {
        updatedMessages.add(message);
      }
    }
    return changed
        ? conversation.copyWith(messages: updatedMessages)
        : conversation;
  }

  /// 提取一个会话内全部引用的本地预览文件路径。
  static Set<String> collectPreviewPaths(Conversation conversation) {
    final paths = <String>{};
    for (final message in conversation.messages) {
      for (final call in message.toolCalls) {
        final previewPath = call.previewImagePath;
        if (previewPath != null && previewPath.isNotEmpty) {
          paths.add(previewPath);
        }
      }
    }
    return paths;
  }

  /// 安全清理不再被任何会话引用的受管预览截屏文件。
  static Future<void> deleteUnreferencedPreviews(
    Iterable<String> candidatePaths,
    Future<bool> Function(String filePath) isReferenced,
  ) async {
    final paths = candidatePaths.where((s) => s.isNotEmpty).toSet();
    if (paths.isEmpty) return;

    final previewsDir = p.normalize(await PathUtils.getComputerUsePreviewsDirPath());
    for (final rawPath in paths) {
      try {
        final normalized = p.normalize(rawPath);
        if (!p.isWithin(previewsDir, normalized)) continue;
        if (await isReferenced(rawPath)) continue;
        final file = File(normalized);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {
        // 清理失败不影响主流程。
      }
    }
  }
}
