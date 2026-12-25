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
/// 1. 截屏字节按内容 SHA-256 去重落盘到应用数据目录下的 computer_use_previews/，
///   SQLite 的 messages.tool_calls JSON 仅保存轻量本地路径 previewImagePath，
///   彻底避免单条消息膨胀到数 MB Base64 拖慢加载、反序列化与内存占用；
/// 2. 大图 Base64 编解码走常驻后台 [BackgroundComputeWorker]，不阻塞 UI 线程；
/// 3. 跨设备归档/手机连接导出时自动回填内联 previewImageBase64 并剥离宿主本地路径，
///   对端导入时再自动落盘到对端本地目录。
class ComputerUsePreviewStore {
  ComputerUsePreviewStore._();

  static const int _backgroundThresholdBytes = 4096;
  static const int _maxPreviewFileBytes = 25 * 1024 * 1024;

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

  /// 剥离外部导入/同步会话中不可信的本机 previewImagePath（含 variants 内的工具调用），
  /// 防止后续导出或跨设备同步时读取并外泄任意本地文件。
  static Conversation stripUntrustedPreviewPaths(Conversation conversation) {
    if (conversation.messages.isEmpty) return conversation;
    var changed = false;
    final sanitizedMessages = <Message>[];

    for (final message in conversation.messages) {
      var msgChanged = false;
      var updatedCalls = message.toolCalls;
      if (updatedCalls.any(
        (c) => c.previewImagePath != null && c.previewImagePath!.isNotEmpty,
      )) {
        updatedCalls = updatedCalls
            .map(
              (c) => c.previewImagePath != null && c.previewImagePath!.isNotEmpty
                  ? c.copyWith(clearPreviewPath: true)
                  : c,
            )
            .toList(growable: false);
        msgChanged = true;
      }

      var updatedVariants = message.variants;
      if (updatedVariants.any(
        (v) => v.toolCalls.any(
          (c) => c.previewImagePath != null && c.previewImagePath!.isNotEmpty,
        ),
      )) {
        updatedVariants = updatedVariants
            .map((v) {
              if (!v.toolCalls.any(
                (c) =>
                    c.previewImagePath != null &&
                    c.previewImagePath!.isNotEmpty,
              )) {
                return v;
              }
              return v.copyWith(
                toolCalls: v.toolCalls
                    .map(
                      (c) =>
                          c.previewImagePath != null &&
                              c.previewImagePath!.isNotEmpty
                          ? c.copyWith(clearPreviewPath: true)
                          : c,
                    )
                    .toList(growable: false),
              );
            })
            .toList(growable: false);
        msgChanged = true;
      }

      if (msgChanged) {
        changed = true;
        sanitizedMessages.add(
          message.copyWith(
            toolCalls: updatedCalls,
            variants: updatedVariants,
          ),
        );
      } else {
        sanitizedMessages.add(message);
      }
    }

    return changed
        ? conversation.copyWith(messages: sanitizedMessages)
        : conversation;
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
      if (bytes.isEmpty || bytes.length > _maxPreviewFileBytes) return null;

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

  static Future<({List<MessageToolCall> calls, bool changed})>
  _externalizeToolCalls(
    List<MessageToolCall> toolCalls,
    String previewsDir,
  ) async {
    if (toolCalls.isEmpty) return (calls: toolCalls, changed: false);
    final needsWork = toolCalls.any(
      (call) =>
          (call.previewImageBase64 != null &&
              call.previewImageBase64!.isNotEmpty) ||
          (call.previewImagePath != null && call.previewImagePath!.isNotEmpty),
    );
    if (!needsWork) return (calls: toolCalls, changed: false);

    var changed = false;
    final updatedCalls = <MessageToolCall>[];
    for (final call in toolCalls) {
      final existingPath = call.previewImagePath;
      final hasSafeExistingPath =
          existingPath != null &&
          existingPath.isNotEmpty &&
          await PathUtils.isPathWithinDirectory(existingPath, previewsDir) &&
          await File(existingPath).exists();

      final b64 = call.previewImageBase64;
      if (b64 == null || b64.isEmpty) {
        if (existingPath != null &&
            existingPath.isNotEmpty &&
            !hasSafeExistingPath) {
          // 剥离越界或已失效的非法预览路径。
          updatedCalls.add(call.copyWith(clearPreviewPath: true));
          changed = true;
        } else {
          updatedCalls.add(call);
        }
        continue;
      }

      if (hasSafeExistingPath) {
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
      } else if (existingPath != null && existingPath.isNotEmpty) {
        updatedCalls.add(call.copyWith(clearPreviewPath: true));
        changed = true;
      } else {
        updatedCalls.add(call);
      }
    }
    return (calls: updatedCalls, changed: changed);
  }

  /// 将单条消息（含变体）中仍内联 previewImageBase64 的工具调用外置到磁盘，并清空内联 Base64。
  static Future<Message> externalizeMessage(Message message) async {
    final hasAnyCalls =
        message.toolCalls.isNotEmpty ||
        message.variants.any((v) => v.toolCalls.isNotEmpty);
    if (!hasAnyCalls) return message;

    final previewsDir = await PathUtils.getComputerUsePreviewsDirPath();
    final top = await _externalizeToolCalls(message.toolCalls, previewsDir);
    var changed = top.changed;

    List<MessageVariant>? updatedVariants;
    if (message.variants.any((v) => v.toolCalls.isNotEmpty)) {
      var variantsChanged = false;
      final list = <MessageVariant>[];
      for (final variant in message.variants) {
        final vRes = await _externalizeToolCalls(
          variant.toolCalls,
          previewsDir,
        );
        if (vRes.changed) {
          variantsChanged = true;
          list.add(variant.copyWith(toolCalls: vRes.calls));
        } else {
          list.add(variant);
        }
      }
      if (variantsChanged) {
        changed = true;
        updatedVariants = list;
      }
    }

    return changed
        ? message.copyWith(
            toolCalls: top.calls,
            variants: updatedVariants ?? message.variants,
          )
        : message;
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

  static Future<({List<MessageToolCall> calls, bool changed})>
  _inlineToolCallsForExport(
    List<MessageToolCall> toolCalls,
    String previewsDir,
  ) async {
    if (toolCalls.isEmpty) return (calls: toolCalls, changed: false);
    final hasDiskPreview = toolCalls.any(
      (call) =>
          call.previewImagePath != null && call.previewImagePath!.isNotEmpty,
    );
    if (!hasDiskPreview) return (calls: toolCalls, changed: false);

    var changed = false;
    final updatedCalls = <MessageToolCall>[];
    for (final call in toolCalls) {
      final previewPath = call.previewImagePath;
      if (previewPath == null || previewPath.isEmpty) {
        updatedCalls.add(call);
        continue;
      }
      String? b64 = call.previewImageBase64;
      if (b64 == null || b64.isEmpty) {
        try {
          if (await PathUtils.isPathWithinDirectory(previewPath, previewsDir)) {
            final file = File(previewPath);
            if (await file.exists()) {
              final length = await file.length();
              if (length > 0 && length <= _maxPreviewFileBytes) {
                final bytes = await file.readAsBytes();
                if (bytes.isNotEmpty) {
                  b64 = bytes.length > _backgroundThresholdBytes
                      ? await BackgroundComputeWorker.instance.encodeBase64(
                          bytes,
                        )
                      : base64Encode(bytes);
                }
              }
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
      changed = true;
    }
    return (calls: updatedCalls, changed: changed);
  }

  /// 为跨设备同步/归档导出准备会话：将受管目录内的 previewImagePath 转为内联 Base64 并剥离本机路径。
  static Future<Conversation> inlineConversationForExport(
    Conversation conversation,
  ) async {
    if (conversation.messages.isEmpty) return conversation;
    final previewsDir = await PathUtils.getComputerUsePreviewsDirPath();
    var changed = false;
    final updatedMessages = <Message>[];

    for (final message in conversation.messages) {
      final top = await _inlineToolCallsForExport(
        message.toolCalls,
        previewsDir,
      );
      var msgChanged = top.changed;

      List<MessageVariant>? updatedVariants;
      if (message.variants.any((v) => v.toolCalls.isNotEmpty)) {
        var variantsChanged = false;
        final list = <MessageVariant>[];
        for (final variant in message.variants) {
          final vRes = await _inlineToolCallsForExport(
            variant.toolCalls,
            previewsDir,
          );
          if (vRes.changed) {
            variantsChanged = true;
            list.add(variant.copyWith(toolCalls: vRes.calls));
          } else {
            list.add(variant);
          }
        }
        if (variantsChanged) {
          msgChanged = true;
          updatedVariants = list;
        }
      }

      if (msgChanged) {
        changed = true;
        updatedMessages.add(
          message.copyWith(
            toolCalls: top.calls,
            variants: updatedVariants ?? message.variants,
          ),
        );
      } else {
        updatedMessages.add(message);
      }
    }
    return changed
        ? conversation.copyWith(messages: updatedMessages)
        : conversation;
  }

  /// 提取一个会话内全部引用的本地预览文件路径（含历史变体）。
  static Set<String> collectPreviewPaths(Conversation conversation) {
    final paths = <String>{};
    for (final message in conversation.messages) {
      for (final call in message.toolCalls) {
        final previewPath = call.previewImagePath;
        if (previewPath != null && previewPath.isNotEmpty) {
          paths.add(previewPath);
        }
      }
      for (final variant in message.variants) {
        for (final call in variant.toolCalls) {
          final previewPath = call.previewImagePath;
          if (previewPath != null && previewPath.isNotEmpty) {
            paths.add(previewPath);
          }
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

    final previewsDir = await PathUtils.getComputerUsePreviewsDirPath();
    for (final rawPath in paths) {
      try {
        if (!await PathUtils.isPathWithinDirectory(rawPath, previewsDir)) {
          continue;
        }
        if (await isReferenced(rawPath)) continue;
        final file = File(p.normalize(rawPath));
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {
        // 清理失败不影响主流程。
      }
    }
  }
}
