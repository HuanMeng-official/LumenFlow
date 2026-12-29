import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../ai/contracts/ai_content_part.dart';
import '../ai/contracts/ai_error.dart';
import '../ai/contracts/ai_tool_executor.dart';
import '../ai/contracts/cancellation_token.dart';
import '../ai/contracts/tool_approval.dart';
import '../ai/mcp/guarded_mcp_tool_executor.dart';
import '../ai/mcp/mcp_client.dart';
import '../ai/mcp/mcp_models.dart';
import '../ai/mcp/mcp_tool_manager.dart';
import '../ai/providers/ai_provider_factory.dart';
import '../ai/providers/image_generation_client.dart';
import '../ai/tools/attachment_tool_context.dart';
import '../ai/tools/builtin_calculator_tool.dart';
import '../ai/tools/builtin_cross_chat_recall_tool.dart';
import '../ai/tools/builtin_currency_convert_tool.dart';
import '../ai/tools/builtin_date_math_tool.dart';
import '../ai/tools/builtin_global_memory_tool.dart';
import '../ai/tools/builtin_image_generation_tool.dart';
import '../ai/tools/builtin_location_tool.dart';
import '../ai/tools/builtin_lunar_calendar_tool.dart';
import '../ai/tools/builtin_weather_tool.dart';
import '../ai/tools/builtin_memory_note_tool.dart';
import '../ai/tools/builtin_memory_recall_tool.dart';
import '../ai/tools/builtin_read_attachment_tool.dart';
import '../ai/tools/builtin_computer_use_tool.dart';
import '../ai/tools/builtin_shell_tool.dart';
import '../ai/tools/builtin_skill_tool.dart';
import '../ai/tools/builtin_text_tools.dart';
import '../ai/tools/builtin_time_tool.dart';
import '../ai/tools/builtin_unit_convert_tool.dart';
import '../ai/tools/builtin_user_profile_tool.dart';
import '../ai/tools/builtin_web_search_tool.dart';
import '../ai/tools/composite_tool_executor.dart';
import '../ai/tools/computer_use_driver.dart';
import '../ai/tools/computer_use_environment.dart';
import '../ai/tools/shell_environment.dart';
import '../ai/transport/attachment_encoder.dart';
import '../ai/transport/http_stream_utils.dart';
import '../l10n/app_localizations.dart';
import '../models/active_platform_config.dart';
import '../models/agent_skill.dart';
import '../models/attachment.dart';
import '../models/message.dart';
import '../utils/ai_tools/time_utils.dart';
import 'memory_policy.dart';
import 'memory_service.dart';
import 'settings_service.dart';
import 'skill_service.dart';
import 'system_prompt_builder.dart';
import 'tool_chat_service.dart';
import 'version_service.dart';
import 'world_info_service.dart';

/// AI 服务入口：统一封装所有 13 个平台的多模态对话、工具调用、记忆更新与标题生成。
///
/// 底层全部收口到 [AIProviderFactory] 管理的 4 套协议层 Provider
/// （Chat Completions / Responses / Claude Messages / Gemini Interactions），
/// 不再维护平行的直连实现，保证多模态附件与工具调用可在同一轮内协同工作。
class AIService {
  AIService({
    SettingsService? settingsService,
    VersionService? versionService,
    AttachmentEncoder? attachmentEncoder,
    SkillService? skillService,
    this._toolManagerFactory,
    this._toolChatServiceFactory,
    this.toolRefreshInterval = const Duration(seconds: 30),
  }) : _settingsService = settingsService ?? SettingsService(),
       _versionService = versionService ?? VersionService(),
       _attachmentEncoder = attachmentEncoder ?? AttachmentEncoder(),
       _skillService = skillService ?? SkillService();

  final SettingsService _settingsService;
  final VersionService _versionService;
  final AttachmentEncoder _attachmentEncoder;
  final SkillService _skillService;
  final McpToolManager Function(List<McpServerConfig> servers)?
  _toolManagerFactory;
  final ToolChatService Function(AIToolExecutor executor)?
  _toolChatServiceFactory;
  final Duration toolRefreshInterval;
  String? _cachedAppVersion;

  /// 静态常量（从统一附件编码器导出，保持向后兼容）
  static const int maxFileSizeForBase64 =
      AttachmentEncoder.maxFileSizeForBase64;
  static const int maxFileSizeForTextExtraction =
      AttachmentEncoder.maxFileSizeForTextExtraction;
  static const int maxTotalAttachmentsSize =
      AttachmentEncoder.maxTotalAttachmentsSize;

  McpToolManager? _toolManager;
  String? _toolManagerSignature;
  Future<McpToolManager?>? _toolManagerLoad;
  DateTime? _lastToolRefresh;
  bool _disposed = false;

  @visibleForTesting
  Future<McpToolManager?> loadToolManagerForTest() => _loadToolManager();

  /// 合并内置工具与 MCP 工具。
  AIToolExecutor buildToolExecutor({
    required bool timeEnabled,
    required bool calculatorEnabled,
    required bool textToolsEnabled,
    required bool dateMathEnabled,
    required bool unitConvertEnabled,
    bool currencyConvertEnabled = true,
    bool locationEnabled = true,
    bool weatherEnabled = true,
    required bool lunarCalendarEnabled,
    bool userProfileEnabled = true,
    bool webSearchEnabled = false,
    LocalWebSearchClient? webSearchClient,
    bool shellEnabled = false,
    ShellEnvironment? shellEnvironment,
    ShellApprovalCallback? shellApprovalHandler,
    bool computerUseEnabled = false,
    ComputerUseEnvironment? computerUseEnvironment,
    ComputerUseApprovalCallback? computerUseApprovalHandler,
    ComputerUseDriver? computerUseDriver,
    ImageGenerationTarget? imageGenerationTarget,
    List<AIMediaPart> imageReferenceParts = const [],
    String? imageModeration,
    McpApprovalCallback? mcpApprovalHandler,
    ConversationToolApprovalMemory? toolApprovalMemory,
    String? conversationId,
    CancellationToken? cancellationToken,
    AttachmentToolContext? attachmentContext,
    List<AgentSkill> enabledSkills = const [],
    McpToolManager? manager,
    MemoryNoteSink? memoryNoteSink,
    MemoryRecallHandler? memoryRecallHandler,
    GlobalMemorySaveHandler? globalMemorySaveHandler,
    GlobalMemoryForgetHandler? globalMemoryForgetHandler,
    CrossChatRecallHandler? crossChatRecallHandler,
  }) {
    final effectiveShellEnvironment =
        shellEnvironment ?? ShellEnvironmentDetector.detectCached();
    final effectiveComputerUseEnvironment =
        computerUseEnvironment ?? ComputerUseEnvironmentDetector.detectCached();
    return CompositeToolExecutor([
      if (timeEnabled) BuiltInTimeTool(),
      if (calculatorEnabled) BuiltInCalculatorTool(),
      if (textToolsEnabled) ...[
        BuiltInTextCompareTool(),
        BuiltInTextStatsTool(),
      ],
      if (dateMathEnabled) BuiltInDateMathTool(),
      if (unitConvertEnabled) BuiltInUnitConvertTool(),
      if (currencyConvertEnabled) BuiltInCurrencyConvertTool(),
      if (locationEnabled) BuiltInLocationTool(),
      if (weatherEnabled) BuiltInWeatherTool(),
      if (lunarCalendarEnabled) BuiltInLunarCalendarTool(),
      if (userProfileEnabled) BuiltInUserProfileTool(),
      if (webSearchEnabled) ...[
        BuiltInWebSearchTool(searchClient: webSearchClient),
        BuiltInWebFetchTool(searchClient: webSearchClient),
      ],
      if (shellEnabled &&
          effectiveShellEnvironment.isSupported &&
          shellApprovalHandler != null)
        BuiltInShellTool(
          environment: effectiveShellEnvironment,
          requestApproval: shellApprovalHandler,
          approvalMemory: toolApprovalMemory,
          conversationId: conversationId,
          cancellationToken: cancellationToken,
        ),
      if (computerUseEnabled &&
          effectiveComputerUseEnvironment.isSupported &&
          computerUseApprovalHandler != null)
        BuiltInComputerUseTool(
          environment: effectiveComputerUseEnvironment,
          requestApproval: computerUseApprovalHandler,
          driver: computerUseDriver,
          approvalMemory: toolApprovalMemory,
          conversationId: conversationId,
          cancellationToken: cancellationToken,
        ),
      if (imageGenerationTarget != null)
        BuiltInImageGenerationTool(
          target: imageGenerationTarget,
          referenceImages: imageReferenceParts,
          imageModeration: imageModeration,
          cancellationToken: cancellationToken,
        ),
      if (attachmentContext != null)
        BuiltInReadAttachmentTool(context: attachmentContext),
      if (enabledSkills.isNotEmpty)
        BuiltInSkillTool(
          skillService: _skillService,
          enabledSkills: enabledSkills,
        ),
      if (memoryNoteSink != null) MemoryNoteTool(sink: memoryNoteSink),
      if (memoryRecallHandler != null)
        MemoryRecallTool(handler: memoryRecallHandler),
      if (globalMemorySaveHandler != null && globalMemoryForgetHandler != null)
        GlobalMemoryTool(
          onSave: globalMemorySaveHandler,
          onForget: globalMemoryForgetHandler,
        ),
      if (crossChatRecallHandler != null)
        CrossChatRecallTool(handler: crossChatRecallHandler),
      if (manager != null && mcpApprovalHandler != null)
        GuardedMcpToolExecutor(
          manager: manager,
          requestApproval: mcpApprovalHandler,
          approvalMemory: toolApprovalMemory,
          conversationId: conversationId,
          cancellationToken: cancellationToken,
        ),
    ]);
  }

  Future<McpToolManager?> _loadToolManager() {
    if (_disposed) return Future.value(null);

    final existing = _toolManagerLoad;
    if (existing != null) return existing;

    final future = _loadToolManagerInternal();
    _toolManagerLoad = future;
    future.then<void>(
      (_) {
        if (identical(_toolManagerLoad, future)) {
          _toolManagerLoad = null;
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_toolManagerLoad, future)) {
          _toolManagerLoad = null;
        }
      },
    );
    return future;
  }

  Future<McpToolManager?> _loadToolManagerInternal() async {
    final servers = (await _settingsService.getMcpServers())
        .where((server) => server.enabled)
        .toList();
    if (_disposed) return null;

    if (servers.isEmpty) {
      final previous = _toolManager;
      _toolManager = null;
      _toolManagerSignature = null;
      _lastToolRefresh = null;
      await previous?.dispose();
      return null;
    }

    final signature = jsonEncode(
      servers.map((server) => server.toJson()).toList(),
    );
    final now = DateTime.now();

    if (_toolManager != null && _toolManagerSignature == signature) {
      final manager = _toolManager!;
      final shouldRetry = manager.tools.isEmpty || manager.errors.isNotEmpty;
      final due =
          _lastToolRefresh == null ||
          now.difference(_lastToolRefresh!) >= toolRefreshInterval;

      if (!shouldRetry || !due) {
        return manager;
      }

      await manager.refresh();
      _lastToolRefresh = DateTime.now();
      if (_disposed) {
        await manager.dispose();
        _toolManager = null;
        _toolManagerSignature = null;
        return null;
      }
      return manager;
    }

    final previousManager = _toolManager;
    final appVersion = _cachedAppVersion ??=
        await _versionService.getAppVersion();
    if (_disposed) return null;
    final clientVersion = appVersion.isNotEmpty
        ? appVersion
        : McpClient.defaultClientVersion;
    final manager =
        _toolManagerFactory?.call(servers) ??
        McpToolManager(
          servers: servers,
          connectionFactory: (config) => McpClient(
            config: config,
            clientVersion: clientVersion,
          ),
          timeout: const Duration(seconds: 8),
        );
    try {
      await manager.refresh();
    } catch (_) {
      await manager.dispose();
      rethrow;
    }
    _lastToolRefresh = DateTime.now();

    if (_disposed) {
      await manager.dispose();
      return null;
    }

    _toolManager = manager;
    _toolManagerSignature = signature;
    if (previousManager != null && !identical(previousManager, manager)) {
      unawaited(previousManager.dispose().catchError((Object _) {}));
    }
    return manager;
  }

  /// 释放 MCP 连接。
  Future<void> dispose() async {
    _disposed = true;
    _toolManagerLoad = null;
    await _toolManager?.dispose();
    _toolManager = null;
    _toolManagerSignature = null;
    _lastToolRefresh = null;
  }

  /*
   * 构建完整的系统提示词
   *
   * 按“基础规则 → 自定义提示 → 角色卡前世界书 → 角色预设 →
   * 角色卡后世界书”的顺序拼接。角色预设位于世界书之间，因此可以覆盖
   * 全局身份与文风，同时保留写作前资料与补充设定。
   */
  Future<String> _buildSystemPrompt(
    String presetSystemPrompt,
    AppLocalizations l10n, {
    String worldInfoBlock = '',
    String beforePresetWorldInfoBlock = '',
    String afterPresetWorldInfoBlock = '',
    String skillsCatalogBlock = '',
    String globalMemoryBlock = '',
    String memoryBlock = '',
    bool memoryNoteEnabled = false,
    bool memoryRecallEnabled = false,
    bool globalMemoryEnabled = false,
    bool crossChatRecallEnabled = false,
  }) async {
    final customSystemPrompt = await _settingsService.getCustomSystemPrompt();

    // 使用本地化的基础系统提示词，并追加默认回复语言规则。
    final languageRule = _buildReplyLanguageRule(l10n);
    final baseSystemPrompt = '${l10n.baseSystemPrompt}\n$languageRule';

    final stablePrefix = composeSystemPrompt(
      basePrompt: baseSystemPrompt,
      customPrompt: customSystemPrompt,
      beforePresetPrompt: beforePresetWorldInfoBlock,
      presetPrompt: presetSystemPrompt,
      afterPresetPrompt: afterPresetWorldInfoBlock,
      skillsCatalogBlock: skillsCatalogBlock,
      noteInstruction: memoryNoteEnabled ? l10n.memoryNoteInstruction : '',
      recallInstruction: memoryRecallEnabled
          ? l10n.memoryRecallInstruction
          : '',
      globalMemoryInstruction: globalMemoryEnabled
          ? l10n.globalMemoryInstruction
          : '',
      crossChatRecallInstruction: crossChatRecallEnabled
          ? l10n.crossChatRecallInstruction
          : '',
    );

    // 记忆放最后：更靠近对话、演变状态压过静态人设，并保留稳定前缀缓存。
    final fullSystemPrompt = composeSystemPrompt(
      basePrompt: stablePrefix,
      customPrompt: '',
      presetPrompt: '',
      worldInfoBlock: worldInfoBlock,
      globalMemoryBlock: globalMemoryBlock,
      memoryBlock: memoryBlock,
    );

    if (kDebugMode) {
      // 记忆会按轮变化；这里只对稳定前缀做哈希，用于观察缓存是否被污染。
      debugPrint(
        'System prompt prefix sha256: '
        '${sha256.convert(utf8.encode(stablePrefix))}',
      );
    }
    return fullSystemPrompt;
  }

  @visibleForTesting
  Future<String> buildSystemPromptForTest(
    String presetSystemPrompt,
    AppLocalizations l10n, {
    String worldInfoBlock = '',
    String beforePresetWorldInfoBlock = '',
    String afterPresetWorldInfoBlock = '',
    String skillsCatalogBlock = '',
    String globalMemoryBlock = '',
    String memoryBlock = '',
    bool memoryNoteEnabled = false,
    bool memoryRecallEnabled = false,
    bool globalMemoryEnabled = false,
    bool crossChatRecallEnabled = false,
  }) {
    return _buildSystemPrompt(
      presetSystemPrompt,
      l10n,
      worldInfoBlock: worldInfoBlock,
      beforePresetWorldInfoBlock: beforePresetWorldInfoBlock,
      afterPresetWorldInfoBlock: afterPresetWorldInfoBlock,
      skillsCatalogBlock: skillsCatalogBlock,
      globalMemoryBlock: globalMemoryBlock,
      memoryBlock: memoryBlock,
      memoryNoteEnabled: memoryNoteEnabled,
      memoryRecallEnabled: memoryRecallEnabled,
      globalMemoryEnabled: globalMemoryEnabled,
      crossChatRecallEnabled: crossChatRecallEnabled,
    );
  }

  String _buildReplyLanguageRule(AppLocalizations l10n) {
    final languageName = switch (l10n.localeName) {
      'zh' => l10n.languageNameZh,
      'en' => l10n.languageNameEn,
      'ja' => l10n.languageNameJa,
      'ko' => l10n.languageNameKo,
      'de' => l10n.languageNameDe,
      'es' => l10n.languageNameEs,
      'fr' => l10n.languageNameFr,
      'pt' => l10n.languageNamePt,
      'ru' => l10n.languageNameRu,
      'ar' => l10n.languageNameAr,
      'lzh' => l10n.languageNameLzh,
      _ => l10n.languageNameZh,
    };
    return l10n.baseSystemPromptLanguageRule(languageName);
  }

  Future<ActivePlatformConfig> _getVerifiedPlatformConfig(
    AppLocalizations l10n, {
    String? platformId,
    String? model,
  }) async {
    final config = await _settingsService.resolvePlatformConfig(
      platformId: platformId,
      model: model,
    );
    if (config.apiKey.isEmpty &&
        config.apiType != 'lmstudio' &&
        config.apiType != 'other') {
      throw Exception(l10n.configureApiKeyFirst);
    }
    return config;
  }

  ToolChatService _createToolChatService(AIToolExecutor executor) {
    final hasComputerUse = executor.tools.any(
      (tool) => tool.name == BuiltInComputerUseTool.toolName,
    );
    return _toolChatServiceFactory?.call(executor) ??
        ToolChatService(
          executor: executor,
          maxIterations: hasComputerUse ? 16 : 5,
        );
  }

  /// 发送消息到AI模型（同步聚合方式，走统一协议层）
  Future<Map<String, dynamic>> sendMessage(
    String message,
    List<Message> chatHistory, {
    List<Attachment> attachments = const [],
    bool thinkingMode = false,
    String presetSystemPrompt = '',
    String worldInfoBlock = '',
    String beforePresetWorldInfoBlock = '',
    String afterPresetWorldInfoBlock = '',
    List<WorldInfoDepthBlock> atDepthWorldInfo = const [],
    String memoryBlock = '',
    String? platformId,
    String? model,
    required AppLocalizations l10n,
  }) async {
    final config = await _getVerifiedPlatformConfig(
      l10n,
      platformId: platformId,
      model: model,
    );
    final temperature = await _settingsService.getTemperature();
    final maxTokens = await _settingsService.getMaxTokens();
    final enableHistory = await _settingsService.getEnableHistory();
    final historyContextLength = await _settingsService
        .getHistoryContextLength();
    final systemPrompt = await _buildSystemPrompt(
      presetSystemPrompt,
      l10n,
      worldInfoBlock: worldInfoBlock,
      beforePresetWorldInfoBlock: beforePresetWorldInfoBlock,
      afterPresetWorldInfoBlock: afterPresetWorldInfoBlock,
      memoryBlock: memoryBlock,
    );
    final addTimeToPrompt = await _settingsService.getAddTimeToPrompt();
    final preparedHistory = _prepareHistoryWithAtDepthWorldInfo(
      chatHistory: chatHistory,
      enableHistory: enableHistory,
      historyContextLength: historyContextLength,
      atDepthWorldInfo: atDepthWorldInfo,
      notice: l10n.worldInfoInjectionNotice,
    );

    final messageWithTime = addTimeToPrompt
        ? '$message\n\n${l10n.currentTime}${TimeUtils.now()}'
        : message;

    try {
      final encoded = await _attachmentEncoder.encode(
        message: messageWithTime,
        attachments: attachments,
        l10n: l10n,
        useTextAttachmentTool: false,
      );
      final service = _createToolChatService(CompositeToolExecutor(const []));
      return await service.runToCompletion(
        config: config,
        message: encoded.text,
        userParts: encoded.parts,
        history: preparedHistory.history,
        systemPrompt: systemPrompt,
        temperature: temperature,
        maxTokens: maxTokens,
        thinkingMode: thinkingMode,
        enableHistory: preparedHistory.enableHistory,
        historyContextLength: preparedHistory.historyContextLength,
      );
    } catch (e) {
      throw _handleError(e, l10n);
    }
  }

  /// 生成一次记忆更新结果。
  ///
  /// 待总结的消息块由调用方序列化进 [userPrompt]，enableHistory 故意关闭，
  /// 避免被 historyContextLength 二次截断。
  Future<String> generateMemoryUpdate({
    required String systemPrompt,
    required String userPrompt,
    String? platformId,
    String? model,
    required AppLocalizations l10n,
  }) async {
    final config = await _getVerifiedPlatformConfig(
      l10n,
      platformId: platformId,
      model: model,
    );
    try {
      final service = _createToolChatService(CompositeToolExecutor(const []));
      final response = await service.runToCompletion(
        config: config,
        message: userPrompt,
        history: const [],
        systemPrompt: systemPrompt,
        temperature: MemoryPolicy.updateTemperature,
        maxTokens: MemoryPolicy.maxUpdateTokens,
        thinkingMode: false,
        enableHistory: false,
        historyContextLength: 0,
      );
      return (response['content'] as String? ?? '').trim();
    } catch (e) {
      throw _handleError(e, l10n);
    }
  }

  /// 发送消息到AI模型（流式方式）
  ///
  /// 所有 13 个平台统一走 [ToolChatService] -> [AgentRunner] -> 协议层 Provider，
  /// 同时支持多模态附件（图片/PDF/音视频）与内置/MCP 工具在同一轮内协同工作。
  Stream<Map<String, dynamic>> sendMessageStreaming(
    String message,
    List<Message> chatHistory, {
    List<Attachment> attachments = const [],
    bool thinkingMode = false,
    String presetSystemPrompt = '',
    String worldInfoBlock = '',
    String beforePresetWorldInfoBlock = '',
    String afterPresetWorldInfoBlock = '',
    List<WorldInfoDepthBlock> atDepthWorldInfo = const [],
    String globalMemoryBlock = '',
    String memoryBlock = '',
    MemoryNoteSink? memoryNoteSink,
    MemoryRecallHandler? memoryRecallHandler,
    GlobalMemorySaveHandler? globalMemorySaveHandler,
    GlobalMemoryForgetHandler? globalMemoryForgetHandler,
    CrossChatRecallHandler? crossChatRecallHandler,
    ShellApprovalCallback? shellApprovalHandler,
    ComputerUseApprovalCallback? computerUseApprovalHandler,
    McpApprovalCallback? mcpApprovalHandler,
    ConversationToolApprovalMemory? toolApprovalMemory,
    String? conversationId,
    ShellEnvironment? shellEnvironment,
    ComputerUseEnvironment? computerUseEnvironment,
    ComputerUseDriver? computerUseDriver,
    CancellationToken? cancellationToken,
    String? platformId,
    String? model,
    required AppLocalizations l10n,
  }) async* {
    final config = await _getVerifiedPlatformConfig(
      l10n,
      platformId: platformId,
      model: model,
    );
    final temperature = await _settingsService.getTemperature();
    final maxTokens = await _settingsService.getMaxTokens();
    final enableHistory = await _settingsService.getEnableHistory();
    final historyContextLength = await _settingsService
        .getHistoryContextLength();
    final supportsTools = AIProviderFactory.supportsTools(config.apiType);
    final enabledSkills = supportsTools
        ? await _skillService.getEnabledSkills()
        : const <AgentSkill>[];
    final skillsCatalogBlock = SkillService.formatSkillsCatalog(enabledSkills);
    final systemPrompt = await _buildSystemPrompt(
      presetSystemPrompt,
      l10n,
      worldInfoBlock: worldInfoBlock,
      beforePresetWorldInfoBlock: beforePresetWorldInfoBlock,
      afterPresetWorldInfoBlock: afterPresetWorldInfoBlock,
      skillsCatalogBlock: skillsCatalogBlock,
      globalMemoryBlock: globalMemoryBlock,
      memoryBlock: memoryBlock,
      memoryNoteEnabled: memoryNoteSink != null,
      memoryRecallEnabled: memoryRecallHandler != null,
      globalMemoryEnabled:
          globalMemorySaveHandler != null && globalMemoryForgetHandler != null,
      crossChatRecallEnabled: crossChatRecallHandler != null,
    );
    final addTimeToPrompt = await _settingsService.getAddTimeToPrompt();
    final preparedHistory = _prepareHistoryWithAtDepthWorldInfo(
      chatHistory: chatHistory,
      enableHistory: enableHistory,
      historyContextLength: historyContextLength,
      atDepthWorldInfo: atDepthWorldInfo,
      notice: l10n.worldInfoInjectionNotice,
    );

    final effectiveCancelToken = cancellationToken ?? CancellationToken();
    LocalWebSearchClient? webSearchClient;
    try {
      final encoded = await _attachmentEncoder.encode(
        message: message,
        attachments: attachments,
        l10n: l10n,
        useTextAttachmentTool: supportsTools,
      );

      final imageModeration = await _settingsService.getImageModeration();

      AIToolExecutor executor = CompositeToolExecutor(const []);
      if (supportsTools) {
        final servers = await _settingsService.getMcpServers();
        if (servers.any((server) => server.enabled)) {
          yield {'type': 'tool_status', 'message': l10n.mcpDiscoveringTools};
        }

        final manager = await raceWithCancellation(
          _loadToolManager(),
          effectiveCancelToken,
        );
        if (manager != null && manager.errors.isNotEmpty) {
          yield {
            'type': 'tool_status',
            'message': l10n.mcpPartialConnectionFailure(
              manager.errors.values.join('; '),
            ),
          };
        } else if (manager != null && manager.tools.isEmpty) {
          yield {'type': 'tool_status', 'message': l10n.mcpNoAvailableTools};
        }

        final calculatorEnabled = await _settingsService
            .getBuiltinCalculatorEnabled();
        final textToolsEnabled = await _settingsService
            .getBuiltinTextToolsEnabled();
        final dateMathEnabled = await _settingsService
            .getBuiltinDateMathEnabled();
        final unitConvertEnabled = await _settingsService
            .getBuiltinUnitConvertEnabled();
        final currencyConvertEnabled = await _settingsService
            .getBuiltinCurrencyConvertEnabled();
        final locationEnabled = await _settingsService
            .getBuiltinLocationEnabled();
        final weatherEnabled = await _settingsService
            .getBuiltinWeatherEnabled();
        final lunarCalendarEnabled = await _settingsService
            .getBuiltinLunarCalendarEnabled();
        final userProfileEnabled = await _settingsService
            .getBuiltinUserProfileEnabled();
        final webSearchEnabled = await _settingsService
            .getBuiltinWebSearchEnabled();
        final shellEnabled = await _settingsService.getBuiltinShellEnabled();
        final computerUseEnabled = await _settingsService
            .getBuiltinComputerUseEnabled();
        final imageGenEnabled = await _settingsService
            .getBuiltinImageGenerationEnabled();
        if (webSearchEnabled) {
          final webSearchConfig = await _settingsService.getWebSearchConfig();
          webSearchClient = LocalWebSearchClient(config: webSearchConfig);
        }

        ImageGenerationTarget? imageGenTarget;
        final imageReferenceParts = <AIMediaPart>[
          for (final part in encoded.parts)
            if (part is AIMediaPart &&
                part.mediaType == AIMediaType.image &&
                part.base64Data.isNotEmpty)
              part,
        ];
        if (imageGenEnabled && !isKnownImageGenerationModel(config.model)) {
          final allPlatforms = await _settingsService.getPlatforms();
          final prefPlatformId = await _settingsService
              .getImageGenerationPlatformId();
          final prefModel = await _settingsService.getImageGenerationModel();
          final comfyUiConfig = await _settingsService.getComfyUiConfig();
          imageGenTarget = resolveImageGenerationTarget(
            activeConfig: config,
            allPlatforms: allPlatforms,
            preferredPlatformId: prefPlatformId,
            preferredModel: prefModel,
            comfyUiConfig: comfyUiConfig,
          );
        }

        executor = buildToolExecutor(
          timeEnabled: addTimeToPrompt,
          calculatorEnabled: calculatorEnabled,
          textToolsEnabled: textToolsEnabled,
          dateMathEnabled: dateMathEnabled,
          unitConvertEnabled: unitConvertEnabled,
          currencyConvertEnabled: currencyConvertEnabled,
          locationEnabled: locationEnabled,
          weatherEnabled: weatherEnabled,
          lunarCalendarEnabled: lunarCalendarEnabled,
          userProfileEnabled: userProfileEnabled,
          webSearchEnabled: webSearchEnabled,
          webSearchClient: webSearchClient,
          shellEnabled: shellEnabled,
          shellEnvironment: shellEnvironment,
          shellApprovalHandler: shellApprovalHandler,
          computerUseEnabled: computerUseEnabled,
          computerUseEnvironment: computerUseEnvironment,
          computerUseApprovalHandler: computerUseApprovalHandler,
          computerUseDriver: computerUseDriver,
          imageGenerationTarget: imageGenTarget,
          imageReferenceParts: imageReferenceParts,
          imageModeration: imageModeration,
          mcpApprovalHandler: mcpApprovalHandler,
          toolApprovalMemory: toolApprovalMemory,
          conversationId: conversationId,
          cancellationToken: effectiveCancelToken,
          attachmentContext: encoded.textToolContext,
          enabledSkills: enabledSkills,
          manager: manager,
          memoryNoteSink: memoryNoteSink,
          memoryRecallHandler: memoryRecallHandler,
          globalMemorySaveHandler: globalMemorySaveHandler,
          globalMemoryForgetHandler: globalMemoryForgetHandler,
          crossChatRecallHandler: crossChatRecallHandler,
        );
      }

      // 启用了时间注入但当前未挂载时间工具时，将当前时间附在用户文本末尾。
      final hasTimeTool = executor.tools.any(
        (tool) => tool.name == 'builtin__get_time',
      );
      var finalText = encoded.text;
      var finalParts = encoded.parts;
      if (addTimeToPrompt && !hasTimeTool) {
        final timeLine = '${l10n.currentTime}${TimeUtils.now()}';
        finalText = finalText.isEmpty ? timeLine : '$finalText\n\n$timeLine';
        if (finalParts.isNotEmpty) {
          finalParts = [
            ...finalParts,
            AITextPart(timeLine),
          ];
        }
      }

      final toolService = _createToolChatService(executor);
      await for (final event in toolService.run(
        config: config,
        message: finalText,
        userParts: finalParts,
        history: preparedHistory.history,
        systemPrompt: systemPrompt,
        temperature: temperature,
        maxTokens: maxTokens,
        thinkingMode: thinkingMode,
        enableHistory: preparedHistory.enableHistory,
        historyContextLength: preparedHistory.historyContextLength,
        imageModeration: imageModeration,
        cancellationToken: effectiveCancelToken,
      )) {
        yield event;
      }
    } catch (e) {
      throw _handleError(e, l10n);
    } finally {
      webSearchClient?.close();
    }
  }

  /// 生成对话标题（走统一协议层）
  Future<String> generateConversationTitle(
    List<Message> messages, {
    String? platformId,
    String? model,
    required AppLocalizations l10n,
  }) async {
    final config = await _getVerifiedPlatformConfig(
      l10n,
      platformId: platformId,
      model: model,
    );

    final summaryMessages = messages.take(6).toList();
    final conversationSummary = summaryMessages
        .map((msg) {
          final role = msg.isUser ? l10n.providerUser : l10n.providerAi;
          return '$role: ${msg.content.trim()}';
        })
        .join('\n');

    try {
      final service = _createToolChatService(CompositeToolExecutor(const []));
      final response = await service.runToCompletion(
        config: config,
        message: l10n.providerTitleGenUserPrompt(conversationSummary),
        history: const [],
        systemPrompt: l10n.providerTitleGenSystemPrompt,
        temperature: 0.3,
        /*
         * 强制思考模型（Gemini 4 / Grok 4.7 / Claude 5 / Kimi K3 / GLM 5.4 / MiniMax M3）
         * 的输出上限包含内部推理 token，给足余量避免标题被思考耗尽。
         */
        maxTokens: config.apiType == 'gemini' ? 512 : 256,
        thinkingMode: false,
        enableHistory: false,
        historyContextLength: 0,
      );

      var title = (response['content'] as String? ?? '').trim();
      if (title.startsWith('"') ||
          title.startsWith("'") ||
          title.startsWith('|')) {
        title = title.substring(1);
      }
      if (title.endsWith('"') || title.endsWith("'") || title.endsWith('|')) {
        title = title.substring(0, title.length - 1);
      }
      if (title.length > 20) {
        title = '${title.substring(0, 20)}...';
      }
      return title;
    } catch (e) {
      throw _handleError(e, l10n);
    }
  }

  // 在 historyContextLength 截断之后再注入 at_depth 世界书，既不挤占真实历史窗口，
  // 也能在关闭历史上下文时正常注入世界书条目，同时保持 ToolChatService.run 签名不变。
  static ({
    List<Message> history,
    bool enableHistory,
    int historyContextLength,
  })
  _prepareHistoryWithAtDepthWorldInfo({
    required List<Message> chatHistory,
    required bool enableHistory,
    required int historyContextLength,
    required List<WorldInfoDepthBlock> atDepthWorldInfo,
    required String notice,
  }) {
    if (atDepthWorldInfo.isEmpty) {
      return (
        history: chatHistory,
        enableHistory: enableHistory,
        historyContextLength: historyContextLength,
      );
    }

    var recent = const <Message>[];
    if (enableHistory) {
      final filtered = chatHistory
          .where(
            (msg) =>
                msg.status != MessageStatus.error &&
                msg.content.trim().isNotEmpty,
          )
          .toList();
      final maxMessages = historyContextLength * 2;
      recent = maxMessages <= 0
          ? const <Message>[]
          : filtered.length > maxMessages
          ? filtered.sublist(filtered.length - maxMessages)
          : filtered;
    }

    final injected = injectWorldInfoAtDepth(
      recent,
      atDepthWorldInfo,
      notice: notice,
    );
    return (
      history: injected,
      enableHistory: injected.isNotEmpty,
      historyContextLength: injected.length,
    );
  }

  // 统一错误处理：将底层协议异常与网络错误转换为本地化提示。
  Exception _handleError(dynamic e, AppLocalizations l10n) {
    if (e is AIError) {
      switch (e.type) {
        case AIErrorType.authentication:
          return Exception(l10n.configureApiKeyFirst);
        case AIErrorType.timeout:
          return Exception(l10n.requestTimeout(e.message));
        case AIErrorType.network:
          return Exception(l10n.networkConnectionFailed(e.message));
        case AIErrorType.rateLimit:
        case AIErrorType.server:
          return Exception(
            l10n.providerApiError(
              e.message,
              e.statusCode ?? (e.type == AIErrorType.rateLimit ? 429 : 500),
            ),
          );
        case AIErrorType.invalidResponse:
          if (e.statusCode != null) {
            return Exception(l10n.providerApiError(e.message, e.statusCode!));
          }
          final detail = e.message.trim();
          return Exception(
            detail.isNotEmpty
                ? '${l10n.providerInvalidResponseFormat}: $detail'
                : l10n.providerInvalidResponseFormat,
          );
        case AIErrorType.unsupported:
        case AIErrorType.cancelled:
          return Exception(e.message);
      }
    }

    if (e.toString().contains('API错误: ') ||
        e.toString().contains('API Error: ') ||
        e.toString().contains('Gemini API错误: ') ||
        e.toString().contains('Gemini API Error: ')) {
      return e is Exception ? e : Exception(e.toString());
    }

    final errorMsg = e.toString();
    if (errorMsg.contains('timeout') || errorMsg.contains('Timeout')) {
      return Exception(l10n.requestTimeout(e.toString()));
    } else if (errorMsg.contains('socket') || errorMsg.contains('Socket')) {
      return Exception(l10n.networkConnectionFailed(e.toString()));
    } else if (errorMsg.contains('handshake') ||
        errorMsg.contains('TLS') ||
        errorMsg.contains('SSL')) {
      return Exception(l10n.securityConnectionFailed(e.toString()));
    } else if (errorMsg.contains('Connection') ||
        errorMsg.contains('connection')) {
      return Exception(l10n.connectionError(e.toString()));
    } else if (errorMsg.contains('Http') || errorMsg.contains('http')) {
      return Exception(l10n.httpProtocolError(e.toString()));
    } else if (e is Exception) {
      return e;
    } else {
      return Exception(l10n.networkCommunicationFailed(e.toString()));
    }
  }
}

/// 把 [AIService] 适配成 [MemoryService] 需要的最小客户端。
class AIServiceMemoryUpdateClient implements MemoryUpdateClient {
  AIServiceMemoryUpdateClient(
    this._aiService,
    this._l10n, {
    this.platformId,
    this.model,
  });

  final AIService _aiService;
  final AppLocalizations _l10n;
  final String? platformId;
  final String? model;

  @override
  Future<String> generateMemoryUpdate({
    required String systemPrompt,
    required String userPrompt,
  }) {
    return _aiService.generateMemoryUpdate(
      systemPrompt: systemPrompt,
      userPrompt: userPrompt,
      platformId: platformId,
      model: model,
      l10n: _l10n,
    );
  }
}
