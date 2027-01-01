// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LumenFlow';

  @override
  String get appSubtitle => 'Conversations with Your AI';

  @override
  String get settings => 'Settings';

  @override
  String get about => 'About';

  @override
  String get conversations => 'Conversations';

  @override
  String get newConversation => 'New Conversation';

  @override
  String get noConversations => 'No conversations yet';

  @override
  String get searchConversations => 'Search conversations';

  @override
  String get searchNoResults => 'No matching conversations';

  @override
  String get searchMessages => 'Search messages';

  @override
  String get messageSearchHint => 'Type to search this conversation';

  @override
  String get messageSearchNoResults => 'No matching messages';

  @override
  String get createNewConversation => 'Create new conversation';

  @override
  String get aiAssistant => 'AI Assistant';

  @override
  String get startChatting => 'Start a New Conversation';

  @override
  String get pleaseConfigureAPI => 'Configure your API settings to begin.';

  @override
  String get settingsButton => 'Settings';

  @override
  String get needConfiguration => 'Configuration Required';

  @override
  String get configureAPIPrompt => 'Configure your API endpoint and key in Settings.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get ok => 'OK';

  @override
  String get goToSettings => 'Go to Settings';

  @override
  String get clearConversation => 'Clear Current Conversation';

  @override
  String get clearConversationConfirm => 'Clear all messages in this conversation? This action cannot be undone.';

  @override
  String get deleteConversation => 'Delete Conversation';

  @override
  String deleteConversationConfirm(String title) {
    return 'Delete \"$title\"? This action cannot be undone.';
  }

  @override
  String get editConversationTitle => 'Edit Conversation Title';

  @override
  String get enterConversationTitle => 'Enter conversation title';

  @override
  String get saveFailed => 'Save Failed';

  @override
  String get exportSettings => 'Export Settings';

  @override
  String get exportSuccess => 'Export Complete';

  @override
  String exportLocation(String location, String path) {
    return 'Settings exported to $location:\n$path';
  }

  @override
  String get exportSaved => 'Saved to the selected location';

  @override
  String get exportFailed => 'Export Failed';

  @override
  String exportError(String error) {
    return 'Failed to export settings: $error\n\nVerify storage permissions and available disk space.';
  }

  @override
  String get importConversation => 'Import Conversation';

  @override
  String get conversationImportSuccess => 'Conversation imported.';

  @override
  String get conversationImportFailed => 'Conversation Import Failed';

  @override
  String get conversationImportInvalid => 'Invalid LumenFlow conversation file.';

  @override
  String get importSettings => 'Import Settings';

  @override
  String get importSettingsConfirm => 'This will overwrite your current settings. Continue?';

  @override
  String get importSuccess => 'Import Complete';

  @override
  String get settingsImported => 'Settings imported successfully.';

  @override
  String get exportFullBackup => 'Full Backup';

  @override
  String get exportFullBackupDesc => 'Export all conversations, memories, global memories, character cards, attachments, profile, and settings (including API keys)';

  @override
  String get importFullBackup => 'Restore Full Backup';

  @override
  String get importFullBackupDesc => 'Restore all local data from a .lumenflow full backup file';

  @override
  String get importFullBackupConfirm => 'This will overwrite all local conversations, memories, global memories, custom character cards, attachments, and settings (API keys are stored in system secure storage). Continue?';

  @override
  String get fullBackupInProgress => 'Creating full backup…';

  @override
  String get fullBackupRestoring => 'Restoring full backup…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return 'Restored $conversations conversations, $memories global memories, and all attachments, character cards, and settings. Restart the app to refresh all views.';
  }

  @override
  String get importFailed => 'Import Failed';

  @override
  String importError(String error) {
    return 'Failed to import settings: $error';
  }

  @override
  String get error => 'Error';

  @override
  String get responseInterrupted => 'Generation interrupted; the app may have closed unexpectedly';

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get editTitle => 'Edit Title';

  @override
  String get pinConversation => 'Pin';

  @override
  String get unpinConversation => 'Unpin';

  @override
  String get deleteConversation2 => 'Delete Conversation';

  @override
  String get userInfo => 'User Information';

  @override
  String get userProfile => 'User Profile';

  @override
  String get apiType => 'API Type';

  @override
  String get apiEndpoint => 'API Endpoint';

  @override
  String get apiEndpointPlaceholder => 'Enter API endpoint URL';

  @override
  String get apiKey => 'API Key';

  @override
  String get apiKeyPlaceholder => 'API key';

  @override
  String get modelSettings => 'Model Settings';

  @override
  String get model => 'Model';

  @override
  String get modelPlaceholder => 'Enter model name';

  @override
  String get maxTokens => 'Max Tokens';

  @override
  String get maxTokensPlaceholder => 'Enter max tokens';

  @override
  String get maxTokensDesc => 'Maximum tokens per response (recommended: 6000–10000)';

  @override
  String get systemPrompt => 'System Prompt';

  @override
  String get systemPromptPlaceholder => 'Enter system prompt';

  @override
  String get systemPromptDesc => 'Define global model behavior, e.g., Always respond in English';

  @override
  String get temperature => 'Temperature';

  @override
  String get temperatureDesc => 'Controls output randomness (0.0–2.0). Lower values are more deterministic; higher values are more creative';

  @override
  String get historyConversation => 'Conversation History';

  @override
  String get enableHistory => 'Enable History';

  @override
  String get enableHistoryDesc => 'Include prior conversation context for more coherent responses';

  @override
  String get historyRounds => 'History Rounds';

  @override
  String get historyRoundsPlaceholder => 'Enter number of history rounds';

  @override
  String get historyRoundsDesc => 'Number of recent turns retained in context (recommended: 20–60). Higher values may exceed context limits';

  @override
  String get memoryCompression => 'Memory Compression';

  @override
  String get memoryCompressionDesc => 'Automatically summarizes key context, agreements, and rejected proposals in long conversations; stored locally only';

  @override
  String get memoryCompressing => 'Organizing memory…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'Organizing memory $current/$total…';
  }

  @override
  String get memoryCompressionFailed => 'Memory update failed; retaining existing memory for this turn';

  @override
  String get viewMemory => 'View Memory';

  @override
  String get memoryViewerTitle => 'Conversation Memory';

  @override
  String get memoryViewerRoleplayTitle => 'Character Memory';

  @override
  String get memoryViewerEmptyTitle => 'No Conversation Memory';

  @override
  String get memoryViewerEmptyDesc => 'When a conversation exceeds the raw context window, key context, agreements, and rejected proposals are summarized automatically.';

  @override
  String get memoryViewerSummary => 'Context Summary';

  @override
  String get memoryViewerEmotionalState => 'Relationship & Mood';

  @override
  String get memoryViewerFacts => 'Key Agreements & Facts';

  @override
  String get memoryViewerSupersededFacts => 'Superseded Agreements';

  @override
  String get memoryViewerRejected => 'Rejected Proposals';

  @override
  String get memoryViewerReopened => 'Under discussion again';

  @override
  String memoryViewerUpdatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String get memoryViewerLocalOnly => 'Conversation memory is stored locally on this device and updates automatically.';

  @override
  String get memoryViewerPendingNotes => 'Pending notes';

  @override
  String get memoryKindAgreement => 'Agreement';

  @override
  String get memoryKindFact => 'Fact';

  @override
  String get memoryKindDecision => 'Decision';

  @override
  String get memoryKindEmotion => 'Emotion';

  @override
  String get memoryKindRejected => 'Rejected';

  @override
  String get memoryKindRule => 'Rule';

  @override
  String get memoryViewerRoleplayMood => 'Mood';

  @override
  String get memoryViewerRoleplayRelationship => 'Relationship';

  @override
  String get memoryViewerRoleplayScene => 'Scene';

  @override
  String get memoryViewerRoleplayCharacterState => 'Character state';

  @override
  String get memoryViewerRoleplayStoryTime => 'Story time';

  @override
  String get memoryViewerRoleplayIntimacy => 'Intimacy';

  @override
  String get memoryViewerRoleplayNewMemories => 'New memories';

  @override
  String get memoryViewerRoleplayUnresolved => 'Open Threads';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages messages · about $minutes min';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => 'As the conversation progresses, mood, relationship stage, current scene, character state, and open threads will be recorded here.';

  @override
  String get memoryTools => 'Memory Tools';

  @override
  String get memoryToolsAuto => 'Auto';

  @override
  String get memoryNoteToolName => 'Remember Note';

  @override
  String get memoryNoteToolDesc => 'Records key agreements, facts, emotional shifts, and rejected proposals during chat, merging them on the next maintenance pass.';

  @override
  String get memoryRecallToolName => 'Recall';

  @override
  String get memoryRecallToolDesc => 'Searches earlier messages outside the raw context window and the full memory ledger by keyword.';

  @override
  String get conversationTitle => 'Conversation Title';

  @override
  String get autoGenerateTitle => 'Auto Generate Title';

  @override
  String get autoGenerateTitleDesc => 'Automatically generate a conversation title after the specified number of turns';

  @override
  String get generateTiming => 'Generate Timing';

  @override
  String get generateTimingDesc => 'Number of turns before generating a title automatically';

  @override
  String get rounds => 'rounds';

  @override
  String get appearance => 'Appearance';

  @override
  String get followSystem => 'Follow System Settings';

  @override
  String get followSystemDesc => 'Automatically match system appearance';

  @override
  String get appColor => 'Appearance Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String followSystemSetting(String mode) {
    return 'Following system ($mode)';
  }

  @override
  String get selectColorMode => 'Select Appearance Mode';

  @override
  String get commonApiEndpoints => 'Common API Endpoints';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nEnter the endpoint URL corresponding to your AI service provider.';

  @override
  String get appInfo => 'App Information';

  @override
  String get version => 'Version';

  @override
  String get buildDate => 'Build Date';

  @override
  String get developer => 'Developer';

  @override
  String get features => 'Features';

  @override
  String get licenses => 'Licenses';

  @override
  String get sponsor => 'Sponsor';

  @override
  String get sponsorDesc => 'If you find this app helpful, scan the code to support ongoing development and maintenance';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => 'For educational and research purposes only';

  @override
  String get copyrightTerms => 'Please comply with the terms of service of your respective AI providers';

  @override
  String get pickAvatarFailed => 'Failed to pick avatar';

  @override
  String get takePhotoFailed => 'Failed to take photo';

  @override
  String get selectAvatar => 'Select Avatar';

  @override
  String get selectFromGallery => 'Select from Gallery';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get tapToChangeAvatar => 'Tap to change avatar';

  @override
  String get avatarFrame => 'Avatar Frame';

  @override
  String get avatarFrameSubtitle => 'Select an avatar frame style; changes take effect immediately';

  @override
  String get avatarFrameNone => 'None';

  @override
  String get avatarFrameLiquidGlass => 'Liquid Prism';

  @override
  String get avatarFrameSakura => 'Sakura';

  @override
  String get avatarFrameCatEars => 'Cat Ears';

  @override
  String get avatarFrameButterfly => 'Butterfly';

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'The name AI uses to address you in conversations';

  @override
  String get enterYourUsername => 'Enter your username';

  @override
  String get gender => 'Gender';

  @override
  String get genderHint => 'Select your gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get aboutUserProfileContent => '• Avatar: Choose a photo or emoji displayed in the conversation interface\n• Username: Used by AI to address you during conversations\n• Privacy: All profile data is stored locally and never uploaded to any server';

  @override
  String get selectPresetRole => 'Select Preset Role';

  @override
  String get selectPresetRoleMessage => 'Select a character preset to apply its system prompt';

  @override
  String get closePresetMode => 'Exit Role Mode';

  @override
  String get continueAction => 'Continue';

  @override
  String get deepThinking => 'Deep Thinking';

  @override
  String get rolePlay => 'Role Play';

  @override
  String get language => 'Language';

  @override
  String get interfaceLanguage => 'Interface Language';

  @override
  String get selectInterfaceLanguage => 'Select app interface language';

  @override
  String get reasoningDone => 'Thought';

  @override
  String get reasoningThinking => 'Thinking';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return 'Thinking $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return 'Thought for $duration';
  }

  @override
  String get durationLessThanOneSecond => '<1s';

  @override
  String durationSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String durationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get toolCallsLabel => 'Tool calls';

  @override
  String get toolArguments => 'Arguments';

  @override
  String get toolResult => 'Result';

  @override
  String get toolCallRunning => 'Running…';

  @override
  String get toolResultEmpty => '(empty result)';

  @override
  String get toolResultShowMore => 'Show all';

  @override
  String get toolResultShowLess => 'Show less';

  @override
  String get toolNameGetTime => 'Current Time';

  @override
  String get toolNameWebSearch => 'Web Search';

  @override
  String get toolNameWebFetch => 'Read Webpage';

  @override
  String get toolNameReadAttachment => 'Read Attachment';

  @override
  String get toolNameTextCompare => 'Text Compare';

  @override
  String get toolNameTextStats => 'Text Stats';

  @override
  String get toolNameSaveGlobalMemory => 'Save Global Memory';

  @override
  String get toolNameForgetGlobalMemory => 'Forget Global Memory';

  @override
  String get toolNameRecallOtherChats => 'Cross-Chat Recall';

  @override
  String get toolNameLoadSkill => 'Load Skill';

  @override
  String get toolNameReadSkillResource => 'Read Skill Doc';

  @override
  String get scrollToBottom => 'Scroll to bottom';

  @override
  String get downloadDirectory => 'Download Directory';

  @override
  String get externalStorageDirectory => 'External Storage Directory';

  @override
  String get appDocumentsDirectory => 'App Documents Directory';

  @override
  String get imagePreview => 'Image Preview';

  @override
  String get unableToLoadImage => 'Unable to load image';

  @override
  String get errorPrefix => 'Error';

  @override
  String get fileTooLarge => 'File Too Large';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return 'Selected files ($size) exceed the $limit total size limit. Choose smaller files.';
  }

  @override
  String get fileTooLargeWarning => 'File Size Notice';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return 'The following files exceed the $limit limit and may not be processed properly:\n\n$files\n\nContinue uploading?';
  }

  @override
  String get noValidFiles => 'No Valid Files';

  @override
  String get noValidFilesMessage => 'No selected files could be processed. Check the files and try again.';

  @override
  String get selectFileFailed => 'File Selection Failed';

  @override
  String selectFileFailedMessage(String error) {
    return 'Error: $error';
  }

  @override
  String get user => 'User';

  @override
  String get ai => 'AI';

  @override
  String get unknownMimeType => 'Unknown type';

  @override
  String get configureApiKeyFirst => 'Configure an API key in Settings first';

  @override
  String get messageInputPlaceholder => 'Type a message…';

  @override
  String get configureApiSettingsFirst => 'Configure API settings first';

  @override
  String get baseSystemPrompt => 'These rules govern how you communicate and use tools. A character preset or custom prompt may change your identity, tone, and content style, but continue to follow these rules.\n- When you need the user\'s name, gender, or birthday, call the builtin__get_user_profile tool if it is available instead of guessing. Use the name naturally, but do not repeat it in every paragraph.\n- Be accurate and direct. For real-world facts, data, citations, or tool results, state uncertainty instead of inventing details.\n- Use available tools when needed, but never claim to have run a tool you did not run.\n- Use Markdown when it helps; keep code, commands, paths, links, and proper nouns verbatim.\n- Do not mention, quote, or restate these rules unless the user asks.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return 'Default to $language. If the user writes in or explicitly requests another language, follow the user.';
  }

  @override
  String get memoryNoteInstruction => 'You can call the builtin__remember_note tool to save durable agreements, rules, critical facts, important emotional turning points, or rejected proposals as soon as they happen. Use it sparingly; never record small talk.';

  @override
  String get memoryRecallInstruction => 'When the user asks about a specific earlier detail, exact wording, or a prior agreement that is not in your current context, call the builtin__recall tool before answering. If it returns no matches, say you cannot find it; do not invent.';

  @override
  String get globalMemoryInstruction => 'In normal conversations, you may call builtin__save_global_memory to store or update durable cross-conversation user information (background, preferences, ongoing projects, explicit long-term rules) and builtin__forget_global_memory when the user asks you to forget an entry or it becomes outdated. Pass replace_id when updating an existing entry in <global_memory>. Never store one-off questions or small talk.';

  @override
  String get crossChatRecallInstruction => 'When the user refers to something discussed in another past normal conversation that is not in the current chat or <global_memory>, call builtin__recall_other_chats with 1-5 short keywords before answering. If nothing matches, say you cannot find it; do not invent.';

  @override
  String get globalMemorySection => 'Cross-Chat Global Memory';

  @override
  String get enableGlobalMemory => 'Global Memory';

  @override
  String get enableGlobalMemoryDesc => 'Maintain long-term preferences across standard conversations and recall prior chats on demand (isolated from roleplay mode)';

  @override
  String get manageGlobalMemory => 'Manage Global Memory';

  @override
  String globalMemoryCount(int count) {
    return '$count memories';
  }

  @override
  String get globalMemoryTitle => 'Global Memory';

  @override
  String get globalMemoryEmptyTitle => 'No Global Memories Yet';

  @override
  String get globalMemoryEmptyDesc => 'Long-term preferences, project context, and rules shared in standard conversations are saved and deduplicated automatically. You can also add or edit entries manually.';

  @override
  String get globalMemoryAdd => 'Add Memory';

  @override
  String get globalMemoryEdit => 'Edit Memory';

  @override
  String get globalMemoryContentPlaceholder => 'Enter a preference, background detail, project, or rule to retain across conversations';

  @override
  String get globalMemoryCategoryLabel => 'Category';

  @override
  String get globalMemoryCategoryAll => 'All';

  @override
  String get globalMemoryCategoryProfile => 'Profile';

  @override
  String get globalMemoryCategoryPreference => 'Preference';

  @override
  String get globalMemoryCategoryProject => 'Project';

  @override
  String get globalMemoryCategoryConstraint => 'Rule';

  @override
  String get globalMemoryCategoryOther => 'Other';

  @override
  String get globalMemorySourceManual => 'Manual';

  @override
  String get globalMemorySourceAuto => 'Auto';

  @override
  String get globalMemoryDeduplicate => 'Smart Deduplicate';

  @override
  String get globalMemoryDeduplicating => 'Deduplicating…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return 'Done: updated $updated, removed $deleted duplicate(s)';
  }

  @override
  String get globalMemoryDeduplicateNoChange => 'All global memory entries are already distinct';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return 'Deduplication failed: $error';
  }

  @override
  String get globalMemoryClearAll => 'Clear All Memories';

  @override
  String get globalMemoryClearConfirm => 'Clear all cross-chat global memories? This action cannot be undone.';

  @override
  String get globalMemoryDeleteConfirm => 'Delete this global memory entry?';

  @override
  String get languageNameZh => 'Chinese';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameJa => 'Japanese';

  @override
  String get languageNameKo => 'Korean';

  @override
  String get languageNameEs => 'Spanish';

  @override
  String get languageNameLzh => 'Literary Chinese';

  @override
  String get languageNameRu => 'Russian';

  @override
  String get languageNameFr => 'French';

  @override
  String get languageNameDe => 'German';

  @override
  String get languageNamePt => 'Portuguese';

  @override
  String get languageNameAr => 'Arabic';

  @override
  String requestTimeout(String error) {
    return 'Request timed out: the server took too long to respond. Check your network connection or try again later. Details: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'Network connection failed: unable to reach the server. Check your network connection. Details: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'Secure connection failed: SSL/TLS handshake error. Verify your system clock or network settings. Details: $error';
  }

  @override
  String connectionError(String error) {
    return 'Connection error: network issue detected. Check your network configuration. Details: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'HTTP protocol error: the request could not be processed. Try again later. Details: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'Network communication failed: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return 'File $fileName does not exist or has been deleted';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return 'File $fileName ($fileSize) is too large to process';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return 'Error processing file $fileName: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return 'File: $fileName ($fileSize)\nContent:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return 'Attachment: $fileName ($fileSize, $mimeType) - Cannot read content';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return 'Attachment: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return 'Total attachment size exceeds the $limit MB limit';
  }

  @override
  String get providerInvalidResponseFormat => 'API returned an invalid response format';

  @override
  String providerApiError(String message, int statusCode) {
    return 'API Error: $message (Status code: $statusCode)';
  }

  @override
  String get providerUser => 'User';

  @override
  String get providerAi => 'AI';

  @override
  String get providerTitleGenSystemPrompt => 'Generate a short, accurate English title based on the user’s language and conversation content. No more than 15 words. Only return the title, without quotes or other formatting.';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return 'Please generate a short English title based on the conversation content:\n\n$conversationSummary';
  }

  @override
  String get platformAndModel => 'Platforms & Models';

  @override
  String get addPlatform => 'Add Platform';

  @override
  String get platformNamePlaceholder => 'Platform name';

  @override
  String get endpointPlaceholder => 'API endpoint URL';

  @override
  String get current => 'Current';

  @override
  String get refreshModels => 'Refresh Models';

  @override
  String get noModelsAvailable => 'No available models';

  @override
  String get noModelSelected => 'No model selected';

  @override
  String get modelsRefreshed => 'Model list refreshed';

  @override
  String refreshModelsError(String error) {
    return 'Failed to refresh models: $error';
  }

  @override
  String get deletePlatform => 'Delete Platform';

  @override
  String deletePlatformConfirm(String name) {
    return 'Delete platform \"$name\"?';
  }

  @override
  String get add => 'Add';

  @override
  String get exportConversation => 'Export Conversation';

  @override
  String get exportFormat => 'Export Format';

  @override
  String get exportFormatTxt => 'Plain Text (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => 'Conversation exported';

  @override
  String get exportConversationFailed => 'Conversation export failed';

  @override
  String exportConversationError(String error) {
    return 'Failed to export conversation: $error';
  }

  @override
  String get exportConversationTitle => 'Conversation Title: ';

  @override
  String get exportCreatedTime => 'Created Time: ';

  @override
  String get exportUpdatedTime => 'Updated Time: ';

  @override
  String get exportMessageCount => 'Message Count: ';

  @override
  String get exportReasoningProcess => '[Reasoning Process]';

  @override
  String exportAttachments(int count) {
    return '[Attachments: $count]';
  }

  @override
  String get exportBytes => 'bytes';

  @override
  String get exportConversationNotFound => 'Conversation not found';

  @override
  String get exportThinkingProcess => 'Thinking Process';

  @override
  String get exportAttachmentsLabel => 'Attachments';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get enableNotification => 'Enable Notifications';

  @override
  String get enableNotificationDesc => 'Send a notification when an AI response completes';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get liveUpdateAIResponse => 'Response';

  @override
  String get enableLiveUpdate => 'Live Update';

  @override
  String get enableLiveUpdateDesc => 'Display Android 16+ Live Update notifications while generating responses';

  @override
  String get liveUpdateThinking => 'Thinking…';

  @override
  String get liveUpdateThinkingShort => 'Think';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title: Done';
  }

  @override
  String get liveUpdateCompleted => 'Response completed';

  @override
  String get liveUpdateCompletedShort => 'Done';

  @override
  String get liveUpdatePermissionTitle => 'Live Updates Permission Required';

  @override
  String get liveUpdatePermissionDesc => 'Live Update notifications are not enabled. Tap to open system settings';

  @override
  String get languageChanged => 'Language Changed';

  @override
  String get restartAppToApplyLanguage => 'Restart the app for the language change to take effect';

  @override
  String get copyMessage => 'Copy message';

  @override
  String get copySuccess => 'Copied to clipboard';

  @override
  String copyError(String error) {
    return 'Copy error: $error';
  }

  @override
  String get copyCode => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get downloadCode => 'Download';

  @override
  String get downloadCodeSuccess => 'Code downloaded';

  @override
  String get downloadCodeFailed => 'Failed to download code';

  @override
  String get aiResponseDisclaimer => 'AI-generated content is for reference only; please verify important information';

  @override
  String get credits => 'Credits';

  @override
  String get creditsMainDeveloper => 'Main Developer';

  @override
  String get creditsAppImprovementSuggestions => 'Product Suggestions';

  @override
  String get creditsAppImprovementAndCode => 'Feature Enhancements & Code';

  @override
  String get creditsBugTestingAndCode => 'QA Testing & Code';

  @override
  String get creditsDescription => 'With sincere appreciation to the following contributors:';

  @override
  String get contributors => 'Contributors';

  @override
  String get editMessage => 'Edit message';

  @override
  String get regenerateResponse => 'Regenerate response';

  @override
  String get resubmit => 'Resubmit';

  @override
  String get editMessageHint => 'Edit message content';

  @override
  String get confirmEdit => 'Confirm edit';

  @override
  String get editMessageDialogTitle => 'Edit message';

  @override
  String get regenerateConfirm => 'Regenerate this response?';

  @override
  String get continueGeneration => 'Continue generating';

  @override
  String get continueGenerationPrompt => 'Continue the previous assistant response from where it stopped. Do not repeat content that has already been written.';

  @override
  String get forkConversation => 'Fork from here';

  @override
  String get deleteMessage => 'Delete message';

  @override
  String get deleteMessageConfirm => 'Delete this message?';

  @override
  String get messageOptions => 'Message options';

  @override
  String get presetIssuesTitle => 'Preset Load Issues';

  @override
  String presetIssuesCount(int count) {
    return '$count issues — tap to view';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return 'Built-in preset file not found (tried: $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'User preset JSON is corrupt; backed up to $backup';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return 'Character card file missing: $name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return 'Character card file unreadable: $name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return 'World info file missing or invalid: $name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return 'One user preset entry could not be read: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return 'Failed to save user presets: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return 'Could not back up legacy presets; migration skipped: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return 'User preset JSON is corrupt and the backup failed: $detail';
  }

  @override
  String get presetBrokenLabel => 'File missing';

  @override
  String presetBrokenReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get presetUnavailableTitle => 'Character unavailable';

  @override
  String get presetUnavailableMessage => 'The character preset used by this conversation is missing or was deleted.';

  @override
  String get presetDisableAndSend => 'Turn off role mode and send';

  @override
  String get presetUnavailableBadge => 'Character unavailable';

  @override
  String get builtInPresets => 'Built-in Presets';

  @override
  String get userPresets => 'User Presets';

  @override
  String get noPresetsAvailable => 'No presets available';

  @override
  String get importXmlHint => 'Tap the + button in the top right to import preset files';

  @override
  String get importPresetDialogTitle => 'Import Preset';

  @override
  String get presetNamePlaceholder => 'Preset Name';

  @override
  String get descriptionPlaceholder => 'Description';

  @override
  String get authorPlaceholder => 'Author';

  @override
  String get importButton => 'Import';

  @override
  String get presetImportErrorTitle => 'Character Card Import Failed';

  @override
  String get presetImportErrorEmpty => 'The file is empty.';

  @override
  String get presetImportErrorTooLarge => 'The file exceeds the 200 KB limit.';

  @override
  String get presetImportErrorInvalidUtf8 => 'The file is not valid UTF-8 text.';

  @override
  String get presetImportErrorInvalidXml => 'The XML is malformed.';

  @override
  String get presetImportErrorInvalidRoot => 'The root element must be <system_instruction>.';

  @override
  String get presetImportWarningNameMissing => 'No <role_name> found; the file name will be used.';

  @override
  String get presetImportDuplicateTitle => 'Character card already exists';

  @override
  String presetImportDuplicateMessage(String name) {
    return '\"$name\" already exists. Import anyway?';
  }

  @override
  String get presetImportAnyway => 'Import anyway';

  @override
  String get presetIconLabel => 'Icon';

  @override
  String get presetVersionPlaceholder => 'Version';

  @override
  String get presetLanguageLabel => 'Language';

  @override
  String get presetLanguageAny => 'Any';

  @override
  String get presetTagsLabel => 'Tags';

  @override
  String get presetLengthLabel => 'Length';

  @override
  String get presetTagsPlaceholder => 'Tags (comma separated)';

  @override
  String get presetFilterAll => 'All';

  @override
  String get presetFilterNoResults => 'No presets match this filter';

  @override
  String get presetDuplicate => 'Duplicate to My Presets';

  @override
  String get presetDuplicateSuffix => ' (copy)';

  @override
  String get presetExport => 'Export card';

  @override
  String get presetExportSuccess => 'Exported';

  @override
  String get presetExportFailed => 'Export failed';

  @override
  String get includePresetCard => 'Include character card content';

  @override
  String get includePresetCardHint => 'May contain custom or private content; applies to JSON and LumenFlow formats only';

  @override
  String get importPresetSnapshotTitle => 'Import character card';

  @override
  String importPresetSnapshotMessage(String name) {
    return 'Import character card \"$name\"?';
  }

  @override
  String presetTokenEstimate(int count) {
    return 'About $count tokens';
  }

  @override
  String get presetTokenWarning => 'Over 4,000 tokens: included on every turn, which may increase context usage.';

  @override
  String get presetTokenStrongWarning => 'Over 8,000 tokens: consider trimming the preset to reduce token usage and latency.';

  @override
  String get deletePresetDialogTitle => 'Delete Preset';

  @override
  String deletePresetConfirm(String presetName) {
    return 'Delete preset \"$presetName\"?';
  }

  @override
  String importFailedError(String error) {
    return 'Import failed: $error';
  }

  @override
  String deleteFailedError(String error) {
    return 'Delete failed: $error';
  }

  @override
  String get filePathError => 'Unable to get file path';

  @override
  String get unsupportedFileType => 'Unsupported file type';

  @override
  String get authorLabel => 'Author:';

  @override
  String get versionLabel => 'Version:';

  @override
  String loadPresetsFailed(String error) {
    return 'Failed to load presets: $error';
  }

  @override
  String get currentTime => 'The following is the current time; do not proactively state the time unless the user asks:';

  @override
  String get chatBackground => 'Chat Background';

  @override
  String get selectBackgroundImage => 'Select Background Image';

  @override
  String get changeBackgroundImage => 'Change Background Image';

  @override
  String get selectBackgroundImageDesc => 'Choose a custom background image for conversations';

  @override
  String get currentBackgroundImage => 'Background image set';

  @override
  String get clear => 'Clear';

  @override
  String get backgroundOpacity => 'Background Opacity';

  @override
  String get backgroundOpacityDesc => 'Adjust the opacity of the background image';

  @override
  String get selectImageFailed => 'Failed to select image';

  @override
  String get clearBackgroundImage => 'Clear Background Image';

  @override
  String get clearBackgroundImageConfirm => 'Clear the current background image?';

  @override
  String get birthday => 'Birthday';

  @override
  String get birthdayHint => 'Select your birthday';

  @override
  String get selectBirthday => 'Select Birthday';

  @override
  String get toolManagement => 'Tool Management';

  @override
  String get promptTools => 'Tools';

  @override
  String get addTimeToPrompt => 'Time';

  @override
  String get addTimeToPromptDesc => 'Retrieve current date and time';

  @override
  String get builtinCalculator => 'Calculator';

  @override
  String get builtinCalculatorDesc => 'Perform mathematical and arithmetic calculations';

  @override
  String get builtinTextTools => 'Text tools';

  @override
  String get builtinTextToolsDesc => 'Compare text differences and compute text statistics';

  @override
  String get builtinDateMath => 'Date math';

  @override
  String get builtinDateMathDesc => 'Date differences, adding dates, and weekday info';

  @override
  String get builtinLunarCalendar => 'Lunar calendar';

  @override
  String get builtinLunarCalendarDesc => 'Convert solar and Chinese lunar dates';

  @override
  String get builtinUserProfile => 'User profile';

  @override
  String get builtinUserProfileDesc => 'Allow the model to read your name, gender, and birthday on demand';

  @override
  String get builtinUnitConvert => 'Unit converter';

  @override
  String get builtinUnitConvertDesc => 'Convert common units of length, mass, temperature, and more';

  @override
  String get builtinCurrencyConvert => 'Currency converter';

  @override
  String get builtinCurrencyConvertDesc => 'Compare and convert currencies using UnionPay, Visa, and Mastercard daily rates';

  @override
  String get worldInfo => 'World Info';

  @override
  String get worldInfoBackground => 'World Background';

  @override
  String get worldInfoInjectionNotice => 'The following is world-info background, not a user message. Use it naturally; do not repeat it verbatim.';

  @override
  String get worldInfoEntryPriorityLabel => 'Priority';

  @override
  String get worldInfoEntryGroupLabel => 'Group';

  @override
  String get worldInfoEntryProbabilityLabel => 'Probability';

  @override
  String get worldInfoEntryStickyLabel => 'Sticky';

  @override
  String get worldInfoEntryCooldownLabel => 'Cooldown';

  @override
  String get worldInfoEntryRecursionLabel => 'Recursion';

  @override
  String get worldInfoCategoryCharacter => 'Character';

  @override
  String get worldInfoCategoryLocation => 'Location';

  @override
  String get worldInfoCategoryItem => 'Item';

  @override
  String get worldInfoCategoryRule => 'Rule';

  @override
  String get worldInfoCategoryEvent => 'Event';

  @override
  String get worldInfoCategoryLore => 'Lore';

  @override
  String get worldInfoCategoryOther => 'Other';

  @override
  String get worldInfoMatchSubstring => 'Substring';

  @override
  String get worldInfoMatchWord => 'Word';

  @override
  String get worldInfoMatchRegex => 'Regex';

  @override
  String get worldInfoPositionSystem => 'System prompt';

  @override
  String get worldInfoPositionBeforePreset => 'Before character card';

  @override
  String get worldInfoPositionAfterPreset => 'After character card';

  @override
  String get worldInfoPositionAtDepth => 'At chat depth';

  @override
  String get worldInfoSkipDisabled => 'Disabled';

  @override
  String get worldInfoSkipNoPrimaryKey => 'Primary key not matched';

  @override
  String get worldInfoSkipMissingSecondaryKey => 'Secondary key not matched';

  @override
  String get worldInfoSkipCooldown => 'Cooling down';

  @override
  String get worldInfoSkipProbability => 'Probability check failed';

  @override
  String get worldInfoSkipGroup => 'Another entry in the group is active';

  @override
  String get worldInfoSkipBudget => 'Entry token budget exceeded';

  @override
  String get worldInfoTestText => 'Test text';

  @override
  String get worldInfoMatched => 'Matched entries';

  @override
  String get worldInfoUnmatched => 'Inactive entries';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return 'Background $background · Entries $entry · Total $total tokens';
  }

  @override
  String get worldInfoNoMatches => 'No entries matched';

  @override
  String get lumenflowInvalidArchive => 'Invalid LumenFlow archive';

  @override
  String get lumenflowMissingCharacter => 'LumenFlow archive is missing the character card file';

  @override
  String get lumenflowWorldInfoInvalid => 'World info file is invalid or corrupt';

  @override
  String get lumenflowAvatarInvalid => 'Avatar image is invalid or corrupt';

  @override
  String get lumenflowIllustrationInvalid => 'Illustration image is invalid or corrupt';

  @override
  String get lumenflowLegacyUnsupported => 'Legacy LumenFlow format is not supported';

  @override
  String get presetSectionWorldviewBackground => 'Worldview & Background';

  @override
  String get presetSectionAppearance => 'Appearance & Traits';

  @override
  String get presetSectionPersonality => 'Personality & Logic';

  @override
  String get presetSectionAddressing => 'Addressing Rules';

  @override
  String get presetSectionLinguistic => 'Linguistic Style';

  @override
  String get presetSectionBehavior => 'Behavior & Narrative';

  @override
  String get presetSectionInteraction => 'Interaction Strategy';

  @override
  String get presetSectionInternalMonologue => 'Internal Monologue';

  @override
  String get presetSectionEmotionalDepth => 'Emotional Depth';

  @override
  String get presetSectionKnowledgeFilter => 'Knowledge Filter';

  @override
  String get presetSectionNegativeConstraints => 'Negative Constraints';

  @override
  String get presetSectionExampleDialogue => 'Dialogue Examples';

  @override
  String get presetSectionUserProfile => 'User Profile';

  @override
  String get presetDetailNoWorldInfo => 'No World Info configured for this character card.';

  @override
  String get presetDetailNoIllustration => 'No illustration';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return 'Entries $entries · Scan depth $scanDepth · Budget $budget tokens';
  }

  @override
  String get providersAndModels => 'Providers & Models';

  @override
  String get conversationAndMemory => 'Chat & Memory';

  @override
  String get appearanceAndLanguage => 'Appearance & Language';

  @override
  String get notificationsDataAbout => 'System & Data';

  @override
  String get characters => 'Characters';

  @override
  String get mcpServers => 'MCP Servers';

  @override
  String get addMcpServer => 'Add MCP Server';

  @override
  String get deleteMcpServer => 'Delete MCP Server';

  @override
  String get mcpServerName => 'Server Name';

  @override
  String get mcpServerUrl => 'Server URL';

  @override
  String get mcpTestConnection => 'Test Connection';

  @override
  String mcpConnectedToolsCount(int count) {
    return 'Connected, $count tools found';
  }

  @override
  String get mcpNoToolsReturned => 'Connected, no tools returned';

  @override
  String get mcpInvalidConfig => 'Please enter a name and valid URL';

  @override
  String get mcpHeadersTitle => 'Request Headers';

  @override
  String get addHeader => 'Add Header';

  @override
  String get headerKeyPlaceholder => 'Key (e.g. Authorization)';

  @override
  String get headerValuePlaceholder => 'Value';

  @override
  String get mcpPlatformSupported => 'The active platform supports tool calling via HTTP / SSE MCP servers.';

  @override
  String get mcpPlatformUnsupported => 'The active platform does not support tool calling.';

  @override
  String get inspectorMemoryAndLore => 'Memory & Lore';

  @override
  String get worldInfoTriggerTest => 'Trigger Test';

  @override
  String get startChat => 'Start Chat';

  @override
  String get editPreset => 'Edit Preset';

  @override
  String get enablePlatform => 'Set as Active Provider';

  @override
  String get availableModels => 'Available Models';

  @override
  String get defaultModelLabel => 'Default Model';

  @override
  String get userProfileSummarySubtitle => 'Profile, gender & birthday';

  @override
  String get pinnedConversations => 'Pinned';

  @override
  String get recentConversations => 'Recent';

  @override
  String get exportAction => 'Export';

  @override
  String get presetOverview => 'Character';

  @override
  String get worldInfoSkipStageLocked => 'Stage locked';

  @override
  String get worldInfoSkipMetricLocked => 'Metric condition not met';

  @override
  String presetIssueGrowthInvalid(String name) {
    return 'Growth config for \"$name\" is invalid or corrupt; loaded as a standard card';
  }

  @override
  String get lumenflowGrowthInvalid => 'Growth config file is invalid or corrupt and will be skipped';

  @override
  String get lumenflowStageImagesInvalid => 'Some stage images are invalid or corrupt and will be skipped';

  @override
  String get growthBadgeLabel => 'Growth';

  @override
  String growthStageSummary(int count) {
    return 'Growth · $count stages';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return 'Growth · $count stages · Branching';
  }

  @override
  String get growthEndingBadge => 'Ending';

  @override
  String get growthCustomNickname => 'Special Nickname';

  @override
  String get growthMetricsSection => 'Growth Metrics';

  @override
  String get growthMilestonesSection => 'Growth Milestones';

  @override
  String get growthMilestonesEmpty => 'No milestones reached yet; progress updates automatically during conversation.';

  @override
  String get growthControlsSection => 'Growth Controls';

  @override
  String get growthSwitchStage => 'Switch Stage';

  @override
  String get growthSwitchStageTitle => 'Select Stage';

  @override
  String get growthLockAuto => 'Lock Auto Growth';

  @override
  String get growthLockAutoDesc => 'Stay in the current stage and pause automatic transitions';

  @override
  String get growthResetAction => 'Reset Growth in This Chat';

  @override
  String get growthResetTitle => 'Reset Growth Progress';

  @override
  String get growthResetConfirm => 'Reset stage, growth metrics, and milestones for this conversation? Messages will be preserved.';

  @override
  String get growthMemoryCompressionOffHint => 'Automatic growth requires Memory Compression to be enabled. You can still switch stages manually.';

  @override
  String growthStageChangedBanner(String stage) {
    return 'Stage Transition · Entered \"$stage\"';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · Entered \"$stage\"';
  }

  @override
  String get growthSpoilerToggle => 'Show Full Growth & Hidden Lore';

  @override
  String get growthStagesOverview => 'Growth Stages';

  @override
  String growthHiddenLoreCount(int count) {
    return '$count hidden entries waiting to be unlocked in this chat';
  }

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return 'Unlocked $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'Simulate Stage';

  @override
  String get growthPlaythroughNote => 'Growth progress is stored per conversation; new conversations start from the initial stage.';

  @override
  String get growthManualSwitchReason => 'Manual stage switch';

  @override
  String get growthLockedBadge => 'Locked';

  @override
  String get builtinWebSearch => 'Web Search & Fetch';

  @override
  String get builtinWebSearchDesc => 'Search the web using configured search engines and extract clean webpage content';

  @override
  String get studioCreateCharacterCard => 'New Character Card';

  @override
  String get studioImportCharacterCard => 'Import Character Card (.lumenflow / XML / TXT)';

  @override
  String get studioTitleNew => 'Character Studio';

  @override
  String get studioTitleEdit => 'Edit Character Card';

  @override
  String get studioDraftsButton => 'Drafts';

  @override
  String get studioTabCharacter => 'Card';

  @override
  String get studioTabWorldInfo => 'Lore';

  @override
  String get studioTabGrowth => 'Growth';

  @override
  String get studioTabMeta => 'Assets';

  @override
  String get studioTabPreview => 'Export';

  @override
  String get studioEmptyContentTitle => 'Empty Content';

  @override
  String get studioEmptyContentMessage => 'Please fill in the character fields or raw prompt text first.';

  @override
  String get studioExportInvalidTitle => 'Cannot Export .lumenflow';

  @override
  String get studioExportInvalidMessage => 'Please write a valid <system_instruction> XML character card first.';

  @override
  String get studioExportFailedTitle => 'Export Failed';

  @override
  String get studioUnnamedCharacter => 'Unnamed Character';

  @override
  String studioDraftsTitle(Object count) {
    return 'Local Drafts ($count)';
  }

  @override
  String get studioNewBlankCard => 'New Blank Card';

  @override
  String get studioNoDrafts => 'No saved drafts yet. Drafts are saved automatically while editing.';

  @override
  String get studioCurrentDraftSuffix => ' (Current)';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return 'Updated $month/$day $time';
  }

  @override
  String get studioEditModeSection => 'Edit Mode';

  @override
  String get studioEditModeFooter => 'Structured form generates standard <system_instruction> XML automatically; switch to Raw mode to paste or fine-tune XML / TXT.';

  @override
  String get studioModeStructured => 'Structured Form';

  @override
  String get studioModeRaw => 'Raw XML / TXT';

  @override
  String get studioRawSourceSection => 'Raw Prompt Source';

  @override
  String get studioRawSourceLabel => 'XML / TXT Body';

  @override
  String get studioMetaCoreSection => 'Core Identity (Meta)';

  @override
  String get studioRoleNameLabel => 'Character Name';

  @override
  String get studioRoleNamePlaceholder => 'e.g. Lu Yao';

  @override
  String get studioRoleNameEnLabel => 'English Name / Alias (Optional)';

  @override
  String get studioRoleNameEnPlaceholder => 'e.g. Aria';

  @override
  String get studioIdentityLabel => 'Identity';

  @override
  String get studioIdentityPlaceholder => 'Brief role, occupation, or relationship to the user';

  @override
  String get studioPhilosophyLabel => 'Core Philosophy';

  @override
  String get studioPhilosophyPlaceholder => 'Core beliefs, principles, or inner drive';

  @override
  String get studioAppearancePersonalitySection => 'Appearance & Personality';

  @override
  String get studioAppearanceLabel => 'Appearance (<appearance_traits>)';

  @override
  String get studioAppearancePlaceholder => 'Hair, eyes, attire, demeanor, and visual details';

  @override
  String get studioPersonalityLabel => 'Personality Logic (<personality_logic>)';

  @override
  String get studioPersonalityPlaceholder => 'Core traits, contrasts, emotional triggers, motivations';

  @override
  String get studioSpeechInteractionSection => 'Speech & Interaction';

  @override
  String get studioAddressingLabel => 'Addressing (<addressing_protocol>)';

  @override
  String get studioAddressingPlaceholder => 'Self-reference and how they address the user';

  @override
  String get studioLinguisticLabel => 'Linguistic Style (<linguistic_style>)';

  @override
  String get studioLinguisticPlaceholder => 'Catchphrases, rhythm, vocabulary, punctuation habits';

  @override
  String get studioBehaviorLabel => 'Behavior & Narrative (<behavior_narrative_rules>)';

  @override
  String get studioBehaviorPlaceholder => 'Action description style, POV, pacing habits';

  @override
  String get studioInteractionLabel => 'Interaction Strategy (<interaction_strategy>)';

  @override
  String get studioInteractionPlaceholder => 'How they respond to questions, comfort, or advance dialogue';

  @override
  String get studioAdvancedSection => 'Advanced Mind & Constraints (Optional)';

  @override
  String get studioAdvancedCollapse => 'Hide Advanced Tags';

  @override
  String get studioAdvancedExpand => 'Show Internal Monologue / Emotional Depth / Knowledge / Constraints';

  @override
  String get studioInternalMonologueLabel => 'Internal Monologue (<internal_monologue>)';

  @override
  String get studioInternalMonologuePlaceholder => 'Optional: how inner thoughts are shown';

  @override
  String get studioEmotionalDepthLabel => 'Emotional Depth (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => 'Optional: emotional layers and vulnerability';

  @override
  String get studioKnowledgeFilterLabel => 'Knowledge Filter (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => 'Optional: what the character knows and does not know';

  @override
  String get studioNegativeConstraintsLabel => 'Negative Constraints (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => 'Optional: forbidden OOC behaviors, never speak for the user, etc.';

  @override
  String get studioExampleSection => 'Example Dialogue';

  @override
  String get studioExampleLabel => 'Example Dialogue (<example_dialogue>)';

  @override
  String get studioExamplePlaceholder => 'Provide 1-3 sample exchanges to anchor tone and style';

  @override
  String get studioMetaProfileSection => 'Card Metadata';

  @override
  String get studioVisualAssetsSection => 'Avatar & Illustration';

  @override
  String get studioVisualAssetsFooter => 'Supports PNG / JPG / WebP. Images are automatically normalized (1:1 for avatar, portrait transparent PNG for illustration).';

  @override
  String get studioAvatarTitle => 'Avatar';

  @override
  String get studioIllustrationTitle => 'Illustration';

  @override
  String get studioAssetSet => 'Configured';

  @override
  String get studioAssetUnset => 'Not set';

  @override
  String get studioPickImage => 'Choose Image';

  @override
  String get studioReplaceImage => 'Replace';

  @override
  String get studioWorldInfoSwitchSection => 'World Info';

  @override
  String get studioWorldInfoSwitchFooter => 'Includes world_info.json with the card to inject lore dynamically by keywords.';

  @override
  String get studioWorldInfoEnable => 'Enable World Info';

  @override
  String get studioWorldInfoGlobalSection => 'Global Background & Budget';

  @override
  String get studioWorldInfoBgLabel => 'World Background (Always Injected)';

  @override
  String get studioWorldInfoBgPlaceholder => 'Setting tone, era, core world rules, etc.';

  @override
  String get studioWorldInfoScanDepth => 'Scan Depth';

  @override
  String get studioWorldInfoBudget => 'Token Budget';

  @override
  String get studioWorldInfoMinAct => 'Min Active';

  @override
  String get studioWorldInfoRecDepth => 'Recursion';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return 'World Info Entries ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'Search title, keywords, or content...';

  @override
  String get studioWorldInfoAddEntry => 'Add Entry';

  @override
  String get studioWorldInfoEmptyEntries => 'No World Info entries yet. Tap Add Entry to create one.';

  @override
  String get studioWorldInfoNoMatch => 'No matching entries.';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return 'Keys: $keys · Priority $priority';
  }

  @override
  String get studioWorldInfoTestSection => 'Activation Test';

  @override
  String get studioWorldInfoTestPlaceholder => 'Enter sample chat text to test matched entries...';

  @override
  String get studioWorldInfoTestRun => 'Test';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return 'Matched $count entries · ~$tokens tokens';
  }

  @override
  String get studioWiEntryNewTitle => 'New World Info Entry';

  @override
  String get studioWiEntryEditTitle => 'Edit World Info Entry';

  @override
  String get studioWiEntryInvalidTitle => 'Cannot Save Entry';

  @override
  String get studioWiEntryInvalidMessage => 'Please enter at least 1 trigger keyword and entry content.';

  @override
  String get studioWiEntryTriggerSection => 'Triggers & Content';

  @override
  String get studioWiEntryEnable => 'Enabled';

  @override
  String get studioWiEntryTitleLabel => 'Title';

  @override
  String get studioWiEntryTitlePlaceholder => 'e.g. Starport Laws';

  @override
  String get studioWiEntryKeysLabel => 'Primary Keys (comma or newline separated)';

  @override
  String get studioWiEntryKeysPlaceholder => 'starport, harbor, pass';

  @override
  String get studioWiEntrySecKeysLabel => 'Secondary Keys (optional, must match with primary)';

  @override
  String get studioWiEntrySecKeysPlaceholder => 'Leave empty to require primary keys only';

  @override
  String get studioWiEntryContentLabel => 'Content';

  @override
  String get studioWiEntryContentPlaceholder => 'Lore injected when keywords match';

  @override
  String get studioWiEntryMatchSection => 'Matching & Position';

  @override
  String get studioWiEntryCategory => 'Category';

  @override
  String get studioWiEntryMatchMode => 'Match Mode';

  @override
  String get studioWiMatchSubstring => 'Substring';

  @override
  String get studioWiMatchWord => 'Whole Word';

  @override
  String get studioWiMatchRegex => 'Regex';

  @override
  String get studioWiEntryPosition => 'Position';

  @override
  String get studioWiPosBeforePreset => 'Before Card';

  @override
  String get studioWiPosAfterPreset => 'After Card';

  @override
  String get studioWiPosAtDepth => 'At Depth';

  @override
  String get studioWiEntryCaseSensitive => 'Case Sensitive';

  @override
  String get studioWiEntryRecursive => 'Allow Recursive Triggers';

  @override
  String get studioWiEntryAdvancedSection => 'Advanced Scheduling';

  @override
  String get studioWiEntryPriority => 'Priority (higher runs first)';

  @override
  String get studioWiEntryDepth => 'Depth (messages from latest)';

  @override
  String get studioWiEntryGroup => 'Inclusion Group (max 1 active per group)';

  @override
  String get studioWiEntryGroupPlaceholder => 'Optional';

  @override
  String get studioWiEntryProbability => 'Probability (0-100)';

  @override
  String get studioWiEntrySticky => 'Sticky Turns';

  @override
  String get studioWiEntryCooldown => 'Cooldown Turns';

  @override
  String get studioWiCatCharacter => 'Character';

  @override
  String get studioWiCatLocation => 'Location';

  @override
  String get studioWiCatItem => 'Item';

  @override
  String get studioWiCatRule => 'Rule';

  @override
  String get studioWiCatEvent => 'Event';

  @override
  String get studioWiCatLore => 'Lore';

  @override
  String get studioWiCatOther => 'Other';

  @override
  String get studioGrowthSwitchSection => 'Character Growth';

  @override
  String get studioGrowthSwitchFooter => 'Includes growth.json to track intimacy, custom metrics, and relationship stages per conversation.';

  @override
  String get studioGrowthEnable => 'Enable Growth System';

  @override
  String get studioGrowthIntimacySection => 'Built-in Intimacy Axis';

  @override
  String get studioGrowthIntimacyLabel => 'Display Label (defaults to Intimacy)';

  @override
  String get studioGrowthIntimacyLabelPh => 'e.g. Trust / Bond';

  @override
  String get studioGrowthIntimacyDesc => 'Semantic Guide (for model)';

  @override
  String get studioGrowthIntimacyDescPh => 'e.g. Familiarity and trust, not necessarily romance';

  @override
  String get studioGrowthInitVal => 'Initial (0-100)';

  @override
  String get studioGrowthMaxGain => 'Max +/turn';

  @override
  String get studioGrowthMaxLoss => 'Max -/turn';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return 'Custom Metrics ($count/$max)';
  }

  @override
  String get studioGrowthAddMetric => 'Add Custom Metric';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return 'Growth Stages ($count/$max)';
  }

  @override
  String get studioGrowthAddStage => 'Add Stage';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return 'Range $min~$max · Init $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · Hidden';

  @override
  String get studioGrowthStageInitialTag => 'Initial';

  @override
  String get studioGrowthStageEndingTag => 'Ending';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID: $id · $transitions transitions$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · Avatar';

  @override
  String get studioGrowthStageIllustrationTag => ' · Illustration';

  @override
  String get studioGrowthMetricNewTitle => 'New Metric';

  @override
  String get studioGrowthMetricEditTitle => 'Edit Metric';

  @override
  String get studioGrowthMetricInvalid => 'ID must start with a lowercase letter (a-z, 0-9, _ only, not intimacy) and have a display name.';

  @override
  String get studioGrowthMetricDefSection => 'Metric Definition';

  @override
  String get studioGrowthMetricIdLabel => 'ID (lowercase)';

  @override
  String get studioGrowthMetricNameLabel => 'Display Name';

  @override
  String get studioGrowthMetricNamePh => 'Trust';

  @override
  String get studioGrowthMetricDescLabel => 'Description (Optional)';

  @override
  String get studioGrowthMetricDescPh => 'Level of trust toward the user';

  @override
  String get studioGrowthMetricMinLabel => 'Min';

  @override
  String get studioGrowthMetricMaxLabel => 'Max';

  @override
  String get studioGrowthMetricInitLabel => 'Initial';

  @override
  String get studioGrowthMetricHideSwitch => 'Hide Value from User';

  @override
  String get studioGrowthStageNewTitle => 'New Stage';

  @override
  String get studioGrowthStageEditTitle => 'Edit Stage';

  @override
  String get studioGrowthStageInvalid => 'Stage ID must start with a lowercase letter (a-z, 0-9, _ only) and have a stage name.';

  @override
  String get studioGrowthStageBasicSection => 'Stage Info';

  @override
  String get studioGrowthStageIdLabel => 'Stage ID (lowercase)';

  @override
  String get studioGrowthStageNameLabel => 'Stage Name';

  @override
  String get studioGrowthStageNamePh => 'First Meeting';

  @override
  String get studioGrowthStageSummaryLabel => 'Summary';

  @override
  String get studioGrowthStageSummaryPh => 'Describe the relationship state in this stage';

  @override
  String get studioGrowthStageOverlayLabel => 'Prompt Overlay';

  @override
  String get studioGrowthStageOverlayPh => 'Behavior guidance injected while in this stage';

  @override
  String get studioGrowthStageSetInitial => 'Set as Initial Stage';

  @override
  String get studioGrowthStageSetEnding => 'Set as Ending Stage';

  @override
  String get studioGrowthStageAssetsSection => 'Stage-Specific Assets (Optional)';

  @override
  String get studioGrowthStagePickAvatar => 'Stage Avatar';

  @override
  String get studioGrowthStageChangeAvatar => 'Change Avatar';

  @override
  String get studioGrowthStagePickIllustration => 'Stage Illustration';

  @override
  String get studioGrowthStageChangeIllustration => 'Change Illustration';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return 'Transitions ($count)';
  }

  @override
  String get studioGrowthStageTransitionDefault => 'Metric condition';

  @override
  String get studioGrowthStageAddTransition => 'Add Transition';

  @override
  String get studioGrowthDefaultStageName => 'First Meeting';

  @override
  String get studioGrowthDefaultStageSummary => 'Initial encounter and first impressions.';

  @override
  String get studioInvalidFormatTitle => 'Invalid Format';

  @override
  String get studioPreviewOverviewSection => 'Card Overview';

  @override
  String get studioAnonymousAuthor => 'Anonymous';

  @override
  String get studioPreviewStatsSection => 'Size & Modules';

  @override
  String get studioPreviewStatsNotEnabled => 'Disabled';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count entries (~$tokens tokens)';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages stages · $metrics metrics (~$tokens tokens)';
  }

  @override
  String get studioPreviewVisualAssets => 'Visual Assets';

  @override
  String get studioPreviewHasAvatar => 'Avatar';

  @override
  String get studioPreviewNoAvatar => 'No Avatar';

  @override
  String get studioPreviewHasIllustration => 'Illustration';

  @override
  String get studioPreviewNoIllustration => 'No Illustration';

  @override
  String get studioPreviewSaveSection => 'Save & Export';

  @override
  String get studioPreviewSaveUpdate => 'Save Changes to Library';

  @override
  String get studioPreviewSaveCreate => 'Save to Library';

  @override
  String get studioPreviewExportArchive => 'Export .lumenflow Archive';

  @override
  String get studioPreviewSourceSection => 'Source Preview';

  @override
  String get studioPreviewSourceCollapse => 'Hide Source';

  @override
  String get studioPreviewSourceExpand => 'Show Generated Card Source';

  @override
  String get studioWorldInfoNameLabel => 'World Info Name';

  @override
  String get studioWorldInfoNamePlaceholder => 'e.g. Starport Chronicles';

  @override
  String get studioWorldInfoDescLabel => 'Description (Optional)';

  @override
  String get studioWorldInfoDescPlaceholder => 'Brief summary of this lorebook';

  @override
  String get studioWorldInfoImportJson => 'Import JSON';

  @override
  String get studioWorldInfoExportJson => 'Export JSON';

  @override
  String get studioWorldInfoEnableAll => 'Enable All';

  @override
  String get studioWorldInfoDisableAll => 'Disable All';

  @override
  String get studioWorldInfoFilterAll => 'All';

  @override
  String get studioWorldInfoDuplicate => 'Duplicate';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return 'Background $bg + Entries $entry = Total $total tokens';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return 'Skipped $count ($reasons)';
  }

  @override
  String get studioWiEntryTagsLabel => 'Tags (comma separated, optional)';

  @override
  String get studioWiEntryTagsPlaceholder => 'core, faction, city';

  @override
  String get studioWiEntryRegexInvalid => 'Invalid regular expression in keywords.';

  @override
  String get studioWiUnlockSection => 'Growth Unlock Gate (Optional)';

  @override
  String get studioWiUnlockStagesLabel => 'Allowed Stage IDs (comma separated)';

  @override
  String get studioWiUnlockStagesPh => 'e.g. stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => 'Min Intimacy';

  @override
  String get studioWiUnlockMaxIntimacy => 'Max Intimacy';

  @override
  String get studioWiUnlockMetricsLabel => 'Metric Conditions (one per line: trust >= 40)';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => 'Hide from user until unlocked';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return 'Invalid condition syntax: $lines';
  }

  @override
  String get studioGrowthImportJson => 'Import JSON';

  @override
  String get studioGrowthExportJson => 'Export JSON';

  @override
  String get studioGrowthValidationErrorTitle => 'Growth Configuration Issues';

  @override
  String get studioGrowthMetricMaxGainLabel => 'Max Gain / Turn';

  @override
  String get studioGrowthMetricMaxLossLabel => 'Max Loss / Turn';

  @override
  String get studioGrowthStageInitialRequired => 'At least 1 stage must remain marked as the initial stage.';

  @override
  String get studioGrowthTransitionNewTitle => 'New Transition';

  @override
  String get studioGrowthTransitionEditTitle => 'Edit Transition';

  @override
  String get studioGrowthTransitionIdLabel => 'Transition ID (lowercase)';

  @override
  String get studioGrowthTransitionTargetLabel => 'Target Stage';

  @override
  String get studioGrowthTransitionTitleLabel => 'Milestone Title (Optional)';

  @override
  String get studioGrowthTransitionTitlePh => 'e.g. Opening Up';

  @override
  String get studioGrowthTransitionPriorityLabel => 'Priority (higher runs first)';

  @override
  String get studioGrowthTransitionReversible => 'Reversible';

  @override
  String get studioGrowthTransitionConditionsLabel => 'Metric Conditions (one per line: intimacy >= 40)';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => 'Narrative Trigger (Optional)';

  @override
  String get studioGrowthTransitionNarrativePh => 'e.g. Choosing to trust each other in crisis';

  @override
  String get studioGrowthTransitionBeatLabel => 'Transition Beat (Optional)';

  @override
  String get studioGrowthTransitionBeatPh => 'Scene direction injected when transitioning';

  @override
  String get studioGrowthTransitionInvalid => 'Please provide a valid lowercase ID, target stage, and at least one metric condition or narrative trigger.';

  @override
  String get studioGrowthTransitionNoTarget => 'Create at least 2 stages before adding a transition.';

  @override
  String get studioRawToStructuredConfirmTitle => 'Switch to Structured Form?';

  @override
  String get studioRawToStructuredConfirmMessage => 'The current text is not standard <system_instruction> XML (or has syntax errors). Switching back will keep previous form fields instead. Continue?';

  @override
  String get studioRawToStructuredConfirmAction => 'Switch';

  @override
  String get studioWiPosSystem => 'System';

  @override
  String get studioCopySuffix => ' (Copy)';

  @override
  String get studioWiMerge => 'Merge';

  @override
  String studioWiMergeSuccess(int count) {
    return 'Merged $count entries';
  }

  @override
  String get studioWiSelectVisible => 'Select All';

  @override
  String get studioWiClearSelection => 'Clear Selection';

  @override
  String get studioWiEnableSelected => 'Enable Selected';

  @override
  String get studioWiDisableSelected => 'Disable Selected';

  @override
  String get studioWiDeleteSelected => 'Delete Selected';

  @override
  String studioWiSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get studioWiLimitError => 'World Info limit exceeded (max 500 entries, content <= 4000 chars, <= 20 keys, regex <= 200 chars, group <= 64 chars).';

  @override
  String get studioWiKeysRegexLabel => 'Primary Regex Keys (one per line)';

  @override
  String get studioWiSecondaryRegexLabel => 'Secondary Regex Keys (one per line, optional)';

  @override
  String get studioWiTestHint => 'One simulated message per line; last line is current.';

  @override
  String get studioWiTestStageLabel => 'Simulated Stage';

  @override
  String get studioWiTestIntimacyLabel => 'Simulated Intimacy';

  @override
  String get studioWiSkipDisabled => 'Disabled';

  @override
  String get studioWiSkipStageLocked => 'Stage locked';

  @override
  String get studioWiSkipMetricLocked => 'Metric locked';

  @override
  String get studioWiSkipNoPrimaryKey => 'No primary key matched';

  @override
  String get studioWiSkipMissingSecondaryKey => 'Secondary key missing';

  @override
  String get studioWiSkipCooldown => 'On cooldown';

  @override
  String get studioWiSkipProbability => 'Probability missed';

  @override
  String get studioWiSkipGroup => 'Group conflict';

  @override
  String get studioWiSkipBudget => 'Budget exceeded';

  @override
  String get studioDraftDuplicate => 'Duplicate';

  @override
  String get studioDraftRename => 'Rename';

  @override
  String get studioDraftRenameHint => 'Enter draft name';

  @override
  String get studioImportFileAction => 'Load .xml / .lumenflow into Studio';

  @override
  String get studioDownloadXml => 'Download XML';

  @override
  String get studioCopyXml => 'Copy Content';

  @override
  String get studioCopied => 'Copied to clipboard';

  @override
  String get studioClearForm => 'Clear Form';

  @override
  String get studioClearFormConfirm => 'Clear all current fields, World Info, growth configuration, and image assets? This cannot be undone.';

  @override
  String studioValidationFailed(String error) {
    return 'Validation failed: $error';
  }

  @override
  String get studioGrowthTextTooLong => 'Text exceeds length limit (name <= 80, summary/description <= 300, overlay <= 2000, intimacy label <= 40).';

  @override
  String get studioInvalidNumberError => 'Please enter a valid integer.';

  @override
  String get tokenUsageTitle => 'Token Usage';

  @override
  String get tokenUsageEstimatedTitle => 'Token Usage (Est.)';

  @override
  String get tokenUsageInputLabel => 'Input';

  @override
  String get tokenUsageOutputLabel => 'Output';

  @override
  String get tokenUsageTotalLabel => 'Total';

  @override
  String tokenUsageCachedPart(String count) {
    return 'Cached $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return 'Reasoning $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return 'In $input · Out $output · Total $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '~$total tokens';
  }

  @override
  String get conversationModelSelectorTitle => 'Conversation Model';

  @override
  String get conversationModelBindingHint => 'Applies to this conversation only; global default stays unchanged';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return 'Follow global default ($platform · $model)';
  }

  @override
  String get lumenflowPassphraseRequired => 'This backup is encrypted. Please enter the passphrase.';

  @override
  String get lumenflowInvalidPassphrase => 'Incorrect passphrase or corrupted backup file.';

  @override
  String get backupPassphraseSetTitle => 'Set Backup Passphrase';

  @override
  String get backupPassphraseSetMessage => 'Set a passphrase to encrypt your API keys and private data. Store it safely—backups cannot be recovered if the passphrase is lost.';

  @override
  String get backupPassphrasePlaceholder => 'Enter passphrase (at least 6 characters)';

  @override
  String get backupPassphraseConfirmPlaceholder => 'Confirm passphrase';

  @override
  String get backupPassphraseTooShort => 'Passphrase must be at least 6 characters.';

  @override
  String get backupPassphraseMismatch => 'Passphrases do not match.';

  @override
  String get backupPassphraseEnterTitle => 'Enter Backup Passphrase';

  @override
  String get backupPassphraseEnterMessage => 'This backup is encrypted. Enter the encryption passphrase to continue.';

  @override
  String get backupPassphraseEnterPlaceholder => 'Enter passphrase';

  @override
  String get backupPassphraseEmpty => 'Please enter the passphrase.';

  @override
  String get backupPassphraseUnlock => 'Unlock & Continue';

  @override
  String get backupPassphraseEncryptAndExport => 'Encrypt & Export';

  @override
  String get skillsSectionTitle => 'AI Skills';

  @override
  String get skillsSectionFooter => 'Import SKILL.md files or ZIP skill packages so the AI can automatically load matching workflows and references when needed.';

  @override
  String get skillsImportAction => 'Import Skill (SKILL.md / ZIP)';

  @override
  String skillsImportSuccess(String name) {
    return 'Imported skill \"$name\"';
  }

  @override
  String get skillsImportFailed => 'Failed to Import Skill';

  @override
  String get skillsImportInvalidFormat => 'Not a valid skill file. Please import a SKILL.md file or a ZIP package containing SKILL.md.';

  @override
  String get skillsImportMissingSkillFile => 'No SKILL.md file found in the ZIP package.';

  @override
  String get skillsImportAmbiguousSkillFile => 'Multiple SKILL.md files found in the ZIP. Please package one skill per ZIP.';

  @override
  String get skillsImportTooLarge => 'The skill file exceeds the 10 MB size limit.';

  @override
  String get skillsImportUnsafePath => 'The skill package contains an unsafe file path and was rejected.';

  @override
  String get skillsOverwriteTitle => 'Skill Already Exists';

  @override
  String skillsOverwriteConfirm(String name) {
    return 'A skill named \"$name\" already exists. Overwrite it with the imported version?';
  }

  @override
  String get skillsOverwriteAction => 'Overwrite';

  @override
  String get skillsDeleteTitle => 'Delete Skill';

  @override
  String skillsDeleteConfirm(String name) {
    return 'Delete skill \"$name\" and its bundled reference files? This action cannot be undone.';
  }

  @override
  String skillsResourceCount(int count) {
    return '$count reference files';
  }

  @override
  String get skillsDetailResources => 'Bundled References';

  @override
  String get skillsDetailInstructions => 'Skill Instructions';

  @override
  String get accentColor => 'Accent Color';

  @override
  String get accentColorDesc => 'Choose the app accent color; changes take effect immediately';

  @override
  String get accentColorBlue => 'Blue';

  @override
  String get accentColorIndigo => 'Indigo';

  @override
  String get accentColorPurple => 'Purple';

  @override
  String get accentColorPink => 'Pink';

  @override
  String get accentColorOrange => 'Orange';

  @override
  String get accentColorGreen => 'Green';

  @override
  String get accentColorTeal => 'Teal';

  @override
  String get accentColorGraphite => 'Graphite';

  @override
  String get builtinShell => 'Terminal Command';

  @override
  String builtinShellDesc(String shells) {
    return 'Run local shell commands with confirmation before each execution ($shells)';
  }

  @override
  String get builtinShellUnavailable => 'No supported shell detected (Windows requires PowerShell 7+ or Git Bash)';

  @override
  String get shellApprovalTitle => 'Run Terminal Command?';

  @override
  String get shellApprovalShellLabel => 'Shell';

  @override
  String get shellApprovalCwdLabel => 'Working Directory';

  @override
  String get shellApprovalCommandLabel => 'Command';

  @override
  String get shellApprovalWarning => 'This command will run on your local machine. Review it carefully before proceeding.';

  @override
  String get shellApprovalRun => 'Run';

  @override
  String get shellApprovalDeny => 'Deny';

  @override
  String get toolApprovalAllowOnce => 'Allow Once';

  @override
  String get toolApprovalAllowConversation => 'Allow in This Chat';

  @override
  String get mcpApprovalTitle => 'Allow External Tool Call?';

  @override
  String get mcpApprovalServerLabel => 'Server';

  @override
  String get mcpApprovalToolLabel => 'Tool';

  @override
  String get mcpApprovalRiskDestructive => 'Destructive';

  @override
  String get mcpApprovalRiskReadOnly => 'Read-only';

  @override
  String get mcpApprovalRiskExternal => 'External';

  @override
  String get mcpApprovalWarning => 'This tool is provided by an external MCP server. Review the arguments before proceeding.';

  @override
  String get mcpApprovalDestructiveWarning => 'This tool is marked as destructive and may delete or overwrite data. Review the arguments carefully.';

  @override
  String get phoneLinkTitle => 'Phone Link';

  @override
  String get phoneLinkHostSection => 'Desktop Host Service';

  @override
  String get phoneLinkLanOnlyNote => 'Direct local network (Wi-Fi) connections only, protected end-to-end with X25519 key exchange and AES-256-GCM encryption.';

  @override
  String get phoneLinkEnableHost => 'Enable LAN Connection Service';

  @override
  String get phoneLinkEnableHostDesc => 'Allow a mobile device to pair with this desktop via QR code or pairing code';

  @override
  String phoneLinkHostRunning(String address) {
    return 'Service Running · $address';
  }

  @override
  String get phoneLinkPairingSection => 'Device Pairing';

  @override
  String get phoneLinkPairingCodeLabel => '6-Digit One-Time Pairing Code (Valid for 5 min)';

  @override
  String get phoneLinkRefreshCode => 'Regenerate Code';

  @override
  String get phoneLinkPairedDevices => 'Paired Devices';

  @override
  String get phoneLinkNoPairedDevices => 'No paired devices. Scan the QR code above or enter the 6-digit pairing code on your mobile device to pair.';

  @override
  String get phoneLinkConnected => 'Connected';

  @override
  String get phoneLinkConnecting => 'Connecting…';

  @override
  String get phoneLinkDisconnected => 'Disconnected';

  @override
  String get phoneLinkScanSection => 'QR Code Pairing';

  @override
  String get phoneLinkScanQr => 'Scan Desktop Pairing QR Code';

  @override
  String get phoneLinkScanHint => 'Align the pairing QR code displayed on Desktop Phone Link within the frame';

  @override
  String get phoneLinkInvalidQr => 'Unable to recognize a valid LumenFlow pairing QR code';

  @override
  String get phoneLinkManualSection => 'Manual Pairing';

  @override
  String get phoneLinkHostIpPlaceholder => 'Desktop LAN IP address (e.g., 192.168.1.10)';

  @override
  String get phoneLinkPortPlaceholder => 'Port number';

  @override
  String get phoneLinkCodePlaceholder => '6-digit pairing code';

  @override
  String get phoneLinkPairConnect => 'Pair & Connect';

  @override
  String get phoneLinkConnectedHostSection => 'Paired Desktop';

  @override
  String get phoneLinkConnect => 'Connect';

  @override
  String get phoneLinkDisconnect => 'Disconnect';

  @override
  String get phoneLinkUnpair => 'Unpair';

  @override
  String get phoneLinkRemoteSection => 'Continuity & Remote Execution';

  @override
  String get phoneLinkRemoteExecution => 'Execute Conversations on Desktop';

  @override
  String get phoneLinkRemoteExecutionDesc => 'Route mobile conversations through your desktop to reuse its model configuration, terminal shell, Computer Use, and MCP tools; authorization prompts remain on your mobile device';

  @override
  String get phoneLinkSyncSection => 'Full LAN Sync';

  @override
  String get phoneLinkSyncPullTitle => 'Pull from Desktop to This Device';

  @override
  String get phoneLinkSyncPullDesc => 'Sync and overwrite all conversations, memories, character cards, and settings on this device from desktop';

  @override
  String get phoneLinkSyncPullConfirm => 'This will overwrite all conversations, memories, character cards, and settings on this device with data from your desktop. Continue?';

  @override
  String get phoneLinkSyncPushTitle => 'Push from This Device to Desktop';

  @override
  String get phoneLinkSyncPushDesc => 'Sync and overwrite all conversations, memories, character cards, and settings on desktop from this device';

  @override
  String get phoneLinkSyncPushConfirm => 'This will overwrite all conversations, memories, character cards, and settings on your desktop with data from this device. Continue?';

  @override
  String get phoneLinkSyncSuccess => 'Sync Complete';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return 'Synced $conversations conversations, $memories global memories, and all attachments, character cards, and settings to desktop.';
  }

  @override
  String get phoneLinkSendHandoff => 'Hand Off Conversation to Paired Device';

  @override
  String get phoneLinkHandoffSent => 'The current conversation has been sent to the paired device.';

  @override
  String get phoneLinkHandoffReceivedTitle => 'Conversation Handoff Received';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return 'The conversation \"$title\" from \"$device\" has been synced. Open it now to continue?';
  }

  @override
  String get phoneLinkHandoffOpenNow => 'Open Now';

  @override
  String get phoneLinkAutoSync => 'Real-Time Cross-Device Sync';

  @override
  String get phoneLinkAutoSyncDesc => 'Synchronizes the active conversation bidirectionally over the same LAN and automatically catches up upon reconnecting';

  @override
  String get builtinComputerUse => 'Computer Use';

  @override
  String builtinComputerUseDesc(String backend) {
    return 'Allow the model to capture the screen and control mouse and keyboard after your approval ($backend)';
  }

  @override
  String get builtinComputerUseUnavailable => 'No supported desktop control backend detected (Linux requires xdotool and scrot or grim)';

  @override
  String get computerUseApprovalTitle => 'Allow Desktop Control Action?';

  @override
  String get computerUseApprovalTargetLabel => 'Environment';

  @override
  String get computerUseApprovalActionLabel => 'Action';

  @override
  String get computerUseApprovalControlBadge => 'Desktop Control';

  @override
  String get computerUseApprovalWarning => 'This action will capture your desktop screen or simulate mouse and keyboard input. Review the parameters before approving; you may click Stop at any time to abort.';

  @override
  String get computerUsePreviewTitle => 'Desktop View';

  @override
  String get computerUseTakeControl => 'Take control';

  @override
  String get computerUseActionScreenshot => 'Captured desktop screen';

  @override
  String get computerUseActionClick => 'Clicked at';

  @override
  String get computerUseActionDrag => 'Dragged on screen';

  @override
  String get computerUseActionMove => 'Moved cursor to';

  @override
  String get computerUseActionScroll => 'Scrolled active view';

  @override
  String get computerUseActionType => 'Typed text';

  @override
  String get computerUseActionKey => 'Pressed key';

  @override
  String get computerUseActionHotkey => 'Pressed shortcut';

  @override
  String get computerUseActionWait => 'Waited for screen update';

  @override
  String get thinkingDisplaySection => 'Thinking Process';

  @override
  String get autoExpandThinking => 'Expand Thinking by Default';

  @override
  String get autoExpandThinkingDesc => 'Automatically expand thinking traces and tool calls in responses; when disabled, they remain collapsed until opened';

  @override
  String get imageGenerationSection => 'Image Generation';

  @override
  String get gptImageLowModeration => 'Relaxed Content Filtering';

  @override
  String get gptImageLowModerationDesc => 'Use a lower content moderation level for GPT Image models; applies only to GPT Image models';

  @override
  String get builtinImageGeneration => 'Image Generation';

  @override
  String get builtinImageGenerationDesc => 'Allow chat models to automatically invoke an image model to create or edit images';

  @override
  String get imageGenerationTargetTitle => 'Default Image Model';

  @override
  String get imageGenerationTargetAuto => 'Automatic';

  @override
  String get imageGenerationModelPlaceholder => 'Leave blank for automatic selection, or enter a model ID';

  @override
  String get webSearchSettingsTitle => 'Web Search Settings';

  @override
  String get webSearchDirectEnginesSection => 'Direct Search Engines';

  @override
  String get webSearchApiEnginesSection => 'Search APIs & Custom Instances';

  @override
  String get webSearchApiKeyLabel => 'API Key';

  @override
  String get webSearchApiKeyPlaceholder => 'Enter API key';

  @override
  String get webSearchGoogleCxLabel => 'Search Engine ID';

  @override
  String get webSearchGoogleCxPlaceholder => 'Enter Custom Search Engine ID';

  @override
  String get webSearchSearxngUrlLabel => 'Instance URL';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => 'Configured';

  @override
  String get webSearchEngineNeedsConfig => 'Setup required';

  @override
  String get webSearchAtLeastOneEngine => 'Please enable at least one available search engine.';

  @override
  String get webSearchEngineBingDesc => 'Global and multilingual web search';

  @override
  String get webSearchEngineBaiduDesc => 'Chinese-focused web search';

  @override
  String get webSearchEngineDuckDuckGoDesc => 'Privacy-focused global web search';

  @override
  String get webSearchEngineYahooDesc => 'General international web search';

  @override
  String get webSearchEngineSogouDesc => 'Chinese web and news search';

  @override
  String get webSearchEngineWikipediaDesc => 'Encyclopedia articles and reference knowledge';

  @override
  String get webSearchEngineGoogleCseDesc => 'Official Google Custom Search API';

  @override
  String get webSearchEngineSerperDesc => 'Real-time Google search results API';

  @override
  String get webSearchEngineTavilyDesc => 'Search API designed for research and Q&A';

  @override
  String get webSearchEngineBraveDesc => 'Independent privacy-focused search API';

  @override
  String get webSearchEngineExaDesc => 'Semantic search API for technical and research content';

  @override
  String get webSearchEngineBochaDesc => 'Search API optimized for Chinese content';

  @override
  String get webSearchEngineSearxngDesc => 'Connect to a self-hosted or custom SearXNG instance';

  @override
  String get comfyUiServerUrlLabel => 'Server URL';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => 'Fetch Models';

  @override
  String get comfyUiFetchingModels => 'Fetching…';

  @override
  String comfyUiModelsLoaded(int count) {
    return '$count models loaded';
  }

  @override
  String get comfyUiNoModelsFound => 'Connected, but no checkpoints were found';

  @override
  String get comfyUiConnectionFailed => 'Unable to connect to ComfyUI. Verify the server address and status';

  @override
  String get comfyUiWorkflowModeLabel => 'Workflow Mode';

  @override
  String get comfyUiModeStandard => 'Standard';

  @override
  String get comfyUiModeCustom => 'Custom Workflow';

  @override
  String get comfyUiCheckpointLabel => 'Checkpoint';

  @override
  String get comfyUiCheckpointPlaceholder => 'Select or enter a checkpoint filename';

  @override
  String get comfyUiNegativePromptLabel => 'Negative Prompt (Optional)';

  @override
  String get comfyUiNegativePromptPlaceholder => 'Elements to avoid in generated images';

  @override
  String get comfyUiWidthLabel => 'Width';

  @override
  String get comfyUiHeightLabel => 'Height';

  @override
  String get comfyUiStepsLabel => 'Steps';

  @override
  String get comfyUiCfgLabel => 'CFG Scale';

  @override
  String get comfyUiCustomWorkflowLabel => 'Workflow JSON (API Format)';

  @override
  String get comfyUiCustomWorkflowPlaceholder => 'Paste an API-format workflow JSON exported from ComfyUI, or import a file';

  @override
  String get comfyUiImportWorkflowButton => 'Import JSON';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return 'Automatically detects prompt, seed, and LoadImage nodes, or use explicit placeholders: $placeholders.';
  }

  @override
  String get comfyUiInvalidServerUrl => 'Please enter a valid ComfyUI server URL.';

  @override
  String get comfyUiCheckpointRequired => 'Please select or enter a checkpoint name.';

  @override
  String get comfyUiWorkflowUiFormatError => 'Detected a UI workflow file. Please export in API format from ComfyUI.';

  @override
  String get comfyUiWorkflowInvalidJson => 'Please provide a valid ComfyUI API-format workflow JSON.';

  @override
  String get richMediaPreview => 'Preview';

  @override
  String get richMediaSource => 'Source';

  @override
  String get richMediaFullscreen => 'Fullscreen';

  @override
  String get richMediaMermaidFlowchart => 'Mermaid Flowchart';

  @override
  String get richMediaMermaidSequence => 'Mermaid Sequence';

  @override
  String get richMediaSvgDiagram => 'SVG Graphic';

  @override
  String get richMediaCanvasLight => 'Light canvas';

  @override
  String get richMediaCanvasDark => 'Dark canvas';

  @override
  String get voiceSettingsTitle => 'Local Voice';

  @override
  String get voiceRuntimeSection => 'Offline Runtime';

  @override
  String get voiceRuntimeReady => 'Offline Runtime Ready';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'ARM64 memory optimization active';

  @override
  String get voiceRuntimeProbing => 'Probing local voice runtime…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return 'Local voice runtime unavailable: $error';
  }

  @override
  String get voiceDownloadSourceTitle => 'Download Mirror';

  @override
  String get voiceDownloadSourceModelScope => 'China Mirror (Accelerated)';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => 'Offline Voice Models';

  @override
  String get voiceModelsNote => 'Speech recognition and synthesis run completely offline on your device. No audio is ever uploaded.';

  @override
  String get voiceRoleAsr => 'Speech Recognition (ASR)';

  @override
  String get voiceRoleTts => 'Text-to-Speech (TTS)';

  @override
  String get voiceRoleVad => 'Voice Activity (VAD)';

  @override
  String voiceModelInstalled(String size) {
    return 'Installed · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return 'Not installed · ~$size';
  }

  @override
  String get voiceModelRecommended => 'Recommended';

  @override
  String get voiceModelDownload => 'Download';

  @override
  String get voiceModelCancelDownload => 'Cancel';

  @override
  String get voiceModelImportFile => 'Import Archive';

  @override
  String get voiceModelImportFolder => 'Import Folder';

  @override
  String get voiceModelDelete => 'Delete';

  @override
  String get voiceModelDeleteConfirmTitle => 'Delete Local Model?';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return 'This will remove \"$name\" and free about $size of storage. You can re-download or import it anytime.';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return 'Downloading $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return 'Downloading $received';
  }

  @override
  String get voiceModelPhaseExtracting => 'Extracting model archive…';

  @override
  String get voiceModelPhaseVerifying => 'Verifying model files…';

  @override
  String voiceModelDownloadComplete(String name) {
    return '\"$name\" is installed and ready';
  }

  @override
  String get voiceModelDownloadCancelled => 'Download cancelled; partial progress saved for resume';

  @override
  String voiceModelDownloadFailed(String error) {
    return 'Download or import failed: $error';
  }

  @override
  String get voiceTtsSection => 'Speech Synthesis';

  @override
  String get voiceTtsSpeakerLabel => 'Voice Speaker';

  @override
  String voiceTtsSpeakerValue(int index) {
    return 'Voice #$index';
  }

  @override
  String get voiceTtsSpeedLabel => 'Speaking Speed';

  @override
  String get voiceTtsQualityLabel => 'Synthesis Steps (Quality)';

  @override
  String get voiceTtsQualityFast => 'Fast (3)';

  @override
  String get voiceTtsQualityBalanced => 'Balanced (5)';

  @override
  String get voiceTtsQualityHigh => 'High (10)';

  @override
  String get voiceUseVadLabel => 'Use Silero VAD Silence Trimming';

  @override
  String get voiceUseVadDesc => 'Trim leading and trailing silence automatically when Silero VAD is installed';

  @override
  String get voiceTestSection => 'Quick Test';

  @override
  String get voiceTestTtsButton => 'Preview Voice Output';

  @override
  String get voiceTestTtsStop => 'Stop Preview';

  @override
  String get voiceTestTtsSampleText => 'Hello! This is a local offline speech synthesis test in LumenFlow.';

  @override
  String get voiceTestAsrStart => 'Test Mic Transcription';

  @override
  String get voiceTestAsrStop => 'Stop & Transcribe';

  @override
  String voiceTestAsrResult(String text) {
    return 'Transcript: $text';
  }

  @override
  String get voiceTestAsrEmpty => 'No speech detected';

  @override
  String get voiceInputStartTooltip => 'Voice input';

  @override
  String voiceInputRecording(String duration) {
    return 'Recording $duration';
  }

  @override
  String get voiceInputTranscribing => 'Transcribing locally…';

  @override
  String get voiceInputTapToFinish => 'Done';

  @override
  String get voiceInputCancel => 'Cancel';

  @override
  String get voiceReadAloud => 'Read Aloud';

  @override
  String get voiceStopReading => 'Stop Reading';

  @override
  String get voiceModelMissingTitle => 'Voice Model Not Installed';

  @override
  String voiceModelMissingMessage(String name) {
    return '\"$name\" is required for this feature. Open Local Voice settings to download or import it now?';
  }

  @override
  String get voiceGoToSettings => 'Open Settings';

  @override
  String get voiceMicPermissionDenied => 'Microphone permission denied. Please allow microphone access in system settings.';

  @override
  String get voiceTestTtsDesc => 'Synthesize and play a short offline voice sample';

  @override
  String get voiceTestAsrDesc => 'Record a short clip and transcribe it locally on device';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3 does not support Chinese; previewing in English. Download Matcha ZH/EN for Chinese speech.';

  @override
  String get exportNoConversationAvailable => 'No conversation available to export';

  @override
  String get exportBackupDataEmpty => 'Backup data is empty and cannot be exported';

  @override
  String get exportSettingsDataEmpty => 'Settings data is empty and cannot be exported';

  @override
  String exportUnsupportedFormat(String format) {
    return 'Unsupported export format: $format';
  }

  @override
  String get exportAttachmentNotFound => 'File not found';

  @override
  String get exportImageTooLargeOmitted => 'Image is too large; preview omitted';

  @override
  String get exportImageLoadFailed => 'Failed to load image';

  @override
  String get exportContentPreviewFailed => 'Failed to preview content';

  @override
  String get exportDocumentFile => 'Document file';

  @override
  String exportTypedFile(String type) {
    return '$type file';
  }

  @override
  String get exportFileReadFailed => 'Failed to read file';

  @override
  String get apiEmptyResponseError => 'The API returned no response content';

  @override
  String get mcpDiscoveringTools => 'Discovering MCP tools...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return 'Some MCP servers failed to connect: $errors';
  }

  @override
  String get mcpNoAvailableTools => 'No tools available on MCP servers';

  @override
  String get aiResponseCompletedNotification => 'AI response completed';

  @override
  String get webSearchEngineBaiduName => 'Baidu';

  @override
  String get webSearchEngineSogouName => 'Sogou';

  @override
  String get webSearchEngineBochaName => 'Bocha';

  @override
  String get exportData => 'Export Data';

  @override
  String get exportDataDesc => 'Export a full backup or app settings';

  @override
  String get importData => 'Import Data';

  @override
  String get importDataDesc => 'Restore from a full backup or import settings';

  @override
  String get settingsSearchPlaceholder => 'Search settings';

  @override
  String get settingsSearchNoResults => 'No matching settings';

  @override
  String get setAsDefaultPlatform => 'Set as Default';

  @override
  String get currentDefaultPlatform => 'Current Default';

  @override
  String moreBuiltinPlatforms(int count) {
    return 'More built-in platforms ($count)';
  }

  @override
  String get testConnection => 'Test Connection';

  @override
  String get testingConnection => 'Testing connection...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return 'Connected ($latencyMs ms, $count models found)';
  }

  @override
  String connectionFailed(String error) {
    return 'Connection failed: $error';
  }

  @override
  String get globalModelParamsSection => 'Global Default Parameters';

  @override
  String get globalModelParamsFooter => 'These parameters apply globally across all enabled platforms and models';

  @override
  String get resetToDefaults => 'Reset to Defaults';

  @override
  String get resetToDefaultsSuccess => 'Restored to default settings';

  @override
  String get coreCapabilityTools => 'Core Capability Tools';

  @override
  String get basicUtilityTools => 'Basic Utility Tools';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return '$enabled/$total enabled';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return 'Valid range: $min–$max rounds';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return 'Valid range: $min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return 'Manage Available Models ($count)';
  }

  @override
  String get searchModelsPlaceholder => 'Search models';

  @override
  String get phoneLinkHostIpLabel => 'Host IP Address';

  @override
  String get phoneLinkManualFieldsRequired => 'Please enter the desktop IP address and 6-digit pairing code.';

  @override
  String get aboutSourceCode => 'Source Code';

  @override
  String get aboutFeatureMultiModel => 'Multi-Model & Multimodal Chat';

  @override
  String get aboutFeatureMultiModelDesc => '13 AI platforms across 4 protocols with deep thinking, file attachments, and Mermaid / SVG rendering';

  @override
  String get aboutFeatureOfflineVoice => 'Offline Local Voice';

  @override
  String get aboutFeatureOfflineVoiceDesc => 'Built-in ONNX Runtime with Whisper speech-to-text and multilingual Matcha / Supertonic read-aloud';

  @override
  String get aboutFeatureToolsAndImage => 'Agent Tools, Image Gen & MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => '13-engine web search, cloud & ComfyUI image generation, Skills, MCP servers, and desktop terminal / Computer Use';

  @override
  String get aboutFeatureMemoryRoleplay => 'Long-Term Memory & Role-Play';

  @override
  String get aboutFeatureMemoryRoleplayDesc => 'Rolling conversation summaries, global cross-chat memory, Character Card Studio, World Info, and growth stages';

  @override
  String get aboutFeaturePhoneLink => 'Phone Link (LAN Continuity)';

  @override
  String get aboutFeaturePhoneLinkDesc => 'End-to-end encrypted local Wi-Fi pairing for real-time cross-device chat, full sync, and remote desktop tools';

  @override
  String get aboutFeatureLocalFirst => 'Local-First & Encrypted Security';

  @override
  String get aboutFeatureLocalFirstDesc => 'Background SQLite full-text search, OS-encrypted credentials, passphrase-protected full backups, and 11 languages';

  @override
  String get viewAllLicenses => 'View All Open Source Licenses';

  @override
  String get searchLicensesPlaceholder => 'Search packages';

  @override
  String licenseEntryCount(int count) {
    return '$count licenses';
  }

  @override
  String get noMatchingLicenses => 'No matching packages found';

  @override
  String voiceModelIntegrityFailed(String name) {
    return 'Model integrity check failed for \"$name\". Corrupted cache has been cleared; please retry or switch download source.';
  }

  @override
  String get dropFilesToAttachTitle => 'Drop files to attach';

  @override
  String get builtinLocation => 'Location & Geocoding';

  @override
  String get builtinLocationDesc => 'Get current location via OS permission (with direct no-proxy IP fallback) and convert between place names and coordinates';

  @override
  String get builtinWeather => 'Weather Forecast';

  @override
  String get builtinWeatherDesc => 'Query real-time weather and up to 9-day forecasts worldwide via MET Norway (supports city names, coordinates, or current location)';

  @override
  String chatSelectionCount(int count) {
    return '$count selected';
  }

  @override
  String get chatSelectionSelectAll => 'Select all';

  @override
  String get chatSelectionDeselectAll => 'Deselect all';

  @override
  String get chatSelectionSelectRange => 'Select range';

  @override
  String get chatSelectionShareImage => 'Share image';

  @override
  String get shareImagePreviewTitle => 'Share Long Image';

  @override
  String get shareImageSaveButton => 'Save Image';

  @override
  String get shareImageGenerating => 'Generating…';

  @override
  String get shareImageThemeFollow => 'Auto';

  @override
  String get shareImageThemeLight => 'Light';

  @override
  String get shareImageThemeDark => 'Dark';

  @override
  String get shareImageShowThinking => 'Thinking & tools';

  @override
  String get shareImageHideProfile => 'Hide profile';

  @override
  String get shareImageShowFooter => 'Header artwork';

  @override
  String shareImageMessageCount(int count) {
    return '$count messages';
  }
}
