import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/message.dart';
import '../services/conversation_service.dart';

/// 加载会话时清理残余 `sending` 消息的结果。
class InterruptedMessagesCleanupResult {
  const InterruptedMessagesCleanupResult({
    required this.processedMessages,
    required this.interruptedUpdates,
    required this.removedEmptySending,
  });

  final List<Message> processedMessages;
  final List<Message> interruptedUpdates;
  final bool removedEmptySending;
}

/// 聊天消息操作的纯数据变换与通用弹窗辅助集合。
class ChatMessageActionHelper {
  const ChatMessageActionHelper._();

  /// 将异常中断遗留的 `MessageStatus.sending` AI 消息清理为错误态或剔除空白占位。
  static InterruptedMessagesCleanupResult cleanInterruptedMessages(
    List<Message> messages, {
    required String interruptedLabel,
  }) {
    final processedMessages = <Message>[];
    final interruptedUpdates = <Message>[];
    var removedEmptySending = false;
    for (final message in messages) {
      if (!message.isUser && message.status == MessageStatus.sending) {
        if (message.content.isEmpty && message.attachments.isEmpty) {
          // 若是「重新生成」中断且仍有其他历史变体，仅移除空变体并回退到上一个已完成变体，
          // 绝不把整条 AI 消息与全部历史变体一起删掉。
          if (message.variants.length > 1) {
            final remaining = message.variants
                .where(
                  (v) =>
                      !(v.status == MessageStatus.sending &&
                          v.content.isEmpty &&
                          v.attachments.isEmpty),
                )
                .toList(growable: false);
            if (remaining.isNotEmpty) {
              final restored = applyVariantSelection(
                message.copyWith(variants: remaining),
                remaining.length - 1,
              );
              if (restored != null) {
                processedMessages.add(restored);
                interruptedUpdates.add(restored);
                continue;
              }
            }
          }
          removedEmptySending = true;
          continue;
        }
        final fixedContent = '${message.content}\n\n[$interruptedLabel]';
        var fixedVariants = message.variants;
        if (fixedVariants.isNotEmpty) {
          final updatedVariants = List<MessageVariant>.from(fixedVariants);
          final idx = message.activeVariantIndex.clamp(
            0,
            updatedVariants.length - 1,
          );
          updatedVariants[idx] = updatedVariants[idx].copyWith(
            content: fixedContent,
            status: MessageStatus.error,
          );
          fixedVariants = updatedVariants;
        }
        final fixed = message.copyWith(
          status: MessageStatus.error,
          content: fixedContent,
          variants: fixedVariants,
        );
        processedMessages.add(fixed);
        interruptedUpdates.add(fixed);
      } else {
        processedMessages.add(message);
      }
    }
    return InterruptedMessagesCleanupResult(
      processedMessages: processedMessages,
      interruptedUpdates: interruptedUpdates,
      removedEmptySending: removedEmptySending,
    );
  }

  /// 为「重新生成」准备追加新变体后的目标 AI 消息。
  static Message prepareRegenerateTarget(Message target) {
    final variants = target.variants.isNotEmpty
        ? List<MessageVariant>.from(target.variants)
        : [
            MessageVariant(
              content: target.content,
              reasoningContent: target.reasoningContent,
              reasoningDurationMs: target.reasoningDurationMs,
              tokenUsage: target.tokenUsage,
              timestamp: target.timestamp,
              status: target.status,
              attachments: target.attachments,
              toolCalls: target.toolCalls,
            ),
          ];
    final newVariant = MessageVariant(
      content: '',
      reasoningContent: null,
      reasoningDurationMs: null,
      tokenUsage: null,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
      attachments: const [],
    );
    return target.copyWith(
      content: '',
      reasoningContent: '',
      reasoningDurationMs: null,
      tokenUsage: null,
      timestamp: newVariant.timestamp,
      status: MessageStatus.sending,
      attachments: const [],
      variants: [...variants, newVariant],
      activeVariantIndex: variants.length,
      toolCalls: const [],
    );
  }

  /// 为「继续生成」确保目标消息具备规范化的变体列表。
  static Message prepareContinueTarget(Message message) {
    final variants = message.variants.isNotEmpty
        ? List<MessageVariant>.from(message.variants)
        : [
            MessageVariant(
              content: message.content,
              reasoningContent: message.reasoningContent,
              reasoningDurationMs: message.reasoningDurationMs,
              tokenUsage: message.tokenUsage,
              timestamp: message.timestamp,
              status: message.status,
              attachments: message.attachments,
              toolCalls: message.toolCalls,
            ),
          ];
    final activeIndex = message.variants.isEmpty
        ? 0
        : message.activeVariantIndex.clamp(0, variants.length - 1);
    return message.copyWith(
      variants: variants,
      activeVariantIndex: activeIndex,
    );
  }

  /// 将指定索引的变体内容应用到消息对象上。
  static Message? applyVariantSelection(Message message, int index) {
    if (index < 0 || index >= message.variants.length) return null;
    final variant = message.variants[index];
    final hasPerVariantAttachments = message.variants.any(
      (v) => v.attachments.isNotEmpty,
    );
    return message.copyWith(
      content: variant.content,
      reasoningContent: variant.reasoningContent ?? '',
      reasoningDurationMs: variant.reasoningDurationMs,
      tokenUsage: variant.tokenUsage,
      timestamp: variant.timestamp,
      status: variant.status,
      attachments: hasPerVariantAttachments || message.attachments.isEmpty
          ? variant.attachments
          : message.attachments,
      activeVariantIndex: index,
      toolCalls: variant.toolCalls,
    );
  }

  /// 在可能存在未加载旧分页消息的场景下，解析指定用户消息之前的完整历史。
  static Future<List<Message>> resolveHistoryBeforeMessage({
    required ConversationService conversationService,
    required String? conversationId,
    required bool hasMoreOlderMessages,
    required List<Message> localMessages,
    required int localBoundaryIndex,
    required String boundaryMessageId,
  }) async {
    var history = localBoundaryIndex <= 0
        ? <Message>[]
        : List<Message>.from(localMessages.sublist(0, localBoundaryIndex));
    if (hasMoreOlderMessages && conversationId != null) {
      final full = await conversationService.getConversationById(
        conversationId,
      );
      if (full != null) {
        final fullIdx = full.messages.indexWhere(
          (m) => m.id == boundaryMessageId,
        );
        if (fullIdx > 0) {
          history = List<Message>.from(full.messages.sublist(0, fullIdx));
        }
      }
    }
    return history;
  }

  /// 在可能存在未加载旧分页消息的场景下，解析包含目标消息在内的完整历史。
  static Future<List<Message>> resolveHistoryThroughMessage({
    required ConversationService conversationService,
    required String? conversationId,
    required bool hasMoreOlderMessages,
    required List<Message> localMessages,
    required int localTargetIndex,
    required String targetMessageId,
  }) async {
    var history = List<Message>.from(
      localMessages.sublist(0, localTargetIndex + 1),
    );
    if (hasMoreOlderMessages && conversationId != null) {
      final full = await conversationService.getConversationById(
        conversationId,
      );
      if (full != null && full.messages.isNotEmpty) {
        final fullIdx = full.messages.indexWhere(
          (m) => m.id == targetMessageId,
        );
        if (fullIdx >= 0) {
          history = List<Message>.from(full.messages.sublist(0, fullIdx + 1));
        }
      }
    }
    return history;
  }

  /// 弹出用户消息编辑弹窗并安全延迟释放 [TextEditingController]。
  static Future<String?> showEditMessageDialog(
    BuildContext context,
    Message message,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final textController = TextEditingController(text: message.content);
    try {
      return await showSwiftAlertDialog<String>(
        context: context,
        title: l10n.editMessageDialogTitle,
        content: SwiftDialogTextField(
          controller: textController,
          placeholder: l10n.editMessageHint,
          maxLines: 5,
          minLines: 1,
          autofocus: true,
        ),
        actions: [
          SwiftDialogAction(
            label: l10n.cancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
          SwiftDialogAction(
            label: l10n.confirmEdit,
            isDefault: true,
            onPressed: () {
              Navigator.of(context).pop(textController.text.trim());
            },
          ),
        ],
      );
    } finally {
      // 等待弹窗退场淡出动画结束后再释放控制器，避免退场帧读取已释放的 controller
      Future<void>.delayed(
        const Duration(milliseconds: 300),
        textController.dispose,
      );
    }
  }

  /// 弹出统一风格的确认弹窗。
  static Future<bool> showConfirmDialog({
    required BuildContext context,
    required String title,
    required String message,
    required String cancelLabel,
    required String confirmLabel,
    bool isDestructive = false,
  }) async {
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: title,
      message: message,
      actions: [
        SwiftDialogAction(
          label: cancelLabel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        SwiftDialogAction(
          label: confirmLabel,
          isDefault: !isDestructive,
          isDestructive: isDestructive,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    return confirmed == true;
  }
}
