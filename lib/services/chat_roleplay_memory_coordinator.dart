import '../l10n/app_localizations.dart';
import '../models/character_growth.dart';
import '../models/conversation_memory.dart';
import '../models/memory_note.dart';
import '../models/message.dart';
import '../models/prompt_preset.dart';
import '../models/roleplay_memory.dart';
import 'ai_service.dart';
import 'character_growth_engine.dart';
import 'conversation_memory_store.dart';
import 'conversation_service.dart';
import 'memory_service.dart';
import 'settings_service.dart';
import 'world_info_service.dart';

/// 封装聊天页中的记忆压缩、角色成长阶段、世界书激活、主动便签与自动标题编排。
class ChatRoleplayMemoryCoordinator {
  ChatRoleplayMemoryCoordinator({
    required this.conversationService,
    required this.settingsService,
    required this.aiService,
  });

  final ConversationService conversationService;
  final SettingsService settingsService;
  final AIService aiService;
  int _memoryNoteCounter = 0;

  /// 读取会话记忆缓存，异常时返回 null 而不阻塞主对话流程。
  Future<ConversationMemory?> loadMemory(String conversationId) async {
    try {
      return await conversationService.getConversationMemory(conversationId);
    } catch (_) {
      return null;
    }
  }

  /// 获取当前角色卡生效的成长阶段 ID。
  static String? activeStageIdForPreset(
    PromptPreset? preset,
    ConversationMemory? currentMemory,
  ) {
    final config = preset?.growthConfig;
    if (config == null) return null;
    return CharacterGrowthEngine.currentStage(
      config,
      currentMemory?.roleplay,
    ).id;
  }

  /// 构造阶段跃迁提示横幅文案；未发生跃迁时返回 null。
  static String? formatStageTransitionBanner(
    AppLocalizations l10n,
    GrowthEvaluationResult result,
  ) {
    if (!result.didTransition) return null;
    final targetStage = result.transitionedTo!;
    final milestoneTitle = result.milestone?.title.trim() ?? '';
    return milestoneTitle.isNotEmpty && !milestoneTitle.contains('→')
        ? l10n.growthStageChangedBannerWithTitle(
            milestoneTitle,
            targetStage.name,
          )
        : l10n.growthStageChangedBanner(targetStage.name);
  }

  /// 将记忆整理阶段映射为展示文案。
  static String formatMemoryStatus(
    AppLocalizations l10n,
    MemoryStatusStage stage, {
    int? current,
    int? total,
  }) {
    return switch (stage) {
      MemoryStatusStage.failed => l10n.memoryCompressionFailed,
      _ when current != null && total != null && total > 1 =>
        l10n.memoryCompressingProgress(current, total),
      _ => l10n.memoryCompressing,
    };
  }

  /// 消耗一次待过渡的成长阶段轮次并写回记忆；无待消费过渡或失败时返回 null。
  Future<ConversationMemory?> consumePendingTransitionTurn(
    String conversationId,
  ) async {
    try {
      final memory = await conversationService.getConversationMemory(
        conversationId,
      );
      final roleplay = memory?.roleplay;
      if (memory == null ||
          roleplay == null ||
          roleplay.pendingTransition == null) {
        return null;
      }
      final nextRoleplay = CharacterGrowthEngine.consumeTransitionTurn(
        roleplay,
      );
      final nextMemory = memory.copyWith(roleplay: nextRoleplay);
      await conversationService.saveConversationMemory(
        conversationId,
        nextMemory,
      );
      return nextMemory;
    } catch (_) {
      return null;
    }
  }

  /// 激活当前角色卡世界书，并按 position 拆分注入块。
  static WorldInfoInjection buildWorldInfoInjection({
    required bool promptPresetEnabled,
    required PromptPreset? preset,
    required String currentContent,
    required List<Message> history,
    required RoleplayMemory? roleplayMemory,
  }) {
    if (!promptPresetEnabled || preset == null) {
      return const WorldInfoInjection();
    }

    final worldInfo = preset.worldInfo;
    if (worldInfo == null) return const WorldInfoInjection();

    final growthConfig = preset.growthConfig;
    final growthContext = growthConfig == null
        ? null
        : CharacterGrowthEngine.buildWorldInfoContext(
            growthConfig,
            roleplayMemory,
          );

    final eligible = history
        .where(
          (message) =>
              message.status != MessageStatus.error &&
              message.content.trim().isNotEmpty,
        )
        .toList(growable: false);

    /*
     * 只有历史最后一条就是当前用户消息时才跳过追加；不能只在更早的消息里
     * 找到相同文本，否则连续发送相同内容会少算一条扫描消息。
     */
    final currentAlreadyInHistory =
        eligible.isNotEmpty &&
        eligible.last.isUser &&
        eligible.last.content == currentContent;

    final activation = WorldInfoService.activateWithExpansion(
      worldInfo,
      eligible.map((message) => message.content).toList(growable: false),
      currentContent: currentContent,
      currentAlreadyInHistory: currentAlreadyInHistory,
      growthContext: growthContext,
    );
    return WorldInfoService.buildInjection(activation);
  }

  /// 发送前补齐记忆，返回注入 system prompt 的 `<memory>` 块。
  Future<String> ensureMemoryBlock({
    required String conversationId,
    required List<Message> history,
    required int historyRounds,
    required AppLocalizations l10n,
    String? platformId,
    String? model,
    bool roleplayMode = false,
    String characterName = '',
    String characterDescription = '',
    CharacterGrowthConfig? growthConfig,
    void Function(MemoryStatusStage stage, {int? current, int? total})?
    onStatus,
    void Function(GrowthEvaluationResult result)? onStageTransition,
    void Function()? onFinally,
  }) async {
    final store = ConversationMemoryStore(conversationService);
    final service = MemoryService(
      store: store,
      client: AIServiceMemoryUpdateClient(
        aiService,
        l10n,
        platformId: platformId,
        model: model,
      ),
      noteStore: store,
    );
    try {
      return await service.ensureUpToDate(
        conversationId: conversationId,
        eligibleMessages: history,
        historyRounds: historyRounds,
        roleplayMode: roleplayMode,
        characterName: characterName,
        characterDescription: characterDescription,
        growthConfig: growthConfig,
        onStatus: onStatus,
        onStageTransition: onStageTransition,
      );
    } catch (_) {
      return '';
    } finally {
      onFinally?.call();
    }
  }

  /// 回复完成后在后台提前整理记忆，正常情况不会阻塞下一次发送。
  Future<void> updateMemoryInBackground({
    required String conversationId,
    required List<Message> messages,
    required AppLocalizations l10n,
    String? platformId,
    String? model,
    bool roleplayMode = false,
    String characterName = '',
    String characterDescription = '',
    CharacterGrowthConfig? growthConfig,
    void Function(MemoryStatusStage stage, {int? current, int? total})?
    onStatus,
    void Function(GrowthEvaluationResult result)? onStageTransition,
    void Function()? onFinally,
  }) async {
    final memoryEnabled = await settingsService.getMemoryCompressionEnabled();
    final historyEnabled = await settingsService.getEnableHistory();
    if (!memoryEnabled || !historyEnabled) return;

    final historyRounds = await settingsService.getHistoryContextLength();
    final store = ConversationMemoryStore(conversationService);
    final service = MemoryService(
      store: store,
      client: AIServiceMemoryUpdateClient(
        aiService,
        l10n,
        platformId: platformId,
        model: model,
      ),
      noteStore: store,
    );
    try {
      await service.updateInBackground(
        conversationId: conversationId,
        eligibleMessages: messages,
        historyRounds: historyRounds,
        roleplayMode: roleplayMode,
        characterName: characterName,
        characterDescription: characterDescription,
        growthConfig: growthConfig,
        onStatus: onStatus,
        onStageTransition: onStageTransition,
      );
    } catch (_) {
      // 记忆整理失败不影响对话。
    } finally {
      onFinally?.call();
    }
  }

  /// 对话模型调用 `remember_note` 时，立即把便签追加到当前会话。
  Future<void> recordMemoryNote({
    required String conversationId,
    required String? sourceMessageId,
    required MemoryNoteDraft draft,
  }) async {
    final note = MemoryNote(
      id: 'note_${DateTime.now().microsecondsSinceEpoch}_${_memoryNoteCounter++}',
      conversationId: conversationId,
      kind: draft.kind,
      text: draft.text,
      quote: draft.quote,
      reason: draft.reason,
      sourceMessageId: sourceMessageId,
      createdAt: DateTime.now(),
    );
    await conversationService.appendMemoryNote(note);
  }

  /// 当对话达到配置的轮次后调用 AI 生成更准确的标题并持久化，成功时返回新标题。
  Future<String?> generateAutoTitle({
    required String conversationId,
    required List<Message> snapshotMessages,
    required String? platformId,
    required String? model,
    required AppLocalizations l10n,
  }) async {
    final autoTitleEnabled = await settingsService.getAutoTitleEnabled();
    if (!autoTitleEnabled) return null;

    final autoTitleRounds = await settingsService.getAutoTitleRounds();
    final userMessageCount = snapshotMessages.where((msg) => msg.isUser).length;
    if (userMessageCount < autoTitleRounds) return null;

    try {
      final newTitle = await aiService.generateConversationTitle(
        snapshotMessages,
        platformId: platformId,
        model: model,
        l10n: l10n,
      );
      if (newTitle.isNotEmpty) {
        await conversationService.updateConversationTitle(
          conversationId,
          newTitle,
        );
        return newTitle;
      }
    } catch (_) {
      // 生成标题失败不影响对话继续。
    }
    return null;
  }
}
