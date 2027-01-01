import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show ValueListenable;

import '../../design_system/design_system.dart';
import '../../models/message.dart';
import '../../models/prompt_preset.dart';
import '../../models/user_profile.dart';
import '../message_bubble.dart';
import 'chat_empty_state.dart';

/// 聊天背景层：移动端默认呼吸冷色渐变，或用户自定义壁纸。
class ChatBackgroundLayer extends StatelessWidget {
  const ChatBackgroundLayer({
    super.key,
    required this.embedded,
    required this.backgroundImagePath,
    required this.backgroundImageOpacity,
  });

  final bool embedded;
  final String backgroundImagePath;
  final double backgroundImageOpacity;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    if (backgroundImagePath.isNotEmpty) {
      return RepaintBoundary(
        child: Image.file(
          File(backgroundImagePath),
          fit: BoxFit.cover,
          cacheWidth:
              (MediaQuery.sizeOf(context).width *
                      MediaQuery.devicePixelRatioOf(context))
                  .round()
                  .clamp(640, 2560),
          gaplessPlayback: true,
          opacity: AlwaysStoppedAnimation<double>(backgroundImageOpacity),
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      );
    }

    if (!embedded) {
      return RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF0A0B10),
                      Color(0xFF0E1017),
                      Color(0xFF08090D),
                    ]
                  : const [
                      Color(0xFFEEF1F8),
                      Color(0xFFF6F7FB),
                      Color(0xFFEBEFF7),
                    ],
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

/// 顶部极薄渐隐遮罩（仅在无自定义壁纸时渲染，避免文字在顶边硬切）。
class ChatTopFadeMask extends StatelessWidget {
  const ChatTopFadeMask({
    super.key,
    required this.embedded,
  });

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final mediaPadding = MediaQuery.paddingOf(context);

    return SizedBox(
      height: embedded ? 22.0 : mediaPadding.top + 18.0,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [
                      const Color(0xFF0C0E14).withValues(alpha: 0.82),
                      const Color(0xFF0C0E14).withValues(alpha: 0.0),
                    ]
                  : [
                      const Color(0xFFF2F4FA).withValues(alpha: 0.82),
                      const Color(0xFFF2F4FA).withValues(alpha: 0.0),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 聊天消息列表视图（支持分页加载指示器、空状态、打字指示器与流式单气泡局部监听）。
class ChatMessageListView extends StatelessWidget {
  const ChatMessageListView({
    super.key,
    required this.messages,
    required this.scrollController,
    required this.keyForMessage,
    required this.streamingMessageId,
    required this.streamingMessageNotifier,
    required this.hasMoreOlderMessages,
    required this.isLoadingOlderMessages,
    required this.isLoading,
    required this.isGenerating,
    required this.isConfigured,
    required this.isWide,
    required this.topInset,
    required this.bottomReserve,
    required this.userProfile,
    required this.activePreset,
    required this.activeStageId,
    required this.assistantName,
    required this.autoExpandThinking,
    required this.onEdit,
    required this.onRegenerate,
    required this.onResubmit,
    required this.onVariantChanged,
    required this.onDelete,
    required this.onContinue,
    required this.onFork,
    required this.onTakeControl,
    this.isSelectionMode = false,
    this.selectedMessageIds = const <String>{},
    this.onEnterSelectionMode,
    this.onToggleSelection,
  });

  final List<Message> messages;
  final ScrollController scrollController;
  final GlobalKey Function(String messageId) keyForMessage;
  final String? streamingMessageId;
  final ValueListenable<Message?> streamingMessageNotifier;
  final bool hasMoreOlderMessages;
  final bool isLoadingOlderMessages;
  final bool isLoading;
  final bool isGenerating;
  final bool isConfigured;
  final bool isWide;
  final double topInset;
  final double bottomReserve;
  final UserProfile? userProfile;
  final PromptPreset? activePreset;
  final String? activeStageId;
  final String assistantName;
  final bool autoExpandThinking;
  final void Function(Message) onEdit;
  final void Function(Message) onRegenerate;
  final void Function(Message) onResubmit;
  final void Function(Message, int) onVariantChanged;
  final void Function(Message) onDelete;
  final void Function(Message) onContinue;
  final void Function(Message) onFork;
  final VoidCallback onTakeControl;
  final bool isSelectionMode;
  final Set<String> selectedMessageIds;
  final void Function(Message)? onEnterSelectionMode;
  final void Function(Message)? onToggleSelection;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: messages.isEmpty
          ? Padding(
              padding: EdgeInsets.only(top: topInset, bottom: bottomReserve),
              child: ChatEmptyState(activePreset: activePreset),
            )
          : ListView.builder(
              controller: scrollController,
              padding: EdgeInsets.fromLTRB(
                isWide ? 24 : 16,
                topInset + 14 + (!isConfigured ? 44 : 0),
                isWide ? 24 : 16,
                bottomReserve,
              ),
              itemCount:
                  (hasMoreOlderMessages ? 1 : 0) +
                  messages.length +
                  (isLoading ? 1 : 0),
              physics: const AlwaysScrollableScrollPhysics(),
              addAutomaticKeepAlives: true,
              addRepaintBoundaries: true,
              scrollCacheExtent: ScrollCacheExtent.pixels(500),
              itemBuilder: (context, index) {
                final leadingOffset = hasMoreOlderMessages ? 1 : 0;
                if (hasMoreOlderMessages && index == 0) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: isLoadingOlderMessages
                          ? const AppLoadingIndicator(size: 16)
                          : const SizedBox(height: 16),
                    ),
                  );
                }
                final messageIndex = index - leadingOffset;
                if (messageIndex == messages.length && isLoading) {
                  return const TypingIndicator();
                }
                final message = messages[messageIndex];
                final bubbleKey = keyForMessage(message.id);
                final continueCallback =
                    messageIndex == messages.length - 1 &&
                            !message.isUser &&
                            !isGenerating
                        ? onContinue
                        : null;

                Widget buildBubble(Message currentMessage) => MessageBubble(
                  key: bubbleKey,
                  message: currentMessage,
                  userProfile: userProfile,
                  activePreset: activePreset,
                  activeStageId: activeStageId,
                  assistantName: assistantName,
                  autoExpandThinking: autoExpandThinking,
                  onEdit: onEdit,
                  onRegenerate: onRegenerate,
                  onResubmit: onResubmit,
                  onVariantChanged: onVariantChanged,
                  onDelete: onDelete,
                  onContinue: continueCallback,
                  onFork: onFork,
                  onTakeControl:
                      (currentMessage.id == streamingMessageId && isGenerating)
                      ? onTakeControl
                      : null,
                  isSelectionMode: isSelectionMode,
                  isSelected: selectedMessageIds.contains(currentMessage.id),
                  onEnterSelectionMode: onEnterSelectionMode,
                  onToggleSelection: onToggleSelection,
                );

                if (message.id == streamingMessageId) {
                  return ValueListenableBuilder<Message?>(
                    valueListenable: streamingMessageNotifier,
                    builder: (context, streamingMessage, _) {
                      final resolved =
                          streamingMessage != null &&
                                  streamingMessage.id == message.id
                              ? streamingMessage
                              : message;
                      return buildBubble(resolved);
                    },
                  );
                }
                return buildBubble(message);
              },
            ),
    );
  }
}
