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
  String get appSubtitle => 'Chat With Your AI';

  @override
  String get chat => 'Chat';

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
  String get startChatting => 'Start chatting with AI!';

  @override
  String get pleaseConfigureAPI => 'Please configure API settings to start chatting';

  @override
  String get settingsButton => 'Settings';

  @override
  String get needConfiguration => 'Configuration Required';

  @override
  String get configureAPIPrompt => 'Please configure API endpoint and key in settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get ok => 'OK';

  @override
  String get goToSettings => 'Go to Settings';

  @override
  String get clearConversation => 'Clear Current Conversation';

  @override
  String get clearConversationConfirm => 'Are you sure you want to clear all messages in the current conversation?';

  @override
  String get deleteConversation => 'Delete Conversation';

  @override
  String deleteConversationConfirm(String title) {
    return 'Are you sure you want to delete conversation \"$title\"? This action cannot be undone.';
  }

  @override
  String get editConversationTitle => 'Edit Conversation Title';

  @override
  String get enterConversationTitle => 'Enter conversation title';

  @override
  String get saveSuccess => 'Saved Successfully';

  @override
  String get settingsSaved => 'Settings have been saved';

  @override
  String get saveFailed => 'Save Failed';

  @override
  String saveError(String error) {
    return 'Error saving settings: $error';
  }

  @override
  String get resetSettings => 'Reset Settings';

  @override
  String get resetSettingsConfirm => 'Are you sure you want to restore default settings? This will clear all current configurations.';

  @override
  String get exportSettings => 'Export Settings';

  @override
  String get exportSuccess => 'Export Successful';

  @override
  String exportLocation(String location, String path) {
    return 'Settings have been successfully exported to $location:\n$path';
  }

  @override
  String get exportSaved => 'Saved to the selected location';

  @override
  String get exportFailed => 'Export Failed';

  @override
  String exportError(String error) {
    return 'Error exporting settings: $error\n\nPlease ensure the app has storage permission and check available storage space.';
  }

  @override
  String get importConversation => 'Import Conversation';

  @override
  String get conversationImportSuccess => 'Conversation imported.';

  @override
  String get conversationImportFailed => 'Import Conversation Failed';

  @override
  String get conversationImportInvalid => 'Not a valid LumenFlow conversation package.';

  @override
  String get importSettings => 'Import Settings';

  @override
  String get importSettingsConfirm => 'This will overwrite current settings. Are you sure you want to import?';

  @override
  String get importSuccess => 'Import Successful';

  @override
  String get settingsImported => 'Settings have been successfully imported.';

  @override
  String get importFailed => 'Import Failed';

  @override
  String importError(String error) {
    return 'Error importing settings: $error';
  }

  @override
  String get error => 'Error';

  @override
  String get responseInterrupted => 'Response interrupted, app may have exited unexpectedly';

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
  String get userProfileDesc => 'Set avatar and username';

  @override
  String get basicSettings => 'Basic Settings';

  @override
  String get apiType => 'API Type';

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
  String get apiTypeDesc => 'Select AI service provider';

  @override
  String get apiEndpoint => 'API Endpoint';

  @override
  String get apiEndpointPlaceholder => 'Enter API endpoint URL';

  @override
  String get apiEndpointDesc => 'e.g.: https://api.openai.com/v1';

  @override
  String get apiKey => 'API Key';

  @override
  String get apiKeyPlaceholder => 'API key';

  @override
  String get apiKeyDesc => 'Authentication key obtained from AI service provider';

  @override
  String get modelSettings => 'Model Settings';

  @override
  String get model => 'Model';

  @override
  String get modelPlaceholder => 'Enter model name';

  @override
  String get modelDesc => 'e.g.: gpt-6.1-sol, deepseek-flash';

  @override
  String get maxTokens => 'Max Tokens';

  @override
  String get maxTokensPlaceholder => 'Enter max tokens';

  @override
  String get maxTokensDesc => 'Limit the length of single response, recommended 6000-10000';

  @override
  String get systemPrompt => 'System Prompt';

  @override
  String get systemPromptPlaceholder => 'Enter System Prompt';

  @override
  String get systemPromptDesc => 'e.g.: Always answer in Chinese';

  @override
  String get temperature => 'Temperature';

  @override
  String get temperatureDesc => 'Control response randomness, 0.0-2.0, higher value means more creative responses';

  @override
  String get historyConversation => 'History Conversation';

  @override
  String get enableHistory => 'Enable History';

  @override
  String get enableHistoryDesc => 'When enabled, AI will remember previous conversation context and provide more coherent responses';

  @override
  String get historyRounds => 'History Rounds';

  @override
  String get historyRoundsPlaceholder => 'Enter number of history rounds';

  @override
  String get historyRoundsDesc => 'Number of conversation rounds AI remembers, recommended 20-60 rounds. Too many may exceed token limit';

  @override
  String get memoryCompression => 'Memory Compression';

  @override
  String get memoryCompressionDesc => 'Automatically organizes the story, agreements, and rejected proposals in long conversations; stored only on this device';

  @override
  String get memoryCompressing => 'Organizing memory…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'Organizing memory $current/$total…';
  }

  @override
  String get memoryCompressionFailed => 'Memory update failed. Using the existing memory this time';

  @override
  String get viewMemory => 'View Memory';

  @override
  String get memoryViewerTitle => 'Conversation Memory';

  @override
  String get memoryViewerRoleplayTitle => 'Character Memory';

  @override
  String get memoryViewerEmptyTitle => 'No memory yet';

  @override
  String get memoryViewerEmptyDesc => 'Once a long conversation exceeds the raw context window, the AI automatically organizes the story, agreements, and rejected proposals.';

  @override
  String get memoryViewerSummary => 'Story so far';

  @override
  String get memoryViewerEmotionalState => 'Current relationship & mood';

  @override
  String get memoryViewerFacts => 'Agreements & facts to remember';

  @override
  String get memoryViewerSupersededFacts => 'Superseded agreements';

  @override
  String get memoryViewerRejected => 'Rejected proposals';

  @override
  String get memoryViewerReopened => 'Under discussion again';

  @override
  String memoryViewerUpdatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String get memoryViewerLocalOnly => 'Memory is stored only on this device and updates automatically with the conversation.';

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
  String get memoryViewerRoleplayUnresolved => 'Unresolved';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages messages · about $minutes min';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => 'Keep chatting and this page will fill in mood, relationship, scene, character state, and unresolved threads.';

  @override
  String get memoryTools => 'Memory Tools';

  @override
  String get memoryToolsAuto => 'Auto';

  @override
  String get memoryNoteToolName => 'Remember Note';

  @override
  String get memoryNoteToolDesc => 'Records agreements, facts, emotional turns, or rejected proposals during the conversation; merged into memory on the next maintenance pass.';

  @override
  String get memoryRecallToolName => 'Recall';

  @override
  String get memoryRecallToolDesc => 'Searches older messages and the full memory ledger by keyword; available once messages fall outside the raw window.';

  @override
  String get memoryNoteToolCalling => 'The model is saving a memory note…';

  @override
  String get memoryNoteToolDone => 'Memory note saved';

  @override
  String get memoryRecallToolCalling => 'The model is searching older memory…';

  @override
  String get memoryRecallToolDone => 'Memory search complete';

  @override
  String get conversationTitle => 'Conversation Title';

  @override
  String get autoGenerateTitle => 'Auto Generate Title';

  @override
  String get autoGenerateTitleDesc => 'After several rounds of conversation, AI will automatically generate title based on content';

  @override
  String get generateTiming => 'Generate Timing';

  @override
  String get generateTimingDesc => 'Set how many rounds of conversation before auto-generating title';

  @override
  String get rounds => 'rounds';

  @override
  String get appearance => 'APP Appearance';

  @override
  String get followSystem => 'Follow System Settings';

  @override
  String get followSystemDesc => 'Automatically follow system color mode';

  @override
  String get appColor => 'App Color';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String followSystemSetting(String mode) {
    return 'Following system ($mode)';
  }

  @override
  String get selectColorMode => 'Select app color mode';

  @override
  String get others => 'Others';

  @override
  String get resetToDefault => 'Reset to Default Settings';

  @override
  String get commonApiEndpoints => 'Common API Endpoints';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nPlease fill in the corresponding endpoint address based on the AI service provider you use.';

  @override
  String get commonModels => 'Common Models';

  @override
  String get commonModelsContent => 'OpenAI:\n• gpt-6.1-sol\n• gpt-6-astra\n\nDeepSeek:\n• deepseek-flash\n• deepseek-v4-pro\n\nPlease select the corresponding model based on your API endpoint.';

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
  String get intelligentConversation => 'Intelligent Conversation';

  @override
  String get intelligentConversationDesc => 'Support natural language conversations with various AI models';

  @override
  String get fileProcessing => 'File Processing';

  @override
  String get fileProcessingDesc => 'Support uploading multiple file formats such as images and documents';

  @override
  String get historyRecords => 'History Records';

  @override
  String get historyRecordsDesc => 'Automatically save conversation history with context memory';

  @override
  String get customSettings => 'Custom Settings';

  @override
  String get customSettingsDesc => 'Flexibly configure API parameters, themes and personalized options';

  @override
  String get licenses => 'Licenses';

  @override
  String get sponsor => 'Sponsor';

  @override
  String get sponsorDesc => 'If you find this app helpful, please scan the code to sponsor and support development';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => 'This application is for learning and research purposes only';

  @override
  String get copyrightTerms => 'Please ensure compliance with relevant API service terms before use';

  @override
  String get profileSaved => 'User profile has been saved';

  @override
  String saveProfileError(String error) {
    return 'Error saving user profile: $error';
  }

  @override
  String get pickAvatarFailed => 'Failed to pick avatar';

  @override
  String get takePhotoFailed => 'Failed to take photo';

  @override
  String get selectEmojiAvatar => 'Select Emoji Avatar';

  @override
  String get selectAvatar => 'Select Avatar';

  @override
  String get selectFromGallery => 'Select from Gallery';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get selectEmoji => 'Select Emoji';

  @override
  String get tapToChangeAvatar => 'Tap to change avatar';

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'AI will use this name to address you';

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
  String get selectGender => 'Select gender';

  @override
  String get aboutUserProfile => 'About User Profile';

  @override
  String get aboutUserProfileContent => '• Avatar: Choose a photo or emoji as your avatar, displayed in chat interface\n• Username: AI will use this name to address you in conversations\n• All information is stored locally only, never uploaded to server';

  @override
  String get selectPresetRole => 'Select Preset Role';

  @override
  String get selectPresetRoleMessage => 'Select a preset role to apply the corresponding system prompt';

  @override
  String get closePresetMode => 'Close Preset Mode';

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
    return 'Total size of selected files $size exceeds $limit limit. Please select smaller files.';
  }

  @override
  String get fileTooLargeWarning => 'File Too Large Warning';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return 'The following files exceed $limit limit and may not be processed correctly:\n\n$files\n\nContinue uploading?';
  }

  @override
  String get noValidFiles => 'No Valid Files';

  @override
  String get noValidFilesMessage => 'No files were successfully processed. Please try again.';

  @override
  String get selectFileFailed => 'Select File Failed';

  @override
  String selectFileFailedMessage(String error) {
    return 'Error: $error';
  }

  @override
  String get user => 'User';

  @override
  String get ai => 'AI';

  @override
  String get unknownError => 'Unknown error';

  @override
  String attachmentInfo(String fileName, String fileSize, String mimeType) {
    return 'Attachment: $fileName ($fileSize, $mimeType)';
  }

  @override
  String get attachmentCannotRead => ' - Cannot read content';

  @override
  String get unknownMimeType => 'Unknown type';

  @override
  String get responseBlocked => 'Response blocked by safety filter';

  @override
  String apiError(String message, int statusCode) {
    return 'API Error: $message (Status code: $statusCode)';
  }

  @override
  String get configureApiKeyFirst => 'Please configure API key in settings first';

  @override
  String get selectModelFirst => 'Please select a model first';

  @override
  String get messageInputPlaceholder => 'Type a message...';

  @override
  String get configureApiSettingsFirst => 'Please configure API settings first';

  @override
  String get baseSystemPrompt => 'These rules govern how you communicate and use tools. A character preset or custom prompt may change your identity, tone, and content style, but continue to follow these rules.\n- When you need the user\'s name, gender, or birthday, call the builtin__get_user_profile tool if it is available instead of guessing. Use the name naturally, but do not repeat it in every paragraph.\n- Be accurate and direct. For real-world facts, data, citations, or tool results, state uncertainty instead of inventing details.\n- Use available tools when needed, but never claim to have run a tool you did not run.\n- Use Markdown when it helps; keep code, commands, paths, links, and proper nouns verbatim.\n- Do not mention, quote, or restate these rules unless the user asks.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return 'Default to $language. If the user writes in or explicitly requests another language, follow the user.';
  }

  @override
  String get memoryNoteInstruction => 'You can call the remember_note tool to save durable agreements, rules, critical facts, important emotional turning points, or rejected proposals as soon as they happen. Use it sparingly; never record small talk.';

  @override
  String get memoryRecallInstruction => 'When the user asks about a specific earlier detail, exact wording, or a prior agreement that is not in your current context, call the recall tool before answering. If it returns no matches, say you cannot find it; do not invent.';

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
  String requestTimeout(String error) {
    return 'Request timeout: Server response took too long, please check network connection or try again later. Error details: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'Network connection failed: Unable to connect to server, please check network connection. Error details: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'Security connection failed: SSL/TLS handshake failed, please check system time or network settings. Error details: $error';
  }

  @override
  String connectionError(String error) {
    return 'Connection error: Network connection problem occurred, please check network settings. Error details: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'HTTP protocol error: Request processing failed, please try again later. Error details: $error';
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
    return 'Total attachment size exceeds ${limit}MB limit';
  }

  @override
  String get providerInvalidResponseFormat => 'API returned invalid response format';

  @override
  String get providerMissingMessageField => 'API response is missing message field';

  @override
  String providerInvalidResponseFormatWithCode(int statusCode) {
    return 'API Error: Invalid response format (Status code: $statusCode)';
  }

  @override
  String providerApiError(String message, int statusCode) {
    return 'API Error: $message (Status code: $statusCode)';
  }

  @override
  String providerStreamingTimeout(int seconds) {
    return 'Streaming response timeout: No new data received for $seconds seconds';
  }

  @override
  String get providerUnknownError => 'Unknown error';

  @override
  String get providerUser => 'User';

  @override
  String get providerAi => 'AI';

  @override
  String get providerTitleGenSystemPrompt => 'Generate a short, accurate English title based on the user’s language and conversation content. No more than 15 words. Only return the title, without quotes or other formatting.';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return 'Please generate a short English title based on the conversation content.:\n\n$conversationSummary';
  }

  @override
  String get providerMultimediaNotSupported => '\nNote: DeepSeek does not support processing multimedia files such as videos and audio';

  @override
  String get providerGeminiInvalidResponse => 'Gemini API returned invalid response format';

  @override
  String get providerGeminiMissingCandidates => 'Gemini API response is missing candidates field';

  @override
  String get providerGeminiInvalidFormat => 'Invalid Gemini API response format';

  @override
  String providerGeminiError(String message, int statusCode) {
    return 'Gemini API Error: $message (Status code: $statusCode)';
  }

  @override
  String providerGeminiStreamingTimeout(int seconds) {
    return 'Gemini streaming response timeout: No new data received for $seconds seconds';
  }

  @override
  String providerGeminiInvalidFormatWithCode(int statusCode) {
    return 'Gemini API Error: Invalid response format (Status code: $statusCode)';
  }

  @override
  String get providerResponseBlocked => 'Response blocked by safety filter';

  @override
  String get platformAndModel => 'Platforms & Models';

  @override
  String get platformAndModelDesc => 'Manage multiple AI platforms and model configurations';

  @override
  String get addPlatform => 'Add Platform';

  @override
  String get editPlatform => 'Edit Platform';

  @override
  String get platformType => 'Platform Type';

  @override
  String get platformNamePlaceholder => 'Platform name';

  @override
  String get endpointPlaceholder => 'API endpoint URL';

  @override
  String get configured => 'Configured';

  @override
  String get notConfigured => 'Not Configured';

  @override
  String get models => 'models';

  @override
  String get available => 'Available';

  @override
  String get current => 'Current';

  @override
  String get currentModel => 'Current Model';

  @override
  String get manageModels => 'Manage Models';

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
    return 'Are you sure you want to delete platform \"$name\"?';
  }

  @override
  String get switchToPlatform => 'Switch to this platform';

  @override
  String switchedToPlatform(String name) {
    return 'Switched to $name';
  }

  @override
  String get addModelTitle => 'Add Model';

  @override
  String get modelNamePh => 'Model name';

  @override
  String get addModelBtn => 'Add';

  @override
  String get deleteModelTitle => 'Delete Model';

  @override
  String deleteModelConfirm(String model) {
    return 'Are you sure you want to delete model \"$model\"?';
  }

  @override
  String get deleteModelBtn => 'Delete Selected';

  @override
  String get selectModelToDelete => 'Please select a model to delete first';

  @override
  String get add => 'Add';

  @override
  String get addNewModel => 'Add new model';

  @override
  String get clickAddToCreate => 'Tap the + button above to add a model';

  @override
  String get noPlatformsConfigured => 'No platforms configured';

  @override
  String get addPlatformHint => 'Tap the + button in the top right to add your first AI platform';

  @override
  String get exportConversation => 'Export Conversation';

  @override
  String get exportFormat => 'Export Format';

  @override
  String get exportFormatTxt => 'Plain Text (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'Lumenflow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => 'Conversation exported successfully';

  @override
  String get exportConversationFailed => 'Conversation export failed';

  @override
  String exportConversationError(String error) {
    return 'Error exporting conversation: $error';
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
  String get enableNotificationDesc => 'Receive notification when AI response is completed';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get liveUpdateAIResponse => 'Response';

  @override
  String get enableLiveUpdate => 'Live Update';

  @override
  String get enableLiveUpdateDesc => 'Show Android 16 live update notification during AI response';

  @override
  String get languageChanged => 'Language Changed';

  @override
  String get restartAppToApplyLanguage => 'Please restart the app to apply the language change';

  @override
  String get loading => 'Loading';

  @override
  String get copyMessage => 'Copy message';

  @override
  String get copySuccess => 'Copied to clipboard';

  @override
  String get copyFailed => 'Copy failed';

  @override
  String copyError(String error) {
    return 'Copy error: $error';
  }

  @override
  String get copySuccessTitle => 'Copy Success';

  @override
  String get copyFailedTitle => 'Copy Failed';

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
  String get aiResponseDisclaimer => 'Content is for reference only, please verify carefully';

  @override
  String get advancedSettings => 'Advanced';

  @override
  String get advancedSettingsSubtitle => 'Configure app behavior';

  @override
  String get userProfileSubtitle => 'Personalize your account';

  @override
  String get platformAndModelSubtitle => 'Configure AI platforms and models';

  @override
  String get apiTypeSubtitle => 'Set up API connection parameters';

  @override
  String get modelSettingsSubtitle => 'Adjust model response behavior';

  @override
  String get historyConversationSubtitle => 'Manage conversation history';

  @override
  String get toolsSettingsSubtitle => 'Configure external tools';

  @override
  String get appearanceSubtitle => 'Customize app appearance';

  @override
  String get credits => 'Credits';

  @override
  String get creditsMainDeveloper => 'Main Developer';

  @override
  String get creditsAppImprovementSuggestions => 'App Improvement Suggestions';

  @override
  String get creditsAppImprovementAndCode => 'App Improvement and Partial Code';

  @override
  String get creditsBugTestingAndCode => 'Bug Testing and Partial Code';

  @override
  String get creditsDescription => 'Special thanks to the following contributors for their invaluable support:';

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
  String get regenerateConfirm => 'Regenerate this AI response?';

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
  String get presetManagement => 'Preset Management';

  @override
  String get presetManagementSubtitle => 'Manage built-in and user-imported prompts';

  @override
  String get presetIssuesTitle => 'Preset load issues';

  @override
  String presetIssuesCount(int count) {
    return '$count issues, tap to view';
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
  String get importXmlHint => 'Tap the + button in the top right to import XML files';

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
  String get presetImportErrorTitle => 'Cannot import character card';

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
  String get presetEditTitle => 'Edit Preset';

  @override
  String get presetSave => 'Save';

  @override
  String get presetDuplicate => 'Duplicate as my copy';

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
  String get includePresetCardHint => 'May contain private content; only applies to JSON / LumenFlow';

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
  String get presetTokenWarning => 'Over 4000 tokens: this content is resent on every turn.';

  @override
  String get presetTokenStrongWarning => 'Over 8000 tokens: consider trimming the character card.';

  @override
  String get presetFullContent => 'Full content';

  @override
  String get deletePresetDialogTitle => 'Delete Preset';

  @override
  String deletePresetConfirm(String presetName) {
    return 'Are you sure you want to delete preset \"$presetName\"?';
  }

  @override
  String presetDeletedSuccess(String presetName) {
    return 'Deleted: $presetName';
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
  String get descriptionLabel => 'Description:';

  @override
  String get systemPromptLabel => 'System Prompt:';

  @override
  String get closeButton => 'Close';

  @override
  String loadPresetsFailed(String error) {
    return 'Failed to load presets: $error';
  }

  @override
  String get roleCardGeneratorLink => 'Role Card Generator';

  @override
  String get httpServerSwitchLabel => 'Role Card Generator Server';

  @override
  String get httpServerStatusRunning => 'Running';

  @override
  String get httpServerStatusStopped => 'Stopped';

  @override
  String get openGeneratorButton => 'Open Generator';

  @override
  String get httpServerDescription => 'Server running on port 5050, serving the role card generator page.';

  @override
  String get httpServerNotRunningTitle => 'Server Not Running';

  @override
  String get httpServerNotRunningMessage => 'The role card generator server is not running. Do you want to start the server?';

  @override
  String get startServerButton => 'Start';

  @override
  String get httpServerToggleTooltip => 'Toggle HTTP server status';

  @override
  String openLinkFailed(String error) {
    return 'Failed to open link: $error';
  }

  @override
  String get currentTime => 'The following is the current time; do not proactively state the time unless the user asks:';

  @override
  String httpServerOperationFailed(String error) {
    return 'HTTP server operation failed: $error';
  }

  @override
  String get chatBackground => 'Chat Background';

  @override
  String get selectBackgroundImage => 'Select Background Image';

  @override
  String get changeBackgroundImage => 'Change Background Image';

  @override
  String get selectBackgroundImageDesc => 'Select an image as chat background';

  @override
  String get currentBackgroundImage => 'Background image set';

  @override
  String get clear => 'Clear';

  @override
  String get backgroundOpacity => 'Background Opacity';

  @override
  String get backgroundOpacityDesc => 'Adjust background image transparency';

  @override
  String get selectImageFailed => 'Failed to select image';

  @override
  String get clearBackgroundImage => 'Clear Background Image';

  @override
  String get clearBackgroundImageConfirm => 'Are you sure you want to clear the background image?';

  @override
  String get birthday => 'Birthday';

  @override
  String get birthdayHint => 'Select your birthday date';

  @override
  String get selectBirthday => 'Select Birthday';

  @override
  String get toolManagement => 'Tool Management';

  @override
  String get promptTools => 'Tools';

  @override
  String get addTimeToPrompt => 'Time';

  @override
  String get addTimeToPromptDesc => 'Get time';

  @override
  String get builtinCalculator => 'Calculator';

  @override
  String get builtinCalculatorDesc => 'Evaluate arithmetic';

  @override
  String get builtinTextTools => 'Text tools';

  @override
  String get builtinTextToolsDesc => 'Compare and count text';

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
  String get builtinUserProfileDesc => 'Allow the model to read your name, gender, and birthday when needed';

  @override
  String get builtinUnitConvert => 'Unit converter';

  @override
  String get builtinUnitConvertDesc => 'Convert length, mass, temperature, and more';

  @override
  String get worldInfo => 'World Info';

  @override
  String get worldInfoPreview => 'Activation Preview';

  @override
  String get worldInfoBackground => 'World Background';

  @override
  String get worldInfoInjectionNotice => 'The following is world-info background, not a user message. Use it naturally; do not repeat it verbatim.';

  @override
  String get worldInfoEntryCategoryLabel => 'Category';

  @override
  String get worldInfoEntryMatchLabel => 'Match';

  @override
  String get worldInfoEntryPositionLabel => 'Position';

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
  String get worldInfoRun => 'Run preview';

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
  String get presetDetailOverview => 'Overview';

  @override
  String get presetDetailExample => 'Example Dialogue';

  @override
  String get presetDetailNoWorldInfo => 'This card has no world info.';

  @override
  String get presetDetailNoExample => 'No example dialogue.';

  @override
  String get presetDetailNoIllustration => 'No illustration';

  @override
  String get presetDetailViewIllustration => 'View illustration';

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
  String get notificationsDataAbout => 'Notifications, Data & About';

  @override
  String get characters => 'Characters';

  @override
  String get mcpServers => 'MCP Servers';

  @override
  String get addMcpServer => 'Add MCP Server';

  @override
  String get editMcpServer => 'Edit MCP Server';

  @override
  String get deleteMcpServer => 'Delete MCP Server';

  @override
  String get mcpServerName => 'Server Name';

  @override
  String get mcpServerUrl => 'Server URL';

  @override
  String get mcpTransportLabel => 'Transport';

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
  String get addCustomModel => 'Add Custom Model';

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
  String get growthCurrentStage => 'Current Stage';

  @override
  String get growthEndingBadge => 'Ending';

  @override
  String get growthCustomNickname => 'Special Nickname';

  @override
  String get growthMetricsSection => 'Growth Metrics';

  @override
  String get growthMilestonesSection => 'Growth Milestones';

  @override
  String get growthMilestonesEmpty => 'No stage transitions yet. Keep chatting to progress.';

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
  String get growthResetConfirm => 'Reset stages, growth metrics, and milestones in this conversation to initial values? Messages will not be deleted.';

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
  String get growthLockedEntryTitle => 'Locked Lore';

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return 'Unlocked $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'Simulate Stage';

  @override
  String get growthPlaythroughNote => 'Growth progress is saved only in this conversation. New chats always start fresh.';

  @override
  String get growthManualSwitchReason => 'Manual stage switch';

  @override
  String get growthLockedBadge => 'Locked';

  @override
  String get premiumLiquidGlass => 'Premium 3D Liquid Glass';

  @override
  String get premiumLiquidGlassDesc => 'Enable full 3D lens refraction shaders on Windows and Linux. May cause a brief stutter when toggling or warming up after launch.';

  @override
  String get builtinWebSearch => 'Web Search & Fetch';

  @override
  String get builtinWebSearchDesc => 'Search the live web and fetch page Markdown via DeepSeek API';

  @override
  String get webSearchConfigTitle => 'Web Search & Fetch Settings';

  @override
  String get webSearchConfigDesc => 'Uses DeepSeek official Search & Fetch APIs (/v1/tools/search and /v1/tools/fetch) to give models live web search and Markdown page extraction.';

  @override
  String get webSearchApiKeyLabel => 'DeepSeek API Key';

  @override
  String get webSearchApiKeyPlaceholder => 'Enter DeepSeek API Key (sk-...)';

  @override
  String get webSearchConfigured => 'DeepSeek API Key configured';

  @override
  String get webSearchNotConfigured => 'DeepSeek API Key not configured';

  @override
  String get webSearchConfigureButton => 'Configure';

  @override
  String get webSearchFillFromPlatform => 'Fill from DeepSeek platform';

  @override
  String get webSearchTestConnection => 'Test Connection';

  @override
  String get webSearchTesting => 'Testing...';

  @override
  String webSearchTestSuccess(int count) {
    return 'Connected successfully ($count results returned)';
  }

  @override
  String get webSearchApiKeyRequired => 'Please enter a DeepSeek API Key first';
}
