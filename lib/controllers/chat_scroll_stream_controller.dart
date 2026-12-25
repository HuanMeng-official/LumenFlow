import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../models/message.dart';

/// 管理聊天页的滚动监听、贴底跟随、消息搜索跳转定位与流式单气泡节流刷新。
class ChatScrollStreamController {
  final ScrollController scrollController = ScrollController();
  final Map<String, GlobalKey> messageKeys = {};
  final ValueNotifier<Message?> streamingMessageNotifier =
      ValueNotifier<Message?>(null);
  final ValueNotifier<bool> showScrollToBottomNotifier = ValueNotifier<bool>(
    false,
  );

  String? streamingMessageId;
  bool autoScrollToBottom = true;
  bool isProgrammaticScroll = false;

  int _scrollGeneration = 0;
  VoidCallback? _scrollListener;
  Timer? _streamingNotifyTimer;
  Message? _pendingStreamingMessage;
  Timer? _setStateTimer;
  bool _pendingStateUpdate = false;

  void attachScrollListener({
    required bool Function() hasMessages,
    required bool Function() hasMoreOlderMessages,
    required bool Function() isLoadingOlderMessages,
    required VoidCallback onLoadOlderMessages,
  }) {
    if (_scrollListener != null) {
      scrollController.removeListener(_scrollListener!);
    }
    /*
     * 根据用户距底部的实际距离维护贴底状态，避免鼠标滚轮瞬间结束
     * isScrollingNotifier 后仍被自动滚底强行拉回底部。
     */
    _scrollListener = () {
      if (!scrollController.hasClients) return;
      final position = scrollController.position;
      final distanceFromBottom = position.maxScrollExtent - position.pixels;
      if (!isProgrammaticScroll) {
        if (distanceFromBottom > 48.0) {
          autoScrollToBottom = false;
        } else if (distanceFromBottom <= 24.0) {
          autoScrollToBottom = true;
        }
      }
      final shouldShow =
          hasMessages() &&
          position.maxScrollExtent > 120.0 &&
          (showScrollToBottomNotifier.value
              ? distanceFromBottom > 48.0
              : distanceFromBottom > 120.0);
      if (showScrollToBottomNotifier.value != shouldShow) {
        showScrollToBottomNotifier.value = shouldShow;
      }
      if (hasMoreOlderMessages() &&
          !isLoadingOlderMessages() &&
          !isProgrammaticScroll &&
          position.pixels <= 160.0) {
        onLoadOlderMessages();
      }
    };
    scrollController.addListener(_scrollListener!);
  }

  GlobalKey keyForMessage(String messageId) {
    return messageKeys.putIfAbsent(messageId, () => GlobalKey());
  }

  void clearMessageKeys() {
    messageKeys.clear();
  }

  void removeMessageKeys(Iterable<String> messageIds) {
    for (final id in messageIds) {
      messageKeys.remove(id);
    }
  }

  void beginStreaming(Message message) {
    streamingMessageId = message.id;
    streamingMessageNotifier.value = message;
  }

  void cancelStreaming({required bool isMounted}) {
    _streamingNotifyTimer?.cancel();
    _streamingNotifyTimer = null;
    _pendingStreamingMessage = null;
    streamingMessageId = null;
    if (isMounted) {
      streamingMessageNotifier.value = null;
    }
  }

  /// 流式输出期间的局部气泡刷新（不触发整页 setState，避免高频重建顶栏/底栏液态玻璃）。
  void scheduleStreamingBubbleUpdate({
    required Message message,
    required void Function(Message message) onUpdateMessageInList,
    required bool Function() isMounted,
    required VoidCallback onFallbackSetState,
    required bool Function() isGenerating,
    required bool Function() isReducedMotion,
  }) {
    onUpdateMessageInList(message);
    if (streamingMessageId != message.id) {
      batchedSetState(
        isMounted: isMounted,
        fn: () {},
        triggerSetState: onFallbackSetState,
      );
      return;
    }
    _pendingStreamingMessage = message;
    if (_streamingNotifyTimer == null || !_streamingNotifyTimer!.isActive) {
      // 长回复流式期间自适应拉大单气泡刷新间隔，避免超长 Markdown 反复全量解析占满 UI 帧预算。
      final contentLen =
          message.content.length + (message.reasoningContent?.length ?? 0);
      final throttleMs = contentLen > 6000
          ? 125
          : contentLen > 2000
          ? 85
          : 50;
      _streamingNotifyTimer = Timer(Duration(milliseconds: throttleMs), () {
        _streamingNotifyTimer = null;
        final pending = _pendingStreamingMessage;
        _pendingStreamingMessage = null;
        if (!isMounted() || pending == null) return;
        if (streamingMessageId == pending.id) {
          streamingMessageNotifier.value = pending;
          if (autoScrollToBottom) {
            scrollToBottom(
              force: false,
              isMounted: isMounted,
              isGenerating: isGenerating,
              isReducedMotion: isReducedMotion,
            );
          }
        }
      });
    }
  }

  /// 结束流式输出并清理局部通知器；由调用方决定后续 setState。
  void finishStreamingUpdate(String messageId, {required bool isMounted}) {
    _streamingNotifyTimer?.cancel();
    _streamingNotifyTimer = null;
    _pendingStreamingMessage = null;
    if (!isMounted) {
      streamingMessageId = null;
      return;
    }
    if (streamingMessageId == messageId) {
      streamingMessageId = null;
      streamingMessageNotifier.value = null;
    }
  }

  /// 批量 setState，每 100ms 最多触发一次界面重建。
  void batchedSetState({
    required bool Function() isMounted,
    required VoidCallback fn,
    required VoidCallback triggerSetState,
  }) {
    fn();
    if (!_pendingStateUpdate) {
      _pendingStateUpdate = true;
      _setStateTimer = Timer(const Duration(milliseconds: 100), () {
        if (isMounted()) {
          triggerSetState();
        }
        _pendingStateUpdate = false;
      });
    }
  }

  /// 仅当当前处于贴底跟随状态或显式 [force] 时滚动到底部。
  void scrollToBottom({
    bool force = false,
    required bool Function() isMounted,
    required bool Function() isGenerating,
    required bool Function() isReducedMotion,
  }) {
    if (force) {
      autoScrollToBottom = true;
      if (showScrollToBottomNotifier.value) {
        showScrollToBottomNotifier.value = false;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isMounted() || !scrollController.hasClients) return;
      if (!force && !autoScrollToBottom) return;
      final target = scrollController.position.maxScrollExtent;
      if ((target - scrollController.position.pixels).abs() < 1.0) return;

      /*
       * 流式输出自动贴底改用单帧轻量 jumpTo，避免每 50~125ms 反复起停 260ms 动画 Ticker 引起抖动；
       * 用户主动点击回底、发送消息或切换会话（force: true）仍保留平滑过渡动画。
       */
      if ((!force && isGenerating()) || isReducedMotion()) {
        _scrollGeneration++;
        isProgrammaticScroll = true;
        try {
          scrollController.jumpTo(target);
        } finally {
          isProgrammaticScroll = false;
        }
        return;
      }

      final generation = ++_scrollGeneration;
      isProgrammaticScroll = true;
      scrollController
          .animateTo(
            target,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
          )
          .whenComplete(() {
            if (_scrollGeneration == generation) {
              isProgrammaticScroll = false;
            }
          });
    });
  }

  /// 向前插入历史分页消息后，保持当前可视锚点不跳动。
  void preserveAnchorAfterPrepend({
    required double previousMaxExtent,
    required double previousPixels,
    required bool Function() isMounted,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isMounted() || !scrollController.hasClients) return;
      final delta = scrollController.position.maxScrollExtent - previousMaxExtent;
      if (delta > 0) {
        isProgrammaticScroll = true;
        try {
          scrollController.jumpTo(
            (previousPixels + delta).clamp(
              0.0,
              scrollController.position.maxScrollExtent,
            ),
          );
        } finally {
          isProgrammaticScroll = false;
        }
      }
    });
  }

  /// 搜索页返回后定位到目标消息。ListView 为懒构建，先按索引估算滚动，
  /// 等目标气泡进入构建范围后再用 ensureVisible 精确对齐。
  Future<void> scrollToMessage(
    String messageId,
    List<Message> messages, {
    required bool Function() isMounted,
  }) async {
    final index = messages.indexWhere((message) => message.id == messageId);
    if (index == -1) return;

    final key = keyForMessage(messageId);
    for (var attempt = 0; attempt < 12; attempt++) {
      if (!isMounted()) return;

      final targetContext = key.currentContext;
      if (targetContext != null && targetContext.mounted) {
        await Scrollable.ensureVisible(
          targetContext,
          alignment: 0.3,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
        return;
      }

      if (!scrollController.hasClients) {
        await Future<void>.delayed(const Duration(milliseconds: 80));
        continue;
      }

      final position = scrollController.position;
      if (position.maxScrollExtent <= 0) {
        await Future<void>.delayed(const Duration(milliseconds: 80));
        continue;
      }

      var firstBuilt = -1;
      var lastBuilt = -1;
      for (var i = 0; i < messages.length; i++) {
        if (messageKeys[messages[i].id]?.currentContext != null) {
          if (firstBuilt == -1) firstBuilt = i;
          lastBuilt = i;
        }
      }

      double target;
      if (firstBuilt != -1 && index > lastBuilt) {
        target = position.pixels + position.viewportDimension * 0.8;
      } else if (firstBuilt != -1 && index < firstBuilt) {
        target = position.pixels - position.viewportDimension * 0.8;
      } else {
        final fraction = messages.length <= 1
            ? 0.0
            : index / (messages.length - 1);
        target = position.maxScrollExtent * fraction;
      }

      await scrollController.animateTo(
        target.clamp(0.0, position.maxScrollExtent),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
  }

  void dispose() {
    _setStateTimer?.cancel();
    _streamingNotifyTimer?.cancel();
    streamingMessageNotifier.dispose();
    if (_scrollListener != null) {
      scrollController.removeListener(_scrollListener!);
      _scrollListener = null;
    }
    showScrollToBottomNotifier.dispose();
    scrollController.dispose();
  }
}
