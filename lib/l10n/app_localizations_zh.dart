// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '流光';

  @override
  String get appSubtitle => '对话，与独属于你的AI一起';

  @override
  String get chat => '对话';

  @override
  String get settings => '设置';

  @override
  String get about => '关于';

  @override
  String get conversations => '对话记录';

  @override
  String get newConversation => '新对话';

  @override
  String get noConversations => '暂无对话记录';

  @override
  String get searchConversations => '搜索对话';

  @override
  String get searchNoResults => '没有找到匹配的对话';

  @override
  String get searchMessages => '搜索消息';

  @override
  String get messageSearchHint => '输入关键词搜索当前对话';

  @override
  String get messageSearchNoResults => '没有找到匹配的消息';

  @override
  String get createNewConversation => '创建新对话';

  @override
  String get aiAssistant => 'AI 助手';

  @override
  String get startChatting => '开始与AI对话吧！';

  @override
  String get pleaseConfigureAPI => '请先配置API设置才能开始对话';

  @override
  String get settingsButton => '设置';

  @override
  String get needConfiguration => '需要配置';

  @override
  String get configureAPIPrompt => '请先在设置中配置API端点和密钥';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确定';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get ok => '确定';

  @override
  String get goToSettings => '去设置';

  @override
  String get clearConversation => '清除当前对话';

  @override
  String get clearConversationConfirm => '确定要清除当前对话的所有消息吗？';

  @override
  String get deleteConversation => '删除对话';

  @override
  String deleteConversationConfirm(String title) {
    return '确定要删除对话\"$title\"吗？此操作无法撤销。';
  }

  @override
  String get editConversationTitle => '编辑对话标题';

  @override
  String get enterConversationTitle => '输入对话标题';

  @override
  String get saveSuccess => '保存成功';

  @override
  String get settingsSaved => '设置已保存';

  @override
  String get saveFailed => '保存失败';

  @override
  String saveError(String error) {
    return '保存设置时出错: $error';
  }

  @override
  String get resetSettings => '重置设置';

  @override
  String get resetSettingsConfirm => '确定要恢复默认设置吗？这将清除所有当前配置。';

  @override
  String get exportSettings => '导出设置';

  @override
  String get exportSuccess => '导出成功';

  @override
  String exportLocation(String location, String path) {
    return '设置已成功导出到$location：\n$path';
  }

  @override
  String get exportSaved => '已保存到你选择的位置';

  @override
  String get exportFailed => '导出失败';

  @override
  String exportError(String error) {
    return '导出设置时出错: $error\n\n请确保应用有存储权限，并检查存储空间是否充足。';
  }

  @override
  String get importConversation => '导入对话';

  @override
  String get conversationImportSuccess => '对话已导入。';

  @override
  String get conversationImportFailed => '导入对话失败';

  @override
  String get conversationImportInvalid => '不是有效的 LumenFlow 对话包。';

  @override
  String get importSettings => '导入设置';

  @override
  String get importSettingsConfirm => '这将覆盖当前设置，确定要导入吗？';

  @override
  String get importSuccess => '导入成功';

  @override
  String get settingsImported => '设置已成功导入。';

  @override
  String get exportFullBackup => '整库一键备份';

  @override
  String get exportFullBackupDesc => '打包全部对话、记忆、全局记忆、角色卡、附件、资料与设置（含 API Key）';

  @override
  String get importFullBackup => '从整库备份恢复';

  @override
  String get importFullBackupDesc => '从 .lumenflow 整库备份包还原全部本地数据';

  @override
  String get importFullBackupConfirm => '这将覆盖本地全部对话、记忆、全局记忆、自定义角色卡、附件与设置（API Key 将自动存入系统级加密存储）。确定要恢复吗？';

  @override
  String get fullBackupInProgress => '正在打包整库备份...';

  @override
  String get fullBackupRestoring => '正在恢复整库备份...';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return '已恢复 $conversations 条对话、$memories 条全局记忆及全部附件、角色卡与设置。建议重启应用以确保所有界面完全刷新。';
  }

  @override
  String get importFailed => '导入失败';

  @override
  String importError(String error) {
    return '导入设置时出错: $error';
  }

  @override
  String get error => '错误';

  @override
  String get responseInterrupted => '响应中断，应用可能意外退出';

  @override
  String get yesterday => '昨天';

  @override
  String daysAgo(int days) {
    return '$days天前';
  }

  @override
  String get editTitle => '编辑标题';

  @override
  String get pinConversation => '置顶';

  @override
  String get unpinConversation => '取消置顶';

  @override
  String get deleteConversation2 => '删除对话';

  @override
  String get userInfo => '用户信息';

  @override
  String get userProfile => '个人资料';

  @override
  String get userProfileDesc => '设置头像和用户名';

  @override
  String get basicSettings => '基础设置';

  @override
  String get apiType => 'API格式';

  @override
  String get openaiApi => 'OpenAI API';

  @override
  String get geminiApi => 'Gemini API';

  @override
  String get deepseekApi => 'DeepSeek API';

  @override
  String get claudeApi => 'Claude API';

  @override
  String get siliconflowApi => 'SiliconFlow API';

  @override
  String get minimaxApi => 'MiniMax API';

  @override
  String get zhipuApi => 'ZhipuAI API';

  @override
  String get kimiApi => 'Kimi API';

  @override
  String get lmsApi => 'LM-Studio API';

  @override
  String get grokApi => 'Grok API';

  @override
  String get openrouterApi => 'OpenRouter API';

  @override
  String get otherApi => 'Other API';

  @override
  String get mimoApi => 'XiaoMi MiMo API';

  @override
  String get apiTypeDesc => '选择AI服务提供商';

  @override
  String get apiEndpoint => 'API端点';

  @override
  String get apiEndpointPlaceholder => '输入API端点URL';

  @override
  String get apiEndpointDesc => '例如: https://api.openai.com/v1';

  @override
  String get apiKey => 'API密钥';

  @override
  String get apiKeyPlaceholder => 'API密钥';

  @override
  String get apiKeyDesc => '从AI服务提供商获取的认证密钥';

  @override
  String get modelSettings => '模型设置';

  @override
  String get model => '模型';

  @override
  String get modelPlaceholder => '输入模型名称';

  @override
  String get modelDesc => '例如: gpt-6.1-sol, deepseek-flash';

  @override
  String get maxTokens => '最大Token数';

  @override
  String get maxTokensPlaceholder => '输入最大Token数';

  @override
  String get maxTokensDesc => '限制单次回复的长度，建议6000-10000';

  @override
  String get systemPrompt => 'System Prompt';

  @override
  String get systemPromptPlaceholder => '输入 System Prompt';

  @override
  String get systemPromptDesc => '例如：始终使用中文回答';

  @override
  String get temperature => '温度';

  @override
  String get temperatureDesc => '控制回复的随机性，0.0-2.0，数值越高回复越有创意';

  @override
  String get historyConversation => '历史对话';

  @override
  String get enableHistory => '启用历史对话';

  @override
  String get enableHistoryDesc => '开启后AI会记住之前的对话内容，提供更连贯的回复';

  @override
  String get historyRounds => '历史对话轮数';

  @override
  String get historyRoundsPlaceholder => '输入历史对话轮数';

  @override
  String get historyRoundsDesc => 'AI记住的历史对话轮数，建议20-60轮，过多可能超出Token限制';

  @override
  String get memoryCompression => '记忆压缩';

  @override
  String get memoryCompressionDesc => '自动整理长对话的前情、约定和被否方案；只保存在本机';

  @override
  String get memoryCompressing => '正在整理记忆…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return '正在整理记忆 $current/$total…';
  }

  @override
  String get memoryCompressionFailed => '记忆整理失败，本次使用已有记忆';

  @override
  String get viewMemory => '查看记忆';

  @override
  String get memoryViewerTitle => '对话记忆';

  @override
  String get memoryViewerRoleplayTitle => '角色记忆';

  @override
  String get memoryViewerEmptyTitle => '还没有记忆';

  @override
  String get memoryViewerEmptyDesc => '长对话超过原文窗口后，AI 会自动整理前情、约定和被否方案。';

  @override
  String get memoryViewerSummary => '前情';

  @override
  String get memoryViewerEmotionalState => '当前关系与情绪';

  @override
  String get memoryViewerFacts => '必须记住的约定与事实';

  @override
  String get memoryViewerSupersededFacts => '已废止的约定';

  @override
  String get memoryViewerRejected => '已否决的方案';

  @override
  String get memoryViewerReopened => '重新讨论中';

  @override
  String memoryViewerUpdatedAt(String time) {
    return '更新于 $time';
  }

  @override
  String get memoryViewerLocalOnly => '记忆只保存在本机，随对话自动更新。';

  @override
  String get memoryViewerPendingNotes => '待合并便签';

  @override
  String get memoryKindAgreement => '约定';

  @override
  String get memoryKindFact => '事实';

  @override
  String get memoryKindDecision => '决定';

  @override
  String get memoryKindEmotion => '情绪';

  @override
  String get memoryKindRejected => '被否';

  @override
  String get memoryKindRule => '规则';

  @override
  String get memoryViewerRoleplayMood => '心情';

  @override
  String get memoryViewerRoleplayRelationship => '关系阶段';

  @override
  String get memoryViewerRoleplayScene => '当前场景';

  @override
  String get memoryViewerRoleplayCharacterState => '角色状态';

  @override
  String get memoryViewerRoleplayStoryTime => '故事时间';

  @override
  String get memoryViewerRoleplayIntimacy => '亲密度';

  @override
  String get memoryViewerRoleplayNewMemories => '本次新增记忆';

  @override
  String get memoryViewerRoleplayUnresolved => '未完成的事';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages 条消息 · 约 $minutes 分钟';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => '继续对话后，这里会整理出心情、关系、场景、角色状态和未完成的事。';

  @override
  String get memoryTools => '记忆工具';

  @override
  String get memoryToolsAuto => '自动';

  @override
  String get memoryNoteToolName => '记忆便签';

  @override
  String get memoryNoteToolDesc => '对话中主动记录约定、事实、情绪转折或被否方案；下次维护时合并进记忆。';

  @override
  String get memoryRecallToolName => '记忆检索';

  @override
  String get memoryRecallToolDesc => '按关键词检索原文窗口之外的旧消息和完整记忆账本；旧消息滑出窗口后可用。';

  @override
  String get memoryNoteToolCalling => '模型正在记录记忆…';

  @override
  String get memoryNoteToolDone => '记忆已记录';

  @override
  String get memoryRecallToolCalling => '模型正在检索旧记忆…';

  @override
  String get memoryRecallToolDone => '检索完成';

  @override
  String get conversationTitle => '对话标题';

  @override
  String get autoGenerateTitle => '自动生成标题';

  @override
  String get autoGenerateTitleDesc => '对话进行若干轮后，AI会根据内容自动生成标题';

  @override
  String get generateTiming => '生成时机';

  @override
  String get generateTimingDesc => '设置多少轮对话后自动生成标题';

  @override
  String get rounds => '轮';

  @override
  String get appearance => '应用外观';

  @override
  String get followSystem => '跟随系统设置';

  @override
  String get followSystemDesc => '自动跟随系统颜色模式';

  @override
  String get appColor => '应用颜色';

  @override
  String get lightMode => '浅色模式';

  @override
  String get darkMode => '暗色模式';

  @override
  String followSystemSetting(String mode) {
    return '跟随系统设置中（$mode）';
  }

  @override
  String get selectColorMode => '选择应用颜色模式';

  @override
  String get others => '其他';

  @override
  String get resetToDefault => '重置为默认设置';

  @override
  String get commonApiEndpoints => '常用 API 端点';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\n阿里云: https://dashscope.aliyuncs.com/api/v1\n\n请根据您使用的 AI 服务提供商填写相应的端点地址。';

  @override
  String get commonModels => '常用模型';

  @override
  String get commonModelsContent => 'OpenAI:\n• gpt-6.1-sol\n• gpt-6-astra\n\nDeepSeek:\n• deepseek-flash\n• deepseek-v4-pro\n\n请根据您的 API 端点选择相应的模型。';

  @override
  String get appInfo => '应用信息';

  @override
  String get version => '版本';

  @override
  String get buildDate => '构建日期';

  @override
  String get developer => '开发者';

  @override
  String get features => '功能特性';

  @override
  String get intelligentConversation => '智能对话';

  @override
  String get intelligentConversationDesc => '支持与多种AI模型进行自然语言对话';

  @override
  String get fileProcessing => '文件处理';

  @override
  String get fileProcessingDesc => '支持上传图片、文档等多种文件格式';

  @override
  String get historyRecords => '历史记录';

  @override
  String get historyRecordsDesc => '自动保存对话历史，支持上下文记忆';

  @override
  String get customSettings => '自定义设置';

  @override
  String get customSettingsDesc => '灵活配置API参数、主题和个性化选项';

  @override
  String get licenses => '开源许可';

  @override
  String get sponsor => '赞助';

  @override
  String get sponsorDesc => '如果觉得这个应用对你有帮助，欢迎扫码赞助支持开发';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => '本应用仅供学习和研究使用';

  @override
  String get copyrightTerms => '使用前请确保遵守相关API服务条款';

  @override
  String get profileSaved => '用户信息已保存';

  @override
  String saveProfileError(String error) {
    return '保存用户信息时出错: $error';
  }

  @override
  String get pickAvatarFailed => '选择头像失败';

  @override
  String get takePhotoFailed => '拍照失败';

  @override
  String get selectEmojiAvatar => '选择表情头像';

  @override
  String get selectAvatar => '选择头像';

  @override
  String get selectFromGallery => '从相册选择';

  @override
  String get takePhoto => '拍照';

  @override
  String get selectEmoji => '选择表情';

  @override
  String get tapToChangeAvatar => '点击更换头像';

  @override
  String get avatarFrame => '头像框';

  @override
  String get avatarFrameSubtitle => '选择头像装饰，全局即时生效';

  @override
  String get avatarFrameNone => '无';

  @override
  String get avatarFrameLiquidGlass => '液态棱镜';

  @override
  String get avatarFrameSakura => '樱花物语';

  @override
  String get avatarFrameCatEars => '软萌猫耳';

  @override
  String get avatarFrameButterfly => '幻蝶轻舞';

  @override
  String get username => '用户名';

  @override
  String get usernameHint => 'AI会使用这个名字来称呼你';

  @override
  String get enterYourUsername => '输入你的用户名';

  @override
  String get gender => '性别';

  @override
  String get genderHint => '选择您的性别';

  @override
  String get male => '男';

  @override
  String get female => '女';

  @override
  String get selectGender => '选择性别';

  @override
  String get aboutUserProfile => '关于用户信息';

  @override
  String get aboutUserProfileContent => '• 头像：可以选择照片或表情作为头像，会在聊天界面显示\n• 用户名：AI会在对话中使用这个名字称呼你\n• 所有信息仅存储在本地，不会上传到服务器';

  @override
  String get selectPresetRole => '选择预设角色';

  @override
  String get selectPresetRoleMessage => '选择一个预设角色来应用相应的系统提示词';

  @override
  String get closePresetMode => '关闭预设模式';

  @override
  String get continueAction => '继续';

  @override
  String get deepThinking => '深度思考';

  @override
  String get rolePlay => '角色扮演';

  @override
  String get language => '语言';

  @override
  String get interfaceLanguage => '界面语言';

  @override
  String get selectInterfaceLanguage => '选择应用界面语言';

  @override
  String get reasoningDone => '已思考';

  @override
  String get reasoningThinking => '正在思考';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return '正在思考 $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return '已思考 $duration';
  }

  @override
  String get durationLessThanOneSecond => '<1 秒';

  @override
  String durationSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String get toolCallsLabel => '工具调用';

  @override
  String get toolArguments => '参数';

  @override
  String get toolResult => '结果';

  @override
  String get toolCallRunning => '执行中…';

  @override
  String get toolResultEmpty => '（空结果）';

  @override
  String get toolResultShowMore => '展开全部';

  @override
  String get toolResultShowLess => '收起';

  @override
  String get toolNameGetTime => '获取时间';

  @override
  String get toolNameWebSearch => '网页搜索';

  @override
  String get toolNameWebFetch => '读取网页';

  @override
  String get toolNameReadAttachment => '读取附件';

  @override
  String get toolNameTextCompare => '文本对比';

  @override
  String get toolNameTextStats => '文本统计';

  @override
  String get toolNameSaveGlobalMemory => '保存全局记忆';

  @override
  String get toolNameForgetGlobalMemory => '遗忘全局记忆';

  @override
  String get toolNameRecallOtherChats => '跨对话回忆';

  @override
  String get toolNameLoadSkill => '加载技能';

  @override
  String get toolNameReadSkillResource => '读取技能文档';

  @override
  String get scrollToBottom => '回到底部';

  @override
  String get downloadDirectory => '下载目录';

  @override
  String get externalStorageDirectory => '外部存储目录';

  @override
  String get appDocumentsDirectory => '应用文档目录';

  @override
  String get imagePreview => '图片预览';

  @override
  String get unableToLoadImage => '无法加载图片';

  @override
  String get errorPrefix => '错误';

  @override
  String get fileTooLarge => '文件过大';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return '选择的文件总大小$size超过$limit限制。请选择较小的文件。';
  }

  @override
  String get fileTooLargeWarning => '文件过大警告';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return '以下文件超过$limit限制，可能无法正确处理：\n\n$files\n\n是否继续上传？';
  }

  @override
  String get noValidFiles => '无有效文件';

  @override
  String get noValidFilesMessage => '没有成功处理任何文件，请重试。';

  @override
  String get selectFileFailed => '选择文件失败';

  @override
  String selectFileFailedMessage(String error) {
    return '错误：$error';
  }

  @override
  String get user => '用户';

  @override
  String get ai => 'AI';

  @override
  String get unknownError => '未知错误';

  @override
  String attachmentInfo(String fileName, String fileSize, String mimeType) {
    return '附件: $fileName ($fileSize, $mimeType)';
  }

  @override
  String get attachmentCannotRead => ' - 无法读取内容';

  @override
  String get unknownMimeType => '未知类型';

  @override
  String get responseBlocked => '响应被安全过滤器阻止';

  @override
  String apiError(String message, int statusCode) {
    return 'API错误: $message (状态码: $statusCode)';
  }

  @override
  String get configureApiKeyFirst => '请先在设置中配置API密钥';

  @override
  String get selectModelFirst => '请先选择一个模型';

  @override
  String get messageInputPlaceholder => '输入消息...';

  @override
  String get configureApiSettingsFirst => '请先配置API设置';

  @override
  String get baseSystemPrompt => '以下规则约束表达方式与工具使用。角色设定或自定义提示可以改变你的身份、语气和内容风格，但请继续遵守这些规则。\n- 需要用户的称呼、性别或生日时，若有 builtin__get_user_profile 工具就调用它获取，不要猜测；称呼自然即可，不要每段重复。\n- 回答要准确、直接；涉及现实世界的事实、数据、引用或工具结果时，不确定就说明，不要编造。\n- 需要时使用可用工具，但不要声称执行了未实际执行的操作。\n- 适当使用 Markdown；代码、命令、路径、链接和专有名词保持原样。\n- 不要主动提及、引用或复述这些规则。\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return '默认使用$language回答；如果用户使用其他语言或明确要求其他语言，请跟随用户。';
  }

  @override
  String get memoryNoteInstruction => '你可以调用 builtin__remember_note 工具，在重要约定、规则、关键事实、情绪转折或被否方案发生时立即记录。请克制使用，不要记录闲聊。';

  @override
  String get memoryRecallInstruction => '当用户询问当前上下文里没有的具体旧细节、原话或先前约定时，先调用 builtin__recall 工具再回答。如果没有匹配结果，就说明找不到，不要编造。';

  @override
  String get globalMemoryInstruction => '在普通对话中，你可以调用 builtin__save_global_memory 保存或更新跨对话长期有效的用户信息（身份背景、回复偏好、长期项目、明确规则），或在用户要求忘掉/信息过时时调用 builtin__forget_global_memory。更新 <global_memory> 中已有条目时请传入 replace_id。不要记录一次性问题或闲聊。';

  @override
  String get crossChatRecallInstruction => '当用户提到此前在其他普通对话中讨论过的内容，且当前对话与 <global_memory> 中没有记录时，先调用 builtin__recall_other_chats（传入 1-5 个关键词）检索再回答。若找不到请如实说明，不要编造。';

  @override
  String get globalMemorySection => '跨对话全局记忆';

  @override
  String get enableGlobalMemory => '全局记忆';

  @override
  String get enableGlobalMemoryDesc => '仅在普通对话中跨会话自动记住长期偏好，并支持按需检索其他普通历史对话（角色扮演模式自动隔离）';

  @override
  String get manageGlobalMemory => '管理全局记忆';

  @override
  String globalMemoryCount(int count) {
    return '$count 条记忆';
  }

  @override
  String get globalMemoryTitle => '全局记忆';

  @override
  String get globalMemoryEmptyTitle => '暂无全局记忆';

  @override
  String get globalMemoryEmptyDesc => '在普通对话中分享长期偏好、项目背景或规则时，AI 会跨会话自动记住并去重整理；你也可以随时手动添加或编辑。';

  @override
  String get globalMemoryAdd => '添加记忆';

  @override
  String get globalMemoryEdit => '编辑记忆';

  @override
  String get globalMemoryContentPlaceholder => '输入希望 AI 跨对话长期记住的偏好、背景、项目或规则';

  @override
  String get globalMemoryCategoryLabel => '分类';

  @override
  String get globalMemoryCategoryAll => '全部';

  @override
  String get globalMemoryCategoryProfile => '身份背景';

  @override
  String get globalMemoryCategoryPreference => '偏好习惯';

  @override
  String get globalMemoryCategoryProject => '项目技术';

  @override
  String get globalMemoryCategoryConstraint => '规则约束';

  @override
  String get globalMemoryCategoryOther => '其他';

  @override
  String get globalMemorySourceManual => '手动';

  @override
  String get globalMemorySourceAuto => '自动';

  @override
  String get globalMemoryDeduplicate => 'AI 去重整理';

  @override
  String get globalMemoryDeduplicating => '正在去重整理...';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return '整理完成：合并更新 $updated 条，清理重复 $deleted 条';
  }

  @override
  String get globalMemoryDeduplicateNoChange => '所有全局记忆均已清晰独立，无需合并';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return '去重整理失败：$error';
  }

  @override
  String get globalMemoryClearAll => '清空全部记忆';

  @override
  String get globalMemoryClearConfirm => '确定要清空所有跨对话全局记忆吗？此操作不可撤销。';

  @override
  String get globalMemoryDeleteConfirm => '确定要删除这条全局记忆吗？';

  @override
  String get languageNameZh => '中文';

  @override
  String get languageNameEn => '英语';

  @override
  String get languageNameJa => '日语';

  @override
  String get languageNameKo => '韩语';

  @override
  String get languageNameEs => '西班牙语';

  @override
  String get languageNameLzh => '文言';

  @override
  String requestTimeout(String error) {
    return '请求超时：服务器响应时间过长，请检查网络连接或稍后重试。错误详情: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return '网络连接失败：无法连接到服务器，请检查网络连接。错误详情: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return '安全连接失败：SSL/TLS握手失败，请检查系统时间或网络设置。错误详情: $error';
  }

  @override
  String connectionError(String error) {
    return '连接错误：网络连接出现问题，请检查网络设置。错误详情: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'HTTP协议错误：请求处理失败，请稍后重试。错误详情: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return '网络通信失败: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return '文件 $fileName 不存在或已删除';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return '文件 $fileName ($fileSize) 过大，无法处理';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return '处理文件 $fileName 时出错: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return '文件: $fileName ($fileSize)\n内容:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return '附件: $fileName ($fileSize, $mimeType) - 无法读取内容';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return '附件: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return '附件总大小超过${limit}MB限制';
  }

  @override
  String get providerInvalidResponseFormat => 'API返回了无效的响应格式';

  @override
  String get providerMissingMessageField => 'API响应中缺少message字段';

  @override
  String providerInvalidResponseFormatWithCode(int statusCode) {
    return 'API错误: 无效的响应格式 (状态码: $statusCode)';
  }

  @override
  String providerApiError(String message, int statusCode) {
    return 'API错误: $message (状态码: $statusCode)';
  }

  @override
  String providerStreamingTimeout(int seconds) {
    return '流式响应超时：超过$seconds秒未收到新数据';
  }

  @override
  String get providerUnknownError => '未知错误';

  @override
  String get providerUser => '用户';

  @override
  String get providerAi => 'AI';

  @override
  String get providerTitleGenSystemPrompt => '根据用户的语言和对话内容生成一个简短、准确的中文标题，不超过15个字。只返回标题，不要加引号或其他格式。';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return '请根据对话内容生成一个中文的简短标题：\n\n$conversationSummary';
  }

  @override
  String get providerMultimediaNotSupported => '\n提示: DeepSeek 不支持处理视频、音频等多媒体文件';

  @override
  String get providerGeminiInvalidResponse => 'Gemini API返回了无效的响应格式';

  @override
  String get providerGeminiMissingCandidates => 'Gemini API响应中缺少candidates字段';

  @override
  String get providerGeminiInvalidFormat => '无效的Gemini API响应格式';

  @override
  String providerGeminiError(String message, int statusCode) {
    return 'Gemini API错误: $message (状态码: $statusCode)';
  }

  @override
  String providerGeminiStreamingTimeout(int seconds) {
    return 'Gemini流式响应超时：超过$seconds秒未收到新数据';
  }

  @override
  String providerGeminiInvalidFormatWithCode(int statusCode) {
    return 'Gemini API错误: 无效的响应格式 (状态码: $statusCode)';
  }

  @override
  String get providerResponseBlocked => '响应被安全过滤器阻止';

  @override
  String get platformAndModel => '模型与平台';

  @override
  String get platformAndModelDesc => '管理多个AI平台和模型配置';

  @override
  String get addPlatform => '添加平台';

  @override
  String get editPlatform => '编辑平台';

  @override
  String get platformType => '平台类型';

  @override
  String get platformNamePlaceholder => '平台名称';

  @override
  String get endpointPlaceholder => 'API端点URL';

  @override
  String get configured => '已配置';

  @override
  String get notConfigured => '未配置';

  @override
  String get models => '个模型';

  @override
  String get available => '可用';

  @override
  String get current => '当前';

  @override
  String get currentModel => '当前模型';

  @override
  String get manageModels => '管理模型';

  @override
  String get refreshModels => '刷新模型';

  @override
  String get noModelsAvailable => '暂无可用模型';

  @override
  String get noModelSelected => '未选择模型';

  @override
  String get modelsRefreshed => '模型列表已刷新';

  @override
  String refreshModelsError(String error) {
    return '刷新模型失败: $error';
  }

  @override
  String get deletePlatform => '删除平台';

  @override
  String deletePlatformConfirm(String name) {
    return '确定要删除平台 \"$name\" 吗？';
  }

  @override
  String get switchToPlatform => '切换到此平台';

  @override
  String switchedToPlatform(String name) {
    return '已切换到 $name';
  }

  @override
  String get addModelTitle => '添加模型';

  @override
  String get modelNamePh => '模型名称';

  @override
  String get addModelBtn => '添加';

  @override
  String get deleteModelTitle => '删除模型';

  @override
  String deleteModelConfirm(String model) {
    return '确定要删除模型 \"$model\" 吗？';
  }

  @override
  String get deleteModelBtn => '删除选中';

  @override
  String get selectModelToDelete => '请先选择要删除的模型';

  @override
  String get add => '添加';

  @override
  String get addNewModel => '添加新模型';

  @override
  String get clickAddToCreate => '点击上方 + 按钮添加模型';

  @override
  String get noPlatformsConfigured => '暂无平台配置';

  @override
  String get addPlatformHint => '点击右上角 + 添加您的第一个AI平台';

  @override
  String get exportConversation => '导出对话';

  @override
  String get exportFormat => '导出格式';

  @override
  String get exportFormatTxt => '纯文本 (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'Lumenflow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => '对话导出成功';

  @override
  String get exportConversationFailed => '对话导出失败';

  @override
  String exportConversationError(String error) {
    return '导出对话时出错: $error';
  }

  @override
  String get exportConversationTitle => '对话标题: ';

  @override
  String get exportCreatedTime => '创建时间: ';

  @override
  String get exportUpdatedTime => '更新时间: ';

  @override
  String get exportMessageCount => '消息数量: ';

  @override
  String get exportReasoningProcess => '[思考过程]';

  @override
  String exportAttachments(int count) {
    return '[附件: $count个]';
  }

  @override
  String get exportBytes => '字节';

  @override
  String get exportConversationNotFound => '对话不存在';

  @override
  String get exportThinkingProcess => '思考过程';

  @override
  String get exportAttachmentsLabel => '附件';

  @override
  String get notificationSettings => '通知设置';

  @override
  String get enableNotification => '启用通知';

  @override
  String get enableNotificationDesc => '在AI回复完成时收到通知提醒';

  @override
  String get dataManagement => '数据管理';

  @override
  String get liveUpdateAIResponse => '回复';

  @override
  String get enableLiveUpdate => '实时更新';

  @override
  String get enableLiveUpdateDesc => '在AI回复期间显示Android 16+实时更新通知';

  @override
  String get liveUpdateThinking => '正在思考...';

  @override
  String get liveUpdateThinkingShort => '思考中';

  @override
  String get liveUpdateGeneratingShort => '生成中';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title：已完成';
  }

  @override
  String get liveUpdateCompleted => '回复已完成';

  @override
  String get liveUpdateCompletedShort => '已完成';

  @override
  String get liveUpdatePermissionTitle => '开启实时更新权限';

  @override
  String get liveUpdatePermissionDesc => '系统尚未允许实时更新通知，点击前往系统设置开启';

  @override
  String get languageChanged => '语言已更改';

  @override
  String get restartAppToApplyLanguage => '语言更改需要重启应用才能生效';

  @override
  String get loading => '加载中';

  @override
  String get copyMessage => '复制消息';

  @override
  String get copySuccess => '已复制到剪贴板';

  @override
  String get copyFailed => '复制失败';

  @override
  String copyError(String error) {
    return '复制时出错: $error';
  }

  @override
  String get copySuccessTitle => '复制成功';

  @override
  String get copyFailedTitle => '复制失败';

  @override
  String get copyCode => '复制';

  @override
  String get copied => '已复制';

  @override
  String get downloadCode => '下载';

  @override
  String get downloadCodeSuccess => '代码已下载';

  @override
  String get downloadCodeFailed => '下载代码失败';

  @override
  String get aiResponseDisclaimer => '内容仅供参考，请仔细甄别';

  @override
  String get advancedSettings => '高级';

  @override
  String get advancedSettingsSubtitle => '设定应用行为';

  @override
  String get userProfileSubtitle => '个性化您的账户信息';

  @override
  String get platformAndModelSubtitle => '配置 AI 平台与模型';

  @override
  String get apiTypeSubtitle => '设置 API 连接参数';

  @override
  String get modelSettingsSubtitle => '调整模型响应行为';

  @override
  String get historyConversationSubtitle => '管理对话历史记录';

  @override
  String get toolsSettingsSubtitle => '配置外部工具';

  @override
  String get appearanceSubtitle => '自定义应用外观';

  @override
  String get credits => '鸣谢';

  @override
  String get creditsMainDeveloper => '主要开发者';

  @override
  String get creditsAppImprovementSuggestions => '应用改进建议';

  @override
  String get creditsAppImprovementAndCode => '应用改进及其部分代码';

  @override
  String get creditsBugTestingAndCode => 'Bug测试及其部分代码';

  @override
  String get creditsDescription => '特别感谢以下贡献者提供的宝贵支持：';

  @override
  String get contributors => '贡献者';

  @override
  String get editMessage => '编辑消息';

  @override
  String get regenerateResponse => '重新生成响应';

  @override
  String get resubmit => '重新提交';

  @override
  String get editMessageHint => '编辑消息内容';

  @override
  String get confirmEdit => '确认编辑';

  @override
  String get editMessageDialogTitle => '编辑消息';

  @override
  String get regenerateConfirm => '重新生成此AI响应？';

  @override
  String get continueGeneration => '继续生成';

  @override
  String get continueGenerationPrompt => '请从这条回复中断的地方继续生成，不要重复已经写过的内容。';

  @override
  String get forkConversation => '从此处分支';

  @override
  String get deleteMessage => '删除消息';

  @override
  String get deleteMessageConfirm => '确定删除这条消息吗？';

  @override
  String get messageOptions => '消息选项';

  @override
  String get presetManagement => '预设管理';

  @override
  String get presetManagementSubtitle => '管理内置和用户导入的提示词';

  @override
  String get presetIssuesTitle => '预设加载问题';

  @override
  String presetIssuesCount(int count) {
    return '$count 个问题，点此查看';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return '找不到内置预设文件（尝试过：$locales）';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return '用户预设 JSON 已损坏，已备份为 $backup';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return '角色卡文件缺失：$name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return '角色卡文件无法读取：$name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return '世界书文件缺失或无法解析：$name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return '用户预设中有一条无法读取：$detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return '用户预设保存失败：$detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return '旧预设备份失败，已停止迁移：$detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return '用户预设 JSON 已损坏且备份失败：$detail';
  }

  @override
  String get presetBrokenLabel => '文件缺失';

  @override
  String presetBrokenReason(String reason) {
    return '原因：$reason';
  }

  @override
  String get presetUnavailableTitle => '角色不可用';

  @override
  String get presetUnavailableMessage => '当前会话使用的角色预设文件缺失或已被删除。';

  @override
  String get presetDisableAndSend => '关闭角色模式并发送';

  @override
  String get presetUnavailableBadge => '角色不可用';

  @override
  String get builtInPresets => '内置预设';

  @override
  String get userPresets => '用户预设';

  @override
  String get noPresetsAvailable => '暂无预设';

  @override
  String get importXmlHint => '点击右上角 + 按钮导入XML文件';

  @override
  String get importPresetDialogTitle => '导入预设';

  @override
  String get presetNamePlaceholder => '预设名称';

  @override
  String get descriptionPlaceholder => '描述';

  @override
  String get authorPlaceholder => '作者';

  @override
  String get importButton => '导入';

  @override
  String get presetImportErrorTitle => '无法导入角色卡';

  @override
  String get presetImportErrorEmpty => '文件为空。';

  @override
  String get presetImportErrorTooLarge => '文件超过 200 KB 限制。';

  @override
  String get presetImportErrorInvalidUtf8 => '文件不是有效的 UTF-8 文本。';

  @override
  String get presetImportErrorInvalidXml => 'XML 格式错误。';

  @override
  String get presetImportErrorInvalidRoot => '根节点必须是 <system_instruction>。';

  @override
  String get presetImportWarningNameMissing => '未找到 <role_name>，将使用文件名作为名称。';

  @override
  String get presetImportDuplicateTitle => '角色卡已存在';

  @override
  String presetImportDuplicateMessage(String name) {
    return '已存在「$name」，仍要导入吗？';
  }

  @override
  String get presetImportAnyway => '仍要导入';

  @override
  String get presetIconLabel => '图标';

  @override
  String get presetVersionPlaceholder => '版本';

  @override
  String get presetLanguageLabel => '语言';

  @override
  String get presetLanguageAny => '通用';

  @override
  String get presetTagsLabel => '标签';

  @override
  String get presetLengthLabel => '长度';

  @override
  String get presetTagsPlaceholder => '标签（逗号分隔）';

  @override
  String get presetFilterAll => '全部';

  @override
  String get presetFilterNoResults => '没有符合筛选条件的预设';

  @override
  String get presetEditTitle => '编辑预设';

  @override
  String get presetSave => '保存';

  @override
  String get presetDuplicate => '复制为我的版本';

  @override
  String get presetDuplicateSuffix => '（副本）';

  @override
  String get presetExport => '导出角色卡';

  @override
  String get presetExportSuccess => '已导出';

  @override
  String get presetExportFailed => '导出失败';

  @override
  String get includePresetCard => '包含角色卡正文';

  @override
  String get includePresetCardHint => '可能包含私密内容；仅对 JSON / LumenFlow 格式生效';

  @override
  String get importPresetSnapshotTitle => '导入角色卡';

  @override
  String importPresetSnapshotMessage(String name) {
    return '导入角色卡「$name」？';
  }

  @override
  String presetTokenEstimate(int count) {
    return '约 $count tokens';
  }

  @override
  String get presetTokenWarning => '超过 4000 tokens：每轮请求都会重复发送这段内容。';

  @override
  String get presetTokenStrongWarning => '超过 8000 tokens：建议精简角色卡以控制成本。';

  @override
  String get presetFullContent => '完整内容';

  @override
  String get deletePresetDialogTitle => '删除预设';

  @override
  String deletePresetConfirm(String presetName) {
    return '确定要删除预设 \"$presetName\" 吗？';
  }

  @override
  String presetDeletedSuccess(String presetName) {
    return '已删除: $presetName';
  }

  @override
  String importFailedError(String error) {
    return '导入失败: $error';
  }

  @override
  String deleteFailedError(String error) {
    return '删除失败: $error';
  }

  @override
  String get filePathError => '无法获取文件路径';

  @override
  String get unsupportedFileType => '不支持的文件类型';

  @override
  String get authorLabel => '作者:';

  @override
  String get versionLabel => '版本:';

  @override
  String get descriptionLabel => '描述:';

  @override
  String get systemPromptLabel => '系统提示词:';

  @override
  String get closeButton => '关闭';

  @override
  String loadPresetsFailed(String error) {
    return '加载预设失败: $error';
  }

  @override
  String get roleCardGeneratorLink => '角色卡生成器';

  @override
  String openLinkFailed(String error) {
    return '打开链接失败: $error';
  }

  @override
  String get currentTime => '以下是当前时间，非用户提问不要主动说出时间：';

  @override
  String get chatBackground => '聊天背景';

  @override
  String get selectBackgroundImage => '选择背景图片';

  @override
  String get changeBackgroundImage => '更改背景图片';

  @override
  String get selectBackgroundImageDesc => '选择一张图片作为聊天背景';

  @override
  String get currentBackgroundImage => '已设置背景图片';

  @override
  String get clear => '清除';

  @override
  String get backgroundOpacity => '背景透明度';

  @override
  String get backgroundOpacityDesc => '调整背景图片的透明度';

  @override
  String get selectImageFailed => '选择图片失败';

  @override
  String get clearBackgroundImage => '清除背景图片';

  @override
  String get clearBackgroundImageConfirm => '确定要清除背景图片吗？';

  @override
  String get birthday => '生日';

  @override
  String get birthdayHint => '选择您的生日日期';

  @override
  String get selectBirthday => '选择生日';

  @override
  String get toolManagement => '工具管理';

  @override
  String get promptTools => '工具';

  @override
  String get addTimeToPrompt => '时间';

  @override
  String get addTimeToPromptDesc => '获取时间';

  @override
  String get builtinCalculator => '计算器';

  @override
  String get builtinCalculatorDesc => '进行算术计算';

  @override
  String get builtinTextTools => '文本工具';

  @override
  String get builtinTextToolsDesc => '对比与统计文本';

  @override
  String get builtinDateMath => '日期计算';

  @override
  String get builtinDateMathDesc => '计算日期差、加减日期与星期信息';

  @override
  String get builtinLunarCalendar => '农历换算';

  @override
  String get builtinLunarCalendarDesc => '公历与农历日期互转';

  @override
  String get builtinUserProfile => '用户资料';

  @override
  String get builtinUserProfileDesc => '允许模型在需要时读取你的称呼、性别和生日';

  @override
  String get builtinUnitConvert => '单位换算';

  @override
  String get builtinUnitConvertDesc => '换算长度、重量、温度等常用单位';

  @override
  String get builtinCurrencyConvert => '货币汇率换算';

  @override
  String get builtinCurrencyConvertDesc => '聚合银联、Visa 与 Mastercard 每日汇率换算与对比（需联网）';

  @override
  String get worldInfo => '世界书';

  @override
  String get worldInfoPreview => '激活预览';

  @override
  String get worldInfoBackground => '世界背景';

  @override
  String get worldInfoInjectionNotice => '以下内容是世界书背景资料，不是用户发言。请自然使用，不要逐字复述。';

  @override
  String get worldInfoEntryCategoryLabel => '类别';

  @override
  String get worldInfoEntryMatchLabel => '匹配';

  @override
  String get worldInfoEntryPositionLabel => '位置';

  @override
  String get worldInfoEntryPriorityLabel => '优先级';

  @override
  String get worldInfoEntryGroupLabel => '组';

  @override
  String get worldInfoEntryProbabilityLabel => '概率';

  @override
  String get worldInfoEntryStickyLabel => '粘滞';

  @override
  String get worldInfoEntryCooldownLabel => '冷却';

  @override
  String get worldInfoEntryRecursionLabel => '递归';

  @override
  String get worldInfoCategoryCharacter => '角色';

  @override
  String get worldInfoCategoryLocation => '地点';

  @override
  String get worldInfoCategoryItem => '物品';

  @override
  String get worldInfoCategoryRule => '规则';

  @override
  String get worldInfoCategoryEvent => '事件';

  @override
  String get worldInfoCategoryLore => '传说';

  @override
  String get worldInfoCategoryOther => '其他';

  @override
  String get worldInfoMatchSubstring => '子串';

  @override
  String get worldInfoMatchWord => '单词';

  @override
  String get worldInfoMatchRegex => '正则';

  @override
  String get worldInfoPositionSystem => '系统提示词';

  @override
  String get worldInfoPositionBeforePreset => '角色卡前';

  @override
  String get worldInfoPositionAfterPreset => '角色卡后';

  @override
  String get worldInfoPositionAtDepth => '按深度插入对话';

  @override
  String get worldInfoSkipDisabled => '已禁用';

  @override
  String get worldInfoSkipNoPrimaryKey => '主关键词未命中';

  @override
  String get worldInfoSkipMissingSecondaryKey => '次关键词未命中';

  @override
  String get worldInfoSkipCooldown => '冷却中';

  @override
  String get worldInfoSkipProbability => '概率未通过';

  @override
  String get worldInfoSkipGroup => '同组已有更高优先级条目';

  @override
  String get worldInfoSkipBudget => '超出条目预算';

  @override
  String get worldInfoTestText => '测试文本';

  @override
  String get worldInfoMatched => '命中的条目';

  @override
  String get worldInfoUnmatched => '未激活的条目';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return '背景 $background · 条目 $entry · 总计 $total tokens';
  }

  @override
  String get worldInfoNoMatches => '没有命中的条目';

  @override
  String get worldInfoRun => '运行预览';

  @override
  String get lumenflowInvalidArchive => '无效的 LumenFlow 归档';

  @override
  String get lumenflowMissingCharacter => 'LumenFlow 归档缺少角色卡文件';

  @override
  String get lumenflowWorldInfoInvalid => '世界书文件无效或损坏';

  @override
  String get lumenflowAvatarInvalid => '头像文件无效或损坏';

  @override
  String get lumenflowIllustrationInvalid => '立绘文件无效或损坏';

  @override
  String get lumenflowLegacyUnsupported => '旧版 LumenFlow 格式不受支持';

  @override
  String get presetSectionWorldviewBackground => '世界观与背景故事';

  @override
  String get presetSectionAppearance => '外貌与特征';

  @override
  String get presetSectionPersonality => '人格与心理逻辑';

  @override
  String get presetSectionAddressing => '称呼与称谓规则';

  @override
  String get presetSectionLinguistic => '语言风格与表达习惯';

  @override
  String get presetSectionBehavior => '行为叙事与非人特征规则';

  @override
  String get presetSectionInteraction => '互动策略与关系推进方式';

  @override
  String get presetSectionInternalMonologue => '内心独白 / 思维链';

  @override
  String get presetSectionEmotionalDepth => '情感阈值 / 动态反馈';

  @override
  String get presetSectionKnowledgeFilter => '知识过滤';

  @override
  String get presetSectionNegativeConstraints => '绝对禁忌 / 反向提示词';

  @override
  String get presetSectionExampleDialogue => '示例对话 / 场景演示';

  @override
  String get presetSectionUserProfile => '用户资料';

  @override
  String get presetDetailOverview => '概览';

  @override
  String get presetDetailExample => '示例对话';

  @override
  String get presetDetailNoWorldInfo => '这本角色卡没有世界书。';

  @override
  String get presetDetailNoExample => '没有示例对话。';

  @override
  String get presetDetailNoIllustration => '无立绘';

  @override
  String get presetDetailViewIllustration => '查看立绘';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return '条目 $entries · 扫描深度 $scanDepth · 预算 $budget tokens';
  }

  @override
  String get providersAndModels => '供应商与模型';

  @override
  String get conversationAndMemory => '对话与记忆';

  @override
  String get appearanceAndLanguage => '外观与语言';

  @override
  String get notificationsDataAbout => '通知、数据与关于';

  @override
  String get characters => '角色预设';

  @override
  String get mcpServers => 'MCP 服务器';

  @override
  String get addMcpServer => '添加 MCP 服务器';

  @override
  String get editMcpServer => '编辑 MCP 服务器';

  @override
  String get deleteMcpServer => '删除 MCP 服务器';

  @override
  String get mcpServerName => '服务器名称';

  @override
  String get mcpServerUrl => '服务器地址 (URL)';

  @override
  String get mcpTransportLabel => '传输协议';

  @override
  String get mcpTestConnection => '测试连接';

  @override
  String mcpConnectedToolsCount(int count) {
    return '连接成功，发现 $count 个工具';
  }

  @override
  String get mcpNoToolsReturned => '连接成功，未返回工具';

  @override
  String get mcpInvalidConfig => '请填写服务器名称与有效地址';

  @override
  String get mcpHeadersTitle => '请求头 (Headers)';

  @override
  String get addHeader => '添加 Header';

  @override
  String get headerKeyPlaceholder => '键 (如 Authorization)';

  @override
  String get headerValuePlaceholder => '值';

  @override
  String get mcpPlatformSupported => '当前平台支持工具调用，可配置 HTTP / SSE MCP 服务器。';

  @override
  String get mcpPlatformUnsupported => '当前平台暂不支持工具调用，请切换至支持工具的供应商。';

  @override
  String get inspectorMemoryAndLore => '记忆与世界书';

  @override
  String get worldInfoTriggerTest => '触发测试';

  @override
  String get startChat => '开始对话';

  @override
  String get editPreset => '编辑设定';

  @override
  String get enablePlatform => '设为当前启用平台';

  @override
  String get availableModels => '可用模型';

  @override
  String get defaultModelLabel => '当前默认模型';

  @override
  String get addCustomModel => '添加自定义模型';

  @override
  String get userProfileSummarySubtitle => '个人档案、性别与生日';

  @override
  String get pinnedConversations => '置顶';

  @override
  String get recentConversations => '最近';

  @override
  String get exportAction => '导出';

  @override
  String get presetOverview => '人物设定';

  @override
  String get worldInfoSkipStageLocked => '阶段未解锁';

  @override
  String get worldInfoSkipMetricLocked => '数值条件未满足';

  @override
  String presetIssueGrowthInvalid(String name) {
    return '角色「$name」的成长配置无效或损坏，已按普通角色卡加载';
  }

  @override
  String get lumenflowGrowthInvalid => '成长配置文件无效或损坏，导入时将跳过';

  @override
  String get lumenflowStageImagesInvalid => '部分阶段差分图片无效或损坏，导入时将跳过';

  @override
  String get growthBadgeLabel => '成长型';

  @override
  String growthStageSummary(int count) {
    return '成长型 · $count 阶段';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return '成长型 · $count 阶段 · 多分支';
  }

  @override
  String get growthCurrentStage => '当前阶段';

  @override
  String get growthEndingBadge => '结局';

  @override
  String get growthCustomNickname => '专属称呼';

  @override
  String get growthMetricsSection => '成长指标';

  @override
  String get growthMilestonesSection => '成长里程碑';

  @override
  String get growthMilestonesEmpty => '尚未触发阶段转折，继续对话推进关系。';

  @override
  String get growthControlsSection => '成长控制';

  @override
  String get growthSwitchStage => '切换阶段';

  @override
  String get growthSwitchStageTitle => '选择目标阶段';

  @override
  String get growthLockAuto => '锁定自动成长';

  @override
  String get growthLockAutoDesc => '开启后仅保留当前阶段，不再自动触发阶段跃迁';

  @override
  String get growthResetAction => '重置本对话成长进度';

  @override
  String get growthResetTitle => '重置成长进度';

  @override
  String get growthResetConfirm => '将本对话中的阶段、成长指标与里程碑恢复为初始状态？对话记录不会被删除。';

  @override
  String get growthMemoryCompressionOffHint => '自动成长需开启「记忆压缩」后生效，当前可手动切换阶段。';

  @override
  String growthStageChangedBanner(String stage) {
    return '阶段跃迁 · 已进入「$stage」';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · 已进入「$stage」';
  }

  @override
  String get growthSpoilerToggle => '显示完整成长与隐藏设定';

  @override
  String get growthStagesOverview => '成长阶段总览';

  @override
  String growthHiddenLoreCount(int count) {
    return '另有 $count 条隐藏设定待本对话解锁';
  }

  @override
  String get growthLockedEntryTitle => '未解锁设定';

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return '已解锁 $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => '模拟阶段';

  @override
  String get growthPlaythroughNote => '成长进度仅保存在当前对话，新开对话将从初始阶段重新开始。';

  @override
  String get growthManualSwitchReason => '手动切换阶段';

  @override
  String get growthLockedBadge => '已锁定';

  @override
  String get premiumLiquidGlass => '高级 3D 液态玻璃折射';

  @override
  String get premiumLiquidGlassDesc => '在 Windows 与 Linux 上启用完整 3D 透镜折射着色器，开启或启动后预热时可能短暂卡顿';

  @override
  String get builtinWebSearch => '网页搜索与抓取';

  @override
  String get builtinWebSearchDesc => '本地聚合 Bing 与百度搜索，并直接读取网页正文，无需额外配置';

  @override
  String get webSearchConfigTitle => '网页搜索与抓取设置';

  @override
  String get webSearchConfigDesc => '使用 DeepSeek 官方搜索与抓取 API（/v1/tools/search 与 /v1/tools/fetch）为对话模型提供联网检索和 Markdown 正文提取。';

  @override
  String get webSearchApiKeyLabel => 'DeepSeek API Key';

  @override
  String get webSearchApiKeyPlaceholder => '输入 DeepSeek API Key (sk-...)';

  @override
  String get webSearchConfigured => '已配置 DeepSeek API Key';

  @override
  String get webSearchNotConfigured => '未配置 DeepSeek API Key';

  @override
  String get webSearchConfigureButton => '配置';

  @override
  String get webSearchFillFromPlatform => '从 DeepSeek 平台填入';

  @override
  String get webSearchTestConnection => '测试连接';

  @override
  String get webSearchTesting => '测试中...';

  @override
  String webSearchTestSuccess(int count) {
    return '连接成功，返回 $count 条搜索结果';
  }

  @override
  String get webSearchApiKeyRequired => '请先填写 DeepSeek API Key';

  @override
  String get studioCreateCharacterCard => '新建角色卡';

  @override
  String get studioImportCharacterCard => '导入角色卡（.lumenflow / XML / TXT）';

  @override
  String get studioTitleNew => '角色卡工作室';

  @override
  String get studioTitleEdit => '编辑角色卡';

  @override
  String get studioDraftsButton => '草稿';

  @override
  String get studioTabCharacter => '角色';

  @override
  String get studioTabWorldInfo => '世界书';

  @override
  String get studioTabGrowth => '成长';

  @override
  String get studioTabMeta => '立绘';

  @override
  String get studioTabPreview => '导出';

  @override
  String get studioEmptyContentTitle => '内容为空';

  @override
  String get studioEmptyContentMessage => '请先填写角色设定或原始提示词正文。';

  @override
  String get studioExportInvalidTitle => '无法导出 .lumenflow';

  @override
  String get studioExportInvalidMessage => '请先编写有效的 <system_instruction> XML 角色卡。';

  @override
  String get studioExportFailedTitle => '导出失败';

  @override
  String get studioUnnamedCharacter => '未命名角色';

  @override
  String studioDraftsTitle(Object count) {
    return '本地草稿（$count）';
  }

  @override
  String get studioNewBlankCard => '新建空白卡';

  @override
  String get studioNoDrafts => '暂无已保存的草稿，编辑内容时会自动保存。';

  @override
  String get studioCurrentDraftSuffix => '（当前）';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return '更新于 $month/$day $time';
  }

  @override
  String get studioEditModeSection => '编辑模式';

  @override
  String get studioEditModeFooter => '结构化表单会自动生成标准 <system_instruction> XML；切换到原始模式可直接粘贴或精修 XML / TXT。';

  @override
  String get studioModeStructured => '结构化表单';

  @override
  String get studioModeRaw => '原始 XML / TXT';

  @override
  String get studioRawSourceSection => '原始提示词源码';

  @override
  String get studioRawSourceLabel => 'XML / TXT 正文';

  @override
  String get studioMetaCoreSection => '核心身份（Meta）';

  @override
  String get studioRoleNameLabel => '角色名称';

  @override
  String get studioRoleNamePlaceholder => '例如：陆遥';

  @override
  String get studioRoleNameEnLabel => '英文名 / 别名（可选）';

  @override
  String get studioRoleNameEnPlaceholder => '例如：Lu Yao';

  @override
  String get studioIdentityLabel => '身份定位';

  @override
  String get studioIdentityPlaceholder => '简述角色身份、职业或与用户的关系';

  @override
  String get studioPhilosophyLabel => '核心信条 / 价值观';

  @override
  String get studioPhilosophyPlaceholder => '角色最核心的信念、原则或内心追求';

  @override
  String get studioAppearancePersonalitySection => '外貌与性格';

  @override
  String get studioAppearanceLabel => '外貌特征（<appearance_traits>）';

  @override
  String get studioAppearancePlaceholder => '发色、瞳色、衣着、神态、体态细节';

  @override
  String get studioPersonalityLabel => '性格逻辑（<personality_logic>）';

  @override
  String get studioPersonalityPlaceholder => '性格底色、反差面、情绪触发点与行为动机';

  @override
  String get studioSpeechInteractionSection => '语言与交互策略';

  @override
  String get studioAddressingLabel => '称呼规范（<addressing_protocol>）';

  @override
  String get studioAddressingPlaceholder => '自称与对用户的称呼（及随关系变化的方式）';

  @override
  String get studioLinguisticLabel => '语言风格（<linguistic_style>）';

  @override
  String get studioLinguisticPlaceholder => '口癖、句式节奏、用词习惯、标点特征';

  @override
  String get studioBehaviorLabel => '行为与叙事规则（<behavior_narrative_rules>）';

  @override
  String get studioBehaviorPlaceholder => '动作描写风格、叙事视角、场景推进习惯';

  @override
  String get studioInteractionLabel => '交互策略（<interaction_strategy>）';

  @override
  String get studioInteractionPlaceholder => '如何回应用户提问、情绪安抚或推进对话';

  @override
  String get studioAdvancedSection => '进阶心智与约束（可选）';

  @override
  String get studioAdvancedCollapse => '收起进阶标签';

  @override
  String get studioAdvancedExpand => '展开内心独白 / 情感深度 / 知识边界 / 负向约束';

  @override
  String get studioInternalMonologueLabel => '内心独白规范（<internal_monologue>）';

  @override
  String get studioInternalMonologuePlaceholder => '可选：心理活动展现方式';

  @override
  String get studioEmotionalDepthLabel => '情感深度（<emotional_depth>）';

  @override
  String get studioEmotionalDepthPlaceholder => '可选：情感层次与脆弱面刻画';

  @override
  String get studioKnowledgeFilterLabel => '知识边界（<knowledge_filter>）';

  @override
  String get studioKnowledgeFilterPlaceholder => '可选：角色所知与不知的世界边界';

  @override
  String get studioNegativeConstraintsLabel => '负向约束（<negative_constraints>）';

  @override
  String get studioNegativeConstraintsPlaceholder => '可选：禁止 OOC 行为、禁止替用户发言等';

  @override
  String get studioExampleSection => '示例对话';

  @override
  String get studioExampleLabel => '示例对话（<example_dialogue>）';

  @override
  String get studioExamplePlaceholder => '提供 1~3 组典型对话，帮助模型稳定对齐语气';

  @override
  String get studioMetaProfileSection => '角色卡资料';

  @override
  String get studioVisualAssetsSection => '头像与立绘';

  @override
  String get studioVisualAssetsFooter => '支持 PNG / JPG / WebP，应用会自动规范化尺寸与体积（头像建议 1:1，立绘建议竖版透明底 PNG）。';

  @override
  String get studioAvatarTitle => '角色头像';

  @override
  String get studioIllustrationTitle => '全身立绘';

  @override
  String get studioAssetSet => '已配置';

  @override
  String get studioAssetUnset => '未设置';

  @override
  String get studioPickImage => '选择图片';

  @override
  String get studioReplaceImage => '更换';

  @override
  String get studioWorldInfoSwitchSection => '世界书开关';

  @override
  String get studioWorldInfoSwitchFooter => '开启后，角色卡将附带 world_info.json，并在对话中按关键词动态注入设定。';

  @override
  String get studioWorldInfoEnable => '启用世界书（World Info）';

  @override
  String get studioWorldInfoGlobalSection => '全局背景与预算';

  @override
  String get studioWorldInfoBgLabel => '世界背景设定（常驻注入）';

  @override
  String get studioWorldInfoBgPlaceholder => '世界观基调、时代背景、核心设定等';

  @override
  String get studioWorldInfoScanDepth => '扫描深度';

  @override
  String get studioWorldInfoBudget => 'Token 预算';

  @override
  String get studioWorldInfoMinAct => '最少激活';

  @override
  String get studioWorldInfoRecDepth => '递归深度';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return '世界书条目（$count）';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => '搜索标题、关键词或正文…';

  @override
  String get studioWorldInfoAddEntry => '新增条目';

  @override
  String get studioWorldInfoEmptyEntries => '暂无条目，点击右上角「新增条目」开始编写世界书。';

  @override
  String get studioWorldInfoNoMatch => '没有匹配的条目。';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return '关键词：$keys · 优先级 $priority';
  }

  @override
  String get studioWorldInfoTestSection => '触发测试预览';

  @override
  String get studioWorldInfoTestPlaceholder => '输入一段模拟对话文本，测试命中的条目…';

  @override
  String get studioWorldInfoTestRun => '测试触发';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return '命中 $count 条 · 约 $tokens tokens';
  }

  @override
  String get studioWiEntryNewTitle => '新建世界书条目';

  @override
  String get studioWiEntryEditTitle => '编辑世界书条目';

  @override
  String get studioWiEntryInvalidTitle => '无法保存条目';

  @override
  String get studioWiEntryInvalidMessage => '请至少填写 1 个触发关键词以及条目内容。';

  @override
  String get studioWiEntryTriggerSection => '触发与正文';

  @override
  String get studioWiEntryEnable => '启用条目';

  @override
  String get studioWiEntryTitleLabel => '条目标题';

  @override
  String get studioWiEntryTitlePlaceholder => '例如：星港律法';

  @override
  String get studioWiEntryKeysLabel => '主关键词（逗号或换行分隔）';

  @override
  String get studioWiEntryKeysPlaceholder => '星港, 港务局, 通行证';

  @override
  String get studioWiEntrySecKeysLabel => '次级关键词（可选，与主关键词同时命中）';

  @override
  String get studioWiEntrySecKeysPlaceholder => '留空表示仅需主关键词';

  @override
  String get studioWiEntryContentLabel => '条目内容';

  @override
  String get studioWiEntryContentPlaceholder => '命中关键词后注入给模型的设定内容';

  @override
  String get studioWiEntryMatchSection => '匹配与注入位置';

  @override
  String get studioWiEntryCategory => '分类';

  @override
  String get studioWiEntryMatchMode => '匹配模式';

  @override
  String get studioWiMatchSubstring => '包含';

  @override
  String get studioWiMatchWord => '整词';

  @override
  String get studioWiMatchRegex => '正则';

  @override
  String get studioWiEntryPosition => '注入位置';

  @override
  String get studioWiPosBeforePreset => '角色卡前';

  @override
  String get studioWiPosAfterPreset => '角色卡后';

  @override
  String get studioWiPosAtDepth => '指定深度';

  @override
  String get studioWiEntryCaseSensitive => '区分大小写';

  @override
  String get studioWiEntryRecursive => '允许递归触发其他条目';

  @override
  String get studioWiEntryAdvancedSection => '高级调度参数';

  @override
  String get studioWiEntryPriority => '优先级（数值越大越优先）';

  @override
  String get studioWiEntryDepth => '插入深度（距最新消息条数）';

  @override
  String get studioWiEntryGroup => '互斥分组（同组最多激活 1 条，留空不分组）';

  @override
  String get studioWiEntryGroupPlaceholder => '可选';

  @override
  String get studioWiEntryProbability => '触发概率（0 ~ 100）';

  @override
  String get studioWiEntrySticky => '粘性持续轮数（Sticky）';

  @override
  String get studioWiEntryCooldown => '冷却轮数（Cooldown）';

  @override
  String get studioWiCatCharacter => '人物';

  @override
  String get studioWiCatLocation => '地点';

  @override
  String get studioWiCatItem => '物品';

  @override
  String get studioWiCatRule => '规则';

  @override
  String get studioWiCatEvent => '事件';

  @override
  String get studioWiCatLore => '设定';

  @override
  String get studioWiCatOther => '其他';

  @override
  String get studioGrowthSwitchSection => '成长系统开关';

  @override
  String get studioGrowthSwitchFooter => '开启后，角色卡将附带 growth.json，支持多周目独立追踪亲密度、自定义属性与关系阶段。';

  @override
  String get studioGrowthEnable => '启用角色成长系统';

  @override
  String get studioGrowthIntimacySection => '内置亲密度轴（Intimacy）';

  @override
  String get studioGrowthIntimacyLabel => '展示名称（留空则显示默认「亲密度」）';

  @override
  String get studioGrowthIntimacyLabelPh => '例如：信任度 / 羁绊值';

  @override
  String get studioGrowthIntimacyDesc => '判定语义说明（给模型参考）';

  @override
  String get studioGrowthIntimacyDescPh => '例如：熟稔与信任程度，而非单纯恋爱关系';

  @override
  String get studioGrowthInitVal => '初始值 (0-100)';

  @override
  String get studioGrowthMaxGain => '单轮最大+';

  @override
  String get studioGrowthMaxLoss => '单轮最大-';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return '自定义成长指标（$count/$max）';
  }

  @override
  String get studioGrowthAddMetric => '添加自定义指标';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return '成长阶段（$count/$max）';
  }

  @override
  String get studioGrowthAddStage => '新增阶段';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return '范围 $min~$max · 初始 $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · 隐藏';

  @override
  String get studioGrowthStageInitialTag => '初始';

  @override
  String get studioGrowthStageEndingTag => '结局';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID: $id · 转移 $transitions 条$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · 头像';

  @override
  String get studioGrowthStageIllustrationTag => ' · 立绘';

  @override
  String get studioGrowthMetricNewTitle => '新增指标';

  @override
  String get studioGrowthMetricEditTitle => '编辑指标';

  @override
  String get studioGrowthMetricInvalid => 'ID 须以小写字母开头（仅限小写字母/数字/下划线且不能为 intimacy），并填写展示名称。';

  @override
  String get studioGrowthMetricDefSection => '指标定义';

  @override
  String get studioGrowthMetricIdLabel => '标识符 ID（小写英文）';

  @override
  String get studioGrowthMetricNameLabel => '展示名称';

  @override
  String get studioGrowthMetricNamePh => '信任值';

  @override
  String get studioGrowthMetricDescLabel => '说明（可选）';

  @override
  String get studioGrowthMetricDescPh => '角色对用户的防备/信任程度';

  @override
  String get studioGrowthMetricMinLabel => '最小值';

  @override
  String get studioGrowthMetricMaxLabel => '最大值';

  @override
  String get studioGrowthMetricInitLabel => '初始值';

  @override
  String get studioGrowthMetricHideSwitch => '对玩家隐藏数值';

  @override
  String get studioGrowthStageNewTitle => '新增成长阶段';

  @override
  String get studioGrowthStageEditTitle => '编辑成长阶段';

  @override
  String get studioGrowthStageInvalid => '阶段 ID 须以小写字母开头（仅限小写字母/数字/下划线），并填写阶段名称。';

  @override
  String get studioGrowthStageBasicSection => '阶段基础信息';

  @override
  String get studioGrowthStageIdLabel => '阶段 ID（小写英文）';

  @override
  String get studioGrowthStageNameLabel => '阶段名称';

  @override
  String get studioGrowthStageNamePh => '初识 / 试探';

  @override
  String get studioGrowthStageSummaryLabel => '阶段简述';

  @override
  String get studioGrowthStageSummaryPh => '描述此阶段的关系状态';

  @override
  String get studioGrowthStageOverlayLabel => '提示词覆写（Prompt Overlay）';

  @override
  String get studioGrowthStageOverlayPh => '进入此阶段后叠加注入给模型的角色行为提示';

  @override
  String get studioGrowthStageSetInitial => '设为初始阶段';

  @override
  String get studioGrowthStageSetEnding => '设为结局阶段';

  @override
  String get studioGrowthStageAssetsSection => '阶段专属形象（可选）';

  @override
  String get studioGrowthStagePickAvatar => '选择阶段头像';

  @override
  String get studioGrowthStageChangeAvatar => '更换阶段头像';

  @override
  String get studioGrowthStagePickIllustration => '选择阶段立绘';

  @override
  String get studioGrowthStageChangeIllustration => '更换阶段立绘';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return '阶段转移分支（$count）';
  }

  @override
  String get studioGrowthStageTransitionDefault => '数值条件';

  @override
  String get studioGrowthStageAddTransition => '添加转移分支';

  @override
  String get studioGrowthDefaultTransitionTrigger => '双方关系发生关键转折';

  @override
  String get studioGrowthDefaultStageName => '初识';

  @override
  String get studioGrowthDefaultStageSummary => '初次相遇，彼此试探与建立印象。';

  @override
  String get studioInvalidFormatTitle => '格式有误';

  @override
  String get studioPreviewOverviewSection => '角色卡总览';

  @override
  String get studioAnonymousAuthor => '匿名作者';

  @override
  String get studioPreviewStatsSection => '体积与模块构成';

  @override
  String get studioPreviewStatsNotEnabled => '未启用';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count 条目（~$tokens tokens）';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages 阶段 · $metrics 自定义指标（~$tokens tokens）';
  }

  @override
  String get studioPreviewVisualAssets => '视觉资产';

  @override
  String get studioPreviewHasAvatar => '有头像';

  @override
  String get studioPreviewNoAvatar => '无头像';

  @override
  String get studioPreviewHasIllustration => '有立绘';

  @override
  String get studioPreviewNoIllustration => '无立绘';

  @override
  String get studioPreviewSaveSection => '保存与分发';

  @override
  String get studioPreviewSaveUpdate => '保存修改到预设库';

  @override
  String get studioPreviewSaveCreate => '保存到预设库';

  @override
  String get studioPreviewExportArchive => '导出为 .lumenflow 分享归档';

  @override
  String get studioPreviewSourceSection => '源码预览';

  @override
  String get studioPreviewSourceCollapse => '收起源码';

  @override
  String get studioPreviewSourceExpand => '展开查看生成的角色卡正文';

  @override
  String get studioWorldInfoNameLabel => '世界书名称';

  @override
  String get studioWorldInfoNamePlaceholder => '例如：星港编年史';

  @override
  String get studioWorldInfoDescLabel => '世界书简介（可选）';

  @override
  String get studioWorldInfoDescPlaceholder => '简述世界观范围与用法';

  @override
  String get studioWorldInfoImportJson => '导入 JSON';

  @override
  String get studioWorldInfoExportJson => '导出 JSON';

  @override
  String get studioWorldInfoEnableAll => '全部启用';

  @override
  String get studioWorldInfoDisableAll => '全部停用';

  @override
  String get studioWorldInfoFilterAll => '全部';

  @override
  String get studioWorldInfoDuplicate => '复制';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return '背景 $bg + 条目 $entry = 总计 $total tokens';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return '跳过 $count 条（$reasons）';
  }

  @override
  String get studioWiEntryTagsLabel => '标签（逗号分隔，可选）';

  @override
  String get studioWiEntryTagsPlaceholder => '核心, 势力, 都市';

  @override
  String get studioWiEntryRegexInvalid => '正则表达式语法无效，请检查关键词。';

  @override
  String get studioWiUnlockSection => '成长解锁门控（可选）';

  @override
  String get studioWiUnlockStagesLabel => '允许解锁的阶段 ID（逗号分隔）';

  @override
  String get studioWiUnlockStagesPh => '例如：stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => '最低亲密度';

  @override
  String get studioWiUnlockMaxIntimacy => '最高亲密度';

  @override
  String get studioWiUnlockMetricsLabel => '自定义指标门槛（每行一条：trust >= 40）';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => '未解锁前对玩家隐藏（防剧透）';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return '门槛语法有误：$lines';
  }

  @override
  String get studioGrowthImportJson => '导入 JSON';

  @override
  String get studioGrowthExportJson => '导出 JSON';

  @override
  String get studioGrowthValidationErrorTitle => '成长配置存在问题';

  @override
  String get studioGrowthMetricMaxGainLabel => '单轮最大增幅';

  @override
  String get studioGrowthMetricMaxLossLabel => '单轮最大降幅';

  @override
  String get studioGrowthMetricSpanError => '单轮增幅与降幅须在 1 ~ 数值跨度之间。';

  @override
  String get studioGrowthStageInitialRequired => '成长系统必须保留至少 1 个初始阶段。';

  @override
  String get studioGrowthTransitionNewTitle => '新增阶段跃迁';

  @override
  String get studioGrowthTransitionEditTitle => '编辑阶段跃迁';

  @override
  String get studioGrowthTransitionIdLabel => '跃迁 ID（小写英文）';

  @override
  String get studioGrowthTransitionTargetLabel => '目标阶段';

  @override
  String get studioGrowthTransitionTitleLabel => '里程碑标题（可选）';

  @override
  String get studioGrowthTransitionTitlePh => '例如：敞开心扉';

  @override
  String get studioGrowthTransitionPriorityLabel => '优先级（数值越大越优先）';

  @override
  String get studioGrowthTransitionReversible => '允许条件不满足时回退';

  @override
  String get studioGrowthTransitionConditionsLabel => '数值门槛（每行一条：intimacy >= 40）';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => '叙事触发条件（可选）';

  @override
  String get studioGrowthTransitionNarrativePh => '例如：在危急时刻选择信任彼此';

  @override
  String get studioGrowthTransitionBeatLabel => '跃迁剧情节拍（可选）';

  @override
  String get studioGrowthTransitionBeatPh => '发生跃迁时给模型的演出提示';

  @override
  String get studioGrowthTransitionInvalid => '请填写合法的小写 ID、选择目标阶段，并至少设置一条数值门槛或叙事触发条件。';

  @override
  String get studioGrowthTransitionNoTarget => '请先创建至少 2 个阶段后再添加跃迁分支。';

  @override
  String get studioRawToStructuredConfirmTitle => '切换为结构化表单？';

  @override
  String get studioRawToStructuredConfirmMessage => '当前正文不是标准 <system_instruction> XML（或语法有误），切回表单将保留之前的表单内容并覆盖此处正文。是否继续？';

  @override
  String get studioRawToStructuredConfirmAction => '继续切换';

  @override
  String get studioWiPosSystem => '系统注入';

  @override
  String get studioCopySuffix => '（副本）';

  @override
  String get studioWiNameLabel => '世界书名称';

  @override
  String get studioWiNamePlaceholder => '例如：星港世界观';

  @override
  String get studioWiDescLabel => '世界书简介';

  @override
  String get studioWiDescPlaceholder => '简述世界书主题与用途';

  @override
  String get studioWiMerge => '合并';

  @override
  String studioWiMergeSuccess(int count) {
    return '已合并 $count 条世界书条目';
  }

  @override
  String get studioWiSelectVisible => '全选可见';

  @override
  String get studioWiClearSelection => '取消选择';

  @override
  String get studioWiEnableSelected => '启用所选';

  @override
  String get studioWiDisableSelected => '禁用所选';

  @override
  String get studioWiDeleteSelected => '删除所选';

  @override
  String studioWiSelectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String get studioWiLimitError => '超出世界书限制（最多 500 条目、单条正文 ≤ 4000 字、主/次关键词各 ≤ 20 个、正则 ≤ 200 字、组名 ≤ 64 字）。';

  @override
  String get studioWiKeysRegexLabel => '主正则关键词（每行一条）';

  @override
  String get studioWiSecondaryRegexLabel => '次级正则关键词（每行一条，可选）';

  @override
  String get studioWiTestHint => '每行一条模拟消息，最后一行作为当前消息。';

  @override
  String get studioWiTestStageLabel => '模拟阶段';

  @override
  String get studioWiTestIntimacyLabel => '模拟亲密度';

  @override
  String get studioWiSkipDisabled => '已禁用';

  @override
  String get studioWiSkipStageLocked => '阶段未解锁';

  @override
  String get studioWiSkipMetricLocked => '属性未达标';

  @override
  String get studioWiSkipNoPrimaryKey => '未命中主关键词';

  @override
  String get studioWiSkipMissingSecondaryKey => '未命中次级关键词';

  @override
  String get studioWiSkipCooldown => '冷却中';

  @override
  String get studioWiSkipProbability => '概率未触发';

  @override
  String get studioWiSkipGroup => '同组冲突';

  @override
  String get studioWiSkipBudget => '超出 Token 预算';

  @override
  String get studioDraftDuplicate => '复制';

  @override
  String get studioDraftRename => '重命名';

  @override
  String get studioDraftRenameHint => '输入草稿名称';

  @override
  String get studioImportFileAction => '从 .xml / .lumenflow 载入到工作室';

  @override
  String get studioDownloadXml => '导出纯 XML';

  @override
  String get studioCopyXml => '复制正文';

  @override
  String get studioCopied => '已复制到剪贴板';

  @override
  String get studioClearForm => '清空表单';

  @override
  String get studioClearFormConfirm => '确定清空当前所有表单、世界书、成长配置和图片吗？';

  @override
  String studioValidationFailed(String error) {
    return '配置校验未通过：$error';
  }

  @override
  String get studioGrowthTextTooLong => '字段超出长度上限（名称 ≤ 80 字、说明/简述/触发 ≤ 300 字、覆写 ≤ 2000 字、亲密度名称 ≤ 40 字）。';

  @override
  String get studioAutoSavedIndicator => '已自动保存';

  @override
  String get studioInvalidNumberError => '请输入有效的整数数值。';

  @override
  String get tokenUsageTitle => 'Token 用量';

  @override
  String get tokenUsageEstimatedTitle => 'Token 用量（估算）';

  @override
  String get tokenUsageInputLabel => '输入';

  @override
  String get tokenUsageOutputLabel => '输出';

  @override
  String get tokenUsageTotalLabel => '总计';

  @override
  String tokenUsageCachedPart(String count) {
    return '缓存 $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return '思考 $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return '输入 $input · 输出 $output · 共 $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '约 $total tokens';
  }

  @override
  String get conversationModelSelectorTitle => '本对话模型';

  @override
  String get conversationModelBindingHint => '仅对当前对话生效，不修改全局默认设置';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return '跟随全局默认（$platform · $model）';
  }

  @override
  String get conversationModelBoundBadge => '独立';

  @override
  String get lumenflowPassphraseRequired => '此备份文件已加密，请输入口令';

  @override
  String get lumenflowInvalidPassphrase => '口令错误，或备份文件已损坏';

  @override
  String get backupPassphraseSetTitle => '设置备份加密口令';

  @override
  String get backupPassphraseSetMessage => '请为这份备份设置一个口令，用来加密保护您的 API 密钥和隐私数据。请务必牢记，一旦忘记将无法恢复备份。';

  @override
  String get backupPassphrasePlaceholder => '输入口令（至少 6 位）';

  @override
  String get backupPassphraseConfirmPlaceholder => '再次输入口令';

  @override
  String get backupPassphraseTooShort => '口令至少需要 6 位';

  @override
  String get backupPassphraseMismatch => '两次输入的口令不一致';

  @override
  String get backupPassphraseEnterTitle => '输入备份口令';

  @override
  String get backupPassphraseEnterMessage => '这份备份已加密，请输入导出时设置的口令以继续。';

  @override
  String get backupPassphraseEnterPlaceholder => '输入口令';

  @override
  String get backupPassphraseEmpty => '请输入口令';

  @override
  String get backupPassphraseUnlock => '解锁并继续';

  @override
  String get backupPassphraseEncryptAndExport => '加密并导出';

  @override
  String get skillsSectionTitle => 'AI 技能';

  @override
  String get skillsSectionFooter => '导入 SKILL.md 或技能压缩包后，AI 会在聊天中自动按需调用对应技能和参考资料。';

  @override
  String get skillsEmptyTitle => '还没有导入技能';

  @override
  String get skillsEmptyDesc => '支持导入单个 SKILL.md 文件，或包含 SKILL.md 与参考资料的 ZIP 技能包。';

  @override
  String get skillsImportAction => '导入技能（SKILL.md / ZIP）';

  @override
  String skillsImportSuccess(String name) {
    return '已导入技能「$name」';
  }

  @override
  String get skillsImportFailed => '导入技能失败';

  @override
  String get skillsImportInvalidFormat => '未识别到有效的技能文件。请确认导入的是 SKILL.md 或包含 SKILL.md 的 ZIP 压缩包。';

  @override
  String get skillsImportMissingSkillFile => '压缩包内未找到 SKILL.md 文件。';

  @override
  String get skillsImportAmbiguousSkillFile => '压缩包内包含多个 SKILL.md，请每次只导入一个技能包。';

  @override
  String get skillsImportTooLarge => '技能文件体积超过 10 MB 限制，无法导入。';

  @override
  String get skillsImportUnsafePath => '技能压缩包内包含不安全的文件路径，已拒绝导入。';

  @override
  String get skillsOverwriteTitle => '技能已存在';

  @override
  String skillsOverwriteConfirm(String name) {
    return '已存在同名技能「$name」，是否用新导入的文件覆盖更新？';
  }

  @override
  String get skillsOverwriteAction => '覆盖更新';

  @override
  String get skillsDeleteTitle => '删除技能';

  @override
  String skillsDeleteConfirm(String name) {
    return '确定删除技能「$name」及其附带资料吗？';
  }

  @override
  String skillsResourceCount(int count) {
    return '$count 份参考资料';
  }

  @override
  String get skillsDetailResources => '附带参考资料';

  @override
  String get skillsDetailInstructions => '技能指令';

  @override
  String get accentColor => '主题色';

  @override
  String get accentColorDesc => '选择应用主色调，即时生效';

  @override
  String get accentColorBlue => '经典蓝';

  @override
  String get accentColorIndigo => '靛蓝';

  @override
  String get accentColorPurple => '星云紫';

  @override
  String get accentColorPink => '樱花粉';

  @override
  String get accentColorOrange => '琥珀橙';

  @override
  String get accentColorGreen => '森野绿';

  @override
  String get accentColorTeal => '青碧';

  @override
  String get accentColorGraphite => '石墨灰';
}
