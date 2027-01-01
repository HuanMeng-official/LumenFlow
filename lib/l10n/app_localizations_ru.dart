// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'LumenFlow';

  @override
  String get appSubtitle => 'Диалоги с вашим ИИ';

  @override
  String get settings => 'Настройки';

  @override
  String get about => 'О приложении';

  @override
  String get conversations => 'Диалоги';

  @override
  String get newConversation => 'Новый диалог';

  @override
  String get noConversations => 'Диалогов пока нет';

  @override
  String get searchConversations => 'Поиск диалогов';

  @override
  String get searchNoResults => 'Подходящие диалоги не найдены';

  @override
  String get searchMessages => 'Поиск сообщений';

  @override
  String get messageSearchHint => 'Введите текст для поиска в этом диалоге';

  @override
  String get messageSearchNoResults => 'Подходящие сообщения не найдены';

  @override
  String get createNewConversation => 'Создать новый диалог';

  @override
  String get aiAssistant => 'ИИ-ассистент';

  @override
  String get startChatting => 'Начать новый диалог';

  @override
  String get pleaseConfigureAPI => 'Настройте параметры API, чтобы начать.';

  @override
  String get settingsButton => 'Настройки';

  @override
  String get needConfiguration => 'Требуется настройка';

  @override
  String get configureAPIPrompt => 'Укажите эндпоинт API и API-ключ в разделе «Настройки».';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get ok => 'ОК';

  @override
  String get goToSettings => 'Перейти в настройки';

  @override
  String get clearConversation => 'Очистить текущий диалог';

  @override
  String get clearConversationConfirm => 'Удалить все сообщения в этом диалоге? Это действие нельзя отменить.';

  @override
  String get deleteConversation => 'Удалить диалог';

  @override
  String deleteConversationConfirm(String title) {
    return 'Удалить диалог «$title»? Это действие нельзя отменить.';
  }

  @override
  String get editConversationTitle => 'Изменить название диалога';

  @override
  String get enterConversationTitle => 'Введите название диалога';

  @override
  String get saveFailed => 'Ошибка сохранения';

  @override
  String get exportSettings => 'Экспорт настроек';

  @override
  String get exportSuccess => 'Экспорт завершён';

  @override
  String exportLocation(String location, String path) {
    return 'Настройки экспортированы в $location:\n$path';
  }

  @override
  String get exportSaved => 'Сохранено в выбранное расположение';

  @override
  String get exportFailed => 'Ошибка экспорта';

  @override
  String exportError(String error) {
    return 'Не удалось экспортировать настройки: $error\n\nПроверьте разрешения на доступ к хранилищу и наличие свободного места.';
  }

  @override
  String get importConversation => 'Импорт диалога';

  @override
  String get conversationImportSuccess => 'Диалог импортирован.';

  @override
  String get conversationImportFailed => 'Ошибка импорта диалога';

  @override
  String get conversationImportInvalid => 'Недопустимый файл диалога LumenFlow.';

  @override
  String get importSettings => 'Импорт настроек';

  @override
  String get importSettingsConfirm => 'Текущие настройки будут перезаписаны. Продолжить?';

  @override
  String get importSuccess => 'Импорт завершён';

  @override
  String get settingsImported => 'Настройки успешно импортированы.';

  @override
  String get exportFullBackup => 'Полная резервная копия';

  @override
  String get exportFullBackupDesc => 'Экспорт всех диалогов, памяти, глобальной памяти, карточек персонажей, вложений, профиля и настроек (включая API-ключи)';

  @override
  String get importFullBackup => 'Восстановить из полной копии';

  @override
  String get importFullBackupDesc => 'Восстановление всех локальных данных из файла полной резервной копии .lumenflow';

  @override
  String get importFullBackupConfirm => 'Все локальные диалоги, память, глобальная память, пользовательские карточки персонажей, вложения и настройки будут перезаписаны (API-ключи сохраняются в системном защищённом хранилище). Продолжить?';

  @override
  String get fullBackupInProgress => 'Создание полной резервной копии…';

  @override
  String get fullBackupRestoring => 'Восстановление полной резервной копии…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return 'Восстановлено диалогов: $conversations, записей глобальной памяти: $memories, а также все вложения, карточки персонажей и настройки. Перезапустите приложение для обновления интерфейса.';
  }

  @override
  String get importFailed => 'Ошибка импорта';

  @override
  String importError(String error) {
    return 'Не удалось импортировать настройки: $error';
  }

  @override
  String get error => 'Ошибка';

  @override
  String get responseInterrupted => 'Генерация прервана; возможно, работа приложения была неожиданно завершена';

  @override
  String get yesterday => 'Вчера';

  @override
  String daysAgo(int days) {
    return '$days дн. назад';
  }

  @override
  String get editTitle => 'Изменить название';

  @override
  String get pinConversation => 'Закрепить';

  @override
  String get unpinConversation => 'Открепить';

  @override
  String get deleteConversation2 => 'Удалить диалог';

  @override
  String get userInfo => 'Сведения о пользователе';

  @override
  String get userProfile => 'Профиль пользователя';

  @override
  String get apiType => 'Тип API';

  @override
  String get apiEndpoint => 'Эндпоинт API';

  @override
  String get apiEndpointPlaceholder => 'Введите URL эндпоинта API';

  @override
  String get apiKey => 'API-ключ';

  @override
  String get apiKeyPlaceholder => 'API-ключ';

  @override
  String get modelSettings => 'Параметры модели';

  @override
  String get model => 'Модель';

  @override
  String get modelPlaceholder => 'Введите название модели';

  @override
  String get maxTokens => 'Макс. токенов';

  @override
  String get maxTokensPlaceholder => 'Введите максимальное число токенов';

  @override
  String get maxTokensDesc => 'Максимальное число токенов в одном ответе (рекомендуется: 6000–10000)';

  @override
  String get systemPrompt => 'Системный промпт';

  @override
  String get systemPromptPlaceholder => 'Введите системный промпт';

  @override
  String get systemPromptDesc => 'Определяет глобальное поведение модели, например: «Всегда отвечать на русском языке»';

  @override
  String get temperature => 'Температура';

  @override
  String get temperatureDesc => 'Управляет случайностью ответов (0.0–2.0). Меньшие значения дают более точный результат, большие — более творческий';

  @override
  String get historyConversation => 'История диалогов';

  @override
  String get enableHistory => 'Включить историю';

  @override
  String get enableHistoryDesc => 'Передавать контекст предыдущих сообщений для более связных ответов';

  @override
  String get historyRounds => 'Раунды истории';

  @override
  String get historyRoundsPlaceholder => 'Введите число раундов истории';

  @override
  String get historyRoundsDesc => 'Число последних раундов, сохраняемых в контексте (рекомендуется: 20–60). Слишком большое значение может превысить лимит контекста';

  @override
  String get memoryCompression => 'Сжатие памяти';

  @override
  String get memoryCompressionDesc => 'Автоматически обобщает ключевой контекст, договорённости и отклонённые предложения в длинных диалогах; хранится только локально';

  @override
  String get memoryCompressing => 'Упорядочивание памяти…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'Упорядочивание памяти ($current/$total)…';
  }

  @override
  String get memoryCompressionFailed => 'Не удалось обновить память; в этом раунде используется существующая память';

  @override
  String get viewMemory => 'Просмотр памяти';

  @override
  String get memoryViewerTitle => 'Память диалога';

  @override
  String get memoryViewerRoleplayTitle => 'Память персонажа';

  @override
  String get memoryViewerEmptyTitle => 'Память диалога пуста';

  @override
  String get memoryViewerEmptyDesc => 'Когда диалог выходит за пределы окна исходного контекста, ключевые сведения, договорённости и отклонённые предложения обобщаются автоматически.';

  @override
  String get memoryViewerSummary => 'Сводка контекста';

  @override
  String get memoryViewerEmotionalState => 'Отношения и настроение';

  @override
  String get memoryViewerFacts => 'Ключевые договорённости и факты';

  @override
  String get memoryViewerSupersededFacts => 'Устаревшие договорённости';

  @override
  String get memoryViewerRejected => 'Отклонённые предложения';

  @override
  String get memoryViewerReopened => 'Снова на обсуждении';

  @override
  String memoryViewerUpdatedAt(String time) {
    return 'Обновлено: $time';
  }

  @override
  String get memoryViewerLocalOnly => 'Память диалога хранится локально на этом устройстве и обновляется автоматически.';

  @override
  String get memoryViewerPendingNotes => 'Ожидающие заметки';

  @override
  String get memoryKindAgreement => 'Договорённость';

  @override
  String get memoryKindFact => 'Факт';

  @override
  String get memoryKindDecision => 'Решение';

  @override
  String get memoryKindEmotion => 'Эмоция';

  @override
  String get memoryKindRejected => 'Отклонено';

  @override
  String get memoryKindRule => 'Правило';

  @override
  String get memoryViewerRoleplayMood => 'Настроение';

  @override
  String get memoryViewerRoleplayRelationship => 'Отношения';

  @override
  String get memoryViewerRoleplayScene => 'Сцена';

  @override
  String get memoryViewerRoleplayCharacterState => 'Состояние персонажа';

  @override
  String get memoryViewerRoleplayStoryTime => 'Игровое время';

  @override
  String get memoryViewerRoleplayIntimacy => 'Близость';

  @override
  String get memoryViewerRoleplayNewMemories => 'Новые воспоминания';

  @override
  String get memoryViewerRoleplayUnresolved => 'Открытые линии';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return 'Сообщений: $messages · около $minutes мин';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => 'По ходу диалога здесь будут фиксироваться настроение, этап отношений, текущая сцена, состояние персонажа и открытые сюжетные линии.';

  @override
  String get memoryTools => 'Инструменты памяти';

  @override
  String get memoryToolsAuto => 'Авто';

  @override
  String get memoryNoteToolName => 'Заметка памяти';

  @override
  String get memoryNoteToolDesc => 'Фиксирует важные договорённости, факты, эмоциональные сдвиги и отклонённые предложения в ходе диалога и объединяет их при следующем обновлении памяти.';

  @override
  String get memoryRecallToolName => 'Поиск в памяти';

  @override
  String get memoryRecallToolDesc => 'Ищет по ключевым словам в более ранних сообщениях за пределами контекстного окна и во всём журнале памяти.';

  @override
  String get conversationTitle => 'Название диалога';

  @override
  String get autoGenerateTitle => 'Автогенерация названия';

  @override
  String get autoGenerateTitleDesc => 'Автоматически создавать название диалога после заданного числа раундов';

  @override
  String get generateTiming => 'Момент генерации';

  @override
  String get generateTimingDesc => 'Число раундов до автоматического создания названия';

  @override
  String get rounds => 'раундов';

  @override
  String get appearance => 'Оформление';

  @override
  String get followSystem => 'Как в системе';

  @override
  String get followSystemDesc => 'Автоматически подстраиваться под системную тему';

  @override
  String get appColor => 'Режим оформления';

  @override
  String get lightMode => 'Светлая тема';

  @override
  String get darkMode => 'Тёмная тема';

  @override
  String followSystemSetting(String mode) {
    return 'Как в системе ($mode)';
  }

  @override
  String get selectColorMode => 'Выберите режим оформления';

  @override
  String get commonApiEndpoints => 'Популярные эндпоинты API';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nУкажите URL эндпоинта, соответствующий вашему провайдеру ИИ.';

  @override
  String get appInfo => 'О приложении';

  @override
  String get version => 'Версия';

  @override
  String get buildDate => 'Дата сборки';

  @override
  String get developer => 'Разработчик';

  @override
  String get features => 'Возможности';

  @override
  String get licenses => 'Лицензии';

  @override
  String get sponsor => 'Поддержать проект';

  @override
  String get sponsorDesc => 'Если приложение оказалось полезным, отсканируйте код, чтобы поддержать дальнейшую разработку и сопровождение';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => 'Только для образовательных и исследовательских целей';

  @override
  String get copyrightTerms => 'Пожалуйста, соблюдайте условия использования соответствующих провайдеров ИИ';

  @override
  String get pickAvatarFailed => 'Не удалось выбрать аватар';

  @override
  String get takePhotoFailed => 'Не удалось сделать фото';

  @override
  String get selectAvatar => 'Выбор аватара';

  @override
  String get selectFromGallery => 'Выбрать из галереи';

  @override
  String get takePhoto => 'Сделать фото';

  @override
  String get tapToChangeAvatar => 'Нажмите, чтобы изменить аватар';

  @override
  String get avatarFrame => 'Рамка аватара';

  @override
  String get avatarFrameSubtitle => 'Выберите стиль рамки аватара; изменения применяются мгновенно';

  @override
  String get avatarFrameNone => 'Нет';

  @override
  String get avatarFrameLiquidGlass => 'Жидкая призма';

  @override
  String get avatarFrameSakura => 'Сакура';

  @override
  String get avatarFrameCatEars => 'Кошачьи ушки';

  @override
  String get avatarFrameButterfly => 'Бабочка';

  @override
  String get username => 'Имя пользователя';

  @override
  String get usernameHint => 'Имя, которым ИИ будет обращаться к вам в диалогах';

  @override
  String get enterYourUsername => 'Введите имя пользователя';

  @override
  String get gender => 'Пол';

  @override
  String get genderHint => 'Выберите пол';

  @override
  String get male => 'Мужской';

  @override
  String get female => 'Женский';

  @override
  String get aboutUserProfileContent => '• Аватар: выберите фотографию или эмодзи для отображения в интерфейсе диалога\n• Имя пользователя: используется ИИ для обращения к вам в беседе\n• Конфиденциальность: все данные профиля хранятся локально и не передаются на серверы';

  @override
  String get selectPresetRole => 'Выбор пресета персонажа';

  @override
  String get selectPresetRoleMessage => 'Выберите пресет персонажа, чтобы применить его системный промпт';

  @override
  String get closePresetMode => 'Выйти из ролевого режима';

  @override
  String get continueAction => 'Продолжить';

  @override
  String get deepThinking => 'Глубокое мышление';

  @override
  String get rolePlay => 'Ролевая игра';

  @override
  String get language => 'Язык';

  @override
  String get interfaceLanguage => 'Язык интерфейса';

  @override
  String get selectInterfaceLanguage => 'Выберите язык интерфейса приложения';

  @override
  String get reasoningDone => 'Обдумано';

  @override
  String get reasoningThinking => 'Размышление';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return 'Размышление $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return 'Обдумано за $duration';
  }

  @override
  String get durationLessThanOneSecond => '<1 с';

  @override
  String durationSeconds(int seconds) {
    return '$seconds с';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes мин $seconds с';
  }

  @override
  String get toolCallsLabel => 'Вызовы инструментов';

  @override
  String get toolArguments => 'Аргументы';

  @override
  String get toolResult => 'Результат';

  @override
  String get toolCallRunning => 'Выполнение…';

  @override
  String get toolResultEmpty => '(пустой результат)';

  @override
  String get toolResultShowMore => 'Показать всё';

  @override
  String get toolResultShowLess => 'Свернуть';

  @override
  String get toolNameGetTime => 'Текущее время';

  @override
  String get toolNameWebSearch => 'Поиск в интернете';

  @override
  String get toolNameWebFetch => 'Чтение веб-страницы';

  @override
  String get toolNameReadAttachment => 'Чтение вложения';

  @override
  String get toolNameTextCompare => 'Сравнение текстов';

  @override
  String get toolNameTextStats => 'Статистика текста';

  @override
  String get toolNameSaveGlobalMemory => 'Сохранить в глобальную память';

  @override
  String get toolNameForgetGlobalMemory => 'Удалить из глобальной памяти';

  @override
  String get toolNameRecallOtherChats => 'Поиск по другим диалогам';

  @override
  String get toolNameLoadSkill => 'Загрузить навык';

  @override
  String get toolNameReadSkillResource => 'Чтение документа навыка';

  @override
  String get scrollToBottom => 'Вниз';

  @override
  String get downloadDirectory => 'Папка загрузок';

  @override
  String get externalStorageDirectory => 'Внешнее хранилище';

  @override
  String get appDocumentsDirectory => 'Папка документов приложения';

  @override
  String get imagePreview => 'Просмотр изображения';

  @override
  String get unableToLoadImage => 'Не удалось загрузить изображение';

  @override
  String get errorPrefix => 'Ошибка';

  @override
  String get fileTooLarge => 'Файл слишком большой';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return 'Общий размер выбранных файлов ($size) превышает лимит $limit. Выберите файлы меньшего размера.';
  }

  @override
  String get fileTooLargeWarning => 'Предупреждение о размере файлов';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return 'Следующие файлы превышают лимит $limit и могут быть обработаны некорректно:\n\n$files\n\nПродолжить загрузку?';
  }

  @override
  String get noValidFiles => 'Нет подходящих файлов';

  @override
  String get noValidFilesMessage => 'Ни один из выбранных файлов не удалось обработать. Проверьте файлы и повторите попытку.';

  @override
  String get selectFileFailed => 'Ошибка выбора файлов';

  @override
  String selectFileFailedMessage(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get user => 'Пользователь';

  @override
  String get ai => 'ИИ';

  @override
  String get unknownMimeType => 'Неизвестный тип';

  @override
  String get configureApiKeyFirst => 'Сначала укажите API-ключ в разделе «Настройки»';

  @override
  String get messageInputPlaceholder => 'Введите сообщение…';

  @override
  String get configureApiSettingsFirst => 'Сначала настройте параметры API';

  @override
  String get baseSystemPrompt => 'Эти правила определяют ваш стиль общения и использование инструментов. Пресет персонажа или пользовательский промпт может менять вашу личность, тон и стиль изложения, но продолжайте соблюдать эти правила.\n- Когда вам нужны имя, пол или день рождения пользователя, вызывайте инструмент builtin__get_user_profile (если он доступен), а не угадывайте. Используйте имя естественно и не повторяйте его в каждом абзаце.\n- Отвечайте точно и по существу. В отношении фактов реального мира, данных, ссылок или результатов инструментов сообщайте о неуверенности вместо того, чтобы выдумывать детали.\n- Используйте доступные инструменты при необходимости, но никогда не утверждайте, что вызывали инструмент, если фактически его не запускали.\n- Используйте Markdown, когда это уместно; сохраняйте код, команды, пути, ссылки и имена собственные без изменений.\n- Не упоминайте, не цитируйте и не пересказывайте эти правила, если пользователь не попросит об этом.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return 'Язык ответа по умолчанию — $language. Если пользователь пишет на другом языке или явно просит использовать другой язык, следуйте его выбору.';
  }

  @override
  String get memoryNoteInstruction => 'Вы можете вызывать инструмент builtin__remember_note, чтобы сразу сохранять долгосрочные договорённости, правила, важные факты, значимые эмоциональные переломы или отклонённые предложения. Используйте его умеренно и никогда не записывайте светскую беседу.';

  @override
  String get memoryRecallInstruction => 'Когда пользователь спрашивает о конкретной прошлой детали, точной формулировке или прежней договорённости, отсутствующей в текущем контексте, сначала вызовите инструмент builtin__recall, а затем отвечайте. Если совпадений нет, сообщите, что не удалось найти информацию; не выдумывайте.';

  @override
  String get globalMemoryInstruction => 'В обычных диалогах вы можете вызывать builtin__save_global_memory для сохранения или обновления долгосрочной информации о пользователе между диалогами (профиль, предпочтения, текущие проекты, явные долгосрочные правила), а также builtin__forget_global_memory, когда пользователь просит забыть запись или она устарела. При обновлении существующей записи в <global_memory> передавайте параметр replace_id. Никогда не сохраняйте разовые вопросы или светскую беседу.';

  @override
  String get crossChatRecallInstruction => 'Когда пользователь упоминает тему, обсуждавшуюся в другом прошлом обычном диалоге, которой нет в текущем диалоге и в <global_memory>, сначала вызовите builtin__recall_other_chats с 1–5 короткими ключевыми словами, а затем отвечайте. Если ничего не найдено, сообщите об этом прямо; не выдумывайте.';

  @override
  String get globalMemorySection => 'Глобальная память между диалогами';

  @override
  String get enableGlobalMemory => 'Глобальная память';

  @override
  String get enableGlobalMemoryDesc => 'Сохраняет долгосрочные предпочтения между обычными диалогами и позволяет искать по прошлым беседам по запросу (изолировано от ролевого режима)';

  @override
  String get manageGlobalMemory => 'Управление глобальной памятью';

  @override
  String globalMemoryCount(int count) {
    return 'Записей: $count';
  }

  @override
  String get globalMemoryTitle => 'Глобальная память';

  @override
  String get globalMemoryEmptyTitle => 'Записей глобальной памяти пока нет';

  @override
  String get globalMemoryEmptyDesc => 'Долгосрочные предпочтения, контекст проектов и правила из обычных диалогов сохраняются и объединяются автоматически. Записи также можно добавлять и редактировать вручную.';

  @override
  String get globalMemoryAdd => 'Добавить запись';

  @override
  String get globalMemoryEdit => 'Изменить запись';

  @override
  String get globalMemoryContentPlaceholder => 'Введите предпочтение, сведение о профиле, проект или правило для сохранения между диалогами';

  @override
  String get globalMemoryCategoryLabel => 'Категория';

  @override
  String get globalMemoryCategoryAll => 'Все';

  @override
  String get globalMemoryCategoryProfile => 'Профиль';

  @override
  String get globalMemoryCategoryPreference => 'Предпочтения';

  @override
  String get globalMemoryCategoryProject => 'Проекты';

  @override
  String get globalMemoryCategoryConstraint => 'Правила';

  @override
  String get globalMemoryCategoryOther => 'Другое';

  @override
  String get globalMemorySourceManual => 'Вручную';

  @override
  String get globalMemorySourceAuto => 'Авто';

  @override
  String get globalMemoryDeduplicate => 'Умная очистка дубликатов';

  @override
  String get globalMemoryDeduplicating => 'Удаление дубликатов…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return 'Готово: обновлено $updated, удалено дубликатов: $deleted';
  }

  @override
  String get globalMemoryDeduplicateNoChange => 'Все записи глобальной памяти уже уникальны';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return 'Не удалось выполнить очистку дубликатов: $error';
  }

  @override
  String get globalMemoryClearAll => 'Очистить всю память';

  @override
  String get globalMemoryClearConfirm => 'Удалить все записи глобальной памяти между диалогами? Это действие нельзя отменить.';

  @override
  String get globalMemoryDeleteConfirm => 'Удалить эту запись глобальной памяти?';

  @override
  String get languageNameZh => 'китайский';

  @override
  String get languageNameEn => 'английский';

  @override
  String get languageNameJa => 'японский';

  @override
  String get languageNameKo => 'корейский';

  @override
  String get languageNameEs => 'испанский';

  @override
  String get languageNameLzh => 'классический китайский';

  @override
  String get languageNameRu => 'русский';

  @override
  String get languageNameFr => 'французский';

  @override
  String get languageNameDe => 'немецкий';

  @override
  String get languageNamePt => 'португальский';

  @override
  String get languageNameAr => 'арабский';

  @override
  String requestTimeout(String error) {
    return 'Превышено время ожидания запроса: сервер не ответил вовремя. Проверьте сетевое подключение или повторите попытку позже. Подробности: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'Ошибка сетевого подключения: не удалось связаться с сервером. Проверьте подключение к сети. Подробности: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'Ошибка защищённого соединения: сбой SSL/TLS-подтверждения. Проверьте системное время и параметры сети. Подробности: $error';
  }

  @override
  String connectionError(String error) {
    return 'Ошибка соединения: обнаружена проблема с сетью. Проверьте сетевые настройки. Подробности: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'Ошибка протокола HTTP: запрос не удалось обработать. Повторите попытку позже. Подробности: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'Ошибка сетевого обмена: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return 'Файл «$fileName» не существует или был удалён';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return 'Файл «$fileName» ($fileSize) слишком велик для обработки';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return 'Ошибка обработки файла «$fileName»: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return 'Файл: $fileName ($fileSize)\nСодержимое:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return 'Вложение: $fileName ($fileSize, $mimeType) — не удалось прочитать содержимое';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return 'Вложение: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return 'Общий размер вложений превышает лимит $limit МБ';
  }

  @override
  String get providerInvalidResponseFormat => 'API вернул недопустимый формат ответа';

  @override
  String providerApiError(String message, int statusCode) {
    return 'Ошибка API: $message (код состояния: $statusCode)';
  }

  @override
  String get providerUser => 'Пользователь';

  @override
  String get providerAi => 'ИИ';

  @override
  String get providerTitleGenSystemPrompt => 'Создайте короткий и точный заголовок на русском языке на основе языка пользователя и содержания диалога. Не более 15 слов. Верните только заголовок без кавычек и другого форматирования.';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return 'Создайте короткий заголовок на русском языке на основе содержания диалога:\n\n$conversationSummary';
  }

  @override
  String get platformAndModel => 'Платформы и модели';

  @override
  String get addPlatform => 'Добавить платформу';

  @override
  String get platformNamePlaceholder => 'Название платформы';

  @override
  String get endpointPlaceholder => 'URL эндпоинта API';

  @override
  String get current => 'Текущая';

  @override
  String get refreshModels => 'Обновить модели';

  @override
  String get noModelsAvailable => 'Нет доступных моделей';

  @override
  String get noModelSelected => 'Модель не выбрана';

  @override
  String get modelsRefreshed => 'Список моделей обновлён';

  @override
  String refreshModelsError(String error) {
    return 'Не удалось обновить список моделей: $error';
  }

  @override
  String get deletePlatform => 'Удалить платформу';

  @override
  String deletePlatformConfirm(String name) {
    return 'Удалить платформу «$name»?';
  }

  @override
  String get add => 'Добавить';

  @override
  String get exportConversation => 'Экспорт диалога';

  @override
  String get exportFormat => 'Формат экспорта';

  @override
  String get exportFormatTxt => 'Обычный текст (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => 'Диалог экспортирован';

  @override
  String get exportConversationFailed => 'Ошибка экспорта диалога';

  @override
  String exportConversationError(String error) {
    return 'Не удалось экспортировать диалог: $error';
  }

  @override
  String get exportConversationTitle => 'Название диалога: ';

  @override
  String get exportCreatedTime => 'Время создания: ';

  @override
  String get exportUpdatedTime => 'Время обновления: ';

  @override
  String get exportMessageCount => 'Количество сообщений: ';

  @override
  String get exportReasoningProcess => '[Процесс рассуждения]';

  @override
  String exportAttachments(int count) {
    return '[Вложений: $count]';
  }

  @override
  String get exportBytes => 'байт';

  @override
  String get exportConversationNotFound => 'Диалог не найден';

  @override
  String get exportThinkingProcess => 'Процесс рассуждения';

  @override
  String get exportAttachmentsLabel => 'Вложения';

  @override
  String get notificationSettings => 'Уведомления';

  @override
  String get enableNotification => 'Включить уведомления';

  @override
  String get enableNotificationDesc => 'Отправлять уведомление по завершении генерации ответа ИИ';

  @override
  String get dataManagement => 'Управление данными';

  @override
  String get liveUpdateAIResponse => 'Ответ';

  @override
  String get enableLiveUpdate => 'Живые обновления';

  @override
  String get enableLiveUpdateDesc => 'Отображать уведомления Android 16+ с живым обновлением во время генерации ответа';

  @override
  String get liveUpdateThinking => 'Размышление…';

  @override
  String get liveUpdateThinkingShort => 'Мышление';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title: готово';
  }

  @override
  String get liveUpdateCompleted => 'Ответ готов';

  @override
  String get liveUpdateCompletedShort => 'Готово';

  @override
  String get liveUpdatePermissionTitle => 'Требуется разрешение на живые обновления';

  @override
  String get liveUpdatePermissionDesc => 'Уведомления с живым обновлением отключены. Нажмите, чтобы открыть системные настройки';

  @override
  String get languageChanged => 'Язык изменён';

  @override
  String get restartAppToApplyLanguage => 'Перезапустите приложение, чтобы применить новый язык интерфейса';

  @override
  String get copyMessage => 'Скопировать сообщение';

  @override
  String get copySuccess => 'Скопировано в буфер обмена';

  @override
  String copyError(String error) {
    return 'Ошибка копирования: $error';
  }

  @override
  String get copyCode => 'Копировать';

  @override
  String get copied => 'Скопировано';

  @override
  String get downloadCode => 'Скачать';

  @override
  String get downloadCodeSuccess => 'Код сохранён';

  @override
  String get downloadCodeFailed => 'Не удалось сохранить код';

  @override
  String get aiResponseDisclaimer => 'Контент создан ИИ и носит справочный характер; проверяйте важную информацию';

  @override
  String get credits => 'Благодарности';

  @override
  String get creditsMainDeveloper => 'Ведущий разработчик';

  @override
  String get creditsAppImprovementSuggestions => 'Предложения по продукту';

  @override
  String get creditsAppImprovementAndCode => 'Улучшение функций и код';

  @override
  String get creditsBugTestingAndCode => 'Тестирование и код';

  @override
  String get creditsDescription => 'Искренняя благодарность следующим участникам проекта:';

  @override
  String get contributors => 'Участники';

  @override
  String get editMessage => 'Редактировать сообщение';

  @override
  String get regenerateResponse => 'Сгенерировать заново';

  @override
  String get resubmit => 'Отправить повторно';

  @override
  String get editMessageHint => 'Измените текст сообщения';

  @override
  String get confirmEdit => 'Сохранить изменения';

  @override
  String get editMessageDialogTitle => 'Редактировать сообщение';

  @override
  String get regenerateConfirm => 'Сгенерировать этот ответ заново?';

  @override
  String get continueGeneration => 'Продолжить генерацию';

  @override
  String get continueGenerationPrompt => 'Продолжите предыдущий ответ ассистента с того места, на котором он остановился. Не повторяйте уже написанный текст.';

  @override
  String get forkConversation => 'Создать ветку отсюда';

  @override
  String get deleteMessage => 'Удалить сообщение';

  @override
  String get deleteMessageConfirm => 'Удалить это сообщение?';

  @override
  String get messageOptions => 'Действия с сообщением';

  @override
  String get presetIssuesTitle => 'Проблемы загрузки пресетов';

  @override
  String presetIssuesCount(int count) {
    return 'Проблем: $count — нажмите для просмотра';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return 'Встроенный файл пресетов не найден (проверены локали: $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'Файл пользовательских пресетов JSON повреждён; резервная копия сохранена в $backup';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return 'Отсутствует файл карточки персонажа: $name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return 'Не удалось прочитать файл карточки персонажа: $name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return 'Файл Справочника мира отсутствует или повреждён: $name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return 'Не удалось прочитать запись пользовательского пресета: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return 'Не удалось сохранить пользовательские пресеты: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return 'Не удалось создать резервную копию пресетов старой версии; перенос пропущен: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return 'Файл пользовательских пресетов JSON повреждён, а резервное копирование не удалось: $detail';
  }

  @override
  String get presetBrokenLabel => 'Файл отсутствует';

  @override
  String presetBrokenReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get presetUnavailableTitle => 'Персонаж недоступен';

  @override
  String get presetUnavailableMessage => 'Пресет персонажа, используемый в этом диалоге, отсутствует или был удалён.';

  @override
  String get presetDisableAndSend => 'Отключить ролевой режим и отправить';

  @override
  String get presetUnavailableBadge => 'Персонаж недоступен';

  @override
  String get builtInPresets => 'Встроенные пресеты';

  @override
  String get userPresets => 'Пользовательские пресеты';

  @override
  String get noPresetsAvailable => 'Нет доступных пресетов';

  @override
  String get importXmlHint => 'Нажмите кнопку «+» в правом верхнем углу, чтобы импортировать файлы пресетов';

  @override
  String get importPresetDialogTitle => 'Импорт пресета';

  @override
  String get presetNamePlaceholder => 'Название пресета';

  @override
  String get descriptionPlaceholder => 'Описание';

  @override
  String get authorPlaceholder => 'Автор';

  @override
  String get importButton => 'Импортировать';

  @override
  String get presetImportErrorTitle => 'Ошибка импорта карточки персонажа';

  @override
  String get presetImportErrorEmpty => 'Файл пуст.';

  @override
  String get presetImportErrorTooLarge => 'Размер файла превышает лимит 200 КБ.';

  @override
  String get presetImportErrorInvalidUtf8 => 'Файл не содержит корректный текст в кодировке UTF-8.';

  @override
  String get presetImportErrorInvalidXml => 'Некорректная структура XML.';

  @override
  String get presetImportErrorInvalidRoot => 'Корневым элементом должен быть <system_instruction>.';

  @override
  String get presetImportWarningNameMissing => 'Тег <role_name> не найден; будет использовано имя файла.';

  @override
  String get presetImportDuplicateTitle => 'Карточка персонажа уже существует';

  @override
  String presetImportDuplicateMessage(String name) {
    return 'Карточка «$name» уже существует. Импортировать всё равно?';
  }

  @override
  String get presetImportAnyway => 'Импортировать всё равно';

  @override
  String get presetIconLabel => 'Значок';

  @override
  String get presetVersionPlaceholder => 'Версия';

  @override
  String get presetLanguageLabel => 'Язык';

  @override
  String get presetLanguageAny => 'Любой';

  @override
  String get presetTagsLabel => 'Теги';

  @override
  String get presetLengthLabel => 'Объём';

  @override
  String get presetTagsPlaceholder => 'Теги (через запятую)';

  @override
  String get presetFilterAll => 'Все';

  @override
  String get presetFilterNoResults => 'Нет пресетов, соответствующих фильтру';

  @override
  String get presetDuplicate => 'Копировать в «Мои пресеты»';

  @override
  String get presetDuplicateSuffix => ' (копия)';

  @override
  String get presetExport => 'Экспортировать карточку';

  @override
  String get presetExportSuccess => 'Экспортировано';

  @override
  String get presetExportFailed => 'Ошибка экспорта';

  @override
  String get includePresetCard => 'Включить содержимое карточки персонажа';

  @override
  String get includePresetCardHint => 'Может содержать пользовательские или конфиденциальные данные; действует только для форматов JSON и LumenFlow';

  @override
  String get importPresetSnapshotTitle => 'Импорт карточки персонажа';

  @override
  String importPresetSnapshotMessage(String name) {
    return 'Импортировать карточку персонажа «$name»?';
  }

  @override
  String presetTokenEstimate(int count) {
    return 'Около $count токенов';
  }

  @override
  String get presetTokenWarning => 'Более 4000 токенов: передаётся в каждом раунде и может увеличить расход контекста.';

  @override
  String get presetTokenStrongWarning => 'Более 8000 токенов: рекомендуется сократить пресет для снижения расхода токенов и задержки.';

  @override
  String get deletePresetDialogTitle => 'Удалить пресет';

  @override
  String deletePresetConfirm(String presetName) {
    return 'Удалить пресет «$presetName»?';
  }

  @override
  String importFailedError(String error) {
    return 'Ошибка импорта: $error';
  }

  @override
  String deleteFailedError(String error) {
    return 'Ошибка удаления: $error';
  }

  @override
  String get filePathError => 'Не удалось получить путь к файлу';

  @override
  String get unsupportedFileType => 'Неподдерживаемый тип файла';

  @override
  String get authorLabel => 'Автор:';

  @override
  String get versionLabel => 'Версия:';

  @override
  String loadPresetsFailed(String error) {
    return 'Не удалось загрузить пресеты: $error';
  }

  @override
  String get currentTime => 'Ниже указано текущее время; не сообщайте его по собственной инициативе, если пользователь не спрашивает:';

  @override
  String get chatBackground => 'Фон диалога';

  @override
  String get selectBackgroundImage => 'Выбрать фоновое изображение';

  @override
  String get changeBackgroundImage => 'Изменить фоновое изображение';

  @override
  String get selectBackgroundImageDesc => 'Установите собственное фоновое изображение для диалогов';

  @override
  String get currentBackgroundImage => 'Фоновое изображение установлено';

  @override
  String get clear => 'Очистить';

  @override
  String get backgroundOpacity => 'Непрозрачность фона';

  @override
  String get backgroundOpacityDesc => 'Настройка непрозрачности фонового изображения';

  @override
  String get selectImageFailed => 'Не удалось выбрать изображение';

  @override
  String get clearBackgroundImage => 'Удалить фоновое изображение';

  @override
  String get clearBackgroundImageConfirm => 'Удалить текущее фоновое изображение?';

  @override
  String get birthday => 'День рождения';

  @override
  String get birthdayHint => 'Выберите дату рождения';

  @override
  String get selectBirthday => 'Выбор даты рождения';

  @override
  String get toolManagement => 'Управление инструментами';

  @override
  String get promptTools => 'Инструменты';

  @override
  String get addTimeToPrompt => 'Время';

  @override
  String get addTimeToPromptDesc => 'Получение текущей даты и времени';

  @override
  String get builtinCalculator => 'Калькулятор';

  @override
  String get builtinCalculatorDesc => 'Выполнение математических и арифметических вычислений';

  @override
  String get builtinTextTools => 'Инструменты текста';

  @override
  String get builtinTextToolsDesc => 'Сравнение различий в текстах и подсчёт статистики';

  @override
  String get builtinDateMath => 'Расчёты с датами';

  @override
  String get builtinDateMathDesc => 'Разница между датами, прибавление интервалов и определение дня недели';

  @override
  String get builtinLunarCalendar => 'Лунный календарь';

  @override
  String get builtinLunarCalendarDesc => 'Преобразование дат между григорианским и китайским лунным календарём';

  @override
  String get builtinUserProfile => 'Профиль пользователя';

  @override
  String get builtinUserProfileDesc => 'Разрешить модели считывать ваши имя, пол и дату рождения по запросу';

  @override
  String get builtinUnitConvert => 'Конвертер единиц';

  @override
  String get builtinUnitConvertDesc => 'Преобразование основных единиц длины, массы, температуры и других величин';

  @override
  String get builtinCurrencyConvert => 'Конвертер валют';

  @override
  String get builtinCurrencyConvertDesc => 'Сравнение и пересчёт валют по ежедневным курсам UnionPay, Visa и Mastercard';

  @override
  String get worldInfo => 'Справочник мира';

  @override
  String get worldInfoBackground => 'Фон мира';

  @override
  String get worldInfoInjectionNotice => 'Ниже приведены фоновые сведения из Справочника мира, а не сообщение пользователя. Используйте их естественно и не повторяйте дословно.';

  @override
  String get worldInfoEntryPriorityLabel => 'Приоритет';

  @override
  String get worldInfoEntryGroupLabel => 'Группа';

  @override
  String get worldInfoEntryProbabilityLabel => 'Вероятность';

  @override
  String get worldInfoEntryStickyLabel => 'Закрепление';

  @override
  String get worldInfoEntryCooldownLabel => 'Перезарядка';

  @override
  String get worldInfoEntryRecursionLabel => 'Рекурсия';

  @override
  String get worldInfoCategoryCharacter => 'Персонаж';

  @override
  String get worldInfoCategoryLocation => 'Локация';

  @override
  String get worldInfoCategoryItem => 'Предмет';

  @override
  String get worldInfoCategoryRule => 'Правило';

  @override
  String get worldInfoCategoryEvent => 'Событие';

  @override
  String get worldInfoCategoryLore => 'Предания';

  @override
  String get worldInfoCategoryOther => 'Другое';

  @override
  String get worldInfoMatchSubstring => 'Подстрока';

  @override
  String get worldInfoMatchWord => 'Слово';

  @override
  String get worldInfoMatchRegex => 'Регулярное выражение';

  @override
  String get worldInfoPositionSystem => 'Системный промпт';

  @override
  String get worldInfoPositionBeforePreset => 'До карточки персонажа';

  @override
  String get worldInfoPositionAfterPreset => 'После карточки персонажа';

  @override
  String get worldInfoPositionAtDepth => 'На глубине диалога';

  @override
  String get worldInfoSkipDisabled => 'Отключено';

  @override
  String get worldInfoSkipNoPrimaryKey => 'Основной ключ не совпал';

  @override
  String get worldInfoSkipMissingSecondaryKey => 'Дополнительный ключ не совпал';

  @override
  String get worldInfoSkipCooldown => 'Перезарядка';

  @override
  String get worldInfoSkipProbability => 'Не прошла проверка вероятности';

  @override
  String get worldInfoSkipGroup => 'В группе уже активна другая запись';

  @override
  String get worldInfoSkipBudget => 'Превышен бюджет токенов записей';

  @override
  String get worldInfoTestText => 'Тестовый текст';

  @override
  String get worldInfoMatched => 'Сработавшие записи';

  @override
  String get worldInfoUnmatched => 'Неактивные записи';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return 'Фон: $background · Записи: $entry · Всего: $total токенов';
  }

  @override
  String get worldInfoNoMatches => 'Совпадений не найдено';

  @override
  String get lumenflowInvalidArchive => 'Недопустимый архив LumenFlow';

  @override
  String get lumenflowMissingCharacter => 'В архиве LumenFlow отсутствует файл карточки персонажа';

  @override
  String get lumenflowWorldInfoInvalid => 'Файл Справочника мира недопустим или повреждён';

  @override
  String get lumenflowAvatarInvalid => 'Изображение аватара недопустимо или повреждено';

  @override
  String get lumenflowIllustrationInvalid => 'Изображение иллюстрации недопустимо или повреждено';

  @override
  String get lumenflowLegacyUnsupported => 'Устаревший формат LumenFlow не поддерживается';

  @override
  String get presetSectionWorldviewBackground => 'Мировоззрение и предыстория';

  @override
  String get presetSectionAppearance => 'Внешность и черты';

  @override
  String get presetSectionPersonality => 'Характер и психология';

  @override
  String get presetSectionAddressing => 'Правила обращения';

  @override
  String get presetSectionLinguistic => 'Стиль речи';

  @override
  String get presetSectionBehavior => 'Поведение и повествование';

  @override
  String get presetSectionInteraction => 'Стратегия взаимодействия';

  @override
  String get presetSectionInternalMonologue => 'Внутренний монолог';

  @override
  String get presetSectionEmotionalDepth => 'Эмоциональная глубина';

  @override
  String get presetSectionKnowledgeFilter => 'Границы знаний';

  @override
  String get presetSectionNegativeConstraints => 'Запреты и ограничения';

  @override
  String get presetSectionExampleDialogue => 'Примеры диалогов';

  @override
  String get presetSectionUserProfile => 'Профиль пользователя';

  @override
  String get presetDetailNoWorldInfo => 'Для этой карточки персонажа Справочник мира не настроен.';

  @override
  String get presetDetailNoIllustration => 'Нет иллюстрации';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return 'Записей: $entries · Глубина сканирования: $scanDepth · Бюджет: $budget токенов';
  }

  @override
  String get providersAndModels => 'Провайдеры и модели';

  @override
  String get conversationAndMemory => 'Диалоги и память';

  @override
  String get appearanceAndLanguage => 'Оформление и язык';

  @override
  String get notificationsDataAbout => 'Система и данные';

  @override
  String get characters => 'Персонажи';

  @override
  String get mcpServers => 'Серверы MCP';

  @override
  String get addMcpServer => 'Добавить сервер MCP';

  @override
  String get deleteMcpServer => 'Удалить сервер MCP';

  @override
  String get mcpServerName => 'Название сервера';

  @override
  String get mcpServerUrl => 'URL сервера';

  @override
  String get mcpTestConnection => 'Проверить подключение';

  @override
  String mcpConnectedToolsCount(int count) {
    return 'Подключено, найдено инструментов: $count';
  }

  @override
  String get mcpNoToolsReturned => 'Подключено, инструменты не возвращены';

  @override
  String get mcpInvalidConfig => 'Укажите название и корректный URL';

  @override
  String get mcpHeadersTitle => 'Заголовки запроса';

  @override
  String get addHeader => 'Добавить заголовок';

  @override
  String get headerKeyPlaceholder => 'Ключ (например, Authorization)';

  @override
  String get headerValuePlaceholder => 'Значение';

  @override
  String get mcpPlatformSupported => 'Активная платформа поддерживает вызов инструментов через серверы MCP по протоколу HTTP / SSE.';

  @override
  String get mcpPlatformUnsupported => 'Активная платформа не поддерживает вызов инструментов.';

  @override
  String get inspectorMemoryAndLore => 'Память и Справочник мира';

  @override
  String get worldInfoTriggerTest => 'Тест срабатывания';

  @override
  String get startChat => 'Начать диалог';

  @override
  String get editPreset => 'Изменить пресет';

  @override
  String get enablePlatform => 'Сделать активным провайдером';

  @override
  String get availableModels => 'Доступные модели';

  @override
  String get defaultModelLabel => 'Модель по умолчанию';

  @override
  String get userProfileSummarySubtitle => 'Профиль, пол и день рождения';

  @override
  String get pinnedConversations => 'Закреплённые';

  @override
  String get recentConversations => 'Недавние';

  @override
  String get exportAction => 'Экспорт';

  @override
  String get presetOverview => 'Персонаж';

  @override
  String get worldInfoSkipStageLocked => 'Этап не открыт';

  @override
  String get worldInfoSkipMetricLocked => 'Условие показателя не выполнено';

  @override
  String presetIssueGrowthInvalid(String name) {
    return 'Конфигурация развития для «$name» недопустима или повреждена; карточка загружена как обычная';
  }

  @override
  String get lumenflowGrowthInvalid => 'Файл конфигурации развития недопустим или повреждён и будет пропущен';

  @override
  String get lumenflowStageImagesInvalid => 'Некоторые изображения этапов недопустимы или повреждены и будут пропущены';

  @override
  String get growthBadgeLabel => 'Развитие';

  @override
  String growthStageSummary(int count) {
    return 'Развитие · Этапов: $count';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return 'Развитие · Этапов: $count · Ветвление';
  }

  @override
  String get growthEndingBadge => 'Финал';

  @override
  String get growthCustomNickname => 'Особое обращение';

  @override
  String get growthMetricsSection => 'Показатели развития';

  @override
  String get growthMilestonesSection => 'Вехи развития';

  @override
  String get growthMilestonesEmpty => 'Вехи ещё не достигнуты; прогресс обновляется автоматически в ходе диалога.';

  @override
  String get growthControlsSection => 'Управление развитием';

  @override
  String get growthSwitchStage => 'Сменить этап';

  @override
  String get growthSwitchStageTitle => 'Выбор этапа';

  @override
  String get growthLockAuto => 'Заблокировать авторазвитие';

  @override
  String get growthLockAutoDesc => 'Оставаться на текущем этапе и приостановить автоматические переходы';

  @override
  String get growthResetAction => 'Сбросить развитие в этом диалоге';

  @override
  String get growthResetTitle => 'Сброс прогресса развития';

  @override
  String get growthResetConfirm => 'Сбросить этап, показатели развития и вехи для этого диалога? Сообщения сохранятся.';

  @override
  String get growthMemoryCompressionOffHint => 'Для автоматического развития необходимо включить «Сжатие памяти». Этапы по-прежнему можно переключать вручную.';

  @override
  String growthStageChangedBanner(String stage) {
    return 'Смена этапа · Открыт этап «$stage»';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · Открыт этап «$stage»';
  }

  @override
  String get growthSpoilerToggle => 'Показать полное развитие и скрытые сведения';

  @override
  String get growthStagesOverview => 'Этапы развития';

  @override
  String growthHiddenLoreCount(int count) {
    return 'Скрытых записей для открытия в этом диалоге: $count';
  }

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return 'Открыто $unlocked из $total';
  }

  @override
  String get growthSimulatorStage => 'Имитация этапа';

  @override
  String get growthPlaythroughNote => 'Прогресс развития сохраняется отдельно для каждого диалога; новые диалоги начинаются с начального этапа.';

  @override
  String get growthManualSwitchReason => 'Ручное переключение этапа';

  @override
  String get growthLockedBadge => 'Закрыто';

  @override
  String get builtinWebSearch => 'Веб-поиск и чтение страниц';

  @override
  String get builtinWebSearchDesc => 'Выполняет поиск в сети через настроенные поисковые системы и извлекает основной текст страниц';

  @override
  String get studioCreateCharacterCard => 'Новая карточка персонажа';

  @override
  String get studioImportCharacterCard => 'Импорт карточки персонажа (.lumenflow / XML / TXT)';

  @override
  String get studioTitleNew => 'Студия персонажей';

  @override
  String get studioTitleEdit => 'Редактирование карточки персонажа';

  @override
  String get studioDraftsButton => 'Черновики';

  @override
  String get studioTabCharacter => 'Карточка';

  @override
  String get studioTabWorldInfo => 'Мир';

  @override
  String get studioTabGrowth => 'Развитие';

  @override
  String get studioTabMeta => 'Ресурсы';

  @override
  String get studioTabPreview => 'Экспорт';

  @override
  String get studioEmptyContentTitle => 'Пустое содержимое';

  @override
  String get studioEmptyContentMessage => 'Сначала заполните поля персонажа или исходный текст промпта.';

  @override
  String get studioExportInvalidTitle => 'Невозможно экспортировать .lumenflow';

  @override
  String get studioExportInvalidMessage => 'Сначала создайте корректную XML-карточку персонажа с тегом <system_instruction>.';

  @override
  String get studioExportFailedTitle => 'Ошибка экспорта';

  @override
  String get studioUnnamedCharacter => 'Безымянный персонаж';

  @override
  String studioDraftsTitle(Object count) {
    return 'Локальные черновики ($count)';
  }

  @override
  String get studioNewBlankCard => 'Новая пустая карточка';

  @override
  String get studioNoDrafts => 'Сохранённых черновиков пока нет. Черновики сохраняются автоматически во время редактирования.';

  @override
  String get studioCurrentDraftSuffix => ' (текущий)';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return 'Обновлено $day.$month в $time';
  }

  @override
  String get studioEditModeSection => 'Режим редактирования';

  @override
  String get studioEditModeFooter => 'Структурированная форма автоматически формирует стандартный XML <system_instruction>; переключитесь в исходный режим для вставки или точной правки XML / TXT.';

  @override
  String get studioModeStructured => 'Структурированная форма';

  @override
  String get studioModeRaw => 'Исходный XML / TXT';

  @override
  String get studioRawSourceSection => 'Исходный текст промпта';

  @override
  String get studioRawSourceLabel => 'Тело XML / TXT';

  @override
  String get studioMetaCoreSection => 'Основная информация (Meta)';

  @override
  String get studioRoleNameLabel => 'Имя персонажа';

  @override
  String get studioRoleNamePlaceholder => 'Например, Лу Яо';

  @override
  String get studioRoleNameEnLabel => 'Английское имя / псевдоним (необязательно)';

  @override
  String get studioRoleNameEnPlaceholder => 'Например, Aria';

  @override
  String get studioIdentityLabel => 'Идентичность';

  @override
  String get studioIdentityPlaceholder => 'Краткое описание роли, профессии или отношения к пользователю';

  @override
  String get studioPhilosophyLabel => 'Ключевое кредо';

  @override
  String get studioPhilosophyPlaceholder => 'Основные убеждения, принципы или внутренняя мотивация';

  @override
  String get studioAppearancePersonalitySection => 'Внешность и характер';

  @override
  String get studioAppearanceLabel => 'Внешность (<appearance_traits>)';

  @override
  String get studioAppearancePlaceholder => 'Волосы, глаза, одежда, манера держаться и визуальные детали';

  @override
  String get studioPersonalityLabel => 'Логика характера (<personality_logic>)';

  @override
  String get studioPersonalityPlaceholder => 'Основные черты, контрасты, эмоциональные триггеры, мотивы';

  @override
  String get studioSpeechInteractionSection => 'Речь и взаимодействие';

  @override
  String get studioAddressingLabel => 'Обращение (<addressing_protocol>)';

  @override
  String get studioAddressingPlaceholder => 'Самообозначение и способы обращения к пользователю';

  @override
  String get studioLinguisticLabel => 'Стиль речи (<linguistic_style>)';

  @override
  String get studioLinguisticPlaceholder => 'Характерные фразы, ритм, лексика, особенности пунктуации';

  @override
  String get studioBehaviorLabel => 'Поведение и повествование (<behavior_narrative_rules>)';

  @override
  String get studioBehaviorPlaceholder => 'Стиль описания действий, перспектива повествования, темп';

  @override
  String get studioInteractionLabel => 'Стратегия взаимодействия (<interaction_strategy>)';

  @override
  String get studioInteractionPlaceholder => 'Как персонаж отвечает на вопросы, поддерживает или развивает диалог';

  @override
  String get studioAdvancedSection => 'Расширенная психология и ограничения (необязательно)';

  @override
  String get studioAdvancedCollapse => 'Скрыть расширенные теги';

  @override
  String get studioAdvancedExpand => 'Показать внутренний монолог / эмоциональную глубину / знания / ограничения';

  @override
  String get studioInternalMonologueLabel => 'Внутренний монолог (<internal_monologue>)';

  @override
  String get studioInternalMonologuePlaceholder => 'Необязательно: формат отображения внутренних мыслей';

  @override
  String get studioEmotionalDepthLabel => 'Эмоциональная глубина (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => 'Необязательно: многослойность эмоций и уязвимость';

  @override
  String get studioKnowledgeFilterLabel => 'Границы знаний (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => 'Необязательно: что персонаж знает и чего не знает';

  @override
  String get studioNegativeConstraintsLabel => 'Ограничения (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => 'Необязательно: запрет выхода из образа (OOC), запрет говорить за пользователя и т. д.';

  @override
  String get studioExampleSection => 'Примеры диалогов';

  @override
  String get studioExampleLabel => 'Примеры диалогов (<example_dialogue>)';

  @override
  String get studioExamplePlaceholder => 'Укажите 1–3 показательных обмена репликами для закрепления тона и стиля';

  @override
  String get studioMetaProfileSection => 'Метаданные карточки';

  @override
  String get studioVisualAssetsSection => 'Аватар и иллюстрация';

  @override
  String get studioVisualAssetsFooter => 'Поддерживаются PNG, JPG и WebP. Изображения автоматически оптимизируются (1:1 для аватара, вертикальный PNG с прозрачностью для иллюстрации).';

  @override
  String get studioAvatarTitle => 'Аватар';

  @override
  String get studioIllustrationTitle => 'Иллюстрация';

  @override
  String get studioAssetSet => 'Задано';

  @override
  String get studioAssetUnset => 'Не задано';

  @override
  String get studioPickImage => 'Выбрать изображение';

  @override
  String get studioReplaceImage => 'Заменить';

  @override
  String get studioWorldInfoSwitchSection => 'Справочник мира';

  @override
  String get studioWorldInfoSwitchFooter => 'Включает файл world_info.json в карточку для динамического добавления сведений о мире по ключевым словам.';

  @override
  String get studioWorldInfoEnable => 'Включить Справочник мира';

  @override
  String get studioWorldInfoGlobalSection => 'Общий фон и бюджет';

  @override
  String get studioWorldInfoBgLabel => 'Фон мира (передаётся всегда)';

  @override
  String get studioWorldInfoBgPlaceholder => 'Атмосфера сеттинга, эпоха, базовые законы мира и т. д.';

  @override
  String get studioWorldInfoScanDepth => 'Глубина сканирования';

  @override
  String get studioWorldInfoBudget => 'Бюджет токенов';

  @override
  String get studioWorldInfoMinAct => 'Мин. активных';

  @override
  String get studioWorldInfoRecDepth => 'Рекурсия';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return 'Записи Справочника мира ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'Поиск по заголовку, ключам или тексту…';

  @override
  String get studioWorldInfoAddEntry => 'Добавить запись';

  @override
  String get studioWorldInfoEmptyEntries => 'Записей Справочника мира пока нет. Нажмите «Добавить запись», чтобы создать первую.';

  @override
  String get studioWorldInfoNoMatch => 'Подходящие записи не найдены.';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return 'Ключи: $keys · Приоритет $priority';
  }

  @override
  String get studioWorldInfoTestSection => 'Проверка срабатывания';

  @override
  String get studioWorldInfoTestPlaceholder => 'Введите пример текста диалога для проверки сработавших записей…';

  @override
  String get studioWorldInfoTestRun => 'Проверить';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return 'Совпадений: $count · ~$tokens токенов';
  }

  @override
  String get studioWiEntryNewTitle => 'Новая запись Справочника мира';

  @override
  String get studioWiEntryEditTitle => 'Редактирование записи Справочника мира';

  @override
  String get studioWiEntryInvalidTitle => 'Невозможно сохранить запись';

  @override
  String get studioWiEntryInvalidMessage => 'Укажите хотя бы 1 ключевое слово и содержимое записи.';

  @override
  String get studioWiEntryTriggerSection => 'Триггеры и содержимое';

  @override
  String get studioWiEntryEnable => 'Включено';

  @override
  String get studioWiEntryTitleLabel => 'Заголовок';

  @override
  String get studioWiEntryTitlePlaceholder => 'Например, Законы Звёздного порта';

  @override
  String get studioWiEntryKeysLabel => 'Основные ключи (через запятую или с новой строки)';

  @override
  String get studioWiEntryKeysPlaceholder => 'звёздный порт, гавань, пропуск';

  @override
  String get studioWiEntrySecKeysLabel => 'Дополнительные ключи (необязательно, должны совпасть вместе с основным)';

  @override
  String get studioWiEntrySecKeysPlaceholder => 'Оставьте пустым, чтобы требовались только основные ключи';

  @override
  String get studioWiEntryContentLabel => 'Содержимое';

  @override
  String get studioWiEntryContentPlaceholder => 'Сведения о мире, добавляемые при совпадении ключевых слов';

  @override
  String get studioWiEntryMatchSection => 'Совпадение и позиция';

  @override
  String get studioWiEntryCategory => 'Категория';

  @override
  String get studioWiEntryMatchMode => 'Режим совпадения';

  @override
  String get studioWiMatchSubstring => 'Подстрока';

  @override
  String get studioWiMatchWord => 'Целое слово';

  @override
  String get studioWiMatchRegex => 'Регулярное выражение';

  @override
  String get studioWiEntryPosition => 'Позиция';

  @override
  String get studioWiPosBeforePreset => 'До карточки';

  @override
  String get studioWiPosAfterPreset => 'После карточки';

  @override
  String get studioWiPosAtDepth => 'На глубине';

  @override
  String get studioWiEntryCaseSensitive => 'Учитывать регистр';

  @override
  String get studioWiEntryRecursive => 'Разрешить рекурсивные срабатывания';

  @override
  String get studioWiEntryAdvancedSection => 'Расширенные параметры планирования';

  @override
  String get studioWiEntryPriority => 'Приоритет (выше — раньше)';

  @override
  String get studioWiEntryDepth => 'Глубина (от последнего сообщения)';

  @override
  String get studioWiEntryGroup => 'Группа взаимоисключения (макс. 1 активная запись в группе)';

  @override
  String get studioWiEntryGroupPlaceholder => 'Необязательно';

  @override
  String get studioWiEntryProbability => 'Вероятность (0–100)';

  @override
  String get studioWiEntrySticky => 'Раунды закрепления';

  @override
  String get studioWiEntryCooldown => 'Раунды перезарядки';

  @override
  String get studioWiCatCharacter => 'Персонаж';

  @override
  String get studioWiCatLocation => 'Локация';

  @override
  String get studioWiCatItem => 'Предмет';

  @override
  String get studioWiCatRule => 'Правило';

  @override
  String get studioWiCatEvent => 'Событие';

  @override
  String get studioWiCatLore => 'Предания';

  @override
  String get studioWiCatOther => 'Другое';

  @override
  String get studioGrowthSwitchSection => 'Развитие персонажа';

  @override
  String get studioGrowthSwitchFooter => 'Включает файл growth.json для отслеживания близости, пользовательских показателей и этапов отношений в каждом диалоге.';

  @override
  String get studioGrowthEnable => 'Включить систему развития';

  @override
  String get studioGrowthIntimacySection => 'Встроенная шкала близости';

  @override
  String get studioGrowthIntimacyLabel => 'Отображаемое название (по умолчанию «Близость»)';

  @override
  String get studioGrowthIntimacyLabelPh => 'Например, Доверие / Связь';

  @override
  String get studioGrowthIntimacyDesc => 'Семантическое описание (для модели)';

  @override
  String get studioGrowthIntimacyDescPh => 'Например, степень знакомства и доверия, не обязательно романтического';

  @override
  String get studioGrowthInitVal => 'Начальное (0–100)';

  @override
  String get studioGrowthMaxGain => 'Макс. +/раунд';

  @override
  String get studioGrowthMaxLoss => 'Макс. −/раунд';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return 'Пользовательские показатели ($count/$max)';
  }

  @override
  String get studioGrowthAddMetric => 'Добавить показатель';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return 'Этапы развития ($count/$max)';
  }

  @override
  String get studioGrowthAddStage => 'Добавить этап';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return 'Диапазон $min–$max · Нач. $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · Скрытый';

  @override
  String get studioGrowthStageInitialTag => 'Начальный';

  @override
  String get studioGrowthStageEndingTag => 'Финал';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID: $id · Переходов: $transitions$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · Аватар';

  @override
  String get studioGrowthStageIllustrationTag => ' · Иллюстрация';

  @override
  String get studioGrowthMetricNewTitle => 'Новый показатель';

  @override
  String get studioGrowthMetricEditTitle => 'Редактирование показателя';

  @override
  String get studioGrowthMetricInvalid => 'ID должен начинаться со строчной латинской буквы (только a-z, 0-9, _, кроме intimacy), а также требуется отображаемое название.';

  @override
  String get studioGrowthMetricDefSection => 'Описание показателя';

  @override
  String get studioGrowthMetricIdLabel => 'ID (строчными буквами)';

  @override
  String get studioGrowthMetricNameLabel => 'Отображаемое название';

  @override
  String get studioGrowthMetricNamePh => 'Доверие';

  @override
  String get studioGrowthMetricDescLabel => 'Описание (необязательно)';

  @override
  String get studioGrowthMetricDescPh => 'Уровень доверия к пользователю';

  @override
  String get studioGrowthMetricMinLabel => 'Мин.';

  @override
  String get studioGrowthMetricMaxLabel => 'Макс.';

  @override
  String get studioGrowthMetricInitLabel => 'Начальное';

  @override
  String get studioGrowthMetricHideSwitch => 'Скрывать значение от пользователя';

  @override
  String get studioGrowthStageNewTitle => 'Новый этап';

  @override
  String get studioGrowthStageEditTitle => 'Редактирование этапа';

  @override
  String get studioGrowthStageInvalid => 'ID этапа должен начинаться со строчной латинской буквы (только a-z, 0-9, _), а также требуется название этапа.';

  @override
  String get studioGrowthStageBasicSection => 'Сведения об этапе';

  @override
  String get studioGrowthStageIdLabel => 'ID этапа (строчными буквами)';

  @override
  String get studioGrowthStageNameLabel => 'Название этапа';

  @override
  String get studioGrowthStageNamePh => 'Первая встреча';

  @override
  String get studioGrowthStageSummaryLabel => 'Краткое описание';

  @override
  String get studioGrowthStageSummaryPh => 'Опишите состояние отношений на этом этапе';

  @override
  String get studioGrowthStageOverlayLabel => 'Наложение промпта';

  @override
  String get studioGrowthStageOverlayPh => 'Указания по поведению, добавляемые на этом этапе';

  @override
  String get studioGrowthStageSetInitial => 'Сделать начальным этапом';

  @override
  String get studioGrowthStageSetEnding => 'Сделать финальным этапом';

  @override
  String get studioGrowthStageAssetsSection => 'Оформление этапа (необязательно)';

  @override
  String get studioGrowthStagePickAvatar => 'Аватар этапа';

  @override
  String get studioGrowthStageChangeAvatar => 'Изменить аватар';

  @override
  String get studioGrowthStagePickIllustration => 'Иллюстрация этапа';

  @override
  String get studioGrowthStageChangeIllustration => 'Изменить иллюстрацию';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return 'Переходы ($count)';
  }

  @override
  String get studioGrowthStageTransitionDefault => 'Условие показателя';

  @override
  String get studioGrowthStageAddTransition => 'Добавить переход';

  @override
  String get studioGrowthDefaultStageName => 'Первая встреча';

  @override
  String get studioGrowthDefaultStageSummary => 'Первое знакомство и первые впечатления.';

  @override
  String get studioInvalidFormatTitle => 'Недопустимый формат';

  @override
  String get studioPreviewOverviewSection => 'Обзор карточки';

  @override
  String get studioAnonymousAuthor => 'Аноним';

  @override
  String get studioPreviewStatsSection => 'Размер и модули';

  @override
  String get studioPreviewStatsNotEnabled => 'Отключено';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return 'Записей: $count (~$tokens токенов)';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return 'Этапов: $stages · Показателей: $metrics (~$tokens токенов)';
  }

  @override
  String get studioPreviewVisualAssets => 'Визуальные ресурсы';

  @override
  String get studioPreviewHasAvatar => 'Аватар';

  @override
  String get studioPreviewNoAvatar => 'Нет аватара';

  @override
  String get studioPreviewHasIllustration => 'Иллюстрация';

  @override
  String get studioPreviewNoIllustration => 'Нет иллюстрации';

  @override
  String get studioPreviewSaveSection => 'Сохранение и экспорт';

  @override
  String get studioPreviewSaveUpdate => 'Сохранить изменения в библиотеку';

  @override
  String get studioPreviewSaveCreate => 'Сохранить в библиотеку';

  @override
  String get studioPreviewExportArchive => 'Экспортировать архив .lumenflow';

  @override
  String get studioPreviewSourceSection => 'Предпросмотр исходного кода';

  @override
  String get studioPreviewSourceCollapse => 'Скрыть исходный код';

  @override
  String get studioPreviewSourceExpand => 'Показать сгенерированный код карточки';

  @override
  String get studioWorldInfoNameLabel => 'Название Справочника мира';

  @override
  String get studioWorldInfoNamePlaceholder => 'Например, Хроники Звёздного порта';

  @override
  String get studioWorldInfoDescLabel => 'Описание (необязательно)';

  @override
  String get studioWorldInfoDescPlaceholder => 'Краткое описание этого справочника';

  @override
  String get studioWorldInfoImportJson => 'Импорт JSON';

  @override
  String get studioWorldInfoExportJson => 'Экспорт JSON';

  @override
  String get studioWorldInfoEnableAll => 'Включить все';

  @override
  String get studioWorldInfoDisableAll => 'Отключить все';

  @override
  String get studioWorldInfoFilterAll => 'Все';

  @override
  String get studioWorldInfoDuplicate => 'Дублировать';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return 'Фон $bg + Записи $entry = Всего $total токенов';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return 'Пропущено: $count ($reasons)';
  }

  @override
  String get studioWiEntryTagsLabel => 'Теги (через запятую, необязательно)';

  @override
  String get studioWiEntryTagsPlaceholder => 'основное, фракция, город';

  @override
  String get studioWiEntryRegexInvalid => 'Некорректное регулярное выражение в ключевых словах.';

  @override
  String get studioWiUnlockSection => 'Условие открытия по развитию (необязательно)';

  @override
  String get studioWiUnlockStagesLabel => 'Разрешённые ID этапов (через запятую)';

  @override
  String get studioWiUnlockStagesPh => 'Например, stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => 'Мин. близость';

  @override
  String get studioWiUnlockMaxIntimacy => 'Макс. близость';

  @override
  String get studioWiUnlockMetricsLabel => 'Условия показателей (по одному на строку: trust >= 40)';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => 'Скрывать от пользователя до открытия';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return 'Ошибка синтаксиса условий: $lines';
  }

  @override
  String get studioGrowthImportJson => 'Импорт JSON';

  @override
  String get studioGrowthExportJson => 'Экспорт JSON';

  @override
  String get studioGrowthValidationErrorTitle => 'Проблемы конфигурации развития';

  @override
  String get studioGrowthMetricMaxGainLabel => 'Макс. прирост / раунд';

  @override
  String get studioGrowthMetricMaxLossLabel => 'Макс. снижение / раунд';

  @override
  String get studioGrowthStageInitialRequired => 'Хотя бы 1 этап должен оставаться начальным.';

  @override
  String get studioGrowthTransitionNewTitle => 'Новый переход';

  @override
  String get studioGrowthTransitionEditTitle => 'Редактирование перехода';

  @override
  String get studioGrowthTransitionIdLabel => 'ID перехода (строчными буквами)';

  @override
  String get studioGrowthTransitionTargetLabel => 'Целевой этап';

  @override
  String get studioGrowthTransitionTitleLabel => 'Название вехи (необязательно)';

  @override
  String get studioGrowthTransitionTitlePh => 'Например, Откровенный разговор';

  @override
  String get studioGrowthTransitionPriorityLabel => 'Приоритет (выше — раньше)';

  @override
  String get studioGrowthTransitionReversible => 'Обратимый';

  @override
  String get studioGrowthTransitionConditionsLabel => 'Условия показателей (по одному на строку: intimacy >= 40)';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => 'Сюжетный триггер (необязательно)';

  @override
  String get studioGrowthTransitionNarrativePh => 'Например, решение довериться друг другу в критический момент';

  @override
  String get studioGrowthTransitionBeatLabel => 'Сценарный акцент перехода (необязательно)';

  @override
  String get studioGrowthTransitionBeatPh => 'Режиссёрская подсказка, добавляемая при переходе';

  @override
  String get studioGrowthTransitionInvalid => 'Укажите корректный ID строчными буквами, целевой этап и хотя бы одно условие показателя или сюжетный триггер.';

  @override
  String get studioGrowthTransitionNoTarget => 'Создайте как минимум 2 этапа перед добавлением перехода.';

  @override
  String get studioRawToStructuredConfirmTitle => 'Переключиться на структурированную форму?';

  @override
  String get studioRawToStructuredConfirmMessage => 'Текущий текст не соответствует стандартному XML <system_instruction> (или содержит синтаксические ошибки). При возврате будут сохранены прежние поля формы. Продолжить?';

  @override
  String get studioRawToStructuredConfirmAction => 'Переключить';

  @override
  String get studioWiPosSystem => 'Системный';

  @override
  String get studioCopySuffix => ' (копия)';

  @override
  String get studioWiMerge => 'Объединить';

  @override
  String studioWiMergeSuccess(int count) {
    return 'Объединено записей: $count';
  }

  @override
  String get studioWiSelectVisible => 'Выбрать все';

  @override
  String get studioWiClearSelection => 'Снять выделение';

  @override
  String get studioWiEnableSelected => 'Включить выбранные';

  @override
  String get studioWiDisableSelected => 'Отключить выбранные';

  @override
  String get studioWiDeleteSelected => 'Удалить выбранные';

  @override
  String studioWiSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get studioWiLimitError => 'Превышен лимит Справочника мира (макс. 500 записей, текст ≤ 4000 символов, ≤ 20 ключей, регулярное выражение ≤ 200 символов, группа ≤ 64 символов).';

  @override
  String get studioWiKeysRegexLabel => 'Основные ключи (регулярные выражения, по одному на строку)';

  @override
  String get studioWiSecondaryRegexLabel => 'Дополнительные ключи (регулярные выражения, по одному на строку, необязательно)';

  @override
  String get studioWiTestHint => 'По одному тестовому сообщению на строку; последняя строка — текущая.';

  @override
  String get studioWiTestStageLabel => 'Имитируемый этап';

  @override
  String get studioWiTestIntimacyLabel => 'Имитируемая близость';

  @override
  String get studioWiSkipDisabled => 'Отключено';

  @override
  String get studioWiSkipStageLocked => 'Этап закрыт';

  @override
  String get studioWiSkipMetricLocked => 'Показатель не достигнут';

  @override
  String get studioWiSkipNoPrimaryKey => 'Основной ключ не совпал';

  @override
  String get studioWiSkipMissingSecondaryKey => 'Нет дополнительного ключа';

  @override
  String get studioWiSkipCooldown => 'Перезарядка';

  @override
  String get studioWiSkipProbability => 'Вероятность не сработала';

  @override
  String get studioWiSkipGroup => 'Конфликт группы';

  @override
  String get studioWiSkipBudget => 'Превышен бюджет';

  @override
  String get studioDraftDuplicate => 'Дублировать';

  @override
  String get studioDraftRename => 'Переименовать';

  @override
  String get studioDraftRenameHint => 'Введите название черновика';

  @override
  String get studioImportFileAction => 'Загрузить .xml / .lumenflow в студию';

  @override
  String get studioDownloadXml => 'Скачать XML';

  @override
  String get studioCopyXml => 'Скопировать текст';

  @override
  String get studioCopied => 'Скопировано в буфер обмена';

  @override
  String get studioClearForm => 'Очистить форму';

  @override
  String get studioClearFormConfirm => 'Очистить все текущие поля, Справочник мира, конфигурацию развития и изображения? Это действие нельзя отменить.';

  @override
  String studioValidationFailed(String error) {
    return 'Ошибка проверки: $error';
  }

  @override
  String get studioGrowthTextTooLong => 'Превышена допустимая длина текста (название ≤ 80, описание ≤ 300, наложение ≤ 2000, название близости ≤ 40).';

  @override
  String get studioInvalidNumberError => 'Введите корректное целое число.';

  @override
  String get tokenUsageTitle => 'Использование токенов';

  @override
  String get tokenUsageEstimatedTitle => 'Использование токенов (оценка)';

  @override
  String get tokenUsageInputLabel => 'Вход';

  @override
  String get tokenUsageOutputLabel => 'Выход';

  @override
  String get tokenUsageTotalLabel => 'Всего';

  @override
  String tokenUsageCachedPart(String count) {
    return 'Кэш $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return 'Рассуждение $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return 'Вход $input · Выход $output · Всего $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '~$total токенов';
  }

  @override
  String get conversationModelSelectorTitle => 'Модель диалога';

  @override
  String get conversationModelBindingHint => 'Применяется только к этому диалогу; глобальная настройка по умолчанию не изменяется';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return 'Глобальная по умолчанию ($platform · $model)';
  }

  @override
  String get lumenflowPassphraseRequired => 'Эта резервная копия зашифрована. Введите кодовую фразу.';

  @override
  String get lumenflowInvalidPassphrase => 'Неверная кодовая фраза или повреждённый файл резервной копии.';

  @override
  String get backupPassphraseSetTitle => 'Задать кодовую фразу';

  @override
  String get backupPassphraseSetMessage => 'Задайте кодовую фразу для шифрования API-ключей и личных данных. Храните её в надёжном месте — при утере восстановить резервную копию будет невозможно.';

  @override
  String get backupPassphrasePlaceholder => 'Введите кодовую фразу (минимум 6 символов)';

  @override
  String get backupPassphraseConfirmPlaceholder => 'Подтвердите кодовую фразу';

  @override
  String get backupPassphraseTooShort => 'Кодовая фраза должна содержать не менее 6 символов.';

  @override
  String get backupPassphraseMismatch => 'Кодовые фразы не совпадают.';

  @override
  String get backupPassphraseEnterTitle => 'Введите кодовую фразу';

  @override
  String get backupPassphraseEnterMessage => 'Эта резервная копия зашифрована. Введите кодовую фразу шифрования, чтобы продолжить.';

  @override
  String get backupPassphraseEnterPlaceholder => 'Введите кодовую фразу';

  @override
  String get backupPassphraseEmpty => 'Введите кодовую фразу.';

  @override
  String get backupPassphraseUnlock => 'Разблокировать и продолжить';

  @override
  String get backupPassphraseEncryptAndExport => 'Зашифровать и экспортировать';

  @override
  String get skillsSectionTitle => 'Навыки ИИ';

  @override
  String get skillsSectionFooter => 'Импортируйте файлы SKILL.md или ZIP-пакеты навыков, чтобы ИИ мог автоматически подключать нужные сценарии и справочные материалы.';

  @override
  String get skillsImportAction => 'Импорт навыка (SKILL.md / ZIP)';

  @override
  String skillsImportSuccess(String name) {
    return 'Навык «$name» импортирован';
  }

  @override
  String get skillsImportFailed => 'Не удалось импортировать навык';

  @override
  String get skillsImportInvalidFormat => 'Недопустимый файл навыка. Импортируйте файл SKILL.md или ZIP-архив, содержащий SKILL.md.';

  @override
  String get skillsImportMissingSkillFile => 'В ZIP-архиве не найден файл SKILL.md.';

  @override
  String get skillsImportAmbiguousSkillFile => 'В ZIP-архиве найдено несколько файлов SKILL.md. Упаковывайте по одному навыку в архив.';

  @override
  String get skillsImportTooLarge => 'Размер файла навыка превышает лимит 10 МБ.';

  @override
  String get skillsImportUnsafePath => 'Пакет навыка содержит небезопасный путь к файлу и был отклонён.';

  @override
  String get skillsOverwriteTitle => 'Навык уже существует';

  @override
  String skillsOverwriteConfirm(String name) {
    return 'Навык с названием «$name» уже существует. Перезаписать его импортированной версией?';
  }

  @override
  String get skillsOverwriteAction => 'Перезаписать';

  @override
  String get skillsDeleteTitle => 'Удалить навык';

  @override
  String skillsDeleteConfirm(String name) {
    return 'Удалить навык «$name» и все вложенные справочные файлы? Это действие нельзя отменить.';
  }

  @override
  String skillsResourceCount(int count) {
    return 'Справочных файлов: $count';
  }

  @override
  String get skillsDetailResources => 'Вложенные материалы';

  @override
  String get skillsDetailInstructions => 'Инструкции навыка';

  @override
  String get accentColor => 'Акцентный цвет';

  @override
  String get accentColorDesc => 'Выберите акцентный цвет приложения; изменения применяются мгновенно';

  @override
  String get accentColorBlue => 'Синий';

  @override
  String get accentColorIndigo => 'Индиго';

  @override
  String get accentColorPurple => 'Фиолетовый';

  @override
  String get accentColorPink => 'Розовый';

  @override
  String get accentColorOrange => 'Оранжевый';

  @override
  String get accentColorGreen => 'Зелёный';

  @override
  String get accentColorTeal => 'Бирюзовый';

  @override
  String get accentColorGraphite => 'Графитовый';

  @override
  String get builtinShell => 'Команды терминала';

  @override
  String builtinShellDesc(String shells) {
    return 'Выполнение локальных команд в терминале с подтверждением перед каждым запуском ($shells)';
  }

  @override
  String get builtinShellUnavailable => 'Поддерживаемая оболочка не найдена (для Windows требуется PowerShell 7+ или Git Bash)';

  @override
  String get shellApprovalTitle => 'Выполнить команду в терминале?';

  @override
  String get shellApprovalShellLabel => 'Оболочка';

  @override
  String get shellApprovalCwdLabel => 'Рабочий каталог';

  @override
  String get shellApprovalCommandLabel => 'Команда';

  @override
  String get shellApprovalWarning => 'Эта команда будет выполнена на вашем устройстве. Внимательно проверьте её перед запуском.';

  @override
  String get shellApprovalRun => 'Выполнить';

  @override
  String get shellApprovalDeny => 'Отклонить';

  @override
  String get toolApprovalAllowOnce => 'Разрешить один раз';

  @override
  String get toolApprovalAllowConversation => 'Разрешить в этом чате';

  @override
  String get mcpApprovalTitle => 'Разрешить вызов внешнего инструмента?';

  @override
  String get mcpApprovalServerLabel => 'Сервер';

  @override
  String get mcpApprovalToolLabel => 'Инструмент';

  @override
  String get mcpApprovalRiskDestructive => 'Опасное действие';

  @override
  String get mcpApprovalRiskReadOnly => 'Только чтение';

  @override
  String get mcpApprovalRiskExternal => 'Внешний вызов';

  @override
  String get mcpApprovalWarning => 'Этот инструмент предоставлен внешним MCP-сервером. Проверьте параметры перед выполнением.';

  @override
  String get mcpApprovalDestructiveWarning => 'Этот инструмент отмечен как разрушительный и может удалить или перезаписать данные. Внимательно проверьте параметры.';

  @override
  String get phoneLinkTitle => 'Связь с телефоном';

  @override
  String get phoneLinkHostSection => 'Служба подключения на компьютере';

  @override
  String get phoneLinkLanOnlyNote => 'Поддерживается только прямое подключение в одной локальной сети (Wi-Fi) со сквозным шифрованием на базе обмена ключами X25519 и AES-256-GCM.';

  @override
  String get phoneLinkEnableHost => 'Включить службу подключения по ЛВС';

  @override
  String get phoneLinkEnableHostDesc => 'Позволяет мобильному устройству подключиться к текущему компьютеру по QR-коду или коду сопряжения';

  @override
  String phoneLinkHostRunning(String address) {
    return 'Служба активна · $address';
  }

  @override
  String get phoneLinkPairingSection => 'Сопряжение устройств';

  @override
  String get phoneLinkPairingCodeLabel => '6-значный одноразовый код сопряжения (действителен 5 мин)';

  @override
  String get phoneLinkRefreshCode => 'Сгенерировать код заново';

  @override
  String get phoneLinkPairedDevices => 'Сопряжённые устройства';

  @override
  String get phoneLinkNoPairedDevices => 'Сопряжённых устройств нет. Отсканируйте QR-код выше или введите 6-значный код сопряжения на мобильном устройстве.';

  @override
  String get phoneLinkConnected => 'Подключено';

  @override
  String get phoneLinkConnecting => 'Подключение…';

  @override
  String get phoneLinkDisconnected => 'Отключено';

  @override
  String get phoneLinkScanSection => 'Сопряжение по QR-коду';

  @override
  String get phoneLinkScanQr => 'Сканировать QR-код компьютера';

  @override
  String get phoneLinkScanHint => 'Наведите рамку на QR-код сопряжения в разделе «Связь с телефоном» на компьютере';

  @override
  String get phoneLinkInvalidQr => 'Не удалось распознать действительный QR-код сопряжения LumenFlow';

  @override
  String get phoneLinkManualSection => 'Ручное сопряжение';

  @override
  String get phoneLinkHostIpPlaceholder => 'Локальный IP-адрес компьютера (например, 192.168.1.10)';

  @override
  String get phoneLinkPortPlaceholder => 'Номер порта';

  @override
  String get phoneLinkCodePlaceholder => '6-значный код сопряжения';

  @override
  String get phoneLinkPairConnect => 'Сопрячь и подключиться';

  @override
  String get phoneLinkConnectedHostSection => 'Сопряжённый компьютер';

  @override
  String get phoneLinkConnect => 'Подключиться';

  @override
  String get phoneLinkDisconnect => 'Отключиться';

  @override
  String get phoneLinkUnpair => 'Разорвать сопряжение';

  @override
  String get phoneLinkRemoteSection => 'Совместная работа и удалённое выполнение';

  @override
  String get phoneLinkRemoteExecution => 'Выполнять диалоги на компьютере';

  @override
  String get phoneLinkRemoteExecutionDesc => 'Перенаправляет диалоги с мобильного устройства на компьютер с использованием его моделей, команд терминала, Computer Use и инструментов MCP; операции, требующие подтверждения, по-прежнему одобряются Вами на мобильном устройстве';

  @override
  String get phoneLinkSyncSection => 'Полная синхронизация по ЛВС';

  @override
  String get phoneLinkSyncPullTitle => 'Загрузить с компьютера на это устройство';

  @override
  String get phoneLinkSyncPullDesc => 'Синхронизирует и заменяет все диалоги, память, карточки персонажей и настройки на этом устройстве данными с компьютера';

  @override
  String get phoneLinkSyncPullConfirm => 'Это действие заменит все диалоги, память, карточки персонажей и настройки на этом устройстве полными данными с компьютера. Продолжить?';

  @override
  String get phoneLinkSyncPushTitle => 'Передать с этого устройства на компьютер';

  @override
  String get phoneLinkSyncPushDesc => 'Синхронизирует и заменяет все диалоги, память, карточки персонажей и настройки на компьютере данными с этого устройства';

  @override
  String get phoneLinkSyncPushConfirm => 'Это действие заменит все диалоги, память, карточки персонажей и настройки на компьютере полными данными с этого устройства. Продолжить?';

  @override
  String get phoneLinkSyncSuccess => 'Синхронизация завершена';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return 'На компьютер синхронизировано диалогов: $conversations, записей глобальной памяти: $memories, а также все вложения, карточки персонажей и настройки.';
  }

  @override
  String get phoneLinkSendHandoff => 'Передать текущий диалог на сопряжённое устройство';

  @override
  String get phoneLinkHandoffSent => 'Текущий диалог отправлен на сопряжённое устройство.';

  @override
  String get phoneLinkHandoffReceivedTitle => 'Получена передача диалога';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return 'Диалог «$title» с устройства «$device» синхронизирован. Открыть его сейчас для продолжения?';
  }

  @override
  String get phoneLinkHandoffOpenNow => 'Открыть сейчас';

  @override
  String get phoneLinkAutoSync => 'Синхронизация диалога в реальном времени';

  @override
  String get phoneLinkAutoSyncDesc => 'В одной локальной сети двусторонне синхронизирует текущий диалог в реальном времени и автоматически обновляет историю после повторного подключения';

  @override
  String get builtinComputerUse => 'Управление рабочим столом (Computer Use)';

  @override
  String builtinComputerUseDesc(String backend) {
    return 'Позволяет модели делать снимки экрана и управлять мышью и клавиатурой после Вашего подтверждения ($backend)';
  }

  @override
  String get builtinComputerUseUnavailable => 'Не обнаружен поддерживаемый движок управления рабочим столом (в Linux требуются xdotool и scrot или grim)';

  @override
  String get computerUseApprovalTitle => 'Разрешить действие управления рабочим столом?';

  @override
  String get computerUseApprovalTargetLabel => 'Среда';

  @override
  String get computerUseApprovalActionLabel => 'Действие';

  @override
  String get computerUseApprovalControlBadge => 'Управление ПК';

  @override
  String get computerUseApprovalWarning => 'Это действие выполнит снимок экрана или имитацию ввода с мыши и клавиатуры на Вашем компьютере. Проверьте параметры перед подтверждением; выполнение можно в любой момент прервать кнопкой «Стоп».';

  @override
  String get computerUsePreviewTitle => 'Экран рабочего стола';

  @override
  String get computerUseTakeControl => 'Перехватить управление';

  @override
  String get computerUseActionScreenshot => 'Снимок экрана рабочего стола';

  @override
  String get computerUseActionClick => 'Клик по координатам';

  @override
  String get computerUseActionDrag => 'Перетаскивание на экране';

  @override
  String get computerUseActionMove => 'Курсор перемещён в';

  @override
  String get computerUseActionScroll => 'Прокрутка экрана';

  @override
  String get computerUseActionType => 'Ввод текста';

  @override
  String get computerUseActionKey => 'Нажатие клавиши';

  @override
  String get computerUseActionHotkey => 'Сочетание клавиш';

  @override
  String get computerUseActionWait => 'Ожидание отклика экрана';

  @override
  String get thinkingDisplaySection => 'Процесс размышления';

  @override
  String get autoExpandThinking => 'Разворачивать размышления по умолчанию';

  @override
  String get autoExpandThinkingDesc => 'Автоматически разворачивать ход размышлений и вызовы инструментов в ответах; при отключении они остаются свёрнутыми до открытия';

  @override
  String get imageGenerationSection => 'Генерация изображений';

  @override
  String get gptImageLowModeration => 'Смягчённая фильтрация контента';

  @override
  String get gptImageLowModerationDesc => 'Применяет пониженный уровень модерации контента для моделей GPT Image; действует только для моделей GPT Image';

  @override
  String get builtinImageGeneration => 'Генерация изображений';

  @override
  String get builtinImageGenerationDesc => 'Позволяет чат-моделям автоматически вызывать модель генерации для создания или редактирования изображений';

  @override
  String get imageGenerationTargetTitle => 'Модель изображений по умолчанию';

  @override
  String get imageGenerationTargetAuto => 'Автоматически';

  @override
  String get imageGenerationModelPlaceholder => 'Оставьте пустым для автовыбора или введите имя модели';

  @override
  String get webSearchSettingsTitle => 'Настройки веб-поиска';

  @override
  String get webSearchDirectEnginesSection => 'Прямые поисковые системы';

  @override
  String get webSearchApiEnginesSection => 'Поисковые API и собственные инстансы';

  @override
  String get webSearchApiKeyLabel => 'Ключ API';

  @override
  String get webSearchApiKeyPlaceholder => 'Введите ключ API';

  @override
  String get webSearchGoogleCxLabel => 'Идентификатор поисковой системы';

  @override
  String get webSearchGoogleCxPlaceholder => 'Введите идентификатор пользовательской поисковой системы';

  @override
  String get webSearchSearxngUrlLabel => 'Адрес инстанса';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => 'Настроено';

  @override
  String get webSearchEngineNeedsConfig => 'Требуется настройка';

  @override
  String get webSearchAtLeastOneEngine => 'Включите хотя бы одну доступную поисковую систему.';

  @override
  String get webSearchEngineBingDesc => 'Глобальный и многоязычный веб-поиск';

  @override
  String get webSearchEngineBaiduDesc => 'Веб-поиск с приоритетом контента на китайском языке';

  @override
  String get webSearchEngineDuckDuckGoDesc => 'Глобальный веб-поиск с защитой конфиденциальности';

  @override
  String get webSearchEngineYahooDesc => 'Международный универсальный веб-поиск';

  @override
  String get webSearchEngineSogouDesc => 'Поиск по китайским веб-страницам и новостям';

  @override
  String get webSearchEngineWikipediaDesc => 'Энциклопедические статьи и справочные материалы';

  @override
  String get webSearchEngineGoogleCseDesc => 'Официальный API Google Custom Search';

  @override
  String get webSearchEngineSerperDesc => 'API результатов поиска Google в реальном времени';

  @override
  String get webSearchEngineTavilyDesc => 'Поисковый API для исследований и ответов на вопросы';

  @override
  String get webSearchEngineBraveDesc => 'Приватный поисковый API с собственным индексом';

  @override
  String get webSearchEngineExaDesc => 'Семантический поисковый API для технической документации и исследований';

  @override
  String get webSearchEngineBochaDesc => 'Поисковый API для контента на китайском языке';

  @override
  String get webSearchEngineSearxngDesc => 'Подключение к собственному или выбранному инстансу SearXNG';

  @override
  String get comfyUiServerUrlLabel => 'Адрес сервера';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => 'Загрузить модели';

  @override
  String get comfyUiFetchingModels => 'Загрузка…';

  @override
  String comfyUiModelsLoaded(int count) {
    return 'Загружено моделей: $count';
  }

  @override
  String get comfyUiNoModelsFound => 'Подключение установлено, но модели не найдены';

  @override
  String get comfyUiConnectionFailed => 'Не удалось подключиться к ComfyUI. Проверьте адрес и состояние сервера';

  @override
  String get comfyUiWorkflowModeLabel => 'Режим рабочего процесса';

  @override
  String get comfyUiModeStandard => 'Стандартный';

  @override
  String get comfyUiModeCustom => 'Пользовательский';

  @override
  String get comfyUiCheckpointLabel => 'Модель Checkpoint';

  @override
  String get comfyUiCheckpointPlaceholder => 'Выберите или введите имя файла checkpoint';

  @override
  String get comfyUiNegativePromptLabel => 'Негативный промпт (необязательно)';

  @override
  String get comfyUiNegativePromptPlaceholder => 'Элементы, которых следует избегать на изображении';

  @override
  String get comfyUiWidthLabel => 'Ширина';

  @override
  String get comfyUiHeightLabel => 'Высота';

  @override
  String get comfyUiStepsLabel => 'Шаги';

  @override
  String get comfyUiCfgLabel => 'Шкала CFG';

  @override
  String get comfyUiCustomWorkflowLabel => 'JSON рабочего процесса (формат API)';

  @override
  String get comfyUiCustomWorkflowPlaceholder => 'Вставьте JSON в формате API из ComfyUI или импортируйте файл';

  @override
  String get comfyUiImportWorkflowButton => 'Импорт JSON';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return 'Автоматически определяет узлы промпта, seed и LoadImage, либо поддерживает явные плейсхолдеры: $placeholders.';
  }

  @override
  String get comfyUiInvalidServerUrl => 'Введите корректный адрес сервера ComfyUI.';

  @override
  String get comfyUiCheckpointRequired => 'Выберите или введите имя модели checkpoint.';

  @override
  String get comfyUiWorkflowUiFormatError => 'Обнаружен файл формата интерфейса. Экспортируйте рабочий процесс в формате API в ComfyUI.';

  @override
  String get comfyUiWorkflowInvalidJson => 'Укажите корректный JSON рабочего процесса ComfyUI в формате API.';

  @override
  String get richMediaPreview => 'Просмотр';

  @override
  String get richMediaSource => 'Код';

  @override
  String get richMediaFullscreen => 'На весь экран';

  @override
  String get richMediaMermaidFlowchart => 'Блок-схема Mermaid';

  @override
  String get richMediaMermaidSequence => 'Диаграмма последовательности Mermaid';

  @override
  String get richMediaSvgDiagram => 'Графика SVG';

  @override
  String get richMediaCanvasLight => 'Светлый фон';

  @override
  String get richMediaCanvasDark => 'Тёмный фон';

  @override
  String get voiceSettingsTitle => 'Локальный голос';

  @override
  String get voiceRuntimeSection => 'Офлайн-движок';

  @override
  String get voiceRuntimeReady => 'Движок готов';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'Оптимизация памяти ARM64 активна';

  @override
  String get voiceRuntimeProbing => 'Проверка локального голосового движка…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return 'Голосовой движок недоступен: $error';
  }

  @override
  String get voiceDownloadSourceTitle => 'Зеркало загрузки';

  @override
  String get voiceDownloadSourceModelScope => 'Ускоренное зеркало (CN)';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => 'Офлайн-модели голоса';

  @override
  String get voiceModelsNote => 'Распознавание и синтез речи выполняются полностью локально без отправки аудио на сервер.';

  @override
  String get voiceRoleAsr => 'Распознавание речи (ASR)';

  @override
  String get voiceRoleTts => 'Синтез речи (TTS)';

  @override
  String get voiceRoleVad => 'Детектор речи (VAD)';

  @override
  String voiceModelInstalled(String size) {
    return 'Установлено · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return 'Не установлено · ~$size';
  }

  @override
  String get voiceModelRecommended => 'Рекомендуется';

  @override
  String get voiceModelDownload => 'Скачать';

  @override
  String get voiceModelCancelDownload => 'Отмена';

  @override
  String get voiceModelImportFile => 'Импорт архива';

  @override
  String get voiceModelImportFolder => 'Импорт папки';

  @override
  String get voiceModelDelete => 'Удалить';

  @override
  String get voiceModelDeleteConfirmTitle => 'Удалить локальную модель?';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return 'Модель «$name» будет удалена, освободится около $size. Её можно скачать повторно.';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return 'Загрузка $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return 'Загрузка $received';
  }

  @override
  String get voiceModelPhaseExtracting => 'Распаковка модели…';

  @override
  String get voiceModelPhaseVerifying => 'Проверка файлов…';

  @override
  String voiceModelDownloadComplete(String name) {
    return 'Модель «$name» установлена и готова';
  }

  @override
  String get voiceModelDownloadCancelled => 'Загрузка отменена; прогресс сохранён для докачки';

  @override
  String voiceModelDownloadFailed(String error) {
    return 'Ошибка загрузки или импорта: $error';
  }

  @override
  String get voiceTtsSection => 'Синтез речи';

  @override
  String get voiceTtsSpeakerLabel => 'Голос диктора';

  @override
  String voiceTtsSpeakerValue(int index) {
    return 'Голос #$index';
  }

  @override
  String get voiceTtsSpeedLabel => 'Скорость речи';

  @override
  String get voiceTtsQualityLabel => 'Шаги синтеза (качество)';

  @override
  String get voiceTtsQualityFast => 'Быстро (3)';

  @override
  String get voiceTtsQualityBalanced => 'Баланс (5)';

  @override
  String get voiceTtsQualityHigh => 'Высокое (10)';

  @override
  String get voiceUseVadLabel => 'Обрезка тишины Silero VAD';

  @override
  String get voiceUseVadDesc => 'Автоматически обрезает тишину в начале и конце записи при установленной Silero VAD';

  @override
  String get voiceTestSection => 'Быстрая проверка';

  @override
  String get voiceTestTtsButton => 'Проверить синтез речи';

  @override
  String get voiceTestTtsStop => 'Остановить';

  @override
  String get voiceTestTtsSampleText => 'Привет! Это проверка локального офлайн-синтеза речи в LumenFlow.';

  @override
  String get voiceTestAsrStart => 'Проверить микрофон и ASR';

  @override
  String get voiceTestAsrStop => 'Стоп и распознать';

  @override
  String voiceTestAsrResult(String text) {
    return 'Результат: $text';
  }

  @override
  String get voiceTestAsrEmpty => 'Речь не распознана';

  @override
  String get voiceInputStartTooltip => 'Голосовой ввод';

  @override
  String voiceInputRecording(String duration) {
    return 'Запись $duration';
  }

  @override
  String get voiceInputTranscribing => 'Локальное распознавание…';

  @override
  String get voiceInputTapToFinish => 'Готово';

  @override
  String get voiceInputCancel => 'Отмена';

  @override
  String get voiceReadAloud => 'Озвучить';

  @override
  String get voiceStopReading => 'Остановить озвучку';

  @override
  String get voiceModelMissingTitle => 'Голосовая модель не установлена';

  @override
  String voiceModelMissingMessage(String name) {
    return 'Для этой функции требуется «$name». Открыть настройки локального голоса для загрузки?';
  }

  @override
  String get voiceGoToSettings => 'Открыть настройки';

  @override
  String get voiceMicPermissionDenied => 'Нет доступа к микрофону. Разрешите доступ в системных настройках.';

  @override
  String get voiceTestTtsDesc => 'Синтезирует и воспроизводит короткий офлайн-образец речи';

  @override
  String get voiceTestAsrDesc => 'Записывает короткую фразу и распознаёт её локально';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3 не поддерживает китайский; пример на английском. Для китайского скачайте Matcha ZH/EN.';

  @override
  String get exportNoConversationAvailable => 'Нет диалога для экспорта';

  @override
  String get exportBackupDataEmpty => 'Данные резервной копии пусты и не могут быть экспортированы';

  @override
  String get exportSettingsDataEmpty => 'Данные настроек пусты и не могут быть экспортированы';

  @override
  String exportUnsupportedFormat(String format) {
    return 'Неподдерживаемый формат экспорта: $format';
  }

  @override
  String get exportAttachmentNotFound => 'Файл не найден';

  @override
  String get exportImageTooLargeOmitted => 'Изображение слишком велико; предпросмотр пропущен';

  @override
  String get exportImageLoadFailed => 'Не удалось загрузить изображение';

  @override
  String get exportContentPreviewFailed => 'Не удалось показать предпросмотр содержимого';

  @override
  String get exportDocumentFile => 'Файл документа';

  @override
  String exportTypedFile(String type) {
    return 'Файл ($type)';
  }

  @override
  String get exportFileReadFailed => 'Не удалось прочитать файл';

  @override
  String get apiEmptyResponseError => 'API не вернул никакого ответа';

  @override
  String get mcpDiscoveringTools => 'Поиск инструментов MCP...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return 'Не удалось подключиться к некоторым серверам MCP: $errors';
  }

  @override
  String get mcpNoAvailableTools => 'На серверах MCP нет доступных инструментов';

  @override
  String get aiResponseCompletedNotification => 'Ответ ИИ завершён';

  @override
  String get webSearchEngineBaiduName => 'Baidu';

  @override
  String get webSearchEngineSogouName => 'Sogou';

  @override
  String get webSearchEngineBochaName => 'Bocha';

  @override
  String get exportData => 'Экспорт данных';

  @override
  String get exportDataDesc => 'Экспорт полной резервной копии или настроек приложения';

  @override
  String get importData => 'Импорт данных';

  @override
  String get importDataDesc => 'Восстановление из полной резервной копии или импорт настроек';

  @override
  String get settingsSearchPlaceholder => 'Поиск настроек';

  @override
  String get settingsSearchNoResults => 'Подходящие настройки не найдены';

  @override
  String get setAsDefaultPlatform => 'Сделать по умолчанию';

  @override
  String get currentDefaultPlatform => 'По умолчанию';

  @override
  String moreBuiltinPlatforms(int count) {
    return 'Другие встроенные платформы ($count)';
  }

  @override
  String get testConnection => 'Проверить подключение';

  @override
  String get testingConnection => 'Проверка подключения...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return 'Подключено ($latencyMs мс, найдено моделей: $count)';
  }

  @override
  String connectionFailed(String error) {
    return 'Ошибка подключения: $error';
  }

  @override
  String get globalModelParamsSection => 'Глобальные параметры по умолчанию';

  @override
  String get globalModelParamsFooter => 'Эти параметры действуют глобально для всех включённых платформ и моделей';

  @override
  String get resetToDefaults => 'Сбросить по умолчанию';

  @override
  String get resetToDefaultsSuccess => 'Настройки по умолчанию восстановлены';

  @override
  String get coreCapabilityTools => 'Основные инструменты';

  @override
  String get basicUtilityTools => 'Базовые утилиты';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return 'Включено $enabled/$total';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return 'Допустимый диапазон: $min–$max раундов';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return 'Допустимый диапазон: $min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return 'Управление моделями ($count)';
  }

  @override
  String get searchModelsPlaceholder => 'Поиск моделей';

  @override
  String get phoneLinkHostIpLabel => 'IP-адрес хоста';

  @override
  String get phoneLinkManualFieldsRequired => 'Введите IP-адрес компьютера и 6-значный код сопряжения.';

  @override
  String get aboutSourceCode => 'Исходный код';

  @override
  String get aboutFeatureMultiModel => 'Мультимодельный и мультимодальный чат';

  @override
  String get aboutFeatureMultiModelDesc => '13 ИИ-платформ по 4 протоколам: глубокое мышление, вложения и рендеринг диаграмм Mermaid / SVG';

  @override
  String get aboutFeatureOfflineVoice => 'Офлайн-голос на устройстве';

  @override
  String get aboutFeatureOfflineVoiceDesc => 'Встроенный ONNX Runtime: голосовой ввод Whisper и многоязычная офлайн-озвучка Matcha / Supertonic';

  @override
  String get aboutFeatureToolsAndImage => 'Инструменты агента, изображения и MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => 'Веб-поиск по 13 движкам, генерация изображений в облаке и ComfyUI, навыки, серверы MCP, терминал и Computer Use';

  @override
  String get aboutFeatureMemoryRoleplay => 'Долговременная память и ролевая игра';

  @override
  String get aboutFeatureMemoryRoleplayDesc => 'Скользящие сводки, глобальная память между чатами, Студия карточек персонажей, World Info и этапы развития';

  @override
  String get aboutFeaturePhoneLink => 'Phone Link (связь по LAN)';

  @override
  String get aboutFeaturePhoneLinkDesc => 'Сквозное шифрование в локальной Wi-Fi сети для продолжения чата в реальном времени, полной синхронизации и удалённых инструментов';

  @override
  String get aboutFeatureLocalFirst => 'Локальное хранение и шифрование';

  @override
  String get aboutFeatureLocalFirstDesc => 'Фоновый полнотекстовый поиск SQLite, системное шифрование ключей, защищённые паролем резервные копии и 11 языков';

  @override
  String get viewAllLicenses => 'Все лицензии с открытым исходным кодом';

  @override
  String get searchLicensesPlaceholder => 'Поиск пакетов';

  @override
  String licenseEntryCount(int count) {
    return 'Лицензий: $count';
  }

  @override
  String get noMatchingLicenses => 'Подходящие пакеты не найдены';

  @override
  String voiceModelIntegrityFailed(String name) {
    return 'Проверка целостности модели «$name» не пройдена. Повреждённый кэш очищен; повторите попытку или смените источник загрузки.';
  }

  @override
  String get dropFilesToAttachTitle => 'Отпустите файлы, чтобы прикрепить';

  @override
  String get builtinLocation => 'Геолокация и геокодирование';

  @override
  String get builtinLocationDesc => 'Определение текущего местоположения через системное разрешение (с резервом по прямому IP без прокси) и перевод названий мест в координаты';

  @override
  String get builtinWeather => 'Прогноз погоды';

  @override
  String get builtinWeatherDesc => 'Текущая погода и прогноз до 9 дней по всему миру через MET Norway (по городу, координатам или текущему местоположению)';

  @override
  String chatSelectionCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get chatSelectionSelectAll => 'Все';

  @override
  String get chatSelectionDeselectAll => 'Снять';

  @override
  String get chatSelectionSelectRange => 'Диапазон';

  @override
  String get chatSelectionShareImage => 'Картинка';

  @override
  String get shareImagePreviewTitle => 'Поделиться изображением';

  @override
  String get shareImageSaveButton => 'Сохранить изображение';

  @override
  String get shareImageGenerating => 'Создание…';

  @override
  String get shareImageThemeFollow => 'Авто';

  @override
  String get shareImageThemeLight => 'Светлая';

  @override
  String get shareImageThemeDark => 'Тёмная';

  @override
  String get shareImageShowThinking => 'Мысли и инструменты';

  @override
  String get shareImageHideProfile => 'Скрыть профиль';

  @override
  String get shareImageShowFooter => 'Иллюстрация сверху';

  @override
  String shareImageMessageCount(int count) {
    return 'Сообщений: $count';
  }
}
