// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'LumenFlow';

  @override
  String get appSubtitle => 'محادثات مع ذكائك الاصطناعي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get about => 'حول';

  @override
  String get conversations => 'المحادثات';

  @override
  String get newConversation => 'محادثة جديدة';

  @override
  String get noConversations => 'لا توجد محادثات بعد';

  @override
  String get searchConversations => 'البحث في المحادثات';

  @override
  String get searchNoResults => 'لا توجد محادثات مطابقة';

  @override
  String get searchMessages => 'البحث في الرسائل';

  @override
  String get messageSearchHint => 'اكتب للبحث في هذه المحادثة';

  @override
  String get messageSearchNoResults => 'لا توجد رسائل مطابقة';

  @override
  String get createNewConversation => 'إنشاء محادثة جديدة';

  @override
  String get aiAssistant => 'المساعد الذكي';

  @override
  String get startChatting => 'بدء محادثة جديدة';

  @override
  String get pleaseConfigureAPI => 'يرجى إعداد بيانات API للبدء.';

  @override
  String get settingsButton => 'الإعدادات';

  @override
  String get needConfiguration => 'الإعداد مطلوب';

  @override
  String get configureAPIPrompt => 'يرجى إعداد نقطة نهاية API ومفتاح API في الإعدادات.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get ok => 'موافق';

  @override
  String get goToSettings => 'الانتقال إلى الإعدادات';

  @override
  String get clearConversation => 'مسح المحادثة الحالية';

  @override
  String get clearConversationConfirm => 'هل تريد مسح جميع الرسائل في هذه المحادثة؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get deleteConversation => 'حذف المحادثة';

  @override
  String deleteConversationConfirm(String title) {
    return 'هل تريد حذف «$title»؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get editConversationTitle => 'تعديل عنوان المحادثة';

  @override
  String get enterConversationTitle => 'أدخل عنوان المحادثة';

  @override
  String get saveFailed => 'فشل الحفظ';

  @override
  String get exportSettings => 'تصدير الإعدادات';

  @override
  String get exportSuccess => 'اكتمل التصدير';

  @override
  String exportLocation(String location, String path) {
    return 'تم تصدير الإعدادات إلى $location:\n$path';
  }

  @override
  String get exportSaved => 'تم الحفظ في الموقع المحدد';

  @override
  String get exportFailed => 'فشل التصدير';

  @override
  String exportError(String error) {
    return 'فشل تصدير الإعدادات: $error\n\nيرجى التحقق من أذونات التخزين ومساحة القرص المتاحة.';
  }

  @override
  String get importConversation => 'استيراد محادثة';

  @override
  String get conversationImportSuccess => 'تم استيراد المحادثة.';

  @override
  String get conversationImportFailed => 'فشل استيراد المحادثة';

  @override
  String get conversationImportInvalid => 'ملف محادثة LumenFlow غير صالح.';

  @override
  String get importSettings => 'استيراد الإعدادات';

  @override
  String get importSettingsConfirm => 'سيؤدي هذا الإجراء إلى استبدال إعداداتك الحالية. هل تريد المتابعة؟';

  @override
  String get importSuccess => 'اكتمل الاستيراد';

  @override
  String get settingsImported => 'تم استيراد الإعدادات بنجاح.';

  @override
  String get exportFullBackup => 'نسخ احتياطي كامل';

  @override
  String get exportFullBackupDesc => 'تصدير جميع المحادثات والذكريات والذاكرة الشاملة وبطاقات الشخصيات والمرفقات والملف الشخصي والإعدادات (بما في ذلك مفاتيح API)';

  @override
  String get importFullBackup => 'استعادة نسخة احتياطية كاملة';

  @override
  String get importFullBackupDesc => 'استعادة جميع البيانات المحلية من ملف نسخ احتياطي كامل بامتداد .lumenflow';

  @override
  String get importFullBackupConfirm => 'سيؤدي هذا إلى استبدال جميع المحادثات المحلية والذكريات والذاكرة الشاملة وبطاقات الشخصيات المخصصة والمرفقات والإعدادات (تُحفظ مفاتيح API في وحدة التخزين الآمنة بالنظام). هل تريد المتابعة؟';

  @override
  String get fullBackupInProgress => 'جارٍ إنشاء نسخة احتياطية كاملة…';

  @override
  String get fullBackupRestoring => 'جارٍ استعادة النسخة الاحتياطية الكاملة…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return 'تمت استعادة $conversations محادثة و$memories عنصراً من الذاكرة الشاملة، بالإضافة إلى جميع المرفقات وبطاقات الشخصيات والإعدادات. يُنصح بإعادة تشغيل التطبيق لتحديث جميع الواجهات.';
  }

  @override
  String get importFailed => 'فشل الاستيراد';

  @override
  String importError(String error) {
    return 'فشل استيراد الإعدادات: $error';
  }

  @override
  String get error => 'خطأ';

  @override
  String get responseInterrupted => 'توقف التوليد؛ ربما أُغلق التطبيق بشكل غير متوقع';

  @override
  String get yesterday => 'أمس';

  @override
  String daysAgo(int days) {
    return 'منذ $days أيام';
  }

  @override
  String get editTitle => 'تعديل العنوان';

  @override
  String get pinConversation => 'تثبيت';

  @override
  String get unpinConversation => 'إلغاء التثبيت';

  @override
  String get deleteConversation2 => 'حذف المحادثة';

  @override
  String get userInfo => 'معلومات المستخدم';

  @override
  String get userProfile => 'الملف الشخصي';

  @override
  String get apiType => 'نوع API';

  @override
  String get apiEndpoint => 'نقطة نهاية API';

  @override
  String get apiEndpointPlaceholder => 'أدخل عنوان URL لنقطة نهاية API';

  @override
  String get apiKey => 'مفتاح API';

  @override
  String get apiKeyPlaceholder => 'مفتاح API';

  @override
  String get modelSettings => 'إعدادات النموذج';

  @override
  String get model => 'النموذج';

  @override
  String get modelPlaceholder => 'أدخل اسم النموذج';

  @override
  String get maxTokens => 'الحد الأقصى للرموز (Tokens)';

  @override
  String get maxTokensPlaceholder => 'أدخل الحد الأقصى للرموز';

  @override
  String get maxTokensDesc => 'الحد الأقصى للرموز في كل رد (الموصى به: 6000–10000)';

  @override
  String get systemPrompt => 'توجيه النظام';

  @override
  String get systemPromptPlaceholder => 'أدخل توجيه النظام';

  @override
  String get systemPromptDesc => 'تحديد السلوك العام للنموذج، مثل: أجب دائماً باللغة العربية';

  @override
  String get temperature => 'درجة العشوائية';

  @override
  String get temperatureDesc => 'تتحكم في عشوائية المخرجات (0.0–2.0). القيم الأقل أكثر دقة وثباتاً، والقيم الأعلى أكثر إبداعاً';

  @override
  String get historyConversation => 'سجل المحادثات';

  @override
  String get enableHistory => 'تفعيل سجل المحادثات';

  @override
  String get enableHistoryDesc => 'تضمين سياق المحادثات السابقة للحصول على ردود أكثر ترابطاً';

  @override
  String get historyRounds => 'جولات السجل';

  @override
  String get historyRoundsPlaceholder => 'أدخل عدد جولات السجل';

  @override
  String get historyRoundsDesc => 'عدد الجولات الأخيرة المحفوظة في السياق (الموصى به: 20–60). قد تتجاوز القيم الكبيرة حد السياق';

  @override
  String get memoryCompression => 'ضغط الذاكرة';

  @override
  String get memoryCompressionDesc => 'يلخّص تلقائياً السياق الرئيسي والاتفاقات والمقترحات المرفوضة في المحادثات الطويلة؛ يُخزّن محلياً فقط';

  @override
  String get memoryCompressing => 'جارٍ تنظيم الذاكرة…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'جارٍ تنظيم الذاكرة $current/$total…';
  }

  @override
  String get memoryCompressionFailed => 'فشل تحديث الذاكرة؛ سيتم الإبقاء على الذاكرة الحالية لهذه الجولة';

  @override
  String get viewMemory => 'عرض الذاكرة';

  @override
  String get memoryViewerTitle => 'ذاكرة المحادثة';

  @override
  String get memoryViewerRoleplayTitle => 'ذاكرة الشخصية';

  @override
  String get memoryViewerEmptyTitle => 'لا توجد ذاكرة محادثة';

  @override
  String get memoryViewerEmptyDesc => 'عندما تتجاوز المحادثة نافذة السياق النصي، يتم تلخيص السياق الرئيسي والاتفاقات والمقترحات المرفوضة تلقائياً.';

  @override
  String get memoryViewerSummary => 'ملخص السياق';

  @override
  String get memoryViewerEmotionalState => 'العلاقة والمزاج';

  @override
  String get memoryViewerFacts => 'الاتفاقات والحقائق الأساسية';

  @override
  String get memoryViewerSupersededFacts => 'الاتفاقات المُلغاة';

  @override
  String get memoryViewerRejected => 'المقترحات المرفوضة';

  @override
  String get memoryViewerReopened => 'قيد النقاش مجدداً';

  @override
  String memoryViewerUpdatedAt(String time) {
    return 'آخر تحديث: $time';
  }

  @override
  String get memoryViewerLocalOnly => 'تُخزَّن ذاكرة المحادثة محلياً على هذا الجهاز وتُحدَّث تلقائياً.';

  @override
  String get memoryViewerPendingNotes => 'ملاحظات قيد الدمج';

  @override
  String get memoryKindAgreement => 'اتفاق';

  @override
  String get memoryKindFact => 'حقيقة';

  @override
  String get memoryKindDecision => 'قرار';

  @override
  String get memoryKindEmotion => 'شعور';

  @override
  String get memoryKindRejected => 'مرفوض';

  @override
  String get memoryKindRule => 'قاعدة';

  @override
  String get memoryViewerRoleplayMood => 'المزاج';

  @override
  String get memoryViewerRoleplayRelationship => 'العلاقة';

  @override
  String get memoryViewerRoleplayScene => 'المشهد الحالي';

  @override
  String get memoryViewerRoleplayCharacterState => 'حالة الشخصية';

  @override
  String get memoryViewerRoleplayStoryTime => 'زمن القصة';

  @override
  String get memoryViewerRoleplayIntimacy => 'الألفة';

  @override
  String get memoryViewerRoleplayNewMemories => 'ذكريات جديدة';

  @override
  String get memoryViewerRoleplayUnresolved => 'خيوط مفتوحة';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages رسالة · نحو $minutes دقيقة';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => 'مع تقدم المحادثة، سيُسجَّل هنا المزاج ومرحلة العلاقة والمشهد الحالي وحالة الشخصية والخيوط المفتوحة.';

  @override
  String get memoryTools => 'أدوات الذاكرة';

  @override
  String get memoryToolsAuto => 'تلقائي';

  @override
  String get memoryNoteToolName => 'تدوين ملاحظة';

  @override
  String get memoryNoteToolDesc => 'تسجّل الاتفاقات والحقائق والتحولات العاطفية والمقترحات المرفوضة أثناء المحادثة، وتدمجها في عملية التنظيم التالية.';

  @override
  String get memoryRecallToolName => 'استرجاع الذاكرة';

  @override
  String get memoryRecallToolDesc => 'تبحث بالكلمات المفتاحية في الرسائل السابقة خارج نافذة السياق النصي وفي سجل الذاكرة الكامل.';

  @override
  String get conversationTitle => 'عنوان المحادثة';

  @override
  String get autoGenerateTitle => 'إنشاء العنوان تلقائياً';

  @override
  String get autoGenerateTitleDesc => 'إنشاء عنوان للمحادثة تلقائياً بعد عدد محدد من الجولات';

  @override
  String get generateTiming => 'توقيت الإنشاء';

  @override
  String get generateTimingDesc => 'عدد الجولات المطلوبة قبل إنشاء العنوان تلقائياً';

  @override
  String get rounds => 'جولات';

  @override
  String get appearance => 'المظهر';

  @override
  String get followSystem => 'مطابقة إعدادات النظام';

  @override
  String get followSystemDesc => 'التكيّف التلقائي مع مظهر النظام';

  @override
  String get appColor => 'وضع المظهر';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String followSystemSetting(String mode) {
    return 'مطابق للنظام ($mode)';
  }

  @override
  String get selectColorMode => 'اختيار وضع المظهر';

  @override
  String get commonApiEndpoints => 'نقاط نهاية API الشائعة';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nأدخل عنوان URL لنقطة النهاية المطابق لمزود خدمة الذكاء الاصطناعي الخاص بك.';

  @override
  String get appInfo => 'معلومات التطبيق';

  @override
  String get version => 'الإصدار';

  @override
  String get buildDate => 'تاريخ البناء';

  @override
  String get developer => 'المطور';

  @override
  String get features => 'الميزات';

  @override
  String get licenses => 'التراخيص';

  @override
  String get sponsor => 'الدعم والرعاية';

  @override
  String get sponsorDesc => 'إذا وجدت هذا التطبيق مفيداً، امسح الرمز لدعم استمرار التطوير والصيانة';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => 'لأغراض التعليم والبحث فقط';

  @override
  String get copyrightTerms => 'يرجى الالتزام بشروط الخدمة الخاصة بمزودي الذكاء الاصطناعي المعنيين';

  @override
  String get pickAvatarFailed => 'فشل اختيار الصورة الرمزية';

  @override
  String get takePhotoFailed => 'فشل التقاط الصورة';

  @override
  String get selectAvatar => 'اختيار صورة رمزية';

  @override
  String get selectFromGallery => 'الاختيار من المعرض';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get tapToChangeAvatar => 'انقر لتغيير الصورة الرمزية';

  @override
  String get avatarFrame => 'إطار الصورة الرمزية';

  @override
  String get avatarFrameSubtitle => 'اختر نمط إطار الصورة الرمزية؛ تُطبَّق التغييرات فوراً';

  @override
  String get avatarFrameNone => 'بلا';

  @override
  String get avatarFrameLiquidGlass => 'منشور سائل';

  @override
  String get avatarFrameSakura => 'أزهار الساكورا';

  @override
  String get avatarFrameCatEars => 'أذنا القطة';

  @override
  String get avatarFrameButterfly => 'الفراشة';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get usernameHint => 'الاسم الذي يستخدمه الذكاء الاصطناعي لمخاطبتك في المحادثات';

  @override
  String get enterYourUsername => 'أدخل اسم المستخدم';

  @override
  String get gender => 'الجنس';

  @override
  String get genderHint => 'اختر الجنس';

  @override
  String get male => 'ذكر';

  @override
  String get female => 'أنثى';

  @override
  String get aboutUserProfileContent => '• الصورة الرمزية: اختر صورة أو رمزاً تعبيرياً يظهر في واجهة المحادثة\n• اسم المستخدم: يستخدمه الذكاء الاصطناعي لمخاطبتك أثناء المحادثات\n• الخصوصية: تُخزَّن جميع بيانات الملف الشخصي محلياً ولا تُرفع إلى أي خادم';

  @override
  String get selectPresetRole => 'اختيار شخصية مسبقة';

  @override
  String get selectPresetRoleMessage => 'اختر شخصية مسبقة لتطبيق توجيه النظام الخاص بها';

  @override
  String get closePresetMode => 'إنهاء وضع الشخصية';

  @override
  String get continueAction => 'متابعة';

  @override
  String get deepThinking => 'التفكير العميق';

  @override
  String get rolePlay => 'تقمص الأدوار';

  @override
  String get language => 'اللغة';

  @override
  String get interfaceLanguage => 'لغة الواجهة';

  @override
  String get selectInterfaceLanguage => 'اختر لغة واجهة التطبيق';

  @override
  String get reasoningDone => 'اكتمل التفكير';

  @override
  String get reasoningThinking => 'جارٍ التفكير';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return 'جارٍ التفكير $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return 'استغرق التفكير $duration';
  }

  @override
  String get durationLessThanOneSecond => '<1 ث';

  @override
  String durationSeconds(int seconds) {
    return '$seconds ث';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes د $seconds ث';
  }

  @override
  String get toolCallsLabel => 'استدعاءات الأدوات';

  @override
  String get toolArguments => 'المعاملات';

  @override
  String get toolResult => 'النتيجة';

  @override
  String get toolCallRunning => 'قيد التنفيذ…';

  @override
  String get toolResultEmpty => '(نتيجة فارغة)';

  @override
  String get toolResultShowMore => 'عرض الكل';

  @override
  String get toolResultShowLess => 'عرض أقل';

  @override
  String get toolNameGetTime => 'الوقت الحالي';

  @override
  String get toolNameWebSearch => 'البحث في الويب';

  @override
  String get toolNameWebFetch => 'قراءة صفحة ويب';

  @override
  String get toolNameReadAttachment => 'قراءة المرفق';

  @override
  String get toolNameTextCompare => 'مقارنة النصوص';

  @override
  String get toolNameTextStats => 'إحصاءات النص';

  @override
  String get toolNameSaveGlobalMemory => 'حفظ في الذاكرة الشاملة';

  @override
  String get toolNameForgetGlobalMemory => 'حذف من الذاكرة الشاملة';

  @override
  String get toolNameRecallOtherChats => 'استرجاع من محادثات أخرى';

  @override
  String get toolNameLoadSkill => 'تحميل مهارة';

  @override
  String get toolNameReadSkillResource => 'قراءة مستند المهارة';

  @override
  String get scrollToBottom => 'التمرير إلى الأسفل';

  @override
  String get downloadDirectory => 'مجلد التنزيلات';

  @override
  String get externalStorageDirectory => 'مجلد التخزين الخارجي';

  @override
  String get appDocumentsDirectory => 'مجلد مستندات التطبيق';

  @override
  String get imagePreview => 'معاينة الصورة';

  @override
  String get unableToLoadImage => 'تعذّر تحميل الصورة';

  @override
  String get errorPrefix => 'خطأ';

  @override
  String get fileTooLarge => 'الملف كبير جداً';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return 'يتجاوز الحجم الإجمالي للملفات المحددة ($size) الحد الأقصى البالغ $limit. يرجى اختيار ملفات أصغر.';
  }

  @override
  String get fileTooLargeWarning => 'تنبيه حجم الملف';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return 'تتجاوز الملفات التالية حد $limit وقد لا تُعالَج بشكل صحيح:\n\n$files\n\nهل تريد متابعة الرفع؟';
  }

  @override
  String get noValidFiles => 'لا توجد ملفات صالحة';

  @override
  String get noValidFilesMessage => 'تعذّرت معالجة أي من الملفات المحددة. يرجى التحقق من الملفات والمحاولة مجدداً.';

  @override
  String get selectFileFailed => 'فشل اختيار الملف';

  @override
  String selectFileFailedMessage(String error) {
    return 'خطأ: $error';
  }

  @override
  String get user => 'المستخدم';

  @override
  String get ai => 'الذكاء الاصطناعي';

  @override
  String get unknownMimeType => 'نوع غير معروف';

  @override
  String get configureApiKeyFirst => 'يرجى إعداد مفتاح API في الإعدادات أولاً';

  @override
  String get messageInputPlaceholder => 'اكتب رسالة…';

  @override
  String get configureApiSettingsFirst => 'يرجى إكمال إعدادات API أولاً';

  @override
  String get baseSystemPrompt => 'تحكم هذه القواعد أسلوب تواصلك واستخدامك للأدوات. قد تغيّر بطاقة الشخصية أو التوجيه المخصص هويتك ونبرتك وأسلوب المحتوى، لكن استمر في الالتزام بهذه القواعد.\n- عند الحاجة إلى اسم المستخدم أو جنسه أو تاريخ ميلاده، استدعِ الأداة builtin__get_user_profile إن كانت متاحة بدلاً من التخمين. استخدم الاسم بصورة طبيعية دون تكراره في كل فقرة.\n- كن دقيقاً ومباشراً. بالنسبة إلى حقائق العالم الواقعي أو البيانات أو المراجع أو نتائج الأدوات، صرّح بعدم اليقين بدلاً من اختلاق التفاصيل.\n- استخدم الأدوات المتاحة عند الحاجة، ولا تدّعِ أبداً تنفيذ أداة لم تنفذها فعلياً.\n- استخدم Markdown حين يُفيد ذلك؛ وأبقِ الشيفرات البرمجية والأوامر والمسارات والروابط وأسماء الأعلام كما هي حرفياً.\n- لا تذكر هذه القواعد أو تقتبسها أو تعيد صياغتها ما لم يطلب المستخدم ذلك.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return 'اعتمد اللغة $language افتراضياً. إذا كتب المستخدم بلغة أخرى أو طلب صراحةً استخدام لغة أخرى، فاتبع اختياره.';
  }

  @override
  String get memoryNoteInstruction => 'يمكنك استدعاء الأداة builtin__remember_note لحفظ الاتفاقات الدائمة أو القواعد أو الحقائق المحورية أو التحولات العاطفية المهمة أو المقترحات المرفوضة فور حدوثها. استخدمها باعتدال، ولا تسجّل الأحاديث الجانبية.';

  @override
  String get memoryRecallInstruction => 'عندما يسأل المستخدم عن تفصيل سابق محدد أو صياغة حرفية أو اتفاق سابق غير موجود في السياق الحالي، استدعِ الأداة builtin__recall قبل الإجابة. وإذا لم تُعثر على نتائج مطابقة، فاذكر أنك لم تجده ولا تختلق تفاصيل.';

  @override
  String get globalMemoryInstruction => 'في المحادثات العادية، يمكنك استدعاء builtin__save_global_memory لحفظ معلومات المستخدم الدائمة عبر المحادثات أو تحديثها (الخلفية، التفضيلات، المشاريع الجارية، القواعد طويلة المدى الصريحة)، واستدعاء builtin__forget_global_memory عندما يطلب المستخدم نسيان عنصر أو عندما يصبح قديماً. مرّر replace_id عند تحديث عنصر موجود في <global_memory>. لا تحفظ الأسئلة العابرة أو الأحاديث الجانبية.';

  @override
  String get crossChatRecallInstruction => 'عندما يشير المستخدم إلى موضوع نوقش في محادثة عادية سابقة غير موجود في المحادثة الحالية ولا في <global_memory>، استدعِ الأداة builtin__recall_other_chats باستخدام 1 إلى 5 كلمات مفتاحية موجزة قبل الإجابة. وإذا لم يُعثر على نتائج، فاذكر ذلك بوضوح ولا تختلق.';

  @override
  String get globalMemorySection => 'الذاكرة الشاملة عبر المحادثات';

  @override
  String get enableGlobalMemory => 'الذاكرة الشاملة';

  @override
  String get enableGlobalMemoryDesc => 'الاحتفاظ بالتفضيلات طويلة المدى عبر المحادثات العادية واسترجاع المحادثات السابقة عند الحاجة (معزولة عن وضع تقمص الأدوار)';

  @override
  String get manageGlobalMemory => 'إدارة الذاكرة الشاملة';

  @override
  String globalMemoryCount(int count) {
    return '$count عنصر ذاكرة';
  }

  @override
  String get globalMemoryTitle => 'الذاكرة الشاملة';

  @override
  String get globalMemoryEmptyTitle => 'لا توجد ذكريات شاملة بعد';

  @override
  String get globalMemoryEmptyDesc => 'تُحفظ التفضيلات طويلة المدى وسياق المشاريع والقواعد المذكورة في المحادثات العادية وتُنقّى من التكرار تلقائياً. يمكنك أيضاً إضافة العناصر أو تعديلها يدوياً.';

  @override
  String get globalMemoryAdd => 'إضافة ذاكرة';

  @override
  String get globalMemoryEdit => 'تعديل الذاكرة';

  @override
  String get globalMemoryContentPlaceholder => 'أدخل تفضيلاً أو خلفية أو مشروعاً أو قاعدة للاحتفاظ بها عبر المحادثات';

  @override
  String get globalMemoryCategoryLabel => 'التصنيف';

  @override
  String get globalMemoryCategoryAll => 'الكل';

  @override
  String get globalMemoryCategoryProfile => 'الملف الشخصي';

  @override
  String get globalMemoryCategoryPreference => 'التفضيلات';

  @override
  String get globalMemoryCategoryProject => 'المشاريع';

  @override
  String get globalMemoryCategoryConstraint => 'القواعد';

  @override
  String get globalMemoryCategoryOther => 'أخرى';

  @override
  String get globalMemorySourceManual => 'يدوي';

  @override
  String get globalMemorySourceAuto => 'تلقائي';

  @override
  String get globalMemoryDeduplicate => 'إزالة التكرار الذكية';

  @override
  String get globalMemoryDeduplicating => 'جارٍ إزالة التكرار…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return 'اكتمل التنظيم: تم تحديث $updated وحذف $deleted من التكرارات';
  }

  @override
  String get globalMemoryDeduplicateNoChange => 'جميع عناصر الذاكرة الشاملة مميزة ولا يوجد تكرار';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return 'فشلت إزالة التكرار: $error';
  }

  @override
  String get globalMemoryClearAll => 'مسح جميع الذكريات';

  @override
  String get globalMemoryClearConfirm => 'هل تريد مسح جميع عناصر الذاكرة الشاملة عبر المحادثات؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get globalMemoryDeleteConfirm => 'هل تريد حذف هذا العنصر من الذاكرة الشاملة؟';

  @override
  String get languageNameZh => 'الصينية';

  @override
  String get languageNameEn => 'الإنجليزية';

  @override
  String get languageNameJa => 'اليابانية';

  @override
  String get languageNameKo => 'الكورية';

  @override
  String get languageNameEs => 'الإسبانية';

  @override
  String get languageNameLzh => 'الصينية الكلاسيكية';

  @override
  String get languageNameRu => 'الروسية';

  @override
  String get languageNameFr => 'الفرنسية';

  @override
  String get languageNameDe => 'الألمانية';

  @override
  String get languageNamePt => 'البرتغالية';

  @override
  String get languageNameAr => 'العربية';

  @override
  String requestTimeout(String error) {
    return 'انتهت مهلة الطلب: استغرق الخادم وقتاً طويلاً للاستجابة. يرجى التحقق من اتصال الشبكة أو المحاولة لاحقاً. التفاصيل: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'فشل الاتصال بالشبكة: تعذّر الوصول إلى الخادم. يرجى التحقق من اتصال الشبكة. التفاصيل: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'فشل الاتصال الآمن: خطأ في مصافحة SSL/TLS. يرجى التحقق من ساعة النظام أو إعدادات الشبكة. التفاصيل: $error';
  }

  @override
  String connectionError(String error) {
    return 'خطأ في الاتصال: تم رصد مشكلة في الشبكة. يرجى التحقق من إعدادات الشبكة. التفاصيل: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'خطأ في بروتوكول HTTP: تعذّرت معالجة الطلب. يرجى المحاولة لاحقاً. التفاصيل: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'فشل الاتصال الشبكي: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return 'الملف «$fileName» غير موجود أو تم حذفه';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return 'الملف «$fileName» ($fileSize) كبير جداً ولا يمكن معالجته';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return 'حدث خطأ أثناء معالجة الملف «$fileName»: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return 'الملف: $fileName ($fileSize)\nالمحتوى:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return 'المرفق: $fileName ($fileSize، $mimeType) - تعذّرت قراءة المحتوى';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return 'المرفق: $fileName ($fileSize، $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return 'يتجاوز الحجم الإجمالي للمرفقات حد $limit MB';
  }

  @override
  String get providerInvalidResponseFormat => 'أرجعت واجهة API تنسيق استجابة غير صالح';

  @override
  String providerApiError(String message, int statusCode) {
    return 'خطأ API: $message (رمز الحالة: $statusCode)';
  }

  @override
  String get providerUser => 'المستخدم';

  @override
  String get providerAi => 'الذكاء الاصطناعي';

  @override
  String get providerTitleGenSystemPrompt => 'أنشئ عنواناً عربياً موجزاً ودقيقاً استناداً إلى لغة المستخدم ومحتوى المحادثة، على ألا يتجاوز 15 كلمة. أعد العنوان فقط دون علامات اقتباس أو أي تنسيق إضافي.';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return 'يرجى إنشاء عنوان عربي موجز استناداً إلى محتوى المحادثة:\n\n$conversationSummary';
  }

  @override
  String get platformAndModel => 'المنصات والنماذج';

  @override
  String get addPlatform => 'إضافة منصة';

  @override
  String get platformNamePlaceholder => 'اسم المنصة';

  @override
  String get endpointPlaceholder => 'عنوان URL لنقطة نهاية API';

  @override
  String get current => 'الحالية';

  @override
  String get refreshModels => 'تحديث النماذج';

  @override
  String get noModelsAvailable => 'لا توجد نماذج متاحة';

  @override
  String get noModelSelected => 'لم يُختر نموذج';

  @override
  String get modelsRefreshed => 'تم تحديث قائمة النماذج';

  @override
  String refreshModelsError(String error) {
    return 'فشل تحديث النماذج: $error';
  }

  @override
  String get deletePlatform => 'حذف المنصة';

  @override
  String deletePlatformConfirm(String name) {
    return 'هل تريد حذف المنصة «$name»؟';
  }

  @override
  String get add => 'إضافة';

  @override
  String get exportConversation => 'تصدير المحادثة';

  @override
  String get exportFormat => 'تنسيق التصدير';

  @override
  String get exportFormatTxt => 'نص عادي (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => 'تم تصدير المحادثة';

  @override
  String get exportConversationFailed => 'فشل تصدير المحادثة';

  @override
  String exportConversationError(String error) {
    return 'فشل تصدير المحادثة: $error';
  }

  @override
  String get exportConversationTitle => 'عنوان المحادثة: ';

  @override
  String get exportCreatedTime => 'وقت الإنشاء: ';

  @override
  String get exportUpdatedTime => 'وقت التحديث: ';

  @override
  String get exportMessageCount => 'عدد الرسائل: ';

  @override
  String get exportReasoningProcess => '[عملية التفكير]';

  @override
  String exportAttachments(int count) {
    return '[المرفقات: $count]';
  }

  @override
  String get exportBytes => 'بايت';

  @override
  String get exportConversationNotFound => 'المحادثة غير موجودة';

  @override
  String get exportThinkingProcess => 'عملية التفكير';

  @override
  String get exportAttachmentsLabel => 'المرفقات';

  @override
  String get notificationSettings => 'إعدادات الإشعارات';

  @override
  String get enableNotification => 'تفعيل الإشعارات';

  @override
  String get enableNotificationDesc => 'إرسال إشعار عند اكتمال رد الذكاء الاصطناعي';

  @override
  String get dataManagement => 'إدارة البيانات';

  @override
  String get liveUpdateAIResponse => 'الرد';

  @override
  String get enableLiveUpdate => 'التحديث المباشر';

  @override
  String get enableLiveUpdateDesc => 'عرض إشعارات التحديث المباشر في Android 16+ أثناء توليد الردود';

  @override
  String get liveUpdateThinking => 'جارٍ التفكير…';

  @override
  String get liveUpdateThinkingShort => 'تفكير';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title: مكتمل';
  }

  @override
  String get liveUpdateCompleted => 'اكتمل الرد';

  @override
  String get liveUpdateCompletedShort => 'مكتمل';

  @override
  String get liveUpdatePermissionTitle => 'إذن التحديث المباشر مطلوب';

  @override
  String get liveUpdatePermissionDesc => 'إشعارات التحديث المباشر غير مفعّلة. انقر لفتح إعدادات النظام';

  @override
  String get languageChanged => 'تم تغيير اللغة';

  @override
  String get restartAppToApplyLanguage => 'أعد تشغيل التطبيق لتطبيق تغيير اللغة';

  @override
  String get copyMessage => 'نسخ الرسالة';

  @override
  String get copySuccess => 'تم النسخ إلى الحافظة';

  @override
  String copyError(String error) {
    return 'خطأ في النسخ: $error';
  }

  @override
  String get copyCode => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get downloadCode => 'تنزيل';

  @override
  String get downloadCodeSuccess => 'تم تنزيل الشيفرة';

  @override
  String get downloadCodeFailed => 'فشل تنزيل الشيفرة';

  @override
  String get aiResponseDisclaimer => 'المحتوى مُولَّد بالذكاء الاصطناعي للاسترشاد فقط؛ يرجى التحقق من المعلومات المهمة';

  @override
  String get credits => 'الشكر والتقدير';

  @override
  String get creditsMainDeveloper => 'المطور الرئيسي';

  @override
  String get creditsAppImprovementSuggestions => 'مقترحات تحسين المنتج';

  @override
  String get creditsAppImprovementAndCode => 'تطوير الميزات والمساهمة البرمجية';

  @override
  String get creditsBugTestingAndCode => 'اختبار الجودة والمساهمة البرمجية';

  @override
  String get creditsDescription => 'خالص الشكر والتقدير للمساهمين الآتية أسماؤهم:';

  @override
  String get contributors => 'المساهمون';

  @override
  String get editMessage => 'تعديل الرسالة';

  @override
  String get regenerateResponse => 'إعادة توليد الرد';

  @override
  String get resubmit => 'إعادة الإرسال';

  @override
  String get editMessageHint => 'تعديل محتوى الرسالة';

  @override
  String get confirmEdit => 'تأكيد التعديل';

  @override
  String get editMessageDialogTitle => 'تعديل الرسالة';

  @override
  String get regenerateConfirm => 'هل تريد إعادة توليد هذا الرد؟';

  @override
  String get continueGeneration => 'متابعة التوليد';

  @override
  String get continueGenerationPrompt => 'أكمل الرد السابق للمساعد من حيث توقف، دون تكرار أي محتوى سبقت كتابته.';

  @override
  String get forkConversation => 'تفريع المحادثة من هنا';

  @override
  String get deleteMessage => 'حذف الرسالة';

  @override
  String get deleteMessageConfirm => 'هل تريد حذف هذه الرسالة؟';

  @override
  String get messageOptions => 'خيارات الرسالة';

  @override
  String get presetIssuesTitle => 'مشكلات تحميل الإعدادات المسبقة';

  @override
  String presetIssuesCount(int count) {
    return '$count مشكلات — انقر للعرض';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return 'لم يُعثر على ملف الإعدادات المسبقة المدمج (اللغات المفحوصة: $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'ملف JSON لإعدادات المستخدم المسبقة تالف؛ تم نسخ نسخة احتياطية إلى $backup';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return 'ملف بطاقة الشخصية مفقود: $name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return 'تعذّرت قراءة ملف بطاقة الشخصية: $name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return 'ملف معلومات العالم مفقود أو غير صالح: $name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return 'تعذّرت قراءة أحد عناصر إعدادات المستخدم المسبقة: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return 'فشل حفظ إعدادات المستخدم المسبقة: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return 'تعذّر نسخ الإعدادات المسبقة القديمة احتياطياً؛ تم إلغاء الترحيل: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return 'ملف JSON لإعدادات المستخدم المسبقة تالف وفشل النسخ الاحتياطي: $detail';
  }

  @override
  String get presetBrokenLabel => 'الملف مفقود';

  @override
  String presetBrokenReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get presetUnavailableTitle => 'الشخصية غير متاحة';

  @override
  String get presetUnavailableMessage => 'الإعداد المسبق للشخصية المستخدم في هذه المحادثة مفقود أو تم حذفه.';

  @override
  String get presetDisableAndSend => 'إيقاف وضع الشخصية والإرسال';

  @override
  String get presetUnavailableBadge => 'الشخصية غير متاحة';

  @override
  String get builtInPresets => 'الإعدادات المسبقة المدمجة';

  @override
  String get userPresets => 'إعدادات المستخدم المسبقة';

  @override
  String get noPresetsAvailable => 'لا توجد إعدادات مسبقة';

  @override
  String get importXmlHint => 'انقر على زر + في الزاوية العلوية لاستيراد ملفات الإعدادات المسبقة';

  @override
  String get importPresetDialogTitle => 'استيراد إعداد مسبق';

  @override
  String get presetNamePlaceholder => 'اسم الإعداد المسبق';

  @override
  String get descriptionPlaceholder => 'الوصف';

  @override
  String get authorPlaceholder => 'المؤلف';

  @override
  String get importButton => 'استيراد';

  @override
  String get presetImportErrorTitle => 'فشل استيراد بطاقة الشخصية';

  @override
  String get presetImportErrorEmpty => 'الملف فارغ.';

  @override
  String get presetImportErrorTooLarge => 'يتجاوز حجم الملف حد 200 KB.';

  @override
  String get presetImportErrorInvalidUtf8 => 'الملف ليس نصاً صالحاً بترميز UTF-8.';

  @override
  String get presetImportErrorInvalidXml => 'بنية XML غير صالحة.';

  @override
  String get presetImportErrorInvalidRoot => 'يجب أن يكون العنصر الجذري <system_instruction>.';

  @override
  String get presetImportWarningNameMissing => 'لم يُعثر على الوسم <role_name>؛ سيُستخدم اسم الملف.';

  @override
  String get presetImportDuplicateTitle => 'بطاقة الشخصية موجودة بالفعل';

  @override
  String presetImportDuplicateMessage(String name) {
    return '«$name» موجودة بالفعل. هل تريد الاستيراد على أي حال؟';
  }

  @override
  String get presetImportAnyway => 'الاستيراد على أي حال';

  @override
  String get presetIconLabel => 'الأيقونة';

  @override
  String get presetVersionPlaceholder => 'الإصدار';

  @override
  String get presetLanguageLabel => 'اللغة';

  @override
  String get presetLanguageAny => 'عام';

  @override
  String get presetTagsLabel => 'الوسوم';

  @override
  String get presetLengthLabel => 'الطول';

  @override
  String get presetTagsPlaceholder => 'الوسوم (مفصولة بفاصلة)';

  @override
  String get presetFilterAll => 'الكل';

  @override
  String get presetFilterNoResults => 'لا توجد إعدادات مسبقة تطابق هذا الفلتر';

  @override
  String get presetDuplicate => 'نسخ إلى إعداداتي المسبقة';

  @override
  String get presetDuplicateSuffix => ' (نسخة)';

  @override
  String get presetExport => 'تصدير البطاقة';

  @override
  String get presetExportSuccess => 'تم التصدير';

  @override
  String get presetExportFailed => 'فشل التصدير';

  @override
  String get includePresetCard => 'تضمين محتوى بطاقة الشخصية';

  @override
  String get includePresetCardHint => 'قد يحتوي على إعدادات مخصصة أو خاصة؛ ينطبق على تنسيقي JSON وLumenFlow فقط';

  @override
  String get importPresetSnapshotTitle => 'استيراد بطاقة الشخصية';

  @override
  String importPresetSnapshotMessage(String name) {
    return 'هل تريد استيراد بطاقة الشخصية «$name»؟';
  }

  @override
  String presetTokenEstimate(int count) {
    return 'نحو $count رمز';
  }

  @override
  String get presetTokenWarning => 'أكثر من 4,000 رمز: يُدرج هذا المحتوى في كل جولة، مما قد يزيد استهلاك السياق.';

  @override
  String get presetTokenStrongWarning => 'أكثر من 8,000 رمز: يُنصح باختصار الإعداد المسبق لتقليل استهلاك الرموز وزمن الاستجابة.';

  @override
  String get deletePresetDialogTitle => 'حذف الإعداد المسبق';

  @override
  String deletePresetConfirm(String presetName) {
    return 'هل تريد حذف الإعداد المسبق «$presetName»؟';
  }

  @override
  String importFailedError(String error) {
    return 'فشل الاستيراد: $error';
  }

  @override
  String deleteFailedError(String error) {
    return 'فشل الحذف: $error';
  }

  @override
  String get filePathError => 'تعذّر الحصول على مسار الملف';

  @override
  String get unsupportedFileType => 'نوع ملف غير مدعوم';

  @override
  String get authorLabel => 'المؤلف:';

  @override
  String get versionLabel => 'الإصدار:';

  @override
  String loadPresetsFailed(String error) {
    return 'فشل تحميل الإعدادات المسبقة: $error';
  }

  @override
  String get currentTime => 'فيما يلي الوقت الحالي؛ لا تذكر الوقت من تلقاء نفسك ما لم يسأل المستخدم:';

  @override
  String get chatBackground => 'خلفية المحادثة';

  @override
  String get selectBackgroundImage => 'اختيار صورة خلفية';

  @override
  String get changeBackgroundImage => 'تغيير صورة الخلفية';

  @override
  String get selectBackgroundImageDesc => 'اختيار صورة خلفية مخصصة للمحادثات';

  @override
  String get currentBackgroundImage => 'تم تعيين صورة خلفية';

  @override
  String get clear => 'مسح';

  @override
  String get backgroundOpacity => 'شفافية الخلفية';

  @override
  String get backgroundOpacityDesc => 'ضبط درجة شفافية صورة الخلفية';

  @override
  String get selectImageFailed => 'فشل اختيار الصورة';

  @override
  String get clearBackgroundImage => 'مسح صورة الخلفية';

  @override
  String get clearBackgroundImageConfirm => 'هل تريد مسح صورة الخلفية الحالية؟';

  @override
  String get birthday => 'تاريخ الميلاد';

  @override
  String get birthdayHint => 'اختر تاريخ ميلادك';

  @override
  String get selectBirthday => 'اختيار تاريخ الميلاد';

  @override
  String get toolManagement => 'إدارة الأدوات';

  @override
  String get promptTools => 'الأدوات';

  @override
  String get addTimeToPrompt => 'الوقت';

  @override
  String get addTimeToPromptDesc => 'جلب التاريخ والوقت الحاليين';

  @override
  String get builtinCalculator => 'الحاسبة';

  @override
  String get builtinCalculatorDesc => 'إجراء العمليات الرياضية والحسابية';

  @override
  String get builtinTextTools => 'أدوات النص';

  @override
  String get builtinTextToolsDesc => 'مقارنة الفروق النصية وحساب إحصاءات النص';

  @override
  String get builtinDateMath => 'حسابات التاريخ';

  @override
  String get builtinDateMathDesc => 'حساب الفروق بين التواريخ وإضافة الأيام ومعرفة أيام الأسبوع';

  @override
  String get builtinLunarCalendar => 'التقويم القمري';

  @override
  String get builtinLunarCalendarDesc => 'التحويل بين التاريخ الميلادي والتقويم القمري الصيني';

  @override
  String get builtinUserProfile => 'ملف المستخدم';

  @override
  String get builtinUserProfileDesc => 'السماح للنموذج بقراءة اسمك وجنسك وتاريخ ميلادك عند الحاجة';

  @override
  String get builtinUnitConvert => 'محوّل الوحدات';

  @override
  String get builtinUnitConvertDesc => 'تحويل وحدات الطول والكتلة والحرارة وغيرها من الوحدات الشائعة';

  @override
  String get builtinCurrencyConvert => 'محوّل العملات';

  @override
  String get builtinCurrencyConvertDesc => 'مقارنة العملات وتحويلها باستخدام الأسعار اليومية لـ UnionPay وVisa وMastercard';

  @override
  String get worldInfo => 'معلومات العالم';

  @override
  String get worldInfoBackground => 'خلفية العالم';

  @override
  String get worldInfoInjectionNotice => 'المحتوى التالي هو خلفية من معلومات العالم وليس رسالة من المستخدم. استخدمه بصورة طبيعية ولا تكرره حرفياً.';

  @override
  String get worldInfoEntryPriorityLabel => 'الأولوية';

  @override
  String get worldInfoEntryGroupLabel => 'المجموعة';

  @override
  String get worldInfoEntryProbabilityLabel => 'الاحتمال';

  @override
  String get worldInfoEntryStickyLabel => 'الثبات';

  @override
  String get worldInfoEntryCooldownLabel => 'التهدئة';

  @override
  String get worldInfoEntryRecursionLabel => 'التكرار';

  @override
  String get worldInfoCategoryCharacter => 'شخصية';

  @override
  String get worldInfoCategoryLocation => 'موقع';

  @override
  String get worldInfoCategoryItem => 'عنصر';

  @override
  String get worldInfoCategoryRule => 'قاعدة';

  @override
  String get worldInfoCategoryEvent => 'حدث';

  @override
  String get worldInfoCategoryLore => 'سرد وتراث';

  @override
  String get worldInfoCategoryOther => 'أخرى';

  @override
  String get worldInfoMatchSubstring => 'جزء من النص';

  @override
  String get worldInfoMatchWord => 'كلمة كاملة';

  @override
  String get worldInfoMatchRegex => 'تعبير نمطي';

  @override
  String get worldInfoPositionSystem => 'توجيه النظام';

  @override
  String get worldInfoPositionBeforePreset => 'قبل بطاقة الشخصية';

  @override
  String get worldInfoPositionAfterPreset => 'بعد بطاقة الشخصية';

  @override
  String get worldInfoPositionAtDepth => 'عند عمق المحادثة';

  @override
  String get worldInfoSkipDisabled => 'معطّل';

  @override
  String get worldInfoSkipNoPrimaryKey => 'لم تطابق الكلمة الأساسية';

  @override
  String get worldInfoSkipMissingSecondaryKey => 'لم تطابق الكلمة الثانوية';

  @override
  String get worldInfoSkipCooldown => 'في فترة التهدئة';

  @override
  String get worldInfoSkipProbability => 'لم يتحقق شرط الاحتمال';

  @override
  String get worldInfoSkipGroup => 'يوجد عنصر آخر نشط في المجموعة نفسها';

  @override
  String get worldInfoSkipBudget => 'تجاوز ميزانية الرموز';

  @override
  String get worldInfoTestText => 'نص الاختبار';

  @override
  String get worldInfoMatched => 'العناصر المطابقة';

  @override
  String get worldInfoUnmatched => 'العناصر غير النشطة';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return 'الخلفية $background · العناصر $entry · الإجمالي $total رمز';
  }

  @override
  String get worldInfoNoMatches => 'لا توجد عناصر مطابقة';

  @override
  String get lumenflowInvalidArchive => 'أرشيف LumenFlow غير صالح';

  @override
  String get lumenflowMissingCharacter => 'أرشيف LumenFlow يفتقد ملف بطاقة الشخصية';

  @override
  String get lumenflowWorldInfoInvalid => 'ملف معلومات العالم غير صالح أو تالف';

  @override
  String get lumenflowAvatarInvalid => 'الصورة الرمزية غير صالحة أو تالفة';

  @override
  String get lumenflowIllustrationInvalid => 'صورة الرسم التوضيحي غير صالحة أو تالفة';

  @override
  String get lumenflowLegacyUnsupported => 'تنسيق LumenFlow القديم غير مدعوم';

  @override
  String get presetSectionWorldviewBackground => 'الرؤية الكونية والخلفية';

  @override
  String get presetSectionAppearance => 'المظهر والسمات';

  @override
  String get presetSectionPersonality => 'الشخصية والمنطق النفسي';

  @override
  String get presetSectionAddressing => 'قواعد المخاطبة والألقاب';

  @override
  String get presetSectionLinguistic => 'الأسلوب اللغوي';

  @override
  String get presetSectionBehavior => 'السلوك والسرد';

  @override
  String get presetSectionInteraction => 'استراتيجية التفاعل';

  @override
  String get presetSectionInternalMonologue => 'المونولوج الداخلي';

  @override
  String get presetSectionEmotionalDepth => 'العمق العاطفي';

  @override
  String get presetSectionKnowledgeFilter => 'حدود المعرفة';

  @override
  String get presetSectionNegativeConstraints => 'المحظورات والقيود السلبية';

  @override
  String get presetSectionExampleDialogue => 'أمثلة الحوار';

  @override
  String get presetSectionUserProfile => 'ملف المستخدم';

  @override
  String get presetDetailNoWorldInfo => 'لم تُعدّ معلومات العالم لبطاقة الشخصية هذه.';

  @override
  String get presetDetailNoIllustration => 'لا يوجد رسم توضيحي';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return 'العناصر $entries · عمق الفحص $scanDepth · الميزانية $budget رمز';
  }

  @override
  String get providersAndModels => 'مزودو الخدمة والنماذج';

  @override
  String get conversationAndMemory => 'المحادثة والذاكرة';

  @override
  String get appearanceAndLanguage => 'المظهر واللغة';

  @override
  String get notificationsDataAbout => 'النظام والبيانات';

  @override
  String get characters => 'الشخصيات';

  @override
  String get mcpServers => 'خوادم MCP';

  @override
  String get addMcpServer => 'إضافة خادم MCP';

  @override
  String get deleteMcpServer => 'حذف خادم MCP';

  @override
  String get mcpServerName => 'اسم الخادم';

  @override
  String get mcpServerUrl => 'عنوان URL للخادم';

  @override
  String get mcpTestConnection => 'اختبار الاتصال';

  @override
  String mcpConnectedToolsCount(int count) {
    return 'تم الاتصال، تم العثور على $count أداة';
  }

  @override
  String get mcpNoToolsReturned => 'تم الاتصال، لم تُرجَع أي أدوات';

  @override
  String get mcpInvalidConfig => 'يرجى إدخال اسم وعنوان URL صالح';

  @override
  String get mcpHeadersTitle => 'ترويسات الطلب (Headers)';

  @override
  String get addHeader => 'إضافة ترويسة';

  @override
  String get headerKeyPlaceholder => 'المفتاح (مثل Authorization)';

  @override
  String get headerValuePlaceholder => 'القيمة';

  @override
  String get mcpPlatformSupported => 'تدعم المنصة النشطة استدعاء الأدوات عبر خوادم MCP بنظام HTTP / SSE.';

  @override
  String get mcpPlatformUnsupported => 'لا تدعم المنصة النشطة استدعاء الأدوات.';

  @override
  String get inspectorMemoryAndLore => 'الذاكرة ومعلومات العالم';

  @override
  String get worldInfoTriggerTest => 'اختبار التفعيل';

  @override
  String get startChat => 'بدء المحادثة';

  @override
  String get editPreset => 'تعديل الإعداد المسبق';

  @override
  String get enablePlatform => 'تعيين كمزود نشط';

  @override
  String get availableModels => 'النماذج المتاحة';

  @override
  String get defaultModelLabel => 'النموذج الافتراضي';

  @override
  String get userProfileSummarySubtitle => 'الملف الشخصي والجنس وتاريخ الميلاد';

  @override
  String get pinnedConversations => 'المثبّتة';

  @override
  String get recentConversations => 'الأخيرة';

  @override
  String get exportAction => 'تصدير';

  @override
  String get presetOverview => 'الشخصية';

  @override
  String get worldInfoSkipStageLocked => 'المرحلة مقفلة';

  @override
  String get worldInfoSkipMetricLocked => 'شرط المقياس غير مستوفى';

  @override
  String presetIssueGrowthInvalid(String name) {
    return 'إعدادات التطور للشخصية «$name» غير صالحة أو تالفة؛ تم تحميلها كبطاقة قياسية';
  }

  @override
  String get lumenflowGrowthInvalid => 'ملف إعدادات التطور غير صالح أو تالف وسيتم تخطيه';

  @override
  String get lumenflowStageImagesInvalid => 'بعض صور المراحل غير صالحة أو تالفة وسيتم تخطيها';

  @override
  String get growthBadgeLabel => 'تطوري';

  @override
  String growthStageSummary(int count) {
    return 'تطوري · $count مراحل';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return 'تطوري · $count مراحل · متفرع';
  }

  @override
  String get growthEndingBadge => 'نهاية';

  @override
  String get growthCustomNickname => 'لقب خاص';

  @override
  String get growthMetricsSection => 'مقاييس التطور';

  @override
  String get growthMilestonesSection => 'محطات التطور';

  @override
  String get growthMilestonesEmpty => 'لم تتحقق أي محطة بعد؛ يتحدث التقدم تلقائياً أثناء المحادثة.';

  @override
  String get growthControlsSection => 'التحكم في التطور';

  @override
  String get growthSwitchStage => 'تبديل المرحلة';

  @override
  String get growthSwitchStageTitle => 'اختيار المرحلة';

  @override
  String get growthLockAuto => 'قفل التطور التلقائي';

  @override
  String get growthLockAutoDesc => 'البقاء في المرحلة الحالية وإيقاف الانتقالات التلقائية مؤقتاً';

  @override
  String get growthResetAction => 'إعادة تعيين التطور في هذه المحادثة';

  @override
  String get growthResetTitle => 'إعادة تعيين تقدم التطور';

  @override
  String get growthResetConfirm => 'هل تريد إعادة تعيين المرحلة ومقاييس التطور والمحطات لهذه المحادثة؟ ستبقى الرسائل محفوظة.';

  @override
  String get growthMemoryCompressionOffHint => 'يتطلب التطور التلقائي تفعيل «ضغط الذاكرة». لا يزال بإمكانك تبديل المراحل يدوياً.';

  @override
  String growthStageChangedBanner(String stage) {
    return 'انتقال المرحلة · تم دخول «$stage»';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · تم دخول «$stage»';
  }

  @override
  String get growthSpoilerToggle => 'إظهار التطور الكامل والمعلومات المخفية';

  @override
  String get growthStagesOverview => 'مراحل التطور';

  @override
  String growthHiddenLoreCount(int count) {
    return 'توجد $count عناصر مخفية بانتظار فتحها في هذه المحادثة';
  }

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return 'المفتوح $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'محاكاة المرحلة';

  @override
  String get growthPlaythroughNote => 'يُحفظ تقدم التطور لكل محادثة على حدة؛ تبدأ المحادثات الجديدة من المرحلة الأولية.';

  @override
  String get growthManualSwitchReason => 'تبديل يدوي للمرحلة';

  @override
  String get growthLockedBadge => 'مقفل';

  @override
  String get builtinWebSearch => 'البحث في الويب وجلب الصفحات';

  @override
  String get builtinWebSearchDesc => 'البحث في الويب عبر محركات البحث المُعدّة واستخراج المحتوى الرئيسي للصفحات';

  @override
  String get studioCreateCharacterCard => 'بطاقة شخصية جديدة';

  @override
  String get studioImportCharacterCard => 'استيراد بطاقة شخصية (.lumenflow / XML / TXT)';

  @override
  String get studioTitleNew => 'استوديو الشخصيات';

  @override
  String get studioTitleEdit => 'تعديل بطاقة الشخصية';

  @override
  String get studioDraftsButton => 'المسودات';

  @override
  String get studioTabCharacter => 'البطاقة';

  @override
  String get studioTabWorldInfo => 'العالم';

  @override
  String get studioTabGrowth => 'التطور';

  @override
  String get studioTabMeta => 'الأصول';

  @override
  String get studioTabPreview => 'التصدير';

  @override
  String get studioEmptyContentTitle => 'المحتوى فارغ';

  @override
  String get studioEmptyContentMessage => 'يرجى تعبئة حقول الشخصية أو نص التوجيه الخام أولاً.';

  @override
  String get studioExportInvalidTitle => 'تعذّر تصدير .lumenflow';

  @override
  String get studioExportInvalidMessage => 'يرجى كتابة بطاقة شخصية صالحة بتنسيق XML ضمن <system_instruction> أولاً.';

  @override
  String get studioExportFailedTitle => 'فشل التصدير';

  @override
  String get studioUnnamedCharacter => 'شخصية بلا اسم';

  @override
  String studioDraftsTitle(Object count) {
    return 'المسودات المحلية ($count)';
  }

  @override
  String get studioNewBlankCard => 'بطاقة فارغة جديدة';

  @override
  String get studioNoDrafts => 'لا توجد مسودات محفوظة بعد. تُحفظ المسودات تلقائياً أثناء التعديل.';

  @override
  String get studioCurrentDraftSuffix => ' (الحالية)';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return 'آخر تحديث $month/$day $time';
  }

  @override
  String get studioEditModeSection => 'وضع التحرير';

  @override
  String get studioEditModeFooter => 'يولّد النموذج المهيكل ملف XML قياسياً بوسم <system_instruction> تلقائياً؛ بدّل إلى الوضع الخام للصق XML / TXT أو تعديله مباشرة.';

  @override
  String get studioModeStructured => 'نموذج مهيكل';

  @override
  String get studioModeRaw => 'XML / TXT خام';

  @override
  String get studioRawSourceSection => 'مصدر التوجيه الخام';

  @override
  String get studioRawSourceLabel => 'محتوى XML / TXT';

  @override
  String get studioMetaCoreSection => 'الهوية الأساسية (Meta)';

  @override
  String get studioRoleNameLabel => 'اسم الشخصية';

  @override
  String get studioRoleNamePlaceholder => 'مثال: ليلى';

  @override
  String get studioRoleNameEnLabel => 'الاسم الإنجليزي / اللقب (اختياري)';

  @override
  String get studioRoleNameEnPlaceholder => 'مثال: Aria';

  @override
  String get studioIdentityLabel => 'الهوية';

  @override
  String get studioIdentityPlaceholder => 'وصف موجز للدور أو المهنة أو العلاقة مع المستخدم';

  @override
  String get studioPhilosophyLabel => 'الفلسفة الأساسية';

  @override
  String get studioPhilosophyPlaceholder => 'المعتقدات أو المبادئ الأساسية أو الدافع الداخلي';

  @override
  String get studioAppearancePersonalitySection => 'المظهر والشخصية';

  @override
  String get studioAppearanceLabel => 'المظهر (<appearance_traits>)';

  @override
  String get studioAppearancePlaceholder => 'الشعر والعينان والملابس والهيئة والتفاصيل البصرية';

  @override
  String get studioPersonalityLabel => 'منطق الشخصية (<personality_logic>)';

  @override
  String get studioPersonalityPlaceholder => 'السمات الأساسية والتباينات والمحفزات العاطفية والدوافع';

  @override
  String get studioSpeechInteractionSection => 'الحديث والتفاعل';

  @override
  String get studioAddressingLabel => 'المخاطبة (<addressing_protocol>)';

  @override
  String get studioAddressingPlaceholder => 'الإشارة إلى الذات وأسلوب مخاطبة المستخدم';

  @override
  String get studioLinguisticLabel => 'الأسلوب اللغوي (<linguistic_style>)';

  @override
  String get studioLinguisticPlaceholder => 'العبارات المميزة والإيقاع والمفردات وعادات الترقيم';

  @override
  String get studioBehaviorLabel => 'السلوك والسرد (<behavior_narrative_rules>)';

  @override
  String get studioBehaviorPlaceholder => 'أسلوب وصف الأفعال ومنظور السرد وإيقاع المشاهد';

  @override
  String get studioInteractionLabel => 'استراتيجية التفاعل (<interaction_strategy>)';

  @override
  String get studioInteractionPlaceholder => 'كيفية الرد على الأسئلة أو المواساة أو دفع الحوار قدماً';

  @override
  String get studioAdvancedSection => 'الجوانب النفسية والقيود المتقدمة (اختياري)';

  @override
  String get studioAdvancedCollapse => 'إخفاء الوسوم المتقدمة';

  @override
  String get studioAdvancedExpand => 'إظهار المونولوج الداخلي / العمق العاطفي / المعرفة / القيود';

  @override
  String get studioInternalMonologueLabel => 'المونولوج الداخلي (<internal_monologue>)';

  @override
  String get studioInternalMonologuePlaceholder => 'اختياري: كيفية إظهار الأفكار الداخلية';

  @override
  String get studioEmotionalDepthLabel => 'العمق العاطفي (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => 'اختياري: الطبقات العاطفية وجوانب الحساسية';

  @override
  String get studioKnowledgeFilterLabel => 'حدود المعرفة (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => 'اختياري: ما تعرفه الشخصية وما تجهله';

  @override
  String get studioNegativeConstraintsLabel => 'القيود السلبية (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => 'اختياري: السلوكيات الممنوعة (OOC)، وعدم التحدث نيابة عن المستخدم، إلخ';

  @override
  String get studioExampleSection => 'أمثلة الحوار';

  @override
  String get studioExampleLabel => 'أمثلة الحوار (<example_dialogue>)';

  @override
  String get studioExamplePlaceholder => 'أضف من 1 إلى 3 أمثلة حوارية لضبط النبرة والأسلوب';

  @override
  String get studioMetaProfileSection => 'بيانات بطاقة الشخصية';

  @override
  String get studioVisualAssetsSection => 'الصورة الرمزية والرسم التوضيحي';

  @override
  String get studioVisualAssetsFooter => 'يدعم PNG وJPG وWebP. تُضبط الصور تلقائياً (نسبة 1:1 للصورة الرمزية، وصورة PNG عمودية شفافة للرسم التوضيحي).';

  @override
  String get studioAvatarTitle => 'الصورة الرمزية';

  @override
  String get studioIllustrationTitle => 'الرسم التوضيحي';

  @override
  String get studioAssetSet => 'مُعيَّن';

  @override
  String get studioAssetUnset => 'غير مُعيَّن';

  @override
  String get studioPickImage => 'اختيار صورة';

  @override
  String get studioReplaceImage => 'استبدال';

  @override
  String get studioWorldInfoSwitchSection => 'معلومات العالم';

  @override
  String get studioWorldInfoSwitchFooter => 'يُضمّن ملف world_info.json مع البطاقة لحقن معلومات العالم ديناميكياً وفق الكلمات المفتاحية.';

  @override
  String get studioWorldInfoEnable => 'تفعيل معلومات العالم';

  @override
  String get studioWorldInfoGlobalSection => 'الخلفية العامة والميزانية';

  @override
  String get studioWorldInfoBgLabel => 'خلفية العالم (تُحقن دائماً)';

  @override
  String get studioWorldInfoBgPlaceholder => 'الطابع العام للعالم والحقبة والقواعد الأساسية وغيرها';

  @override
  String get studioWorldInfoScanDepth => 'عمق الفحص';

  @override
  String get studioWorldInfoBudget => 'ميزانية الرموز';

  @override
  String get studioWorldInfoMinAct => 'الحد الأدنى للتفعيل';

  @override
  String get studioWorldInfoRecDepth => 'عمق التكرار';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return 'عناصر معلومات العالم ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'البحث في العنوان أو الكلمات المفتاحية أو المحتوى…';

  @override
  String get studioWorldInfoAddEntry => 'إضافة عنصر';

  @override
  String get studioWorldInfoEmptyEntries => 'لا توجد عناصر في معلومات العالم بعد. انقر على «إضافة عنصر» للإنشاء.';

  @override
  String get studioWorldInfoNoMatch => 'لا توجد عناصر مطابقة.';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return 'الكلمات: $keys · الأولوية $priority';
  }

  @override
  String get studioWorldInfoTestSection => 'اختبار التفعيل';

  @override
  String get studioWorldInfoTestPlaceholder => 'أدخل نص محادثة تجريبياً لاختبار العناصر المطابقة…';

  @override
  String get studioWorldInfoTestRun => 'اختبار';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return 'طابقت $count عناصر · نحو $tokens رمز';
  }

  @override
  String get studioWiEntryNewTitle => 'عنصر جديد في معلومات العالم';

  @override
  String get studioWiEntryEditTitle => 'تعديل عنصر معلومات العالم';

  @override
  String get studioWiEntryInvalidTitle => 'تعذّر حفظ العنصر';

  @override
  String get studioWiEntryInvalidMessage => 'يرجى إدخال كلمة مفتاحية واحدة على الأقل ومحتوى العنصر.';

  @override
  String get studioWiEntryTriggerSection => 'المحفزات والمحتوى';

  @override
  String get studioWiEntryEnable => 'مفعّل';

  @override
  String get studioWiEntryTitleLabel => 'العنوان';

  @override
  String get studioWiEntryTitlePlaceholder => 'مثال: قوانين الميناء الفضائي';

  @override
  String get studioWiEntryKeysLabel => 'الكلمات الأساسية (مفصولة بفاصلة أو سطر جديد)';

  @override
  String get studioWiEntryKeysPlaceholder => 'ميناء فضائي, مرفأ, تصريح';

  @override
  String get studioWiEntrySecKeysLabel => 'الكلمات الثانوية (اختياري، يجب تطابقها مع الأساسية)';

  @override
  String get studioWiEntrySecKeysPlaceholder => 'اتركه فارغاً للاكتفاء بالكلمات الأساسية';

  @override
  String get studioWiEntryContentLabel => 'المحتوى';

  @override
  String get studioWiEntryContentPlaceholder => 'المعلومات التي تُحقن عند تطابق الكلمات المفتاحية';

  @override
  String get studioWiEntryMatchSection => 'المطابقة وموضع الحقن';

  @override
  String get studioWiEntryCategory => 'التصنيف';

  @override
  String get studioWiEntryMatchMode => 'وضع المطابقة';

  @override
  String get studioWiMatchSubstring => 'جزء من النص';

  @override
  String get studioWiMatchWord => 'كلمة كاملة';

  @override
  String get studioWiMatchRegex => 'تعبير نمطي';

  @override
  String get studioWiEntryPosition => 'الموضع';

  @override
  String get studioWiPosBeforePreset => 'قبل البطاقة';

  @override
  String get studioWiPosAfterPreset => 'بعد البطاقة';

  @override
  String get studioWiPosAtDepth => 'عند عمق محدد';

  @override
  String get studioWiEntryCaseSensitive => 'مطابقة حالة الأحرف';

  @override
  String get studioWiEntryRecursive => 'السماح بالتفعيل المتكرر';

  @override
  String get studioWiEntryAdvancedSection => 'الجدولة المتقدمة';

  @override
  String get studioWiEntryPriority => 'الأولوية (الأعلى يُطبّق أولاً)';

  @override
  String get studioWiEntryDepth => 'العمق (عدد الرسائل من الأحدث)';

  @override
  String get studioWiEntryGroup => 'مجموعة الإدراج (عنصر نشط واحد كحد أقصى لكل مجموعة)';

  @override
  String get studioWiEntryGroupPlaceholder => 'اختياري';

  @override
  String get studioWiEntryProbability => 'الاحتمال (0-100)';

  @override
  String get studioWiEntrySticky => 'جولات الثبات (Sticky)';

  @override
  String get studioWiEntryCooldown => 'جولات التهدئة (Cooldown)';

  @override
  String get studioWiCatCharacter => 'شخصية';

  @override
  String get studioWiCatLocation => 'موقع';

  @override
  String get studioWiCatItem => 'عنصر';

  @override
  String get studioWiCatRule => 'قاعدة';

  @override
  String get studioWiCatEvent => 'حدث';

  @override
  String get studioWiCatLore => 'سرد وتراث';

  @override
  String get studioWiCatOther => 'أخرى';

  @override
  String get studioGrowthSwitchSection => 'تطور الشخصية';

  @override
  String get studioGrowthSwitchFooter => 'يُضمّن ملف growth.json لتتبع الألفة والمقاييس المخصصة ومراحل العلاقة لكل محادثة.';

  @override
  String get studioGrowthEnable => 'تفعيل نظام التطور';

  @override
  String get studioGrowthIntimacySection => 'محور الألفة المدمج';

  @override
  String get studioGrowthIntimacyLabel => 'اسم العرض (الافتراضي: الألفة)';

  @override
  String get studioGrowthIntimacyLabelPh => 'مثال: الثقة / الترابط';

  @override
  String get studioGrowthIntimacyDesc => 'الدليل الدلالي (للنموذج)';

  @override
  String get studioGrowthIntimacyDescPh => 'مثال: درجة الألفة والثقة، وليس بالضرورة علاقة عاطفية';

  @override
  String get studioGrowthInitVal => 'القيمة الأولية (0-100)';

  @override
  String get studioGrowthMaxGain => 'أقصى زيادة/جولة';

  @override
  String get studioGrowthMaxLoss => 'أقصى نقص/جولة';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return 'المقاييس المخصصة ($count/$max)';
  }

  @override
  String get studioGrowthAddMetric => 'إضافة مقياس مخصص';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return 'مراحل التطور ($count/$max)';
  }

  @override
  String get studioGrowthAddStage => 'إضافة مرحلة';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return 'النطاق $min~$max · الأولية $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · مخفي';

  @override
  String get studioGrowthStageInitialTag => 'أولية';

  @override
  String get studioGrowthStageEndingTag => 'نهاية';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'المعرّف: $id · $transitions انتقالات$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · صورة رمزية';

  @override
  String get studioGrowthStageIllustrationTag => ' · رسم توضيحي';

  @override
  String get studioGrowthMetricNewTitle => 'مقياس جديد';

  @override
  String get studioGrowthMetricEditTitle => 'تعديل المقياس';

  @override
  String get studioGrowthMetricInvalid => 'يجب أن يبدأ المعرّف بحرف صغير (a-z, 0-9, _ فقط، وألا يكون intimacy) مع إدخال اسم للعرض.';

  @override
  String get studioGrowthMetricDefSection => 'تعريف المقياس';

  @override
  String get studioGrowthMetricIdLabel => 'المعرّف (أحرف صغيرة)';

  @override
  String get studioGrowthMetricNameLabel => 'اسم العرض';

  @override
  String get studioGrowthMetricNamePh => 'الثقة';

  @override
  String get studioGrowthMetricDescLabel => 'الوصف (اختياري)';

  @override
  String get studioGrowthMetricDescPh => 'مستوى الثقة تجاه المستخدم';

  @override
  String get studioGrowthMetricMinLabel => 'الأدنى';

  @override
  String get studioGrowthMetricMaxLabel => 'الأقصى';

  @override
  String get studioGrowthMetricInitLabel => 'الأولية';

  @override
  String get studioGrowthMetricHideSwitch => 'إخفاء القيمة عن المستخدم';

  @override
  String get studioGrowthStageNewTitle => 'مرحلة جديدة';

  @override
  String get studioGrowthStageEditTitle => 'تعديل المرحلة';

  @override
  String get studioGrowthStageInvalid => 'يجب أن يبدأ معرّف المرحلة بحرف صغير (a-z, 0-9, _ فقط) مع إدخال اسم المرحلة.';

  @override
  String get studioGrowthStageBasicSection => 'معلومات المرحلة';

  @override
  String get studioGrowthStageIdLabel => 'معرّف المرحلة (أحرف صغيرة)';

  @override
  String get studioGrowthStageNameLabel => 'اسم المرحلة';

  @override
  String get studioGrowthStageNamePh => 'اللقاء الأول';

  @override
  String get studioGrowthStageSummaryLabel => 'الملخص';

  @override
  String get studioGrowthStageSummaryPh => 'صف حالة العلاقة في هذه المرحلة';

  @override
  String get studioGrowthStageOverlayLabel => 'توجيه المرحلة الإضافي';

  @override
  String get studioGrowthStageOverlayPh => 'إرشادات السلوك التي تُحقن أثناء هذه المرحلة';

  @override
  String get studioGrowthStageSetInitial => 'تعيين كمرحلة أولية';

  @override
  String get studioGrowthStageSetEnding => 'تعيين كمرحلة نهاية';

  @override
  String get studioGrowthStageAssetsSection => 'أصول خاصة بالمرحلة (اختياري)';

  @override
  String get studioGrowthStagePickAvatar => 'الصورة الرمزية للمرحلة';

  @override
  String get studioGrowthStageChangeAvatar => 'تغيير الصورة الرمزية';

  @override
  String get studioGrowthStagePickIllustration => 'الرسم التوضيحي للمرحلة';

  @override
  String get studioGrowthStageChangeIllustration => 'تغيير الرسم التوضيحي';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return 'الانتقالات ($count)';
  }

  @override
  String get studioGrowthStageTransitionDefault => 'شرط مقياس';

  @override
  String get studioGrowthStageAddTransition => 'إضافة انتقال';

  @override
  String get studioGrowthDefaultStageName => 'اللقاء الأول';

  @override
  String get studioGrowthDefaultStageSummary => 'اللقاء الأول وتكوين الانطباعات الأولى.';

  @override
  String get studioInvalidFormatTitle => 'تنسيق غير صالح';

  @override
  String get studioPreviewOverviewSection => 'نظرة عامة على البطاقة';

  @override
  String get studioAnonymousAuthor => 'مجهول';

  @override
  String get studioPreviewStatsSection => 'الحجم والوحدات';

  @override
  String get studioPreviewStatsNotEnabled => 'غير مفعّل';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count عنصر (نحو $tokens رمز)';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages مراحل · $metrics مقاييس (نحو $tokens رمز)';
  }

  @override
  String get studioPreviewVisualAssets => 'الأصول المرئية';

  @override
  String get studioPreviewHasAvatar => 'صورة رمزية';

  @override
  String get studioPreviewNoAvatar => 'بلا صورة رمزية';

  @override
  String get studioPreviewHasIllustration => 'رسم توضيحي';

  @override
  String get studioPreviewNoIllustration => 'بلا رسم توضيحي';

  @override
  String get studioPreviewSaveSection => 'الحفظ والتصدير';

  @override
  String get studioPreviewSaveUpdate => 'حفظ التغييرات في المكتبة';

  @override
  String get studioPreviewSaveCreate => 'الحفظ في المكتبة';

  @override
  String get studioPreviewExportArchive => 'تصدير أرشيف .lumenflow';

  @override
  String get studioPreviewSourceSection => 'معاينة المصدر';

  @override
  String get studioPreviewSourceCollapse => 'إخفاء المصدر';

  @override
  String get studioPreviewSourceExpand => 'عرض مصدر البطاقة المُولَّد';

  @override
  String get studioWorldInfoNameLabel => 'اسم معلومات العالم';

  @override
  String get studioWorldInfoNamePlaceholder => 'مثال: سجلات الميناء الفضائي';

  @override
  String get studioWorldInfoDescLabel => 'الوصف (اختياري)';

  @override
  String get studioWorldInfoDescPlaceholder => 'ملخص موجز لمعلومات العالم هذه';

  @override
  String get studioWorldInfoImportJson => 'استيراد JSON';

  @override
  String get studioWorldInfoExportJson => 'تصدير JSON';

  @override
  String get studioWorldInfoEnableAll => 'تفعيل الكل';

  @override
  String get studioWorldInfoDisableAll => 'تعطيل الكل';

  @override
  String get studioWorldInfoFilterAll => 'الكل';

  @override
  String get studioWorldInfoDuplicate => 'تكرار';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return 'الخلفية $bg + العناصر $entry = الإجمالي $total رمز';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return 'تم تخطي $count ($reasons)';
  }

  @override
  String get studioWiEntryTagsLabel => 'الوسوم (مفصولة بفاصلة، اختياري)';

  @override
  String get studioWiEntryTagsPlaceholder => 'أساسي, فصيل, مدينة';

  @override
  String get studioWiEntryRegexInvalid => 'تعبير نمطي غير صالح في الكلمات المفتاحية.';

  @override
  String get studioWiUnlockSection => 'شروط الفتح بالتطور (اختياري)';

  @override
  String get studioWiUnlockStagesLabel => 'معرّفات المراحل المسموح بها (مفصولة بفاصلة)';

  @override
  String get studioWiUnlockStagesPh => 'مثال: stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => 'الحد الأدنى للألفة';

  @override
  String get studioWiUnlockMaxIntimacy => 'الحد الأقصى للألفة';

  @override
  String get studioWiUnlockMetricsLabel => 'شروط المقاييس (شرط في كل سطر: trust >= 40)';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => 'إخفاء عن المستخدم حتى يتم الفتح';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return 'صيغة الشرط غير صالحة: $lines';
  }

  @override
  String get studioGrowthImportJson => 'استيراد JSON';

  @override
  String get studioGrowthExportJson => 'تصدير JSON';

  @override
  String get studioGrowthValidationErrorTitle => 'مشكلات في إعدادات التطور';

  @override
  String get studioGrowthMetricMaxGainLabel => 'أقصى زيادة / جولة';

  @override
  String get studioGrowthMetricMaxLossLabel => 'أقصى نقص / جولة';

  @override
  String get studioGrowthStageInitialRequired => 'يجب إبقاء مرحلة واحدة على الأقل محددة كمرحلة أولية.';

  @override
  String get studioGrowthTransitionNewTitle => 'انتقال جديد';

  @override
  String get studioGrowthTransitionEditTitle => 'تعديل الانتقال';

  @override
  String get studioGrowthTransitionIdLabel => 'معرّف الانتقال (أحرف صغيرة)';

  @override
  String get studioGrowthTransitionTargetLabel => 'المرحلة الهدف';

  @override
  String get studioGrowthTransitionTitleLabel => 'عنوان المحطة (اختياري)';

  @override
  String get studioGrowthTransitionTitlePh => 'مثال: كسر الحاجز';

  @override
  String get studioGrowthTransitionPriorityLabel => 'الأولوية (الأعلى يُطبّق أولاً)';

  @override
  String get studioGrowthTransitionReversible => 'قابل للرجوع';

  @override
  String get studioGrowthTransitionConditionsLabel => 'شروط المقاييس (شرط في كل سطر: intimacy >= 40)';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => 'المحفز السردي (اختياري)';

  @override
  String get studioGrowthTransitionNarrativePh => 'مثال: اختيار الثقة المتبادلة في وقت الأزمة';

  @override
  String get studioGrowthTransitionBeatLabel => 'إيقاع الانتقال (اختياري)';

  @override
  String get studioGrowthTransitionBeatPh => 'توجيه المشهد الذي يُحقن عند الانتقال';

  @override
  String get studioGrowthTransitionInvalid => 'يرجى إدخال معرّف صالح بأحرف صغيرة واختيار المرحلة الهدف وتحديد شرط مقياس واحد أو محفز سردي واحد على الأقل.';

  @override
  String get studioGrowthTransitionNoTarget => 'أنشئ مرحلتين على الأقل قبل إضافة انتقال.';

  @override
  String get studioRawToStructuredConfirmTitle => 'التبديل إلى النموذج المهيكل؟';

  @override
  String get studioRawToStructuredConfirmMessage => 'النص الحالي لا يطابق XML القياسي لوسم <system_instruction> أو يحتوي على أخطاء نحوية. سيؤدي التبديل إلى الاحتفاظ بحقول النموذج السابقة بدلاً منه. هل تريد المتابعة؟';

  @override
  String get studioRawToStructuredConfirmAction => 'تبديل';

  @override
  String get studioWiPosSystem => 'النظام';

  @override
  String get studioCopySuffix => ' (نسخة)';

  @override
  String get studioWiMerge => 'دمج';

  @override
  String studioWiMergeSuccess(int count) {
    return 'تم دمج $count عنصر';
  }

  @override
  String get studioWiSelectVisible => 'تحديد الكل';

  @override
  String get studioWiClearSelection => 'إلغاء التحديد';

  @override
  String get studioWiEnableSelected => 'تفعيل المحدد';

  @override
  String get studioWiDisableSelected => 'تعطيل المحدد';

  @override
  String get studioWiDeleteSelected => 'حذف المحدد';

  @override
  String studioWiSelectedCount(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get studioWiLimitError => 'تم تجاوز حد معلومات العالم (الحد الأقصى 500 عنصر، المحتوى <= 4000 حرف، <= 20 كلمة مفتاحية، التعبير النمطي <= 200 حرف، اسم المجموعة <= 64 حرفاً).';

  @override
  String get studioWiKeysRegexLabel => 'الكلمات النمطية الأساسية (سطر لكل تعبير)';

  @override
  String get studioWiSecondaryRegexLabel => 'الكلمات النمطية الثانوية (سطر لكل تعبير، اختياري)';

  @override
  String get studioWiTestHint => 'رسالة محاكاة واحدة في كل سطر؛ يُعد السطر الأخير الرسالة الحالية.';

  @override
  String get studioWiTestStageLabel => 'المرحلة المحاكاة';

  @override
  String get studioWiTestIntimacyLabel => 'الألفة المحاكاة';

  @override
  String get studioWiSkipDisabled => 'معطّل';

  @override
  String get studioWiSkipStageLocked => 'المرحلة مقفلة';

  @override
  String get studioWiSkipMetricLocked => 'المقياس مقفل';

  @override
  String get studioWiSkipNoPrimaryKey => 'لم تطابق الكلمة الأساسية';

  @override
  String get studioWiSkipMissingSecondaryKey => 'الكلمة الثانوية مفقودة';

  @override
  String get studioWiSkipCooldown => 'في فترة التهدئة';

  @override
  String get studioWiSkipProbability => 'لم يتحقق الاحتمال';

  @override
  String get studioWiSkipGroup => 'تعارض مجموعة';

  @override
  String get studioWiSkipBudget => 'تجاوز الميزانية';

  @override
  String get studioDraftDuplicate => 'تكرار';

  @override
  String get studioDraftRename => 'إعادة تسمية';

  @override
  String get studioDraftRenameHint => 'أدخل اسم المسودة';

  @override
  String get studioImportFileAction => 'تحميل .xml / .lumenflow إلى الاستوديو';

  @override
  String get studioDownloadXml => 'تنزيل XML';

  @override
  String get studioCopyXml => 'نسخ المحتوى';

  @override
  String get studioCopied => 'تم النسخ إلى الحافظة';

  @override
  String get studioClearForm => 'مسح النموذج';

  @override
  String get studioClearFormConfirm => 'هل تريد مسح جميع الحقول الحالية ومعلومات العالم وإعدادات التطور وأصول الصور؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String studioValidationFailed(String error) {
    return 'فشل التحقق: $error';
  }

  @override
  String get studioGrowthTextTooLong => 'يتجاوز النص الحد المسموح به (الاسم <= 80، الملخص/الوصف <= 300، التوجيه الإضافي <= 2000، اسم الألفة <= 40).';

  @override
  String get studioInvalidNumberError => 'يرجى إدخال عدد صحيح صالح.';

  @override
  String get tokenUsageTitle => 'استهلاك الرموز (Tokens)';

  @override
  String get tokenUsageEstimatedTitle => 'استهلاك الرموز (تقديري)';

  @override
  String get tokenUsageInputLabel => 'الإدخال';

  @override
  String get tokenUsageOutputLabel => 'الإخراج';

  @override
  String get tokenUsageTotalLabel => 'الإجمالي';

  @override
  String tokenUsageCachedPart(String count) {
    return 'مخزّن مؤقتاً $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return 'التفكير $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return 'إدخال $input · إخراج $output · إجمالي $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return 'نحو $total رمز';
  }

  @override
  String get conversationModelSelectorTitle => 'نموذج المحادثة';

  @override
  String get conversationModelBindingHint => 'ينطبق على هذه المحادثة فقط؛ يبقى الافتراضي العام دون تغيير';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return 'مطابقة الافتراضي العام ($platform · $model)';
  }

  @override
  String get lumenflowPassphraseRequired => 'هذه النسخة الاحتياطية مشفّرة. يرجى إدخال عبارة المرور.';

  @override
  String get lumenflowInvalidPassphrase => 'عبارة المرور غير صحيحة أو ملف النسخة الاحتياطية تالف.';

  @override
  String get backupPassphraseSetTitle => 'تعيين عبارة مرور النسخ الاحتياطي';

  @override
  String get backupPassphraseSetMessage => 'عيّن عبارة مرور لتشفير مفاتيح API وبياناتك الخاصة. احتفظ بها في مكان آمن؛ إذ لا يمكن استعادة النسخ الاحتياطية في حال فقدانها.';

  @override
  String get backupPassphrasePlaceholder => 'أدخل عبارة المرور (6 أحرف على الأقل)';

  @override
  String get backupPassphraseConfirmPlaceholder => 'تأكيد عبارة المرور';

  @override
  String get backupPassphraseTooShort => 'يجب أن تتكون عبارة المرور من 6 أحرف على الأقل.';

  @override
  String get backupPassphraseMismatch => 'عبارتا المرور غير متطابقتين.';

  @override
  String get backupPassphraseEnterTitle => 'إدخال عبارة مرور النسخ الاحتياطي';

  @override
  String get backupPassphraseEnterMessage => 'هذه النسخة الاحتياطية مشفّرة. أدخل عبارة مرور التشفير للمتابعة.';

  @override
  String get backupPassphraseEnterPlaceholder => 'أدخل عبارة المرور';

  @override
  String get backupPassphraseEmpty => 'يرجى إدخال عبارة المرور.';

  @override
  String get backupPassphraseUnlock => 'فتح القفل والمتابعة';

  @override
  String get backupPassphraseEncryptAndExport => 'تشفير وتصدير';

  @override
  String get skillsSectionTitle => 'مهارات الذكاء الاصطناعي';

  @override
  String get skillsSectionFooter => 'استورد ملفات SKILL.md أو حزم مهارات ZIP ليتمكن الذكاء الاصطناعي من تحميل سير العمل والمراجع المناسبة تلقائياً عند الحاجة.';

  @override
  String get skillsImportAction => 'استيراد مهارة (SKILL.md / ZIP)';

  @override
  String skillsImportSuccess(String name) {
    return 'تم استيراد المهارة «$name»';
  }

  @override
  String get skillsImportFailed => 'فشل استيراد المهارة';

  @override
  String get skillsImportInvalidFormat => 'ملف المهارة غير صالح. يرجى استيراد ملف SKILL.md أو حزمة ZIP تحتوي على SKILL.md.';

  @override
  String get skillsImportMissingSkillFile => 'لم يُعثر على ملف SKILL.md داخل حزمة ZIP.';

  @override
  String get skillsImportAmbiguousSkillFile => 'تم العثور على عدة ملفات SKILL.md داخل حزمة ZIP. يرجى تضمين مهارة واحدة فقط في كل حزمة ZIP.';

  @override
  String get skillsImportTooLarge => 'يتجاوز ملف المهارة حد الحجم البالغ 10 MB.';

  @override
  String get skillsImportUnsafePath => 'تحتوي حزمة المهارة على مسار ملف غير آمن وتم رفضها.';

  @override
  String get skillsOverwriteTitle => 'المهارة موجودة بالفعل';

  @override
  String skillsOverwriteConfirm(String name) {
    return 'توجد مهارة باسم «$name» بالفعل. هل تريد استبدالها بالنسخة المستوردة؟';
  }

  @override
  String get skillsOverwriteAction => 'استبدال';

  @override
  String get skillsDeleteTitle => 'حذف المهارة';

  @override
  String skillsDeleteConfirm(String name) {
    return 'هل تريد حذف المهارة «$name» وملفاتها المرجعية المرفقة؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String skillsResourceCount(int count) {
    return '$count ملفات مرجعية';
  }

  @override
  String get skillsDetailResources => 'المراجع المرفقة';

  @override
  String get skillsDetailInstructions => 'تعليمات المهارة';

  @override
  String get accentColor => 'لون التمييز';

  @override
  String get accentColorDesc => 'اختر لون تمييز التطبيق؛ تُطبَّق التغييرات فوراً';

  @override
  String get accentColorBlue => 'أزرق';

  @override
  String get accentColorIndigo => 'نيلي';

  @override
  String get accentColorPurple => 'بنفسجي';

  @override
  String get accentColorPink => 'وردي';

  @override
  String get accentColorOrange => 'برتقالي';

  @override
  String get accentColorGreen => 'أخضر';

  @override
  String get accentColorTeal => 'أزرق مخضر';

  @override
  String get accentColorGraphite => 'غرافيتي';

  @override
  String get builtinShell => 'أوامر الطرفية';

  @override
  String builtinShellDesc(String shells) {
    return 'تنفيذ الأوامر في الطرفية المحلية مع طلب التأكيد قبل كل تشغيل ($shells)';
  }

  @override
  String get builtinShellUnavailable => 'لم يتم العثور على طرفية مدعومة (يتطلب Windows تثبيت PowerShell 7+ أو Git Bash)';

  @override
  String get shellApprovalTitle => 'هل تريد تشغيل أمر الطرفية؟';

  @override
  String get shellApprovalShellLabel => 'الطرفية';

  @override
  String get shellApprovalCwdLabel => 'مجلد العمل';

  @override
  String get shellApprovalCommandLabel => 'الأمر';

  @override
  String get shellApprovalWarning => 'سيتم تنفيذ هذا الأمر على جهازك المحلي. يرجى مراجعته بعناية قبل المتابعة.';

  @override
  String get shellApprovalRun => 'تشغيل';

  @override
  String get shellApprovalDeny => 'رفض';

  @override
  String get toolApprovalAllowOnce => 'السماح مرة واحدة';

  @override
  String get toolApprovalAllowConversation => 'السماح في هذه المحادثة';

  @override
  String get mcpApprovalTitle => 'هل تريد السماح باستدعاء أداة خارجية؟';

  @override
  String get mcpApprovalServerLabel => 'الخادم';

  @override
  String get mcpApprovalToolLabel => 'الأداة';

  @override
  String get mcpApprovalRiskDestructive => 'عملية خطيرة';

  @override
  String get mcpApprovalRiskReadOnly => 'للقراءة فقط';

  @override
  String get mcpApprovalRiskExternal => 'استدعاء خارجي';

  @override
  String get mcpApprovalWarning => 'هذه الأداة مقدمة من خادم MCP خارجي. يرجى مراجعة المعاملات قبل المتابعة.';

  @override
  String get mcpApprovalDestructiveWarning => 'تم تصنيف هذه الأداة كعملية تدميرية قد تحذف البيانات أو تستبدلها. يرجى مراجعة المعاملات بعناية.';

  @override
  String get phoneLinkTitle => 'ربط الهاتف';

  @override
  String get phoneLinkHostSection => 'خدمة الاتصال على الحاسوب المكتبي';

  @override
  String get phoneLinkLanOnlyNote => 'يدعم الاتصال المباشر ضمن نفس الشبكة المحلية (Wi-Fi) فقط، ومحمياً بتشفير طرف إلى طرف عبر تبادل مفاتيح X25519 وتشفير AES-256-GCM.';

  @override
  String get phoneLinkEnableHost => 'تفعيل خدمة الاتصال عبر الشبكة المحلية';

  @override
  String get phoneLinkEnableHostDesc => 'عند التفعيل، يمكن للجهاز المحمول الاقتران بهذا الحاسوب المكتبي عبر مسح رمز QR أو إدخال رمز الاقتران';

  @override
  String phoneLinkHostRunning(String address) {
    return 'الخدمة قيد التشغيل · $address';
  }

  @override
  String get phoneLinkPairingSection => 'اقتران الأجهزة';

  @override
  String get phoneLinkPairingCodeLabel => 'رمز اقتران لمرة واحدة من 6 أرقام (صالح لمدة 5 دقائق)';

  @override
  String get phoneLinkRefreshCode => 'إعادة إنشاء رمز الاقتران';

  @override
  String get phoneLinkPairedDevices => 'الأجهزة المقترنة';

  @override
  String get phoneLinkNoPairedDevices => 'لا توجد أجهزة مقترنة حالياً. يُرجى مسح رمز QR أعلاه أو إدخال رمز الاقتران المكوّن من 6 أرقام على جهازك المحمول لإتمام الاقتران.';

  @override
  String get phoneLinkConnected => 'متصل';

  @override
  String get phoneLinkConnecting => 'جارٍ الاتصال…';

  @override
  String get phoneLinkDisconnected => 'غير متصل';

  @override
  String get phoneLinkScanSection => 'الاقتران عبر رمز QR';

  @override
  String get phoneLinkScanQr => 'مسح رمز QR للاقتران على الحاسوب المكتبي';

  @override
  String get phoneLinkScanHint => 'يُرجى محاذاة رمز QR الظاهر في صفحة «ربط الهاتف» على الحاسوب المكتبي داخل الإطار';

  @override
  String get phoneLinkInvalidQr => 'تعذّر التعرّف على رمز QR صالح للاقتران بتطبيق LumenFlow';

  @override
  String get phoneLinkManualSection => 'الاقتران اليدوي';

  @override
  String get phoneLinkHostIpPlaceholder => 'عنوان IP المحلي للحاسوب المكتبي (مثال: 192.168.1.10)';

  @override
  String get phoneLinkPortPlaceholder => 'رقم المنفذ';

  @override
  String get phoneLinkCodePlaceholder => 'رمز الاقتران من 6 أرقام';

  @override
  String get phoneLinkPairConnect => 'اقتران واتصال';

  @override
  String get phoneLinkConnectedHostSection => 'الحاسوب المكتبي المقترن';

  @override
  String get phoneLinkConnect => 'اتصال';

  @override
  String get phoneLinkDisconnect => 'قطع الاتصال';

  @override
  String get phoneLinkUnpair => 'إلغاء الاقتران';

  @override
  String get phoneLinkRemoteSection => 'الاستمرارية والتنفيذ عن بُعد';

  @override
  String get phoneLinkRemoteExecution => 'تنفيذ المحادثات عبر الحاسوب المكتبي';

  @override
  String get phoneLinkRemoteExecutionDesc => 'عند التفعيل، تُنفَّذ المحادثات الواردة من الجهاز المحمول عبر الحاسوب المكتبي مع الاستفادة من إعدادات النماذج وأوامر الطرفية وComputer Use وأدوات MCP، وتبقى عمليات التصريح خاضعة لتأكيدك على الجهاز المحمول';

  @override
  String get phoneLinkSyncSection => 'المزامنة الكاملة عبر الشبكة المحلية';

  @override
  String get phoneLinkSyncPullTitle => 'سحب البيانات من الحاسوب المكتبي إلى هذا الجهاز';

  @override
  String get phoneLinkSyncPullDesc => 'مزامنة جميع المحادثات والذكريات وبطاقات الشخصيات والإعدادات من الحاسوب المكتبي واستبدالها على هذا الجهاز';

  @override
  String get phoneLinkSyncPullConfirm => 'سيؤدي هذا الإجراء إلى استبدال جميع المحادثات والذكريات وبطاقات الشخصيات والإعدادات على هذا الجهاز بالبيانات الكاملة من الحاسوب المكتبي. هل تؤكد المتابعة؟';

  @override
  String get phoneLinkSyncPushTitle => 'دفع البيانات من هذا الجهاز إلى الحاسوب المكتبي';

  @override
  String get phoneLinkSyncPushDesc => 'مزامنة جميع المحادثات والذكريات وبطاقات الشخصيات والإعدادات من هذا الجهاز واستبدالها على الحاسوب المكتبي';

  @override
  String get phoneLinkSyncPushConfirm => 'سيؤدي هذا الإجراء إلى استبدال جميع المحادثات والذكريات وبطاقات الشخصيات والإعدادات على الحاسوب المكتبي بالبيانات الكاملة من هذا الجهاز. هل تؤكد المتابعة؟';

  @override
  String get phoneLinkSyncSuccess => 'اكتملت المزامنة';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return 'تمت مزامنة $conversations محادثة و$memories ذاكرة شاملة، إضافة إلى جميع المرفقات وبطاقات الشخصيات والإعدادات إلى الحاسوب المكتبي.';
  }

  @override
  String get phoneLinkSendHandoff => 'تحويل المحادثة الحالية إلى الجهاز المقترن';

  @override
  String get phoneLinkHandoffSent => 'تم إرسال المحادثة الحالية إلى الجهاز المقترن.';

  @override
  String get phoneLinkHandoffReceivedTitle => 'تم استلام تحويل محادثة';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return 'تمت مزامنة المحادثة «$title» الواردة من «$device». هل ترغب في فتحها الآن لمتابعة المحادثة؟';
  }

  @override
  String get phoneLinkHandoffOpenNow => 'فتح الآن';

  @override
  String get phoneLinkAutoSync => 'مزامنة المحادثة الفورية بين الأجهزة';

  @override
  String get phoneLinkAutoSyncDesc => 'تُزامِن المحادثة الحالية فورياً في الاتجاهين ضمن الشبكة المحلية ذاتها، وتستكمل أحدث السجلات تلقائياً بعد إعادة الاتصال';

  @override
  String get builtinComputerUse => 'التحكم بسطح المكتب (Computer Use)';

  @override
  String builtinComputerUseDesc(String backend) {
    return 'يسمح للنموذج بالتقاط الشاشة والتحكم بالفأرة ولوحة المفاتيح بعد موافقتك ($backend)';
  }

  @override
  String get builtinComputerUseUnavailable => 'لم يُكتشف محرّك مدعوم للتحكم بسطح المكتب (يتطلب نظام Linux تثبيت xdotool مع scrot أو grim)';

  @override
  String get computerUseApprovalTitle => 'هل تسمح بتنفيذ إجراء التحكم بسطح المكتب؟';

  @override
  String get computerUseApprovalTargetLabel => 'البيئة المستهدفة';

  @override
  String get computerUseApprovalActionLabel => 'الإجراء';

  @override
  String get computerUseApprovalControlBadge => 'تحكم بسطح المكتب';

  @override
  String get computerUseApprovalWarning => 'سيقوم هذا الإجراء بالتقاط شاشة الحاسوب المكتبي أو محاكاة إدخال الفأرة ولوحة المفاتيح. يُرجى مراجعة المعاملات قبل الموافقة؛ ويمكنك إيقاف التنفيذ في أي وقت.';

  @override
  String get computerUsePreviewTitle => 'عرض سطح المكتب';

  @override
  String get computerUseTakeControl => 'تولّي التحكم';

  @override
  String get computerUseActionScreenshot => 'التقاط شاشة سطح المكتب';

  @override
  String get computerUseActionClick => 'النقر عند الموضع';

  @override
  String get computerUseActionDrag => 'السحب على الشاشة';

  @override
  String get computerUseActionMove => 'تحريك المؤشر إلى';

  @override
  String get computerUseActionScroll => 'تمرير الشاشة';

  @override
  String get computerUseActionType => 'إدخال نص';

  @override
  String get computerUseActionKey => 'الضغط على مفتاح';

  @override
  String get computerUseActionHotkey => 'تنفيذ اختصار';

  @override
  String get computerUseActionWait => 'انتظار استجابة الشاشة';

  @override
  String get thinkingDisplaySection => 'عملية التفكير';

  @override
  String get autoExpandThinking => 'توسيع عملية التفكير افتراضيًا';

  @override
  String get autoExpandThinkingDesc => 'توسيع تفاصيل التفكير واستدعاءات الأدوات تلقائيًا في الردود؛ وعند التعطيل تبقى مطوية حتى يتم فتحها';

  @override
  String get imageGenerationSection => 'إنشاء الصور';

  @override
  String get gptImageLowModeration => 'تصفية محتوى مرنة';

  @override
  String get gptImageLowModerationDesc => 'تطبيق مستوى أقل من الإشراف على المحتوى لنماذج GPT Image؛ يسري على نماذج GPT Image فقط';

  @override
  String get builtinImageGeneration => 'إنشاء الصور';

  @override
  String get builtinImageGenerationDesc => 'يسمح لنماذج المحادثة باستدعاء نموذج صور تلقائيًا لإنشاء الصور أو تعديلها عند الحاجة';

  @override
  String get imageGenerationTargetTitle => 'نموذج الصور الافتراضي';

  @override
  String get imageGenerationTargetAuto => 'تلقائي';

  @override
  String get imageGenerationModelPlaceholder => 'اتركه فارغًا للاختيار التلقائي أو أدخل اسم النموذج';

  @override
  String get webSearchSettingsTitle => 'إعدادات البحث في الويب';

  @override
  String get webSearchDirectEnginesSection => 'محركات البحث المباشرة';

  @override
  String get webSearchApiEnginesSection => 'واجهات البحث والمثيلات المخصّصة';

  @override
  String get webSearchApiKeyLabel => 'مفتاح API';

  @override
  String get webSearchApiKeyPlaceholder => 'أدخل مفتاح API';

  @override
  String get webSearchGoogleCxLabel => 'معرّف محرك البحث';

  @override
  String get webSearchGoogleCxPlaceholder => 'أدخل معرّف محرك البحث المخصّص';

  @override
  String get webSearchSearxngUrlLabel => 'عنوان المثيل';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => 'مُعدّ';

  @override
  String get webSearchEngineNeedsConfig => 'يتطلب الإعداد';

  @override
  String get webSearchAtLeastOneEngine => 'يرجى تفعيل محرك بحث واحد متاح على الأقل.';

  @override
  String get webSearchEngineBingDesc => 'بحث عالمي ومتعدد اللغات في الويب';

  @override
  String get webSearchEngineBaiduDesc => 'بحث في الويب يركّز على المحتوى الصيني';

  @override
  String get webSearchEngineDuckDuckGoDesc => 'بحث عالمي في الويب يراعي الخصوصية';

  @override
  String get webSearchEngineYahooDesc => 'بحث دولي عام في الويب';

  @override
  String get webSearchEngineSogouDesc => 'بحث في صفحات الويب والأخبار الصينية';

  @override
  String get webSearchEngineWikipediaDesc => 'مقالات موسوعية ومعارف مرجعية';

  @override
  String get webSearchEngineGoogleCseDesc => 'واجهة Google الرسمية للبحث المخصّص';

  @override
  String get webSearchEngineSerperDesc => 'واجهة نتائج بحث Google الفورية';

  @override
  String get webSearchEngineTavilyDesc => 'واجهة بحث مخصّصة للبحث والاستعلام';

  @override
  String get webSearchEngineBraveDesc => 'واجهة بحث تراعي الخصوصية بفهرس مستقل';

  @override
  String get webSearchEngineExaDesc => 'واجهة بحث دلالي للوثائق التقنية والأبحاث';

  @override
  String get webSearchEngineBochaDesc => 'واجهة بحث محسّنة للمحتوى الصيني';

  @override
  String get webSearchEngineSearxngDesc => 'الاتصال بمثيل SearXNG مستضاف ذاتياً أو مخصّص';

  @override
  String get comfyUiServerUrlLabel => 'عنوان الخادم';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => 'جلب النماذج';

  @override
  String get comfyUiFetchingModels => 'جارٍ الجلب…';

  @override
  String comfyUiModelsLoaded(int count) {
    return 'تم تحميل $count نموذج';
  }

  @override
  String get comfyUiNoModelsFound => 'تم الاتصال بنجاح، ولكن لم يتم العثور على نماذج متاحة';

  @override
  String get comfyUiConnectionFailed => 'تعذّر الاتصال بخدمة ComfyUI. يرجى التحقق من العنوان وحالة التشغيل';

  @override
  String get comfyUiWorkflowModeLabel => 'وضع سير العمل';

  @override
  String get comfyUiModeStandard => 'الوضع القياسي';

  @override
  String get comfyUiModeCustom => 'سير عمل مخصّص';

  @override
  String get comfyUiCheckpointLabel => 'ملف النموذج';

  @override
  String get comfyUiCheckpointPlaceholder => 'اختر أو أدخل اسم نموذج Checkpoint';

  @override
  String get comfyUiNegativePromptLabel => 'الموجّه السلبي (اختياري)';

  @override
  String get comfyUiNegativePromptPlaceholder => 'العناصر المطلوب تجنّبها في الصورة';

  @override
  String get comfyUiWidthLabel => 'العرض';

  @override
  String get comfyUiHeightLabel => 'الارتفاع';

  @override
  String get comfyUiStepsLabel => 'عدد الخطوات';

  @override
  String get comfyUiCfgLabel => 'معامل CFG';

  @override
  String get comfyUiCustomWorkflowLabel => 'إعداد سير العمل (JSON بتنسيق API)';

  @override
  String get comfyUiCustomWorkflowPlaceholder => 'الصق ملف JSON بتنسيق API المُصدَّر من ComfyUI أو استورد ملفاً';

  @override
  String get comfyUiImportWorkflowButton => 'استيراد JSON';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return 'يتعرّف تلقائياً على عُقد الموجّه والبذرة والصورة المرجعية، كما يدعم المتغيرات الصريحة: $placeholders.';
  }

  @override
  String get comfyUiInvalidServerUrl => 'يرجى إدخال عنوان خادم ComfyUI صالح.';

  @override
  String get comfyUiCheckpointRequired => 'يرجى اختيار أو إدخال اسم ملف النموذج.';

  @override
  String get comfyUiWorkflowUiFormatError => 'تم اكتشاف تنسيق واجهة المستخدم. يرجى التصدير بتنسيق API من ComfyUI.';

  @override
  String get comfyUiWorkflowInvalidJson => 'يرجى إدخال ملف JSON صالح لسير عمل ComfyUI بتنسيق API.';

  @override
  String get richMediaPreview => 'معاينة';

  @override
  String get richMediaSource => 'المصدر';

  @override
  String get richMediaFullscreen => 'ملء الشاشة';

  @override
  String get richMediaMermaidFlowchart => 'مخطط انسيابي Mermaid';

  @override
  String get richMediaMermaidSequence => 'مخطط تسلسل Mermaid';

  @override
  String get richMediaSvgDiagram => 'رسم SVG';

  @override
  String get richMediaCanvasLight => 'خلفية فاتحة';

  @override
  String get richMediaCanvasDark => 'خلفية داكنة';

  @override
  String get voiceSettingsTitle => 'الصوت المحلي';

  @override
  String get voiceRuntimeSection => 'بيئة التشغيل دون إنترنت';

  @override
  String get voiceRuntimeReady => 'بيئة التشغيل جاهزة';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'تحسين ذاكرة ARM64 مفعّل';

  @override
  String get voiceRuntimeProbing => 'جارٍ فحص بيئة الصوت المحلية…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return 'بيئة الصوت المحلية غير متاحة: $error';
  }

  @override
  String get voiceDownloadSourceTitle => 'مرآة التنزيل';

  @override
  String get voiceDownloadSourceModelScope => 'مرآة سريعة (الصين)';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => 'نماذج الصوت دون إنترنت';

  @override
  String get voiceModelsNote => 'يعمل التعرف على الكلام وتوليد الصوت محلياً بالكامل دون رفع أي صوت.';

  @override
  String get voiceRoleAsr => 'التعرف على الكلام (ASR)';

  @override
  String get voiceRoleTts => 'تحويل النص إلى كلام (TTS)';

  @override
  String get voiceRoleVad => 'كشف النشاط الصوتي (VAD)';

  @override
  String voiceModelInstalled(String size) {
    return 'مثبّت · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return 'غير مثبّت · ~$size';
  }

  @override
  String get voiceModelRecommended => 'موصى به';

  @override
  String get voiceModelDownload => 'تنزيل';

  @override
  String get voiceModelCancelDownload => 'إلغاء';

  @override
  String get voiceModelImportFile => 'استيراد أرشيف';

  @override
  String get voiceModelImportFolder => 'استيراد مجلد';

  @override
  String get voiceModelDelete => 'حذف';

  @override
  String get voiceModelDeleteConfirmTitle => 'حذف النموذج المحلي؟';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return 'سيتم حذف \"$name\" وتحرير حوالي $size. يمكنك إعادة تنزيله في أي وقت.';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return 'جارٍ التنزيل $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return 'جارٍ التنزيل $received';
  }

  @override
  String get voiceModelPhaseExtracting => 'جارٍ استخراج النموذج…';

  @override
  String get voiceModelPhaseVerifying => 'جارٍ التحقق من الملفات…';

  @override
  String voiceModelDownloadComplete(String name) {
    return 'تم تثبيت \"$name\" وهو جاهز';
  }

  @override
  String get voiceModelDownloadCancelled => 'تم إلغاء التنزيل مع حفظ التقدم للاستئناف';

  @override
  String voiceModelDownloadFailed(String error) {
    return 'فشل التنزيل أو الاستيراد: $error';
  }

  @override
  String get voiceTtsSection => 'إعدادات القراءة الصوتية';

  @override
  String get voiceTtsSpeakerLabel => 'الصوت';

  @override
  String voiceTtsSpeakerValue(int index) {
    return 'الصوت #$index';
  }

  @override
  String get voiceTtsSpeedLabel => 'سرعة القراءة';

  @override
  String get voiceTtsQualityLabel => 'خطوات التوليد (الجودة)';

  @override
  String get voiceTtsQualityFast => 'سريع (3)';

  @override
  String get voiceTtsQualityBalanced => 'متوازن (5)';

  @override
  String get voiceTtsQualityHigh => 'عالي (10)';

  @override
  String get voiceUseVadLabel => 'قص الصمت عبر Silero VAD';

  @override
  String get voiceUseVadDesc => 'إزالة الصمت في بداية ونهاية التسجيل تلقائياً عند تثبيت Silero VAD';

  @override
  String get voiceTestSection => 'اختبار سريع';

  @override
  String get voiceTestTtsButton => 'معاينة توليد الصوت';

  @override
  String get voiceTestTtsStop => 'إيقاف المعاينة';

  @override
  String get voiceTestTtsSampleText => 'مرحباً، هذا اختبار محلي لتوليد الصوت دون إنترنت في LumenFlow.';

  @override
  String get voiceTestAsrStart => 'اختبار الميكروفون والتحويل';

  @override
  String get voiceTestAsrStop => 'إيقاف والتعرف';

  @override
  String voiceTestAsrResult(String text) {
    return 'النتيجة: $text';
  }

  @override
  String get voiceTestAsrEmpty => 'لم يتم اكتشاف كلام';

  @override
  String get voiceInputStartTooltip => 'إدخال صوتي';

  @override
  String voiceInputRecording(String duration) {
    return 'جارٍ التسجيل $duration';
  }

  @override
  String get voiceInputTranscribing => 'جارٍ التحويل محلياً…';

  @override
  String get voiceInputTapToFinish => 'تم';

  @override
  String get voiceInputCancel => 'إلغاء';

  @override
  String get voiceReadAloud => 'قراءة بصوت عالٍ';

  @override
  String get voiceStopReading => 'إيقاف القراءة';

  @override
  String get voiceModelMissingTitle => 'نموذج الصوت غير مثبّت';

  @override
  String voiceModelMissingMessage(String name) {
    return 'تتطلب هذه الميزة تثبيت \"$name\". هل تريد فتح إعدادات الصوت المحلي للتنزيل؟';
  }

  @override
  String get voiceGoToSettings => 'فتح الإعدادات';

  @override
  String get voiceMicPermissionDenied => 'تم رفض إذن الميكروفون. يرجى السماح بالوصول في إعدادات النظام.';

  @override
  String get voiceTestTtsDesc => 'توليد وتشغيل عينة صوتية قصيرة دون إنترنت';

  @override
  String get voiceTestAsrDesc => 'تسجيل مقطع صوتي قصير وتحويله محلياً إلى نص';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'لا يدعم Supertonic 3 الصينية؛ جارٍ المعاينة بالإنجليزية. نزّل Matcha ZH/EN للصينية.';

  @override
  String get exportNoConversationAvailable => 'لا توجد محادثة متاحة للتصدير';

  @override
  String get exportBackupDataEmpty => 'بيانات النسخ الاحتياطي فارغة ولا يمكن تصديرها';

  @override
  String get exportSettingsDataEmpty => 'بيانات الإعدادات فارغة ولا يمكن تصديرها';

  @override
  String exportUnsupportedFormat(String format) {
    return 'تنسيق تصدير غير مدعوم: $format';
  }

  @override
  String get exportAttachmentNotFound => 'الملف غير موجود';

  @override
  String get exportImageTooLargeOmitted => 'الصورة كبيرة جداً؛ تم تخطي المعاينة';

  @override
  String get exportImageLoadFailed => 'فشل تحميل الصورة';

  @override
  String get exportContentPreviewFailed => 'فشل معاينة المحتوى';

  @override
  String get exportDocumentFile => 'ملف مستند';

  @override
  String exportTypedFile(String type) {
    return 'ملف $type';
  }

  @override
  String get exportFileReadFailed => 'فشل قراءة الملف';

  @override
  String get apiEmptyResponseError => 'لم يُرجع API أي محتوى استجابة';

  @override
  String get mcpDiscoveringTools => 'جارٍ اكتشاف أدوات MCP...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return 'فشل الاتصال ببعض خوادم MCP: $errors';
  }

  @override
  String get mcpNoAvailableTools => 'لا توجد أدوات متاحة على خوادم MCP';

  @override
  String get aiResponseCompletedNotification => 'اكتمل رد الذكاء الاصطناعي';

  @override
  String get webSearchEngineBaiduName => 'Baidu';

  @override
  String get webSearchEngineSogouName => 'Sogou';

  @override
  String get webSearchEngineBochaName => 'Bocha';

  @override
  String get exportData => 'تصدير البيانات';

  @override
  String get exportDataDesc => 'تصدير نسخة احتياطية كاملة أو إعدادات التطبيق';

  @override
  String get importData => 'استيراد البيانات';

  @override
  String get importDataDesc => 'الاستعادة من نسخة احتياطية كاملة أو استيراد الإعدادات';

  @override
  String get settingsSearchPlaceholder => 'البحث في الإعدادات';

  @override
  String get settingsSearchNoResults => 'لم يتم العثور على إعدادات مطابقة';

  @override
  String get setAsDefaultPlatform => 'تعيين كافتراضي';

  @override
  String get currentDefaultPlatform => 'الافتراضي الحالي';

  @override
  String moreBuiltinPlatforms(int count) {
    return 'المزيد من المنصات المدمجة ($count)';
  }

  @override
  String get testConnection => 'اختبار الاتصال';

  @override
  String get testingConnection => 'جارٍ اختبار الاتصال...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return 'تم الاتصال ($latencyMs مللي ثانية، تم العثور على $count نماذج)';
  }

  @override
  String connectionFailed(String error) {
    return 'فشل الاتصال: $error';
  }

  @override
  String get globalModelParamsSection => 'المعاملات الافتراضية العامة';

  @override
  String get globalModelParamsFooter => 'تنطبق هذه المعاملات بشكل عام على جميع المنصات والنماذج المفعّلة';

  @override
  String get resetToDefaults => 'استعادة الإعدادات الافتراضية';

  @override
  String get resetToDefaultsSuccess => 'تمت استعادة الإعدادات الافتراضية';

  @override
  String get coreCapabilityTools => 'أدوات القدرات الأساسية';

  @override
  String get basicUtilityTools => 'الأدوات المساعدة الأساسية';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return 'مفعّل $enabled/$total';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return 'النطاق الصالح: $min–$max جولات';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return 'النطاق الصالح: $min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return 'إدارة النماذج المتاحة ($count)';
  }

  @override
  String get searchModelsPlaceholder => 'البحث عن النماذج';

  @override
  String get phoneLinkHostIpLabel => 'عنوان IP للمضيف';

  @override
  String get phoneLinkManualFieldsRequired => 'يرجى إدخال عنوان IP لسطح المكتب ورمز الاقتران المكون من 6 أرقام.';

  @override
  String get aboutSourceCode => 'الشيفرة المصدرية';

  @override
  String get aboutFeatureMultiModel => 'دردشة متعددة النماذج والوسائط';

  @override
  String get aboutFeatureMultiModelDesc => '13 منصة ذكاء اصطناعي عبر 4 بروتوكولات مع التفكير العميق والمرفقات وعرض رسوم Mermaid وSVG';

  @override
  String get aboutFeatureOfflineVoice => 'صوت محلي دون إنترنت';

  @override
  String get aboutFeatureOfflineVoiceDesc => 'محرك ONNX Runtime مدمج للتحويل الصوتي عبر Whisper والقراءة متعددة اللغات عبر Matcha وSupertonic دون إنترنت';

  @override
  String get aboutFeatureToolsAndImage => 'أدوات الوكيل وتوليد الصور وMCP';

  @override
  String get aboutFeatureToolsAndImageDesc => 'بحث ويب بـ 13 محركاً وتوليد صور سحابي وعبر ComfyUI ومهارات وخوادم MCP وطرفية سطح المكتب والتحكم بالشاشة';

  @override
  String get aboutFeatureMemoryRoleplay => 'الذاكرة طويلة المدى وتقمص الأدوار';

  @override
  String get aboutFeatureMemoryRoleplayDesc => 'ملخصات متجددة وذاكرة عامة عبر المحادثات واستوديو بطاقات الشخصيات ومعلومات العالم ومراحل التطور';

  @override
  String get aboutFeaturePhoneLink => 'ربط الهاتف (الشبكة المحلية)';

  @override
  String get aboutFeaturePhoneLinkDesc => 'اقتران مشفر طرفاً لطرف عبر Wi-Fi لمتابعة المحادثات فورياً والمزامنة الكاملة وتشغيل أدوات سطح المكتب عن بُعد';

  @override
  String get aboutFeatureLocalFirst => 'أولوية محلية وأمان مشفر';

  @override
  String get aboutFeatureLocalFirstDesc => 'بحث نصي كامل عبر SQLite في الخلفية وتشفير مفاتيح النظام ونسخ احتياطي مشفر بعبارة مرور و11 لغة';

  @override
  String get viewAllLicenses => 'عرض جميع تراخيص المصدر المفتوح';

  @override
  String get searchLicensesPlaceholder => 'ابحث عن الحزم';

  @override
  String licenseEntryCount(int count) {
    return '$count تراخيص';
  }

  @override
  String get noMatchingLicenses => 'لم يتم العثور على حزم مطابقة';

  @override
  String voiceModelIntegrityFailed(String name) {
    return 'فشل التحقق من سلامة النموذج \"$name\". تم مسح ذاكرة التخزين المؤقت التالفة؛ يرجى إعادة المحاولة أو تغيير مصدر التنزيل.';
  }

  @override
  String get dropFilesToAttachTitle => 'أفلت الملفات لإرفاقها';

  @override
  String get builtinLocation => 'الموقع والترميز الجغرافي';

  @override
  String get builtinLocationDesc => 'جلب الموقع الحالي بإذن النظام (مع بديل IP مباشر دون بروكسي) والتحويل بين أسماء الأماكن والإحداثيات';

  @override
  String get builtinWeather => 'توقعات الطقس';

  @override
  String get builtinWeatherDesc => 'الاستعلام عن الطقس الفوري وتوقعات حتى 9 أيام عالمياً عبر MET Norway (بالمدينة أو الإحداثيات أو الموقع الحالي)';

  @override
  String chatSelectionCount(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get chatSelectionSelectAll => 'تحديد الكل';

  @override
  String get chatSelectionDeselectAll => 'إلغاء الكل';

  @override
  String get chatSelectionSelectRange => 'تحديد النطاق';

  @override
  String get chatSelectionShareImage => 'مشاركة صورة';

  @override
  String get shareImagePreviewTitle => 'مشاركة صورة طويلة';

  @override
  String get shareImageSaveButton => 'حفظ الصورة';

  @override
  String get shareImageGenerating => 'جارٍ الإنشاء…';

  @override
  String get shareImageThemeFollow => 'تلقائي';

  @override
  String get shareImageThemeLight => 'فاتح';

  @override
  String get shareImageThemeDark => 'داكن';

  @override
  String get shareImageShowThinking => 'التفكير والأدوات';

  @override
  String get shareImageHideProfile => 'إخفاء الملف الشخصي';

  @override
  String get shareImageShowFooter => 'رسمة العنوان';

  @override
  String shareImageMessageCount(int count) {
    return '$count رسائل';
  }
}
