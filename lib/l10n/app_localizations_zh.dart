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
  String get appSubtitle => '与您的专属 AI 开启对话';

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
  String get searchNoResults => '未找到匹配的对话';

  @override
  String get searchMessages => '搜索消息';

  @override
  String get messageSearchHint => '搜索当前对话内容';

  @override
  String get messageSearchNoResults => '未找到匹配的消息';

  @override
  String get createNewConversation => '创建新对话';

  @override
  String get aiAssistant => 'AI 助手';

  @override
  String get startChatting => '开启新的 AI 对话';

  @override
  String get pleaseConfigureAPI => '请先完成 API 配置以开始对话';

  @override
  String get settingsButton => '设置';

  @override
  String get needConfiguration => '尚未完成配置';

  @override
  String get configureAPIPrompt => '请前往「设置」配置 API 端点与密钥';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确定';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get ok => '确定';

  @override
  String get goToSettings => '前往设置';

  @override
  String get clearConversation => '清空当前对话';

  @override
  String get clearConversationConfirm => '确定要清空当前对话中的全部消息吗？此操作无法撤销。';

  @override
  String get deleteConversation => '删除对话';

  @override
  String deleteConversationConfirm(String title) {
    return '确定要删除对话「$title」吗？此操作无法撤销。';
  }

  @override
  String get editConversationTitle => '编辑对话标题';

  @override
  String get enterConversationTitle => '请输入对话标题';

  @override
  String get saveFailed => '保存失败';

  @override
  String get exportSettings => '导出设置';

  @override
  String get exportSuccess => '导出成功';

  @override
  String exportLocation(String location, String path) {
    return '设置已导出至$location：\n$path';
  }

  @override
  String get exportSaved => '已保存至指定位置';

  @override
  String get exportFailed => '导出失败';

  @override
  String exportError(String error) {
    return '导出设置失败：$error\n\n请确认应用已获得存储权限，并检查设备剩余存储空间。';
  }

  @override
  String get importConversation => '导入对话';

  @override
  String get conversationImportSuccess => '对话导入成功。';

  @override
  String get conversationImportFailed => '导入对话失败';

  @override
  String get conversationImportInvalid => '无效的 LumenFlow 对话文件。';

  @override
  String get importSettings => '导入设置';

  @override
  String get importSettingsConfirm => '导入操作将覆盖当前设置，确定继续吗？';

  @override
  String get importSuccess => '导入成功';

  @override
  String get settingsImported => '设置导入成功。';

  @override
  String get exportFullBackup => '完整数据备份';

  @override
  String get exportFullBackupDesc => '导出全部对话、记忆、全局记忆、角色卡、附件、个人资料与设置（含 API 密钥）';

  @override
  String get importFullBackup => '从完整备份恢复';

  @override
  String get importFullBackupDesc => '从 .lumenflow 完整备份文件还原全部本地数据';

  @override
  String get importFullBackupConfirm => '此操作将覆盖本地全部对话、记忆、全局记忆、自定义角色卡、附件与设置（API 密钥将自动存入系统加密凭据库）。确定继续恢复吗？';

  @override
  String get fullBackupInProgress => '正在创建完整备份…';

  @override
  String get fullBackupRestoring => '正在恢复完整备份…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return '已恢复 $conversations 条对话、$memories 条全局记忆，以及全部附件、角色卡与设置。建议重启应用以完成界面同步。';
  }

  @override
  String get importFailed => '导入失败';

  @override
  String importError(String error) {
    return '导入设置失败：$error';
  }

  @override
  String get error => '错误';

  @override
  String get responseInterrupted => '生成已中断，应用可能曾意外退出';

  @override
  String get yesterday => '昨天';

  @override
  String daysAgo(int days) {
    return '$days 天前';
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
  String get apiType => 'API 类型';

  @override
  String get apiEndpoint => 'API 端点';

  @override
  String get apiEndpointPlaceholder => '请输入 API 端点地址';

  @override
  String get apiKey => 'API 密钥';

  @override
  String get apiKeyPlaceholder => '请输入 API 密钥';

  @override
  String get modelSettings => '模型设置';

  @override
  String get model => '模型';

  @override
  String get modelPlaceholder => '请输入模型名称';

  @override
  String get maxTokens => '最大输出 Token 数';

  @override
  String get maxTokensPlaceholder => '请输入最大 Token 数';

  @override
  String get maxTokensDesc => '限制单次回复的最大 Token 长度，建议设置为 6000–10000';

  @override
  String get systemPrompt => '系统提示词';

  @override
  String get systemPromptPlaceholder => '请输入系统提示词';

  @override
  String get systemPromptDesc => '定义模型的全局行为准则，例如：始终使用中文回复';

  @override
  String get temperature => '温度';

  @override
  String get temperatureDesc => '控制生成结果的随机性（0.0–2.0）。数值越低越严谨稳定，越高越具创造性';

  @override
  String get historyConversation => '历史对话';

  @override
  String get enableHistory => '启用历史对话';

  @override
  String get enableHistoryDesc => '开启后，模型将结合历史上下文生成更连贯的回复';

  @override
  String get historyRounds => '历史对话轮数';

  @override
  String get historyRoundsPlaceholder => '请输入历史对话轮数';

  @override
  String get historyRoundsDesc => '保留的历史对话轮数（建议 20–60 轮），设置过大可能超出模型上下文限制';

  @override
  String get memoryCompression => '记忆压缩';

  @override
  String get memoryCompressionDesc => '自动提炼长对话的关键脉络、约定与已否决方案，仅存储于本地设备';

  @override
  String get memoryCompressing => '正在整理对话记忆…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return '正在整理对话记忆（$current/$total）…';
  }

  @override
  String get memoryCompressionFailed => '记忆整理失败，本次将沿用已有记忆';

  @override
  String get viewMemory => '查看记忆';

  @override
  String get memoryViewerTitle => '对话记忆';

  @override
  String get memoryViewerRoleplayTitle => '角色记忆';

  @override
  String get memoryViewerEmptyTitle => '暂无对话记忆';

  @override
  String get memoryViewerEmptyDesc => '当对话超出上下文原文窗口时，系统将自动提炼关键脉络、约定与已否决方案。';

  @override
  String get memoryViewerSummary => '上下文摘要';

  @override
  String get memoryViewerEmotionalState => '当前关系与情绪';

  @override
  String get memoryViewerFacts => '核心约定与事实';

  @override
  String get memoryViewerSupersededFacts => '已废止的约定';

  @override
  String get memoryViewerRejected => '已否决方案';

  @override
  String get memoryViewerReopened => '重新讨论中';

  @override
  String memoryViewerUpdatedAt(String time) {
    return '更新于 $time';
  }

  @override
  String get memoryViewerLocalOnly => '对话记忆仅存储于本地设备，随会话进程自动更新。';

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
  String get memoryKindRejected => '已否决';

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
  String get memoryViewerRoleplayUnresolved => '待续事项';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages 条消息 · 约 $minutes 分钟';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => '随着对话推进，此处将自动记录情绪状态、关系阶段、当前场景、角色状态及待续事项。';

  @override
  String get memoryTools => '记忆工具';

  @override
  String get memoryToolsAuto => '自动';

  @override
  String get memoryNoteToolName => '记忆便签';

  @override
  String get memoryNoteToolDesc => '在对话过程中记录重要约定、事实、情绪转折与已否决方案，并于下次维护时合并至记忆。';

  @override
  String get memoryRecallToolName => '记忆检索';

  @override
  String get memoryRecallToolDesc => '按关键词检索超出原文窗口的历史消息与完整记忆记录。';

  @override
  String get conversationTitle => '对话标题';

  @override
  String get autoGenerateTitle => '自动生成标题';

  @override
  String get autoGenerateTitleDesc => '对话达到指定轮数后，根据上下文内容自动生成会话标题';

  @override
  String get generateTiming => '生成时机';

  @override
  String get generateTimingDesc => '设定触发自动生成标题所需的对话轮数';

  @override
  String get rounds => '轮';

  @override
  String get appearance => '应用外观';

  @override
  String get followSystem => '跟随系统设置';

  @override
  String get followSystemDesc => '自动适配系统外观模式';

  @override
  String get appColor => '外观模式';

  @override
  String get lightMode => '浅色模式';

  @override
  String get darkMode => '深色模式';

  @override
  String followSystemSetting(String mode) {
    return '跟随系统（当前：$mode）';
  }

  @override
  String get selectColorMode => '选择外观模式';

  @override
  String get commonApiEndpoints => '常用 API 端点';

  @override
  String get commonApiEndpointsContent => 'OpenAI：https://api.openai.com/v1\n\nDeepSeek：https://api.deepseek.com\n\n阿里云百炼：https://dashscope.aliyuncs.com/api/v1\n\n请根据所使用的 AI 服务提供商填写对应的端点地址。';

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
  String get licenses => '开源许可';

  @override
  String get sponsor => '赞助';

  @override
  String get sponsorDesc => '若本应用对您有所帮助，欢迎扫码赞助以支持持续开发与维护';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => '本应用仅供学习与研究用途';

  @override
  String get copyrightTerms => '使用前请确保遵守相应 AI 服务提供商的服务条款';

  @override
  String get pickAvatarFailed => '选择头像失败';

  @override
  String get takePhotoFailed => '拍照失败';

  @override
  String get selectAvatar => '选择头像';

  @override
  String get selectFromGallery => '从相册选择';

  @override
  String get takePhoto => '拍照';

  @override
  String get tapToChangeAvatar => '点击更换头像';

  @override
  String get avatarFrame => '头像框';

  @override
  String get avatarFrameSubtitle => '选择头像装饰样式，更改将全局即时生效';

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
  String get usernameHint => 'AI 将在对话中使用此名称称呼您';

  @override
  String get enterYourUsername => '请输入用户名';

  @override
  String get gender => '性别';

  @override
  String get genderHint => '请选择性别';

  @override
  String get male => '男';

  @override
  String get female => '女';

  @override
  String get aboutUserProfileContent => '• 头像：支持选用照片或表情作为头像，展示于对话界面\n• 用户名：AI 将在对话中使用此名称称呼您\n• 隐私保护：所有个人资料仅存储于本地设备，不会上传至任何服务器';

  @override
  String get selectPresetRole => '选择预设角色';

  @override
  String get selectPresetRoleMessage => '选择预设角色以应用对应的系统提示词';

  @override
  String get closePresetMode => '退出角色模式';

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
  String get selectInterfaceLanguage => '选择界面显示语言';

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
  String get toolNameForgetGlobalMemory => '移除全局记忆';

  @override
  String get toolNameRecallOtherChats => '检索其他对话';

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
    return '所选文件总大小（$size）超出 $limit 限制，请重新选择较小的文件。';
  }

  @override
  String get fileTooLargeWarning => '文件大小提示';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return '以下文件超出 $limit 大小限制，可能无法正常解析：\n\n$files\n\n是否继续上传？';
  }

  @override
  String get noValidFiles => '无有效文件';

  @override
  String get noValidFilesMessage => '未能成功处理所选文件，请检查后重试。';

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
  String get unknownMimeType => '未知类型';

  @override
  String get configureApiKeyFirst => '请先在「设置」中配置 API 密钥';

  @override
  String get messageInputPlaceholder => '输入消息…';

  @override
  String get configureApiSettingsFirst => '请先完成 API 配置';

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
  String get enableGlobalMemoryDesc => '仅在普通对话中跨会话维护长期偏好，并支持按需检索其他历史对话（角色扮演模式自动隔离）';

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
  String get globalMemoryEmptyDesc => '在普通对话中提及的长期偏好、项目背景与约束规则将跨会话自动记录并去重整理，您亦可随时手动添加或编辑。';

  @override
  String get globalMemoryAdd => '添加记忆';

  @override
  String get globalMemoryEdit => '编辑记忆';

  @override
  String get globalMemoryContentPlaceholder => '请输入需跨对话长期保留的偏好、背景、项目或规则';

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
  String get globalMemoryDeduplicate => '智能去重整理';

  @override
  String get globalMemoryDeduplicating => '正在执行去重整理…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return '整理完成：合并更新 $updated 条，清理重复 $deleted 条';
  }

  @override
  String get globalMemoryDeduplicateNoChange => '当前全局记忆条目均无重复，无需合并整理';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return '去重整理失败：$error';
  }

  @override
  String get globalMemoryClearAll => '清空全部记忆';

  @override
  String get globalMemoryClearConfirm => '确定要清空全部跨对话全局记忆吗？此操作无法撤销。';

  @override
  String get globalMemoryDeleteConfirm => '确定要删除该条全局记忆吗？';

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
  String get languageNameRu => '俄语';

  @override
  String get languageNameFr => '法语';

  @override
  String get languageNameDe => '德语';

  @override
  String get languageNamePt => '葡萄牙语';

  @override
  String get languageNameAr => '阿拉伯语';

  @override
  String requestTimeout(String error) {
    return '请求超时：服务器响应时间过长，请检查网络连接或稍后重试。详情：$error';
  }

  @override
  String networkConnectionFailed(String error) {
    return '网络连接失败：无法连接至目标服务器，请检查网络连接。详情：$error';
  }

  @override
  String securityConnectionFailed(String error) {
    return '安全连接失败：SSL/TLS 握手失败，请检查系统时间或网络设置。详情：$error';
  }

  @override
  String connectionError(String error) {
    return '连接错误：网络连接异常，请检查网络配置。详情：$error';
  }

  @override
  String httpProtocolError(String error) {
    return 'HTTP 协议错误：请求未能正常处理，请稍后重试。详情：$error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return '网络通信失败：$error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return '文件「$fileName」不存在或已被删除';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return '文件「$fileName」（$fileSize）超出大小限制，无法处理';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return '处理文件「$fileName」失败：$error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return '文件：$fileName（$fileSize）\n内容：\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return '附件：$fileName（$fileSize，$mimeType）— 无法读取内容';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return '附件：$fileName（$fileSize，$mimeType）';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return '附件总大小超出 $limit MB 限制';
  }

  @override
  String get providerInvalidResponseFormat => 'API 返回的响应格式无效';

  @override
  String providerApiError(String message, int statusCode) {
    return 'API 错误：$message（状态码：$statusCode）';
  }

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
  String get platformAndModel => '模型与平台';

  @override
  String get addPlatform => '添加平台';

  @override
  String get platformNamePlaceholder => '平台名称';

  @override
  String get endpointPlaceholder => 'API 端点地址';

  @override
  String get current => '当前';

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
    return '刷新模型列表失败：$error';
  }

  @override
  String get deletePlatform => '删除平台';

  @override
  String deletePlatformConfirm(String name) {
    return '确定要删除平台「$name」吗？';
  }

  @override
  String get add => '添加';

  @override
  String get exportConversation => '导出对话';

  @override
  String get exportFormat => '导出格式';

  @override
  String get exportFormatTxt => '纯文本 (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => '对话导出成功';

  @override
  String get exportConversationFailed => '对话导出失败';

  @override
  String exportConversationError(String error) {
    return '导出对话失败：$error';
  }

  @override
  String get exportConversationTitle => '对话标题：';

  @override
  String get exportCreatedTime => '创建时间：';

  @override
  String get exportUpdatedTime => '更新时间：';

  @override
  String get exportMessageCount => '消息数量：';

  @override
  String get exportReasoningProcess => '[思考过程]';

  @override
  String exportAttachments(int count) {
    return '[附件：$count 个]';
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
  String get enableNotificationDesc => '在 AI 回复生成完成后推送系统通知';

  @override
  String get dataManagement => '数据管理';

  @override
  String get liveUpdateAIResponse => '回复';

  @override
  String get enableLiveUpdate => '实时更新';

  @override
  String get enableLiveUpdateDesc => '在 AI 生成回复期间显示 Android 16+ 实时更新通知';

  @override
  String get liveUpdateThinking => '正在思考…';

  @override
  String get liveUpdateThinkingShort => '思考中';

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
  String get liveUpdatePermissionDesc => '尚未授予实时更新通知权限，点击前往系统设置开启';

  @override
  String get languageChanged => '语言已更改';

  @override
  String get restartAppToApplyLanguage => '界面语言已变更，重启应用后生效';

  @override
  String get copyMessage => '复制消息';

  @override
  String get copySuccess => '已复制到剪贴板';

  @override
  String copyError(String error) {
    return '复制失败：$error';
  }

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
  String get aiResponseDisclaimer => '内容由 AI 生成，仅供参考，请仔细甄别';

  @override
  String get credits => '鸣谢';

  @override
  String get creditsMainDeveloper => '主要开发者';

  @override
  String get creditsAppImprovementSuggestions => '产品改进建议';

  @override
  String get creditsAppImprovementAndCode => '功能改进与代码贡献';

  @override
  String get creditsBugTestingAndCode => '测试反馈与代码贡献';

  @override
  String get creditsDescription => '衷心感谢以下贡献者对本项目的支持与贡献：';

  @override
  String get contributors => '贡献者';

  @override
  String get editMessage => '编辑消息';

  @override
  String get regenerateResponse => '重新生成回复';

  @override
  String get resubmit => '重新提交';

  @override
  String get editMessageHint => '编辑消息内容';

  @override
  String get confirmEdit => '确认编辑';

  @override
  String get editMessageDialogTitle => '编辑消息';

  @override
  String get regenerateConfirm => '确定要重新生成该条回复吗？';

  @override
  String get continueGeneration => '继续生成';

  @override
  String get continueGenerationPrompt => '请从这条回复中断的地方继续生成，不要重复已经写过的内容。';

  @override
  String get forkConversation => '从此处分支';

  @override
  String get deleteMessage => '删除消息';

  @override
  String get deleteMessageConfirm => '确定要删除该条消息吗？';

  @override
  String get messageOptions => '消息选项';

  @override
  String get presetIssuesTitle => '预设加载问题';

  @override
  String presetIssuesCount(int count) {
    return '$count 项配置异常，点击查看';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return '未找到内置预设文件（已检索语言：$locales）';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return '用户预设配置文件已损坏，原文件已备份至 $backup';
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
    return '部分用户预设条目无法解析：$detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return '用户预设保存失败：$detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return '旧版预设备份失败，已中止数据迁移：$detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return '用户预设配置文件已损坏，且自动备份失败：$detail';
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
  String get importXmlHint => '点击右上角「+」按钮导入预设文件';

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
  String get presetImportErrorTitle => '角色卡导入失败';

  @override
  String get presetImportErrorEmpty => '文件内容为空。';

  @override
  String get presetImportErrorTooLarge => '文件大小超出 200 KB 上限。';

  @override
  String get presetImportErrorInvalidUtf8 => '文件不是有效的 UTF-8 编码文本。';

  @override
  String get presetImportErrorInvalidXml => 'XML 格式错误。';

  @override
  String get presetImportErrorInvalidRoot => '根节点必须是 <system_instruction>。';

  @override
  String get presetImportWarningNameMissing => '未检测到 <role_name> 标签，将使用文件名作为角色名称。';

  @override
  String get presetImportDuplicateTitle => '角色卡已存在';

  @override
  String presetImportDuplicateMessage(String name) {
    return '预设库中已存在「$name」，是否继续导入？';
  }

  @override
  String get presetImportAnyway => '继续导入';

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
  String get presetFilterNoResults => '未找到符合筛选条件的预设';

  @override
  String get presetDuplicate => '创建个人副本';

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
  String get includePresetCardHint => '可能包含自定义或私密设定，仅对 JSON 与 LumenFlow 格式生效';

  @override
  String get importPresetSnapshotTitle => '导入角色卡';

  @override
  String importPresetSnapshotMessage(String name) {
    return '确定要导入角色卡「$name」吗？';
  }

  @override
  String presetTokenEstimate(int count) {
    return '约 $count tokens';
  }

  @override
  String get presetTokenWarning => '超过 4000 Tokens：每轮对话均会携带此内容，可能增加上下文消耗。';

  @override
  String get presetTokenStrongWarning => '超过 8000 Tokens：建议精简设定内容，以控制 Token 消耗与响应延迟。';

  @override
  String get deletePresetDialogTitle => '删除预设';

  @override
  String deletePresetConfirm(String presetName) {
    return '确定要删除预设「$presetName」吗？';
  }

  @override
  String importFailedError(String error) {
    return '导入失败：$error';
  }

  @override
  String deleteFailedError(String error) {
    return '删除失败：$error';
  }

  @override
  String get filePathError => '无法获取文件路径';

  @override
  String get unsupportedFileType => '不支持的文件类型';

  @override
  String get authorLabel => '作者：';

  @override
  String get versionLabel => '版本：';

  @override
  String loadPresetsFailed(String error) {
    return '加载预设失败：$error';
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
  String get selectBackgroundImageDesc => '自定义对话界面的背景图片';

  @override
  String get currentBackgroundImage => '已设置背景图片';

  @override
  String get clear => '清除';

  @override
  String get backgroundOpacity => '背景透明度';

  @override
  String get backgroundOpacityDesc => '调节背景图片的视觉透明度';

  @override
  String get selectImageFailed => '选择图片失败';

  @override
  String get clearBackgroundImage => '清除背景图片';

  @override
  String get clearBackgroundImageConfirm => '确定要清除背景图片吗？';

  @override
  String get birthday => '生日';

  @override
  String get birthdayHint => '请选择生日';

  @override
  String get selectBirthday => '选择生日';

  @override
  String get toolManagement => '工具管理';

  @override
  String get promptTools => '工具';

  @override
  String get addTimeToPrompt => '时间';

  @override
  String get addTimeToPromptDesc => '获取当前日期与时间信息';

  @override
  String get builtinCalculator => '计算器';

  @override
  String get builtinCalculatorDesc => '执行数学与算术运算';

  @override
  String get builtinTextTools => '文本工具';

  @override
  String get builtinTextToolsDesc => '执行文本差异对比与字数统计';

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
  String get builtinUserProfileDesc => '授权模型按需读取您的称呼、性别与生日';

  @override
  String get builtinUnitConvert => '单位换算';

  @override
  String get builtinUnitConvertDesc => '支持长度、质量、温度等常用单位换算';

  @override
  String get builtinCurrencyConvert => '货币汇率换算';

  @override
  String get builtinCurrencyConvertDesc => '聚合银联、Visa 与 Mastercard 每日参考汇率进行换算与比价';

  @override
  String get worldInfo => '世界书';

  @override
  String get worldInfoBackground => '世界背景';

  @override
  String get worldInfoInjectionNotice => '以下内容是世界书背景资料，不是用户发言。请自然使用，不要逐字复述。';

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
  String get worldInfoNoMatches => '暂无命中的条目';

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
  String get presetDetailNoWorldInfo => '该角色卡未配置世界书。';

  @override
  String get presetDetailNoIllustration => '无立绘';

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
  String get notificationsDataAbout => '系统与数据';

  @override
  String get characters => '角色预设';

  @override
  String get mcpServers => 'MCP 服务器';

  @override
  String get addMcpServer => '添加 MCP 服务器';

  @override
  String get deleteMcpServer => '删除 MCP 服务器';

  @override
  String get mcpServerName => '服务器名称';

  @override
  String get mcpServerUrl => '服务器地址 (URL)';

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
  String get mcpPlatformUnsupported => '当前平台暂不支持工具调用，请切换至支持工具调用的服务提供商。';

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
  String get growthEndingBadge => '结局';

  @override
  String get growthCustomNickname => '专属称呼';

  @override
  String get growthMetricsSection => '成长指标';

  @override
  String get growthMilestonesSection => '成长里程碑';

  @override
  String get growthMilestonesEmpty => '暂未达成阶段里程碑，随对话推进将自动记录。';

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
  String get growthResetConfirm => '确定将当前对话的阶段、成长指标与里程碑重置为初始状态吗？对话消息将被保留。';

  @override
  String get growthMemoryCompressionOffHint => '自动成长需开启「记忆压缩」功能后生效，当前仍支持手动切换阶段。';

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
  String growthUnlockedProgress(int unlocked, int total) {
    return '已解锁 $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => '模拟阶段';

  @override
  String get growthPlaythroughNote => '成长进度仅保存于当前对话，新建对话将从初始阶段开始。';

  @override
  String get growthManualSwitchReason => '手动切换阶段';

  @override
  String get growthLockedBadge => '已锁定';

  @override
  String get builtinWebSearch => '网页搜索与抓取';

  @override
  String get builtinWebSearchDesc => '通过已配置的搜索引擎检索网页信息并提取页面正文';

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
  String get studioNoDrafts => '暂无本地草稿，编辑过程中将自动保存。';

  @override
  String get studioCurrentDraftSuffix => '（当前）';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return '更新于 $month/$day $time';
  }

  @override
  String get studioEditModeSection => '编辑模式';

  @override
  String get studioEditModeFooter => '结构化表单将自动生成标准 <system_instruction> XML；切换至原始模式可直接编辑或粘贴 XML / TXT 源码。';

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
  String get studioVisualAssetsFooter => '支持 PNG、JPG 与 WebP 格式，系统将自动规范化尺寸与体积（头像建议 1:1 比例，立绘建议采用竖版透明背景 PNG）。';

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
  String get studioWorldInfoEmptyEntries => '暂无世界书条目，请点击右上角「新增条目」创建。';

  @override
  String get studioWorldInfoNoMatch => '未找到匹配的条目。';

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
  String get studioGrowthIntimacyDesc => '语义判定说明（供模型参考）';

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
  String get studioGrowthMetricHideSwitch => '对用户隐藏数值';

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
  String get studioWiUnlockHidden => '未解锁前对用户隐藏（防剧透）';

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
  String get studioGrowthTransitionBeatPh => '阶段跃迁时供模型参考的剧情演绎提示';

  @override
  String get studioGrowthTransitionInvalid => '请填写合法的小写 ID、选择目标阶段，并至少设置一条数值门槛或叙事触发条件。';

  @override
  String get studioGrowthTransitionNoTarget => '请先创建至少 2 个阶段后再添加跃迁分支。';

  @override
  String get studioRawToStructuredConfirmTitle => '切换为结构化表单？';

  @override
  String get studioRawToStructuredConfirmMessage => '当前源码不符合标准 <system_instruction> XML 规范或存在语法错误。切换至结构化表单将沿用此前表单内容并覆盖当前源码，是否继续？';

  @override
  String get studioRawToStructuredConfirmAction => '继续切换';

  @override
  String get studioWiPosSystem => '系统注入';

  @override
  String get studioCopySuffix => '（副本）';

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
  String get studioClearFormConfirm => '确定要清空当前全部表单内容、世界书、成长配置及图片资产吗？此操作无法撤销。';

  @override
  String studioValidationFailed(String error) {
    return '配置校验未通过：$error';
  }

  @override
  String get studioGrowthTextTooLong => '字段超出长度上限（名称 ≤ 80 字、说明/简述/触发 ≤ 300 字、覆写 ≤ 2000 字、亲密度名称 ≤ 40 字）。';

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
  String get lumenflowPassphraseRequired => '此备份文件已加密，请输入口令';

  @override
  String get lumenflowInvalidPassphrase => '口令错误，或备份文件已损坏';

  @override
  String get backupPassphraseSetTitle => '设置备份加密口令';

  @override
  String get backupPassphraseSetMessage => '请为备份文件设置加密口令，以保护您的 API 密钥与隐私数据。请妥善保管该口令，遗失后将无法恢复备份。';

  @override
  String get backupPassphrasePlaceholder => '请输入加密口令（至少 6 位）';

  @override
  String get backupPassphraseConfirmPlaceholder => '请再次输入加密口令';

  @override
  String get backupPassphraseTooShort => '口令长度至少为 6 位';

  @override
  String get backupPassphraseMismatch => '两次输入的口令不一致';

  @override
  String get backupPassphraseEnterTitle => '输入备份口令';

  @override
  String get backupPassphraseEnterMessage => '该备份文件已加密，请输入导出时设置的加密口令以继续。';

  @override
  String get backupPassphraseEnterPlaceholder => '请输入加密口令';

  @override
  String get backupPassphraseEmpty => '请输入加密口令';

  @override
  String get backupPassphraseUnlock => '解锁并继续';

  @override
  String get backupPassphraseEncryptAndExport => '加密并导出';

  @override
  String get skillsSectionTitle => 'AI 技能';

  @override
  String get skillsSectionFooter => '导入 SKILL.md 或技能包后，AI 将在对话中按需自动调用对应技能与参考资料。';

  @override
  String get skillsImportAction => '导入技能（SKILL.md / ZIP）';

  @override
  String skillsImportSuccess(String name) {
    return '已导入技能「$name」';
  }

  @override
  String get skillsImportFailed => '导入技能失败';

  @override
  String get skillsImportInvalidFormat => '未能识别有效的技能文件，请确认所选文件为 SKILL.md 或包含 SKILL.md 的 ZIP 技能包。';

  @override
  String get skillsImportMissingSkillFile => '压缩包内未找到 SKILL.md 文件。';

  @override
  String get skillsImportAmbiguousSkillFile => '压缩包内包含多个 SKILL.md 文件，请确保每次仅导入单个技能包。';

  @override
  String get skillsImportTooLarge => '技能文件体积超过 10 MB 限制，无法导入。';

  @override
  String get skillsImportUnsafePath => '技能压缩包内包含不安全的文件路径，已拒绝导入。';

  @override
  String get skillsOverwriteTitle => '技能已存在';

  @override
  String skillsOverwriteConfirm(String name) {
    return '已存在同名技能「$name」，是否使用新文件覆盖更新？';
  }

  @override
  String get skillsOverwriteAction => '覆盖更新';

  @override
  String get skillsDeleteTitle => '删除技能';

  @override
  String skillsDeleteConfirm(String name) {
    return '确定要删除技能「$name」及其附带参考资料吗？此操作无法撤销。';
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
  String get accentColorDesc => '选择应用主题色，更改将即时生效';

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

  @override
  String get builtinShell => '终端命令';

  @override
  String builtinShellDesc(String shells) {
    return '在本地终端执行命令，每次运行前需经您确认（$shells）';
  }

  @override
  String get builtinShellUnavailable => '未检测到可用终端（Windows 需安装 PowerShell 7+ 或 Git Bash）';

  @override
  String get shellApprovalTitle => '允许执行终端命令？';

  @override
  String get shellApprovalShellLabel => '终端';

  @override
  String get shellApprovalCwdLabel => '工作目录';

  @override
  String get shellApprovalCommandLabel => '待执行命令';

  @override
  String get shellApprovalWarning => '该命令将在您的本机执行，请核对内容后再确认运行。';

  @override
  String get shellApprovalRun => '运行';

  @override
  String get shellApprovalDeny => '拒绝';

  @override
  String get toolApprovalAllowOnce => '仅本次允许';

  @override
  String get toolApprovalAllowConversation => '本对话允许此工具';

  @override
  String get mcpApprovalTitle => '允许调用外部工具？';

  @override
  String get mcpApprovalServerLabel => '服务器';

  @override
  String get mcpApprovalToolLabel => '工具';

  @override
  String get mcpApprovalRiskDestructive => '高危操作';

  @override
  String get mcpApprovalRiskReadOnly => '只读';

  @override
  String get mcpApprovalRiskExternal => '外部调用';

  @override
  String get mcpApprovalWarning => '该工具由外部 MCP 服务器提供，请核对参数后再确认调用。';

  @override
  String get mcpApprovalDestructiveWarning => '该工具声明为破坏性操作，可能删除或覆盖数据，请仔细核对参数。';

  @override
  String get phoneLinkTitle => '手机连接';

  @override
  String get phoneLinkHostSection => '桌面端连接服务';

  @override
  String get phoneLinkLanOnlyNote => '仅支持同一局域网（Wi-Fi）内直连通信，全程采用 X25519 密钥交换与 AES-256-GCM 端到端加密。';

  @override
  String get phoneLinkEnableHost => '启用局域网连接服务';

  @override
  String get phoneLinkEnableHostDesc => '启用后，移动端可通过扫描二维码或输入配对码与当前桌面端建立连接';

  @override
  String phoneLinkHostRunning(String address) {
    return '服务运行中 · $address';
  }

  @override
  String get phoneLinkPairingSection => '设备配对';

  @override
  String get phoneLinkPairingCodeLabel => '6 位一次性配对码（有效期 5 分钟）';

  @override
  String get phoneLinkRefreshCode => '重新生成配对码';

  @override
  String get phoneLinkPairedDevices => '已配对设备';

  @override
  String get phoneLinkNoPairedDevices => '暂无已配对设备。请在移动端扫描上方二维码，或输入 6 位配对码完成配对。';

  @override
  String get phoneLinkConnected => '已连接';

  @override
  String get phoneLinkConnecting => '正在连接…';

  @override
  String get phoneLinkDisconnected => '未连接';

  @override
  String get phoneLinkScanSection => '二维码配对';

  @override
  String get phoneLinkScanQr => '扫描桌面端配对二维码';

  @override
  String get phoneLinkScanHint => '请将桌面端「手机连接」页面中的配对二维码对准取景框';

  @override
  String get phoneLinkInvalidQr => '未能识别有效的 LumenFlow 配对二维码';

  @override
  String get phoneLinkManualSection => '手动配对';

  @override
  String get phoneLinkHostIpPlaceholder => '桌面端局域网 IP 地址（例如 192.168.1.10）';

  @override
  String get phoneLinkPortPlaceholder => '端口号';

  @override
  String get phoneLinkCodePlaceholder => '6 位配对码';

  @override
  String get phoneLinkPairConnect => '配对并连接';

  @override
  String get phoneLinkConnectedHostSection => '已配对桌面端';

  @override
  String get phoneLinkConnect => '连接';

  @override
  String get phoneLinkDisconnect => '断开连接';

  @override
  String get phoneLinkUnpair => '解除配对';

  @override
  String get phoneLinkRemoteSection => '协同与远程执行';

  @override
  String get phoneLinkRemoteExecution => '由桌面端执行对话';

  @override
  String get phoneLinkRemoteExecutionDesc => '启用后，移动端发起的对话将交由桌面端执行，并复用其模型配置、终端命令、桌面控制与 MCP 工具；需授权的操作仍由您在移动端确认';

  @override
  String get phoneLinkSyncSection => '局域网全量同步';

  @override
  String get phoneLinkSyncPullTitle => '从桌面端拉取至当前设备';

  @override
  String get phoneLinkSyncPullDesc => '将桌面端的全部对话、记忆、角色卡与设置同步并覆盖至当前设备';

  @override
  String get phoneLinkSyncPullConfirm => '此操作将使用桌面端的完整数据覆盖当前设备的对话、记忆、角色卡与设置，确认继续吗？';

  @override
  String get phoneLinkSyncPushTitle => '从当前设备推送至桌面端';

  @override
  String get phoneLinkSyncPushDesc => '将当前设备的全部对话、记忆、角色卡与设置同步并覆盖至桌面端';

  @override
  String get phoneLinkSyncPushConfirm => '此操作将使用当前设备的完整数据覆盖桌面端的对话、记忆、角色卡与设置，确认继续吗？';

  @override
  String get phoneLinkSyncSuccess => '同步完成';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return '已向桌面端同步 $conversations 条对话、$memories 条全局记忆，以及全部附件、角色卡与设置。';
  }

  @override
  String get phoneLinkSendHandoff => '将当前对话接力至对端设备';

  @override
  String get phoneLinkHandoffSent => '已将当前对话发送至对端设备。';

  @override
  String get phoneLinkHandoffReceivedTitle => '收到跨设备对话接力';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return '来自「$device」的对话「$title」已同步，是否立即打开并继续对话？';
  }

  @override
  String get phoneLinkHandoffOpenNow => '立即打开';

  @override
  String get phoneLinkAutoSync => '跨设备实时同步对话';

  @override
  String get phoneLinkAutoSyncDesc => '处于同一局域网时，桌面端与移动端实时双向同步当前对话，重新连接后自动同步最新记录';

  @override
  String get builtinComputerUse => '桌面控制（Computer Use）';

  @override
  String builtinComputerUseDesc(String backend) {
    return '授权模型截取屏幕并执行键鼠操作，需经您确认后运行（$backend）';
  }

  @override
  String get builtinComputerUseUnavailable => '未检测到可用的桌面控制后端（Linux 需安装 xdotool 与 scrot 或 grim）';

  @override
  String get computerUseApprovalTitle => '允许执行桌面控制操作？';

  @override
  String get computerUseApprovalTargetLabel => '目标环境';

  @override
  String get computerUseApprovalActionLabel => '待执行操作';

  @override
  String get computerUseApprovalControlBadge => '桌面操控';

  @override
  String get computerUseApprovalWarning => '该操作将在您的桌面端截取屏幕或模拟键鼠输入，请核对参数后再确认执行；执行期间可随时点击「停止」中止。';

  @override
  String get computerUsePreviewTitle => '桌面画面';

  @override
  String get computerUseTakeControl => '接管控制';

  @override
  String get computerUseActionScreenshot => '截取当前桌面画面';

  @override
  String get computerUseActionClick => '点击画面位置';

  @override
  String get computerUseActionDrag => '拖拽画面元素';

  @override
  String get computerUseActionMove => '移动光标至';

  @override
  String get computerUseActionScroll => '滚动当前界面';

  @override
  String get computerUseActionType => '输入文本';

  @override
  String get computerUseActionKey => '按下按键';

  @override
  String get computerUseActionHotkey => '触发快捷键';

  @override
  String get computerUseActionWait => '等待界面响应';

  @override
  String get thinkingDisplaySection => '思考过程';

  @override
  String get autoExpandThinking => '默认展开思考过程';

  @override
  String get autoExpandThinkingDesc => '开启后，回复中的思考过程与工具调用记录将自动展开；关闭则默认收起，可随时点击查看';

  @override
  String get imageGenerationSection => '图像生成';

  @override
  String get gptImageLowModeration => '宽松内容审核';

  @override
  String get gptImageLowModerationDesc => '为 GPT Image 系列模型启用较低的内容过滤级别，仅适用于 GPT Image 模型';

  @override
  String get builtinImageGeneration => '图像生成';

  @override
  String get builtinImageGenerationDesc => '允许对话模型按需自动调用图像模型创建或编辑图像';

  @override
  String get imageGenerationTargetTitle => '默认图像模型';

  @override
  String get imageGenerationTargetAuto => '自动选择';

  @override
  String get imageGenerationModelPlaceholder => '留空则自动匹配，或输入指定模型名称';

  @override
  String get webSearchSettingsTitle => '网页搜索设置';

  @override
  String get webSearchDirectEnginesSection => '直连搜索引擎';

  @override
  String get webSearchApiEnginesSection => '搜索接口与自定义实例';

  @override
  String get webSearchApiKeyLabel => 'API 密钥';

  @override
  String get webSearchApiKeyPlaceholder => '请输入 API 密钥';

  @override
  String get webSearchGoogleCxLabel => '搜索引擎 ID';

  @override
  String get webSearchGoogleCxPlaceholder => '请输入自定义搜索引擎 ID';

  @override
  String get webSearchSearxngUrlLabel => '实例地址';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => '已配置';

  @override
  String get webSearchEngineNeedsConfig => '需配置';

  @override
  String get webSearchAtLeastOneEngine => '请至少启用一个可用的搜索引擎。';

  @override
  String get webSearchEngineBingDesc => '覆盖全球与中文网页内容';

  @override
  String get webSearchEngineBaiduDesc => '侧重中文网页与本土信息检索';

  @override
  String get webSearchEngineDuckDuckGoDesc => '注重隐私的全球网页检索';

  @override
  String get webSearchEngineYahooDesc => '国际综合网页检索';

  @override
  String get webSearchEngineSogouDesc => '中文网页与资讯检索';

  @override
  String get webSearchEngineWikipediaDesc => '百科词条与公开知识检索';

  @override
  String get webSearchEngineGoogleCseDesc => 'Google 官方自定义搜索接口';

  @override
  String get webSearchEngineSerperDesc => '获取 Google 实时搜索结果';

  @override
  String get webSearchEngineTavilyDesc => '面向问答与研究场景的搜索接口';

  @override
  String get webSearchEngineBraveDesc => '独立索引的隐私搜索接口';

  @override
  String get webSearchEngineExaDesc => '面向技术文档与语义检索的搜索接口';

  @override
  String get webSearchEngineBochaDesc => '面向中文场景的搜索接口';

  @override
  String get webSearchEngineSearxngDesc => '连接自建或指定的 SearXNG 实例';

  @override
  String get comfyUiServerUrlLabel => '服务地址';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => '获取模型';

  @override
  String get comfyUiFetchingModels => '正在获取…';

  @override
  String comfyUiModelsLoaded(int count) {
    return '已获取 $count 个模型';
  }

  @override
  String get comfyUiNoModelsFound => '连接成功，但未检测到可用模型';

  @override
  String get comfyUiConnectionFailed => '无法连接至 ComfyUI 服务，请确认服务已启动且地址正确';

  @override
  String get comfyUiWorkflowModeLabel => '工作流模式';

  @override
  String get comfyUiModeStandard => '标准模式';

  @override
  String get comfyUiModeCustom => '自定义工作流';

  @override
  String get comfyUiCheckpointLabel => '模型文件';

  @override
  String get comfyUiCheckpointPlaceholder => '选择或输入 Checkpoint 模型名称';

  @override
  String get comfyUiNegativePromptLabel => '反向提示词（可选）';

  @override
  String get comfyUiNegativePromptPlaceholder => '输入希望在画面中避免的元素';

  @override
  String get comfyUiWidthLabel => '宽度';

  @override
  String get comfyUiHeightLabel => '高度';

  @override
  String get comfyUiStepsLabel => '采样步数';

  @override
  String get comfyUiCfgLabel => '相关性（CFG）';

  @override
  String get comfyUiCustomWorkflowLabel => '工作流配置（API 格式 JSON）';

  @override
  String get comfyUiCustomWorkflowPlaceholder => '粘贴从 ComfyUI 导出的 API 格式 JSON，或点击右侧导入文件';

  @override
  String get comfyUiImportWorkflowButton => '导入 JSON';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return '支持自动识别提示词、随机种子与参考图节点，也可使用 $placeholders 显式指定。';
  }

  @override
  String get comfyUiInvalidServerUrl => '请输入有效的 ComfyUI 服务地址。';

  @override
  String get comfyUiCheckpointRequired => '请选择或输入模型文件名称。';

  @override
  String get comfyUiWorkflowUiFormatError => '当前为界面工作流格式，请在 ComfyUI 中导出 API 格式 JSON 后导入。';

  @override
  String get comfyUiWorkflowInvalidJson => '请输入有效的 ComfyUI API 格式工作流 JSON。';

  @override
  String get richMediaPreview => '预览';

  @override
  String get richMediaSource => '源码';

  @override
  String get richMediaFullscreen => '全屏';

  @override
  String get richMediaMermaidFlowchart => 'Mermaid 流程图';

  @override
  String get richMediaMermaidSequence => 'Mermaid 时序图';

  @override
  String get richMediaSvgDiagram => 'SVG 矢量图';

  @override
  String get richMediaCanvasLight => '浅色画布';

  @override
  String get richMediaCanvasDark => '深色画布';

  @override
  String get voiceSettingsTitle => '本地语音';

  @override
  String get voiceRuntimeSection => '离线运行时';

  @override
  String get voiceRuntimeReady => '离线运行时就绪';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'ARM64 内存优化已启用';

  @override
  String get voiceRuntimeProbing => '正在检测本地语音运行时…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return '本地语音运行时不可用：$error';
  }

  @override
  String get voiceDownloadSourceTitle => '模型下载镜像';

  @override
  String get voiceDownloadSourceModelScope => '国内加速镜像（推荐）';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => '离线语音模型';

  @override
  String get voiceModelsNote => '语音识别与合成全部在本机离线运行，音频数据不会上传至任何服务器。';

  @override
  String get voiceRoleAsr => '语音识别（ASR）';

  @override
  String get voiceRoleTts => '语音合成（TTS）';

  @override
  String get voiceRoleVad => '静音检测（VAD）';

  @override
  String voiceModelInstalled(String size) {
    return '已安装 · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return '未安装 · 约 $size';
  }

  @override
  String get voiceModelRecommended => '推荐';

  @override
  String get voiceModelDownload => '下载';

  @override
  String get voiceModelCancelDownload => '取消';

  @override
  String get voiceModelImportFile => '导入压缩包';

  @override
  String get voiceModelImportFolder => '导入目录';

  @override
  String get voiceModelDelete => '删除';

  @override
  String get voiceModelDeleteConfirmTitle => '删除本地模型？';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return '将删除「$name」并释放约 $size 空间，后续可随时重新下载或导入。';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return '正在下载 $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return '正在下载 $received';
  }

  @override
  String get voiceModelPhaseExtracting => '正在流式解压模型…';

  @override
  String get voiceModelPhaseVerifying => '正在校验模型完整性…';

  @override
  String voiceModelDownloadComplete(String name) {
    return '模型「$name」已安装就绪';
  }

  @override
  String get voiceModelDownloadCancelled => '已取消下载，断点进度已保留';

  @override
  String voiceModelDownloadFailed(String error) {
    return '下载或导入失败：$error';
  }

  @override
  String get voiceTtsSection => '语音朗读参数';

  @override
  String get voiceTtsSpeakerLabel => '朗读音色';

  @override
  String voiceTtsSpeakerValue(int index) {
    return '音色 #$index';
  }

  @override
  String get voiceTtsSpeedLabel => '朗读语速';

  @override
  String get voiceTtsQualityLabel => '合成步数（清晰度）';

  @override
  String get voiceTtsQualityFast => '快速（3 步）';

  @override
  String get voiceTtsQualityBalanced => '均衡（5 步）';

  @override
  String get voiceTtsQualityHigh => '精细（10 步）';

  @override
  String get voiceUseVadLabel => '启用 Silero VAD 静音裁剪';

  @override
  String get voiceUseVadDesc => '安装 Silero VAD 后自动裁掉首尾静音段，加快识别速度并减少误识别';

  @override
  String get voiceTestSection => '快速测试';

  @override
  String get voiceTestTtsButton => '试听语音合成';

  @override
  String get voiceTestTtsStop => '停止试听';

  @override
  String get voiceTestTtsSampleText => '你好，这是 LumenFlow 的本地离线语音合成测试。';

  @override
  String get voiceTestAsrStart => '测试录音转写';

  @override
  String get voiceTestAsrStop => '停止并识别';

  @override
  String voiceTestAsrResult(String text) {
    return '识别结果：$text';
  }

  @override
  String get voiceTestAsrEmpty => '未识别到有效语音内容';

  @override
  String get voiceInputStartTooltip => '语音输入';

  @override
  String voiceInputRecording(String duration) {
    return '正在录音 $duration';
  }

  @override
  String get voiceInputTranscribing => '正在本地转写…';

  @override
  String get voiceInputTapToFinish => '完成';

  @override
  String get voiceInputCancel => '取消';

  @override
  String get voiceReadAloud => '朗读回复';

  @override
  String get voiceStopReading => '停止朗读';

  @override
  String get voiceModelMissingTitle => '尚未安装离线语音模型';

  @override
  String voiceModelMissingMessage(String name) {
    return '使用该功能需要先安装「$name」，是否前往「本地语音」设置页下载或导入？';
  }

  @override
  String get voiceGoToSettings => '前往设置';

  @override
  String get voiceMicPermissionDenied => '无法获取麦克风权限，请在系统设置中允许 LumenFlow 访问麦克风。';

  @override
  String get voiceTestTtsDesc => '合成并播放一段本地示例语音，验证当前音色与语速';

  @override
  String get voiceTestAsrDesc => '录制一段简短语音并在本机离线转写为文字';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3 不支持中文，已自动切换英文示例试听；如需中文朗读请下载 Matcha ZH/EN';

  @override
  String get exportNoConversationAvailable => '当前暂无可导出的对话';

  @override
  String get exportBackupDataEmpty => '备份数据为空，无法导出';

  @override
  String get exportSettingsDataEmpty => '设置数据为空，无法导出';

  @override
  String exportUnsupportedFormat(String format) {
    return '不支持的导出格式：$format';
  }

  @override
  String get exportAttachmentNotFound => '文件未找到';

  @override
  String get exportImageTooLargeOmitted => '图片文件过大，已省略预览';

  @override
  String get exportImageLoadFailed => '图片加载失败';

  @override
  String get exportContentPreviewFailed => '内容预览失败';

  @override
  String get exportDocumentFile => '文档文件';

  @override
  String exportTypedFile(String type) {
    return '$type文件';
  }

  @override
  String get exportFileReadFailed => '文件读取失败';

  @override
  String get apiEmptyResponseError => 'API 未返回任何响应内容';

  @override
  String get mcpDiscoveringTools => '正在发现 MCP 工具...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return '部分 MCP 服务器连接失败：$errors';
  }

  @override
  String get mcpNoAvailableTools => 'MCP 服务器没有可用工具';

  @override
  String get aiResponseCompletedNotification => 'AI 回复已完成';

  @override
  String get webSearchEngineBaiduName => '百度';

  @override
  String get webSearchEngineSogouName => '搜狗';

  @override
  String get webSearchEngineBochaName => '博查 (Bocha)';

  @override
  String get exportData => '导出数据';

  @override
  String get exportDataDesc => '导出完整数据备份或应用设置';

  @override
  String get importData => '导入数据';

  @override
  String get importDataDesc => '从完整备份恢复或导入应用设置';

  @override
  String get settingsSearchPlaceholder => '搜索设置';

  @override
  String get settingsSearchNoResults => '未找到匹配的设置项';

  @override
  String get setAsDefaultPlatform => '设为默认平台';

  @override
  String get currentDefaultPlatform => '当前默认';

  @override
  String moreBuiltinPlatforms(int count) {
    return '更多内置平台（$count）';
  }

  @override
  String get testConnection => '测试连接';

  @override
  String get testingConnection => '正在测试连接...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return '连接成功（$latencyMs ms，发现 $count 个模型）';
  }

  @override
  String connectionFailed(String error) {
    return '连接失败：$error';
  }

  @override
  String get globalModelParamsSection => '全局默认参数';

  @override
  String get globalModelParamsFooter => '以上参数全局生效，应用于所有已启用的平台与模型';

  @override
  String get resetToDefaults => '恢复默认';

  @override
  String get resetToDefaultsSuccess => '已恢复默认设置';

  @override
  String get coreCapabilityTools => '核心能力工具';

  @override
  String get basicUtilityTools => '基础实用工具';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return '已启用 $enabled/$total';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return '有效范围：$min–$max 轮';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return '有效范围：$min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return '管理可用模型（$count）';
  }

  @override
  String get searchModelsPlaceholder => '搜索模型';

  @override
  String get phoneLinkHostIpLabel => '主机 IP 地址';

  @override
  String get phoneLinkManualFieldsRequired => '请输入桌面端 IP 地址与 6 位配对码';

  @override
  String get aboutSourceCode => '开源仓库';

  @override
  String get aboutFeatureMultiModel => '多模型与多模态对话';

  @override
  String get aboutFeatureMultiModelDesc => '支持 13 个 AI 平台与 4 种协议，涵盖深度思考、多格式附件解析及 Mermaid / SVG 富媒体渲染';

  @override
  String get aboutFeatureOfflineVoice => '本地离线语音';

  @override
  String get aboutFeatureOfflineVoiceDesc => '内嵌 ONNX Runtime，支持 Whisper 离线语音输入与 Matcha / Supertonic 多语种消息朗读';

  @override
  String get aboutFeatureToolsAndImage => 'Agent 工具、生图与 MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => '支持 13 引擎网页搜索、云端与 ComfyUI 生图、技能包、MCP 服务器及桌面终端与桌面控制';

  @override
  String get aboutFeatureMemoryRoleplay => '长对话记忆与角色扮演';

  @override
  String get aboutFeatureMemoryRoleplayDesc => '自动滚动摘要、跨对话全局记忆、角色卡工作室、关键词世界书与角色成长阶段';

  @override
  String get aboutFeaturePhoneLink => '手机连接（局域网协同）';

  @override
  String get aboutFeaturePhoneLinkDesc => '局域网端到端加密配对，支持桌面与手机实时续聊、全量同步及远程桌面工具执行';

  @override
  String get aboutFeatureLocalFirst => '本地优先与加密安全';

  @override
  String get aboutFeatureLocalFirstDesc => '后台 SQLite 全文检索、系统级凭据加密、口令加密整库备份，以及 11 种界面语言';

  @override
  String get viewAllLicenses => '查看全部开源许可';

  @override
  String get searchLicensesPlaceholder => '搜索组件名称';

  @override
  String licenseEntryCount(int count) {
    return '$count 项许可';
  }

  @override
  String get noMatchingLicenses => '未找到匹配的开源组件';

  @override
  String voiceModelIntegrityFailed(String name) {
    return '模型「$name」完整性校验未通过，已清理损坏缓存，请重试或切换下载源。';
  }

  @override
  String get dropFilesToAttachTitle => '松开以添加附件';

  @override
  String get builtinLocation => '位置与地理编码';

  @override
  String get builtinLocationDesc => '通过系统定位权限获取当前位置（不可用时回退直连 IP 定位），并支持地名与经纬度互转';

  @override
  String get builtinWeather => '天气预报';

  @override
  String get builtinWeatherDesc => '通过 MET Norway 查询全球实时天气与未来 9 天预报（支持城市名、经纬度或当前位置）';

  @override
  String chatSelectionCount(int count) {
    return '已选 $count 条';
  }

  @override
  String get chatSelectionSelectAll => '全选';

  @override
  String get chatSelectionDeselectAll => '取消全选';

  @override
  String get chatSelectionSelectRange => '连选';

  @override
  String get chatSelectionShareImage => '生成长图';

  @override
  String get shareImagePreviewTitle => '分享长图';

  @override
  String get shareImageSaveButton => '保存图片';

  @override
  String get shareImageGenerating => '正在生成…';

  @override
  String get shareImageThemeFollow => '跟随';

  @override
  String get shareImageThemeLight => '浅色';

  @override
  String get shareImageThemeDark => '深色';

  @override
  String get shareImageShowThinking => '思考与工具';

  @override
  String get shareImageHideProfile => '隐藏个人资料';

  @override
  String get shareImageShowFooter => '顶部立绘';

  @override
  String shareImageMessageCount(int count) {
    return '$count 条消息';
  }
}
