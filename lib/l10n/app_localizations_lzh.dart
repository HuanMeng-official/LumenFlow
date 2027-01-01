// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Literary Chinese (`lzh`).
class AppLocalizationsLzh extends AppLocalizations {
  AppLocalizationsLzh([String locale = 'lzh']) : super(locale);

  @override
  String get appTitle => '流光';

  @override
  String get appSubtitle => '與靈犀對談';

  @override
  String get settings => '規度';

  @override
  String get about => '本末';

  @override
  String get conversations => '對談舊錄';

  @override
  String get newConversation => '新闢一局';

  @override
  String get noConversations => '尚無對談之錄';

  @override
  String get searchConversations => '尋此談';

  @override
  String get searchNoResults => '無相符之談';

  @override
  String get searchMessages => '尋此談之語';

  @override
  String get messageSearchHint => '書關鍵以尋本談';

  @override
  String get messageSearchNoResults => '無相符之語';

  @override
  String get createNewConversation => '新闢一局對談';

  @override
  String get aiAssistant => '靈犀佐使';

  @override
  String get startChatting => '且與靈犀開言！';

  @override
  String get pleaseConfigureAPI => '祈先設樞機方可開言';

  @override
  String get settingsButton => '規度';

  @override
  String get needConfiguration => '尚待規度';

  @override
  String get configureAPIPrompt => '祈先於規度中設樞機渡口與符節';

  @override
  String get cancel => '罷休';

  @override
  String get confirm => '允定';

  @override
  String get save => '存錄';

  @override
  String get delete => '裁撤';

  @override
  String get ok => '善';

  @override
  String get goToSettings => '往赴規度';

  @override
  String get clearConversation => '滌除此談';

  @override
  String get clearConversationConfirm => '確欲滌除此局之悉數言語乎？';

  @override
  String get deleteConversation => '芟除此談';

  @override
  String deleteConversationConfirm(String title) {
    return '確欲芟除「$title」乎？覆水難收。';
  }

  @override
  String get editConversationTitle => '修訂談名';

  @override
  String get enterConversationTitle => '賜題談名';

  @override
  String get saveFailed => '存錄未果';

  @override
  String get exportSettings => '謄錄規度';

  @override
  String get exportSuccess => '謄錄已妥';

  @override
  String exportLocation(String location, String path) {
    return '規度已謄於$location之中：\n$path';
  }

  @override
  String get exportSaved => '已謄於所擇之處';

  @override
  String get exportFailed => '謄錄未果';

  @override
  String exportError(String error) {
    return '謄錄生乖謬: $error\n\n祈察有否藏書之權，且觀庫房尚有隙地否。';
  }

  @override
  String get importConversation => '納此談';

  @override
  String get conversationImportSuccess => '談已納入。';

  @override
  String get conversationImportFailed => '納談未成';

  @override
  String get conversationImportInvalid => '非 LumenFlow 談帙之正者也。';

  @override
  String get importSettings => '匯入規度';

  @override
  String get importSettingsConfirm => '此舉將覆故有之規度，確欲匯入乎？';

  @override
  String get importSuccess => '匯入已妥';

  @override
  String get settingsImported => '規度匯入無恙。';

  @override
  String get exportFullBackup => '整庫一鍵備份';

  @override
  String get exportFullBackupDesc => '彙聚諸般清談、憶錄、通憶、名刺、附檔、履歷與規度（含密鑰）';

  @override
  String get importFullBackup => '自整庫備份還原';

  @override
  String get importFullBackupDesc => '由 .lumenflow 整庫檔還原本地全數資料';

  @override
  String get importFullBackupConfirm => '此舉將覆本地全數清談、憶錄、通憶、自訂名刺、附檔及規度（密鑰將自動加密入系統密庫）。確欲還原乎？';

  @override
  String get fullBackupInProgress => '方打包整庫備份……';

  @override
  String get fullBackupRestoring => '方還原整庫備份……';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return '已還原清談 $conversations 篇、通憶 $memories 條及全數附檔、名刺與規度。宜重啟此器以新諸頁。';
  }

  @override
  String get importFailed => '匯入未果';

  @override
  String importError(String error) {
    return '匯入生乖謬: $error';
  }

  @override
  String get error => '乖謬';

  @override
  String get responseInterrupted => '回話中絕，本器恐已星散';

  @override
  String get yesterday => '昨日';

  @override
  String daysAgo(int days) {
    return '$days日前';
  }

  @override
  String get editTitle => '修訂題名';

  @override
  String get pinConversation => '置頂此談';

  @override
  String get unpinConversation => '撤其置頂';

  @override
  String get deleteConversation2 => '芟除此談';

  @override
  String get userInfo => '閣下生平';

  @override
  String get userProfile => '容貌名諱';

  @override
  String get apiType => '樞機法式';

  @override
  String get apiEndpoint => '樞機渡口';

  @override
  String get apiEndpointPlaceholder => '賜下樞機渡口之址';

  @override
  String get apiKey => '樞機符節';

  @override
  String get apiKeyPlaceholder => '樞機符節';

  @override
  String get modelSettings => '法象規度';

  @override
  String get model => '法象';

  @override
  String get modelPlaceholder => '賜下法象之名';

  @override
  String get maxTokens => '至多言數';

  @override
  String get maxTokensPlaceholder => '賜下至多言數';

  @override
  String get maxTokensDesc => '限其單次回話之長，宜在六千至萬言之間';

  @override
  String get systemPrompt => '開宗明義';

  @override
  String get systemPromptPlaceholder => '賜下開宗明義之言';

  @override
  String get systemPromptDesc => '如：恆以文言對答';

  @override
  String get temperature => '性情之烈';

  @override
  String get temperatureDesc => '馭其變幻之度，自零至二，愈高則言辭愈奇';

  @override
  String get historyConversation => '前塵舊錄';

  @override
  String get enableHistory => '通曉前塵';

  @override
  String get enableHistoryDesc => '啓之則靈犀不忘前言，對答自能貫通';

  @override
  String get historyRounds => '追溯前塵之數';

  @override
  String get historyRoundsPlaceholder => '賜下追溯之回數';

  @override
  String get historyRoundsDesc => '靈犀所記前言之回數，宜五至二十回，過甚恐越言數之限';

  @override
  String get memoryCompression => '記憶壓縮';

  @override
  String get memoryCompressionDesc => '自整長談之前情、約定與所否之策；惟存於本機';

  @override
  String get memoryCompressing => '方整記憶…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return '方整記憶 $current/$total…';
  }

  @override
  String get memoryCompressionFailed => '整記憶未成，此番先用已存之憶';

  @override
  String get viewMemory => '觀其記憶';

  @override
  String get memoryViewerTitle => '對談記憶';

  @override
  String get memoryViewerRoleplayTitle => '角色記憶';

  @override
  String get memoryViewerEmptyTitle => '尚無所記';

  @override
  String get memoryViewerEmptyDesc => '長談越原文之限，靈犀自整前情、約定與所否之策。';

  @override
  String get memoryViewerSummary => '前情';

  @override
  String get memoryViewerEmotionalState => '今之關係與情';

  @override
  String get memoryViewerFacts => '當記之約定與事實';

  @override
  String get memoryViewerSupersededFacts => '已廢之約';

  @override
  String get memoryViewerRejected => '所否之策';

  @override
  String get memoryViewerReopened => '復議中';

  @override
  String memoryViewerUpdatedAt(String time) {
    return '更新於 $time';
  }

  @override
  String get memoryViewerLocalOnly => '記憶惟存本機，隨談自新。';

  @override
  String get memoryViewerPendingNotes => '待合之簽';

  @override
  String get memoryKindAgreement => '約定';

  @override
  String get memoryKindFact => '事實';

  @override
  String get memoryKindDecision => '決定';

  @override
  String get memoryKindEmotion => '情';

  @override
  String get memoryKindRejected => '所否';

  @override
  String get memoryKindRule => '規則';

  @override
  String get memoryViewerRoleplayMood => '心情';

  @override
  String get memoryViewerRoleplayRelationship => '關係之境';

  @override
  String get memoryViewerRoleplayScene => '當前之景';

  @override
  String get memoryViewerRoleplayCharacterState => '角色狀態';

  @override
  String get memoryViewerRoleplayStoryTime => '故事之時';

  @override
  String get memoryViewerRoleplayIntimacy => '親密';

  @override
  String get memoryViewerRoleplayNewMemories => '本次新憶';

  @override
  String get memoryViewerRoleplayUnresolved => '未了之事';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages 言 · 約 $minutes 分';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => '續談則此間自整心情、關係、場景、角色狀態與未了之事。';

  @override
  String get memoryTools => '記憶之器';

  @override
  String get memoryToolsAuto => '自啟';

  @override
  String get memoryNoteToolName => '記憶便簽';

  @override
  String get memoryNoteToolDesc => '談中自記約定、事實、情之轉折與所否之策；次整時合入記憶。';

  @override
  String get memoryRecallToolName => '記憶檢索';

  @override
  String get memoryRecallToolDesc => '以關鍵詞檢原文窗外之舊言與全帳；舊言出窗後可用。';

  @override
  String get conversationTitle => '對談題名';

  @override
  String get autoGenerateTitle => '自擬題名';

  @override
  String get autoGenerateTitleDesc => '對談數回，靈犀自度其意以擬題';

  @override
  String get generateTiming => '擬題時機';

  @override
  String get generateTimingDesc => '定數回之後自擬題名';

  @override
  String get rounds => '回';

  @override
  String get appearance => '外觀容止';

  @override
  String get followSystem => '隨順天時';

  @override
  String get followSystemDesc => '自隨天時明暗之化';

  @override
  String get appColor => '本器設色';

  @override
  String get lightMode => '晝明之色';

  @override
  String get darkMode => '夜闇之色';

  @override
  String followSystemSetting(String mode) {
    return '依循中樞（$mode）';
  }

  @override
  String get selectColorMode => '擇本器之明暗';

  @override
  String get commonApiEndpoints => '常見樞機渡口';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\n阿里雲: https://dashscope.aliyuncs.com/api/v1\n\n祈察閣下所用之靈犀門戶，填其相應渡口。';

  @override
  String get appInfo => '本器綱要';

  @override
  String get version => '修次';

  @override
  String get buildDate => '鳩工之日';

  @override
  String get developer => '營造匠人';

  @override
  String get features => '妙用諸端';

  @override
  String get licenses => '開源文牒';

  @override
  String get sponsor => '賜金';

  @override
  String get sponsorDesc => '若覺此器堪用，幸掃符籙賜金以助營造';

  @override
  String get copyright => '© 2026 幻夢official';

  @override
  String get copyrightNotice => '此器徒供講學格物之用';

  @override
  String get copyrightTerms => '啟刃前祈遵諸門戶樞機之條陳';

  @override
  String get pickAvatarFailed => '擇小像未果';

  @override
  String get takePhotoFailed => '寫真未果';

  @override
  String get selectAvatar => '擇小像';

  @override
  String get selectFromGallery => '自畫苑中擇取';

  @override
  String get takePhoto => '對鏡寫真';

  @override
  String get tapToChangeAvatar => '輕觸易貌';

  @override
  String get avatarFrame => '肖像錦框';

  @override
  String get avatarFrameSubtitle => '擇肖像飾框，立時遍映全局';

  @override
  String get avatarFrameNone => '素樸';

  @override
  String get avatarFrameLiquidGlass => '琉璃稜光';

  @override
  String get avatarFrameSakura => '落櫻繽紛';

  @override
  String get avatarFrameCatEars => '萌貓玉耳';

  @override
  String get avatarFrameButterfly => '幻蝶翩躚';

  @override
  String get username => '尊號';

  @override
  String get usernameHint => '靈犀將以此名相稱';

  @override
  String get enterYourUsername => '賜下尊號';

  @override
  String get gender => '性別';

  @override
  String get genderHint => '定閣下之性別';

  @override
  String get male => '男';

  @override
  String get female => '女';

  @override
  String get aboutUserProfileContent => '• 小像：可擇畫像或面譜，示於對談之卷首\n• 尊號：靈犀對答時以此相稱\n• 諸般底細皆藏於本地，不登聞於雲端';

  @override
  String get selectPresetRole => '擇定先哲';

  @override
  String get selectPresetRoleMessage => '擇一預設身分，以定其開宗明義';

  @override
  String get closePresetMode => '罷免身分';

  @override
  String get continueAction => '賡續';

  @override
  String get deepThinking => '冥思苦索';

  @override
  String get rolePlay => '優孟衣冠';

  @override
  String get language => '雅言';

  @override
  String get interfaceLanguage => '器物之語';

  @override
  String get selectInterfaceLanguage => '擇此器所用之語';

  @override
  String get reasoningDone => '已思';

  @override
  String get reasoningThinking => '方思';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return '方思 $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return '已思 $duration';
  }

  @override
  String get durationLessThanOneSecond => '不及 1 秒';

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
  String get toolCallsLabel => '工具之召';

  @override
  String get toolArguments => '參數';

  @override
  String get toolResult => '結果';

  @override
  String get toolCallRunning => '行之中…';

  @override
  String get toolResultEmpty => '（無所得）';

  @override
  String get toolResultShowMore => '展觀全篇';

  @override
  String get toolResultShowLess => '收合';

  @override
  String get toolNameGetTime => '取今時刻';

  @override
  String get toolNameWebSearch => '網海檢索';

  @override
  String get toolNameWebFetch => '擷取網文';

  @override
  String get toolNameReadAttachment => '閱覽隨附';

  @override
  String get toolNameTextCompare => '校勘文辭';

  @override
  String get toolNameTextStats => '計量文辭';

  @override
  String get toolNameSaveGlobalMemory => '存錄通記';

  @override
  String get toolNameForgetGlobalMemory => '銷除通記';

  @override
  String get toolNameRecallOtherChats => '追憶他席';

  @override
  String get toolNameLoadSkill => '載入技藝';

  @override
  String get toolNameReadSkillResource => '閱覽技卷';

  @override
  String get scrollToBottom => '歸至底端';

  @override
  String get downloadDirectory => '拓本之所';

  @override
  String get externalStorageDirectory => '外庫';

  @override
  String get appDocumentsDirectory => '本器書閣';

  @override
  String get imagePreview => '畫軸先觀';

  @override
  String get unableToLoadImage => '畫軸難舒';

  @override
  String get errorPrefix => '謬矣';

  @override
  String get fileTooLarge => '案牘過厚';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return '所奉案牘厚計$size，已越$limit之制。祈以薄紙輕簡之。';
  }

  @override
  String get fileTooLargeWarning => '案牘過厚之誡';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return '下列案牘逾越$limit之制，恐難披閱：\n\n$files\n\n確欲強遞乎？';
  }

  @override
  String get noValidFiles => '無實文';

  @override
  String get noValidFilesMessage => '未得隻字片紙，祈再試之。';

  @override
  String get selectFileFailed => '擇案牘未果';

  @override
  String selectFileFailedMessage(String error) {
    return '乖謬：$error';
  }

  @override
  String get user => '閣下';

  @override
  String get ai => '靈犀';

  @override
  String get unknownMimeType => '無名之卷';

  @override
  String get configureApiKeyFirst => '祈先於規度中賜下樞機符節';

  @override
  String get messageInputPlaceholder => '落筆於此...';

  @override
  String get configureApiSettingsFirst => '祈先定樞機之規度';

  @override
  String get baseSystemPrompt => '此規約所以正辭令、慎器用也。角色之設或自定義之言，可易爾之身份、語氣與文風，然此規約仍當謹守。\n- 需客官之稱謂、性別、生辰者，若有 builtin__get_user_profile 之器，當召而取之，勿臆測；稱謂宜自然，勿每段復稱。\n- 所答宜確而直；凡世間事實、數據、引文、工具之結果，有所未明則直陳其疑，勿妄補綴。\n- 需時可用所備之工具，然未嘗實行之事，不可誑稱已行。\n- 可相宜用 Markdown；程式、命令、路徑、連結、專名，皆當仍其舊。\n- 非客官相詢，勿主動言及、引用或複述此規約。\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return '默認以$language相復；若客官以他語相詢或明言所求，則從其意。';
  }

  @override
  String get memoryNoteInstruction => '可呼 builtin__remember_note 之器，凡要約、規則、要事、情轉、見卻之議，遇即記之；宜慎用，勿錄閒談。';

  @override
  String get memoryRecallInstruction => '客官問及今境所無之舊事、原語或前約，宜先呼 builtin__recall 之器而後對。若無所合，則言未得，毋妄造。';

  @override
  String get globalMemoryInstruction => '於常談之中，可呼 builtin__save_global_memory 錄存或更新跨席長效之客官事（身世、所好、長業、定規），若客官欲忘或舊錄已過時，則呼 builtin__forget_global_memory 刪之。改寫 <global_memory> 既有之條宜附 replace_id。切勿錄一時閒談。';

  @override
  String get crossChatRecallInstruction => '客官言及他席常談舊事，而本席與 <global_memory> 俱無載者，宜先以一至五關鍵詞呼 builtin__recall_other_chats 檢索而後對。無所獲則實言，毋妄造。';

  @override
  String get globalMemorySection => '跨席通憶';

  @override
  String get enableGlobalMemory => '通憶長存';

  @override
  String get enableGlobalMemoryDesc => '惟於常談跨席自記所好，並得檢索他席常談舊卷（演劇之境自動隔離）';

  @override
  String get manageGlobalMemory => '整理通憶卷宗';

  @override
  String globalMemoryCount(int count) {
    return '$count 條通憶';
  }

  @override
  String get globalMemoryTitle => '通憶卷宗';

  @override
  String get globalMemoryEmptyTitle => '尚無通憶';

  @override
  String get globalMemoryEmptyDesc => '常談間述及長好、大業或定規，靈犀將跨席自錄並去重整理；亦得手自增刪。';

  @override
  String get globalMemoryAdd => '添錄通憶';

  @override
  String get globalMemoryEdit => '修訂通憶';

  @override
  String get globalMemoryContentPlaceholder => '書欲令靈犀跨席長記之所好、背景、事功或定規';

  @override
  String get globalMemoryCategoryLabel => '門類';

  @override
  String get globalMemoryCategoryAll => '全部';

  @override
  String get globalMemoryCategoryProfile => '身世背景';

  @override
  String get globalMemoryCategoryPreference => '偏好習性';

  @override
  String get globalMemoryCategoryProject => '事功技藝';

  @override
  String get globalMemoryCategoryConstraint => '規矩禁忌';

  @override
  String get globalMemoryCategoryOther => '雜錄';

  @override
  String get globalMemorySourceManual => '手錄';

  @override
  String get globalMemorySourceAuto => '自記';

  @override
  String get globalMemoryDeduplicate => '靈犀去重整理';

  @override
  String get globalMemoryDeduplicating => '正行去重整理……';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return '整理已畢：合併修訂 $updated 條，刪去重複 $deleted 條';
  }

  @override
  String get globalMemoryDeduplicateNoChange => '諸條通憶皆已分明獨立，無須合併';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return '去重整理未果：$error';
  }

  @override
  String get globalMemoryClearAll => '盡刪通憶';

  @override
  String get globalMemoryClearConfirm => '確欲盡刪所有跨席通憶乎？既刪不可復追。';

  @override
  String get globalMemoryDeleteConfirm => '確欲刪除此條通憶乎？';

  @override
  String get languageNameZh => '華文';

  @override
  String get languageNameEn => '英文';

  @override
  String get languageNameJa => '日文';

  @override
  String get languageNameKo => '韓文';

  @override
  String get languageNameEs => '西班牙文';

  @override
  String get languageNameLzh => '文言';

  @override
  String get languageNameRu => '俄文';

  @override
  String get languageNameFr => '法文';

  @override
  String get languageNameDe => '德文';

  @override
  String get languageNamePt => '葡萄牙文';

  @override
  String get languageNameAr => '阿拉伯文';

  @override
  String requestTimeout(String error) {
    return '晷漏已盡：門戶良久無音，祈察靈犀綱或少待再試。乖謬之詳: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return '千里傳音未遂：難通門戶，祈察靈犀綱。乖謬之詳: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return '勘合未遂：關防驗印未果，祈察曆法時辰。乖謬之詳: $error';
  }

  @override
  String connectionError(String error) {
    return '津渡之阻：靈犀綱有恙，祈察之。乖謬之詳: $error';
  }

  @override
  String httpProtocolError(String error) {
    return '禮節之謬：傳書被拒，祈少待再試。乖謬之詳: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return '傳書未遂: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return '案牘 $fileName 杳然無蹤或已焚毀';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return '案牘 $fileName ($fileSize) 過厚，難以披閱';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return '披閱 $fileName 時生乖謬: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return '案牘: $fileName ($fileSize)\n文理:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return '隨附: $fileName ($fileSize, $mimeType) - 字跡莫辨';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return '隨附: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return '隨附總計已逾${limit}MB之制';
  }

  @override
  String get providerInvalidResponseFormat => '門戶傳書，不合體式';

  @override
  String providerApiError(String message, int statusCode) {
    return '樞機之謬: $message (勘合碼: $statusCode)';
  }

  @override
  String get providerUser => '閣下';

  @override
  String get providerAi => '靈犀';

  @override
  String get providerTitleGenSystemPrompt => '循閣下之言及對談之本末，擬一中原雅言之題，止於十五字。單賜題名，勿加匡廓雜飾。';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return '祈觀此番對答而擬一短題：\n\n$conversationSummary';
  }

  @override
  String get platformAndModel => '門戶與法象';

  @override
  String get addPlatform => '廣開門戶';

  @override
  String get platformNamePlaceholder => '門戶之名';

  @override
  String get endpointPlaceholder => '樞機渡口之址';

  @override
  String get current => '當下';

  @override
  String get refreshModels => '點閱法象';

  @override
  String get noModelsAvailable => '尚無堪用之法象';

  @override
  String get noModelSelected => '未擇法象';

  @override
  String get modelsRefreshed => '法象之錄已點閱';

  @override
  String refreshModelsError(String error) {
    return '點閱未果: $error';
  }

  @override
  String get deletePlatform => '裁撤門戶';

  @override
  String deletePlatformConfirm(String name) {
    return '確欲裁撤門戶「$name」乎？';
  }

  @override
  String get add => '添置';

  @override
  String get exportConversation => '謄錄對談';

  @override
  String get exportFormat => '謄錄之式';

  @override
  String get exportFormatTxt => '素書 (.txt)';

  @override
  String get exportFormatJson => '樞機文 (.json)';

  @override
  String get exportFormatLumenflow => '流光卷 (.lumenflow)';

  @override
  String get exportFormatPdf => '拓片 (.pdf)';

  @override
  String get exportConversationSuccess => '對談謄錄無恙';

  @override
  String get exportConversationFailed => '對談謄錄未果';

  @override
  String exportConversationError(String error) {
    return '謄錄生乖謬: $error';
  }

  @override
  String get exportConversationTitle => '談名: ';

  @override
  String get exportCreatedTime => '開局之時: ';

  @override
  String get exportUpdatedTime => '絕筆之時: ';

  @override
  String get exportMessageCount => '言辭之數: ';

  @override
  String get exportReasoningProcess => '[推演之跡]';

  @override
  String exportAttachments(int count) {
    return '[隨附: $count宗]';
  }

  @override
  String get exportBytes => '字節';

  @override
  String get exportConversationNotFound => '對談杳無蹤跡';

  @override
  String get exportThinkingProcess => '推演之跡';

  @override
  String get exportAttachmentsLabel => '隨附';

  @override
  String get notificationSettings => '飛報規度';

  @override
  String get enableNotification => '啓用飛報';

  @override
  String get enableNotificationDesc => '靈犀回覆已畢，即遣飛報相聞';

  @override
  String get dataManagement => '經籍總理';

  @override
  String get liveUpdateAIResponse => '回話';

  @override
  String get enableLiveUpdate => '即時更新';

  @override
  String get enableLiveUpdateDesc => 'AI對答間，示Android 16+即時更新之飛報';

  @override
  String get liveUpdateThinking => '思索中……';

  @override
  String get liveUpdateThinkingShort => '思索';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title：已畢';
  }

  @override
  String get liveUpdateCompleted => '回覆已畢';

  @override
  String get liveUpdateCompletedShort => '已畢';

  @override
  String get liveUpdatePermissionTitle => '啟用即時更新權限';

  @override
  String get liveUpdatePermissionDesc => '系統尚未許即時更新飛報，點擊往系統設置啟之';

  @override
  String get languageChanged => '雅言已易';

  @override
  String get restartAppToApplyLanguage => '雅言既易，須重啟本器方能踐行';

  @override
  String get copyMessage => '抄錄此言';

  @override
  String get copySuccess => '已抄入袖中';

  @override
  String copyError(String error) {
    return '抄錄生乖謬: $error';
  }

  @override
  String get copyCode => '摹寫';

  @override
  String get copied => '已抄錄';

  @override
  String get downloadCode => '下之';

  @override
  String get downloadCodeSuccess => '其文已下';

  @override
  String get downloadCodeFailed => '下其文不成';

  @override
  String get aiResponseDisclaimer => '幻神之言，聊備一格，祈明察秋毫';

  @override
  String get credits => '芳名錄';

  @override
  String get creditsMainDeveloper => '首功匠人';

  @override
  String get creditsAppImprovementSuggestions => '建言獻策';

  @override
  String get creditsAppImprovementAndCode => '修繕與添磚加瓦';

  @override
  String get creditsBugTestingAndCode => '捉蟲與修葺';

  @override
  String get creditsDescription => '多賴下述高賢鼎力襄助：';

  @override
  String get contributors => '眾善知識';

  @override
  String get editMessage => '修訂前言';

  @override
  String get regenerateResponse => '重請靈犀';

  @override
  String get resubmit => '重遞';

  @override
  String get editMessageHint => '修訂言辭';

  @override
  String get confirmEdit => '允定修訂';

  @override
  String get editMessageDialogTitle => '點竄言辭';

  @override
  String get regenerateConfirm => '確欲重求靈犀之言乎？';

  @override
  String get continueGeneration => '續生成';

  @override
  String get continueGenerationPrompt => '續此答於所止之處，勿復已書之言。';

  @override
  String get forkConversation => '自此分岔';

  @override
  String get deleteMessage => '刪此語';

  @override
  String get deleteMessageConfirm => '確欲刪此語乎？';

  @override
  String get messageOptions => '言辭之度';

  @override
  String get presetIssuesTitle => '錦囊載入之虞';

  @override
  String presetIssuesCount(int count) {
    return '凡 $count 端，點此覽之';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return '本器錦囊之文未得（嘗詢：$locales）';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return '閣下錦囊之冊已損，已備份為 $backup';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return '角色之卡失其文：$name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return '角色之卡不可讀：$name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return '世界書殘缺或不可讀：$name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return '閣下錦囊中有一端不可讀：$detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return '閣下錦囊存之不成：$detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return '舊錦囊備份不成，已罷遷：$detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return '閣下錦囊之冊已損，且備份不成：$detail';
  }

  @override
  String get presetBrokenLabel => '其文已失';

  @override
  String presetBrokenReason(String reason) {
    return '其故：$reason';
  }

  @override
  String get presetUnavailableTitle => '角色不可用';

  @override
  String get presetUnavailableMessage => '此會所用之錦囊已失或已刪。';

  @override
  String get presetDisableAndSend => '罷角色之式而遣';

  @override
  String get presetUnavailableBadge => '角色不可用';

  @override
  String get builtInPresets => '本器錦囊';

  @override
  String get userPresets => '閣下錦囊';

  @override
  String get noPresetsAvailable => '尚無錦囊';

  @override
  String get importXmlHint => '點擊右首「+」以納入XML卷宗';

  @override
  String get importPresetDialogTitle => '納入錦囊';

  @override
  String get presetNamePlaceholder => '錦囊之名';

  @override
  String get descriptionPlaceholder => '敘略';

  @override
  String get authorPlaceholder => '撰稿人';

  @override
  String get importButton => '納入';

  @override
  String get presetImportErrorTitle => '角色之卡不可納';

  @override
  String get presetImportErrorEmpty => '其文空矣。';

  @override
  String get presetImportErrorTooLarge => '其文逾二百千字之限。';

  @override
  String get presetImportErrorInvalidUtf8 => '其文非 UTF-8 之正。';

  @override
  String get presetImportErrorInvalidXml => 'XML 之式有誤。';

  @override
  String get presetImportErrorInvalidRoot => '根節當為 <system_instruction>。';

  @override
  String get presetImportWarningNameMissing => '未見 <role_name>，將以文件名為稱。';

  @override
  String get presetImportDuplicateTitle => '角色之卡已存';

  @override
  String presetImportDuplicateMessage(String name) {
    return '「$name」已存，猶欲納之乎？';
  }

  @override
  String get presetImportAnyway => '猶欲納之';

  @override
  String get presetIconLabel => '圖標';

  @override
  String get presetVersionPlaceholder => '版本';

  @override
  String get presetLanguageLabel => '語言';

  @override
  String get presetLanguageAny => '通用';

  @override
  String get presetTagsLabel => '標籤';

  @override
  String get presetLengthLabel => '長短';

  @override
  String get presetTagsPlaceholder => '標籤（以逗號分之）';

  @override
  String get presetFilterAll => '盡';

  @override
  String get presetFilterNoResults => '無合此選之錦囊';

  @override
  String get presetDuplicate => '錄為己有';

  @override
  String get presetDuplicateSuffix => '（副本）';

  @override
  String get presetExport => '匯出角色卡';

  @override
  String get presetExportSuccess => '已出';

  @override
  String get presetExportFailed => '出之不成';

  @override
  String get includePresetCard => '附角色之卡文';

  @override
  String get includePresetCardHint => '或含私密之文；唯 JSON / LumenFlow 有效';

  @override
  String get importPresetSnapshotTitle => '納角色之卡';

  @override
  String importPresetSnapshotMessage(String name) {
    return '納角色之卡「$name」乎？';
  }

  @override
  String presetTokenEstimate(int count) {
    return '約 $count tokens';
  }

  @override
  String get presetTokenWarning => '逾四千 tokens：每輪皆重遣此文。';

  @override
  String get presetTokenStrongWarning => '逾八千 tokens：宜刪繁就簡。';

  @override
  String get deletePresetDialogTitle => '焚毀錦囊';

  @override
  String deletePresetConfirm(String presetName) {
    return '確欲焚毀錦囊「$presetName」乎？';
  }

  @override
  String importFailedError(String error) {
    return '納入未果: $error';
  }

  @override
  String deleteFailedError(String error) {
    return '焚毀未果: $error';
  }

  @override
  String get filePathError => '無從尋覓卷宗之跡';

  @override
  String get unsupportedFileType => '此類文檔未見容';

  @override
  String get authorLabel => '撰稿人:';

  @override
  String get versionLabel => '修次:';

  @override
  String loadPresetsFailed(String error) {
    return '請出錦囊未果: $error';
  }

  @override
  String get currentTime => '此乃當下之辰光，苟無客官相詢，休要多口：';

  @override
  String get chatBackground => '畫屏';

  @override
  String get selectBackgroundImage => '擇丹青作屏';

  @override
  String get changeBackgroundImage => '易畫屏';

  @override
  String get selectBackgroundImageDesc => '擇一丹青以為對談之畫屏';

  @override
  String get currentBackgroundImage => '畫屏已設';

  @override
  String get clear => '滌除';

  @override
  String get backgroundOpacity => '畫屏明隱';

  @override
  String get backgroundOpacityDesc => '調畫屏之明暗隱現';

  @override
  String get selectImageFailed => '擇丹青未果';

  @override
  String get clearBackgroundImage => '撤去畫屏';

  @override
  String get clearBackgroundImageConfirm => '確欲撤去畫屏乎？';

  @override
  String get birthday => '生辰';

  @override
  String get birthdayHint => '定閣下之生辰八字';

  @override
  String get selectBirthday => '擇生辰';

  @override
  String get toolManagement => '奇巧總理';

  @override
  String get promptTools => '奇巧';

  @override
  String get addTimeToPrompt => '時辰';

  @override
  String get addTimeToPromptDesc => '觀天象知時辰';

  @override
  String get builtinCalculator => '算籌';

  @override
  String get builtinCalculatorDesc => '演算數術';

  @override
  String get builtinTextTools => '文墨之具';

  @override
  String get builtinTextToolsDesc => '比對與統計文辭';

  @override
  String get builtinDateMath => '日辰推演';

  @override
  String get builtinDateMathDesc => '推演日辰之差、加減及星期';

  @override
  String get builtinLunarCalendar => '陰陽曆換算';

  @override
  String get builtinLunarCalendarDesc => '公曆與農曆日期互轉';

  @override
  String get builtinUserProfile => '客官之籍';

  @override
  String get builtinUserProfileDesc => '許模型於需時取客官之稱謂、性別、生辰';

  @override
  String get builtinUnitConvert => '度量換算';

  @override
  String get builtinUnitConvertDesc => '換算長短、輕重、寒暖諸度';

  @override
  String get builtinCurrencyConvert => '泉幣匯兌';

  @override
  String get builtinCurrencyConvertDesc => '彙聚銀聯、Visa 及 Mastercard 日更匯率折算對比';

  @override
  String get worldInfo => '世界書';

  @override
  String get worldInfoBackground => '世界背景';

  @override
  String get worldInfoInjectionNotice => '以下乃世界書之背景，非客官之言。宜自然用之，勿逐字複述。';

  @override
  String get worldInfoEntryPriorityLabel => '次序';

  @override
  String get worldInfoEntryGroupLabel => '組';

  @override
  String get worldInfoEntryProbabilityLabel => '機率';

  @override
  String get worldInfoEntryStickyLabel => '留連';

  @override
  String get worldInfoEntryCooldownLabel => '冷卻';

  @override
  String get worldInfoEntryRecursionLabel => '遞發';

  @override
  String get worldInfoCategoryCharacter => '角色';

  @override
  String get worldInfoCategoryLocation => '地點';

  @override
  String get worldInfoCategoryItem => '物品';

  @override
  String get worldInfoCategoryRule => '規則';

  @override
  String get worldInfoCategoryEvent => '事變';

  @override
  String get worldInfoCategoryLore => '傳說';

  @override
  String get worldInfoCategoryOther => '其他';

  @override
  String get worldInfoMatchSubstring => '子串';

  @override
  String get worldInfoMatchWord => '單詞';

  @override
  String get worldInfoMatchRegex => '正則';

  @override
  String get worldInfoPositionSystem => '系統之示';

  @override
  String get worldInfoPositionBeforePreset => '角色卡前';

  @override
  String get worldInfoPositionAfterPreset => '角色卡後';

  @override
  String get worldInfoPositionAtDepth => '按深插入對話';

  @override
  String get worldInfoSkipDisabled => '已禁';

  @override
  String get worldInfoSkipNoPrimaryKey => '主鍵未中';

  @override
  String get worldInfoSkipMissingSecondaryKey => '次鍵未中';

  @override
  String get worldInfoSkipCooldown => '冷卻中';

  @override
  String get worldInfoSkipProbability => '機率未中';

  @override
  String get worldInfoSkipGroup => '同組已有先者';

  @override
  String get worldInfoSkipBudget => '越條目之限';

  @override
  String get worldInfoTestText => '測試文本';

  @override
  String get worldInfoMatched => '命中條目';

  @override
  String get worldInfoUnmatched => '未激活條目';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return '背景 $background · 條目 $entry · 總計 $total tokens';
  }

  @override
  String get worldInfoNoMatches => '沒有命中條目';

  @override
  String get lumenflowInvalidArchive => '無效之 LumenFlow 歸檔';

  @override
  String get lumenflowMissingCharacter => 'LumenFlow 歸檔缺角色卡';

  @override
  String get lumenflowWorldInfoInvalid => '世界書殘缺或不可讀';

  @override
  String get lumenflowAvatarInvalid => '頭像殘缺或不可讀';

  @override
  String get lumenflowIllustrationInvalid => '立繪殘損或不可讀';

  @override
  String get lumenflowLegacyUnsupported => '舊版 LumenFlow 格式不復支持';

  @override
  String get presetSectionWorldviewBackground => '世界觀與背景';

  @override
  String get presetSectionAppearance => '外貌與特徵';

  @override
  String get presetSectionPersonality => '人格與心理';

  @override
  String get presetSectionAddressing => '稱謂之規';

  @override
  String get presetSectionLinguistic => '言語風格';

  @override
  String get presetSectionBehavior => '行為敘事';

  @override
  String get presetSectionInteraction => '互動之策';

  @override
  String get presetSectionInternalMonologue => '內心獨白';

  @override
  String get presetSectionEmotionalDepth => '情感之閾';

  @override
  String get presetSectionKnowledgeFilter => '知識過濾';

  @override
  String get presetSectionNegativeConstraints => '絕對禁忌';

  @override
  String get presetSectionExampleDialogue => '示例對話';

  @override
  String get presetSectionUserProfile => '用戶資料';

  @override
  String get presetDetailNoWorldInfo => '此卡無世界書。';

  @override
  String get presetDetailNoIllustration => '無立繪';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return '條目 $entries · 掃描深度 $scanDepth · 預算 $budget tokens';
  }

  @override
  String get providersAndModels => '諸司與模型';

  @override
  String get conversationAndMemory => '清談與記憶';

  @override
  String get appearanceAndLanguage => '外觀與言語';

  @override
  String get notificationsDataAbout => '系統與卷帙';

  @override
  String get characters => '角色預設';

  @override
  String get mcpServers => 'MCP 伺服器';

  @override
  String get addMcpServer => '增置 MCP 伺服器';

  @override
  String get deleteMcpServer => '移除 MCP 伺服器';

  @override
  String get mcpServerName => '伺服器之名';

  @override
  String get mcpServerUrl => '伺服器網址 (URL)';

  @override
  String get mcpTestConnection => '試通';

  @override
  String mcpConnectedToolsCount(int count) {
    return '通連無礙，得具 $count 種';
  }

  @override
  String get mcpNoToolsReturned => '通連已成，然無具可施';

  @override
  String get mcpInvalidConfig => '請書名稱及正址';

  @override
  String get mcpHeadersTitle => '請求首標 (Headers)';

  @override
  String get addHeader => '增首標';

  @override
  String get headerKeyPlaceholder => '鍵 (若 Authorization)';

  @override
  String get headerValuePlaceholder => '值';

  @override
  String get mcpPlatformSupported => '今所用之台，可施諸具，亦通 HTTP / SSE MCP。';

  @override
  String get mcpPlatformUnsupported => '今所用之台尚未通此具。';

  @override
  String get inspectorMemoryAndLore => '記憶與世典';

  @override
  String get worldInfoTriggerTest => '觸發測試';

  @override
  String get startChat => '啟談';

  @override
  String get editPreset => '修訂設定';

  @override
  String get enablePlatform => '啟用此司';

  @override
  String get availableModels => '可用模型';

  @override
  String get defaultModelLabel => '默認模型';

  @override
  String get userProfileSummarySubtitle => '身世、男女與生辰';

  @override
  String get pinnedConversations => '置頂';

  @override
  String get recentConversations => '近談';

  @override
  String get exportAction => '導出';

  @override
  String get presetOverview => '人物設定';

  @override
  String get worldInfoSkipStageLocked => '階段未啟';

  @override
  String get worldInfoSkipMetricLocked => '數值未達';

  @override
  String presetIssueGrowthInvalid(String name) {
    return '角色「$name」之成長錄殘缺或不可讀，已作常規卡載入';
  }

  @override
  String get lumenflowGrowthInvalid => '成長錄殘缺或不可讀，導入時將略過';

  @override
  String get lumenflowStageImagesInvalid => '部分階段差分圖損毀，導入時將略過';

  @override
  String get growthBadgeLabel => '成長型';

  @override
  String growthStageSummary(int count) {
    return '成長型 · $count 階段';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return '成長型 · $count 階段 · 岐路多途';
  }

  @override
  String get growthEndingBadge => '終章';

  @override
  String get growthCustomNickname => '專屬雅稱';

  @override
  String get growthMetricsSection => '成長度量';

  @override
  String get growthMilestonesSection => '成長紀事';

  @override
  String get growthMilestonesEmpty => '尚未遇階段轉折，續談以進情誼。';

  @override
  String get growthControlsSection => '成長調度';

  @override
  String get growthSwitchStage => '切換階段';

  @override
  String get growthSwitchStageTitle => '擇其階段';

  @override
  String get growthLockAuto => '鎖定自動成長';

  @override
  String get growthLockAutoDesc => '啟之則駐於今階，不復自動躍遷';

  @override
  String get growthResetAction => '重置本談成長進度';

  @override
  String get growthResetTitle => '重置成長進度';

  @override
  String get growthResetConfirm => '將本談之階段、度量與紀事悉復初態？談話記錄無損。';

  @override
  String get growthMemoryCompressionOffHint => '自動成長須啟「記憶壓縮」方效，今亦可手動切換階段。';

  @override
  String growthStageChangedBanner(String stage) {
    return '階段躍遷 · 已入「$stage」';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · 已入「$stage」';
  }

  @override
  String get growthSpoilerToggle => '顯完整成長與隱秘世典';

  @override
  String get growthStagesOverview => '成長階段總覽';

  @override
  String growthHiddenLoreCount(int count) {
    return '尚有 $count 條隱秘世典待本談解鎖';
  }

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return '已解鎖 $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => '擬測階段';

  @override
  String get growthPlaythroughNote => '成長進度僅存於本談，新啟對談皆自初階始。';

  @override
  String get growthManualSwitchReason => '手動切換階段';

  @override
  String get growthLockedBadge => '已鎖定';

  @override
  String get builtinWebSearch => '網頁檢索與擷取';

  @override
  String get builtinWebSearchDesc => '依所設檢索之器查閱網海資訊並擷取正文';

  @override
  String get studioCreateCharacterCard => '新製名帖';

  @override
  String get studioImportCharacterCard => '納入名帖（.lumenflow / XML / TXT）';

  @override
  String get studioTitleNew => '名帖作坊';

  @override
  String get studioTitleEdit => '修訂名帖';

  @override
  String get studioDraftsButton => '草稿';

  @override
  String get studioTabCharacter => '名帖';

  @override
  String get studioTabWorldInfo => '輿圖';

  @override
  String get studioTabGrowth => '長養';

  @override
  String get studioTabMeta => '丹青';

  @override
  String get studioTabPreview => '傳錄';

  @override
  String get studioEmptyContentTitle => '文辭空虛';

  @override
  String get studioEmptyContentMessage => '請先書角色設定或原本策文。';

  @override
  String get studioExportInvalidTitle => '未可匯出 .lumenflow';

  @override
  String get studioExportInvalidMessage => '請先撰合矩之 <system_instruction> XML 名帖。';

  @override
  String get studioExportFailedTitle => '匯出不成';

  @override
  String get studioUnnamedCharacter => '無名氏';

  @override
  String studioDraftsTitle(Object count) {
    return '本機草稿（$count）';
  }

  @override
  String get studioNewBlankCard => '新啟素帖';

  @override
  String get studioNoDrafts => '尚無存稿，修撰之際自當錄存。';

  @override
  String get studioCurrentDraftSuffix => '（今稿）';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return '更於 $month月$day日 $time';
  }

  @override
  String get studioEditModeSection => '修撰之法';

  @override
  String get studioEditModeFooter => '分欄填寫者，自成標準 <system_instruction> XML；若切入原文之式，可直貼或精修 XML / TXT。';

  @override
  String get studioModeStructured => '分欄表式';

  @override
  String get studioModeRaw => '原本 XML / TXT';

  @override
  String get studioRawSourceSection => '原本策文';

  @override
  String get studioRawSourceLabel => 'XML / TXT 正文';

  @override
  String get studioMetaCoreSection => '本末綱要（Meta）';

  @override
  String get studioRoleNameLabel => '名諱';

  @override
  String get studioRoleNamePlaceholder => '例：陸遥';

  @override
  String get studioRoleNameEnLabel => '西名／別號（可略）';

  @override
  String get studioRoleNameEnPlaceholder => '例：Lu Yao';

  @override
  String get studioIdentityLabel => '身分履歷';

  @override
  String get studioIdentityPlaceholder => '略述身分、職司或與君之關係';

  @override
  String get studioPhilosophyLabel => '立身之本／志趣';

  @override
  String get studioPhilosophyPlaceholder => '平生所守之道、原則或心之所向';

  @override
  String get studioAppearancePersonalitySection => '容止與性情';

  @override
  String get studioAppearanceLabel => '容貌儀態（<appearance_traits>）';

  @override
  String get studioAppearancePlaceholder => '髮色、眸色、衣冠、神情與體態細微';

  @override
  String get studioPersonalityLabel => '性情脈絡（<personality_logic>）';

  @override
  String get studioPersonalityPlaceholder => '本性底蘊、表裏之異、喜怒所由與行事動機';

  @override
  String get studioSpeechInteractionSection => '言辭與應對';

  @override
  String get studioAddressingLabel => '稱謂之禮（<addressing_protocol>）';

  @override
  String get studioAddressingPlaceholder => '自稱與稱君之法（及隨交情深淺而變者）';

  @override
  String get studioLinguisticLabel => '語氣文風（<linguistic_style>）';

  @override
  String get studioLinguisticPlaceholder => '口頭禪、句式節奏、用字習慣與句讀之徵';

  @override
  String get studioBehaviorLabel => '舉止敘事之矩（<behavior_narrative_rules>）';

  @override
  String get studioBehaviorPlaceholder => '動作描摹之風、敘事視角與鋪陳習慣';

  @override
  String get studioInteractionLabel => '酬對之策（<interaction_strategy>）';

  @override
  String get studioInteractionPlaceholder => '如何答問、撫慰情緒或引導清談';

  @override
  String get studioAdvancedSection => '幽微心境與戒律（可略）';

  @override
  String get studioAdvancedCollapse => '收起幽微諸籤';

  @override
  String get studioAdvancedExpand => '展開心聲 / 情致深淺 / 所知疆界 / 戒條';

  @override
  String get studioInternalMonologueLabel => '心中獨白（<internal_monologue>）';

  @override
  String get studioInternalMonologuePlaceholder => '可略：心緒流露之法';

  @override
  String get studioEmotionalDepthLabel => '情致深淺（<emotional_depth>）';

  @override
  String get studioEmotionalDepthPlaceholder => '可略：情思層次與柔弱之處';

  @override
  String get studioKnowledgeFilterLabel => '所知疆界（<knowledge_filter>）';

  @override
  String get studioKnowledgeFilterPlaceholder => '可略：角色所知與未知之界';

  @override
  String get studioNegativeConstraintsLabel => '負向戒條（<negative_constraints>）';

  @override
  String get studioNegativeConstraintsPlaceholder => '可略：禁違本色、禁代君發言諸事';

  @override
  String get studioExampleSection => '對答舉隅';

  @override
  String get studioExampleLabel => '對答舉隅（<example_dialogue>）';

  @override
  String get studioExamplePlaceholder => '舉一二清談之例，以定語氣風神';

  @override
  String get studioMetaProfileSection => '名帖題跋';

  @override
  String get studioVisualAssetsSection => '頭像與全身像';

  @override
  String get studioVisualAssetsFooter => '支援 PNG / JPG / WebP，器物自會規整尺寸（頭像宜方正一比一，全身宜立軸透底 PNG）。';

  @override
  String get studioAvatarTitle => '頭像';

  @override
  String get studioIllustrationTitle => '全身丹青';

  @override
  String get studioAssetSet => '已備';

  @override
  String get studioAssetUnset => '未設';

  @override
  String get studioPickImage => '擇圖';

  @override
  String get studioReplaceImage => '易圖';

  @override
  String get studioWorldInfoSwitchSection => '輿圖啟閉';

  @override
  String get studioWorldInfoSwitchFooter => '啟之則附 world_info.json，臨談依契字活納典故。';

  @override
  String get studioWorldInfoEnable => '啟用輿圖（World Info）';

  @override
  String get studioWorldInfoGlobalSection => '寰宇大勢與限額';

  @override
  String get studioWorldInfoBgLabel => '世局背景（常駐注入）';

  @override
  String get studioWorldInfoBgPlaceholder => '世風基調、時代背景、根本法度諸事';

  @override
  String get studioWorldInfoScanDepth => '回溯深度';

  @override
  String get studioWorldInfoBudget => 'Token 限額';

  @override
  String get studioWorldInfoMinAct => '至寡觸發';

  @override
  String get studioWorldInfoRecDepth => '遞歸深度';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return '輿圖條目（$count）';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => '尋標題、契字或正文…';

  @override
  String get studioWorldInfoAddEntry => '增條目';

  @override
  String get studioWorldInfoEmptyEntries => '尚無條目，請點右上「增條目」起草。';

  @override
  String get studioWorldInfoNoMatch => '無相契之條目。';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return '契字：$keys · 序次 $priority';
  }

  @override
  String get studioWorldInfoTestSection => '觸發試演';

  @override
  String get studioWorldInfoTestPlaceholder => '試書一段對白，以驗所觸之條目…';

  @override
  String get studioWorldInfoTestRun => '試演';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return '契合 $count 條 · 約 $tokens tokens';
  }

  @override
  String get studioWiEntryNewTitle => '新增輿圖條目';

  @override
  String get studioWiEntryEditTitle => '修訂輿圖條目';

  @override
  String get studioWiEntryInvalidTitle => '未可存錄';

  @override
  String get studioWiEntryInvalidMessage => '請至少填寫一契字及條目正文。';

  @override
  String get studioWiEntryTriggerSection => '契字與正文';

  @override
  String get studioWiEntryEnable => '啟用此條';

  @override
  String get studioWiEntryTitleLabel => '條目標題';

  @override
  String get studioWiEntryTitlePlaceholder => '例：星港律令';

  @override
  String get studioWiEntryKeysLabel => '主契字（以逗號或換行隔之）';

  @override
  String get studioWiEntryKeysPlaceholder => '星港, 港務署, 符節';

  @override
  String get studioWiEntrySecKeysLabel => '輔契字（可略，須與主契字並見）';

  @override
  String get studioWiEntrySecKeysPlaceholder => '留空則僅憑主契字觸發';

  @override
  String get studioWiEntryContentLabel => '條目正文';

  @override
  String get studioWiEntryContentPlaceholder => '契合後注入模型之典故設定';

  @override
  String get studioWiEntryMatchSection => '契合之法與置位';

  @override
  String get studioWiEntryCategory => '部類';

  @override
  String get studioWiEntryMatchMode => '契合之式';

  @override
  String get studioWiMatchSubstring => '含字';

  @override
  String get studioWiMatchWord => '整詞';

  @override
  String get studioWiMatchRegex => '正則';

  @override
  String get studioWiEntryPosition => '置入之位';

  @override
  String get studioWiPosBeforePreset => '名帖之前';

  @override
  String get studioWiPosAfterPreset => '名帖之後';

  @override
  String get studioWiPosAtDepth => '指定深處';

  @override
  String get studioWiEntryCaseSensitive => '辨別大小寫';

  @override
  String get studioWiEntryRecursive => '許遞歸觸發他條';

  @override
  String get studioWiEntryAdvancedSection => '進階調度參數';

  @override
  String get studioWiEntryPriority => '序次（數大者先）';

  @override
  String get studioWiEntryDepth => '置入深度（距末言之數）';

  @override
  String get studioWiEntryGroup => '互斥分組（同組至多啟一條）';

  @override
  String get studioWiEntryGroupPlaceholder => '可略';

  @override
  String get studioWiEntryProbability => '觸發機率（0 ~ 100）';

  @override
  String get studioWiEntrySticky => '留駐輪數（Sticky）';

  @override
  String get studioWiEntryCooldown => '歇息輪數（Cooldown）';

  @override
  String get studioWiCatCharacter => '人物';

  @override
  String get studioWiCatLocation => '方輿';

  @override
  String get studioWiCatItem => '器物';

  @override
  String get studioWiCatRule => '法度';

  @override
  String get studioWiCatEvent => '事變';

  @override
  String get studioWiCatLore => '掌故';

  @override
  String get studioWiCatOther => '雜錄';

  @override
  String get studioGrowthSwitchSection => '長養之道';

  @override
  String get studioGrowthSwitchFooter => '啟之則附 growth.json，可分卷軸獨記親疏、自訂數值與交情境地。';

  @override
  String get studioGrowthEnable => '啟用角色長養系統';

  @override
  String get studioGrowthIntimacySection => '內置親疏軸（Intimacy）';

  @override
  String get studioGrowthIntimacyLabel => '顯示名目（留空則稱親密度）';

  @override
  String get studioGrowthIntimacyLabelPh => '例：信賴度 / 羈絆';

  @override
  String get studioGrowthIntimacyDesc => '裁斷義理（示予模型）';

  @override
  String get studioGrowthIntimacyDescPh => '例：熟稔與信賴之深淺，非獨言情愛';

  @override
  String get studioGrowthInitVal => '初值 (0-100)';

  @override
  String get studioGrowthMaxGain => '單輪至增';

  @override
  String get studioGrowthMaxLoss => '單輪至減';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return '自訂數值（$count/$max）';
  }

  @override
  String get studioGrowthAddMetric => '增自訂數值';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return '長養境地（$count/$max）';
  }

  @override
  String get studioGrowthAddStage => '增境地';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return '界限 $min~$max · 初值 $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · 隱匿';

  @override
  String get studioGrowthStageInitialTag => '初境';

  @override
  String get studioGrowthStageEndingTag => '終局';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID: $id · 遷轉 $transitions 條$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · 頭像';

  @override
  String get studioGrowthStageIllustrationTag => ' · 全身像';

  @override
  String get studioGrowthMetricNewTitle => '新增數值';

  @override
  String get studioGrowthMetricEditTitle => '修訂數值';

  @override
  String get studioGrowthMetricInvalid => 'ID 須以小寫英字起首（僅限小寫字/數字/底線，且不可為 intimacy），並填名目。';

  @override
  String get studioGrowthMetricDefSection => '數值定義';

  @override
  String get studioGrowthMetricIdLabel => '識標 ID（小寫英文）';

  @override
  String get studioGrowthMetricNameLabel => '顯示名目';

  @override
  String get studioGrowthMetricNamePh => '信義';

  @override
  String get studioGrowthMetricDescLabel => '釋義（可略）';

  @override
  String get studioGrowthMetricDescPh => '對君戒備與信賴之度';

  @override
  String get studioGrowthMetricMinLabel => '至微之值';

  @override
  String get studioGrowthMetricMaxLabel => '至極之值';

  @override
  String get studioGrowthMetricInitLabel => '初值';

  @override
  String get studioGrowthMetricHideSwitch => '於君前隱匿此數';

  @override
  String get studioGrowthStageNewTitle => '新增境地';

  @override
  String get studioGrowthStageEditTitle => '修訂境地';

  @override
  String get studioGrowthStageInvalid => '境地 ID 須以小寫英字起首（僅限小寫字/數字/底線），並填境地名稱。';

  @override
  String get studioGrowthStageBasicSection => '境地本末';

  @override
  String get studioGrowthStageIdLabel => '境地 ID（小寫英文）';

  @override
  String get studioGrowthStageNameLabel => '境地名稱';

  @override
  String get studioGrowthStageNamePh => '初逢試探';

  @override
  String get studioGrowthStageSummaryLabel => '境地略述';

  @override
  String get studioGrowthStageSummaryPh => '述此境中之交情氣象';

  @override
  String get studioGrowthStageOverlayLabel => '策文疊加（Prompt Overlay）';

  @override
  String get studioGrowthStageOverlayPh => '處此境地時加注予模型之行事準繩';

  @override
  String get studioGrowthStageSetInitial => '定為初境';

  @override
  String get studioGrowthStageSetEnding => '定為終局';

  @override
  String get studioGrowthStageAssetsSection => '境地專屬丹青（可略）';

  @override
  String get studioGrowthStagePickAvatar => '擇境地頭像';

  @override
  String get studioGrowthStageChangeAvatar => '易境地頭像';

  @override
  String get studioGrowthStagePickIllustration => '擇境地全身像';

  @override
  String get studioGrowthStageChangeIllustration => '易境地全身像';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return '遷轉岐路（$count）';
  }

  @override
  String get studioGrowthStageTransitionDefault => '數值之契';

  @override
  String get studioGrowthStageAddTransition => '增遷轉岐路';

  @override
  String get studioGrowthDefaultStageName => '初逢';

  @override
  String get studioGrowthDefaultStageSummary => '初度相見，彼此試探而立印象。';

  @override
  String get studioInvalidFormatTitle => '格式有誤';

  @override
  String get studioPreviewOverviewSection => '名帖總覽';

  @override
  String get studioAnonymousAuthor => '佚名';

  @override
  String get studioPreviewStatsSection => '卷帙與構成';

  @override
  String get studioPreviewStatsNotEnabled => '未啟';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count 條目（約 $tokens tokens）';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages 境地 · $metrics 自訂數值（約 $tokens tokens）';
  }

  @override
  String get studioPreviewVisualAssets => '丹青圖像';

  @override
  String get studioPreviewHasAvatar => '有頭像';

  @override
  String get studioPreviewNoAvatar => '無頭像';

  @override
  String get studioPreviewHasIllustration => '有全身像';

  @override
  String get studioPreviewNoIllustration => '無全身像';

  @override
  String get studioPreviewSaveSection => '存錄與傳布';

  @override
  String get studioPreviewSaveUpdate => '存修訂諸名錄';

  @override
  String get studioPreviewSaveCreate => '存諸名錄';

  @override
  String get studioPreviewExportArchive => '匯出 .lumenflow 卷宗';

  @override
  String get studioPreviewSourceSection => '原本預覽';

  @override
  String get studioPreviewSourceCollapse => '收起原本';

  @override
  String get studioPreviewSourceExpand => '展開觀所成之正文';

  @override
  String get studioWorldInfoNameLabel => '輿圖名目';

  @override
  String get studioWorldInfoNamePlaceholder => '例：星港紀事';

  @override
  String get studioWorldInfoDescLabel => '輿圖略述（可略）';

  @override
  String get studioWorldInfoDescPlaceholder => '簡述世局疆域及用法';

  @override
  String get studioWorldInfoImportJson => '匯入 JSON';

  @override
  String get studioWorldInfoExportJson => '匯出 JSON';

  @override
  String get studioWorldInfoEnableAll => '悉數啟用';

  @override
  String get studioWorldInfoDisableAll => '悉數停用';

  @override
  String get studioWorldInfoFilterAll => '全部';

  @override
  String get studioWorldInfoDuplicate => '複寫';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return '背景 $bg + 條目 $entry = 共計 $total tokens';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return '略過 $count 條（$reasons）';
  }

  @override
  String get studioWiEntryTagsLabel => '標籤（以逗號隔之，可略）';

  @override
  String get studioWiEntryTagsPlaceholder => '樞要, 宗派, 都邑';

  @override
  String get studioWiEntryRegexInvalid => '正則文式有誤，請查核契字。';

  @override
  String get studioWiUnlockSection => '長養啟封門檻（可略）';

  @override
  String get studioWiUnlockStagesLabel => '許啟之境地 ID（以逗號隔之）';

  @override
  String get studioWiUnlockStagesPh => '例：stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => '至微親密度';

  @override
  String get studioWiUnlockMaxIntimacy => '至極親密度';

  @override
  String get studioWiUnlockMetricsLabel => '自訂數值門檻（每行一條：trust >= 40）';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => '未啟封前隱而不顯（防漏機要）';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return '門檻文式有誤：$lines';
  }

  @override
  String get studioGrowthImportJson => '匯入 JSON';

  @override
  String get studioGrowthExportJson => '匯出 JSON';

  @override
  String get studioGrowthValidationErrorTitle => '長養配置有誤';

  @override
  String get studioGrowthMetricMaxGainLabel => '單輪至增';

  @override
  String get studioGrowthMetricMaxLossLabel => '單輪至減';

  @override
  String get studioGrowthStageInitialRequired => '長養之道必留至少一處初境。';

  @override
  String get studioGrowthTransitionNewTitle => '新增境地遷轉';

  @override
  String get studioGrowthTransitionEditTitle => '修訂境地遷轉';

  @override
  String get studioGrowthTransitionIdLabel => '遷轉 ID（小寫英文）';

  @override
  String get studioGrowthTransitionTargetLabel => '所往境地';

  @override
  String get studioGrowthTransitionTitleLabel => '里程名目（可略）';

  @override
  String get studioGrowthTransitionTitlePh => '例：推心置腹';

  @override
  String get studioGrowthTransitionPriorityLabel => '序次（數大者先）';

  @override
  String get studioGrowthTransitionReversible => '許條件未備時折返';

  @override
  String get studioGrowthTransitionConditionsLabel => '數值門檻（每行一條：intimacy >= 40）';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => '事變觸發（可略）';

  @override
  String get studioGrowthTransitionNarrativePh => '例：危難之際擇相托付';

  @override
  String get studioGrowthTransitionBeatLabel => '遷轉情節提點（可略）';

  @override
  String get studioGrowthTransitionBeatPh => '遷轉之時示予模型之演繹提點';

  @override
  String get studioGrowthTransitionInvalid => '請填合矩小寫 ID、擇所往境地，並至少定一數值門檻或事變觸發。';

  @override
  String get studioGrowthTransitionNoTarget => '須先立二境以上，方得增遷轉岐路。';

  @override
  String get studioRawToStructuredConfirmTitle => '切入分欄表式乎？';

  @override
  String get studioRawToStructuredConfirmMessage => '今正文非標準 <system_instruction> XML（或文式有誤），切回表式將復用先前表欄而捨今文。確欲續行乎？';

  @override
  String get studioRawToStructuredConfirmAction => '續行切換';

  @override
  String get studioWiPosSystem => '系統注入';

  @override
  String get studioCopySuffix => '（摹本）';

  @override
  String get studioWiMerge => '併入';

  @override
  String studioWiMergeSuccess(int count) {
    return '已併入 $count 條目';
  }

  @override
  String get studioWiSelectVisible => '全選可見';

  @override
  String get studioWiClearSelection => '釋去所選';

  @override
  String get studioWiEnableSelected => '啟用所選';

  @override
  String get studioWiDisableSelected => '停用所選';

  @override
  String get studioWiDeleteSelected => '刪去所選';

  @override
  String studioWiSelectedCount(int count) {
    return '已擇 $count 條';
  }

  @override
  String get studioWiLimitError => '逾越世界書之限（至多五百條、正文不逾四千字、關鍵詞各不逾二十、正則不逾二百字、組名不逾六十四字）。';

  @override
  String get studioWiKeysRegexLabel => '主正則詞（每行一條）';

  @override
  String get studioWiSecondaryRegexLabel => '次正則詞（每行一條，可選）';

  @override
  String get studioWiTestHint => '每行一言，末行視作今語。';

  @override
  String get studioWiTestStageLabel => '擬定階段';

  @override
  String get studioWiTestIntimacyLabel => '擬定親密';

  @override
  String get studioWiSkipDisabled => '已停用';

  @override
  String get studioWiSkipStageLocked => '階段未啟';

  @override
  String get studioWiSkipMetricLocked => '數值未及';

  @override
  String get studioWiSkipNoPrimaryKey => '未中主詞';

  @override
  String get studioWiSkipMissingSecondaryKey => '未中次詞';

  @override
  String get studioWiSkipCooldown => '冷卻中';

  @override
  String get studioWiSkipProbability => '機緣未中';

  @override
  String get studioWiSkipGroup => '同組相斥';

  @override
  String get studioWiSkipBudget => '逾越預算';

  @override
  String get studioDraftDuplicate => '復寫';

  @override
  String get studioDraftRename => '更名';

  @override
  String get studioDraftRenameHint => '鍵入草稿之名';

  @override
  String get studioImportFileAction => '由 .xml / .lumenflow 載入作坊';

  @override
  String get studioDownloadXml => '匯出純 XML';

  @override
  String get studioCopyXml => '抄錄正文';

  @override
  String get studioCopied => '已錄於剪貼板';

  @override
  String get studioClearForm => '清空諸項';

  @override
  String get studioClearFormConfirm => '確欲清空當下諸項設定與圖畫乎？';

  @override
  String studioValidationFailed(String error) {
    return '核驗未過：$error';
  }

  @override
  String get studioGrowthTextTooLong => '文字逾越上限（名號不逾八十、略述不逾三百、覆寫不逾二千、親密名不逾四十）。';

  @override
  String get studioInvalidNumberError => '請鍵入有效整數。';

  @override
  String get tokenUsageTitle => '符元之耗';

  @override
  String get tokenUsageEstimatedTitle => '符元之耗（約計）';

  @override
  String get tokenUsageInputLabel => '入';

  @override
  String get tokenUsageOutputLabel => '出';

  @override
  String get tokenUsageTotalLabel => '總計';

  @override
  String tokenUsageCachedPart(String count) {
    return '緩存 $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return '思辨 $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return '入 $input · 出 $output · 共 $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '約 $total tokens';
  }

  @override
  String get conversationModelSelectorTitle => '本談模型';

  @override
  String get conversationModelBindingHint => '僅施於本談，不改全局常設';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return '循全局常設（$platform · $model）';
  }

  @override
  String get lumenflowPassphraseRequired => '此備份已設秘鎖，請輸入口令';

  @override
  String get lumenflowInvalidPassphrase => '口令有誤，或備份檔已損';

  @override
  String get backupPassphraseSetTitle => '設備份口令';

  @override
  String get backupPassphraseSetMessage => '請為此備份設一口令，以護持密鑰與私隱。務請謹記，遺忘則無以復原。';

  @override
  String get backupPassphrasePlaceholder => '輸入口令（至少六字）';

  @override
  String get backupPassphraseConfirmPlaceholder => '再輸口令以驗之';

  @override
  String get backupPassphraseTooShort => '口令至少須六字以上';

  @override
  String get backupPassphraseMismatch => '前後所輸口令不符';

  @override
  String get backupPassphraseEnterTitle => '輸入備份口令';

  @override
  String get backupPassphraseEnterMessage => '此備份已以口令封存，請輸入導出時所定口令以續行。';

  @override
  String get backupPassphraseEnterPlaceholder => '輸入口令';

  @override
  String get backupPassphraseEmpty => '請先輸入口令';

  @override
  String get backupPassphraseUnlock => '解鎖並續行';

  @override
  String get backupPassphraseEncryptAndExport => '加密並導出';

  @override
  String get skillsSectionTitle => '智械技藝';

  @override
  String get skillsSectionFooter => '導入 SKILL.md 或技藝卷包後，智械於清談之際自會按需召用相應法門與典籍。';

  @override
  String get skillsImportAction => '導入技藝（SKILL.md / ZIP）';

  @override
  String skillsImportSuccess(String name) {
    return '已導入技藝「$name」';
  }

  @override
  String get skillsImportFailed => '導入技藝未果';

  @override
  String get skillsImportInvalidFormat => '非有效技藝文檔。請確認所選為 SKILL.md 或內含 SKILL.md 之 ZIP 卷包。';

  @override
  String get skillsImportMissingSkillFile => '卷包內未見 SKILL.md 文檔。';

  @override
  String get skillsImportAmbiguousSkillFile => '卷包內含多篇 SKILL.md，請每次僅導入單一技藝包。';

  @override
  String get skillsImportTooLarge => '技藝檔案逾 10 MB 之限，未能導入。';

  @override
  String get skillsImportUnsafePath => '技藝卷包含危殆路徑，已拒納。';

  @override
  String get skillsOverwriteTitle => '技藝已存';

  @override
  String skillsOverwriteConfirm(String name) {
    return '已有同名技藝「$name」，欲以新檔覆之乎？';
  }

  @override
  String get skillsOverwriteAction => '覆而更新';

  @override
  String get skillsDeleteTitle => '刪去技藝';

  @override
  String skillsDeleteConfirm(String name) {
    return '確欲刪去技藝「$name」及其所附典籍乎？';
  }

  @override
  String skillsResourceCount(int count) {
    return '附錄典籍 $count 篇';
  }

  @override
  String get skillsDetailResources => '所附典籍';

  @override
  String get skillsDetailInstructions => '技藝章法';

  @override
  String get accentColor => '介面主色';

  @override
  String get accentColorDesc => '擇定主調之色，即時見效';

  @override
  String get accentColorBlue => '滄藍';

  @override
  String get accentColorIndigo => '靛青';

  @override
  String get accentColorPurple => '紫霞';

  @override
  String get accentColorPink => '桃粉';

  @override
  String get accentColorOrange => '琥珀';

  @override
  String get accentColorGreen => '竹青';

  @override
  String get accentColorTeal => '碧青';

  @override
  String get accentColorGraphite => '墨灰';

  @override
  String get builtinShell => '終端機令';

  @override
  String builtinShellDesc(String shells) {
    return '於本地終端行令，每行必先請示允准（$shells）';
  }

  @override
  String get builtinShellUnavailable => '未察得可用終端（Windows 須備 PowerShell 7+ 或 Git Bash）';

  @override
  String get shellApprovalTitle => '允行終端機令乎？';

  @override
  String get shellApprovalShellLabel => '終端';

  @override
  String get shellApprovalCwdLabel => '所在目錄';

  @override
  String get shellApprovalCommandLabel => '待行之令';

  @override
  String get shellApprovalWarning => '此令將行於本機，請詳察無誤而後允准。';

  @override
  String get shellApprovalRun => '運行';

  @override
  String get shellApprovalDeny => '拒絕';

  @override
  String get toolApprovalAllowOnce => '僅允此次';

  @override
  String get toolApprovalAllowConversation => '本談常允此器';

  @override
  String get mcpApprovalTitle => '允召外器乎？';

  @override
  String get mcpApprovalServerLabel => '司署';

  @override
  String get mcpApprovalToolLabel => '器用';

  @override
  String get mcpApprovalRiskDestructive => '峻險';

  @override
  String get mcpApprovalRiskReadOnly => '唯讀';

  @override
  String get mcpApprovalRiskExternal => '外召';

  @override
  String get mcpApprovalWarning => '此器出於外部 MCP 司署，請詳察參數而後允行。';

  @override
  String get mcpApprovalDestructiveWarning => '此器註為峻險之作，或致刪覆舊籍，請慎察參數。';

  @override
  String get phoneLinkTitle => '手機聯通';

  @override
  String get phoneLinkHostSection => '案頭聯通司署';

  @override
  String get phoneLinkLanOnlyNote => '僅限同域局網（Wi-Fi）直連互通，全程施以 X25519 換鑰暨 AES-256-GCM 端對端密鑰護持。';

  @override
  String get phoneLinkEnableHost => '啟用局網聯通司署';

  @override
  String get phoneLinkEnableHostDesc => '啟用後，掌端可掃描二維碼或鍵入配對符碼，與當前案頭建立聯通';

  @override
  String phoneLinkHostRunning(String address) {
    return '司署運行中 · $address';
  }

  @override
  String get phoneLinkPairingSection => '器物配對';

  @override
  String get phoneLinkPairingCodeLabel => '六位一次性配對符碼（效期五分鐘）';

  @override
  String get phoneLinkRefreshCode => '重頒配對符碼';

  @override
  String get phoneLinkPairedDevices => '已配之器';

  @override
  String get phoneLinkNoPairedDevices => '尚無已配之器。請於掌端掃描上方二維碼，或鍵入六位配對符碼以成配對。';

  @override
  String get phoneLinkConnected => '已聯通';

  @override
  String get phoneLinkConnecting => '方在聯通…';

  @override
  String get phoneLinkDisconnected => '未聯通';

  @override
  String get phoneLinkScanSection => '二維碼配對';

  @override
  String get phoneLinkScanQr => '掃描案頭配對二維碼';

  @override
  String get phoneLinkScanHint => '請將案頭「手機聯通」頁所載配對二維碼對準取景框';

  @override
  String get phoneLinkInvalidQr => '未能辨識有效之 LumenFlow 配對二維碼';

  @override
  String get phoneLinkManualSection => '手錄配對';

  @override
  String get phoneLinkHostIpPlaceholder => '案頭局網 IP 位址（例：192.168.1.10）';

  @override
  String get phoneLinkPortPlaceholder => '埠口號';

  @override
  String get phoneLinkCodePlaceholder => '六位配對符碼';

  @override
  String get phoneLinkPairConnect => '配對並聯通';

  @override
  String get phoneLinkConnectedHostSection => '已配案頭';

  @override
  String get phoneLinkConnect => '聯通';

  @override
  String get phoneLinkDisconnect => '斷開聯通';

  @override
  String get phoneLinkUnpair => '解除配對';

  @override
  String get phoneLinkRemoteSection => '協同暨遙行';

  @override
  String get phoneLinkRemoteExecution => '委由案頭行談';

  @override
  String get phoneLinkRemoteExecutionDesc => '啟用後，掌端所發之談委由案頭代為執行，並共用其模型規度、終端令、案頭御機與 MCP 器用；須經允准之務仍由閣下於掌端核定';

  @override
  String get phoneLinkSyncSection => '局網全卷同步';

  @override
  String get phoneLinkSyncPullTitle => '自案頭謄取至本機';

  @override
  String get phoneLinkSyncPullDesc => '將案頭全數清談、憶錄、名刺與規度同步並覆蓋至本機';

  @override
  String get phoneLinkSyncPullConfirm => '此舉將以案頭全卷覆蓋本機之清談、憶錄、名刺與規度，確欲續行乎？';

  @override
  String get phoneLinkSyncPushTitle => '自本機推送至案頭';

  @override
  String get phoneLinkSyncPushDesc => '將本機全數清談、憶錄、名刺與規度同步並覆蓋至案頭';

  @override
  String get phoneLinkSyncPushConfirm => '此舉將以本機全卷覆蓋案頭之清談、憶錄、名刺與規度，確欲續行乎？';

  @override
  String get phoneLinkSyncSuccess => '同步已成';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return '已向案頭同步清談 $conversations 篇、通憶 $memories 條，暨全數附檔、名刺與規度。';
  }

  @override
  String get phoneLinkSendHandoff => '將此談接力至對端之器';

  @override
  String get phoneLinkHandoffSent => '已將當前清談送至對端之器。';

  @override
  String get phoneLinkHandoffReceivedTitle => '收到跨器清談接力';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return '來自「$device」之清談「$title」業已同步，是否即刻展卷續談？';
  }

  @override
  String get phoneLinkHandoffOpenNow => '即刻展卷';

  @override
  String get phoneLinkAutoSync => '跨器即時同步清談';

  @override
  String get phoneLinkAutoSyncDesc => '同處一局網時，案頭與掌端即時雙向同步當前清談，重連後自動補齊最新卷錄';

  @override
  String get builtinComputerUse => '案頭御機（Computer Use）';

  @override
  String builtinComputerUseDesc(String backend) {
    return '許模型擷取螢幕並御鍵鼠行事，須經閣下允准而後施行（$backend）';
  }

  @override
  String get builtinComputerUseUnavailable => '未察得可用之案頭御機底層（Linux 須備 xdotool 暨 scrot 或 grim）';

  @override
  String get computerUseApprovalTitle => '允行案頭御機之舉乎？';

  @override
  String get computerUseApprovalTargetLabel => '所御之境';

  @override
  String get computerUseApprovalActionLabel => '待行之舉';

  @override
  String get computerUseApprovalControlBadge => '案頭御機';

  @override
  String get computerUseApprovalWarning => '此舉將於閣下案頭擷取畫面或擬行鍵鼠輸入，請審核參數而後允准；施行之際隨時可按「停止」以中斷。';

  @override
  String get computerUsePreviewTitle => '案頭實景';

  @override
  String get computerUseTakeControl => '收回御權';

  @override
  String get computerUseActionScreenshot => '擷取當前案頭畫面';

  @override
  String get computerUseActionClick => '點擊畫面座標';

  @override
  String get computerUseActionDrag => '拖拽畫面所指';

  @override
  String get computerUseActionMove => '移標至';

  @override
  String get computerUseActionScroll => '捲動當前介面';

  @override
  String get computerUseActionType => '鍵入文辭';

  @override
  String get computerUseActionKey => '按下按鍵';

  @override
  String get computerUseActionHotkey => '施以捷鍵';

  @override
  String get computerUseActionWait => '靜候介面回應';

  @override
  String get thinkingDisplaySection => '思辨之程';

  @override
  String get autoExpandThinking => '默展思辨之程';

  @override
  String get autoExpandThinkingDesc => '既啟，答中思辨與器用皆自展開；既閉則默然收斂，觸之可閱';

  @override
  String get imageGenerationSection => '繪圖造像';

  @override
  String get gptImageLowModeration => '寬鬆內容審核';

  @override
  String get gptImageLowModerationDesc => '為 GPT Image 諸式啟用較寬之內容濾檢，唯適用於 GPT Image 模型';

  @override
  String get builtinImageGeneration => '繪圖造像';

  @override
  String get builtinImageGenerationDesc => '許對談模型按需自呼繪圖模型以創作或修潤圖像';

  @override
  String get imageGenerationTargetTitle => '預設繪圖模型';

  @override
  String get imageGenerationTargetAuto => '自動擇用';

  @override
  String get imageGenerationModelPlaceholder => '留空則自動擇用，或自填模型名號';

  @override
  String get webSearchSettingsTitle => '網頁檢索設置';

  @override
  String get webSearchDirectEnginesSection => '直連檢索之器';

  @override
  String get webSearchApiEnginesSection => '檢索介面與自定實例';

  @override
  String get webSearchApiKeyLabel => '介面密鑰';

  @override
  String get webSearchApiKeyPlaceholder => '請入介面密鑰';

  @override
  String get webSearchGoogleCxLabel => '檢索器編號';

  @override
  String get webSearchGoogleCxPlaceholder => '請入自定檢索器編號';

  @override
  String get webSearchSearxngUrlLabel => '實例網址';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => '已設';

  @override
  String get webSearchEngineNeedsConfig => '待設';

  @override
  String get webSearchAtLeastOneEngine => '請至少啟用一可用之檢索器。';

  @override
  String get webSearchEngineBingDesc => '兼攝寰宇與漢文網頁';

  @override
  String get webSearchEngineBaiduDesc => '專注漢文網頁與本土資訊';

  @override
  String get webSearchEngineDuckDuckGoDesc => '重隱私之寰宇網頁檢索';

  @override
  String get webSearchEngineYahooDesc => '寰宇綜合網頁檢索';

  @override
  String get webSearchEngineSogouDesc => '漢文網頁與時訊檢索';

  @override
  String get webSearchEngineWikipediaDesc => '百科條目與公眾典籍檢索';

  @override
  String get webSearchEngineGoogleCseDesc => 'Google 官製自定檢索介面';

  @override
  String get webSearchEngineSerperDesc => '獲取 Google 即時檢索結果';

  @override
  String get webSearchEngineTavilyDesc => '適於問答與研析之檢索介面';

  @override
  String get webSearchEngineBraveDesc => '獨立索引且重隱私之檢索介面';

  @override
  String get webSearchEngineExaDesc => '適於技術文獻與語義檢索之介面';

  @override
  String get webSearchEngineBochaDesc => '適於漢文語境之檢索介面';

  @override
  String get webSearchEngineSearxngDesc => '接續自建或指定之 SearXNG 實例';

  @override
  String get comfyUiServerUrlLabel => '服務網址';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => '獲取模型';

  @override
  String get comfyUiFetchingModels => '正在獲取…';

  @override
  String comfyUiModelsLoaded(int count) {
    return '已得模型 $count 項';
  }

  @override
  String get comfyUiNoModelsFound => '已連通，然未見可用模型';

  @override
  String get comfyUiConnectionFailed => '未能連通 ComfyUI 服務，請核驗網址與運行狀態';

  @override
  String get comfyUiWorkflowModeLabel => '流程模式';

  @override
  String get comfyUiModeStandard => '標準模式';

  @override
  String get comfyUiModeCustom => '自定流程';

  @override
  String get comfyUiCheckpointLabel => '模型檔案';

  @override
  String get comfyUiCheckpointPlaceholder => '擇取或輸入 Checkpoint 模型名';

  @override
  String get comfyUiNegativePromptLabel => '負向提示（可選）';

  @override
  String get comfyUiNegativePromptPlaceholder => '書寫畫面所欲避之物象';

  @override
  String get comfyUiWidthLabel => '寬度';

  @override
  String get comfyUiHeightLabel => '高度';

  @override
  String get comfyUiStepsLabel => '採樣步數';

  @override
  String get comfyUiCfgLabel => '引導係數（CFG）';

  @override
  String get comfyUiCustomWorkflowLabel => '流程配置（API 格式 JSON）';

  @override
  String get comfyUiCustomWorkflowPlaceholder => '粘貼自 ComfyUI 匯出之 API 格式 JSON，或點按匯入檔案';

  @override
  String get comfyUiImportWorkflowButton => '匯入 JSON';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return '可自動辨識提示詞、隨機種子與參考圖節點，亦可以 $placeholders 顯式標記。';
  }

  @override
  String get comfyUiInvalidServerUrl => '請入有效之 ComfyUI 服務網址。';

  @override
  String get comfyUiCheckpointRequired => '請擇取或輸入模型檔案名稱。';

  @override
  String get comfyUiWorkflowUiFormatError => '此乃介面流程格式，請於 ComfyUI 匯出 API 格式 JSON 後再入。';

  @override
  String get comfyUiWorkflowInvalidJson => '請入有效之 ComfyUI API 格式流程 JSON。';

  @override
  String get richMediaPreview => '覽圖';

  @override
  String get richMediaSource => '原碼';

  @override
  String get richMediaFullscreen => '全屏';

  @override
  String get richMediaMermaidFlowchart => 'Mermaid 流程圖';

  @override
  String get richMediaMermaidSequence => 'Mermaid 時序圖';

  @override
  String get richMediaSvgDiagram => 'SVG 矢量圖';

  @override
  String get richMediaCanvasLight => '素箋';

  @override
  String get richMediaCanvasDark => '玄箋';

  @override
  String get voiceSettingsTitle => '本機清音';

  @override
  String get voiceRuntimeSection => '離線運轉環境';

  @override
  String get voiceRuntimeReady => '運轉環境已備';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'ARM64 內存節流已啟';

  @override
  String get voiceRuntimeProbing => '正察本機音聲環境…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return '本機音聲環境未通：$error';
  }

  @override
  String get voiceDownloadSourceTitle => '模型取源';

  @override
  String get voiceDownloadSourceModelScope => '境內加速鏡像（薦）';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => '離線音聲模型';

  @override
  String get voiceModelsNote => '辨音與誦讀悉於本機離線成之，絕不傳錄外邦。';

  @override
  String get voiceRoleAsr => '辨音錄文（ASR）';

  @override
  String get voiceRoleTts => '擬聲誦讀（TTS）';

  @override
  String get voiceRoleVad => '靜默裁察（VAD）';

  @override
  String voiceModelInstalled(String size) {
    return '已具 · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return '未具 · 約 $size';
  }

  @override
  String get voiceModelRecommended => '薦';

  @override
  String get voiceModelDownload => '下載';

  @override
  String get voiceModelCancelDownload => '罷止';

  @override
  String get voiceModelImportFile => '納入壓包';

  @override
  String get voiceModelImportFolder => '納入目錄';

  @override
  String get voiceModelDelete => '刪棄';

  @override
  String get voiceModelDeleteConfirmTitle => '刪棄本機模型乎？';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return '將刪「$name」，釋出約 $size 空間，他日仍可復取。';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return '正下載 $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return '正下載 $received';
  }

  @override
  String get voiceModelPhaseExtracting => '正流解模型包…';

  @override
  String get voiceModelPhaseVerifying => '正驗模型全否…';

  @override
  String voiceModelDownloadComplete(String name) {
    return '模型「$name」已成可用';
  }

  @override
  String get voiceModelDownloadCancelled => '下載已止，殘進猶存以待續傳';

  @override
  String voiceModelDownloadFailed(String error) {
    return '下載或納入失利：$error';
  }

  @override
  String get voiceTtsSection => '誦讀調度';

  @override
  String get voiceTtsSpeakerLabel => '誦讀聲色';

  @override
  String voiceTtsSpeakerValue(int index) {
    return '聲色 #$index';
  }

  @override
  String get voiceTtsSpeedLabel => '語速疾徐';

  @override
  String get voiceTtsQualityLabel => '合成步數（清濁）';

  @override
  String get voiceTtsQualityFast => '迅疾（三步）';

  @override
  String get voiceTtsQualityBalanced => '中庸（五步）';

  @override
  String get voiceTtsQualityHigh => '精細（十步）';

  @override
  String get voiceUseVadLabel => '啟用 Silero VAD 裁靜';

  @override
  String get voiceUseVadDesc => '既具 Silero VAD，自裁錄音首尾靜默以增辨識之速與準';

  @override
  String get voiceTestSection => '試音驗效';

  @override
  String get voiceTestTtsButton => '試聽擬聲誦讀';

  @override
  String get voiceTestTtsStop => '止聽';

  @override
  String get voiceTestTtsSampleText => '善哉，此乃 LumenFlow 本機離線誦讀試音也。';

  @override
  String get voiceTestAsrStart => '試錄辨音';

  @override
  String get voiceTestAsrStop => '止錄並辨';

  @override
  String voiceTestAsrResult(String text) {
    return '辨文：$text';
  }

  @override
  String get voiceTestAsrEmpty => '未聞有效言聲';

  @override
  String get voiceInputStartTooltip => '口授輸入';

  @override
  String voiceInputRecording(String duration) {
    return '正錄 $duration';
  }

  @override
  String get voiceInputTranscribing => '正本機辨文…';

  @override
  String get voiceInputTapToFinish => '畢';

  @override
  String get voiceInputCancel => '罷';

  @override
  String get voiceReadAloud => '朗誦答文';

  @override
  String get voiceStopReading => '止誦';

  @override
  String get voiceModelMissingTitle => '未具離線音聲模型';

  @override
  String voiceModelMissingMessage(String name) {
    return '欲用此術，須先備「$name」。今往「本機清音」設頁下載乎？';
  }

  @override
  String get voiceGoToSettings => '往設頁';

  @override
  String get voiceMicPermissionDenied => '未獲收音之權，請於系統設頁准許 LumenFlow 取用麥克風。';

  @override
  String get voiceTestTtsDesc => '本機擬聲誦讀短句，以驗當前聲色與疾徐';

  @override
  String get voiceTestAsrDesc => '錄短語數息，於本機離線辨為文字';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3 未通華語，已改以英語試聽；欲誦中文請備 Matcha ZH/EN';

  @override
  String get exportNoConversationAvailable => '今無可匯出之對話';

  @override
  String get exportBackupDataEmpty => '備份卷帙為空，無以匯出';

  @override
  String get exportSettingsDataEmpty => '設置錄冊為空，無以匯出';

  @override
  String exportUnsupportedFormat(String format) {
    return '未支援之匯出制式：$format';
  }

  @override
  String get exportAttachmentNotFound => '未覓得此卷';

  @override
  String get exportImageTooLargeOmitted => '畫卷過鉅，已略預覽';

  @override
  String get exportImageLoadFailed => '畫卷載入未成';

  @override
  String get exportContentPreviewFailed => '文意預覽未成';

  @override
  String get exportDocumentFile => '文書卷帙';

  @override
  String exportTypedFile(String type) {
    return '$type卷帙';
  }

  @override
  String get exportFileReadFailed => '卷帙讀取未成';

  @override
  String get apiEmptyResponseError => '介面未返隻字回應';

  @override
  String get mcpDiscoveringTools => '正探尋 MCP 器用…';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return '部分 MCP 伺服器接續未成：$errors';
  }

  @override
  String get mcpNoAvailableTools => 'MCP 伺服器無可用之器';

  @override
  String get aiResponseCompletedNotification => '智械答文已畢';

  @override
  String get webSearchEngineBaiduName => '百度';

  @override
  String get webSearchEngineSogouName => '搜狗';

  @override
  String get webSearchEngineBochaName => '博查 (Bocha)';

  @override
  String get exportData => '匯出卷帙';

  @override
  String get exportDataDesc => '匯出完整備份或應用設置';

  @override
  String get importData => '匯入卷帙';

  @override
  String get importDataDesc => '自完整備份復原或匯入設置';

  @override
  String get settingsSearchPlaceholder => '檢索設置';

  @override
  String get settingsSearchNoResults => '未覓得相合之設置';

  @override
  String get setAsDefaultPlatform => '立為預設平臺';

  @override
  String get currentDefaultPlatform => '現行預設';

  @override
  String moreBuiltinPlatforms(int count) {
    return '其餘內置平臺（$count）';
  }

  @override
  String get testConnection => '試通連線';

  @override
  String get testingConnection => '正試連線…';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return '通聯成功（$latencyMs 毫秒，得 $count 模型）';
  }

  @override
  String connectionFailed(String error) {
    return '通聯未成：$error';
  }

  @override
  String get globalModelParamsSection => '全域預設參數';

  @override
  String get globalModelParamsFooter => '右列參數施於全域，通貫一切已啟之平臺與模型';

  @override
  String get resetToDefaults => '復歸預設';

  @override
  String get resetToDefaultsSuccess => '已復歸預設之制';

  @override
  String get coreCapabilityTools => '核心器用';

  @override
  String get basicUtilityTools => '常用小物';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return '已啟 $enabled/$total';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return '可用之界：$min–$max 輪';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return '可用之界：$min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return '理可用模型（$count）';
  }

  @override
  String get searchModelsPlaceholder => '尋模型';

  @override
  String get phoneLinkHostIpLabel => '主機 IP 址';

  @override
  String get phoneLinkManualFieldsRequired => '請填案端 IP 址及六位配對碼';

  @override
  String get aboutSourceCode => '開源之庫';

  @override
  String get aboutFeatureMultiModel => '眾模多態清談';

  @override
  String get aboutFeatureMultiModelDesc => '通十三平臺、四種規約，兼深度思辨、諸式附件解析，暨 Mermaid 與 SVG 繪圖';

  @override
  String get aboutFeatureOfflineVoice => '離線本機語音';

  @override
  String get aboutFeatureOfflineVoiceDesc => '內置 ONNX Runtime，支援 Whisper 聽音成文，及 Matcha / Supertonic 諸語誦讀';

  @override
  String get aboutFeatureToolsAndImage => '智械、繪影與 MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => '備十三網索、雲端及 ComfyUI 繪影、技藝囊、MCP 伺器，暨案頭終端與控屏之術';

  @override
  String get aboutFeatureMemoryRoleplay => '長談追憶與扮角';

  @override
  String get aboutFeatureMemoryRoleplayDesc => '自動卷軸撮要、跨談通憶、角卡工坊、詞觸世界書及成長階次';

  @override
  String get aboutFeaturePhoneLink => '掌機聯攜（局域協同）';

  @override
  String get aboutFeaturePhoneLinkDesc => '局域網端對端密配，案頭掌機實時續談、全庫同步，並可遙驅案頭諸器';

  @override
  String get aboutFeatureLocalFirst => '本機為先與加密守秘';

  @override
  String get aboutFeatureLocalFirstDesc => '後臺 SQLite 全文檢索、系統密鑰護持、口令加密整庫備份，兼通十一語言';

  @override
  String get viewAllLicenses => '覽全部開源許可';

  @override
  String get searchLicensesPlaceholder => '檢索組件名';

  @override
  String licenseEntryCount(int count) {
    return '$count 則許可';
  }

  @override
  String get noMatchingLicenses => '未見相合之開源組件';

  @override
  String voiceModelIntegrityFailed(String name) {
    return '模型「$name」完整校驗未過，已清毀損緩存，請重試或更易來源。';
  }

  @override
  String get dropFilesToAttachTitle => '釋手以添附件';

  @override
  String get builtinLocation => '所在與經緯';

  @override
  String get builtinLocationDesc => '經系統定位權限取今所在（弗得則以直連 IP 推之），兼通地名與經緯互譯';

  @override
  String get builtinWeather => '天時陰晴';

  @override
  String get builtinWeatherDesc => '藉 MET Norway 察寰宇即時陰晴及九日預報（通城名、經緯或今所在）';

  @override
  String chatSelectionCount(int count) {
    return '既選 $count 條';
  }

  @override
  String get chatSelectionSelectAll => '全選';

  @override
  String get chatSelectionDeselectAll => '盡釋';

  @override
  String get chatSelectionSelectRange => '連選';

  @override
  String get chatSelectionShareImage => '製長圖';

  @override
  String get shareImagePreviewTitle => '長圖傳閱';

  @override
  String get shareImageSaveButton => '存圖';

  @override
  String get shareImageGenerating => '方製圖…';

  @override
  String get shareImageThemeFollow => '從今';

  @override
  String get shareImageThemeLight => '素白';

  @override
  String get shareImageThemeDark => '玄墨';

  @override
  String get shareImageShowThinking => '思慮與器';

  @override
  String get shareImageHideProfile => '隱己名像';

  @override
  String get shareImageShowFooter => '首幅繪像';

  @override
  String shareImageMessageCount(int count) {
    return '凡 $count 言';
  }
}
