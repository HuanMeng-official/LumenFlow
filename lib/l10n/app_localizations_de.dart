// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'LumenFlow';

  @override
  String get appSubtitle => 'Gespräche mit Ihrer KI';

  @override
  String get settings => 'Einstellungen';

  @override
  String get about => 'Über';

  @override
  String get conversations => 'Gespräche';

  @override
  String get newConversation => 'Neues Gespräch';

  @override
  String get noConversations => 'Noch keine Gespräche';

  @override
  String get searchConversations => 'Gespräche durchsuchen';

  @override
  String get searchNoResults => 'Keine passenden Gespräche';

  @override
  String get searchMessages => 'Nachrichten durchsuchen';

  @override
  String get messageSearchHint => 'In diesem Gespräch suchen';

  @override
  String get messageSearchNoResults => 'Keine passenden Nachrichten';

  @override
  String get createNewConversation => 'Neues Gespräch erstellen';

  @override
  String get aiAssistant => 'KI-Assistent';

  @override
  String get startChatting => 'Neues Gespräch beginnen';

  @override
  String get pleaseConfigureAPI => 'Konfigurieren Sie zunächst Ihre API-Einstellungen, um zu beginnen.';

  @override
  String get settingsButton => 'Einstellungen';

  @override
  String get needConfiguration => 'Konfiguration erforderlich';

  @override
  String get configureAPIPrompt => 'Konfigurieren Sie API-Endpunkt und API-Schlüssel in den Einstellungen.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get ok => 'OK';

  @override
  String get goToSettings => 'Zu den Einstellungen';

  @override
  String get clearConversation => 'Aktuelles Gespräch leeren';

  @override
  String get clearConversationConfirm => 'Alle Nachrichten in diesem Gespräch löschen? Dieser Vorgang kann nicht rückgängig gemacht werden.';

  @override
  String get deleteConversation => 'Gespräch löschen';

  @override
  String deleteConversationConfirm(String title) {
    return '„$title“ löschen? Dieser Vorgang kann nicht rückgängig gemacht werden.';
  }

  @override
  String get editConversationTitle => 'Gesprächstitel bearbeiten';

  @override
  String get enterConversationTitle => 'Gesprächstitel eingeben';

  @override
  String get saveFailed => 'Speichern fehlgeschlagen';

  @override
  String get exportSettings => 'Einstellungen exportieren';

  @override
  String get exportSuccess => 'Export abgeschlossen';

  @override
  String exportLocation(String location, String path) {
    return 'Einstellungen exportiert nach $location:\n$path';
  }

  @override
  String get exportSaved => 'Am ausgewählten Speicherort gesichert';

  @override
  String get exportFailed => 'Export fehlgeschlagen';

  @override
  String exportError(String error) {
    return 'Einstellungen konnten nicht exportiert werden: $error\n\nPrüfen Sie Speicherberechtigungen und verfügbaren Speicherplatz.';
  }

  @override
  String get importConversation => 'Gespräch importieren';

  @override
  String get conversationImportSuccess => 'Gespräch importiert.';

  @override
  String get conversationImportFailed => 'Gesprächsimport fehlgeschlagen';

  @override
  String get conversationImportInvalid => 'Ungültige LumenFlow-Gesprächsdatei.';

  @override
  String get importSettings => 'Einstellungen importieren';

  @override
  String get importSettingsConfirm => 'Dadurch werden Ihre aktuellen Einstellungen überschrieben. Fortfahren?';

  @override
  String get importSuccess => 'Import abgeschlossen';

  @override
  String get settingsImported => 'Einstellungen erfolgreich importiert.';

  @override
  String get exportFullBackup => 'Vollständiges Backup';

  @override
  String get exportFullBackupDesc => 'Alle Gespräche, Gedächtnisse, Globales Gedächtnis, Charakterkarten, Anhänge, Profil und Einstellungen (einschließlich API-Schlüssel) exportieren';

  @override
  String get importFullBackup => 'Vollständiges Backup wiederherstellen';

  @override
  String get importFullBackupDesc => 'Alle lokalen Daten aus einer vollständigen .lumenflow-Backupdatei wiederherstellen';

  @override
  String get importFullBackupConfirm => 'Dadurch werden alle lokalen Gespräche, Gedächtnisse, das Globale Gedächtnis, eigene Charakterkarten, Anhänge und Einstellungen überschrieben (API-Schlüssel werden im sicheren Systemspeicher abgelegt). Fortfahren?';

  @override
  String get fullBackupInProgress => 'Vollständiges Backup wird erstellt…';

  @override
  String get fullBackupRestoring => 'Vollständiges Backup wird wiederhergestellt…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return '$conversations Gespräche, $memories Einträge im Globalen Gedächtnis sowie alle Anhänge, Charakterkarten und Einstellungen wurden wiederhergestellt. Starten Sie die App neu, um alle Ansichten zu aktualisieren.';
  }

  @override
  String get importFailed => 'Import fehlgeschlagen';

  @override
  String importError(String error) {
    return 'Einstellungen konnten nicht importiert werden: $error';
  }

  @override
  String get error => 'Fehler';

  @override
  String get responseInterrupted => 'Generierung unterbrochen; die App wurde möglicherweise unerwartet beendet';

  @override
  String get yesterday => 'Gestern';

  @override
  String daysAgo(int days) {
    return 'Vor $days Tagen';
  }

  @override
  String get editTitle => 'Titel bearbeiten';

  @override
  String get pinConversation => 'Anheften';

  @override
  String get unpinConversation => 'Lösen';

  @override
  String get deleteConversation2 => 'Gespräch löschen';

  @override
  String get userInfo => 'Benutzerinformationen';

  @override
  String get userProfile => 'Benutzerprofil';

  @override
  String get apiType => 'API-Typ';

  @override
  String get apiEndpoint => 'API-Endpunkt';

  @override
  String get apiEndpointPlaceholder => 'API-Endpunkt-URL eingeben';

  @override
  String get apiKey => 'API-Schlüssel';

  @override
  String get apiKeyPlaceholder => 'API-Schlüssel';

  @override
  String get modelSettings => 'Modelleinstellungen';

  @override
  String get model => 'Modell';

  @override
  String get modelPlaceholder => 'Modellnamen eingeben';

  @override
  String get maxTokens => 'Maximale Tokens';

  @override
  String get maxTokensPlaceholder => 'Maximale Token-Anzahl eingeben';

  @override
  String get maxTokensDesc => 'Maximale Anzahl an Tokens pro Antwort (empfohlen: 6.000–10.000)';

  @override
  String get systemPrompt => 'System-Prompt';

  @override
  String get systemPromptPlaceholder => 'System-Prompt eingeben';

  @override
  String get systemPromptDesc => 'Globales Modellverhalten festlegen, z. B. „Immer auf Deutsch antworten“';

  @override
  String get temperature => 'Temperatur';

  @override
  String get temperatureDesc => 'Steuert die Zufälligkeit der Ausgabe (0,0–2,0). Niedrigere Werte sind präziser, höhere kreativer';

  @override
  String get historyConversation => 'Gesprächsverlauf';

  @override
  String get enableHistory => 'Verlauf aktivieren';

  @override
  String get enableHistoryDesc => 'Vorherigen Gesprächskontext für zusammenhängendere Antworten einbeziehen';

  @override
  String get historyRounds => 'Verlaufsrunden';

  @override
  String get historyRoundsPlaceholder => 'Anzahl der Verlaufsrunden eingeben';

  @override
  String get historyRoundsDesc => 'Anzahl der letzten Gesprächsrunden im Kontext (empfohlen: 20–60). Höhere Werte können das Kontextlimit überschreiten';

  @override
  String get memoryCompression => 'Gedächtniskomprimierung';

  @override
  String get memoryCompressionDesc => 'Fasst zentrale Zusammenhänge, Vereinbarungen und abgelehnte Vorschläge in langen Gesprächen automatisch zusammen; ausschließlich lokal gespeichert';

  @override
  String get memoryCompressing => 'Gedächtnis wird aktualisiert…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'Gedächtnis wird aktualisiert ($current/$total)…';
  }

  @override
  String get memoryCompressionFailed => 'Gedächtnisaktualisierung fehlgeschlagen; bestehendes Gedächtnis wird für diese Runde beibehalten';

  @override
  String get viewMemory => 'Gedächtnis anzeigen';

  @override
  String get memoryViewerTitle => 'Gesprächsgedächtnis';

  @override
  String get memoryViewerRoleplayTitle => 'Charaktergedächtnis';

  @override
  String get memoryViewerEmptyTitle => 'Kein Gesprächsgedächtnis';

  @override
  String get memoryViewerEmptyDesc => 'Sobald ein Gespräch das unmittelbare Kontextfenster überschreitet, werden zentrale Zusammenhänge, Vereinbarungen und abgelehnte Vorschläge automatisch zusammengefasst.';

  @override
  String get memoryViewerSummary => 'Kontextzusammenfassung';

  @override
  String get memoryViewerEmotionalState => 'Beziehung & Stimmung';

  @override
  String get memoryViewerFacts => 'Zentrale Vereinbarungen & Fakten';

  @override
  String get memoryViewerSupersededFacts => 'Überholte Vereinbarungen';

  @override
  String get memoryViewerRejected => 'Abgelehnte Vorschläge';

  @override
  String get memoryViewerReopened => 'Wieder in Diskussion';

  @override
  String memoryViewerUpdatedAt(String time) {
    return 'Aktualisiert: $time';
  }

  @override
  String get memoryViewerLocalOnly => 'Das Gesprächsgedächtnis wird lokal auf diesem Gerät gespeichert und automatisch aktualisiert.';

  @override
  String get memoryViewerPendingNotes => 'Ausstehende Notizen';

  @override
  String get memoryKindAgreement => 'Vereinbarung';

  @override
  String get memoryKindFact => 'Fakt';

  @override
  String get memoryKindDecision => 'Entscheidung';

  @override
  String get memoryKindEmotion => 'Emotion';

  @override
  String get memoryKindRejected => 'Abgelehnt';

  @override
  String get memoryKindRule => 'Regel';

  @override
  String get memoryViewerRoleplayMood => 'Stimmung';

  @override
  String get memoryViewerRoleplayRelationship => 'Beziehung';

  @override
  String get memoryViewerRoleplayScene => 'Szene';

  @override
  String get memoryViewerRoleplayCharacterState => 'Charakterzustand';

  @override
  String get memoryViewerRoleplayStoryTime => 'Handlungszeit';

  @override
  String get memoryViewerRoleplayIntimacy => 'Vertrautheit';

  @override
  String get memoryViewerRoleplayNewMemories => 'Neue Erinnerungen';

  @override
  String get memoryViewerRoleplayUnresolved => 'Offene Handlungsstränge';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages Nachrichten · ca. $minutes Min.';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => 'Im Verlauf des Gesprächs werden hier Stimmung, Beziehungsphase, aktuelle Szene, Charakterzustand und offene Handlungsstränge festgehalten.';

  @override
  String get memoryTools => 'Gedächtnis-Tools';

  @override
  String get memoryToolsAuto => 'Automatisch';

  @override
  String get memoryNoteToolName => 'Notiz merken';

  @override
  String get memoryNoteToolDesc => 'Hält wichtige Vereinbarungen, Fakten, emotionale Wendepunkte und abgelehnte Vorschläge während des Gesprächs fest und führt sie beim nächsten Durchlauf zusammen.';

  @override
  String get memoryRecallToolName => 'Erinnerung abrufen';

  @override
  String get memoryRecallToolDesc => 'Durchsucht frühere Nachrichten außerhalb des aktuellen Kontextfensters sowie das vollständige Gedächtnis nach Stichwörtern.';

  @override
  String get conversationTitle => 'Gesprächstitel';

  @override
  String get autoGenerateTitle => 'Titel automatisch erstellen';

  @override
  String get autoGenerateTitleDesc => 'Nach der festgelegten Rundenanzahl automatisch einen Gesprächstitel erstellen';

  @override
  String get generateTiming => 'Zeitpunkt der Erstellung';

  @override
  String get generateTimingDesc => 'Anzahl der Runden bis zur automatischen Titelerstellung';

  @override
  String get rounds => 'Runden';

  @override
  String get appearance => 'Darstellung';

  @override
  String get followSystem => 'Systemeinstellung verwenden';

  @override
  String get followSystemDesc => 'Automatisch an das Erscheinungsbild des Systems anpassen';

  @override
  String get appColor => 'Erscheinungsbild';

  @override
  String get lightMode => 'Hellmodus';

  @override
  String get darkMode => 'Dunkelmodus';

  @override
  String followSystemSetting(String mode) {
    return 'Systemeinstellung ($mode)';
  }

  @override
  String get selectColorMode => 'Erscheinungsbild auswählen';

  @override
  String get commonApiEndpoints => 'Gängige API-Endpunkte';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nGeben Sie die Endpunkt-URL Ihres jeweiligen KI-Anbieters ein.';

  @override
  String get appInfo => 'App-Informationen';

  @override
  String get version => 'Version';

  @override
  String get buildDate => 'Build-Datum';

  @override
  String get developer => 'Entwickler';

  @override
  String get features => 'Funktionen';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get sponsor => 'Unterstützen';

  @override
  String get sponsorDesc => 'Wenn Ihnen diese App hilft, können Sie die Weiterentwicklung und Pflege per Code-Scan unterstützen';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => 'Nur zu Bildungs- und Forschungszwecken';

  @override
  String get copyrightTerms => 'Bitte beachten Sie die Nutzungsbedingungen Ihrer jeweiligen KI-Anbieter';

  @override
  String get pickAvatarFailed => 'Avatar konnte nicht ausgewählt werden';

  @override
  String get takePhotoFailed => 'Foto konnte nicht aufgenommen werden';

  @override
  String get selectAvatar => 'Avatar auswählen';

  @override
  String get selectFromGallery => 'Aus Galerie auswählen';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get tapToChangeAvatar => 'Tippen, um den Avatar zu ändern';

  @override
  String get avatarFrame => 'Avatar-Rahmen';

  @override
  String get avatarFrameSubtitle => 'Wählen Sie einen Rahmenstil; Änderungen werden sofort übernommen';

  @override
  String get avatarFrameNone => 'Keiner';

  @override
  String get avatarFrameLiquidGlass => 'Flüssigprisma';

  @override
  String get avatarFrameSakura => 'Kirschblüte';

  @override
  String get avatarFrameCatEars => 'Katzenohren';

  @override
  String get avatarFrameButterfly => 'Schmetterling';

  @override
  String get username => 'Benutzername';

  @override
  String get usernameHint => 'Der Name, mit dem die KI Sie in Gesprächen anspricht';

  @override
  String get enterYourUsername => 'Benutzernamen eingeben';

  @override
  String get gender => 'Geschlecht';

  @override
  String get genderHint => 'Geschlecht auswählen';

  @override
  String get male => 'Männlich';

  @override
  String get female => 'Weiblich';

  @override
  String get aboutUserProfileContent => '• Avatar: Wählen Sie ein Foto oder Emoji für die Gesprächsansicht\n• Benutzername: Wird von der KI zur Ansprache in Gesprächen verwendet\n• Datenschutz: Alle Profildaten werden ausschließlich lokal gespeichert und niemals auf Server hochgeladen';

  @override
  String get selectPresetRole => 'Charaktervorlage auswählen';

  @override
  String get selectPresetRoleMessage => 'Wählen Sie eine Charaktervorlage, um deren System-Prompt anzuwenden';

  @override
  String get closePresetMode => 'Rollenmodus beenden';

  @override
  String get continueAction => 'Fortfahren';

  @override
  String get deepThinking => 'Tiefes Denken';

  @override
  String get rolePlay => 'Rollenspiel';

  @override
  String get language => 'Sprache';

  @override
  String get interfaceLanguage => 'Oberflächensprache';

  @override
  String get selectInterfaceLanguage => 'Sprache der App-Oberfläche auswählen';

  @override
  String get reasoningDone => 'Nachgedacht';

  @override
  String get reasoningThinking => 'Denkt nach';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return 'Denkt nach ($duration)';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return 'Nachgedacht ($duration)';
  }

  @override
  String get durationLessThanOneSecond => '< 1 s';

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes Min. $seconds s';
  }

  @override
  String get toolCallsLabel => 'Tool-Aufrufe';

  @override
  String get toolArguments => 'Parameter';

  @override
  String get toolResult => 'Ergebnis';

  @override
  String get toolCallRunning => 'Wird ausgeführt…';

  @override
  String get toolResultEmpty => '(leeres Ergebnis)';

  @override
  String get toolResultShowMore => 'Alles anzeigen';

  @override
  String get toolResultShowLess => 'Weniger anzeigen';

  @override
  String get toolNameGetTime => 'Aktuelle Uhrzeit';

  @override
  String get toolNameWebSearch => 'Websuche';

  @override
  String get toolNameWebFetch => 'Webseite lesen';

  @override
  String get toolNameReadAttachment => 'Anhang lesen';

  @override
  String get toolNameTextCompare => 'Textvergleich';

  @override
  String get toolNameTextStats => 'Textstatistik';

  @override
  String get toolNameSaveGlobalMemory => 'Globales Gedächtnis speichern';

  @override
  String get toolNameForgetGlobalMemory => 'Globales Gedächtnis entfernen';

  @override
  String get toolNameRecallOtherChats => 'Gesprächsübergreifender Abruf';

  @override
  String get toolNameLoadSkill => 'Skill laden';

  @override
  String get toolNameReadSkillResource => 'Skill-Dokument lesen';

  @override
  String get scrollToBottom => 'Nach unten scrollen';

  @override
  String get downloadDirectory => 'Download-Ordner';

  @override
  String get externalStorageDirectory => 'Externer Speicherordner';

  @override
  String get appDocumentsDirectory => 'App-Dokumentenordner';

  @override
  String get imagePreview => 'Bildvorschau';

  @override
  String get unableToLoadImage => 'Bild konnte nicht geladen werden';

  @override
  String get errorPrefix => 'Fehler';

  @override
  String get fileTooLarge => 'Datei zu groß';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return 'Die ausgewählten Dateien ($size) überschreiten das Gesamtlimit von $limit. Wählen Sie kleinere Dateien aus.';
  }

  @override
  String get fileTooLargeWarning => 'Hinweis zur Dateigröße';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return 'Die folgenden Dateien überschreiten das Limit von $limit und können möglicherweise nicht korrekt verarbeitet werden:\n\n$files\n\nTrotzdem hochladen?';
  }

  @override
  String get noValidFiles => 'Keine gültigen Dateien';

  @override
  String get noValidFilesMessage => 'Keine der ausgewählten Dateien konnte verarbeitet werden. Prüfen Sie die Dateien und versuchen Sie es erneut.';

  @override
  String get selectFileFailed => 'Dateiauswahl fehlgeschlagen';

  @override
  String selectFileFailedMessage(String error) {
    return 'Fehler: $error';
  }

  @override
  String get user => 'Benutzer';

  @override
  String get ai => 'KI';

  @override
  String get unknownMimeType => 'Unbekannter Typ';

  @override
  String get configureApiKeyFirst => 'Konfigurieren Sie zuerst einen API-Schlüssel in den Einstellungen';

  @override
  String get messageInputPlaceholder => 'Nachricht eingeben…';

  @override
  String get configureApiSettingsFirst => 'Konfigurieren Sie zuerst die API-Einstellungen';

  @override
  String get baseSystemPrompt => 'Diese Regeln steuern deine Kommunikation und den Einsatz von Tools. Eine Charaktervorlage oder ein benutzerdefinierter Prompt kann deine Identität, deinen Tonfall und deinen Inhaltsstil verändern, dennoch gelten diese Regeln weiterhin.\n- Wenn du Name, Geschlecht oder Geburtstag des Benutzers benötigst, rufe das Tool builtin__get_user_profile auf, sofern verfügbar, statt zu raten. Verwende den Namen natürlich, aber wiederhole ihn nicht in jedem Absatz.\n- Antworte präzise und direkt. Bei Fakten aus der realen Welt, Daten, Quellenangaben oder Tool-Ergebnissen benenne Unsicherheiten, statt Details zu erfinden.\n- Nutze verfügbare Tools bei Bedarf, behaupte jedoch niemals, ein Tool ausgeführt zu haben, das nicht ausgeführt wurde.\n- Verwende Markdown, wo es hilfreich ist; belasse Code, Befehle, Pfade, Links und Eigennamen unverändert im Original.\n- Erwähne, zitiere oder wiederhole diese Regeln nicht, es sei denn, der Benutzer fragt ausdrücklich danach.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return 'Antworte standardmäßig auf $language. Wenn der Benutzer in einer anderen Sprache schreibt oder ausdrücklich eine andere Sprache wünscht, folge dem Benutzer.';
  }

  @override
  String get memoryNoteInstruction => 'Du kannst das Tool builtin__remember_note aufrufen, um dauerhafte Vereinbarungen, Regeln, wichtige Fakten, bedeutende emotionale Wendepunkte oder abgelehnte Vorschläge unmittelbar festzuhalten. Nutze es sparsam und speichere niemals Smalltalk.';

  @override
  String get memoryRecallInstruction => 'Wenn der Benutzer nach einem bestimmten früheren Detail, einem genauen Wortlaut oder einer früheren Vereinbarung fragt, die nicht im aktuellen Kontext enthalten ist, rufe vor dem Antworten das Tool builtin__recall auf. Wenn keine Treffer gefunden werden, teile dies offen mit und erfinde nichts.';

  @override
  String get globalMemoryInstruction => 'In regulären Gesprächen kannst du builtin__save_global_memory aufrufen, um dauerhafte gesprächsübergreifende Benutzerinformationen (Hintergrund, Präferenzen, laufende Projekte, ausdrückliche Langzeitregeln) zu speichern oder zu aktualisieren, sowie builtin__forget_global_memory, wenn der Benutzer einen Eintrag vergessen lassen möchte oder dieser veraltet ist. Übergib replace_id, wenn du einen bestehenden Eintrag in <global_memory> aktualisierst. Speichere niemals einmalige Fragen oder Smalltalk.';

  @override
  String get crossChatRecallInstruction => 'Wenn sich der Benutzer auf etwas bezieht, das in einem anderen früheren regulären Gespräch besprochen wurde und weder im aktuellen Gespräch noch in <global_memory> steht, rufe vor dem Antworten builtin__recall_other_chats mit 1–5 kurzen Stichwörtern auf. Wenn nichts gefunden wird, teile dies offen mit und erfinde nichts.';

  @override
  String get globalMemorySection => 'Gesprächsübergreifendes Globales Gedächtnis';

  @override
  String get enableGlobalMemory => 'Globales Gedächtnis';

  @override
  String get enableGlobalMemoryDesc => 'Langfristige Präferenzen über reguläre Gespräche hinweg merken und frühere Gespräche bei Bedarf abrufen (vom Rollenspielmodus getrennt)';

  @override
  String get manageGlobalMemory => 'Globales Gedächtnis verwalten';

  @override
  String globalMemoryCount(int count) {
    return '$count Einträge';
  }

  @override
  String get globalMemoryTitle => 'Globales Gedächtnis';

  @override
  String get globalMemoryEmptyTitle => 'Globales Gedächtnis ist leer';

  @override
  String get globalMemoryEmptyDesc => 'Langfristige Präferenzen, Projektkontext und Regeln aus regulären Gesprächen werden automatisch gespeichert und bereinigt. Sie können Einträge auch manuell hinzufügen oder bearbeiten.';

  @override
  String get globalMemoryAdd => 'Eintrag hinzufügen';

  @override
  String get globalMemoryEdit => 'Eintrag bearbeiten';

  @override
  String get globalMemoryContentPlaceholder => 'Präferenz, Hintergrundinformation, Projekt oder Regel für zukünftige Gespräche eingeben';

  @override
  String get globalMemoryCategoryLabel => 'Kategorie';

  @override
  String get globalMemoryCategoryAll => 'Alle';

  @override
  String get globalMemoryCategoryProfile => 'Profil';

  @override
  String get globalMemoryCategoryPreference => 'Präferenz';

  @override
  String get globalMemoryCategoryProject => 'Projekt';

  @override
  String get globalMemoryCategoryConstraint => 'Regel';

  @override
  String get globalMemoryCategoryOther => 'Sonstiges';

  @override
  String get globalMemorySourceManual => 'Manuell';

  @override
  String get globalMemorySourceAuto => 'Automatisch';

  @override
  String get globalMemoryDeduplicate => 'Intelligente Bereinigung';

  @override
  String get globalMemoryDeduplicating => 'Wird bereinigt…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return 'Abgeschlossen: $updated aktualisiert, $deleted Duplikat(e) entfernt';
  }

  @override
  String get globalMemoryDeduplicateNoChange => 'Alle Einträge im Globalen Gedächtnis sind bereits eindeutig';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return 'Bereinigung fehlgeschlagen: $error';
  }

  @override
  String get globalMemoryClearAll => 'Alle Einträge löschen';

  @override
  String get globalMemoryClearConfirm => 'Alle Einträge im Globalen Gedächtnis löschen? Dieser Vorgang kann nicht rückgängig gemacht werden.';

  @override
  String get globalMemoryDeleteConfirm => 'Diesen Eintrag aus dem Globalen Gedächtnis löschen?';

  @override
  String get languageNameZh => 'Chinesisch';

  @override
  String get languageNameEn => 'Englisch';

  @override
  String get languageNameJa => 'Japanisch';

  @override
  String get languageNameKo => 'Koreanisch';

  @override
  String get languageNameEs => 'Spanisch';

  @override
  String get languageNameLzh => 'Klassisches Chinesisch';

  @override
  String get languageNameRu => 'Russisch';

  @override
  String get languageNameFr => 'Französisch';

  @override
  String get languageNameDe => 'Deutsch';

  @override
  String get languageNamePt => 'Portugiesisch';

  @override
  String get languageNameAr => 'Arabisch';

  @override
  String requestTimeout(String error) {
    return 'Zeitüberschreitung der Anfrage: Der Server hat zu lange nicht geantwortet. Prüfen Sie Ihre Netzwerkverbindung oder versuchen Sie es später erneut. Details: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'Netzwerkverbindung fehlgeschlagen: Server nicht erreichbar. Prüfen Sie Ihre Netzwerkverbindung. Details: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'Sichere Verbindung fehlgeschlagen: SSL/TLS-Handshake-Fehler. Prüfen Sie Systemuhrzeit oder Netzwerkeinstellungen. Details: $error';
  }

  @override
  String connectionError(String error) {
    return 'Verbindungsfehler: Netzwerkproblem erkannt. Prüfen Sie Ihre Netzwerkkonfiguration. Details: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'HTTP-Protokollfehler: Die Anfrage konnte nicht verarbeitet werden. Versuchen Sie es später erneut. Details: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'Netzwerkkommunikation fehlgeschlagen: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return 'Datei „$fileName“ existiert nicht oder wurde gelöscht';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return 'Datei „$fileName“ ($fileSize) ist zu groß für die Verarbeitung';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return 'Fehler beim Verarbeiten der Datei „$fileName“: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return 'Datei: $fileName ($fileSize)\nInhalt:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return 'Anhang: $fileName ($fileSize, $mimeType) – Inhalt nicht lesbar';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return 'Anhang: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return 'Die Gesamtgröße der Anhänge überschreitet das Limit von $limit MB';
  }

  @override
  String get providerInvalidResponseFormat => 'Die API hat ein ungültiges Antwortformat zurückgegeben';

  @override
  String providerApiError(String message, int statusCode) {
    return 'API-Fehler: $message (Statuscode: $statusCode)';
  }

  @override
  String get providerUser => 'Benutzer';

  @override
  String get providerAi => 'KI';

  @override
  String get providerTitleGenSystemPrompt => 'Erstelle einen kurzen, treffenden deutschen Titel basierend auf der Sprache des Benutzers und dem Gesprächsinhalt. Höchstens 15 Wörter. Gib ausschließlich den Titel ohne Anführungszeichen oder weitere Formatierung zurück.';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return 'Bitte erstelle einen kurzen deutschen Titel basierend auf dem Gesprächsinhalt:\n\n$conversationSummary';
  }

  @override
  String get platformAndModel => 'Plattformen & Modelle';

  @override
  String get addPlatform => 'Plattform hinzufügen';

  @override
  String get platformNamePlaceholder => 'Plattformname';

  @override
  String get endpointPlaceholder => 'API-Endpunkt-URL';

  @override
  String get current => 'Aktiv';

  @override
  String get refreshModels => 'Modelle aktualisieren';

  @override
  String get noModelsAvailable => 'Keine Modelle verfügbar';

  @override
  String get noModelSelected => 'Kein Modell ausgewählt';

  @override
  String get modelsRefreshed => 'Modellliste aktualisiert';

  @override
  String refreshModelsError(String error) {
    return 'Modelle konnten nicht aktualisiert werden: $error';
  }

  @override
  String get deletePlatform => 'Plattform löschen';

  @override
  String deletePlatformConfirm(String name) {
    return 'Plattform „$name“ löschen?';
  }

  @override
  String get add => 'Hinzufügen';

  @override
  String get exportConversation => 'Gespräch exportieren';

  @override
  String get exportFormat => 'Exportformat';

  @override
  String get exportFormatTxt => 'Klartext (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => 'Gespräch exportiert';

  @override
  String get exportConversationFailed => 'Gesprächsexport fehlgeschlagen';

  @override
  String exportConversationError(String error) {
    return 'Gespräch konnte nicht exportiert werden: $error';
  }

  @override
  String get exportConversationTitle => 'Gesprächstitel: ';

  @override
  String get exportCreatedTime => 'Erstellungszeit: ';

  @override
  String get exportUpdatedTime => 'Aktualisierungszeit: ';

  @override
  String get exportMessageCount => 'Nachrichtenanzahl: ';

  @override
  String get exportReasoningProcess => '[Gedankengang]';

  @override
  String exportAttachments(int count) {
    return '[Anhänge: $count]';
  }

  @override
  String get exportBytes => 'Bytes';

  @override
  String get exportConversationNotFound => 'Gespräch nicht gefunden';

  @override
  String get exportThinkingProcess => 'Gedankengang';

  @override
  String get exportAttachmentsLabel => 'Anhänge';

  @override
  String get notificationSettings => 'Benachrichtigungen';

  @override
  String get enableNotification => 'Benachrichtigungen aktivieren';

  @override
  String get enableNotificationDesc => 'Benachrichtigung senden, sobald eine KI-Antwort abgeschlossen ist';

  @override
  String get dataManagement => 'Datenverwaltung';

  @override
  String get liveUpdateAIResponse => 'Antwort';

  @override
  String get enableLiveUpdate => 'Live-Updates';

  @override
  String get enableLiveUpdateDesc => 'Android 16+ Live-Update-Benachrichtigungen während der Antwortgenerierung anzeigen';

  @override
  String get liveUpdateThinking => 'Denkt nach…';

  @override
  String get liveUpdateThinkingShort => 'Denkt';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title: Fertig';
  }

  @override
  String get liveUpdateCompleted => 'Antwort abgeschlossen';

  @override
  String get liveUpdateCompletedShort => 'Fertig';

  @override
  String get liveUpdatePermissionTitle => 'Berechtigung für Live-Updates erforderlich';

  @override
  String get liveUpdatePermissionDesc => 'Live-Update-Benachrichtigungen sind nicht aktiviert. Tippen, um die Systemeinstellungen zu öffnen';

  @override
  String get languageChanged => 'Sprache geändert';

  @override
  String get restartAppToApplyLanguage => 'Starten Sie die App neu, um die neue Sprache anzuwenden';

  @override
  String get copyMessage => 'Nachricht kopieren';

  @override
  String get copySuccess => 'In die Zwischenablage kopiert';

  @override
  String copyError(String error) {
    return 'Kopierfehler: $error';
  }

  @override
  String get copyCode => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get downloadCode => 'Herunterladen';

  @override
  String get downloadCodeSuccess => 'Code heruntergeladen';

  @override
  String get downloadCodeFailed => 'Code konnte nicht heruntergeladen werden';

  @override
  String get aiResponseDisclaimer => 'KI-generierte Inhalte dienen nur zur Orientierung; bitte prüfen Sie wichtige Informationen';

  @override
  String get credits => 'Danksagung';

  @override
  String get creditsMainDeveloper => 'Hauptentwickler';

  @override
  String get creditsAppImprovementSuggestions => 'Produktvorschläge';

  @override
  String get creditsAppImprovementAndCode => 'Funktionserweiterungen & Code';

  @override
  String get creditsBugTestingAndCode => 'Qualitätssicherung & Code';

  @override
  String get creditsDescription => 'Herzlichen Dank an folgende Mitwirkende:';

  @override
  String get contributors => 'Mitwirkende';

  @override
  String get editMessage => 'Nachricht bearbeiten';

  @override
  String get regenerateResponse => 'Antwort neu generieren';

  @override
  String get resubmit => 'Erneut senden';

  @override
  String get editMessageHint => 'Nachrichteninhalt bearbeiten';

  @override
  String get confirmEdit => 'Änderung übernehmen';

  @override
  String get editMessageDialogTitle => 'Nachricht bearbeiten';

  @override
  String get regenerateConfirm => 'Diese Antwort neu generieren?';

  @override
  String get continueGeneration => 'Generierung fortsetzen';

  @override
  String get continueGenerationPrompt => 'Setze die vorherige Antwort ab der Stelle fort, an der sie unterbrochen wurde. Wiederhole keine bereits geschriebenen Inhalte.';

  @override
  String get forkConversation => 'Ab hier verzweigen';

  @override
  String get deleteMessage => 'Nachricht löschen';

  @override
  String get deleteMessageConfirm => 'Diese Nachricht löschen?';

  @override
  String get messageOptions => 'Nachrichtenoptionen';

  @override
  String get presetIssuesTitle => 'Probleme beim Laden von Vorlagen';

  @override
  String presetIssuesCount(int count) {
    return '$count Probleme – zum Anzeigen tippen';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return 'Integrierte Vorlagendatei nicht gefunden (geprüft: $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'Eigene Vorlagen-JSON ist beschädigt; gesichert unter $backup';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return 'Charakterkartendatei fehlt: $name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return 'Charakterkartendatei nicht lesbar: $name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return 'Weltwissen-Datei fehlt oder ist ungültig: $name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return 'Ein eigener Vorlageneintrag konnte nicht gelesen werden: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return 'Eigene Vorlagen konnten nicht gespeichert werden: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return 'Ältere Vorlagen konnten nicht gesichert werden; Migration übersprungen: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return 'Eigene Vorlagen-JSON ist beschädigt und die Sicherung ist fehlgeschlagen: $detail';
  }

  @override
  String get presetBrokenLabel => 'Datei fehlt';

  @override
  String presetBrokenReason(String reason) {
    return 'Grund: $reason';
  }

  @override
  String get presetUnavailableTitle => 'Charakter nicht verfügbar';

  @override
  String get presetUnavailableMessage => 'Die in diesem Gespräch verwendete Charaktervorlage fehlt oder wurde gelöscht.';

  @override
  String get presetDisableAndSend => 'Rollenmodus deaktivieren und senden';

  @override
  String get presetUnavailableBadge => 'Charakter nicht verfügbar';

  @override
  String get builtInPresets => 'Integrierte Vorlagen';

  @override
  String get userPresets => 'Eigene Vorlagen';

  @override
  String get noPresetsAvailable => 'Keine Vorlagen verfügbar';

  @override
  String get importXmlHint => 'Tippen Sie oben rechts auf „+“, um Vorlagendateien zu importieren';

  @override
  String get importPresetDialogTitle => 'Vorlage importieren';

  @override
  String get presetNamePlaceholder => 'Vorlagenname';

  @override
  String get descriptionPlaceholder => 'Beschreibung';

  @override
  String get authorPlaceholder => 'Autor';

  @override
  String get importButton => 'Importieren';

  @override
  String get presetImportErrorTitle => 'Import der Charakterkarte fehlgeschlagen';

  @override
  String get presetImportErrorEmpty => 'Die Datei ist leer.';

  @override
  String get presetImportErrorTooLarge => 'Die Datei überschreitet das Limit von 200 KB.';

  @override
  String get presetImportErrorInvalidUtf8 => 'Die Datei ist kein gültiger UTF-8-Text.';

  @override
  String get presetImportErrorInvalidXml => 'Das XML ist fehlerhaft.';

  @override
  String get presetImportErrorInvalidRoot => 'Das Wurzelelement muss <system_instruction> sein.';

  @override
  String get presetImportWarningNameMissing => 'Kein <role_name> gefunden; der Dateiname wird verwendet.';

  @override
  String get presetImportDuplicateTitle => 'Charakterkarte existiert bereits';

  @override
  String presetImportDuplicateMessage(String name) {
    return '„$name“ existiert bereits. Trotzdem importieren?';
  }

  @override
  String get presetImportAnyway => 'Trotzdem importieren';

  @override
  String get presetIconLabel => 'Symbol';

  @override
  String get presetVersionPlaceholder => 'Version';

  @override
  String get presetLanguageLabel => 'Sprache';

  @override
  String get presetLanguageAny => 'Beliebig';

  @override
  String get presetTagsLabel => 'Tags';

  @override
  String get presetLengthLabel => 'Länge';

  @override
  String get presetTagsPlaceholder => 'Tags (kommagetrennt)';

  @override
  String get presetFilterAll => 'Alle';

  @override
  String get presetFilterNoResults => 'Keine Vorlagen entsprechen diesem Filter';

  @override
  String get presetDuplicate => 'In eigene Vorlagen kopieren';

  @override
  String get presetDuplicateSuffix => ' (Kopie)';

  @override
  String get presetExport => 'Karte exportieren';

  @override
  String get presetExportSuccess => 'Exportiert';

  @override
  String get presetExportFailed => 'Export fehlgeschlagen';

  @override
  String get includePresetCard => 'Inhalt der Charakterkarte einschließen';

  @override
  String get includePresetCardHint => 'Kann eigene oder private Inhalte enthalten; gilt nur für JSON- und LumenFlow-Formate';

  @override
  String get importPresetSnapshotTitle => 'Charakterkarte importieren';

  @override
  String importPresetSnapshotMessage(String name) {
    return 'Charakterkarte „$name“ importieren?';
  }

  @override
  String presetTokenEstimate(int count) {
    return 'Ca. $count Tokens';
  }

  @override
  String get presetTokenWarning => 'Über 4.000 Tokens: Wird in jeder Runde übermittelt und erhöht den Kontextverbrauch.';

  @override
  String get presetTokenStrongWarning => 'Über 8.000 Tokens: Kürzen Sie die Vorlage nach Möglichkeit, um Token-Verbrauch und Latenz zu verringern.';

  @override
  String get deletePresetDialogTitle => 'Vorlage löschen';

  @override
  String deletePresetConfirm(String presetName) {
    return 'Vorlage „$presetName“ löschen?';
  }

  @override
  String importFailedError(String error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String deleteFailedError(String error) {
    return 'Löschen fehlgeschlagen: $error';
  }

  @override
  String get filePathError => 'Dateipfad konnte nicht ermittelt werden';

  @override
  String get unsupportedFileType => 'Nicht unterstützter Dateityp';

  @override
  String get authorLabel => 'Autor:';

  @override
  String get versionLabel => 'Version:';

  @override
  String loadPresetsFailed(String error) {
    return 'Vorlagen konnten nicht geladen werden: $error';
  }

  @override
  String get currentTime => 'Im Folgenden steht die aktuelle Uhrzeit; nenne sie nicht von dir aus, sofern der Benutzer nicht danach fragt:';

  @override
  String get chatBackground => 'Gesprächshintergrund';

  @override
  String get selectBackgroundImage => 'Hintergrundbild auswählen';

  @override
  String get changeBackgroundImage => 'Hintergrundbild ändern';

  @override
  String get selectBackgroundImageDesc => 'Eigenes Hintergrundbild für Gespräche festlegen';

  @override
  String get currentBackgroundImage => 'Hintergrundbild festgelegt';

  @override
  String get clear => 'Entfernen';

  @override
  String get backgroundOpacity => 'Hintergrund-Deckkraft';

  @override
  String get backgroundOpacityDesc => 'Deckkraft des Hintergrundbilds anpassen';

  @override
  String get selectImageFailed => 'Bild konnte nicht ausgewählt werden';

  @override
  String get clearBackgroundImage => 'Hintergrundbild entfernen';

  @override
  String get clearBackgroundImageConfirm => 'Aktuelles Hintergrundbild entfernen?';

  @override
  String get birthday => 'Geburtstag';

  @override
  String get birthdayHint => 'Geburtstag auswählen';

  @override
  String get selectBirthday => 'Geburtstag auswählen';

  @override
  String get toolManagement => 'Tool-Verwaltung';

  @override
  String get promptTools => 'Tools';

  @override
  String get addTimeToPrompt => 'Uhrzeit';

  @override
  String get addTimeToPromptDesc => 'Aktuelles Datum und Uhrzeit abrufen';

  @override
  String get builtinCalculator => 'Rechner';

  @override
  String get builtinCalculatorDesc => 'Mathematische und arithmetische Berechnungen ausführen';

  @override
  String get builtinTextTools => 'Text-Tools';

  @override
  String get builtinTextToolsDesc => 'Textunterschiede vergleichen und Textstatistiken berechnen';

  @override
  String get builtinDateMath => 'Datumsberechnung';

  @override
  String get builtinDateMathDesc => 'Datumsdifferenzen, Datumsaddition und Wochentage berechnen';

  @override
  String get builtinLunarCalendar => 'Mondkalender';

  @override
  String get builtinLunarCalendarDesc => 'Gregorianische Daten und chinesische Mondkalenderdaten umrechnen';

  @override
  String get builtinUserProfile => 'Benutzerprofil';

  @override
  String get builtinUserProfileDesc => 'Dem Modell erlauben, Name, Geschlecht und Geburtstag bei Bedarf abzurufen';

  @override
  String get builtinUnitConvert => 'Einheitenumrechner';

  @override
  String get builtinUnitConvertDesc => 'Gängige Einheiten für Länge, Masse, Temperatur und mehr umrechnen';

  @override
  String get builtinCurrencyConvert => 'Währungsrechner';

  @override
  String get builtinCurrencyConvertDesc => 'Währungen anhand der Tageskurse von UnionPay, Visa und Mastercard vergleichen und umrechnen';

  @override
  String get worldInfo => 'Weltwissen';

  @override
  String get worldInfoBackground => 'Welthintergrund';

  @override
  String get worldInfoInjectionNotice => 'Im Folgenden stehen Hintergrundinformationen aus dem Weltwissen, keine Nachricht des Benutzers. Nutze sie natürlich und gib sie nicht wörtlich wieder.';

  @override
  String get worldInfoEntryPriorityLabel => 'Priorität';

  @override
  String get worldInfoEntryGroupLabel => 'Gruppe';

  @override
  String get worldInfoEntryProbabilityLabel => 'Wahrscheinlichkeit';

  @override
  String get worldInfoEntryStickyLabel => 'Haftdauer';

  @override
  String get worldInfoEntryCooldownLabel => 'Abklingzeit';

  @override
  String get worldInfoEntryRecursionLabel => 'Rekursion';

  @override
  String get worldInfoCategoryCharacter => 'Charakter';

  @override
  String get worldInfoCategoryLocation => 'Ort';

  @override
  String get worldInfoCategoryItem => 'Gegenstand';

  @override
  String get worldInfoCategoryRule => 'Regel';

  @override
  String get worldInfoCategoryEvent => 'Ereignis';

  @override
  String get worldInfoCategoryLore => 'Hintergrund';

  @override
  String get worldInfoCategoryOther => 'Sonstiges';

  @override
  String get worldInfoMatchSubstring => 'Teilzeichenfolge';

  @override
  String get worldInfoMatchWord => 'Wort';

  @override
  String get worldInfoMatchRegex => 'Regex';

  @override
  String get worldInfoPositionSystem => 'System-Prompt';

  @override
  String get worldInfoPositionBeforePreset => 'Vor der Charakterkarte';

  @override
  String get worldInfoPositionAfterPreset => 'Nach der Charakterkarte';

  @override
  String get worldInfoPositionAtDepth => 'In Gesprächstiefe';

  @override
  String get worldInfoSkipDisabled => 'Deaktiviert';

  @override
  String get worldInfoSkipNoPrimaryKey => 'Hauptschlüssel nicht getroffen';

  @override
  String get worldInfoSkipMissingSecondaryKey => 'Nebenschlüssel nicht getroffen';

  @override
  String get worldInfoSkipCooldown => 'In Abklingzeit';

  @override
  String get worldInfoSkipProbability => 'Wahrscheinlichkeit nicht erfüllt';

  @override
  String get worldInfoSkipGroup => 'Ein anderer Eintrag der Gruppe ist aktiv';

  @override
  String get worldInfoSkipBudget => 'Token-Budget überschritten';

  @override
  String get worldInfoTestText => 'Testtext';

  @override
  String get worldInfoMatched => 'Getroffene Einträge';

  @override
  String get worldInfoUnmatched => 'Inaktive Einträge';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return 'Hintergrund $background · Einträge $entry · Gesamt $total Tokens';
  }

  @override
  String get worldInfoNoMatches => 'Keine Einträge getroffen';

  @override
  String get lumenflowInvalidArchive => 'Ungültiges LumenFlow-Archiv';

  @override
  String get lumenflowMissingCharacter => 'Im LumenFlow-Archiv fehlt die Charakterkartendatei';

  @override
  String get lumenflowWorldInfoInvalid => 'Weltwissen-Datei ist ungültig oder beschädigt';

  @override
  String get lumenflowAvatarInvalid => 'Avatarbild ist ungültig oder beschädigt';

  @override
  String get lumenflowIllustrationInvalid => 'Illustrationsbild ist ungültig oder beschädigt';

  @override
  String get lumenflowLegacyUnsupported => 'Älteres LumenFlow-Format wird nicht unterstützt';

  @override
  String get presetSectionWorldviewBackground => 'Weltbild & Hintergrund';

  @override
  String get presetSectionAppearance => 'Erscheinungsbild & Merkmale';

  @override
  String get presetSectionPersonality => 'Persönlichkeit & Logik';

  @override
  String get presetSectionAddressing => 'Anrederegeln';

  @override
  String get presetSectionLinguistic => 'Sprachstil';

  @override
  String get presetSectionBehavior => 'Verhalten & Erzählstil';

  @override
  String get presetSectionInteraction => 'Interaktionsstrategie';

  @override
  String get presetSectionInternalMonologue => 'Innerer Monolog';

  @override
  String get presetSectionEmotionalDepth => 'Emotionale Tiefe';

  @override
  String get presetSectionKnowledgeFilter => 'Wissensgrenzen';

  @override
  String get presetSectionNegativeConstraints => 'Ausschlussregeln';

  @override
  String get presetSectionExampleDialogue => 'Beispieldialoge';

  @override
  String get presetSectionUserProfile => 'Benutzerprofil';

  @override
  String get presetDetailNoWorldInfo => 'Für diese Charakterkarte ist kein Weltwissen konfiguriert.';

  @override
  String get presetDetailNoIllustration => 'Keine Illustration';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return 'Einträge $entries · Scantiefe $scanDepth · Budget $budget Tokens';
  }

  @override
  String get providersAndModels => 'Anbieter & Modelle';

  @override
  String get conversationAndMemory => 'Gespräch & Gedächtnis';

  @override
  String get appearanceAndLanguage => 'Darstellung & Sprache';

  @override
  String get notificationsDataAbout => 'System & Daten';

  @override
  String get characters => 'Charaktere';

  @override
  String get mcpServers => 'MCP-Server';

  @override
  String get addMcpServer => 'MCP-Server hinzufügen';

  @override
  String get deleteMcpServer => 'MCP-Server löschen';

  @override
  String get mcpServerName => 'Servername';

  @override
  String get mcpServerUrl => 'Server-URL';

  @override
  String get mcpTestConnection => 'Verbindung testen';

  @override
  String mcpConnectedToolsCount(int count) {
    return 'Verbunden, $count Tools gefunden';
  }

  @override
  String get mcpNoToolsReturned => 'Verbunden, keine Tools zurückgegeben';

  @override
  String get mcpInvalidConfig => 'Bitte geben Sie einen Namen und eine gültige URL ein';

  @override
  String get mcpHeadersTitle => 'Anfrage-Header';

  @override
  String get addHeader => 'Header hinzufügen';

  @override
  String get headerKeyPlaceholder => 'Schlüssel (z. B. Authorization)';

  @override
  String get headerValuePlaceholder => 'Wert';

  @override
  String get mcpPlatformSupported => 'Die aktive Plattform unterstützt Tool-Aufrufe über HTTP / SSE MCP-Server.';

  @override
  String get mcpPlatformUnsupported => 'Die aktive Plattform unterstützt keine Tool-Aufrufe.';

  @override
  String get inspectorMemoryAndLore => 'Gedächtnis & Weltwissen';

  @override
  String get worldInfoTriggerTest => 'Auslösetest';

  @override
  String get startChat => 'Gespräch starten';

  @override
  String get editPreset => 'Vorlage bearbeiten';

  @override
  String get enablePlatform => 'Als aktiven Anbieter festlegen';

  @override
  String get availableModels => 'Verfügbare Modelle';

  @override
  String get defaultModelLabel => 'Standardmodell';

  @override
  String get userProfileSummarySubtitle => 'Profil, Geschlecht & Geburtstag';

  @override
  String get pinnedConversations => 'Angeheftet';

  @override
  String get recentConversations => 'Zuletzt';

  @override
  String get exportAction => 'Exportieren';

  @override
  String get presetOverview => 'Charakter';

  @override
  String get worldInfoSkipStageLocked => 'Stufe gesperrt';

  @override
  String get worldInfoSkipMetricLocked => 'Kennzahlbedingung nicht erfüllt';

  @override
  String presetIssueGrowthInvalid(String name) {
    return 'Entwicklungskonfiguration für „$name“ ist ungültig oder beschädigt; als Standardkarte geladen';
  }

  @override
  String get lumenflowGrowthInvalid => 'Entwicklungskonfigurationsdatei ist ungültig oder beschädigt und wird übersprungen';

  @override
  String get lumenflowStageImagesInvalid => 'Einige Stufenbilder sind ungültig oder beschädigt und werden übersprungen';

  @override
  String get growthBadgeLabel => 'Entwicklung';

  @override
  String growthStageSummary(int count) {
    return 'Entwicklung · $count Stufen';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return 'Entwicklung · $count Stufen · Verzweigt';
  }

  @override
  String get growthEndingBadge => 'Ende';

  @override
  String get growthCustomNickname => 'Besonderer Spitzname';

  @override
  String get growthMetricsSection => 'Entwicklungskennzahlen';

  @override
  String get growthMilestonesSection => 'Entwicklungsmeilensteine';

  @override
  String get growthMilestonesEmpty => 'Noch keine Meilensteine erreicht; der Fortschritt wird im Gespräch automatisch aktualisiert.';

  @override
  String get growthControlsSection => 'Entwicklungssteuerung';

  @override
  String get growthSwitchStage => 'Stufe wechseln';

  @override
  String get growthSwitchStageTitle => 'Stufe auswählen';

  @override
  String get growthLockAuto => 'Automatische Entwicklung sperren';

  @override
  String get growthLockAutoDesc => 'In der aktuellen Stufe bleiben und automatische Übergänge pausieren';

  @override
  String get growthResetAction => 'Entwicklung in diesem Gespräch zurücksetzen';

  @override
  String get growthResetTitle => 'Entwicklungsfortschritt zurücksetzen';

  @override
  String get growthResetConfirm => 'Stufe, Entwicklungskennzahlen und Meilensteine für dieses Gespräch zurücksetzen? Nachrichten bleiben erhalten.';

  @override
  String get growthMemoryCompressionOffHint => 'Für die automatische Entwicklung muss die Gedächtniskomprimierung aktiviert sein. Sie können Stufen weiterhin manuell wechseln.';

  @override
  String growthStageChangedBanner(String stage) {
    return 'Stufenübergang · „$stage“ erreicht';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · „$stage“ erreicht';
  }

  @override
  String get growthSpoilerToggle => 'Vollständige Entwicklung & verborgenes Weltwissen anzeigen';

  @override
  String get growthStagesOverview => 'Entwicklungsstufen';

  @override
  String growthHiddenLoreCount(int count) {
    return '$count verborgene Einträge können in diesem Gespräch freigeschaltet werden';
  }

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return 'Freigeschaltet: $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'Stufe simulieren';

  @override
  String get growthPlaythroughNote => 'Der Entwicklungsfortschritt wird pro Gespräch gespeichert; neue Gespräche beginnen in der Ausgangsstufe.';

  @override
  String get growthManualSwitchReason => 'Manueller Stufenwechsel';

  @override
  String get growthLockedBadge => 'Gesperrt';

  @override
  String get builtinWebSearch => 'Websuche & Abruf';

  @override
  String get builtinWebSearchDesc => 'Durchsucht das Web über konfigurierte Suchmaschinen und extrahiert den Hauptinhalt';

  @override
  String get studioCreateCharacterCard => 'Neue Charakterkarte';

  @override
  String get studioImportCharacterCard => 'Charakterkarte importieren (.lumenflow / XML / TXT)';

  @override
  String get studioTitleNew => 'Charakter-Studio';

  @override
  String get studioTitleEdit => 'Charakterkarte bearbeiten';

  @override
  String get studioDraftsButton => 'Entwürfe';

  @override
  String get studioTabCharacter => 'Karte';

  @override
  String get studioTabWorldInfo => 'Weltwissen';

  @override
  String get studioTabGrowth => 'Entwicklung';

  @override
  String get studioTabMeta => 'Medien';

  @override
  String get studioTabPreview => 'Export';

  @override
  String get studioEmptyContentTitle => 'Leerer Inhalt';

  @override
  String get studioEmptyContentMessage => 'Bitte füllen Sie zuerst die Charakterfelder oder den Rohtext aus.';

  @override
  String get studioExportInvalidTitle => '.lumenflow kann nicht exportiert werden';

  @override
  String get studioExportInvalidMessage => 'Bitte erstellen Sie zuerst eine gültige <system_instruction>-XML-Charakterkarte.';

  @override
  String get studioExportFailedTitle => 'Export fehlgeschlagen';

  @override
  String get studioUnnamedCharacter => 'Unbenannter Charakter';

  @override
  String studioDraftsTitle(Object count) {
    return 'Lokale Entwürfe ($count)';
  }

  @override
  String get studioNewBlankCard => 'Neue leere Karte';

  @override
  String get studioNoDrafts => 'Noch keine gespeicherten Entwürfe. Entwürfe werden beim Bearbeiten automatisch gesichert.';

  @override
  String get studioCurrentDraftSuffix => ' (Aktuell)';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return 'Aktualisiert $day.$month., $time';
  }

  @override
  String get studioEditModeSection => 'Bearbeitungsmodus';

  @override
  String get studioEditModeFooter => 'Das strukturierte Formular erzeugt automatisch standardkonformes <system_instruction>-XML; im Rohmodus können Sie XML / TXT direkt einfügen oder feinabstimmen.';

  @override
  String get studioModeStructured => 'Strukturiertes Formular';

  @override
  String get studioModeRaw => 'Rohes XML / TXT';

  @override
  String get studioRawSourceSection => 'Roher Prompt-Quelltext';

  @override
  String get studioRawSourceLabel => 'XML- / TXT-Inhalt';

  @override
  String get studioMetaCoreSection => 'Kernidentität (Meta)';

  @override
  String get studioRoleNameLabel => 'Charaktername';

  @override
  String get studioRoleNamePlaceholder => 'z. B. Lu Yao';

  @override
  String get studioRoleNameEnLabel => 'Englischer Name / Alias (optional)';

  @override
  String get studioRoleNameEnPlaceholder => 'z. B. Aria';

  @override
  String get studioIdentityLabel => 'Identität';

  @override
  String get studioIdentityPlaceholder => 'Kurze Rolle, Beruf oder Beziehung zum Benutzer';

  @override
  String get studioPhilosophyLabel => 'Kernphilosophie';

  @override
  String get studioPhilosophyPlaceholder => 'Zentrale Überzeugungen, Prinzipien oder innere Motivation';

  @override
  String get studioAppearancePersonalitySection => 'Erscheinungsbild & Persönlichkeit';

  @override
  String get studioAppearanceLabel => 'Erscheinungsbild (<appearance_traits>)';

  @override
  String get studioAppearancePlaceholder => 'Haare, Augen, Kleidung, Auftreten und visuelle Details';

  @override
  String get studioPersonalityLabel => 'Persönlichkeitslogik (<personality_logic>)';

  @override
  String get studioPersonalityPlaceholder => 'Charakterzüge, Kontraste, emotionale Auslöser, Beweggründe';

  @override
  String get studioSpeechInteractionSection => 'Sprache & Interaktion';

  @override
  String get studioAddressingLabel => 'Anrede (<addressing_protocol>)';

  @override
  String get studioAddressingPlaceholder => 'Selbstbezeichnung und Anrede des Benutzers';

  @override
  String get studioLinguisticLabel => 'Sprachstil (<linguistic_style>)';

  @override
  String get studioLinguisticPlaceholder => 'Redewendungen, Rhythmus, Wortschatz, Zeichensetzung';

  @override
  String get studioBehaviorLabel => 'Verhalten & Erzählstil (<behavior_narrative_rules>)';

  @override
  String get studioBehaviorPlaceholder => 'Handlungsbeschreibungen, Perspektive, Erzähltempo';

  @override
  String get studioInteractionLabel => 'Interaktionsstrategie (<interaction_strategy>)';

  @override
  String get studioInteractionPlaceholder => 'Umgang mit Fragen, Zuspruch oder Gesprächsführung';

  @override
  String get studioAdvancedSection => 'Erweiterte Psyche & Regeln (optional)';

  @override
  String get studioAdvancedCollapse => 'Erweiterte Tags ausblenden';

  @override
  String get studioAdvancedExpand => 'Innerer Monolog / Emotionale Tiefe / Wissen / Ausschlussregeln anzeigen';

  @override
  String get studioInternalMonologueLabel => 'Innerer Monolog (<internal_monologue>)';

  @override
  String get studioInternalMonologuePlaceholder => 'Optional: Darstellung innerer Gedanken';

  @override
  String get studioEmotionalDepthLabel => 'Emotionale Tiefe (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => 'Optional: Emotionale Ebenen und Verletzlichkeit';

  @override
  String get studioKnowledgeFilterLabel => 'Wissensgrenzen (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => 'Optional: Was der Charakter weiß und nicht weiß';

  @override
  String get studioNegativeConstraintsLabel => 'Ausschlussregeln (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => 'Optional: Unzulässiges OOC-Verhalten, nicht für den Benutzer sprechen usw.';

  @override
  String get studioExampleSection => 'Beispieldialoge';

  @override
  String get studioExampleLabel => 'Beispieldialoge (<example_dialogue>)';

  @override
  String get studioExamplePlaceholder => '1–3 Beispielwechsel angeben, um Tonfall und Stil zu verankern';

  @override
  String get studioMetaProfileSection => 'Karten-Metadaten';

  @override
  String get studioVisualAssetsSection => 'Avatar & Illustration';

  @override
  String get studioVisualAssetsFooter => 'Unterstützt PNG / JPG / WebP. Bilder werden automatisch normiert (1:1 für Avatare, Hochformat-PNG mit Transparenz für Illustrationen).';

  @override
  String get studioAvatarTitle => 'Avatar';

  @override
  String get studioIllustrationTitle => 'Illustration';

  @override
  String get studioAssetSet => 'Festgelegt';

  @override
  String get studioAssetUnset => 'Nicht festgelegt';

  @override
  String get studioPickImage => 'Bild auswählen';

  @override
  String get studioReplaceImage => 'Ersetzen';

  @override
  String get studioWorldInfoSwitchSection => 'Weltwissen';

  @override
  String get studioWorldInfoSwitchFooter => 'Fügt der Karte world_info.json hinzu, um Hintergrundwissen anhand von Stichwörtern dynamisch einzubinden.';

  @override
  String get studioWorldInfoEnable => 'Weltwissen aktivieren';

  @override
  String get studioWorldInfoGlobalSection => 'Globaler Hintergrund & Budget';

  @override
  String get studioWorldInfoBgLabel => 'Welthintergrund (immer eingebunden)';

  @override
  String get studioWorldInfoBgPlaceholder => 'Atmosphäre, Epoche, grundlegende Weltregeln usw.';

  @override
  String get studioWorldInfoScanDepth => 'Scantiefe';

  @override
  String get studioWorldInfoBudget => 'Token-Budget';

  @override
  String get studioWorldInfoMinAct => 'Min. aktiv';

  @override
  String get studioWorldInfoRecDepth => 'Rekursion';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return 'Weltwissen-Einträge ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'Titel, Schlüsselwörter oder Inhalt suchen…';

  @override
  String get studioWorldInfoAddEntry => 'Eintrag hinzufügen';

  @override
  String get studioWorldInfoEmptyEntries => 'Noch keine Weltwissen-Einträge. Tippen Sie auf „Eintrag hinzufügen“, um einen zu erstellen.';

  @override
  String get studioWorldInfoNoMatch => 'Keine passenden Einträge.';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return 'Schlüssel: $keys · Priorität $priority';
  }

  @override
  String get studioWorldInfoTestSection => 'Auslösetest';

  @override
  String get studioWorldInfoTestPlaceholder => 'Beispielnachricht eingeben, um getroffene Einträge zu testen…';

  @override
  String get studioWorldInfoTestRun => 'Testen';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return '$count Einträge getroffen · ~$tokens Tokens';
  }

  @override
  String get studioWiEntryNewTitle => 'Neuer Weltwissen-Eintrag';

  @override
  String get studioWiEntryEditTitle => 'Weltwissen-Eintrag bearbeiten';

  @override
  String get studioWiEntryInvalidTitle => 'Eintrag kann nicht gespeichert werden';

  @override
  String get studioWiEntryInvalidMessage => 'Bitte geben Sie mindestens 1 Auslöseschlüsselwort und den Inhalt ein.';

  @override
  String get studioWiEntryTriggerSection => 'Auslöser & Inhalt';

  @override
  String get studioWiEntryEnable => 'Aktiviert';

  @override
  String get studioWiEntryTitleLabel => 'Titel';

  @override
  String get studioWiEntryTitlePlaceholder => 'z. B. Gesetze des Sternenhafens';

  @override
  String get studioWiEntryKeysLabel => 'Hauptschlüssel (durch Komma oder Zeilenumbruch getrennt)';

  @override
  String get studioWiEntryKeysPlaceholder => 'Sternenhafen, Hafenbehörde, Passierschein';

  @override
  String get studioWiEntrySecKeysLabel => 'Nebenschlüssel (optional, müssen mit Hauptschlüsseln zutreffen)';

  @override
  String get studioWiEntrySecKeysPlaceholder => 'Leer lassen, wenn nur Hauptschlüssel erforderlich sind';

  @override
  String get studioWiEntryContentLabel => 'Inhalt';

  @override
  String get studioWiEntryContentPlaceholder => 'Hintergrundwissen, das bei Treffern eingebunden wird';

  @override
  String get studioWiEntryMatchSection => 'Abgleich & Position';

  @override
  String get studioWiEntryCategory => 'Kategorie';

  @override
  String get studioWiEntryMatchMode => 'Abgleichmodus';

  @override
  String get studioWiMatchSubstring => 'Teilzeichenfolge';

  @override
  String get studioWiMatchWord => 'Ganzes Wort';

  @override
  String get studioWiMatchRegex => 'Regex';

  @override
  String get studioWiEntryPosition => 'Position';

  @override
  String get studioWiPosBeforePreset => 'Vor Karte';

  @override
  String get studioWiPosAfterPreset => 'Nach Karte';

  @override
  String get studioWiPosAtDepth => 'In Tiefe';

  @override
  String get studioWiEntryCaseSensitive => 'Groß-/Kleinschreibung beachten';

  @override
  String get studioWiEntryRecursive => 'Rekursive Auslöser zulassen';

  @override
  String get studioWiEntryAdvancedSection => 'Erweiterte Steuerung';

  @override
  String get studioWiEntryPriority => 'Priorität (höhere Werte zuerst)';

  @override
  String get studioWiEntryDepth => 'Tiefe (Nachrichten ab der neuesten)';

  @override
  String get studioWiEntryGroup => 'Ausschlussgruppe (max. 1 Eintrag pro Gruppe aktiv)';

  @override
  String get studioWiEntryGroupPlaceholder => 'Optional';

  @override
  String get studioWiEntryProbability => 'Wahrscheinlichkeit (0–100)';

  @override
  String get studioWiEntrySticky => 'Haftdauer (Runden)';

  @override
  String get studioWiEntryCooldown => 'Abklingzeit (Runden)';

  @override
  String get studioWiCatCharacter => 'Charakter';

  @override
  String get studioWiCatLocation => 'Ort';

  @override
  String get studioWiCatItem => 'Gegenstand';

  @override
  String get studioWiCatRule => 'Regel';

  @override
  String get studioWiCatEvent => 'Ereignis';

  @override
  String get studioWiCatLore => 'Hintergrund';

  @override
  String get studioWiCatOther => 'Sonstiges';

  @override
  String get studioGrowthSwitchSection => 'Charakterentwicklung';

  @override
  String get studioGrowthSwitchFooter => 'Fügt growth.json hinzu, um Vertrautheit, eigene Kennzahlen und Beziehungsstufen pro Gespräch zu verfolgen.';

  @override
  String get studioGrowthEnable => 'Entwicklungssystem aktivieren';

  @override
  String get studioGrowthIntimacySection => 'Integrierte Vertrautheitsachse';

  @override
  String get studioGrowthIntimacyLabel => 'Anzeigename (standardmäßig „Vertrautheit“)';

  @override
  String get studioGrowthIntimacyLabelPh => 'z. B. Vertrauen / Bindung';

  @override
  String get studioGrowthIntimacyDesc => 'Bedeutungshinweis (für das Modell)';

  @override
  String get studioGrowthIntimacyDescPh => 'z. B. Vertrautheit und Vertrauen, nicht zwingend romantisch';

  @override
  String get studioGrowthInitVal => 'Startwert (0–100)';

  @override
  String get studioGrowthMaxGain => 'Max. +/Runde';

  @override
  String get studioGrowthMaxLoss => 'Max. -/Runde';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return 'Eigene Kennzahlen ($count/$max)';
  }

  @override
  String get studioGrowthAddMetric => 'Eigene Kennzahl hinzufügen';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return 'Entwicklungsstufen ($count/$max)';
  }

  @override
  String get studioGrowthAddStage => 'Stufe hinzufügen';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return 'Bereich $min–$max · Start $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · Verborgen';

  @override
  String get studioGrowthStageInitialTag => 'Start';

  @override
  String get studioGrowthStageEndingTag => 'Ende';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID: $id · $transitions Übergänge$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · Avatar';

  @override
  String get studioGrowthStageIllustrationTag => ' · Illustration';

  @override
  String get studioGrowthMetricNewTitle => 'Neue Kennzahl';

  @override
  String get studioGrowthMetricEditTitle => 'Kennzahl bearbeiten';

  @override
  String get studioGrowthMetricInvalid => 'Die ID muss mit einem Kleinbuchstaben beginnen (nur a-z, 0-9, _, nicht intimacy) und einen Anzeigenamen haben.';

  @override
  String get studioGrowthMetricDefSection => 'Kennzahldefinition';

  @override
  String get studioGrowthMetricIdLabel => 'ID (Kleinbuchstaben)';

  @override
  String get studioGrowthMetricNameLabel => 'Anzeigename';

  @override
  String get studioGrowthMetricNamePh => 'Vertrauen';

  @override
  String get studioGrowthMetricDescLabel => 'Beschreibung (optional)';

  @override
  String get studioGrowthMetricDescPh => 'Grad des Vertrauens gegenüber dem Benutzer';

  @override
  String get studioGrowthMetricMinLabel => 'Min.';

  @override
  String get studioGrowthMetricMaxLabel => 'Max.';

  @override
  String get studioGrowthMetricInitLabel => 'Start';

  @override
  String get studioGrowthMetricHideSwitch => 'Wert vor dem Benutzer verbergen';

  @override
  String get studioGrowthStageNewTitle => 'Neue Stufe';

  @override
  String get studioGrowthStageEditTitle => 'Stufe bearbeiten';

  @override
  String get studioGrowthStageInvalid => 'Die Stufen-ID muss mit einem Kleinbuchstaben beginnen (nur a-z, 0-9, _) und einen Stufennamen haben.';

  @override
  String get studioGrowthStageBasicSection => 'Stufeninformationen';

  @override
  String get studioGrowthStageIdLabel => 'Stufen-ID (Kleinbuchstaben)';

  @override
  String get studioGrowthStageNameLabel => 'Stufenname';

  @override
  String get studioGrowthStageNamePh => 'Erste Begegnung';

  @override
  String get studioGrowthStageSummaryLabel => 'Zusammenfassung';

  @override
  String get studioGrowthStageSummaryPh => 'Beziehungszustand in dieser Stufe beschreiben';

  @override
  String get studioGrowthStageOverlayLabel => 'Prompt-Overlay';

  @override
  String get studioGrowthStageOverlayPh => 'Verhaltenshinweise, die in dieser Stufe eingebunden werden';

  @override
  String get studioGrowthStageSetInitial => 'Als Ausgangsstufe festlegen';

  @override
  String get studioGrowthStageSetEnding => 'Als Endstufe festlegen';

  @override
  String get studioGrowthStageAssetsSection => 'Stufenspezifische Medien (optional)';

  @override
  String get studioGrowthStagePickAvatar => 'Stufen-Avatar';

  @override
  String get studioGrowthStageChangeAvatar => 'Avatar ändern';

  @override
  String get studioGrowthStagePickIllustration => 'Stufen-Illustration';

  @override
  String get studioGrowthStageChangeIllustration => 'Illustration ändern';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return 'Übergänge ($count)';
  }

  @override
  String get studioGrowthStageTransitionDefault => 'Kennzahlbedingung';

  @override
  String get studioGrowthStageAddTransition => 'Übergang hinzufügen';

  @override
  String get studioGrowthDefaultStageName => 'Erste Begegnung';

  @override
  String get studioGrowthDefaultStageSummary => 'Erstes Aufeinandertreffen und erste Eindrücke.';

  @override
  String get studioInvalidFormatTitle => 'Ungültiges Format';

  @override
  String get studioPreviewOverviewSection => 'Kartenübersicht';

  @override
  String get studioAnonymousAuthor => 'Anonym';

  @override
  String get studioPreviewStatsSection => 'Umfang & Module';

  @override
  String get studioPreviewStatsNotEnabled => 'Deaktiviert';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count Einträge (~$tokens Tokens)';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages Stufen · $metrics Kennzahlen (~$tokens Tokens)';
  }

  @override
  String get studioPreviewVisualAssets => 'Visuelle Medien';

  @override
  String get studioPreviewHasAvatar => 'Avatar';

  @override
  String get studioPreviewNoAvatar => 'Kein Avatar';

  @override
  String get studioPreviewHasIllustration => 'Illustration';

  @override
  String get studioPreviewNoIllustration => 'Keine Illustration';

  @override
  String get studioPreviewSaveSection => 'Speichern & Exportieren';

  @override
  String get studioPreviewSaveUpdate => 'Änderungen in Bibliothek speichern';

  @override
  String get studioPreviewSaveCreate => 'In Bibliothek speichern';

  @override
  String get studioPreviewExportArchive => '.lumenflow-Archiv exportieren';

  @override
  String get studioPreviewSourceSection => 'Quelltextvorschau';

  @override
  String get studioPreviewSourceCollapse => 'Quelltext ausblenden';

  @override
  String get studioPreviewSourceExpand => 'Generierten Kartenquelltext anzeigen';

  @override
  String get studioWorldInfoNameLabel => 'Name des Weltwissens';

  @override
  String get studioWorldInfoNamePlaceholder => 'z. B. Chroniken des Sternenhafens';

  @override
  String get studioWorldInfoDescLabel => 'Beschreibung (optional)';

  @override
  String get studioWorldInfoDescPlaceholder => 'Kurze Übersicht zu diesem Weltwissen';

  @override
  String get studioWorldInfoImportJson => 'JSON importieren';

  @override
  String get studioWorldInfoExportJson => 'JSON exportieren';

  @override
  String get studioWorldInfoEnableAll => 'Alle aktivieren';

  @override
  String get studioWorldInfoDisableAll => 'Alle deaktivieren';

  @override
  String get studioWorldInfoFilterAll => 'Alle';

  @override
  String get studioWorldInfoDuplicate => 'Duplizieren';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return 'Hintergrund $bg + Einträge $entry = Gesamt $total Tokens';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return '$count übersprungen ($reasons)';
  }

  @override
  String get studioWiEntryTagsLabel => 'Tags (kommagetrennt, optional)';

  @override
  String get studioWiEntryTagsPlaceholder => 'Kern, Fraktion, Stadt';

  @override
  String get studioWiEntryRegexInvalid => 'Ungültiger regulärer Ausdruck in den Schlüsselwörtern.';

  @override
  String get studioWiUnlockSection => 'Entwicklungs-Freischaltung (optional)';

  @override
  String get studioWiUnlockStagesLabel => 'Zulässige Stufen-IDs (kommagetrennt)';

  @override
  String get studioWiUnlockStagesPh => 'z. B. stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => 'Min. Vertrautheit';

  @override
  String get studioWiUnlockMaxIntimacy => 'Max. Vertrautheit';

  @override
  String get studioWiUnlockMetricsLabel => 'Kennzahlbedingungen (eine pro Zeile: trust >= 40)';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => 'Bis zur Freischaltung vor dem Benutzer verbergen';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return 'Ungültige Bedingungssyntax: $lines';
  }

  @override
  String get studioGrowthImportJson => 'JSON importieren';

  @override
  String get studioGrowthExportJson => 'JSON exportieren';

  @override
  String get studioGrowthValidationErrorTitle => 'Probleme in der Entwicklungskonfiguration';

  @override
  String get studioGrowthMetricMaxGainLabel => 'Max. Zuwachs / Runde';

  @override
  String get studioGrowthMetricMaxLossLabel => 'Max. Verlust / Runde';

  @override
  String get studioGrowthStageInitialRequired => 'Mindestens 1 Stufe muss als Ausgangsstufe markiert bleiben.';

  @override
  String get studioGrowthTransitionNewTitle => 'Neuer Übergang';

  @override
  String get studioGrowthTransitionEditTitle => 'Übergang bearbeiten';

  @override
  String get studioGrowthTransitionIdLabel => 'Übergangs-ID (Kleinbuchstaben)';

  @override
  String get studioGrowthTransitionTargetLabel => 'Zielstufe';

  @override
  String get studioGrowthTransitionTitleLabel => 'Meilensteintitel (optional)';

  @override
  String get studioGrowthTransitionTitlePh => 'z. B. Vertrauen fassen';

  @override
  String get studioGrowthTransitionPriorityLabel => 'Priorität (höhere Werte zuerst)';

  @override
  String get studioGrowthTransitionReversible => 'Umkehrbar';

  @override
  String get studioGrowthTransitionConditionsLabel => 'Kennzahlbedingungen (eine pro Zeile: intimacy >= 40)';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => 'Narrativer Auslöser (optional)';

  @override
  String get studioGrowthTransitionNarrativePh => 'z. B. Einander in einer Krise vertrauen';

  @override
  String get studioGrowthTransitionBeatLabel => 'Übergangsregie (optional)';

  @override
  String get studioGrowthTransitionBeatPh => 'Szenenhinweis beim Stufenübergang';

  @override
  String get studioGrowthTransitionInvalid => 'Bitte geben Sie eine gültige ID in Kleinbuchstaben, eine Zielstufe sowie mindestens eine Kennzahlbedingung oder einen narrativen Auslöser an.';

  @override
  String get studioGrowthTransitionNoTarget => 'Erstellen Sie mindestens 2 Stufen, bevor Sie einen Übergang hinzufügen.';

  @override
  String get studioRawToStructuredConfirmTitle => 'Zum strukturierten Formular wechseln?';

  @override
  String get studioRawToStructuredConfirmMessage => 'Der aktuelle Text ist kein standardkonformes <system_instruction>-XML (oder enthält Syntaxfehler). Beim Zurückwechseln werden stattdessen die bisherigen Formularfelder beibehalten. Fortfahren?';

  @override
  String get studioRawToStructuredConfirmAction => 'Wechseln';

  @override
  String get studioWiPosSystem => 'System';

  @override
  String get studioCopySuffix => ' (Kopie)';

  @override
  String get studioWiMerge => 'Zusammenführen';

  @override
  String studioWiMergeSuccess(int count) {
    return '$count Einträge zusammengeführt';
  }

  @override
  String get studioWiSelectVisible => 'Alle auswählen';

  @override
  String get studioWiClearSelection => 'Auswahl aufheben';

  @override
  String get studioWiEnableSelected => 'Auswahl aktivieren';

  @override
  String get studioWiDisableSelected => 'Auswahl deaktivieren';

  @override
  String get studioWiDeleteSelected => 'Auswahl löschen';

  @override
  String studioWiSelectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get studioWiLimitError => 'Limit für Weltwissen überschritten (max. 500 Einträge, Inhalt ≤ 4.000 Zeichen, ≤ 20 Schlüsselwörter, Regex ≤ 200 Zeichen, Gruppe ≤ 64 Zeichen).';

  @override
  String get studioWiKeysRegexLabel => 'Haupt-Regex-Schlüssel (einer pro Zeile)';

  @override
  String get studioWiSecondaryRegexLabel => 'Neben-Regex-Schlüssel (einer pro Zeile, optional)';

  @override
  String get studioWiTestHint => 'Eine simulierte Nachricht pro Zeile; die letzte Zeile ist die aktuelle.';

  @override
  String get studioWiTestStageLabel => 'Simulierte Stufe';

  @override
  String get studioWiTestIntimacyLabel => 'Simulierte Vertrautheit';

  @override
  String get studioWiSkipDisabled => 'Deaktiviert';

  @override
  String get studioWiSkipStageLocked => 'Stufe gesperrt';

  @override
  String get studioWiSkipMetricLocked => 'Kennzahl gesperrt';

  @override
  String get studioWiSkipNoPrimaryKey => 'Kein Hauptschlüssel getroffen';

  @override
  String get studioWiSkipMissingSecondaryKey => 'Nebenschlüssel fehlt';

  @override
  String get studioWiSkipCooldown => 'In Abklingzeit';

  @override
  String get studioWiSkipProbability => 'Wahrscheinlichkeit verfehlt';

  @override
  String get studioWiSkipGroup => 'Gruppenkonflikt';

  @override
  String get studioWiSkipBudget => 'Budget überschritten';

  @override
  String get studioDraftDuplicate => 'Duplizieren';

  @override
  String get studioDraftRename => 'Umbenennen';

  @override
  String get studioDraftRenameHint => 'Entwurfsnamen eingeben';

  @override
  String get studioImportFileAction => '.xml / .lumenflow ins Studio laden';

  @override
  String get studioDownloadXml => 'XML herunterladen';

  @override
  String get studioCopyXml => 'Inhalt kopieren';

  @override
  String get studioCopied => 'In die Zwischenablage kopiert';

  @override
  String get studioClearForm => 'Formular leeren';

  @override
  String get studioClearFormConfirm => 'Alle aktuellen Felder, das Weltwissen, die Entwicklungskonfiguration und Bilddateien löschen? Dieser Vorgang kann nicht rückgängig gemacht werden.';

  @override
  String studioValidationFailed(String error) {
    return 'Validierung fehlgeschlagen: $error';
  }

  @override
  String get studioGrowthTextTooLong => 'Text überschreitet das Zeichenlimit (Name ≤ 80, Zusammenfassung/Beschreibung ≤ 300, Overlay ≤ 2.000, Vertrautheitsbezeichnung ≤ 40).';

  @override
  String get studioInvalidNumberError => 'Bitte geben Sie eine gültige ganze Zahl ein.';

  @override
  String get tokenUsageTitle => 'Token-Verbrauch';

  @override
  String get tokenUsageEstimatedTitle => 'Token-Verbrauch (geschätzt)';

  @override
  String get tokenUsageInputLabel => 'Eingabe';

  @override
  String get tokenUsageOutputLabel => 'Ausgabe';

  @override
  String get tokenUsageTotalLabel => 'Gesamt';

  @override
  String tokenUsageCachedPart(String count) {
    return 'Gecacht $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return 'Denken $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return 'Ein $input · Aus $output · Gesamt $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '~$total Tokens';
  }

  @override
  String get conversationModelSelectorTitle => 'Gesprächsmodell';

  @override
  String get conversationModelBindingHint => 'Gilt nur für dieses Gespräch; die globale Standardeinstellung bleibt unverändert';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return 'Globalem Standard folgen ($platform · $model)';
  }

  @override
  String get lumenflowPassphraseRequired => 'Dieses Backup ist verschlüsselt. Bitte geben Sie die Passphrase ein.';

  @override
  String get lumenflowInvalidPassphrase => 'Falsche Passphrase oder beschädigte Backupdatei.';

  @override
  String get backupPassphraseSetTitle => 'Backup-Passphrase festlegen';

  @override
  String get backupPassphraseSetMessage => 'Legen Sie eine Passphrase fest, um Ihre API-Schlüssel und privaten Daten zu verschlüsseln. Bewahren Sie sie sicher auf – bei Verlust kann das Backup nicht wiederhergestellt werden.';

  @override
  String get backupPassphrasePlaceholder => 'Passphrase eingeben (mind. 6 Zeichen)';

  @override
  String get backupPassphraseConfirmPlaceholder => 'Passphrase bestätigen';

  @override
  String get backupPassphraseTooShort => 'Die Passphrase muss mindestens 6 Zeichen lang sein.';

  @override
  String get backupPassphraseMismatch => 'Die Passphrasen stimmen nicht überein.';

  @override
  String get backupPassphraseEnterTitle => 'Backup-Passphrase eingeben';

  @override
  String get backupPassphraseEnterMessage => 'Dieses Backup ist verschlüsselt. Geben Sie die Verschlüsselungs-Passphrase ein, um fortzufahren.';

  @override
  String get backupPassphraseEnterPlaceholder => 'Passphrase eingeben';

  @override
  String get backupPassphraseEmpty => 'Bitte geben Sie die Passphrase ein.';

  @override
  String get backupPassphraseUnlock => 'Entsperren & fortfahren';

  @override
  String get backupPassphraseEncryptAndExport => 'Verschlüsseln & exportieren';

  @override
  String get skillsSectionTitle => 'KI-Skills';

  @override
  String get skillsSectionFooter => 'Importieren Sie SKILL.md-Dateien oder ZIP-Skill-Pakete, damit die KI passende Arbeitsabläufe und Referenzen bei Bedarf automatisch laden kann.';

  @override
  String get skillsImportAction => 'Skill importieren (SKILL.md / ZIP)';

  @override
  String skillsImportSuccess(String name) {
    return 'Skill „$name“ importiert';
  }

  @override
  String get skillsImportFailed => 'Skill-Import fehlgeschlagen';

  @override
  String get skillsImportInvalidFormat => 'Keine gültige Skill-Datei. Bitte importieren Sie eine SKILL.md-Datei oder ein ZIP-Paket mit einer SKILL.md-Datei.';

  @override
  String get skillsImportMissingSkillFile => 'Keine SKILL.md-Datei im ZIP-Paket gefunden.';

  @override
  String get skillsImportAmbiguousSkillFile => 'Mehrere SKILL.md-Dateien im ZIP-Paket gefunden. Bitte verpacken Sie nur einen Skill pro ZIP.';

  @override
  String get skillsImportTooLarge => 'Die Skill-Datei überschreitet das Größenlimit von 10 MB.';

  @override
  String get skillsImportUnsafePath => 'Das Skill-Paket enthält einen unsicheren Dateipfad und wurde abgelehnt.';

  @override
  String get skillsOverwriteTitle => 'Skill existiert bereits';

  @override
  String skillsOverwriteConfirm(String name) {
    return 'Ein Skill mit dem Namen „$name“ existiert bereits. Mit der importierten Version überschreiben?';
  }

  @override
  String get skillsOverwriteAction => 'Überschreiben';

  @override
  String get skillsDeleteTitle => 'Skill löschen';

  @override
  String skillsDeleteConfirm(String name) {
    return 'Skill „$name“ und die enthaltenen Referenzdateien löschen? Dieser Vorgang kann nicht rückgängig gemacht werden.';
  }

  @override
  String skillsResourceCount(int count) {
    return '$count Referenzdateien';
  }

  @override
  String get skillsDetailResources => 'Enthaltene Referenzen';

  @override
  String get skillsDetailInstructions => 'Skill-Anweisungen';

  @override
  String get accentColor => 'Akzentfarbe';

  @override
  String get accentColorDesc => 'Wählen Sie die Akzentfarbe der App; Änderungen werden sofort übernommen';

  @override
  String get accentColorBlue => 'Blau';

  @override
  String get accentColorIndigo => 'Indigo';

  @override
  String get accentColorPurple => 'Violett';

  @override
  String get accentColorPink => 'Pink';

  @override
  String get accentColorOrange => 'Orange';

  @override
  String get accentColorGreen => 'Grün';

  @override
  String get accentColorTeal => 'Petrol';

  @override
  String get accentColorGraphite => 'Graphit';

  @override
  String get builtinShell => 'Terminalbefehl';

  @override
  String builtinShellDesc(String shells) {
    return 'Lokale Terminalbefehle mit Bestätigung vor jeder Ausführung ausführen ($shells)';
  }

  @override
  String get builtinShellUnavailable => 'Keine unterstützte Shell erkannt (Windows erfordert PowerShell 7+ oder Git Bash)';

  @override
  String get shellApprovalTitle => 'Terminalbefehl ausführen?';

  @override
  String get shellApprovalShellLabel => 'Shell';

  @override
  String get shellApprovalCwdLabel => 'Arbeitsverzeichnis';

  @override
  String get shellApprovalCommandLabel => 'Befehl';

  @override
  String get shellApprovalWarning => 'Dieser Befehl wird auf Ihrem lokalen Gerät ausgeführt. Prüfen Sie ihn sorgfältig, bevor Sie fortfahren.';

  @override
  String get shellApprovalRun => 'Ausführen';

  @override
  String get shellApprovalDeny => 'Ablehnen';

  @override
  String get toolApprovalAllowOnce => 'Einmal erlauben';

  @override
  String get toolApprovalAllowConversation => 'In diesem Chat erlauben';

  @override
  String get mcpApprovalTitle => 'Externen Tool-Aufruf erlauben?';

  @override
  String get mcpApprovalServerLabel => 'Server';

  @override
  String get mcpApprovalToolLabel => 'Tool';

  @override
  String get mcpApprovalRiskDestructive => 'Destruktiv';

  @override
  String get mcpApprovalRiskReadOnly => 'Schreibgeschützt';

  @override
  String get mcpApprovalRiskExternal => 'Extern';

  @override
  String get mcpApprovalWarning => 'Dieses Tool wird von einem externen MCP-Server bereitgestellt. Prüfen Sie die Parameter vor dem Ausführen.';

  @override
  String get mcpApprovalDestructiveWarning => 'Dieses Tool ist als destruktiv gekennzeichnet und kann Daten löschen oder überschreiben. Prüfen Sie die Parameter sorgfältig.';

  @override
  String get phoneLinkTitle => 'Smartphone-Link';

  @override
  String get phoneLinkHostSection => 'Desktop-Verbindungsdienst';

  @override
  String get phoneLinkLanOnlyNote => 'Nur direkte Verbindungen im lokalen Netzwerk (WLAN), Ende-zu-Ende geschützt durch X25519-Schlüsselaustausch und AES-256-GCM-Verschlüsselung.';

  @override
  String get phoneLinkEnableHost => 'LAN-Verbindungsdienst aktivieren';

  @override
  String get phoneLinkEnableHostDesc => 'Ermöglicht die Kopplung eines Mobilgeräts mit diesem Desktop per QR-Code oder Kopplungscode';

  @override
  String phoneLinkHostRunning(String address) {
    return 'Dienst aktiv · $address';
  }

  @override
  String get phoneLinkPairingSection => 'Gerätekopplung';

  @override
  String get phoneLinkPairingCodeLabel => '6-stelliger Einmal-Kopplungscode (5 Min. gültig)';

  @override
  String get phoneLinkRefreshCode => 'Kopplungscode neu generieren';

  @override
  String get phoneLinkPairedDevices => 'Gekoppelte Geräte';

  @override
  String get phoneLinkNoPairedDevices => 'Keine gekoppelten Geräte vorhanden. Scannen Sie den obigen QR-Code auf Ihrem Mobilgerät oder geben Sie den 6-stelligen Kopplungscode ein.';

  @override
  String get phoneLinkConnected => 'Verbunden';

  @override
  String get phoneLinkConnecting => 'Verbindung wird hergestellt…';

  @override
  String get phoneLinkDisconnected => 'Nicht verbunden';

  @override
  String get phoneLinkScanSection => 'QR-Code-Kopplung';

  @override
  String get phoneLinkScanQr => 'Desktop-Kopplungs-QR-Code scannen';

  @override
  String get phoneLinkScanHint => 'Richten Sie den auf dem Desktop unter „Smartphone-Link“ angezeigten Kopplungs-QR-Code im Rahmen aus';

  @override
  String get phoneLinkInvalidQr => 'Kein gültiger LumenFlow-Kopplungs-QR-Code erkannt';

  @override
  String get phoneLinkManualSection => 'Manuelle Kopplung';

  @override
  String get phoneLinkHostIpPlaceholder => 'LAN-IP-Adresse des Desktops (z. B. 192.168.1.10)';

  @override
  String get phoneLinkPortPlaceholder => 'Portnummer';

  @override
  String get phoneLinkCodePlaceholder => '6-stelliger Kopplungscode';

  @override
  String get phoneLinkPairConnect => 'Koppeln & verbinden';

  @override
  String get phoneLinkConnectedHostSection => 'Gekoppelter Desktop';

  @override
  String get phoneLinkConnect => 'Verbinden';

  @override
  String get phoneLinkDisconnect => 'Trennen';

  @override
  String get phoneLinkUnpair => 'Kopplung aufheben';

  @override
  String get phoneLinkRemoteSection => 'Kontinuität & Remote-Ausführung';

  @override
  String get phoneLinkRemoteExecution => 'Unterhaltungen auf dem Desktop ausführen';

  @override
  String get phoneLinkRemoteExecutionDesc => 'Leitet mobile Unterhaltungen an den Desktop weiter, um dessen Modellkonfiguration, Terminalbefehle, Computer Use und MCP-Werkzeuge mitzunutzen; Freigaben erfolgen weiterhin auf Ihrem Mobilgerät';

  @override
  String get phoneLinkSyncSection => 'Vollständige LAN-Synchronisierung';

  @override
  String get phoneLinkSyncPullTitle => 'Vom Desktop auf dieses Gerät übernehmen';

  @override
  String get phoneLinkSyncPullDesc => 'Synchronisiert und überschreibt alle Unterhaltungen, Erinnerungen, Charakterkarten und Einstellungen auf diesem Gerät mit den Desktop-Daten';

  @override
  String get phoneLinkSyncPullConfirm => 'Dieser Vorgang überschreibt alle Unterhaltungen, Erinnerungen, Charakterkarten und Einstellungen auf diesem Gerät mit den vollständigen Daten des Desktops. Möchten Sie fortfahren?';

  @override
  String get phoneLinkSyncPushTitle => 'Von diesem Gerät auf den Desktop übertragen';

  @override
  String get phoneLinkSyncPushDesc => 'Synchronisiert und überschreibt alle Unterhaltungen, Erinnerungen, Charakterkarten und Einstellungen auf dem Desktop mit den Daten dieses Geräts';

  @override
  String get phoneLinkSyncPushConfirm => 'Dieser Vorgang überschreibt alle Unterhaltungen, Erinnerungen, Charakterkarten und Einstellungen auf dem Desktop mit den vollständigen Daten dieses Geräts. Möchten Sie fortfahren?';

  @override
  String get phoneLinkSyncSuccess => 'Synchronisierung abgeschlossen';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return '$conversations Unterhaltungen, $memories globale Erinnerungen sowie alle Anhänge, Charakterkarten und Einstellungen wurden mit dem Desktop synchronisiert.';
  }

  @override
  String get phoneLinkSendHandoff => 'Aktuelle Unterhaltung an gekoppeltes Gerät übergeben';

  @override
  String get phoneLinkHandoffSent => 'Die aktuelle Unterhaltung wurde an das gekoppelte Gerät gesendet.';

  @override
  String get phoneLinkHandoffReceivedTitle => 'Geräteübergreifende Unterhaltung empfangen';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return 'Die Unterhaltung „$title“ von „$device“ wurde synchronisiert. Möchten Sie sie jetzt öffnen und fortsetzen?';
  }

  @override
  String get phoneLinkHandoffOpenNow => 'Jetzt öffnen';

  @override
  String get phoneLinkAutoSync => 'Echtzeit-Synchronisierung zwischen Geräten';

  @override
  String get phoneLinkAutoSyncDesc => 'Synchronisiert die aktuelle Unterhaltung im selben LAN bidirektional in Echtzeit und gleicht den neuesten Stand nach einer Wiederverbindung automatisch ab';

  @override
  String get builtinComputerUse => 'Desktop-Steuerung (Computer Use)';

  @override
  String builtinComputerUseDesc(String backend) {
    return 'Ermöglicht dem Modell nach Ihrer Freigabe Bildschirmaufnahmen sowie Maus- und Tastatureingaben ($backend)';
  }

  @override
  String get builtinComputerUseUnavailable => 'Kein unterstütztes Desktop-Steuerungs-Backend erkannt (Linux erfordert xdotool sowie scrot oder grim)';

  @override
  String get computerUseApprovalTitle => 'Desktop-Steuerungsaktion zulassen?';

  @override
  String get computerUseApprovalTargetLabel => 'Zielumgebung';

  @override
  String get computerUseApprovalActionLabel => 'Aktion';

  @override
  String get computerUseApprovalControlBadge => 'Desktop-Steuerung';

  @override
  String get computerUseApprovalWarning => 'Diese Aktion nimmt Ihren Desktop-Bildschirm auf oder simuliert Maus- und Tastatureingaben. Prüfen Sie die Parameter vor der Freigabe; Sie können den Vorgang jederzeit über „Stopp“ abbrechen.';

  @override
  String get computerUsePreviewTitle => 'Desktop-Ansicht';

  @override
  String get computerUseTakeControl => 'Steuerung übernehmen';

  @override
  String get computerUseActionScreenshot => 'Desktop-Ansicht aufgenommen';

  @override
  String get computerUseActionClick => 'Klick auf Position';

  @override
  String get computerUseActionDrag => 'Element auf Bildschirm gezogen';

  @override
  String get computerUseActionMove => 'Mauszeiger bewegt zu';

  @override
  String get computerUseActionScroll => 'Ansicht gescrollt';

  @override
  String get computerUseActionType => 'Text eingegeben';

  @override
  String get computerUseActionKey => 'Taste gedrückt';

  @override
  String get computerUseActionHotkey => 'Tastenkombination ausgeführt';

  @override
  String get computerUseActionWait => 'Auf Aktualisierung gewartet';

  @override
  String get thinkingDisplaySection => 'Denkprozess';

  @override
  String get autoExpandThinking => 'Denkprozess standardmäßig ausklappen';

  @override
  String get autoExpandThinkingDesc => 'Klappbare Denkprozesse und Werkzeugaufrufe in Antworten automatisch öffnen; wenn deaktiviert, bleiben sie bis zum Öffnen eingeklappt';

  @override
  String get imageGenerationSection => 'Bildgenerierung';

  @override
  String get gptImageLowModeration => 'Gelockerte Inhaltsfilterung';

  @override
  String get gptImageLowModerationDesc => 'Verwendet eine niedrigere Inhaltsmoderationsstufe für GPT-Image-Modelle; gilt ausschließlich für GPT-Image-Modelle';

  @override
  String get builtinImageGeneration => 'Bildgenerierung';

  @override
  String get builtinImageGenerationDesc => 'Ermöglicht Chat-Modellen, bei Bedarf automatisch ein Bildmodell zum Erstellen oder Bearbeiten von Bildern aufzurufen';

  @override
  String get imageGenerationTargetTitle => 'Standard-Bildmodell';

  @override
  String get imageGenerationTargetAuto => 'Automatisch';

  @override
  String get imageGenerationModelPlaceholder => 'Leer lassen für automatische Auswahl oder Modellnamen eingeben';

  @override
  String get webSearchSettingsTitle => 'Websuche-Einstellungen';

  @override
  String get webSearchDirectEnginesSection => 'Direkte Suchmaschinen';

  @override
  String get webSearchApiEnginesSection => 'Such-APIs & eigene Instanzen';

  @override
  String get webSearchApiKeyLabel => 'API-Schlüssel';

  @override
  String get webSearchApiKeyPlaceholder => 'API-Schlüssel eingeben';

  @override
  String get webSearchGoogleCxLabel => 'Suchmaschinen-ID';

  @override
  String get webSearchGoogleCxPlaceholder => 'Benutzerdefinierte Suchmaschinen-ID eingeben';

  @override
  String get webSearchSearxngUrlLabel => 'Instanz-URL';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => 'Konfiguriert';

  @override
  String get webSearchEngineNeedsConfig => 'Einrichtung erforderlich';

  @override
  String get webSearchAtLeastOneEngine => 'Bitte aktivieren Sie mindestens eine verfügbare Suchmaschine.';

  @override
  String get webSearchEngineBingDesc => 'Globale und mehrsprachige Websuche';

  @override
  String get webSearchEngineBaiduDesc => 'Websuche mit Fokus auf chinesische Inhalte';

  @override
  String get webSearchEngineDuckDuckGoDesc => 'Datenschutzorientierte globale Websuche';

  @override
  String get webSearchEngineYahooDesc => 'Allgemeine internationale Websuche';

  @override
  String get webSearchEngineSogouDesc => 'Chinesische Web- und Nachrichtensuche';

  @override
  String get webSearchEngineWikipediaDesc => 'Enzyklopädieartikel und Referenzwissen';

  @override
  String get webSearchEngineGoogleCseDesc => 'Offizielle Google Custom Search API';

  @override
  String get webSearchEngineSerperDesc => 'Google-Suchergebnisse in Echtzeit per API';

  @override
  String get webSearchEngineTavilyDesc => 'Such-API für Recherche und Frage-Antwort-Szenarien';

  @override
  String get webSearchEngineBraveDesc => 'Datenschutzorientierte Such-API mit eigenem Index';

  @override
  String get webSearchEngineExaDesc => 'Semantische Such-API für Fachdokumentation und Recherche';

  @override
  String get webSearchEngineBochaDesc => 'Für chinesische Inhalte optimierte Such-API';

  @override
  String get webSearchEngineSearxngDesc => 'Verbindung zu einer selbst gehosteten oder eigenen SearXNG-Instanz';

  @override
  String get comfyUiServerUrlLabel => 'Server-URL';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => 'Modelle abrufen';

  @override
  String get comfyUiFetchingModels => 'Wird abgerufen…';

  @override
  String comfyUiModelsLoaded(int count) {
    return '$count Modelle geladen';
  }

  @override
  String get comfyUiNoModelsFound => 'Verbunden, jedoch keine verfügbaren Checkpoints gefunden';

  @override
  String get comfyUiConnectionFailed => 'Verbindung zu ComfyUI fehlgeschlagen. Prüfen Sie Adresse und Dienststatus';

  @override
  String get comfyUiWorkflowModeLabel => 'Workflow-Modus';

  @override
  String get comfyUiModeStandard => 'Standard';

  @override
  String get comfyUiModeCustom => 'Eigener Workflow';

  @override
  String get comfyUiCheckpointLabel => 'Checkpoint-Modell';

  @override
  String get comfyUiCheckpointPlaceholder => 'Checkpoint-Dateiname auswählen oder eingeben';

  @override
  String get comfyUiNegativePromptLabel => 'Negativer Prompt (optional)';

  @override
  String get comfyUiNegativePromptPlaceholder => 'Elemente, die im Bild vermieden werden sollen';

  @override
  String get comfyUiWidthLabel => 'Breite';

  @override
  String get comfyUiHeightLabel => 'Höhe';

  @override
  String get comfyUiStepsLabel => 'Schritte';

  @override
  String get comfyUiCfgLabel => 'CFG-Skala';

  @override
  String get comfyUiCustomWorkflowLabel => 'Workflow-JSON (API-Format)';

  @override
  String get comfyUiCustomWorkflowPlaceholder => 'Aus ComfyUI exportiertes API-Workflow-JSON einfügen oder Datei importieren';

  @override
  String get comfyUiImportWorkflowButton => 'JSON importieren';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return 'Erkennt Prompt-, Seed- und LoadImage-Knoten automatisch oder unterstützt explizite Platzhalter: $placeholders.';
  }

  @override
  String get comfyUiInvalidServerUrl => 'Bitte geben Sie eine gültige ComfyUI-Server-URL ein.';

  @override
  String get comfyUiCheckpointRequired => 'Bitte wählen oder geben Sie ein Checkpoint-Modell ein.';

  @override
  String get comfyUiWorkflowUiFormatError => 'UI-Workflow-Format erkannt. Bitte exportieren Sie den Workflow in ComfyUI im API-Format.';

  @override
  String get comfyUiWorkflowInvalidJson => 'Bitte geben Sie ein gültiges ComfyUI-Workflow-JSON im API-Format ein.';

  @override
  String get richMediaPreview => 'Vorschau';

  @override
  String get richMediaSource => 'Quelltext';

  @override
  String get richMediaFullscreen => 'Vollbild';

  @override
  String get richMediaMermaidFlowchart => 'Mermaid-Flussdiagramm';

  @override
  String get richMediaMermaidSequence => 'Mermaid-Sequenzdiagramm';

  @override
  String get richMediaSvgDiagram => 'SVG-Grafik';

  @override
  String get richMediaCanvasLight => 'Heller Hintergrund';

  @override
  String get richMediaCanvasDark => 'Dunkler Hintergrund';

  @override
  String get voiceSettingsTitle => 'Lokale Sprache';

  @override
  String get voiceRuntimeSection => 'Offline-Laufzeit';

  @override
  String get voiceRuntimeReady => 'Laufzeit bereit';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'ARM64-Speicheroptimierung aktiv';

  @override
  String get voiceRuntimeProbing => 'Prüfe lokale Sprachlaufzeit…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return 'Sprachlaufzeit nicht verfügbar: $error';
  }

  @override
  String get voiceDownloadSourceTitle => 'Download-Quelle';

  @override
  String get voiceDownloadSourceModelScope => 'Beschleunigter Mirror (CN)';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => 'Offline-Sprachmodelle';

  @override
  String get voiceModelsNote => 'Spracherkennung und Sprachausgabe laufen vollständig offline auf deinem Gerät. Kein Audio wird hochgeladen.';

  @override
  String get voiceRoleAsr => 'Spracherkennung (ASR)';

  @override
  String get voiceRoleTts => 'Sprachausgabe (TTS)';

  @override
  String get voiceRoleVad => 'Sprachaktivität (VAD)';

  @override
  String voiceModelInstalled(String size) {
    return 'Installiert · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return 'Nicht installiert · ~$size';
  }

  @override
  String get voiceModelRecommended => 'Empfohlen';

  @override
  String get voiceModelDownload => 'Laden';

  @override
  String get voiceModelCancelDownload => 'Abbrechen';

  @override
  String get voiceModelImportFile => 'Archiv importieren';

  @override
  String get voiceModelImportFolder => 'Ordner importieren';

  @override
  String get voiceModelDelete => 'Löschen';

  @override
  String get voiceModelDeleteConfirmTitle => 'Lokales Modell löschen?';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return 'Entfernt „$name“ und gibt ca. $size frei. Du kannst es jederzeit erneut laden.';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return 'Lädt $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return 'Lädt $received';
  }

  @override
  String get voiceModelPhaseExtracting => 'Entpacke Modellarchiv…';

  @override
  String get voiceModelPhaseVerifying => 'Prüfe Modelldateien…';

  @override
  String voiceModelDownloadComplete(String name) {
    return '„$name“ ist installiert und bereit';
  }

  @override
  String get voiceModelDownloadCancelled => 'Download abgebrochen; Fortschritt gespeichert';

  @override
  String voiceModelDownloadFailed(String error) {
    return 'Download oder Import fehlgeschlagen: $error';
  }

  @override
  String get voiceTtsSection => 'Sprachausgabe';

  @override
  String get voiceTtsSpeakerLabel => 'Sprecherstimme';

  @override
  String voiceTtsSpeakerValue(int index) {
    return 'Stimme #$index';
  }

  @override
  String get voiceTtsSpeedLabel => 'Sprechgeschwindigkeit';

  @override
  String get voiceTtsQualityLabel => 'Syntheseschritte (Qualität)';

  @override
  String get voiceTtsQualityFast => 'Schnell (3)';

  @override
  String get voiceTtsQualityBalanced => 'Ausgewogen (5)';

  @override
  String get voiceTtsQualityHigh => 'Hoch (10)';

  @override
  String get voiceUseVadLabel => 'Silero VAD Stille-Trimming';

  @override
  String get voiceUseVadDesc => 'Entfernt automatisch Stille am Anfang und Ende, wenn Silero VAD installiert ist';

  @override
  String get voiceTestSection => 'Schnelltest';

  @override
  String get voiceTestTtsButton => 'Sprachausgabe testen';

  @override
  String get voiceTestTtsStop => 'Test stoppen';

  @override
  String get voiceTestTtsSampleText => 'Hallo! Dies ist ein lokaler Offline-Sprachtest in LumenFlow.';

  @override
  String get voiceTestAsrStart => 'Mikrofon & ASR testen';

  @override
  String get voiceTestAsrStop => 'Stoppen & transkribieren';

  @override
  String voiceTestAsrResult(String text) {
    return 'Ergebnis: $text';
  }

  @override
  String get voiceTestAsrEmpty => 'Keine Sprache erkannt';

  @override
  String get voiceInputStartTooltip => 'Spracheingabe';

  @override
  String voiceInputRecording(String duration) {
    return 'Aufnahme $duration';
  }

  @override
  String get voiceInputTranscribing => 'Transkribiere lokal…';

  @override
  String get voiceInputTapToFinish => 'Fertig';

  @override
  String get voiceInputCancel => 'Abbrechen';

  @override
  String get voiceReadAloud => 'Vorlesen';

  @override
  String get voiceStopReading => 'Vorlesen stoppen';

  @override
  String get voiceModelMissingTitle => 'Sprachmodell nicht installiert';

  @override
  String voiceModelMissingMessage(String name) {
    return 'Für diese Funktion wird „$name“ benötigt. Jetzt in den Einstellungen für Lokale Sprache herunterladen?';
  }

  @override
  String get voiceGoToSettings => 'Einstellungen öffnen';

  @override
  String get voiceMicPermissionDenied => 'Mikrofonberechtigung verweigert. Bitte in den Systemeinstellungen erlauben.';

  @override
  String get voiceTestTtsDesc => 'Synthetisiert und spielt eine kurze Offline-Sprachprobe ab';

  @override
  String get voiceTestAsrDesc => 'Nimmt einen kurzen Clip auf und transkribiert ihn lokal';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3 unterstützt kein Chinesisch; Vorschau auf Englisch. Lade Matcha ZH/EN für Chinesisch herunter.';

  @override
  String get exportNoConversationAvailable => 'Keine Unterhaltung zum Exportieren verfügbar';

  @override
  String get exportBackupDataEmpty => 'Sicherungsdaten sind leer und können nicht exportiert werden';

  @override
  String get exportSettingsDataEmpty => 'Einstellungsdaten sind leer und können nicht exportiert werden';

  @override
  String exportUnsupportedFormat(String format) {
    return 'Nicht unterstütztes Exportformat: $format';
  }

  @override
  String get exportAttachmentNotFound => 'Datei nicht gefunden';

  @override
  String get exportImageTooLargeOmitted => 'Bild ist zu groß; Vorschau ausgelassen';

  @override
  String get exportImageLoadFailed => 'Bild konnte nicht geladen werden';

  @override
  String get exportContentPreviewFailed => 'Inhaltsvorschau fehlgeschlagen';

  @override
  String get exportDocumentFile => 'Dokumentdatei';

  @override
  String exportTypedFile(String type) {
    return '$type-Datei';
  }

  @override
  String get exportFileReadFailed => 'Datei konnte nicht gelesen werden';

  @override
  String get apiEmptyResponseError => 'Die API hat keine Antwortinhalte zurückgegeben';

  @override
  String get mcpDiscoveringTools => 'MCP-Werkzeuge werden gesucht...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return 'Verbindung zu einigen MCP-Servern fehlgeschlagen: $errors';
  }

  @override
  String get mcpNoAvailableTools => 'Keine Werkzeuge auf MCP-Servern verfügbar';

  @override
  String get aiResponseCompletedNotification => 'KI-Antwort abgeschlossen';

  @override
  String get webSearchEngineBaiduName => 'Baidu';

  @override
  String get webSearchEngineSogouName => 'Sogou';

  @override
  String get webSearchEngineBochaName => 'Bocha';

  @override
  String get exportData => 'Daten exportieren';

  @override
  String get exportDataDesc => 'Vollständiges Backup oder App-Einstellungen exportieren';

  @override
  String get importData => 'Daten importieren';

  @override
  String get importDataDesc => 'Aus vollständigem Backup wiederherstellen oder Einstellungen importieren';

  @override
  String get settingsSearchPlaceholder => 'Einstellungen durchsuchen';

  @override
  String get settingsSearchNoResults => 'Keine passenden Einstellungen gefunden';

  @override
  String get setAsDefaultPlatform => 'Als Standard festlegen';

  @override
  String get currentDefaultPlatform => 'Aktueller Standard';

  @override
  String moreBuiltinPlatforms(int count) {
    return 'Weitere integrierte Anbieter ($count)';
  }

  @override
  String get testConnection => 'Verbindung testen';

  @override
  String get testingConnection => 'Verbindung wird getestet...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return 'Verbunden ($latencyMs ms, $count Modelle gefunden)';
  }

  @override
  String connectionFailed(String error) {
    return 'Verbindung fehlgeschlagen: $error';
  }

  @override
  String get globalModelParamsSection => 'Globale Standardparameter';

  @override
  String get globalModelParamsFooter => 'Diese Parameter gelten global für alle aktivierten Anbieter und Modelle';

  @override
  String get resetToDefaults => 'Auf Standard zurücksetzen';

  @override
  String get resetToDefaultsSuccess => 'Standardeinstellungen wiederhergestellt';

  @override
  String get coreCapabilityTools => 'Kernfunktions-Tools';

  @override
  String get basicUtilityTools => 'Basis-Hilfsprogramme';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return '$enabled/$total aktiviert';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return 'Gültiger Bereich: $min–$max Runden';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return 'Gültiger Bereich: $min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return 'Verfügbare Modelle verwalten ($count)';
  }

  @override
  String get searchModelsPlaceholder => 'Modelle suchen';

  @override
  String get phoneLinkHostIpLabel => 'Host-IP-Adresse';

  @override
  String get phoneLinkManualFieldsRequired => 'Bitte geben Sie die Desktop-IP-Adresse und den 6-stelligen Kopplungscode ein.';

  @override
  String get aboutSourceCode => 'Quellcode';

  @override
  String get aboutFeatureMultiModel => 'Multi-Modell- & Multimodaler Chat';

  @override
  String get aboutFeatureMultiModelDesc => '13 KI-Plattformen über 4 Protokolle mit tiefem Denken, Dateianhängen und Mermaid-/SVG-Darstellung';

  @override
  String get aboutFeatureOfflineVoice => 'Lokale Offline-Sprache';

  @override
  String get aboutFeatureOfflineVoiceDesc => 'Integrierte ONNX Runtime mit Whisper-Spracheingabe und mehrsprachiger Matcha-/Supertonic-Sprachausgabe';

  @override
  String get aboutFeatureToolsAndImage => 'Agent-Tools, Bildgenerierung & MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => 'Websuche über 13 Engines, Cloud- & ComfyUI-Bildgenerierung, Skills, MCP-Server sowie Desktop-Terminal & Computer Use';

  @override
  String get aboutFeatureMemoryRoleplay => 'Langzeitgedächtnis & Rollenspiel';

  @override
  String get aboutFeatureMemoryRoleplayDesc => 'Rollierende Zusammenfassungen, globales Gedächtnis, Charakterkarten-Studio, Weltwissen und Entwicklungsstufen';

  @override
  String get aboutFeaturePhoneLink => 'Phone Link (LAN-Kopplung)';

  @override
  String get aboutFeaturePhoneLinkDesc => 'Ende-zu-Ende-verschlüsselte WLAN-Kopplung für Echtzeit-Weiterführung, Vollsynchronisierung und Desktop-Tools';

  @override
  String get aboutFeatureLocalFirst => 'Local-First & Verschlüsselung';

  @override
  String get aboutFeatureLocalFirstDesc => 'SQLite-Volltextsuche im Hintergrund, OS-verschlüsselte Zugangsdaten, passwortgeschützte Backups und 11 Sprachen';

  @override
  String get viewAllLicenses => 'Alle Open-Source-Lizenzen anzeigen';

  @override
  String get searchLicensesPlaceholder => 'Pakete suchen';

  @override
  String licenseEntryCount(int count) {
    return '$count Lizenzen';
  }

  @override
  String get noMatchingLicenses => 'Keine passenden Pakete gefunden';

  @override
  String voiceModelIntegrityFailed(String name) {
    return 'Integritätsprüfung für „$name“ fehlgeschlagen. Beschädigter Cache wurde gelöscht; bitte erneut versuchen oder Quelle wechseln.';
  }

  @override
  String get dropFilesToAttachTitle => 'Dateien zum Anhängen ablegen';

  @override
  String get builtinLocation => 'Standort & Geokodierung';

  @override
  String get builtinLocationDesc => 'Aktuellen Standort per Systemberechtigung abrufen (mit direktem IP-Fallback ohne Proxy) und Ortsnamen in Koordinaten umwandeln';

  @override
  String get builtinWeather => 'Wettervorhersage';

  @override
  String get builtinWeatherDesc => 'Aktuelles Wetter und bis zu 9-Tage-Vorhersagen weltweit über MET Norway abrufen (Ortsname, Koordinaten oder aktueller Standort)';

  @override
  String chatSelectionCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get chatSelectionSelectAll => 'Alle';

  @override
  String get chatSelectionDeselectAll => 'Keine';

  @override
  String get chatSelectionSelectRange => 'Bereich';

  @override
  String get chatSelectionShareImage => 'Als Bild';

  @override
  String get shareImagePreviewTitle => 'Langes Bild teilen';

  @override
  String get shareImageSaveButton => 'Bild speichern';

  @override
  String get shareImageGenerating => 'Wird erstellt…';

  @override
  String get shareImageThemeFollow => 'Auto';

  @override
  String get shareImageThemeLight => 'Hell';

  @override
  String get shareImageThemeDark => 'Dunkel';

  @override
  String get shareImageShowThinking => 'Denken & Tools';

  @override
  String get shareImageHideProfile => 'Profil ausblenden';

  @override
  String get shareImageShowFooter => 'Kopf-Illustration';

  @override
  String shareImageMessageCount(int count) {
    return '$count Nachrichten';
  }
}
