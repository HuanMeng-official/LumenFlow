import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show VoidCallback, debugPrint;

import '../ai/contracts/cancellation_token.dart';
import '../ai/contracts/tool_approval.dart';
import '../ai/mcp/guarded_mcp_tool_executor.dart';
import '../ai/tools/builtin_computer_use_tool.dart';
import '../ai/tools/builtin_cross_chat_recall_tool.dart';
import '../ai/tools/builtin_global_memory_tool.dart';
import '../ai/tools/builtin_memory_recall_tool.dart';
import '../ai/tools/builtin_shell_tool.dart';
import '../l10n/app_localizations.dart';
import '../models/attachment.dart';
import '../models/character_growth.dart';
import '../models/conversation.dart';
import '../models/conversation_memory.dart';
import '../models/global_memory.dart';
import '../models/message.dart';
import '../models/token_usage.dart';
import '../services/ai_service.dart';
import '../services/background_execution_service.dart';
import '../services/character_growth_engine.dart';
import '../services/chat_roleplay_memory_coordinator.dart';
import '../services/conversation_service.dart';
import '../services/cross_chat_recall_service.dart';
import '../services/global_memory_service.dart';
import '../services/live_update_service.dart';
import '../services/memory_recall.dart';
import '../services/notification_service.dart';
import '../services/phone_link/phone_link_manager.dart';
import '../services/settings_service.dart';
import '../services/world_info_service.dart';
import 'chat_send_controller.dart';
import 'chat_session_controller.dart';

/// 一次消息发送的参数快照。
class ChatSendRequest {
  const ChatSendRequest({
    required this.content,
    this.attachments = const [],
    this.skipUserMessage = false,
    this.targetAiMessage,
    this.historyOverride,
    this.initialAnswer = '',
    this.initialReasoning = '',
    this.initialReasoningDurationMs,
    this.initialTokenUsage,
  });

  final String content;
  final List<Attachment> attachments;
  final bool skipUserMessage;
  final Message? targetAiMessage;
  final List<Message>? historyOverride;
  final String initialAnswer;
  final String initialReasoning;
  final int? initialReasoningDurationMs;
  final TokenUsage? initialTokenUsage;
}

/// 聊天界面提供给 [ChatSendPipeline] 的最小 UI 交互委托。
class ChatSendUiDelegate {
  const ChatSendUiDelegate({
    required this.isMounted,
    required this.onShowConfigurationDialog,
    required this.onConfirmDisableUnavailablePreset,
    required this.onScrollToBottom,
    required this.onBeginStreamingUi,
    required this.onScheduleStreamingUpdate,
    required this.onFinishStreamingUi,
    required this.onRequestShellApproval,
    required this.onRequestMcpApproval,
    required this.onRequestComputerUseApproval,
  });

  final bool Function() isMounted;
  final VoidCallback onShowConfigurationDialog;
  final Future<bool> Function() onConfirmDisableUnavailablePreset;
  final void Function({bool force}) onScrollToBottom;
  final void Function(Message aiMessage) onBeginStreamingUi;
  final void Function(Message message) onScheduleStreamingUpdate;
  final void Function(Message message, {required bool isCurrent})
  onFinishStreamingUi;
  final Future<ToolApprovalDecision> Function(
    ShellCommandRequest request,
    CancellationToken cancellationToken,
  )
  onRequestShellApproval;
  final Future<ToolApprovalDecision> Function(
    McpToolApprovalRequest request,
    CancellationToken cancellationToken,
  )
  onRequestMcpApproval;
  final Future<ToolApprovalDecision> Function(
    ComputerUseApprovalRequest request,
    CancellationToken cancellationToken,
  )
  onRequestComputerUseApproval;
}

/// 编排一次完整的聊天发送管道：前置校验、后台保活/Live Update、记忆与世界书构建、
/// 本地/远程流式调度、收尾通知与后台全局/滚动记忆整理。
class ChatSendPipeline {
  ChatSendPipeline({
    required this.conversationService,
    required this.settingsService,
    required this.aiService,
    required this.notificationService,
    required this.liveUpdateService,
    required this.backgroundExecutionService,
    required this.globalMemoryService,
    required this.crossChatRecallService,
    required this.toolApprovalMemory,
    required this.roleplayMemoryCoordinator,
  });

  final ConversationService conversationService;
  final SettingsService settingsService;
  final AIService aiService;
  final NotificationService notificationService;
  final LiveUpdateService liveUpdateService;
  final BackgroundExecutionService backgroundExecutionService;
  final GlobalMemoryService globalMemoryService;
  final CrossChatRecallService crossChatRecallService;
  final ConversationToolApprovalMemory toolApprovalMemory;
  final ChatRoleplayMemoryCoordinator roleplayMemoryCoordinator;

  Future<void> execute({
    required ChatSendRequest request,
    required ChatSessionController session,
    required ChatSendUiDelegate ui,
    required AppLocalizations l10n,
  }) async {
    var preparingToken = session.tryBeginPreparingSend();
    if (preparingToken == null) return;
    try {
      await _executeLocked(
        request: request,
        session: session,
        ui: ui,
        l10n: l10n,
        onPreparingTokenUpdated: (next) => preparingToken = next,
      );
    } finally {
      session.endPreparingSend(preparingToken!);
    }
  }

  Future<void> _executeLocked({
    required ChatSendRequest request,
    required ChatSessionController session,
    required ChatSendUiDelegate ui,
    required AppLocalizations l10n,
    required void Function(int nextToken) onPreparingTokenUpdated,
  }) async {
    if (request.content.trim().isEmpty && request.attachments.isEmpty) return;

    if (!session.isConfigured &&
        !PhoneLinkManager.instance.isRemoteExecutionActive) {
      ui.onShowConfigurationDialog();
      return;
    }

    // 角色预设已被删除或角色卡文件缺失时，禁止把空预设静默发送出去。
    if (session.isCurrentPresetUnavailable) {
      final disableAndSend = await ui.onConfirmDisableUnavailablePreset();
      if (!disableAndSend || !ui.isMounted() || session.isDisposed) return;
      session.disableUnavailablePreset();
    }

    if (session.currentConversation == null) {
      final tokenBeforeCreate = session.sessionToken;
      await session.createNewConversation(
        defaultTitle: l10n.newConversation,
        preserveDraftModelBinding: true,
        carryPreparingLockFromToken: tokenBeforeCreate,
      );
      if (!ui.isMounted() ||
          session.isDisposed ||
          session.currentConversation == null) {
        return;
      }
      // 仅当本次新建未被并发的会话切换打断（token 恰好前进 1）时继续沿用新令牌。
      if (session.sessionToken == tokenBeforeCreate + 1) {
        onPreparingTokenUpdated(session.sessionToken);
      } else {
        return;
      }
    }
    if (!ui.isMounted() ||
        session.isDisposed ||
        session.currentConversation == null) {
      return;
    }
    final sessionToken = session.sessionToken;
    bool isStillActiveSession() =>
        ui.isMounted() &&
        !session.isDisposed &&
        sessionToken == session.sessionToken;

    final previousController = session.activeSendController;
    if (previousController != null) {
      if (previousController.isActive) {
        await previousController.stop();
      } else {
        await previousController.dispose();
      }
      if (!isStillActiveSession()) return;
    }

    final presetSystemPrompt = session.activePreset?.systemPrompt ?? '';

    Message? userMessage;
    if (!request.skipUserMessage) {
      final userNow = DateTime.now();
      userMessage = Message(
        id: '${userNow.microsecondsSinceEpoch}_u',
        content: request.content,
        isUser: true,
        timestamp: userNow,
        attachments: request.attachments,
      );
      session.addUserMessageAndStartLoading(userMessage);

      final currentConv = session.currentConversation;
      if (!session.hasMoreOlderMessages &&
          session.messages.length == 1 &&
          currentConv != null) {
        final newTitle = Conversation.generateTitle(request.content);
        await conversationService.updateConversationTitle(
          currentConv.id,
          newTitle,
        );
        if (!isStillActiveSession()) return;
        session.updateFirstMessageTitle(newTitle);
        session.notifyListChanged();
      }
    } else {
      session.setLoading(true);
    }

    ui.onScrollToBottom(force: true);
    final convAfterUser = session.currentConversation;
    if (userMessage != null && convAfterUser != null) {
      await conversationService.appendMessage(convAfterUser.id, userMessage);
      if (!isStillActiveSession()) return;
      session.notifyListChanged();
    } else {
      await session.saveCurrentConversation();
      if (!isStillActiveSession()) return;
    }

    final bgGuard = await _beginBackgroundSession(
      session: session,
      l10n: l10n,
      isStillActiveSession: isStillActiveSession,
    );
    if (bgGuard == null) return;

    final aiNow = DateTime.now();
    final aiMessage =
        request.targetAiMessage ??
        Message(
          id: '${aiNow.microsecondsSinceEpoch}_a',
          content: '',
          reasoningContent: null,
          isUser: false,
          timestamp: aiNow,
          status: MessageStatus.sending,
        );
    session.addOrReplaceAiMessage(
      aiMessage,
      isReplacement: request.targetAiMessage != null,
    );
    ui.onScrollToBottom(force: false);

    final conversationId = session.currentConversation!.id;
    final titleAtSend = session.currentTitle;
    final sendPlatformId = session.boundPlatformId;
    final sendModel = session.boundModel;

    final prepared = await _prepareContext(
      request: request,
      session: session,
      l10n: l10n,
      conversationId: conversationId,
      sendPlatformId: sendPlatformId,
      sendModel: sendModel,
      presetSystemPrompt: presetSystemPrompt,
      currentUserMessageId: userMessage?.id,
      currentAiMessageId: aiMessage.id,
    );

    if (!isStillActiveSession()) {
      await bgGuard.abort();
      return;
    }

    final shellCancellationToken = CancellationToken();
    session.activeCancellationToken = shellCancellationToken;

    ChatSendController? controllerRef;
    bool isCurrentController() =>
        identical(session.activeSendController, controllerRef);

    final controller = ChatSendController(
      conversationService: conversationService,
      conversationId: conversationId,
      initialMessage: aiMessage,
      history: prepared.history,
      initialAnswer: request.initialAnswer,
      initialReasoning: request.initialReasoning,
      initialReasoningDurationMs: request.initialReasoningDurationMs,
      initialTokenUsage: request.initialTokenUsage,
      appendInitialMessage: request.targetAiMessage == null,
      openStream: () {
        if (PhoneLinkManager.instance.isRemoteExecutionActive) {
          return PhoneLinkManager.instance.client.streamRemoteChat(
            message: request.content,
            history: prepared.history,
            attachments: request.attachments,
            conversationId: conversationId,
            thinkingMode: session.thinkingMode,
            presetSystemPrompt: prepared.effectivePresetPrompt,
            worldInfoBlock: prepared.worldInfo.systemBlock,
            beforePresetWorldInfoBlock: prepared.worldInfo.beforePresetBlock,
            afterPresetWorldInfoBlock: prepared.worldInfo.afterPresetBlock,
            atDepthWorldInfo: prepared.worldInfo.atDepth,
            globalMemoryBlock: prepared.globalMemoryBlock,
            memoryBlock: prepared.memoryBlock,
            cancellationToken: shellCancellationToken,
          );
        }
        return aiService.sendMessageStreaming(
          request.content,
          prepared.history,
          attachments: request.attachments,
          thinkingMode: session.thinkingMode,
          presetSystemPrompt: prepared.effectivePresetPrompt,
          worldInfoBlock: prepared.worldInfo.systemBlock,
          beforePresetWorldInfoBlock: prepared.worldInfo.beforePresetBlock,
          afterPresetWorldInfoBlock: prepared.worldInfo.afterPresetBlock,
          atDepthWorldInfo: prepared.worldInfo.atDepth,
          globalMemoryBlock: prepared.globalMemoryBlock,
          memoryBlock: prepared.memoryBlock,
          memoryNoteSink:
              (prepared.memoryEnabled && prepared.historyEnabled)
              ? (draft) => roleplayMemoryCoordinator.recordMemoryNote(
                  conversationId: conversationId,
                  sourceMessageId: prepared.noteSourceMessageId,
                  draft: draft,
                )
              : null,
          memoryRecallHandler: prepared.recallHandler,
          globalMemorySaveHandler: prepared.globalMemorySaveHandler,
          globalMemoryForgetHandler: prepared.globalMemoryForgetHandler,
          crossChatRecallHandler: prepared.crossChatRecallHandler,
          shellApprovalHandler: (req) =>
              ui.onRequestShellApproval(req, shellCancellationToken),
          mcpApprovalHandler: (req) =>
              ui.onRequestMcpApproval(req, shellCancellationToken),
          computerUseApprovalHandler: (req) =>
              ui.onRequestComputerUseApproval(req, shellCancellationToken),
          toolApprovalMemory: toolApprovalMemory,
          conversationId: conversationId,
          cancellationToken: shellCancellationToken,
          platformId: sendPlatformId,
          model: sendModel,
          l10n: l10n,
        );
      },
      onUpdate: (message) {
        ui.onScheduleStreamingUpdate(message);
        if (isCurrentController()) {
          bgGuard.updateProgress(message, l10n);
        }
      },
      onComplete: (message) async {
        final isCurrent = isCurrentController();
        session.clearSendRuntimeHandlesIfCurrent(
          controller: controllerRef,
          cancellationToken: shellCancellationToken,
        );
        ui.onFinishStreamingUi(message, isCurrent: isCurrent);
        if (isCurrent) {
          await bgGuard.complete(message, l10n);
        } else {
          await bgGuard.releaseLeaseOnly(keepNotification: false);
        }

        final notificationEnabled = await settingsService
            .getNotificationEnabled();
        if (notificationEnabled) {
          await notificationService.showAIResponseCompleted(
            message.content,
            conversationTitle: titleAtSend,
            fallbackPreview: l10n.aiResponseCompletedNotification,
          );
        }
        if (!ui.isMounted() || session.isDisposed) return;

        if (prepared.globalMemoryEnabled) {
          final turnMessages = <Message>[
            ...prepared.history,
            ?userMessage,
            message,
          ];
          unawaited(
            globalMemoryService
                .consolidateAfterTurn(
                  conversationId: conversationId,
                  recentMessages: turnMessages,
                  client: AIServiceMemoryUpdateClient(
                    aiService,
                    l10n,
                    platformId: sendPlatformId,
                    model: sendModel,
                  ),
                  hadToolWrite: prepared.hadGlobalMemoryToolWrite(),
                )
                .catchError((Object e) {
                  debugPrint('后台全局记忆提炼与去重失败: $e');
                  return const GlobalMemoryConsolidationResult(
                    added: 0,
                    updated: 0,
                    deleted: 0,
                    totalAfter: 0,
                  );
                }),
          );
        }

        if (ui.isMounted() &&
            !session.isDisposed &&
            session.currentConversation?.id == conversationId) {
          await session.handlePostComplete(
            conversationId: conversationId,
            sendPlatformId: sendPlatformId,
            sendModel: sendModel,
            roleplayMode: prepared.roleplayMode,
            characterName: prepared.characterName,
            characterDescription: prepared.characterDescription,
            growthConfig: prepared.growthConfig,
            l10n: l10n,
          );
        }
      },
      onError: (message) async {
        final isCurrent = isCurrentController();
        session.clearSendRuntimeHandlesIfCurrent(
          controller: controllerRef,
          cancellationToken: shellCancellationToken,
        );
        ui.onFinishStreamingUi(message, isCurrent: isCurrent);
        if (isCurrent) {
          await bgGuard.abort();
        } else {
          await bgGuard.releaseLeaseOnly(keepNotification: false);
        }
      },
      onStopped: (message) async {
        shellCancellationToken.cancel();
        final isCurrent = isCurrentController();
        session.clearSendRuntimeHandlesIfCurrent(
          controller: controllerRef,
          cancellationToken: shellCancellationToken,
        );
        ui.onFinishStreamingUi(message, isCurrent: isCurrent);
        if (isCurrent) {
          await bgGuard.abort();
        } else {
          await bgGuard.releaseLeaseOnly(keepNotification: false);
        }
      },
      errorContentBuilder: (error) =>
          '${l10n.errorPrefix}: ${error.toString().replaceAll('Exception: ', '')}',
      emptyResponseContent: '${l10n.errorPrefix}: ${l10n.apiEmptyResponseError}',
    );

    if (!isStillActiveSession()) {
      session.clearSendRuntimeHandlesIfCurrent(
        cancellationToken: shellCancellationToken,
      );
      await bgGuard.abort();
      return;
    }

    controllerRef = controller;
    session.activeSendController = controller;
    ui.onBeginStreamingUi(aiMessage);
    session.setGenerating(true);

    try {
      await controller.start();
    } catch (e) {
      shellCancellationToken.cancel();
      await controller.dispose();
      final isCurrent = isCurrentController();
      session.clearSendRuntimeHandlesIfCurrent(
        controller: controllerRef,
        cancellationToken: shellCancellationToken,
      );
      if (isCurrent) {
        await bgGuard.abort();
      } else {
        await bgGuard.releaseLeaseOnly(keepNotification: false);
      }
      final errorMessage = Message(
        id: aiMessage.id,
        content:
            '${l10n.errorPrefix}: ${e.toString().replaceAll('Exception: ', '')}',
        reasoningContent: null,
        isUser: false,
        timestamp: aiMessage.timestamp,
        status: MessageStatus.error,
      );
      ui.onFinishStreamingUi(errorMessage, isCurrent: isCurrent);
      if (isStillActiveSession() && isCurrent) {
        await session.saveCurrentConversation();
      }
    }
  }

  Future<_ChatBackgroundGuard?> _beginBackgroundSession({
    required ChatSessionController session,
    required AppLocalizations l10n,
    required bool Function() isStillActiveSession,
  }) async {
    final liveUpdateTitle = l10n.liveUpdateAIResponse;
    var useLiveUpdate = false;
    if (Platform.isAndroid && session.liveUpdateEnabled) {
      await liveUpdateService.initialize();
      if (!isStillActiveSession()) return null;
      useLiveUpdate = liveUpdateService.isAvailable;
    }

    final previousLease = session.activeBackgroundLease;
    session.activeBackgroundLease = null;
    if (previousLease != null) {
      await previousLease.release(keepNotification: false);
      if (!isStillActiveSession()) return null;
    }

    final backgroundLease = await backgroundExecutionService.beginTask(
      title: liveUpdateTitle,
      statusText: l10n.liveUpdateThinking,
      shortCriticalText: l10n.liveUpdateThinkingShort,
      useLiveUpdate: useLiveUpdate,
    );
    if (!isStillActiveSession()) {
      await backgroundLease.release(keepNotification: false);
      return null;
    }
    session.activeBackgroundLease = backgroundLease;

    var liveUpdateActive = false;
    if (useLiveUpdate) {
      if (backgroundLease.startedNative) {
        liveUpdateActive = true;
      } else {
        liveUpdateActive = await liveUpdateService.startLiveUpdate(
          title: liveUpdateTitle,
          statusText: l10n.liveUpdateThinking,
          shortCriticalText: l10n.liveUpdateThinkingShort,
        );
        if (!isStillActiveSession()) {
          final stillOwnsLease = identical(
            session.activeBackgroundLease,
            backgroundLease,
          );
          if (liveUpdateActive && stillOwnsLease) {
            await liveUpdateService.stopLiveUpdate();
          }
          if (stillOwnsLease) {
            session.activeBackgroundLease = null;
          }
          await backgroundLease.release(keepNotification: false);
          return null;
        }
      }
    }

    return _ChatBackgroundGuard(
      session: session,
      liveUpdateService: liveUpdateService,
      lease: backgroundLease,
      liveUpdateTitle: liveUpdateTitle,
      liveUpdateActive: liveUpdateActive,
    );
  }

  Future<_PreparedChatContext> _prepareContext({
    required ChatSendRequest request,
    required ChatSessionController session,
    required AppLocalizations l10n,
    required String conversationId,
    required String sendPlatformId,
    required String sendModel,
    required String presetSystemPrompt,
    required String? currentUserMessageId,
    required String currentAiMessageId,
  }) async {
    List<Message> historySource = List<Message>.from(session.messages);
    var loadedFromFullDb = false;
    if (request.historyOverride == null && session.hasMoreOlderMessages) {
      final full = await conversationService.getConversationById(
        conversationId,
      );
      if (full != null && full.messages.isNotEmpty) {
        historySource = full.messages;
        loadedFromFullDb = true;
      }
    }
    // 分页长对话从 SQLite 拉取的 full.messages 尚未包含内存中新建的 aiMessage 占位；
    // 按 ID 精准排除当前 userMessage 与 aiMessage，避免 buildHistory(length - 2) 误切上一条 AI 回复。
    final List<Message> history;
    if (request.historyOverride != null) {
      history = request.historyOverride!;
    } else if (loadedFromFullDb) {
      history = historySource
          .where(
            (m) => m.id != currentUserMessageId && m.id != currentAiMessageId,
          )
          .toList(growable: false);
    } else {
      history = ChatSendController.buildHistory(historySource);
    }

    var memoryBlock = '';
    final memoryEnabled = await settingsService.getMemoryCompressionEnabled();
    final historyEnabled = await settingsService.getEnableHistory();
    final roleplayMode = session.roleplayActive;
    final roleplayPreset = session.activePreset;
    final growthConfig = roleplayPreset?.growthConfig;
    final characterName = roleplayPreset?.name ?? session.currentTitle;
    final characterDescription = roleplayPreset?.description ?? '';
    var historyRounds = 0;

    if (memoryEnabled && historyEnabled) {
      historyRounds = await settingsService.getHistoryContextLength();
      memoryBlock = await roleplayMemoryCoordinator.ensureMemoryBlock(
        conversationId: conversationId,
        history: history,
        historyRounds: historyRounds,
        l10n: l10n,
        platformId: sendPlatformId,
        model: sendModel,
        roleplayMode: roleplayMode,
        characterName: characterName,
        characterDescription: characterDescription,
        growthConfig: growthConfig,
        onStatus: (stage, {current, total}) =>
            session.setMemoryStatus(conversationId, l10n, stage, current, total),
        onStageTransition: (result) =>
            session.handleStageTransition(conversationId, l10n, result),
        onFinally: () => session.clearMemoryStatusAndRefresh(conversationId),
      );
    }

    ConversationMemory? latestMemory = session.currentMemory;
    if (growthConfig != null) {
      final loaded = await roleplayMemoryCoordinator.loadMemory(conversationId);
      if (loaded != null) {
        latestMemory = loaded;
        session.setCurrentMemoryCache(conversationId, loaded);
      }
    }

    final worldInfo = ChatRoleplayMemoryCoordinator.buildWorldInfoInjection(
      promptPresetEnabled: session.promptPresetEnabled,
      preset: roleplayPreset,
      currentContent: request.content,
      history: history,
      roleplayMemory: latestMemory?.roleplay,
    );
    final effectivePresetPrompt =
        (growthConfig != null && presetSystemPrompt.trim().isNotEmpty)
        ? '$presetSystemPrompt\n\n'
              '${CharacterGrowthEngine.buildStagePromptBlock(growthConfig, latestMemory?.roleplay)}'
        : presetSystemPrompt;

    final noteSourceMessageId = session.lastUserMessageId();
    final eligibleHistory = history
        .where(
          (message) =>
              message.status != MessageStatus.error &&
              message.content.trim().isNotEmpty,
        )
        .toList(growable: false);
    final rawWindowSize = historyRounds * 2;
    final recentMessageIds = <String>{
      ...(eligibleHistory.length > rawWindowSize
          ? eligibleHistory
                .skip(eligibleHistory.length - rawWindowSize)
                .map((message) => message.id)
          : const <String>[]),
      ?noteSourceMessageId,
    };
    final recallEnabled =
        memoryEnabled &&
        historyEnabled &&
        eligibleHistory.length > rawWindowSize;

    MemoryRecallHandler? recallHandler;
    if (recallEnabled) {
      final recallService = MemoryRecallService(conversationService);
      recallHandler = (query) => recallService.search(
        conversationId: conversationId,
        query: query,
        excludeMessageIds: recentMessageIds,
      );
    }

    /*
     * 跨对话全局记忆与跨对话历史检索严格仅在「普通对话」模式下启用，
     * 角色扮演模式下彻底隔离，不注入、不读写、不检索，也不提供开启开关。
     */
    final globalMemoryEnabled =
        !roleplayMode && await settingsService.getGlobalMemoryEnabled();
    var globalMemoryBlock = '';
    var hadGlobalMemoryToolWrite = false;
    GlobalMemorySaveHandler? globalMemorySaveHandler;
    GlobalMemoryForgetHandler? globalMemoryForgetHandler;
    CrossChatRecallHandler? crossChatRecallHandler;

    if (globalMemoryEnabled) {
      try {
        globalMemoryBlock = await globalMemoryService.buildPromptBlock();
      } catch (e) {
        debugPrint('读取全局记忆失败: $e');
      }
      globalMemorySaveHandler = ({
        required String content,
        required category,
        String? replaceId,
      }) async {
        hadGlobalMemoryToolWrite = true;
        return globalMemoryService.saveFromTool(
          content: content,
          category: category,
          replaceId: replaceId,
          conversationId: conversationId,
        );
      };
      globalMemoryForgetHandler = ({String? id, String? query}) =>
          globalMemoryService.forgetFromTool(id: id, query: query);
      crossChatRecallHandler = (query) => crossChatRecallService.search(
        excludeConversationId: conversationId,
        query: query,
      );
    }

    return _PreparedChatContext(
      history: history,
      memoryEnabled: memoryEnabled,
      historyEnabled: historyEnabled,
      memoryBlock: memoryBlock,
      roleplayMode: roleplayMode,
      characterName: characterName,
      characterDescription: characterDescription,
      growthConfig: growthConfig,
      worldInfo: worldInfo,
      effectivePresetPrompt: effectivePresetPrompt,
      noteSourceMessageId: noteSourceMessageId,
      recallHandler: recallHandler,
      globalMemoryEnabled: globalMemoryEnabled,
      globalMemoryBlock: globalMemoryBlock,
      hadGlobalMemoryToolWrite: () => hadGlobalMemoryToolWrite,
      globalMemorySaveHandler: globalMemorySaveHandler,
      globalMemoryForgetHandler: globalMemoryForgetHandler,
      crossChatRecallHandler: crossChatRecallHandler,
    );
  }
}

class _PreparedChatContext {
  const _PreparedChatContext({
    required this.history,
    required this.memoryEnabled,
    required this.historyEnabled,
    required this.memoryBlock,
    required this.roleplayMode,
    required this.characterName,
    required this.characterDescription,
    required this.growthConfig,
    required this.worldInfo,
    required this.effectivePresetPrompt,
    required this.noteSourceMessageId,
    required this.recallHandler,
    required this.globalMemoryEnabled,
    required this.globalMemoryBlock,
    required this.hadGlobalMemoryToolWrite,
    required this.globalMemorySaveHandler,
    required this.globalMemoryForgetHandler,
    required this.crossChatRecallHandler,
  });

  final List<Message> history;
  final bool memoryEnabled;
  final bool historyEnabled;
  final String memoryBlock;
  final bool roleplayMode;
  final String characterName;
  final String characterDescription;
  final CharacterGrowthConfig? growthConfig;
  final WorldInfoInjection worldInfo;
  final String effectivePresetPrompt;
  final String? noteSourceMessageId;
  final MemoryRecallHandler? recallHandler;
  final bool globalMemoryEnabled;
  final String globalMemoryBlock;
  final bool Function() hadGlobalMemoryToolWrite;
  final GlobalMemorySaveHandler? globalMemorySaveHandler;
  final GlobalMemoryForgetHandler? globalMemoryForgetHandler;
  final CrossChatRecallHandler? crossChatRecallHandler;
}

class _ChatBackgroundGuard {
  _ChatBackgroundGuard({
    required this.session,
    required this.liveUpdateService,
    required this.lease,
    required this.liveUpdateTitle,
    required this._liveUpdateActive,
  });

  final ChatSessionController session;
  final LiveUpdateService liveUpdateService;
  final BackgroundTaskLease lease;
  final String liveUpdateTitle;
  bool _liveUpdateActive;
  bool _leaseReleased = false;

  void updateProgress(Message message, AppLocalizations l10n) {
    if (!_liveUpdateActive) return;
    final content = message.content;
    final reasoning = message.reasoningContent ?? '';
    String tailExcerpt(String text) =>
        text.length > 400 ? text.substring(text.length - 400) : text;
    if (content.isNotEmpty) {
      unawaited(
        liveUpdateService.updateContent(
          tailExcerpt(content),
          isThinking: false,
          fallbackText: l10n.liveUpdateThinking,
        ),
      );
    } else if (reasoning.isNotEmpty) {
      unawaited(
        liveUpdateService.updateContent(
          tailExcerpt(reasoning),
          isThinking: true,
          shortCriticalText: l10n.liveUpdateThinkingShort,
          fallbackText: l10n.liveUpdateThinking,
        ),
      );
    }
  }

  Future<void> complete(Message message, AppLocalizations l10n) async {
    var keepNotification = false;
    if (_liveUpdateActive) {
      _liveUpdateActive = false;
      keepNotification = true;
      await liveUpdateService.complete(
        title: l10n.liveUpdateCompletedTitle(liveUpdateTitle),
        content: message.content.trim().isNotEmpty
            ? message.content
            : l10n.liveUpdateCompleted,
        shortCriticalText: l10n.liveUpdateCompletedShort,
      );
    }
    await releaseLeaseOnly(keepNotification: keepNotification);
  }

  Future<void> abort() async {
    final stillOwnsLease = identical(session.activeBackgroundLease, lease);
    if (_liveUpdateActive) {
      _liveUpdateActive = false;
      // 仅当当前任务仍持有活跃后台租约时才停止 Live Update，避免误杀已切换新会话的通知。
      if (stillOwnsLease) {
        await liveUpdateService.stopLiveUpdate();
      }
    }
    await releaseLeaseOnly(keepNotification: false);
  }

  Future<void> releaseLeaseOnly({required bool keepNotification}) async {
    if (_leaseReleased) return;
    _leaseReleased = true;
    if (identical(session.activeBackgroundLease, lease)) {
      session.activeBackgroundLease = null;
    }
    await lease.release(keepNotification: keepNotification);
  }
}
