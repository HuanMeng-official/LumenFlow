import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_lzh.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('lzh'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'LumenFlow'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Conversations with Your AI'**
  String get appSubtitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @conversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get conversations;

  /// No description provided for @newConversation.
  ///
  /// In en, this message translates to:
  /// **'New Conversation'**
  String get newConversation;

  /// No description provided for @noConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversations;

  /// No description provided for @searchConversations.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get searchConversations;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching conversations'**
  String get searchNoResults;

  /// No description provided for @searchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessages;

  /// No description provided for @messageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type to search this conversation'**
  String get messageSearchHint;

  /// No description provided for @messageSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching messages'**
  String get messageSearchNoResults;

  /// No description provided for @createNewConversation.
  ///
  /// In en, this message translates to:
  /// **'Create new conversation'**
  String get createNewConversation;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistant;

  /// No description provided for @startChatting.
  ///
  /// In en, this message translates to:
  /// **'Start a New Conversation'**
  String get startChatting;

  /// No description provided for @pleaseConfigureAPI.
  ///
  /// In en, this message translates to:
  /// **'Configure your API settings to begin.'**
  String get pleaseConfigureAPI;

  /// No description provided for @settingsButton.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsButton;

  /// No description provided for @needConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Configuration Required'**
  String get needConfiguration;

  /// No description provided for @configureAPIPrompt.
  ///
  /// In en, this message translates to:
  /// **'Configure your API endpoint and key in Settings.'**
  String get configureAPIPrompt;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettings;

  /// No description provided for @clearConversation.
  ///
  /// In en, this message translates to:
  /// **'Clear Current Conversation'**
  String get clearConversation;

  /// No description provided for @clearConversationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear all messages in this conversation? This action cannot be undone.'**
  String get clearConversationConfirm;

  /// No description provided for @deleteConversation.
  ///
  /// In en, this message translates to:
  /// **'Delete Conversation'**
  String get deleteConversation;

  /// No description provided for @deleteConversationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"? This action cannot be undone.'**
  String deleteConversationConfirm(String title);

  /// No description provided for @editConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Conversation Title'**
  String get editConversationTitle;

  /// No description provided for @enterConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter conversation title'**
  String get enterConversationTitle;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save Failed'**
  String get saveFailed;

  /// No description provided for @exportSettings.
  ///
  /// In en, this message translates to:
  /// **'Export Settings'**
  String get exportSettings;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export Complete'**
  String get exportSuccess;

  /// No description provided for @exportLocation.
  ///
  /// In en, this message translates to:
  /// **'Settings exported to {location}:\n{path}'**
  String exportLocation(String location, String path);

  /// Shown after the user saves an exported file through the system save panel.
  ///
  /// In en, this message translates to:
  /// **'Saved to the selected location'**
  String get exportSaved;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export Failed'**
  String get exportFailed;

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Failed to export settings: {error}\n\nVerify storage permissions and available disk space.'**
  String exportError(String error);

  /// No description provided for @importConversation.
  ///
  /// In en, this message translates to:
  /// **'Import Conversation'**
  String get importConversation;

  /// No description provided for @conversationImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Conversation imported.'**
  String get conversationImportSuccess;

  /// No description provided for @conversationImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Conversation Import Failed'**
  String get conversationImportFailed;

  /// No description provided for @conversationImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid LumenFlow conversation file.'**
  String get conversationImportInvalid;

  /// No description provided for @importSettings.
  ///
  /// In en, this message translates to:
  /// **'Import Settings'**
  String get importSettings;

  /// No description provided for @importSettingsConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will overwrite your current settings. Continue?'**
  String get importSettingsConfirm;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Import Complete'**
  String get importSuccess;

  /// No description provided for @settingsImported.
  ///
  /// In en, this message translates to:
  /// **'Settings imported successfully.'**
  String get settingsImported;

  /// No description provided for @exportFullBackup.
  ///
  /// In en, this message translates to:
  /// **'Full Backup'**
  String get exportFullBackup;

  /// No description provided for @exportFullBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Export all conversations, memories, global memories, character cards, attachments, profile, and settings (including API keys)'**
  String get exportFullBackupDesc;

  /// No description provided for @importFullBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Full Backup'**
  String get importFullBackup;

  /// No description provided for @importFullBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore all local data from a .lumenflow full backup file'**
  String get importFullBackupDesc;

  /// No description provided for @importFullBackupConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will overwrite all local conversations, memories, global memories, custom character cards, attachments, and settings (API keys are stored in system secure storage). Continue?'**
  String get importFullBackupConfirm;

  /// No description provided for @fullBackupInProgress.
  ///
  /// In en, this message translates to:
  /// **'Creating full backup…'**
  String get fullBackupInProgress;

  /// No description provided for @fullBackupRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring full backup…'**
  String get fullBackupRestoring;

  /// No description provided for @fullBackupRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored {conversations} conversations, {memories} global memories, and all attachments, character cards, and settings. Restart the app to refresh all views.'**
  String fullBackupRestored(int conversations, int memories);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import Failed'**
  String get importFailed;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Failed to import settings: {error}'**
  String importError(String error);

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @responseInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Generation interrupted; the app may have closed unexpectedly'**
  String get responseInterrupted;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String daysAgo(int days);

  /// No description provided for @editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Title'**
  String get editTitle;

  /// No description provided for @pinConversation.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pinConversation;

  /// No description provided for @unpinConversation.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpinConversation;

  /// No description provided for @deleteConversation2.
  ///
  /// In en, this message translates to:
  /// **'Delete Conversation'**
  String get deleteConversation2;

  /// No description provided for @userInfo.
  ///
  /// In en, this message translates to:
  /// **'User Information'**
  String get userInfo;

  /// No description provided for @userProfile.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get userProfile;

  /// No description provided for @apiType.
  ///
  /// In en, this message translates to:
  /// **'API Type'**
  String get apiType;

  /// No description provided for @apiEndpoint.
  ///
  /// In en, this message translates to:
  /// **'API Endpoint'**
  String get apiEndpoint;

  /// No description provided for @apiEndpointPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter API endpoint URL'**
  String get apiEndpointPlaceholder;

  /// No description provided for @apiKey.
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get apiKey;

  /// No description provided for @apiKeyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get apiKeyPlaceholder;

  /// No description provided for @modelSettings.
  ///
  /// In en, this message translates to:
  /// **'Model Settings'**
  String get modelSettings;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @modelPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter model name'**
  String get modelPlaceholder;

  /// No description provided for @maxTokens.
  ///
  /// In en, this message translates to:
  /// **'Max Tokens'**
  String get maxTokens;

  /// No description provided for @maxTokensPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter max tokens'**
  String get maxTokensPlaceholder;

  /// No description provided for @maxTokensDesc.
  ///
  /// In en, this message translates to:
  /// **'Maximum tokens per response (recommended: 6000–10000)'**
  String get maxTokensDesc;

  /// No description provided for @systemPrompt.
  ///
  /// In en, this message translates to:
  /// **'System Prompt'**
  String get systemPrompt;

  /// No description provided for @systemPromptPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter system prompt'**
  String get systemPromptPlaceholder;

  /// No description provided for @systemPromptDesc.
  ///
  /// In en, this message translates to:
  /// **'Define global model behavior, e.g., Always respond in English'**
  String get systemPromptDesc;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @temperatureDesc.
  ///
  /// In en, this message translates to:
  /// **'Controls output randomness (0.0–2.0). Lower values are more deterministic; higher values are more creative'**
  String get temperatureDesc;

  /// No description provided for @historyConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation History'**
  String get historyConversation;

  /// No description provided for @enableHistory.
  ///
  /// In en, this message translates to:
  /// **'Enable History'**
  String get enableHistory;

  /// No description provided for @enableHistoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Include prior conversation context for more coherent responses'**
  String get enableHistoryDesc;

  /// No description provided for @historyRounds.
  ///
  /// In en, this message translates to:
  /// **'History Rounds'**
  String get historyRounds;

  /// No description provided for @historyRoundsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter number of history rounds'**
  String get historyRoundsPlaceholder;

  /// No description provided for @historyRoundsDesc.
  ///
  /// In en, this message translates to:
  /// **'Number of recent turns retained in context (recommended: 20–60). Higher values may exceed context limits'**
  String get historyRoundsDesc;

  /// No description provided for @memoryCompression.
  ///
  /// In en, this message translates to:
  /// **'Memory Compression'**
  String get memoryCompression;

  /// No description provided for @memoryCompressionDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically summarizes key context, agreements, and rejected proposals in long conversations; stored locally only'**
  String get memoryCompressionDesc;

  /// No description provided for @memoryCompressing.
  ///
  /// In en, this message translates to:
  /// **'Organizing memory…'**
  String get memoryCompressing;

  /// No description provided for @memoryCompressingProgress.
  ///
  /// In en, this message translates to:
  /// **'Organizing memory {current}/{total}…'**
  String memoryCompressingProgress(int current, int total);

  /// No description provided for @memoryCompressionFailed.
  ///
  /// In en, this message translates to:
  /// **'Memory update failed; retaining existing memory for this turn'**
  String get memoryCompressionFailed;

  /// No description provided for @viewMemory.
  ///
  /// In en, this message translates to:
  /// **'View Memory'**
  String get viewMemory;

  /// No description provided for @memoryViewerTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation Memory'**
  String get memoryViewerTitle;

  /// No description provided for @memoryViewerRoleplayTitle.
  ///
  /// In en, this message translates to:
  /// **'Character Memory'**
  String get memoryViewerRoleplayTitle;

  /// No description provided for @memoryViewerEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Conversation Memory'**
  String get memoryViewerEmptyTitle;

  /// No description provided for @memoryViewerEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'When a conversation exceeds the raw context window, key context, agreements, and rejected proposals are summarized automatically.'**
  String get memoryViewerEmptyDesc;

  /// No description provided for @memoryViewerSummary.
  ///
  /// In en, this message translates to:
  /// **'Context Summary'**
  String get memoryViewerSummary;

  /// No description provided for @memoryViewerEmotionalState.
  ///
  /// In en, this message translates to:
  /// **'Relationship & Mood'**
  String get memoryViewerEmotionalState;

  /// No description provided for @memoryViewerFacts.
  ///
  /// In en, this message translates to:
  /// **'Key Agreements & Facts'**
  String get memoryViewerFacts;

  /// No description provided for @memoryViewerSupersededFacts.
  ///
  /// In en, this message translates to:
  /// **'Superseded Agreements'**
  String get memoryViewerSupersededFacts;

  /// No description provided for @memoryViewerRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected Proposals'**
  String get memoryViewerRejected;

  /// No description provided for @memoryViewerReopened.
  ///
  /// In en, this message translates to:
  /// **'Under discussion again'**
  String get memoryViewerReopened;

  /// No description provided for @memoryViewerUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String memoryViewerUpdatedAt(String time);

  /// No description provided for @memoryViewerLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Conversation memory is stored locally on this device and updates automatically.'**
  String get memoryViewerLocalOnly;

  /// No description provided for @memoryViewerPendingNotes.
  ///
  /// In en, this message translates to:
  /// **'Pending notes'**
  String get memoryViewerPendingNotes;

  /// No description provided for @memoryKindAgreement.
  ///
  /// In en, this message translates to:
  /// **'Agreement'**
  String get memoryKindAgreement;

  /// No description provided for @memoryKindFact.
  ///
  /// In en, this message translates to:
  /// **'Fact'**
  String get memoryKindFact;

  /// No description provided for @memoryKindDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get memoryKindDecision;

  /// No description provided for @memoryKindEmotion.
  ///
  /// In en, this message translates to:
  /// **'Emotion'**
  String get memoryKindEmotion;

  /// No description provided for @memoryKindRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get memoryKindRejected;

  /// No description provided for @memoryKindRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get memoryKindRule;

  /// No description provided for @memoryViewerRoleplayMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get memoryViewerRoleplayMood;

  /// No description provided for @memoryViewerRoleplayRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get memoryViewerRoleplayRelationship;

  /// No description provided for @memoryViewerRoleplayScene.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get memoryViewerRoleplayScene;

  /// No description provided for @memoryViewerRoleplayCharacterState.
  ///
  /// In en, this message translates to:
  /// **'Character state'**
  String get memoryViewerRoleplayCharacterState;

  /// No description provided for @memoryViewerRoleplayStoryTime.
  ///
  /// In en, this message translates to:
  /// **'Story time'**
  String get memoryViewerRoleplayStoryTime;

  /// No description provided for @memoryViewerRoleplayIntimacy.
  ///
  /// In en, this message translates to:
  /// **'Intimacy'**
  String get memoryViewerRoleplayIntimacy;

  /// No description provided for @memoryViewerRoleplayNewMemories.
  ///
  /// In en, this message translates to:
  /// **'New memories'**
  String get memoryViewerRoleplayNewMemories;

  /// No description provided for @memoryViewerRoleplayUnresolved.
  ///
  /// In en, this message translates to:
  /// **'Open Threads'**
  String get memoryViewerRoleplayUnresolved;

  /// No description provided for @memoryViewerRoleplayStats.
  ///
  /// In en, this message translates to:
  /// **'{messages} messages · about {minutes} min'**
  String memoryViewerRoleplayStats(int messages, int minutes);

  /// No description provided for @memoryViewerRoleplayEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'As the conversation progresses, mood, relationship stage, current scene, character state, and open threads will be recorded here.'**
  String get memoryViewerRoleplayEmptyHint;

  /// No description provided for @memoryTools.
  ///
  /// In en, this message translates to:
  /// **'Memory Tools'**
  String get memoryTools;

  /// No description provided for @memoryToolsAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get memoryToolsAuto;

  /// No description provided for @memoryNoteToolName.
  ///
  /// In en, this message translates to:
  /// **'Remember Note'**
  String get memoryNoteToolName;

  /// No description provided for @memoryNoteToolDesc.
  ///
  /// In en, this message translates to:
  /// **'Records key agreements, facts, emotional shifts, and rejected proposals during chat, merging them on the next maintenance pass.'**
  String get memoryNoteToolDesc;

  /// No description provided for @memoryRecallToolName.
  ///
  /// In en, this message translates to:
  /// **'Recall'**
  String get memoryRecallToolName;

  /// No description provided for @memoryRecallToolDesc.
  ///
  /// In en, this message translates to:
  /// **'Searches earlier messages outside the raw context window and the full memory ledger by keyword.'**
  String get memoryRecallToolDesc;

  /// No description provided for @conversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation Title'**
  String get conversationTitle;

  /// No description provided for @autoGenerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto Generate Title'**
  String get autoGenerateTitle;

  /// No description provided for @autoGenerateTitleDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically generate a conversation title after the specified number of turns'**
  String get autoGenerateTitleDesc;

  /// No description provided for @generateTiming.
  ///
  /// In en, this message translates to:
  /// **'Generate Timing'**
  String get generateTiming;

  /// No description provided for @generateTimingDesc.
  ///
  /// In en, this message translates to:
  /// **'Number of turns before generating a title automatically'**
  String get generateTimingDesc;

  /// No description provided for @rounds.
  ///
  /// In en, this message translates to:
  /// **'rounds'**
  String get rounds;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @followSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow System Settings'**
  String get followSystem;

  /// No description provided for @followSystemDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically match system appearance'**
  String get followSystemDesc;

  /// No description provided for @appColor.
  ///
  /// In en, this message translates to:
  /// **'Appearance Mode'**
  String get appColor;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @followSystemSetting.
  ///
  /// In en, this message translates to:
  /// **'Following system ({mode})'**
  String followSystemSetting(String mode);

  /// No description provided for @selectColorMode.
  ///
  /// In en, this message translates to:
  /// **'Select Appearance Mode'**
  String get selectColorMode;

  /// No description provided for @commonApiEndpoints.
  ///
  /// In en, this message translates to:
  /// **'Common API Endpoints'**
  String get commonApiEndpoints;

  /// No description provided for @commonApiEndpointsContent.
  ///
  /// In en, this message translates to:
  /// **'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nEnter the endpoint URL corresponding to your AI service provider.'**
  String get commonApiEndpointsContent;

  /// No description provided for @appInfo.
  ///
  /// In en, this message translates to:
  /// **'App Information'**
  String get appInfo;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @buildDate.
  ///
  /// In en, this message translates to:
  /// **'Build Date'**
  String get buildDate;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @features.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get features;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @sponsor.
  ///
  /// In en, this message translates to:
  /// **'Sponsor'**
  String get sponsor;

  /// No description provided for @sponsorDesc.
  ///
  /// In en, this message translates to:
  /// **'If you find this app helpful, scan the code to support ongoing development and maintenance'**
  String get sponsorDesc;

  /// No description provided for @copyright.
  ///
  /// In en, this message translates to:
  /// **'© 2026 幻梦official'**
  String get copyright;

  /// No description provided for @copyrightNotice.
  ///
  /// In en, this message translates to:
  /// **'For educational and research purposes only'**
  String get copyrightNotice;

  /// No description provided for @copyrightTerms.
  ///
  /// In en, this message translates to:
  /// **'Please comply with the terms of service of your respective AI providers'**
  String get copyrightTerms;

  /// No description provided for @pickAvatarFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick avatar'**
  String get pickAvatarFailed;

  /// No description provided for @takePhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to take photo'**
  String get takePhotoFailed;

  /// No description provided for @selectAvatar.
  ///
  /// In en, this message translates to:
  /// **'Select Avatar'**
  String get selectAvatar;

  /// No description provided for @selectFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Select from Gallery'**
  String get selectFromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @tapToChangeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Tap to change avatar'**
  String get tapToChangeAvatar;

  /// No description provided for @avatarFrame.
  ///
  /// In en, this message translates to:
  /// **'Avatar Frame'**
  String get avatarFrame;

  /// No description provided for @avatarFrameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select an avatar frame style; changes take effect immediately'**
  String get avatarFrameSubtitle;

  /// No description provided for @avatarFrameNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get avatarFrameNone;

  /// No description provided for @avatarFrameLiquidGlass.
  ///
  /// In en, this message translates to:
  /// **'Liquid Prism'**
  String get avatarFrameLiquidGlass;

  /// No description provided for @avatarFrameSakura.
  ///
  /// In en, this message translates to:
  /// **'Sakura'**
  String get avatarFrameSakura;

  /// No description provided for @avatarFrameCatEars.
  ///
  /// In en, this message translates to:
  /// **'Cat Ears'**
  String get avatarFrameCatEars;

  /// No description provided for @avatarFrameButterfly.
  ///
  /// In en, this message translates to:
  /// **'Butterfly'**
  String get avatarFrameButterfly;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'The name AI uses to address you in conversations'**
  String get usernameHint;

  /// No description provided for @enterYourUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get enterYourUsername;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @genderHint.
  ///
  /// In en, this message translates to:
  /// **'Select your gender'**
  String get genderHint;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @aboutUserProfileContent.
  ///
  /// In en, this message translates to:
  /// **'• Avatar: Choose a photo or emoji displayed in the conversation interface\n• Username: Used by AI to address you during conversations\n• Privacy: All profile data is stored locally and never uploaded to any server'**
  String get aboutUserProfileContent;

  /// No description provided for @selectPresetRole.
  ///
  /// In en, this message translates to:
  /// **'Select Preset Role'**
  String get selectPresetRole;

  /// No description provided for @selectPresetRoleMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a character preset to apply its system prompt'**
  String get selectPresetRoleMessage;

  /// No description provided for @closePresetMode.
  ///
  /// In en, this message translates to:
  /// **'Exit Role Mode'**
  String get closePresetMode;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @deepThinking.
  ///
  /// In en, this message translates to:
  /// **'Deep Thinking'**
  String get deepThinking;

  /// No description provided for @rolePlay.
  ///
  /// In en, this message translates to:
  /// **'Role Play'**
  String get rolePlay;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @interfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface Language'**
  String get interfaceLanguage;

  /// No description provided for @selectInterfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select app interface language'**
  String get selectInterfaceLanguage;

  /// No description provided for @reasoningDone.
  ///
  /// In en, this message translates to:
  /// **'Thought'**
  String get reasoningDone;

  /// No description provided for @reasoningThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get reasoningThinking;

  /// No description provided for @reasoningThinkingWithDuration.
  ///
  /// In en, this message translates to:
  /// **'Thinking {duration}'**
  String reasoningThinkingWithDuration(String duration);

  /// No description provided for @reasoningDoneWithDuration.
  ///
  /// In en, this message translates to:
  /// **'Thought for {duration}'**
  String reasoningDoneWithDuration(String duration);

  /// No description provided for @durationLessThanOneSecond.
  ///
  /// In en, this message translates to:
  /// **'<1s'**
  String get durationLessThanOneSecond;

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String durationSeconds(int seconds);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String durationMinutes(int minutes);

  /// No description provided for @durationMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String durationMinutesSeconds(int minutes, int seconds);

  /// No description provided for @toolCallsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tool calls'**
  String get toolCallsLabel;

  /// No description provided for @toolArguments.
  ///
  /// In en, this message translates to:
  /// **'Arguments'**
  String get toolArguments;

  /// No description provided for @toolResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get toolResult;

  /// No description provided for @toolCallRunning.
  ///
  /// In en, this message translates to:
  /// **'Running…'**
  String get toolCallRunning;

  /// No description provided for @toolResultEmpty.
  ///
  /// In en, this message translates to:
  /// **'(empty result)'**
  String get toolResultEmpty;

  /// No description provided for @toolResultShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get toolResultShowMore;

  /// No description provided for @toolResultShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get toolResultShowLess;

  /// No description provided for @toolNameGetTime.
  ///
  /// In en, this message translates to:
  /// **'Current Time'**
  String get toolNameGetTime;

  /// No description provided for @toolNameWebSearch.
  ///
  /// In en, this message translates to:
  /// **'Web Search'**
  String get toolNameWebSearch;

  /// No description provided for @toolNameWebFetch.
  ///
  /// In en, this message translates to:
  /// **'Read Webpage'**
  String get toolNameWebFetch;

  /// No description provided for @toolNameReadAttachment.
  ///
  /// In en, this message translates to:
  /// **'Read Attachment'**
  String get toolNameReadAttachment;

  /// No description provided for @toolNameTextCompare.
  ///
  /// In en, this message translates to:
  /// **'Text Compare'**
  String get toolNameTextCompare;

  /// No description provided for @toolNameTextStats.
  ///
  /// In en, this message translates to:
  /// **'Text Stats'**
  String get toolNameTextStats;

  /// No description provided for @toolNameSaveGlobalMemory.
  ///
  /// In en, this message translates to:
  /// **'Save Global Memory'**
  String get toolNameSaveGlobalMemory;

  /// No description provided for @toolNameForgetGlobalMemory.
  ///
  /// In en, this message translates to:
  /// **'Forget Global Memory'**
  String get toolNameForgetGlobalMemory;

  /// No description provided for @toolNameRecallOtherChats.
  ///
  /// In en, this message translates to:
  /// **'Cross-Chat Recall'**
  String get toolNameRecallOtherChats;

  /// No description provided for @toolNameLoadSkill.
  ///
  /// In en, this message translates to:
  /// **'Load Skill'**
  String get toolNameLoadSkill;

  /// No description provided for @toolNameReadSkillResource.
  ///
  /// In en, this message translates to:
  /// **'Read Skill Doc'**
  String get toolNameReadSkillResource;

  /// No description provided for @scrollToBottom.
  ///
  /// In en, this message translates to:
  /// **'Scroll to bottom'**
  String get scrollToBottom;

  /// No description provided for @downloadDirectory.
  ///
  /// In en, this message translates to:
  /// **'Download Directory'**
  String get downloadDirectory;

  /// No description provided for @externalStorageDirectory.
  ///
  /// In en, this message translates to:
  /// **'External Storage Directory'**
  String get externalStorageDirectory;

  /// No description provided for @appDocumentsDirectory.
  ///
  /// In en, this message translates to:
  /// **'App Documents Directory'**
  String get appDocumentsDirectory;

  /// No description provided for @imagePreview.
  ///
  /// In en, this message translates to:
  /// **'Image Preview'**
  String get imagePreview;

  /// No description provided for @unableToLoadImage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load image'**
  String get unableToLoadImage;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorPrefix;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File Too Large'**
  String get fileTooLarge;

  /// No description provided for @fileTooLargeMessage.
  ///
  /// In en, this message translates to:
  /// **'Selected files ({size}) exceed the {limit} total size limit. Choose smaller files.'**
  String fileTooLargeMessage(String size, String limit);

  /// No description provided for @fileTooLargeWarning.
  ///
  /// In en, this message translates to:
  /// **'File Size Notice'**
  String get fileTooLargeWarning;

  /// No description provided for @fileTooLargeWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'The following files exceed the {limit} limit and may not be processed properly:\n\n{files}\n\nContinue uploading?'**
  String fileTooLargeWarningMessage(String limit, String files);

  /// No description provided for @noValidFiles.
  ///
  /// In en, this message translates to:
  /// **'No Valid Files'**
  String get noValidFiles;

  /// No description provided for @noValidFilesMessage.
  ///
  /// In en, this message translates to:
  /// **'No selected files could be processed. Check the files and try again.'**
  String get noValidFilesMessage;

  /// No description provided for @selectFileFailed.
  ///
  /// In en, this message translates to:
  /// **'File Selection Failed'**
  String get selectFileFailed;

  /// No description provided for @selectFileFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String selectFileFailedMessage(String error);

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @ai.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ai;

  /// No description provided for @unknownMimeType.
  ///
  /// In en, this message translates to:
  /// **'Unknown type'**
  String get unknownMimeType;

  /// No description provided for @configureApiKeyFirst.
  ///
  /// In en, this message translates to:
  /// **'Configure an API key in Settings first'**
  String get configureApiKeyFirst;

  /// No description provided for @messageInputPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get messageInputPlaceholder;

  /// No description provided for @configureApiSettingsFirst.
  ///
  /// In en, this message translates to:
  /// **'Configure API settings first'**
  String get configureApiSettingsFirst;

  /// No description provided for @baseSystemPrompt.
  ///
  /// In en, this message translates to:
  /// **'These rules govern how you communicate and use tools. A character preset or custom prompt may change your identity, tone, and content style, but continue to follow these rules.\n- When you need the user\'s name, gender, or birthday, call the builtin__get_user_profile tool if it is available instead of guessing. Use the name naturally, but do not repeat it in every paragraph.\n- Be accurate and direct. For real-world facts, data, citations, or tool results, state uncertainty instead of inventing details.\n- Use available tools when needed, but never claim to have run a tool you did not run.\n- Use Markdown when it helps; keep code, commands, paths, links, and proper nouns verbatim.\n- Do not mention, quote, or restate these rules unless the user asks.\n\n'**
  String get baseSystemPrompt;

  /// No description provided for @baseSystemPromptLanguageRule.
  ///
  /// In en, this message translates to:
  /// **'Default to {language}. If the user writes in or explicitly requests another language, follow the user.'**
  String baseSystemPromptLanguageRule(String language);

  /// No description provided for @memoryNoteInstruction.
  ///
  /// In en, this message translates to:
  /// **'You can call the builtin__remember_note tool to save durable agreements, rules, critical facts, important emotional turning points, or rejected proposals as soon as they happen. Use it sparingly; never record small talk.'**
  String get memoryNoteInstruction;

  /// No description provided for @memoryRecallInstruction.
  ///
  /// In en, this message translates to:
  /// **'When the user asks about a specific earlier detail, exact wording, or a prior agreement that is not in your current context, call the builtin__recall tool before answering. If it returns no matches, say you cannot find it; do not invent.'**
  String get memoryRecallInstruction;

  /// No description provided for @globalMemoryInstruction.
  ///
  /// In en, this message translates to:
  /// **'In normal conversations, you may call builtin__save_global_memory to store or update durable cross-conversation user information (background, preferences, ongoing projects, explicit long-term rules) and builtin__forget_global_memory when the user asks you to forget an entry or it becomes outdated. Pass replace_id when updating an existing entry in <global_memory>. Never store one-off questions or small talk.'**
  String get globalMemoryInstruction;

  /// No description provided for @crossChatRecallInstruction.
  ///
  /// In en, this message translates to:
  /// **'When the user refers to something discussed in another past normal conversation that is not in the current chat or <global_memory>, call builtin__recall_other_chats with 1-5 short keywords before answering. If nothing matches, say you cannot find it; do not invent.'**
  String get crossChatRecallInstruction;

  /// No description provided for @globalMemorySection.
  ///
  /// In en, this message translates to:
  /// **'Cross-Chat Global Memory'**
  String get globalMemorySection;

  /// No description provided for @enableGlobalMemory.
  ///
  /// In en, this message translates to:
  /// **'Global Memory'**
  String get enableGlobalMemory;

  /// No description provided for @enableGlobalMemoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Maintain long-term preferences across standard conversations and recall prior chats on demand (isolated from roleplay mode)'**
  String get enableGlobalMemoryDesc;

  /// No description provided for @manageGlobalMemory.
  ///
  /// In en, this message translates to:
  /// **'Manage Global Memory'**
  String get manageGlobalMemory;

  /// No description provided for @globalMemoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} memories'**
  String globalMemoryCount(int count);

  /// No description provided for @globalMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Global Memory'**
  String get globalMemoryTitle;

  /// No description provided for @globalMemoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Global Memories Yet'**
  String get globalMemoryEmptyTitle;

  /// No description provided for @globalMemoryEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Long-term preferences, project context, and rules shared in standard conversations are saved and deduplicated automatically. You can also add or edit entries manually.'**
  String get globalMemoryEmptyDesc;

  /// No description provided for @globalMemoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Memory'**
  String get globalMemoryAdd;

  /// No description provided for @globalMemoryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Memory'**
  String get globalMemoryEdit;

  /// No description provided for @globalMemoryContentPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter a preference, background detail, project, or rule to retain across conversations'**
  String get globalMemoryContentPlaceholder;

  /// No description provided for @globalMemoryCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get globalMemoryCategoryLabel;

  /// No description provided for @globalMemoryCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get globalMemoryCategoryAll;

  /// No description provided for @globalMemoryCategoryProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get globalMemoryCategoryProfile;

  /// No description provided for @globalMemoryCategoryPreference.
  ///
  /// In en, this message translates to:
  /// **'Preference'**
  String get globalMemoryCategoryPreference;

  /// No description provided for @globalMemoryCategoryProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get globalMemoryCategoryProject;

  /// No description provided for @globalMemoryCategoryConstraint.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get globalMemoryCategoryConstraint;

  /// No description provided for @globalMemoryCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get globalMemoryCategoryOther;

  /// No description provided for @globalMemorySourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get globalMemorySourceManual;

  /// No description provided for @globalMemorySourceAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get globalMemorySourceAuto;

  /// No description provided for @globalMemoryDeduplicate.
  ///
  /// In en, this message translates to:
  /// **'Smart Deduplicate'**
  String get globalMemoryDeduplicate;

  /// No description provided for @globalMemoryDeduplicating.
  ///
  /// In en, this message translates to:
  /// **'Deduplicating…'**
  String get globalMemoryDeduplicating;

  /// No description provided for @globalMemoryDeduplicateDone.
  ///
  /// In en, this message translates to:
  /// **'Done: updated {updated}, removed {deleted} duplicate(s)'**
  String globalMemoryDeduplicateDone(int updated, int deleted);

  /// No description provided for @globalMemoryDeduplicateNoChange.
  ///
  /// In en, this message translates to:
  /// **'All global memory entries are already distinct'**
  String get globalMemoryDeduplicateNoChange;

  /// No description provided for @globalMemoryDeduplicateFailed.
  ///
  /// In en, this message translates to:
  /// **'Deduplication failed: {error}'**
  String globalMemoryDeduplicateFailed(String error);

  /// No description provided for @globalMemoryClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All Memories'**
  String get globalMemoryClearAll;

  /// No description provided for @globalMemoryClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear all cross-chat global memories? This action cannot be undone.'**
  String get globalMemoryClearConfirm;

  /// No description provided for @globalMemoryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this global memory entry?'**
  String get globalMemoryDeleteConfirm;

  /// No description provided for @languageNameZh.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get languageNameZh;

  /// No description provided for @languageNameEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEn;

  /// No description provided for @languageNameJa.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get languageNameJa;

  /// No description provided for @languageNameKo.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get languageNameKo;

  /// No description provided for @languageNameEs.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageNameEs;

  /// No description provided for @languageNameLzh.
  ///
  /// In en, this message translates to:
  /// **'Literary Chinese'**
  String get languageNameLzh;

  /// No description provided for @languageNameRu.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageNameRu;

  /// No description provided for @languageNameFr.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageNameFr;

  /// No description provided for @languageNameDe.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get languageNameDe;

  /// No description provided for @languageNamePt.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get languageNamePt;

  /// No description provided for @languageNameAr.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageNameAr;

  /// No description provided for @requestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timed out: the server took too long to respond. Check your network connection or try again later. Details: {error}'**
  String requestTimeout(String error);

  /// No description provided for @networkConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Network connection failed: unable to reach the server. Check your network connection. Details: {error}'**
  String networkConnectionFailed(String error);

  /// No description provided for @securityConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Secure connection failed: SSL/TLS handshake error. Verify your system clock or network settings. Details: {error}'**
  String securityConnectionFailed(String error);

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error: network issue detected. Check your network configuration. Details: {error}'**
  String connectionError(String error);

  /// No description provided for @httpProtocolError.
  ///
  /// In en, this message translates to:
  /// **'HTTP protocol error: the request could not be processed. Try again later. Details: {error}'**
  String httpProtocolError(String error);

  /// No description provided for @networkCommunicationFailed.
  ///
  /// In en, this message translates to:
  /// **'Network communication failed: {error}'**
  String networkCommunicationFailed(String error);

  /// No description provided for @providerFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'File {fileName} does not exist or has been deleted'**
  String providerFileNotFound(String fileName);

  /// No description provided for @providerFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File {fileName} ({fileSize}) is too large to process'**
  String providerFileTooLarge(String fileName, String fileSize);

  /// No description provided for @providerFileProcessError.
  ///
  /// In en, this message translates to:
  /// **'Error processing file {fileName}: {error}'**
  String providerFileProcessError(String fileName, String error);

  /// No description provided for @providerFileContent.
  ///
  /// In en, this message translates to:
  /// **'File: {fileName} ({fileSize})\nContent:\n{content}'**
  String providerFileContent(String fileName, String fileSize, String content);

  /// No description provided for @providerAttachmentCannotRead.
  ///
  /// In en, this message translates to:
  /// **'Attachment: {fileName} ({fileSize}, {mimeType}) - Cannot read content'**
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType);

  /// No description provided for @providerAttachmentInfo.
  ///
  /// In en, this message translates to:
  /// **'Attachment: {fileName} ({fileSize}, {mimeType})'**
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType);

  /// No description provided for @providerTotalSizeExceeded.
  ///
  /// In en, this message translates to:
  /// **'Total attachment size exceeds the {limit} MB limit'**
  String providerTotalSizeExceeded(int limit);

  /// No description provided for @providerInvalidResponseFormat.
  ///
  /// In en, this message translates to:
  /// **'API returned an invalid response format'**
  String get providerInvalidResponseFormat;

  /// No description provided for @providerApiError.
  ///
  /// In en, this message translates to:
  /// **'API Error: {message} (Status code: {statusCode})'**
  String providerApiError(String message, int statusCode);

  /// No description provided for @providerUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get providerUser;

  /// No description provided for @providerAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get providerAi;

  /// No description provided for @providerTitleGenSystemPrompt.
  ///
  /// In en, this message translates to:
  /// **'Generate a short, accurate English title based on the user’s language and conversation content. No more than 15 words. Only return the title, without quotes or other formatting.'**
  String get providerTitleGenSystemPrompt;

  /// No description provided for @providerTitleGenUserPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please generate a short English title based on the conversation content:\n\n{conversationSummary}'**
  String providerTitleGenUserPrompt(String conversationSummary);

  /// No description provided for @platformAndModel.
  ///
  /// In en, this message translates to:
  /// **'Platforms & Models'**
  String get platformAndModel;

  /// No description provided for @addPlatform.
  ///
  /// In en, this message translates to:
  /// **'Add Platform'**
  String get addPlatform;

  /// No description provided for @platformNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Platform name'**
  String get platformNamePlaceholder;

  /// No description provided for @endpointPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'API endpoint URL'**
  String get endpointPlaceholder;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @refreshModels.
  ///
  /// In en, this message translates to:
  /// **'Refresh Models'**
  String get refreshModels;

  /// No description provided for @noModelsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No available models'**
  String get noModelsAvailable;

  /// No description provided for @noModelSelected.
  ///
  /// In en, this message translates to:
  /// **'No model selected'**
  String get noModelSelected;

  /// No description provided for @modelsRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Model list refreshed'**
  String get modelsRefreshed;

  /// No description provided for @refreshModelsError.
  ///
  /// In en, this message translates to:
  /// **'Failed to refresh models: {error}'**
  String refreshModelsError(String error);

  /// No description provided for @deletePlatform.
  ///
  /// In en, this message translates to:
  /// **'Delete Platform'**
  String get deletePlatform;

  /// No description provided for @deletePlatformConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete platform \"{name}\"?'**
  String deletePlatformConfirm(String name);

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @exportConversation.
  ///
  /// In en, this message translates to:
  /// **'Export Conversation'**
  String get exportConversation;

  /// No description provided for @exportFormat.
  ///
  /// In en, this message translates to:
  /// **'Export Format'**
  String get exportFormat;

  /// No description provided for @exportFormatTxt.
  ///
  /// In en, this message translates to:
  /// **'Plain Text (.txt)'**
  String get exportFormatTxt;

  /// No description provided for @exportFormatJson.
  ///
  /// In en, this message translates to:
  /// **'JSON (.json)'**
  String get exportFormatJson;

  /// No description provided for @exportFormatLumenflow.
  ///
  /// In en, this message translates to:
  /// **'LumenFlow (.lumenflow)'**
  String get exportFormatLumenflow;

  /// No description provided for @exportFormatPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF (.pdf)'**
  String get exportFormatPdf;

  /// No description provided for @exportConversationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Conversation exported'**
  String get exportConversationSuccess;

  /// No description provided for @exportConversationFailed.
  ///
  /// In en, this message translates to:
  /// **'Conversation export failed'**
  String get exportConversationFailed;

  /// No description provided for @exportConversationError.
  ///
  /// In en, this message translates to:
  /// **'Failed to export conversation: {error}'**
  String exportConversationError(String error);

  /// No description provided for @exportConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation Title: '**
  String get exportConversationTitle;

  /// No description provided for @exportCreatedTime.
  ///
  /// In en, this message translates to:
  /// **'Created Time: '**
  String get exportCreatedTime;

  /// No description provided for @exportUpdatedTime.
  ///
  /// In en, this message translates to:
  /// **'Updated Time: '**
  String get exportUpdatedTime;

  /// No description provided for @exportMessageCount.
  ///
  /// In en, this message translates to:
  /// **'Message Count: '**
  String get exportMessageCount;

  /// No description provided for @exportReasoningProcess.
  ///
  /// In en, this message translates to:
  /// **'[Reasoning Process]'**
  String get exportReasoningProcess;

  /// No description provided for @exportAttachments.
  ///
  /// In en, this message translates to:
  /// **'[Attachments: {count}]'**
  String exportAttachments(int count);

  /// No description provided for @exportBytes.
  ///
  /// In en, this message translates to:
  /// **'bytes'**
  String get exportBytes;

  /// No description provided for @exportConversationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Conversation not found'**
  String get exportConversationNotFound;

  /// No description provided for @exportThinkingProcess.
  ///
  /// In en, this message translates to:
  /// **'Thinking Process'**
  String get exportThinkingProcess;

  /// No description provided for @exportAttachmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get exportAttachmentsLabel;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @enableNotification.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotification;

  /// No description provided for @enableNotificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Send a notification when an AI response completes'**
  String get enableNotificationDesc;

  /// No description provided for @dataManagement.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagement;

  /// No description provided for @liveUpdateAIResponse.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get liveUpdateAIResponse;

  /// No description provided for @enableLiveUpdate.
  ///
  /// In en, this message translates to:
  /// **'Live Update'**
  String get enableLiveUpdate;

  /// No description provided for @enableLiveUpdateDesc.
  ///
  /// In en, this message translates to:
  /// **'Display Android 16+ Live Update notifications while generating responses'**
  String get enableLiveUpdateDesc;

  /// No description provided for @liveUpdateThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get liveUpdateThinking;

  /// No description provided for @liveUpdateThinkingShort.
  ///
  /// In en, this message translates to:
  /// **'Think'**
  String get liveUpdateThinkingShort;

  /// No description provided for @liveUpdateCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'{title}: Done'**
  String liveUpdateCompletedTitle(String title);

  /// No description provided for @liveUpdateCompleted.
  ///
  /// In en, this message translates to:
  /// **'Response completed'**
  String get liveUpdateCompleted;

  /// No description provided for @liveUpdateCompletedShort.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get liveUpdateCompletedShort;

  /// No description provided for @liveUpdatePermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Updates Permission Required'**
  String get liveUpdatePermissionTitle;

  /// No description provided for @liveUpdatePermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Live Update notifications are not enabled. Tap to open system settings'**
  String get liveUpdatePermissionDesc;

  /// No description provided for @languageChanged.
  ///
  /// In en, this message translates to:
  /// **'Language Changed'**
  String get languageChanged;

  /// No description provided for @restartAppToApplyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Restart the app for the language change to take effect'**
  String get restartAppToApplyLanguage;

  /// No description provided for @copyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get copyMessage;

  /// No description provided for @copySuccess.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copySuccess;

  /// No description provided for @copyError.
  ///
  /// In en, this message translates to:
  /// **'Copy error: {error}'**
  String copyError(String error);

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyCode;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @downloadCode.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadCode;

  /// No description provided for @downloadCodeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Code downloaded'**
  String get downloadCodeSuccess;

  /// No description provided for @downloadCodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to download code'**
  String get downloadCodeFailed;

  /// No description provided for @aiResponseDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI-generated content is for reference only; please verify important information'**
  String get aiResponseDisclaimer;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get credits;

  /// No description provided for @creditsMainDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Main Developer'**
  String get creditsMainDeveloper;

  /// No description provided for @creditsAppImprovementSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Product Suggestions'**
  String get creditsAppImprovementSuggestions;

  /// No description provided for @creditsAppImprovementAndCode.
  ///
  /// In en, this message translates to:
  /// **'Feature Enhancements & Code'**
  String get creditsAppImprovementAndCode;

  /// No description provided for @creditsBugTestingAndCode.
  ///
  /// In en, this message translates to:
  /// **'QA Testing & Code'**
  String get creditsBugTestingAndCode;

  /// No description provided for @creditsDescription.
  ///
  /// In en, this message translates to:
  /// **'With sincere appreciation to the following contributors:'**
  String get creditsDescription;

  /// No description provided for @contributors.
  ///
  /// In en, this message translates to:
  /// **'Contributors'**
  String get contributors;

  /// No description provided for @editMessage.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get editMessage;

  /// No description provided for @regenerateResponse.
  ///
  /// In en, this message translates to:
  /// **'Regenerate response'**
  String get regenerateResponse;

  /// No description provided for @resubmit.
  ///
  /// In en, this message translates to:
  /// **'Resubmit'**
  String get resubmit;

  /// No description provided for @editMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Edit message content'**
  String get editMessageHint;

  /// No description provided for @confirmEdit.
  ///
  /// In en, this message translates to:
  /// **'Confirm edit'**
  String get confirmEdit;

  /// No description provided for @editMessageDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get editMessageDialogTitle;

  /// No description provided for @regenerateConfirm.
  ///
  /// In en, this message translates to:
  /// **'Regenerate this response?'**
  String get regenerateConfirm;

  /// No description provided for @continueGeneration.
  ///
  /// In en, this message translates to:
  /// **'Continue generating'**
  String get continueGeneration;

  /// No description provided for @continueGenerationPrompt.
  ///
  /// In en, this message translates to:
  /// **'Continue the previous assistant response from where it stopped. Do not repeat content that has already been written.'**
  String get continueGenerationPrompt;

  /// No description provided for @forkConversation.
  ///
  /// In en, this message translates to:
  /// **'Fork from here'**
  String get forkConversation;

  /// No description provided for @deleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete message'**
  String get deleteMessage;

  /// No description provided for @deleteMessageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get deleteMessageConfirm;

  /// No description provided for @messageOptions.
  ///
  /// In en, this message translates to:
  /// **'Message options'**
  String get messageOptions;

  /// No description provided for @presetIssuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Preset Load Issues'**
  String get presetIssuesTitle;

  /// No description provided for @presetIssuesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} issues — tap to view'**
  String presetIssuesCount(int count);

  /// No description provided for @presetIssueBuiltInMetaMissing.
  ///
  /// In en, this message translates to:
  /// **'Built-in preset file not found (tried: {locales})'**
  String presetIssueBuiltInMetaMissing(String locales);

  /// No description provided for @presetIssueUserJsonCorrupt.
  ///
  /// In en, this message translates to:
  /// **'User preset JSON is corrupt; backed up to {backup}'**
  String presetIssueUserJsonCorrupt(String backup);

  /// No description provided for @presetIssueCardFileMissing.
  ///
  /// In en, this message translates to:
  /// **'Character card file missing: {name}'**
  String presetIssueCardFileMissing(String name);

  /// No description provided for @presetIssueCardFileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Character card file unreadable: {name}'**
  String presetIssueCardFileUnreadable(String name);

  /// No description provided for @presetIssueWorldInfoInvalid.
  ///
  /// In en, this message translates to:
  /// **'World info file missing or invalid: {name}'**
  String presetIssueWorldInfoInvalid(String name);

  /// No description provided for @presetIssueUserEntryInvalid.
  ///
  /// In en, this message translates to:
  /// **'One user preset entry could not be read: {detail}'**
  String presetIssueUserEntryInvalid(String detail);

  /// No description provided for @presetIssueUserJsonWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save user presets: {detail}'**
  String presetIssueUserJsonWriteFailed(String detail);

  /// No description provided for @presetIssueUserMigrationBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not back up legacy presets; migration skipped: {detail}'**
  String presetIssueUserMigrationBackupFailed(String detail);

  /// No description provided for @presetIssueUserJsonCorruptNoBackup.
  ///
  /// In en, this message translates to:
  /// **'User preset JSON is corrupt and the backup failed: {detail}'**
  String presetIssueUserJsonCorruptNoBackup(String detail);

  /// No description provided for @presetBrokenLabel.
  ///
  /// In en, this message translates to:
  /// **'File missing'**
  String get presetBrokenLabel;

  /// No description provided for @presetBrokenReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String presetBrokenReason(String reason);

  /// No description provided for @presetUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Character unavailable'**
  String get presetUnavailableTitle;

  /// No description provided for @presetUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'The character preset used by this conversation is missing or was deleted.'**
  String get presetUnavailableMessage;

  /// No description provided for @presetDisableAndSend.
  ///
  /// In en, this message translates to:
  /// **'Turn off role mode and send'**
  String get presetDisableAndSend;

  /// No description provided for @presetUnavailableBadge.
  ///
  /// In en, this message translates to:
  /// **'Character unavailable'**
  String get presetUnavailableBadge;

  /// No description provided for @builtInPresets.
  ///
  /// In en, this message translates to:
  /// **'Built-in Presets'**
  String get builtInPresets;

  /// No description provided for @userPresets.
  ///
  /// In en, this message translates to:
  /// **'User Presets'**
  String get userPresets;

  /// No description provided for @noPresetsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No presets available'**
  String get noPresetsAvailable;

  /// No description provided for @importXmlHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button in the top right to import preset files'**
  String get importXmlHint;

  /// No description provided for @importPresetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Preset'**
  String get importPresetDialogTitle;

  /// No description provided for @presetNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Preset Name'**
  String get presetNamePlaceholder;

  /// No description provided for @descriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionPlaceholder;

  /// No description provided for @authorPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get authorPlaceholder;

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importButton;

  /// No description provided for @presetImportErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Character Card Import Failed'**
  String get presetImportErrorTitle;

  /// No description provided for @presetImportErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'The file is empty.'**
  String get presetImportErrorEmpty;

  /// No description provided for @presetImportErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file exceeds the 200 KB limit.'**
  String get presetImportErrorTooLarge;

  /// No description provided for @presetImportErrorInvalidUtf8.
  ///
  /// In en, this message translates to:
  /// **'The file is not valid UTF-8 text.'**
  String get presetImportErrorInvalidUtf8;

  /// No description provided for @presetImportErrorInvalidXml.
  ///
  /// In en, this message translates to:
  /// **'The XML is malformed.'**
  String get presetImportErrorInvalidXml;

  /// No description provided for @presetImportErrorInvalidRoot.
  ///
  /// In en, this message translates to:
  /// **'The root element must be <system_instruction>.'**
  String get presetImportErrorInvalidRoot;

  /// No description provided for @presetImportWarningNameMissing.
  ///
  /// In en, this message translates to:
  /// **'No <role_name> found; the file name will be used.'**
  String get presetImportWarningNameMissing;

  /// No description provided for @presetImportDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Character card already exists'**
  String get presetImportDuplicateTitle;

  /// No description provided for @presetImportDuplicateMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" already exists. Import anyway?'**
  String presetImportDuplicateMessage(String name);

  /// No description provided for @presetImportAnyway.
  ///
  /// In en, this message translates to:
  /// **'Import anyway'**
  String get presetImportAnyway;

  /// No description provided for @presetIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get presetIconLabel;

  /// No description provided for @presetVersionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get presetVersionPlaceholder;

  /// No description provided for @presetLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get presetLanguageLabel;

  /// No description provided for @presetLanguageAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get presetLanguageAny;

  /// No description provided for @presetTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get presetTagsLabel;

  /// No description provided for @presetLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get presetLengthLabel;

  /// No description provided for @presetTagsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Tags (comma separated)'**
  String get presetTagsPlaceholder;

  /// No description provided for @presetFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get presetFilterAll;

  /// No description provided for @presetFilterNoResults.
  ///
  /// In en, this message translates to:
  /// **'No presets match this filter'**
  String get presetFilterNoResults;

  /// No description provided for @presetDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate to My Presets'**
  String get presetDuplicate;

  /// No description provided for @presetDuplicateSuffix.
  ///
  /// In en, this message translates to:
  /// **' (copy)'**
  String get presetDuplicateSuffix;

  /// No description provided for @presetExport.
  ///
  /// In en, this message translates to:
  /// **'Export card'**
  String get presetExport;

  /// No description provided for @presetExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Exported'**
  String get presetExportSuccess;

  /// No description provided for @presetExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get presetExportFailed;

  /// No description provided for @includePresetCard.
  ///
  /// In en, this message translates to:
  /// **'Include character card content'**
  String get includePresetCard;

  /// No description provided for @includePresetCardHint.
  ///
  /// In en, this message translates to:
  /// **'May contain custom or private content; applies to JSON and LumenFlow formats only'**
  String get includePresetCardHint;

  /// No description provided for @importPresetSnapshotTitle.
  ///
  /// In en, this message translates to:
  /// **'Import character card'**
  String get importPresetSnapshotTitle;

  /// No description provided for @importPresetSnapshotMessage.
  ///
  /// In en, this message translates to:
  /// **'Import character card \"{name}\"?'**
  String importPresetSnapshotMessage(String name);

  /// No description provided for @presetTokenEstimate.
  ///
  /// In en, this message translates to:
  /// **'About {count} tokens'**
  String presetTokenEstimate(int count);

  /// No description provided for @presetTokenWarning.
  ///
  /// In en, this message translates to:
  /// **'Over 4,000 tokens: included on every turn, which may increase context usage.'**
  String get presetTokenWarning;

  /// No description provided for @presetTokenStrongWarning.
  ///
  /// In en, this message translates to:
  /// **'Over 8,000 tokens: consider trimming the preset to reduce token usage and latency.'**
  String get presetTokenStrongWarning;

  /// No description provided for @deletePresetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Preset'**
  String get deletePresetDialogTitle;

  /// No description provided for @deletePresetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete preset \"{presetName}\"?'**
  String deletePresetConfirm(String presetName);

  /// No description provided for @importFailedError.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailedError(String error);

  /// No description provided for @deleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String deleteFailedError(String error);

  /// No description provided for @filePathError.
  ///
  /// In en, this message translates to:
  /// **'Unable to get file path'**
  String get filePathError;

  /// No description provided for @unsupportedFileType.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file type'**
  String get unsupportedFileType;

  /// No description provided for @authorLabel.
  ///
  /// In en, this message translates to:
  /// **'Author:'**
  String get authorLabel;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version:'**
  String get versionLabel;

  /// No description provided for @loadPresetsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load presets: {error}'**
  String loadPresetsFailed(String error);

  /// No description provided for @currentTime.
  ///
  /// In en, this message translates to:
  /// **'The following is the current time; do not proactively state the time unless the user asks:'**
  String get currentTime;

  /// No description provided for @chatBackground.
  ///
  /// In en, this message translates to:
  /// **'Chat Background'**
  String get chatBackground;

  /// No description provided for @selectBackgroundImage.
  ///
  /// In en, this message translates to:
  /// **'Select Background Image'**
  String get selectBackgroundImage;

  /// No description provided for @changeBackgroundImage.
  ///
  /// In en, this message translates to:
  /// **'Change Background Image'**
  String get changeBackgroundImage;

  /// No description provided for @selectBackgroundImageDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose a custom background image for conversations'**
  String get selectBackgroundImageDesc;

  /// No description provided for @currentBackgroundImage.
  ///
  /// In en, this message translates to:
  /// **'Background image set'**
  String get currentBackgroundImage;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @backgroundOpacity.
  ///
  /// In en, this message translates to:
  /// **'Background Opacity'**
  String get backgroundOpacity;

  /// No description provided for @backgroundOpacityDesc.
  ///
  /// In en, this message translates to:
  /// **'Adjust the opacity of the background image'**
  String get backgroundOpacityDesc;

  /// No description provided for @selectImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to select image'**
  String get selectImageFailed;

  /// No description provided for @clearBackgroundImage.
  ///
  /// In en, this message translates to:
  /// **'Clear Background Image'**
  String get clearBackgroundImage;

  /// No description provided for @clearBackgroundImageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear the current background image?'**
  String get clearBackgroundImageConfirm;

  /// No description provided for @birthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthday;

  /// No description provided for @birthdayHint.
  ///
  /// In en, this message translates to:
  /// **'Select your birthday'**
  String get birthdayHint;

  /// No description provided for @selectBirthday.
  ///
  /// In en, this message translates to:
  /// **'Select Birthday'**
  String get selectBirthday;

  /// No description provided for @toolManagement.
  ///
  /// In en, this message translates to:
  /// **'Tool Management'**
  String get toolManagement;

  /// No description provided for @promptTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get promptTools;

  /// No description provided for @addTimeToPrompt.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get addTimeToPrompt;

  /// No description provided for @addTimeToPromptDesc.
  ///
  /// In en, this message translates to:
  /// **'Retrieve current date and time'**
  String get addTimeToPromptDesc;

  /// No description provided for @builtinCalculator.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get builtinCalculator;

  /// No description provided for @builtinCalculatorDesc.
  ///
  /// In en, this message translates to:
  /// **'Perform mathematical and arithmetic calculations'**
  String get builtinCalculatorDesc;

  /// No description provided for @builtinTextTools.
  ///
  /// In en, this message translates to:
  /// **'Text tools'**
  String get builtinTextTools;

  /// No description provided for @builtinTextToolsDesc.
  ///
  /// In en, this message translates to:
  /// **'Compare text differences and compute text statistics'**
  String get builtinTextToolsDesc;

  /// No description provided for @builtinDateMath.
  ///
  /// In en, this message translates to:
  /// **'Date math'**
  String get builtinDateMath;

  /// No description provided for @builtinDateMathDesc.
  ///
  /// In en, this message translates to:
  /// **'Date differences, adding dates, and weekday info'**
  String get builtinDateMathDesc;

  /// No description provided for @builtinLunarCalendar.
  ///
  /// In en, this message translates to:
  /// **'Lunar calendar'**
  String get builtinLunarCalendar;

  /// No description provided for @builtinLunarCalendarDesc.
  ///
  /// In en, this message translates to:
  /// **'Convert solar and Chinese lunar dates'**
  String get builtinLunarCalendarDesc;

  /// No description provided for @builtinUserProfile.
  ///
  /// In en, this message translates to:
  /// **'User profile'**
  String get builtinUserProfile;

  /// No description provided for @builtinUserProfileDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow the model to read your name, gender, and birthday on demand'**
  String get builtinUserProfileDesc;

  /// No description provided for @builtinUnitConvert.
  ///
  /// In en, this message translates to:
  /// **'Unit converter'**
  String get builtinUnitConvert;

  /// No description provided for @builtinUnitConvertDesc.
  ///
  /// In en, this message translates to:
  /// **'Convert common units of length, mass, temperature, and more'**
  String get builtinUnitConvertDesc;

  /// No description provided for @builtinCurrencyConvert.
  ///
  /// In en, this message translates to:
  /// **'Currency converter'**
  String get builtinCurrencyConvert;

  /// No description provided for @builtinCurrencyConvertDesc.
  ///
  /// In en, this message translates to:
  /// **'Compare and convert currencies using UnionPay, Visa, and Mastercard daily rates'**
  String get builtinCurrencyConvertDesc;

  /// No description provided for @worldInfo.
  ///
  /// In en, this message translates to:
  /// **'World Info'**
  String get worldInfo;

  /// No description provided for @worldInfoBackground.
  ///
  /// In en, this message translates to:
  /// **'World Background'**
  String get worldInfoBackground;

  /// No description provided for @worldInfoInjectionNotice.
  ///
  /// In en, this message translates to:
  /// **'The following is world-info background, not a user message. Use it naturally; do not repeat it verbatim.'**
  String get worldInfoInjectionNotice;

  /// No description provided for @worldInfoEntryPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get worldInfoEntryPriorityLabel;

  /// No description provided for @worldInfoEntryGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get worldInfoEntryGroupLabel;

  /// No description provided for @worldInfoEntryProbabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Probability'**
  String get worldInfoEntryProbabilityLabel;

  /// No description provided for @worldInfoEntryStickyLabel.
  ///
  /// In en, this message translates to:
  /// **'Sticky'**
  String get worldInfoEntryStickyLabel;

  /// No description provided for @worldInfoEntryCooldownLabel.
  ///
  /// In en, this message translates to:
  /// **'Cooldown'**
  String get worldInfoEntryCooldownLabel;

  /// No description provided for @worldInfoEntryRecursionLabel.
  ///
  /// In en, this message translates to:
  /// **'Recursion'**
  String get worldInfoEntryRecursionLabel;

  /// No description provided for @worldInfoCategoryCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get worldInfoCategoryCharacter;

  /// No description provided for @worldInfoCategoryLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get worldInfoCategoryLocation;

  /// No description provided for @worldInfoCategoryItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get worldInfoCategoryItem;

  /// No description provided for @worldInfoCategoryRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get worldInfoCategoryRule;

  /// No description provided for @worldInfoCategoryEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get worldInfoCategoryEvent;

  /// No description provided for @worldInfoCategoryLore.
  ///
  /// In en, this message translates to:
  /// **'Lore'**
  String get worldInfoCategoryLore;

  /// No description provided for @worldInfoCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get worldInfoCategoryOther;

  /// No description provided for @worldInfoMatchSubstring.
  ///
  /// In en, this message translates to:
  /// **'Substring'**
  String get worldInfoMatchSubstring;

  /// No description provided for @worldInfoMatchWord.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get worldInfoMatchWord;

  /// No description provided for @worldInfoMatchRegex.
  ///
  /// In en, this message translates to:
  /// **'Regex'**
  String get worldInfoMatchRegex;

  /// No description provided for @worldInfoPositionSystem.
  ///
  /// In en, this message translates to:
  /// **'System prompt'**
  String get worldInfoPositionSystem;

  /// No description provided for @worldInfoPositionBeforePreset.
  ///
  /// In en, this message translates to:
  /// **'Before character card'**
  String get worldInfoPositionBeforePreset;

  /// No description provided for @worldInfoPositionAfterPreset.
  ///
  /// In en, this message translates to:
  /// **'After character card'**
  String get worldInfoPositionAfterPreset;

  /// No description provided for @worldInfoPositionAtDepth.
  ///
  /// In en, this message translates to:
  /// **'At chat depth'**
  String get worldInfoPositionAtDepth;

  /// No description provided for @worldInfoSkipDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get worldInfoSkipDisabled;

  /// No description provided for @worldInfoSkipNoPrimaryKey.
  ///
  /// In en, this message translates to:
  /// **'Primary key not matched'**
  String get worldInfoSkipNoPrimaryKey;

  /// No description provided for @worldInfoSkipMissingSecondaryKey.
  ///
  /// In en, this message translates to:
  /// **'Secondary key not matched'**
  String get worldInfoSkipMissingSecondaryKey;

  /// No description provided for @worldInfoSkipCooldown.
  ///
  /// In en, this message translates to:
  /// **'Cooling down'**
  String get worldInfoSkipCooldown;

  /// No description provided for @worldInfoSkipProbability.
  ///
  /// In en, this message translates to:
  /// **'Probability check failed'**
  String get worldInfoSkipProbability;

  /// No description provided for @worldInfoSkipGroup.
  ///
  /// In en, this message translates to:
  /// **'Another entry in the group is active'**
  String get worldInfoSkipGroup;

  /// No description provided for @worldInfoSkipBudget.
  ///
  /// In en, this message translates to:
  /// **'Entry token budget exceeded'**
  String get worldInfoSkipBudget;

  /// No description provided for @worldInfoTestText.
  ///
  /// In en, this message translates to:
  /// **'Test text'**
  String get worldInfoTestText;

  /// No description provided for @worldInfoMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched entries'**
  String get worldInfoMatched;

  /// No description provided for @worldInfoUnmatched.
  ///
  /// In en, this message translates to:
  /// **'Inactive entries'**
  String get worldInfoUnmatched;

  /// No description provided for @worldInfoTokens.
  ///
  /// In en, this message translates to:
  /// **'Background {background} · Entries {entry} · Total {total} tokens'**
  String worldInfoTokens(int background, int entry, int total);

  /// No description provided for @worldInfoNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No entries matched'**
  String get worldInfoNoMatches;

  /// No description provided for @lumenflowInvalidArchive.
  ///
  /// In en, this message translates to:
  /// **'Invalid LumenFlow archive'**
  String get lumenflowInvalidArchive;

  /// No description provided for @lumenflowMissingCharacter.
  ///
  /// In en, this message translates to:
  /// **'LumenFlow archive is missing the character card file'**
  String get lumenflowMissingCharacter;

  /// No description provided for @lumenflowWorldInfoInvalid.
  ///
  /// In en, this message translates to:
  /// **'World info file is invalid or corrupt'**
  String get lumenflowWorldInfoInvalid;

  /// No description provided for @lumenflowAvatarInvalid.
  ///
  /// In en, this message translates to:
  /// **'Avatar image is invalid or corrupt'**
  String get lumenflowAvatarInvalid;

  /// No description provided for @lumenflowIllustrationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Illustration image is invalid or corrupt'**
  String get lumenflowIllustrationInvalid;

  /// No description provided for @lumenflowLegacyUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Legacy LumenFlow format is not supported'**
  String get lumenflowLegacyUnsupported;

  /// No description provided for @presetSectionWorldviewBackground.
  ///
  /// In en, this message translates to:
  /// **'Worldview & Background'**
  String get presetSectionWorldviewBackground;

  /// No description provided for @presetSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Traits'**
  String get presetSectionAppearance;

  /// No description provided for @presetSectionPersonality.
  ///
  /// In en, this message translates to:
  /// **'Personality & Logic'**
  String get presetSectionPersonality;

  /// No description provided for @presetSectionAddressing.
  ///
  /// In en, this message translates to:
  /// **'Addressing Rules'**
  String get presetSectionAddressing;

  /// No description provided for @presetSectionLinguistic.
  ///
  /// In en, this message translates to:
  /// **'Linguistic Style'**
  String get presetSectionLinguistic;

  /// No description provided for @presetSectionBehavior.
  ///
  /// In en, this message translates to:
  /// **'Behavior & Narrative'**
  String get presetSectionBehavior;

  /// No description provided for @presetSectionInteraction.
  ///
  /// In en, this message translates to:
  /// **'Interaction Strategy'**
  String get presetSectionInteraction;

  /// No description provided for @presetSectionInternalMonologue.
  ///
  /// In en, this message translates to:
  /// **'Internal Monologue'**
  String get presetSectionInternalMonologue;

  /// No description provided for @presetSectionEmotionalDepth.
  ///
  /// In en, this message translates to:
  /// **'Emotional Depth'**
  String get presetSectionEmotionalDepth;

  /// No description provided for @presetSectionKnowledgeFilter.
  ///
  /// In en, this message translates to:
  /// **'Knowledge Filter'**
  String get presetSectionKnowledgeFilter;

  /// No description provided for @presetSectionNegativeConstraints.
  ///
  /// In en, this message translates to:
  /// **'Negative Constraints'**
  String get presetSectionNegativeConstraints;

  /// No description provided for @presetSectionExampleDialogue.
  ///
  /// In en, this message translates to:
  /// **'Dialogue Examples'**
  String get presetSectionExampleDialogue;

  /// No description provided for @presetSectionUserProfile.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get presetSectionUserProfile;

  /// No description provided for @presetDetailNoWorldInfo.
  ///
  /// In en, this message translates to:
  /// **'No World Info configured for this character card.'**
  String get presetDetailNoWorldInfo;

  /// No description provided for @presetDetailNoIllustration.
  ///
  /// In en, this message translates to:
  /// **'No illustration'**
  String get presetDetailNoIllustration;

  /// No description provided for @presetDetailWorldInfoStats.
  ///
  /// In en, this message translates to:
  /// **'Entries {entries} · Scan depth {scanDepth} · Budget {budget} tokens'**
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget);

  /// No description provided for @providersAndModels.
  ///
  /// In en, this message translates to:
  /// **'Providers & Models'**
  String get providersAndModels;

  /// No description provided for @conversationAndMemory.
  ///
  /// In en, this message translates to:
  /// **'Chat & Memory'**
  String get conversationAndMemory;

  /// No description provided for @appearanceAndLanguage.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Language'**
  String get appearanceAndLanguage;

  /// No description provided for @notificationsDataAbout.
  ///
  /// In en, this message translates to:
  /// **'System & Data'**
  String get notificationsDataAbout;

  /// No description provided for @characters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get characters;

  /// No description provided for @mcpServers.
  ///
  /// In en, this message translates to:
  /// **'MCP Servers'**
  String get mcpServers;

  /// No description provided for @addMcpServer.
  ///
  /// In en, this message translates to:
  /// **'Add MCP Server'**
  String get addMcpServer;

  /// No description provided for @deleteMcpServer.
  ///
  /// In en, this message translates to:
  /// **'Delete MCP Server'**
  String get deleteMcpServer;

  /// No description provided for @mcpServerName.
  ///
  /// In en, this message translates to:
  /// **'Server Name'**
  String get mcpServerName;

  /// No description provided for @mcpServerUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get mcpServerUrl;

  /// No description provided for @mcpTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get mcpTestConnection;

  /// No description provided for @mcpConnectedToolsCount.
  ///
  /// In en, this message translates to:
  /// **'Connected, {count} tools found'**
  String mcpConnectedToolsCount(int count);

  /// No description provided for @mcpNoToolsReturned.
  ///
  /// In en, this message translates to:
  /// **'Connected, no tools returned'**
  String get mcpNoToolsReturned;

  /// No description provided for @mcpInvalidConfig.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name and valid URL'**
  String get mcpInvalidConfig;

  /// No description provided for @mcpHeadersTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Headers'**
  String get mcpHeadersTitle;

  /// No description provided for @addHeader.
  ///
  /// In en, this message translates to:
  /// **'Add Header'**
  String get addHeader;

  /// No description provided for @headerKeyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Key (e.g. Authorization)'**
  String get headerKeyPlaceholder;

  /// No description provided for @headerValuePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get headerValuePlaceholder;

  /// No description provided for @mcpPlatformSupported.
  ///
  /// In en, this message translates to:
  /// **'The active platform supports tool calling via HTTP / SSE MCP servers.'**
  String get mcpPlatformSupported;

  /// No description provided for @mcpPlatformUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The active platform does not support tool calling.'**
  String get mcpPlatformUnsupported;

  /// No description provided for @inspectorMemoryAndLore.
  ///
  /// In en, this message translates to:
  /// **'Memory & Lore'**
  String get inspectorMemoryAndLore;

  /// No description provided for @worldInfoTriggerTest.
  ///
  /// In en, this message translates to:
  /// **'Trigger Test'**
  String get worldInfoTriggerTest;

  /// No description provided for @startChat.
  ///
  /// In en, this message translates to:
  /// **'Start Chat'**
  String get startChat;

  /// No description provided for @editPreset.
  ///
  /// In en, this message translates to:
  /// **'Edit Preset'**
  String get editPreset;

  /// No description provided for @enablePlatform.
  ///
  /// In en, this message translates to:
  /// **'Set as Active Provider'**
  String get enablePlatform;

  /// No description provided for @availableModels.
  ///
  /// In en, this message translates to:
  /// **'Available Models'**
  String get availableModels;

  /// No description provided for @defaultModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Model'**
  String get defaultModelLabel;

  /// No description provided for @userProfileSummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profile, gender & birthday'**
  String get userProfileSummarySubtitle;

  /// No description provided for @pinnedConversations.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedConversations;

  /// No description provided for @recentConversations.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentConversations;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @presetOverview.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get presetOverview;

  /// No description provided for @worldInfoSkipStageLocked.
  ///
  /// In en, this message translates to:
  /// **'Stage locked'**
  String get worldInfoSkipStageLocked;

  /// No description provided for @worldInfoSkipMetricLocked.
  ///
  /// In en, this message translates to:
  /// **'Metric condition not met'**
  String get worldInfoSkipMetricLocked;

  /// No description provided for @presetIssueGrowthInvalid.
  ///
  /// In en, this message translates to:
  /// **'Growth config for \"{name}\" is invalid or corrupt; loaded as a standard card'**
  String presetIssueGrowthInvalid(String name);

  /// No description provided for @lumenflowGrowthInvalid.
  ///
  /// In en, this message translates to:
  /// **'Growth config file is invalid or corrupt and will be skipped'**
  String get lumenflowGrowthInvalid;

  /// No description provided for @lumenflowStageImagesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Some stage images are invalid or corrupt and will be skipped'**
  String get lumenflowStageImagesInvalid;

  /// No description provided for @growthBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get growthBadgeLabel;

  /// No description provided for @growthStageSummary.
  ///
  /// In en, this message translates to:
  /// **'Growth · {count} stages'**
  String growthStageSummary(int count);

  /// No description provided for @growthStageSummaryBranching.
  ///
  /// In en, this message translates to:
  /// **'Growth · {count} stages · Branching'**
  String growthStageSummaryBranching(int count);

  /// No description provided for @growthEndingBadge.
  ///
  /// In en, this message translates to:
  /// **'Ending'**
  String get growthEndingBadge;

  /// No description provided for @growthCustomNickname.
  ///
  /// In en, this message translates to:
  /// **'Special Nickname'**
  String get growthCustomNickname;

  /// No description provided for @growthMetricsSection.
  ///
  /// In en, this message translates to:
  /// **'Growth Metrics'**
  String get growthMetricsSection;

  /// No description provided for @growthMilestonesSection.
  ///
  /// In en, this message translates to:
  /// **'Growth Milestones'**
  String get growthMilestonesSection;

  /// No description provided for @growthMilestonesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No milestones reached yet; progress updates automatically during conversation.'**
  String get growthMilestonesEmpty;

  /// No description provided for @growthControlsSection.
  ///
  /// In en, this message translates to:
  /// **'Growth Controls'**
  String get growthControlsSection;

  /// No description provided for @growthSwitchStage.
  ///
  /// In en, this message translates to:
  /// **'Switch Stage'**
  String get growthSwitchStage;

  /// No description provided for @growthSwitchStageTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Stage'**
  String get growthSwitchStageTitle;

  /// No description provided for @growthLockAuto.
  ///
  /// In en, this message translates to:
  /// **'Lock Auto Growth'**
  String get growthLockAuto;

  /// No description provided for @growthLockAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Stay in the current stage and pause automatic transitions'**
  String get growthLockAutoDesc;

  /// No description provided for @growthResetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset Growth in This Chat'**
  String get growthResetAction;

  /// No description provided for @growthResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Growth Progress'**
  String get growthResetTitle;

  /// No description provided for @growthResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset stage, growth metrics, and milestones for this conversation? Messages will be preserved.'**
  String get growthResetConfirm;

  /// No description provided for @growthMemoryCompressionOffHint.
  ///
  /// In en, this message translates to:
  /// **'Automatic growth requires Memory Compression to be enabled. You can still switch stages manually.'**
  String get growthMemoryCompressionOffHint;

  /// No description provided for @growthStageChangedBanner.
  ///
  /// In en, this message translates to:
  /// **'Stage Transition · Entered \"{stage}\"'**
  String growthStageChangedBanner(String stage);

  /// No description provided for @growthStageChangedBannerWithTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} · Entered \"{stage}\"'**
  String growthStageChangedBannerWithTitle(String title, String stage);

  /// No description provided for @growthSpoilerToggle.
  ///
  /// In en, this message translates to:
  /// **'Show Full Growth & Hidden Lore'**
  String get growthSpoilerToggle;

  /// No description provided for @growthStagesOverview.
  ///
  /// In en, this message translates to:
  /// **'Growth Stages'**
  String get growthStagesOverview;

  /// No description provided for @growthHiddenLoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count} hidden entries waiting to be unlocked in this chat'**
  String growthHiddenLoreCount(int count);

  /// No description provided for @growthUnlockedProgress.
  ///
  /// In en, this message translates to:
  /// **'Unlocked {unlocked} / {total}'**
  String growthUnlockedProgress(int unlocked, int total);

  /// No description provided for @growthSimulatorStage.
  ///
  /// In en, this message translates to:
  /// **'Simulate Stage'**
  String get growthSimulatorStage;

  /// No description provided for @growthPlaythroughNote.
  ///
  /// In en, this message translates to:
  /// **'Growth progress is stored per conversation; new conversations start from the initial stage.'**
  String get growthPlaythroughNote;

  /// No description provided for @growthManualSwitchReason.
  ///
  /// In en, this message translates to:
  /// **'Manual stage switch'**
  String get growthManualSwitchReason;

  /// No description provided for @growthLockedBadge.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get growthLockedBadge;

  /// No description provided for @builtinWebSearch.
  ///
  /// In en, this message translates to:
  /// **'Web Search & Fetch'**
  String get builtinWebSearch;

  /// No description provided for @builtinWebSearchDesc.
  ///
  /// In en, this message translates to:
  /// **'Search the web using configured search engines and extract clean webpage content'**
  String get builtinWebSearchDesc;

  /// No description provided for @studioCreateCharacterCard.
  ///
  /// In en, this message translates to:
  /// **'New Character Card'**
  String get studioCreateCharacterCard;

  /// No description provided for @studioImportCharacterCard.
  ///
  /// In en, this message translates to:
  /// **'Import Character Card (.lumenflow / XML / TXT)'**
  String get studioImportCharacterCard;

  /// No description provided for @studioTitleNew.
  ///
  /// In en, this message translates to:
  /// **'Character Studio'**
  String get studioTitleNew;

  /// No description provided for @studioTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Character Card'**
  String get studioTitleEdit;

  /// No description provided for @studioDraftsButton.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get studioDraftsButton;

  /// No description provided for @studioTabCharacter.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get studioTabCharacter;

  /// No description provided for @studioTabWorldInfo.
  ///
  /// In en, this message translates to:
  /// **'Lore'**
  String get studioTabWorldInfo;

  /// No description provided for @studioTabGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get studioTabGrowth;

  /// No description provided for @studioTabMeta.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get studioTabMeta;

  /// No description provided for @studioTabPreview.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get studioTabPreview;

  /// No description provided for @studioEmptyContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty Content'**
  String get studioEmptyContentTitle;

  /// No description provided for @studioEmptyContentMessage.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the character fields or raw prompt text first.'**
  String get studioEmptyContentMessage;

  /// No description provided for @studioExportInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot Export .lumenflow'**
  String get studioExportInvalidTitle;

  /// No description provided for @studioExportInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Please write a valid <system_instruction> XML character card first.'**
  String get studioExportInvalidMessage;

  /// No description provided for @studioExportFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Failed'**
  String get studioExportFailedTitle;

  /// No description provided for @studioUnnamedCharacter.
  ///
  /// In en, this message translates to:
  /// **'Unnamed Character'**
  String get studioUnnamedCharacter;

  /// No description provided for @studioDraftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Drafts ({count})'**
  String studioDraftsTitle(Object count);

  /// No description provided for @studioNewBlankCard.
  ///
  /// In en, this message translates to:
  /// **'New Blank Card'**
  String get studioNewBlankCard;

  /// No description provided for @studioNoDrafts.
  ///
  /// In en, this message translates to:
  /// **'No saved drafts yet. Drafts are saved automatically while editing.'**
  String get studioNoDrafts;

  /// No description provided for @studioCurrentDraftSuffix.
  ///
  /// In en, this message translates to:
  /// **' (Current)'**
  String get studioCurrentDraftSuffix;

  /// No description provided for @studioDraftUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {month}/{day} {time}'**
  String studioDraftUpdatedAt(Object day, Object month, Object time);

  /// No description provided for @studioEditModeSection.
  ///
  /// In en, this message translates to:
  /// **'Edit Mode'**
  String get studioEditModeSection;

  /// No description provided for @studioEditModeFooter.
  ///
  /// In en, this message translates to:
  /// **'Structured form generates standard <system_instruction> XML automatically; switch to Raw mode to paste or fine-tune XML / TXT.'**
  String get studioEditModeFooter;

  /// No description provided for @studioModeStructured.
  ///
  /// In en, this message translates to:
  /// **'Structured Form'**
  String get studioModeStructured;

  /// No description provided for @studioModeRaw.
  ///
  /// In en, this message translates to:
  /// **'Raw XML / TXT'**
  String get studioModeRaw;

  /// No description provided for @studioRawSourceSection.
  ///
  /// In en, this message translates to:
  /// **'Raw Prompt Source'**
  String get studioRawSourceSection;

  /// No description provided for @studioRawSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'XML / TXT Body'**
  String get studioRawSourceLabel;

  /// No description provided for @studioMetaCoreSection.
  ///
  /// In en, this message translates to:
  /// **'Core Identity (Meta)'**
  String get studioMetaCoreSection;

  /// No description provided for @studioRoleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Character Name'**
  String get studioRoleNameLabel;

  /// No description provided for @studioRoleNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lu Yao'**
  String get studioRoleNamePlaceholder;

  /// No description provided for @studioRoleNameEnLabel.
  ///
  /// In en, this message translates to:
  /// **'English Name / Alias (Optional)'**
  String get studioRoleNameEnLabel;

  /// No description provided for @studioRoleNameEnPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Aria'**
  String get studioRoleNameEnPlaceholder;

  /// No description provided for @studioIdentityLabel.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get studioIdentityLabel;

  /// No description provided for @studioIdentityPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Brief role, occupation, or relationship to the user'**
  String get studioIdentityPlaceholder;

  /// No description provided for @studioPhilosophyLabel.
  ///
  /// In en, this message translates to:
  /// **'Core Philosophy'**
  String get studioPhilosophyLabel;

  /// No description provided for @studioPhilosophyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Core beliefs, principles, or inner drive'**
  String get studioPhilosophyPlaceholder;

  /// No description provided for @studioAppearancePersonalitySection.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Personality'**
  String get studioAppearancePersonalitySection;

  /// No description provided for @studioAppearanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance (<appearance_traits>)'**
  String get studioAppearanceLabel;

  /// No description provided for @studioAppearancePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Hair, eyes, attire, demeanor, and visual details'**
  String get studioAppearancePlaceholder;

  /// No description provided for @studioPersonalityLabel.
  ///
  /// In en, this message translates to:
  /// **'Personality Logic (<personality_logic>)'**
  String get studioPersonalityLabel;

  /// No description provided for @studioPersonalityPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Core traits, contrasts, emotional triggers, motivations'**
  String get studioPersonalityPlaceholder;

  /// No description provided for @studioSpeechInteractionSection.
  ///
  /// In en, this message translates to:
  /// **'Speech & Interaction'**
  String get studioSpeechInteractionSection;

  /// No description provided for @studioAddressingLabel.
  ///
  /// In en, this message translates to:
  /// **'Addressing (<addressing_protocol>)'**
  String get studioAddressingLabel;

  /// No description provided for @studioAddressingPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Self-reference and how they address the user'**
  String get studioAddressingPlaceholder;

  /// No description provided for @studioLinguisticLabel.
  ///
  /// In en, this message translates to:
  /// **'Linguistic Style (<linguistic_style>)'**
  String get studioLinguisticLabel;

  /// No description provided for @studioLinguisticPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Catchphrases, rhythm, vocabulary, punctuation habits'**
  String get studioLinguisticPlaceholder;

  /// No description provided for @studioBehaviorLabel.
  ///
  /// In en, this message translates to:
  /// **'Behavior & Narrative (<behavior_narrative_rules>)'**
  String get studioBehaviorLabel;

  /// No description provided for @studioBehaviorPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Action description style, POV, pacing habits'**
  String get studioBehaviorPlaceholder;

  /// No description provided for @studioInteractionLabel.
  ///
  /// In en, this message translates to:
  /// **'Interaction Strategy (<interaction_strategy>)'**
  String get studioInteractionLabel;

  /// No description provided for @studioInteractionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'How they respond to questions, comfort, or advance dialogue'**
  String get studioInteractionPlaceholder;

  /// No description provided for @studioAdvancedSection.
  ///
  /// In en, this message translates to:
  /// **'Advanced Mind & Constraints (Optional)'**
  String get studioAdvancedSection;

  /// No description provided for @studioAdvancedCollapse.
  ///
  /// In en, this message translates to:
  /// **'Hide Advanced Tags'**
  String get studioAdvancedCollapse;

  /// No description provided for @studioAdvancedExpand.
  ///
  /// In en, this message translates to:
  /// **'Show Internal Monologue / Emotional Depth / Knowledge / Constraints'**
  String get studioAdvancedExpand;

  /// No description provided for @studioInternalMonologueLabel.
  ///
  /// In en, this message translates to:
  /// **'Internal Monologue (<internal_monologue>)'**
  String get studioInternalMonologueLabel;

  /// No description provided for @studioInternalMonologuePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Optional: how inner thoughts are shown'**
  String get studioInternalMonologuePlaceholder;

  /// No description provided for @studioEmotionalDepthLabel.
  ///
  /// In en, this message translates to:
  /// **'Emotional Depth (<emotional_depth>)'**
  String get studioEmotionalDepthLabel;

  /// No description provided for @studioEmotionalDepthPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Optional: emotional layers and vulnerability'**
  String get studioEmotionalDepthPlaceholder;

  /// No description provided for @studioKnowledgeFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Knowledge Filter (<knowledge_filter>)'**
  String get studioKnowledgeFilterLabel;

  /// No description provided for @studioKnowledgeFilterPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Optional: what the character knows and does not know'**
  String get studioKnowledgeFilterPlaceholder;

  /// No description provided for @studioNegativeConstraintsLabel.
  ///
  /// In en, this message translates to:
  /// **'Negative Constraints (<negative_constraints>)'**
  String get studioNegativeConstraintsLabel;

  /// No description provided for @studioNegativeConstraintsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Optional: forbidden OOC behaviors, never speak for the user, etc.'**
  String get studioNegativeConstraintsPlaceholder;

  /// No description provided for @studioExampleSection.
  ///
  /// In en, this message translates to:
  /// **'Example Dialogue'**
  String get studioExampleSection;

  /// No description provided for @studioExampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Example Dialogue (<example_dialogue>)'**
  String get studioExampleLabel;

  /// No description provided for @studioExamplePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Provide 1-3 sample exchanges to anchor tone and style'**
  String get studioExamplePlaceholder;

  /// No description provided for @studioMetaProfileSection.
  ///
  /// In en, this message translates to:
  /// **'Card Metadata'**
  String get studioMetaProfileSection;

  /// No description provided for @studioVisualAssetsSection.
  ///
  /// In en, this message translates to:
  /// **'Avatar & Illustration'**
  String get studioVisualAssetsSection;

  /// No description provided for @studioVisualAssetsFooter.
  ///
  /// In en, this message translates to:
  /// **'Supports PNG / JPG / WebP. Images are automatically normalized (1:1 for avatar, portrait transparent PNG for illustration).'**
  String get studioVisualAssetsFooter;

  /// No description provided for @studioAvatarTitle.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get studioAvatarTitle;

  /// No description provided for @studioIllustrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Illustration'**
  String get studioIllustrationTitle;

  /// No description provided for @studioAssetSet.
  ///
  /// In en, this message translates to:
  /// **'Configured'**
  String get studioAssetSet;

  /// No description provided for @studioAssetUnset.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get studioAssetUnset;

  /// No description provided for @studioPickImage.
  ///
  /// In en, this message translates to:
  /// **'Choose Image'**
  String get studioPickImage;

  /// No description provided for @studioReplaceImage.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get studioReplaceImage;

  /// No description provided for @studioWorldInfoSwitchSection.
  ///
  /// In en, this message translates to:
  /// **'World Info'**
  String get studioWorldInfoSwitchSection;

  /// No description provided for @studioWorldInfoSwitchFooter.
  ///
  /// In en, this message translates to:
  /// **'Includes world_info.json with the card to inject lore dynamically by keywords.'**
  String get studioWorldInfoSwitchFooter;

  /// No description provided for @studioWorldInfoEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable World Info'**
  String get studioWorldInfoEnable;

  /// No description provided for @studioWorldInfoGlobalSection.
  ///
  /// In en, this message translates to:
  /// **'Global Background & Budget'**
  String get studioWorldInfoGlobalSection;

  /// No description provided for @studioWorldInfoBgLabel.
  ///
  /// In en, this message translates to:
  /// **'World Background (Always Injected)'**
  String get studioWorldInfoBgLabel;

  /// No description provided for @studioWorldInfoBgPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Setting tone, era, core world rules, etc.'**
  String get studioWorldInfoBgPlaceholder;

  /// No description provided for @studioWorldInfoScanDepth.
  ///
  /// In en, this message translates to:
  /// **'Scan Depth'**
  String get studioWorldInfoScanDepth;

  /// No description provided for @studioWorldInfoBudget.
  ///
  /// In en, this message translates to:
  /// **'Token Budget'**
  String get studioWorldInfoBudget;

  /// No description provided for @studioWorldInfoMinAct.
  ///
  /// In en, this message translates to:
  /// **'Min Active'**
  String get studioWorldInfoMinAct;

  /// No description provided for @studioWorldInfoRecDepth.
  ///
  /// In en, this message translates to:
  /// **'Recursion'**
  String get studioWorldInfoRecDepth;

  /// No description provided for @studioWorldInfoEntriesSection.
  ///
  /// In en, this message translates to:
  /// **'World Info Entries ({count})'**
  String studioWorldInfoEntriesSection(Object count);

  /// No description provided for @studioWorldInfoSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search title, keywords, or content...'**
  String get studioWorldInfoSearchPlaceholder;

  /// No description provided for @studioWorldInfoAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add Entry'**
  String get studioWorldInfoAddEntry;

  /// No description provided for @studioWorldInfoEmptyEntries.
  ///
  /// In en, this message translates to:
  /// **'No World Info entries yet. Tap Add Entry to create one.'**
  String get studioWorldInfoEmptyEntries;

  /// No description provided for @studioWorldInfoNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching entries.'**
  String get studioWorldInfoNoMatch;

  /// No description provided for @studioWorldInfoEntrySummary.
  ///
  /// In en, this message translates to:
  /// **'Keys: {keys} · Priority {priority}'**
  String studioWorldInfoEntrySummary(Object keys, Object priority);

  /// No description provided for @studioWorldInfoTestSection.
  ///
  /// In en, this message translates to:
  /// **'Activation Test'**
  String get studioWorldInfoTestSection;

  /// No description provided for @studioWorldInfoTestPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter sample chat text to test matched entries...'**
  String get studioWorldInfoTestPlaceholder;

  /// No description provided for @studioWorldInfoTestRun.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get studioWorldInfoTestRun;

  /// No description provided for @studioWorldInfoTestResult.
  ///
  /// In en, this message translates to:
  /// **'Matched {count} entries · ~{tokens} tokens'**
  String studioWorldInfoTestResult(Object count, Object tokens);

  /// No description provided for @studioWiEntryNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New World Info Entry'**
  String get studioWiEntryNewTitle;

  /// No description provided for @studioWiEntryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit World Info Entry'**
  String get studioWiEntryEditTitle;

  /// No description provided for @studioWiEntryInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot Save Entry'**
  String get studioWiEntryInvalidTitle;

  /// No description provided for @studioWiEntryInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least 1 trigger keyword and entry content.'**
  String get studioWiEntryInvalidMessage;

  /// No description provided for @studioWiEntryTriggerSection.
  ///
  /// In en, this message translates to:
  /// **'Triggers & Content'**
  String get studioWiEntryTriggerSection;

  /// No description provided for @studioWiEntryEnable.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get studioWiEntryEnable;

  /// No description provided for @studioWiEntryTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get studioWiEntryTitleLabel;

  /// No description provided for @studioWiEntryTitlePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Starport Laws'**
  String get studioWiEntryTitlePlaceholder;

  /// No description provided for @studioWiEntryKeysLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Keys (comma or newline separated)'**
  String get studioWiEntryKeysLabel;

  /// No description provided for @studioWiEntryKeysPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'starport, harbor, pass'**
  String get studioWiEntryKeysPlaceholder;

  /// No description provided for @studioWiEntrySecKeysLabel.
  ///
  /// In en, this message translates to:
  /// **'Secondary Keys (optional, must match with primary)'**
  String get studioWiEntrySecKeysLabel;

  /// No description provided for @studioWiEntrySecKeysPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to require primary keys only'**
  String get studioWiEntrySecKeysPlaceholder;

  /// No description provided for @studioWiEntryContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get studioWiEntryContentLabel;

  /// No description provided for @studioWiEntryContentPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Lore injected when keywords match'**
  String get studioWiEntryContentPlaceholder;

  /// No description provided for @studioWiEntryMatchSection.
  ///
  /// In en, this message translates to:
  /// **'Matching & Position'**
  String get studioWiEntryMatchSection;

  /// No description provided for @studioWiEntryCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get studioWiEntryCategory;

  /// No description provided for @studioWiEntryMatchMode.
  ///
  /// In en, this message translates to:
  /// **'Match Mode'**
  String get studioWiEntryMatchMode;

  /// No description provided for @studioWiMatchSubstring.
  ///
  /// In en, this message translates to:
  /// **'Substring'**
  String get studioWiMatchSubstring;

  /// No description provided for @studioWiMatchWord.
  ///
  /// In en, this message translates to:
  /// **'Whole Word'**
  String get studioWiMatchWord;

  /// No description provided for @studioWiMatchRegex.
  ///
  /// In en, this message translates to:
  /// **'Regex'**
  String get studioWiMatchRegex;

  /// No description provided for @studioWiEntryPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get studioWiEntryPosition;

  /// No description provided for @studioWiPosBeforePreset.
  ///
  /// In en, this message translates to:
  /// **'Before Card'**
  String get studioWiPosBeforePreset;

  /// No description provided for @studioWiPosAfterPreset.
  ///
  /// In en, this message translates to:
  /// **'After Card'**
  String get studioWiPosAfterPreset;

  /// No description provided for @studioWiPosAtDepth.
  ///
  /// In en, this message translates to:
  /// **'At Depth'**
  String get studioWiPosAtDepth;

  /// No description provided for @studioWiEntryCaseSensitive.
  ///
  /// In en, this message translates to:
  /// **'Case Sensitive'**
  String get studioWiEntryCaseSensitive;

  /// No description provided for @studioWiEntryRecursive.
  ///
  /// In en, this message translates to:
  /// **'Allow Recursive Triggers'**
  String get studioWiEntryRecursive;

  /// No description provided for @studioWiEntryAdvancedSection.
  ///
  /// In en, this message translates to:
  /// **'Advanced Scheduling'**
  String get studioWiEntryAdvancedSection;

  /// No description provided for @studioWiEntryPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority (higher runs first)'**
  String get studioWiEntryPriority;

  /// No description provided for @studioWiEntryDepth.
  ///
  /// In en, this message translates to:
  /// **'Depth (messages from latest)'**
  String get studioWiEntryDepth;

  /// No description provided for @studioWiEntryGroup.
  ///
  /// In en, this message translates to:
  /// **'Inclusion Group (max 1 active per group)'**
  String get studioWiEntryGroup;

  /// No description provided for @studioWiEntryGroupPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get studioWiEntryGroupPlaceholder;

  /// No description provided for @studioWiEntryProbability.
  ///
  /// In en, this message translates to:
  /// **'Probability (0-100)'**
  String get studioWiEntryProbability;

  /// No description provided for @studioWiEntrySticky.
  ///
  /// In en, this message translates to:
  /// **'Sticky Turns'**
  String get studioWiEntrySticky;

  /// No description provided for @studioWiEntryCooldown.
  ///
  /// In en, this message translates to:
  /// **'Cooldown Turns'**
  String get studioWiEntryCooldown;

  /// No description provided for @studioWiCatCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get studioWiCatCharacter;

  /// No description provided for @studioWiCatLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get studioWiCatLocation;

  /// No description provided for @studioWiCatItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get studioWiCatItem;

  /// No description provided for @studioWiCatRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get studioWiCatRule;

  /// No description provided for @studioWiCatEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get studioWiCatEvent;

  /// No description provided for @studioWiCatLore.
  ///
  /// In en, this message translates to:
  /// **'Lore'**
  String get studioWiCatLore;

  /// No description provided for @studioWiCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get studioWiCatOther;

  /// No description provided for @studioGrowthSwitchSection.
  ///
  /// In en, this message translates to:
  /// **'Character Growth'**
  String get studioGrowthSwitchSection;

  /// No description provided for @studioGrowthSwitchFooter.
  ///
  /// In en, this message translates to:
  /// **'Includes growth.json to track intimacy, custom metrics, and relationship stages per conversation.'**
  String get studioGrowthSwitchFooter;

  /// No description provided for @studioGrowthEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable Growth System'**
  String get studioGrowthEnable;

  /// No description provided for @studioGrowthIntimacySection.
  ///
  /// In en, this message translates to:
  /// **'Built-in Intimacy Axis'**
  String get studioGrowthIntimacySection;

  /// No description provided for @studioGrowthIntimacyLabel.
  ///
  /// In en, this message translates to:
  /// **'Display Label (defaults to Intimacy)'**
  String get studioGrowthIntimacyLabel;

  /// No description provided for @studioGrowthIntimacyLabelPh.
  ///
  /// In en, this message translates to:
  /// **'e.g. Trust / Bond'**
  String get studioGrowthIntimacyLabelPh;

  /// No description provided for @studioGrowthIntimacyDesc.
  ///
  /// In en, this message translates to:
  /// **'Semantic Guide (for model)'**
  String get studioGrowthIntimacyDesc;

  /// No description provided for @studioGrowthIntimacyDescPh.
  ///
  /// In en, this message translates to:
  /// **'e.g. Familiarity and trust, not necessarily romance'**
  String get studioGrowthIntimacyDescPh;

  /// No description provided for @studioGrowthInitVal.
  ///
  /// In en, this message translates to:
  /// **'Initial (0-100)'**
  String get studioGrowthInitVal;

  /// No description provided for @studioGrowthMaxGain.
  ///
  /// In en, this message translates to:
  /// **'Max +/turn'**
  String get studioGrowthMaxGain;

  /// No description provided for @studioGrowthMaxLoss.
  ///
  /// In en, this message translates to:
  /// **'Max -/turn'**
  String get studioGrowthMaxLoss;

  /// No description provided for @studioGrowthMetricsSection.
  ///
  /// In en, this message translates to:
  /// **'Custom Metrics ({count}/{max})'**
  String studioGrowthMetricsSection(Object count, Object max);

  /// No description provided for @studioGrowthAddMetric.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Metric'**
  String get studioGrowthAddMetric;

  /// No description provided for @studioGrowthStagesSection.
  ///
  /// In en, this message translates to:
  /// **'Growth Stages ({count}/{max})'**
  String studioGrowthStagesSection(Object count, Object max);

  /// No description provided for @studioGrowthAddStage.
  ///
  /// In en, this message translates to:
  /// **'Add Stage'**
  String get studioGrowthAddStage;

  /// No description provided for @studioGrowthMetricSummary.
  ///
  /// In en, this message translates to:
  /// **'Range {min}~{max} · Init {initial}{hidden}'**
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min);

  /// No description provided for @studioGrowthMetricHiddenTag.
  ///
  /// In en, this message translates to:
  /// **' · Hidden'**
  String get studioGrowthMetricHiddenTag;

  /// No description provided for @studioGrowthStageInitialTag.
  ///
  /// In en, this message translates to:
  /// **'Initial'**
  String get studioGrowthStageInitialTag;

  /// No description provided for @studioGrowthStageEndingTag.
  ///
  /// In en, this message translates to:
  /// **'Ending'**
  String get studioGrowthStageEndingTag;

  /// No description provided for @studioGrowthStageSummary.
  ///
  /// In en, this message translates to:
  /// **'ID: {id} · {transitions} transitions{avatar}{illustration}'**
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions);

  /// No description provided for @studioGrowthStageAvatarTag.
  ///
  /// In en, this message translates to:
  /// **' · Avatar'**
  String get studioGrowthStageAvatarTag;

  /// No description provided for @studioGrowthStageIllustrationTag.
  ///
  /// In en, this message translates to:
  /// **' · Illustration'**
  String get studioGrowthStageIllustrationTag;

  /// No description provided for @studioGrowthMetricNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Metric'**
  String get studioGrowthMetricNewTitle;

  /// No description provided for @studioGrowthMetricEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Metric'**
  String get studioGrowthMetricEditTitle;

  /// No description provided for @studioGrowthMetricInvalid.
  ///
  /// In en, this message translates to:
  /// **'ID must start with a lowercase letter (a-z, 0-9, _ only, not intimacy) and have a display name.'**
  String get studioGrowthMetricInvalid;

  /// No description provided for @studioGrowthMetricDefSection.
  ///
  /// In en, this message translates to:
  /// **'Metric Definition'**
  String get studioGrowthMetricDefSection;

  /// No description provided for @studioGrowthMetricIdLabel.
  ///
  /// In en, this message translates to:
  /// **'ID (lowercase)'**
  String get studioGrowthMetricIdLabel;

  /// No description provided for @studioGrowthMetricNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get studioGrowthMetricNameLabel;

  /// No description provided for @studioGrowthMetricNamePh.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get studioGrowthMetricNamePh;

  /// No description provided for @studioGrowthMetricDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get studioGrowthMetricDescLabel;

  /// No description provided for @studioGrowthMetricDescPh.
  ///
  /// In en, this message translates to:
  /// **'Level of trust toward the user'**
  String get studioGrowthMetricDescPh;

  /// No description provided for @studioGrowthMetricMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get studioGrowthMetricMinLabel;

  /// No description provided for @studioGrowthMetricMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get studioGrowthMetricMaxLabel;

  /// No description provided for @studioGrowthMetricInitLabel.
  ///
  /// In en, this message translates to:
  /// **'Initial'**
  String get studioGrowthMetricInitLabel;

  /// No description provided for @studioGrowthMetricHideSwitch.
  ///
  /// In en, this message translates to:
  /// **'Hide Value from User'**
  String get studioGrowthMetricHideSwitch;

  /// No description provided for @studioGrowthStageNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Stage'**
  String get studioGrowthStageNewTitle;

  /// No description provided for @studioGrowthStageEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Stage'**
  String get studioGrowthStageEditTitle;

  /// No description provided for @studioGrowthStageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Stage ID must start with a lowercase letter (a-z, 0-9, _ only) and have a stage name.'**
  String get studioGrowthStageInvalid;

  /// No description provided for @studioGrowthStageBasicSection.
  ///
  /// In en, this message translates to:
  /// **'Stage Info'**
  String get studioGrowthStageBasicSection;

  /// No description provided for @studioGrowthStageIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage ID (lowercase)'**
  String get studioGrowthStageIdLabel;

  /// No description provided for @studioGrowthStageNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage Name'**
  String get studioGrowthStageNameLabel;

  /// No description provided for @studioGrowthStageNamePh.
  ///
  /// In en, this message translates to:
  /// **'First Meeting'**
  String get studioGrowthStageNamePh;

  /// No description provided for @studioGrowthStageSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get studioGrowthStageSummaryLabel;

  /// No description provided for @studioGrowthStageSummaryPh.
  ///
  /// In en, this message translates to:
  /// **'Describe the relationship state in this stage'**
  String get studioGrowthStageSummaryPh;

  /// No description provided for @studioGrowthStageOverlayLabel.
  ///
  /// In en, this message translates to:
  /// **'Prompt Overlay'**
  String get studioGrowthStageOverlayLabel;

  /// No description provided for @studioGrowthStageOverlayPh.
  ///
  /// In en, this message translates to:
  /// **'Behavior guidance injected while in this stage'**
  String get studioGrowthStageOverlayPh;

  /// No description provided for @studioGrowthStageSetInitial.
  ///
  /// In en, this message translates to:
  /// **'Set as Initial Stage'**
  String get studioGrowthStageSetInitial;

  /// No description provided for @studioGrowthStageSetEnding.
  ///
  /// In en, this message translates to:
  /// **'Set as Ending Stage'**
  String get studioGrowthStageSetEnding;

  /// No description provided for @studioGrowthStageAssetsSection.
  ///
  /// In en, this message translates to:
  /// **'Stage-Specific Assets (Optional)'**
  String get studioGrowthStageAssetsSection;

  /// No description provided for @studioGrowthStagePickAvatar.
  ///
  /// In en, this message translates to:
  /// **'Stage Avatar'**
  String get studioGrowthStagePickAvatar;

  /// No description provided for @studioGrowthStageChangeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change Avatar'**
  String get studioGrowthStageChangeAvatar;

  /// No description provided for @studioGrowthStagePickIllustration.
  ///
  /// In en, this message translates to:
  /// **'Stage Illustration'**
  String get studioGrowthStagePickIllustration;

  /// No description provided for @studioGrowthStageChangeIllustration.
  ///
  /// In en, this message translates to:
  /// **'Change Illustration'**
  String get studioGrowthStageChangeIllustration;

  /// No description provided for @studioGrowthStageTransitionsSection.
  ///
  /// In en, this message translates to:
  /// **'Transitions ({count})'**
  String studioGrowthStageTransitionsSection(Object count);

  /// No description provided for @studioGrowthStageTransitionDefault.
  ///
  /// In en, this message translates to:
  /// **'Metric condition'**
  String get studioGrowthStageTransitionDefault;

  /// No description provided for @studioGrowthStageAddTransition.
  ///
  /// In en, this message translates to:
  /// **'Add Transition'**
  String get studioGrowthStageAddTransition;

  /// No description provided for @studioGrowthDefaultStageName.
  ///
  /// In en, this message translates to:
  /// **'First Meeting'**
  String get studioGrowthDefaultStageName;

  /// No description provided for @studioGrowthDefaultStageSummary.
  ///
  /// In en, this message translates to:
  /// **'Initial encounter and first impressions.'**
  String get studioGrowthDefaultStageSummary;

  /// No description provided for @studioInvalidFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Format'**
  String get studioInvalidFormatTitle;

  /// No description provided for @studioPreviewOverviewSection.
  ///
  /// In en, this message translates to:
  /// **'Card Overview'**
  String get studioPreviewOverviewSection;

  /// No description provided for @studioAnonymousAuthor.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get studioAnonymousAuthor;

  /// No description provided for @studioPreviewStatsSection.
  ///
  /// In en, this message translates to:
  /// **'Size & Modules'**
  String get studioPreviewStatsSection;

  /// No description provided for @studioPreviewStatsNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get studioPreviewStatsNotEnabled;

  /// No description provided for @studioPreviewStatsWorldInfo.
  ///
  /// In en, this message translates to:
  /// **'{count} entries (~{tokens} tokens)'**
  String studioPreviewStatsWorldInfo(Object count, Object tokens);

  /// No description provided for @studioPreviewStatsGrowth.
  ///
  /// In en, this message translates to:
  /// **'{stages} stages · {metrics} metrics (~{tokens} tokens)'**
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens);

  /// No description provided for @studioPreviewVisualAssets.
  ///
  /// In en, this message translates to:
  /// **'Visual Assets'**
  String get studioPreviewVisualAssets;

  /// No description provided for @studioPreviewHasAvatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get studioPreviewHasAvatar;

  /// No description provided for @studioPreviewNoAvatar.
  ///
  /// In en, this message translates to:
  /// **'No Avatar'**
  String get studioPreviewNoAvatar;

  /// No description provided for @studioPreviewHasIllustration.
  ///
  /// In en, this message translates to:
  /// **'Illustration'**
  String get studioPreviewHasIllustration;

  /// No description provided for @studioPreviewNoIllustration.
  ///
  /// In en, this message translates to:
  /// **'No Illustration'**
  String get studioPreviewNoIllustration;

  /// No description provided for @studioPreviewSaveSection.
  ///
  /// In en, this message translates to:
  /// **'Save & Export'**
  String get studioPreviewSaveSection;

  /// No description provided for @studioPreviewSaveUpdate.
  ///
  /// In en, this message translates to:
  /// **'Save Changes to Library'**
  String get studioPreviewSaveUpdate;

  /// No description provided for @studioPreviewSaveCreate.
  ///
  /// In en, this message translates to:
  /// **'Save to Library'**
  String get studioPreviewSaveCreate;

  /// No description provided for @studioPreviewExportArchive.
  ///
  /// In en, this message translates to:
  /// **'Export .lumenflow Archive'**
  String get studioPreviewExportArchive;

  /// No description provided for @studioPreviewSourceSection.
  ///
  /// In en, this message translates to:
  /// **'Source Preview'**
  String get studioPreviewSourceSection;

  /// No description provided for @studioPreviewSourceCollapse.
  ///
  /// In en, this message translates to:
  /// **'Hide Source'**
  String get studioPreviewSourceCollapse;

  /// No description provided for @studioPreviewSourceExpand.
  ///
  /// In en, this message translates to:
  /// **'Show Generated Card Source'**
  String get studioPreviewSourceExpand;

  /// No description provided for @studioWorldInfoNameLabel.
  ///
  /// In en, this message translates to:
  /// **'World Info Name'**
  String get studioWorldInfoNameLabel;

  /// No description provided for @studioWorldInfoNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Starport Chronicles'**
  String get studioWorldInfoNamePlaceholder;

  /// No description provided for @studioWorldInfoDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get studioWorldInfoDescLabel;

  /// No description provided for @studioWorldInfoDescPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Brief summary of this lorebook'**
  String get studioWorldInfoDescPlaceholder;

  /// No description provided for @studioWorldInfoImportJson.
  ///
  /// In en, this message translates to:
  /// **'Import JSON'**
  String get studioWorldInfoImportJson;

  /// No description provided for @studioWorldInfoExportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get studioWorldInfoExportJson;

  /// No description provided for @studioWorldInfoEnableAll.
  ///
  /// In en, this message translates to:
  /// **'Enable All'**
  String get studioWorldInfoEnableAll;

  /// No description provided for @studioWorldInfoDisableAll.
  ///
  /// In en, this message translates to:
  /// **'Disable All'**
  String get studioWorldInfoDisableAll;

  /// No description provided for @studioWorldInfoFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studioWorldInfoFilterAll;

  /// No description provided for @studioWorldInfoDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get studioWorldInfoDuplicate;

  /// No description provided for @studioWorldInfoTestTokensDetail.
  ///
  /// In en, this message translates to:
  /// **'Background {bg} + Entries {entry} = Total {total} tokens'**
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total);

  /// No description provided for @studioWorldInfoTestSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped {count} ({reasons})'**
  String studioWorldInfoTestSkipped(Object count, Object reasons);

  /// No description provided for @studioWiEntryTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags (comma separated, optional)'**
  String get studioWiEntryTagsLabel;

  /// No description provided for @studioWiEntryTagsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'core, faction, city'**
  String get studioWiEntryTagsPlaceholder;

  /// No description provided for @studioWiEntryRegexInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid regular expression in keywords.'**
  String get studioWiEntryRegexInvalid;

  /// No description provided for @studioWiUnlockSection.
  ///
  /// In en, this message translates to:
  /// **'Growth Unlock Gate (Optional)'**
  String get studioWiUnlockSection;

  /// No description provided for @studioWiUnlockStagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Allowed Stage IDs (comma separated)'**
  String get studioWiUnlockStagesLabel;

  /// No description provided for @studioWiUnlockStagesPh.
  ///
  /// In en, this message translates to:
  /// **'e.g. stage_2, stage_3'**
  String get studioWiUnlockStagesPh;

  /// No description provided for @studioWiUnlockMinIntimacy.
  ///
  /// In en, this message translates to:
  /// **'Min Intimacy'**
  String get studioWiUnlockMinIntimacy;

  /// No description provided for @studioWiUnlockMaxIntimacy.
  ///
  /// In en, this message translates to:
  /// **'Max Intimacy'**
  String get studioWiUnlockMaxIntimacy;

  /// No description provided for @studioWiUnlockMetricsLabel.
  ///
  /// In en, this message translates to:
  /// **'Metric Conditions (one per line: trust >= 40)'**
  String get studioWiUnlockMetricsLabel;

  /// No description provided for @studioWiUnlockMetricsPh.
  ///
  /// In en, this message translates to:
  /// **'trust >= 40'**
  String get studioWiUnlockMetricsPh;

  /// No description provided for @studioWiUnlockHidden.
  ///
  /// In en, this message translates to:
  /// **'Hide from user until unlocked'**
  String get studioWiUnlockHidden;

  /// No description provided for @studioWiUnlockConditionSyntaxError.
  ///
  /// In en, this message translates to:
  /// **'Invalid condition syntax: {lines}'**
  String studioWiUnlockConditionSyntaxError(Object lines);

  /// No description provided for @studioGrowthImportJson.
  ///
  /// In en, this message translates to:
  /// **'Import JSON'**
  String get studioGrowthImportJson;

  /// No description provided for @studioGrowthExportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get studioGrowthExportJson;

  /// No description provided for @studioGrowthValidationErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Growth Configuration Issues'**
  String get studioGrowthValidationErrorTitle;

  /// No description provided for @studioGrowthMetricMaxGainLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Gain / Turn'**
  String get studioGrowthMetricMaxGainLabel;

  /// No description provided for @studioGrowthMetricMaxLossLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Loss / Turn'**
  String get studioGrowthMetricMaxLossLabel;

  /// No description provided for @studioGrowthStageInitialRequired.
  ///
  /// In en, this message translates to:
  /// **'At least 1 stage must remain marked as the initial stage.'**
  String get studioGrowthStageInitialRequired;

  /// No description provided for @studioGrowthTransitionNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Transition'**
  String get studioGrowthTransitionNewTitle;

  /// No description provided for @studioGrowthTransitionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Transition'**
  String get studioGrowthTransitionEditTitle;

  /// No description provided for @studioGrowthTransitionIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Transition ID (lowercase)'**
  String get studioGrowthTransitionIdLabel;

  /// No description provided for @studioGrowthTransitionTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Stage'**
  String get studioGrowthTransitionTargetLabel;

  /// No description provided for @studioGrowthTransitionTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Milestone Title (Optional)'**
  String get studioGrowthTransitionTitleLabel;

  /// No description provided for @studioGrowthTransitionTitlePh.
  ///
  /// In en, this message translates to:
  /// **'e.g. Opening Up'**
  String get studioGrowthTransitionTitlePh;

  /// No description provided for @studioGrowthTransitionPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority (higher runs first)'**
  String get studioGrowthTransitionPriorityLabel;

  /// No description provided for @studioGrowthTransitionReversible.
  ///
  /// In en, this message translates to:
  /// **'Reversible'**
  String get studioGrowthTransitionReversible;

  /// No description provided for @studioGrowthTransitionConditionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Metric Conditions (one per line: intimacy >= 40)'**
  String get studioGrowthTransitionConditionsLabel;

  /// No description provided for @studioGrowthTransitionConditionsPh.
  ///
  /// In en, this message translates to:
  /// **'intimacy >= 40'**
  String get studioGrowthTransitionConditionsPh;

  /// No description provided for @studioGrowthTransitionNarrativeLabel.
  ///
  /// In en, this message translates to:
  /// **'Narrative Trigger (Optional)'**
  String get studioGrowthTransitionNarrativeLabel;

  /// No description provided for @studioGrowthTransitionNarrativePh.
  ///
  /// In en, this message translates to:
  /// **'e.g. Choosing to trust each other in crisis'**
  String get studioGrowthTransitionNarrativePh;

  /// No description provided for @studioGrowthTransitionBeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Transition Beat (Optional)'**
  String get studioGrowthTransitionBeatLabel;

  /// No description provided for @studioGrowthTransitionBeatPh.
  ///
  /// In en, this message translates to:
  /// **'Scene direction injected when transitioning'**
  String get studioGrowthTransitionBeatPh;

  /// No description provided for @studioGrowthTransitionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please provide a valid lowercase ID, target stage, and at least one metric condition or narrative trigger.'**
  String get studioGrowthTransitionInvalid;

  /// No description provided for @studioGrowthTransitionNoTarget.
  ///
  /// In en, this message translates to:
  /// **'Create at least 2 stages before adding a transition.'**
  String get studioGrowthTransitionNoTarget;

  /// No description provided for @studioRawToStructuredConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to Structured Form?'**
  String get studioRawToStructuredConfirmTitle;

  /// No description provided for @studioRawToStructuredConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The current text is not standard <system_instruction> XML (or has syntax errors). Switching back will keep previous form fields instead. Continue?'**
  String get studioRawToStructuredConfirmMessage;

  /// No description provided for @studioRawToStructuredConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get studioRawToStructuredConfirmAction;

  /// No description provided for @studioWiPosSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get studioWiPosSystem;

  /// No description provided for @studioCopySuffix.
  ///
  /// In en, this message translates to:
  /// **' (Copy)'**
  String get studioCopySuffix;

  /// No description provided for @studioWiMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get studioWiMerge;

  /// No description provided for @studioWiMergeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Merged {count} entries'**
  String studioWiMergeSuccess(int count);

  /// No description provided for @studioWiSelectVisible.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get studioWiSelectVisible;

  /// No description provided for @studioWiClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear Selection'**
  String get studioWiClearSelection;

  /// No description provided for @studioWiEnableSelected.
  ///
  /// In en, this message translates to:
  /// **'Enable Selected'**
  String get studioWiEnableSelected;

  /// No description provided for @studioWiDisableSelected.
  ///
  /// In en, this message translates to:
  /// **'Disable Selected'**
  String get studioWiDisableSelected;

  /// No description provided for @studioWiDeleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete Selected'**
  String get studioWiDeleteSelected;

  /// No description provided for @studioWiSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String studioWiSelectedCount(int count);

  /// No description provided for @studioWiLimitError.
  ///
  /// In en, this message translates to:
  /// **'World Info limit exceeded (max 500 entries, content <= 4000 chars, <= 20 keys, regex <= 200 chars, group <= 64 chars).'**
  String get studioWiLimitError;

  /// No description provided for @studioWiKeysRegexLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Regex Keys (one per line)'**
  String get studioWiKeysRegexLabel;

  /// No description provided for @studioWiSecondaryRegexLabel.
  ///
  /// In en, this message translates to:
  /// **'Secondary Regex Keys (one per line, optional)'**
  String get studioWiSecondaryRegexLabel;

  /// No description provided for @studioWiTestHint.
  ///
  /// In en, this message translates to:
  /// **'One simulated message per line; last line is current.'**
  String get studioWiTestHint;

  /// No description provided for @studioWiTestStageLabel.
  ///
  /// In en, this message translates to:
  /// **'Simulated Stage'**
  String get studioWiTestStageLabel;

  /// No description provided for @studioWiTestIntimacyLabel.
  ///
  /// In en, this message translates to:
  /// **'Simulated Intimacy'**
  String get studioWiTestIntimacyLabel;

  /// No description provided for @studioWiSkipDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get studioWiSkipDisabled;

  /// No description provided for @studioWiSkipStageLocked.
  ///
  /// In en, this message translates to:
  /// **'Stage locked'**
  String get studioWiSkipStageLocked;

  /// No description provided for @studioWiSkipMetricLocked.
  ///
  /// In en, this message translates to:
  /// **'Metric locked'**
  String get studioWiSkipMetricLocked;

  /// No description provided for @studioWiSkipNoPrimaryKey.
  ///
  /// In en, this message translates to:
  /// **'No primary key matched'**
  String get studioWiSkipNoPrimaryKey;

  /// No description provided for @studioWiSkipMissingSecondaryKey.
  ///
  /// In en, this message translates to:
  /// **'Secondary key missing'**
  String get studioWiSkipMissingSecondaryKey;

  /// No description provided for @studioWiSkipCooldown.
  ///
  /// In en, this message translates to:
  /// **'On cooldown'**
  String get studioWiSkipCooldown;

  /// No description provided for @studioWiSkipProbability.
  ///
  /// In en, this message translates to:
  /// **'Probability missed'**
  String get studioWiSkipProbability;

  /// No description provided for @studioWiSkipGroup.
  ///
  /// In en, this message translates to:
  /// **'Group conflict'**
  String get studioWiSkipGroup;

  /// No description provided for @studioWiSkipBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget exceeded'**
  String get studioWiSkipBudget;

  /// No description provided for @studioDraftDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get studioDraftDuplicate;

  /// No description provided for @studioDraftRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get studioDraftRename;

  /// No description provided for @studioDraftRenameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter draft name'**
  String get studioDraftRenameHint;

  /// No description provided for @studioImportFileAction.
  ///
  /// In en, this message translates to:
  /// **'Load .xml / .lumenflow into Studio'**
  String get studioImportFileAction;

  /// No description provided for @studioDownloadXml.
  ///
  /// In en, this message translates to:
  /// **'Download XML'**
  String get studioDownloadXml;

  /// No description provided for @studioCopyXml.
  ///
  /// In en, this message translates to:
  /// **'Copy Content'**
  String get studioCopyXml;

  /// No description provided for @studioCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get studioCopied;

  /// No description provided for @studioClearForm.
  ///
  /// In en, this message translates to:
  /// **'Clear Form'**
  String get studioClearForm;

  /// No description provided for @studioClearFormConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear all current fields, World Info, growth configuration, and image assets? This cannot be undone.'**
  String get studioClearFormConfirm;

  /// No description provided for @studioValidationFailed.
  ///
  /// In en, this message translates to:
  /// **'Validation failed: {error}'**
  String studioValidationFailed(String error);

  /// No description provided for @studioGrowthTextTooLong.
  ///
  /// In en, this message translates to:
  /// **'Text exceeds length limit (name <= 80, summary/description <= 300, overlay <= 2000, intimacy label <= 40).'**
  String get studioGrowthTextTooLong;

  /// No description provided for @studioInvalidNumberError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid integer.'**
  String get studioInvalidNumberError;

  /// No description provided for @tokenUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Token Usage'**
  String get tokenUsageTitle;

  /// No description provided for @tokenUsageEstimatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Token Usage (Est.)'**
  String get tokenUsageEstimatedTitle;

  /// No description provided for @tokenUsageInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get tokenUsageInputLabel;

  /// No description provided for @tokenUsageOutputLabel.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get tokenUsageOutputLabel;

  /// No description provided for @tokenUsageTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get tokenUsageTotalLabel;

  /// No description provided for @tokenUsageCachedPart.
  ///
  /// In en, this message translates to:
  /// **'Cached {count}'**
  String tokenUsageCachedPart(String count);

  /// No description provided for @tokenUsageReasoningPart.
  ///
  /// In en, this message translates to:
  /// **'Reasoning {count}'**
  String tokenUsageReasoningPart(String count);

  /// No description provided for @tokenUsageCompact.
  ///
  /// In en, this message translates to:
  /// **'In {input} · Out {output} · Total {total}'**
  String tokenUsageCompact(String input, String output, String total);

  /// No description provided for @tokenUsageEstimatedCompact.
  ///
  /// In en, this message translates to:
  /// **'~{total} tokens'**
  String tokenUsageEstimatedCompact(String total);

  /// No description provided for @conversationModelSelectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation Model'**
  String get conversationModelSelectorTitle;

  /// No description provided for @conversationModelBindingHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to this conversation only; global default stays unchanged'**
  String get conversationModelBindingHint;

  /// No description provided for @conversationModelFollowGlobal.
  ///
  /// In en, this message translates to:
  /// **'Follow global default ({platform} · {model})'**
  String conversationModelFollowGlobal(String platform, String model);

  /// No description provided for @lumenflowPassphraseRequired.
  ///
  /// In en, this message translates to:
  /// **'This backup is encrypted. Please enter the passphrase.'**
  String get lumenflowPassphraseRequired;

  /// No description provided for @lumenflowInvalidPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Incorrect passphrase or corrupted backup file.'**
  String get lumenflowInvalidPassphrase;

  /// No description provided for @backupPassphraseSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Backup Passphrase'**
  String get backupPassphraseSetTitle;

  /// No description provided for @backupPassphraseSetMessage.
  ///
  /// In en, this message translates to:
  /// **'Set a passphrase to encrypt your API keys and private data. Store it safely—backups cannot be recovered if the passphrase is lost.'**
  String get backupPassphraseSetMessage;

  /// No description provided for @backupPassphrasePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter passphrase (at least 6 characters)'**
  String get backupPassphrasePlaceholder;

  /// No description provided for @backupPassphraseConfirmPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Confirm passphrase'**
  String get backupPassphraseConfirmPlaceholder;

  /// No description provided for @backupPassphraseTooShort.
  ///
  /// In en, this message translates to:
  /// **'Passphrase must be at least 6 characters.'**
  String get backupPassphraseTooShort;

  /// No description provided for @backupPassphraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passphrases do not match.'**
  String get backupPassphraseMismatch;

  /// No description provided for @backupPassphraseEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Backup Passphrase'**
  String get backupPassphraseEnterTitle;

  /// No description provided for @backupPassphraseEnterMessage.
  ///
  /// In en, this message translates to:
  /// **'This backup is encrypted. Enter the encryption passphrase to continue.'**
  String get backupPassphraseEnterMessage;

  /// No description provided for @backupPassphraseEnterPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter passphrase'**
  String get backupPassphraseEnterPlaceholder;

  /// No description provided for @backupPassphraseEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter the passphrase.'**
  String get backupPassphraseEmpty;

  /// No description provided for @backupPassphraseUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock & Continue'**
  String get backupPassphraseUnlock;

  /// No description provided for @backupPassphraseEncryptAndExport.
  ///
  /// In en, this message translates to:
  /// **'Encrypt & Export'**
  String get backupPassphraseEncryptAndExport;

  /// No description provided for @skillsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Skills'**
  String get skillsSectionTitle;

  /// No description provided for @skillsSectionFooter.
  ///
  /// In en, this message translates to:
  /// **'Import SKILL.md files or ZIP skill packages so the AI can automatically load matching workflows and references when needed.'**
  String get skillsSectionFooter;

  /// No description provided for @skillsImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import Skill (SKILL.md / ZIP)'**
  String get skillsImportAction;

  /// No description provided for @skillsImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported skill \"{name}\"'**
  String skillsImportSuccess(String name);

  /// No description provided for @skillsImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to Import Skill'**
  String get skillsImportFailed;

  /// No description provided for @skillsImportInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Not a valid skill file. Please import a SKILL.md file or a ZIP package containing SKILL.md.'**
  String get skillsImportInvalidFormat;

  /// No description provided for @skillsImportMissingSkillFile.
  ///
  /// In en, this message translates to:
  /// **'No SKILL.md file found in the ZIP package.'**
  String get skillsImportMissingSkillFile;

  /// No description provided for @skillsImportAmbiguousSkillFile.
  ///
  /// In en, this message translates to:
  /// **'Multiple SKILL.md files found in the ZIP. Please package one skill per ZIP.'**
  String get skillsImportAmbiguousSkillFile;

  /// No description provided for @skillsImportTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The skill file exceeds the 10 MB size limit.'**
  String get skillsImportTooLarge;

  /// No description provided for @skillsImportUnsafePath.
  ///
  /// In en, this message translates to:
  /// **'The skill package contains an unsafe file path and was rejected.'**
  String get skillsImportUnsafePath;

  /// No description provided for @skillsOverwriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Skill Already Exists'**
  String get skillsOverwriteTitle;

  /// No description provided for @skillsOverwriteConfirm.
  ///
  /// In en, this message translates to:
  /// **'A skill named \"{name}\" already exists. Overwrite it with the imported version?'**
  String skillsOverwriteConfirm(String name);

  /// No description provided for @skillsOverwriteAction.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get skillsOverwriteAction;

  /// No description provided for @skillsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Skill'**
  String get skillsDeleteTitle;

  /// No description provided for @skillsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete skill \"{name}\" and its bundled reference files? This action cannot be undone.'**
  String skillsDeleteConfirm(String name);

  /// No description provided for @skillsResourceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reference files'**
  String skillsResourceCount(int count);

  /// No description provided for @skillsDetailResources.
  ///
  /// In en, this message translates to:
  /// **'Bundled References'**
  String get skillsDetailResources;

  /// No description provided for @skillsDetailInstructions.
  ///
  /// In en, this message translates to:
  /// **'Skill Instructions'**
  String get skillsDetailInstructions;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent Color'**
  String get accentColor;

  /// No description provided for @accentColorDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose the app accent color; changes take effect immediately'**
  String get accentColorDesc;

  /// No description provided for @accentColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentColorBlue;

  /// No description provided for @accentColorIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get accentColorIndigo;

  /// No description provided for @accentColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get accentColorPurple;

  /// No description provided for @accentColorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get accentColorPink;

  /// No description provided for @accentColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get accentColorOrange;

  /// No description provided for @accentColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentColorGreen;

  /// No description provided for @accentColorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentColorTeal;

  /// No description provided for @accentColorGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get accentColorGraphite;

  /// No description provided for @builtinShell.
  ///
  /// In en, this message translates to:
  /// **'Terminal Command'**
  String get builtinShell;

  /// No description provided for @builtinShellDesc.
  ///
  /// In en, this message translates to:
  /// **'Run local shell commands with confirmation before each execution ({shells})'**
  String builtinShellDesc(String shells);

  /// No description provided for @builtinShellUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No supported shell detected (Windows requires PowerShell 7+ or Git Bash)'**
  String get builtinShellUnavailable;

  /// No description provided for @shellApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Run Terminal Command?'**
  String get shellApprovalTitle;

  /// No description provided for @shellApprovalShellLabel.
  ///
  /// In en, this message translates to:
  /// **'Shell'**
  String get shellApprovalShellLabel;

  /// No description provided for @shellApprovalCwdLabel.
  ///
  /// In en, this message translates to:
  /// **'Working Directory'**
  String get shellApprovalCwdLabel;

  /// No description provided for @shellApprovalCommandLabel.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get shellApprovalCommandLabel;

  /// No description provided for @shellApprovalWarning.
  ///
  /// In en, this message translates to:
  /// **'This command will run on your local machine. Review it carefully before proceeding.'**
  String get shellApprovalWarning;

  /// No description provided for @shellApprovalRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get shellApprovalRun;

  /// No description provided for @shellApprovalDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get shellApprovalDeny;

  /// No description provided for @toolApprovalAllowOnce.
  ///
  /// In en, this message translates to:
  /// **'Allow Once'**
  String get toolApprovalAllowOnce;

  /// No description provided for @toolApprovalAllowConversation.
  ///
  /// In en, this message translates to:
  /// **'Allow in This Chat'**
  String get toolApprovalAllowConversation;

  /// No description provided for @mcpApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow External Tool Call?'**
  String get mcpApprovalTitle;

  /// No description provided for @mcpApprovalServerLabel.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get mcpApprovalServerLabel;

  /// No description provided for @mcpApprovalToolLabel.
  ///
  /// In en, this message translates to:
  /// **'Tool'**
  String get mcpApprovalToolLabel;

  /// No description provided for @mcpApprovalRiskDestructive.
  ///
  /// In en, this message translates to:
  /// **'Destructive'**
  String get mcpApprovalRiskDestructive;

  /// No description provided for @mcpApprovalRiskReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get mcpApprovalRiskReadOnly;

  /// No description provided for @mcpApprovalRiskExternal.
  ///
  /// In en, this message translates to:
  /// **'External'**
  String get mcpApprovalRiskExternal;

  /// No description provided for @mcpApprovalWarning.
  ///
  /// In en, this message translates to:
  /// **'This tool is provided by an external MCP server. Review the arguments before proceeding.'**
  String get mcpApprovalWarning;

  /// No description provided for @mcpApprovalDestructiveWarning.
  ///
  /// In en, this message translates to:
  /// **'This tool is marked as destructive and may delete or overwrite data. Review the arguments carefully.'**
  String get mcpApprovalDestructiveWarning;

  /// No description provided for @phoneLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone Link'**
  String get phoneLinkTitle;

  /// No description provided for @phoneLinkHostSection.
  ///
  /// In en, this message translates to:
  /// **'Desktop Host Service'**
  String get phoneLinkHostSection;

  /// No description provided for @phoneLinkLanOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Direct local network (Wi-Fi) connections only, protected end-to-end with X25519 key exchange and AES-256-GCM encryption.'**
  String get phoneLinkLanOnlyNote;

  /// No description provided for @phoneLinkEnableHost.
  ///
  /// In en, this message translates to:
  /// **'Enable LAN Connection Service'**
  String get phoneLinkEnableHost;

  /// No description provided for @phoneLinkEnableHostDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow a mobile device to pair with this desktop via QR code or pairing code'**
  String get phoneLinkEnableHostDesc;

  /// No description provided for @phoneLinkHostRunning.
  ///
  /// In en, this message translates to:
  /// **'Service Running · {address}'**
  String phoneLinkHostRunning(String address);

  /// No description provided for @phoneLinkPairingSection.
  ///
  /// In en, this message translates to:
  /// **'Device Pairing'**
  String get phoneLinkPairingSection;

  /// No description provided for @phoneLinkPairingCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-Digit One-Time Pairing Code (Valid for 5 min)'**
  String get phoneLinkPairingCodeLabel;

  /// No description provided for @phoneLinkRefreshCode.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Code'**
  String get phoneLinkRefreshCode;

  /// No description provided for @phoneLinkPairedDevices.
  ///
  /// In en, this message translates to:
  /// **'Paired Devices'**
  String get phoneLinkPairedDevices;

  /// No description provided for @phoneLinkNoPairedDevices.
  ///
  /// In en, this message translates to:
  /// **'No paired devices. Scan the QR code above or enter the 6-digit pairing code on your mobile device to pair.'**
  String get phoneLinkNoPairedDevices;

  /// No description provided for @phoneLinkConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get phoneLinkConnected;

  /// No description provided for @phoneLinkConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get phoneLinkConnecting;

  /// No description provided for @phoneLinkDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get phoneLinkDisconnected;

  /// No description provided for @phoneLinkScanSection.
  ///
  /// In en, this message translates to:
  /// **'QR Code Pairing'**
  String get phoneLinkScanSection;

  /// No description provided for @phoneLinkScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan Desktop Pairing QR Code'**
  String get phoneLinkScanQr;

  /// No description provided for @phoneLinkScanHint.
  ///
  /// In en, this message translates to:
  /// **'Align the pairing QR code displayed on Desktop Phone Link within the frame'**
  String get phoneLinkScanHint;

  /// No description provided for @phoneLinkInvalidQr.
  ///
  /// In en, this message translates to:
  /// **'Unable to recognize a valid LumenFlow pairing QR code'**
  String get phoneLinkInvalidQr;

  /// No description provided for @phoneLinkManualSection.
  ///
  /// In en, this message translates to:
  /// **'Manual Pairing'**
  String get phoneLinkManualSection;

  /// No description provided for @phoneLinkHostIpPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Desktop LAN IP address (e.g., 192.168.1.10)'**
  String get phoneLinkHostIpPlaceholder;

  /// No description provided for @phoneLinkPortPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Port number'**
  String get phoneLinkPortPlaceholder;

  /// No description provided for @phoneLinkCodePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'6-digit pairing code'**
  String get phoneLinkCodePlaceholder;

  /// No description provided for @phoneLinkPairConnect.
  ///
  /// In en, this message translates to:
  /// **'Pair & Connect'**
  String get phoneLinkPairConnect;

  /// No description provided for @phoneLinkConnectedHostSection.
  ///
  /// In en, this message translates to:
  /// **'Paired Desktop'**
  String get phoneLinkConnectedHostSection;

  /// No description provided for @phoneLinkConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get phoneLinkConnect;

  /// No description provided for @phoneLinkDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get phoneLinkDisconnect;

  /// No description provided for @phoneLinkUnpair.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get phoneLinkUnpair;

  /// No description provided for @phoneLinkRemoteSection.
  ///
  /// In en, this message translates to:
  /// **'Continuity & Remote Execution'**
  String get phoneLinkRemoteSection;

  /// No description provided for @phoneLinkRemoteExecution.
  ///
  /// In en, this message translates to:
  /// **'Execute Conversations on Desktop'**
  String get phoneLinkRemoteExecution;

  /// No description provided for @phoneLinkRemoteExecutionDesc.
  ///
  /// In en, this message translates to:
  /// **'Route mobile conversations through your desktop to reuse its model configuration, terminal shell, Computer Use, and MCP tools; authorization prompts remain on your mobile device'**
  String get phoneLinkRemoteExecutionDesc;

  /// No description provided for @phoneLinkSyncSection.
  ///
  /// In en, this message translates to:
  /// **'Full LAN Sync'**
  String get phoneLinkSyncSection;

  /// No description provided for @phoneLinkSyncPullTitle.
  ///
  /// In en, this message translates to:
  /// **'Pull from Desktop to This Device'**
  String get phoneLinkSyncPullTitle;

  /// No description provided for @phoneLinkSyncPullDesc.
  ///
  /// In en, this message translates to:
  /// **'Sync and overwrite all conversations, memories, character cards, and settings on this device from desktop'**
  String get phoneLinkSyncPullDesc;

  /// No description provided for @phoneLinkSyncPullConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will overwrite all conversations, memories, character cards, and settings on this device with data from your desktop. Continue?'**
  String get phoneLinkSyncPullConfirm;

  /// No description provided for @phoneLinkSyncPushTitle.
  ///
  /// In en, this message translates to:
  /// **'Push from This Device to Desktop'**
  String get phoneLinkSyncPushTitle;

  /// No description provided for @phoneLinkSyncPushDesc.
  ///
  /// In en, this message translates to:
  /// **'Sync and overwrite all conversations, memories, character cards, and settings on desktop from this device'**
  String get phoneLinkSyncPushDesc;

  /// No description provided for @phoneLinkSyncPushConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will overwrite all conversations, memories, character cards, and settings on your desktop with data from this device. Continue?'**
  String get phoneLinkSyncPushConfirm;

  /// No description provided for @phoneLinkSyncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sync Complete'**
  String get phoneLinkSyncSuccess;

  /// No description provided for @phoneLinkSyncPushDone.
  ///
  /// In en, this message translates to:
  /// **'Synced {conversations} conversations, {memories} global memories, and all attachments, character cards, and settings to desktop.'**
  String phoneLinkSyncPushDone(int conversations, int memories);

  /// No description provided for @phoneLinkSendHandoff.
  ///
  /// In en, this message translates to:
  /// **'Hand Off Conversation to Paired Device'**
  String get phoneLinkSendHandoff;

  /// No description provided for @phoneLinkHandoffSent.
  ///
  /// In en, this message translates to:
  /// **'The current conversation has been sent to the paired device.'**
  String get phoneLinkHandoffSent;

  /// No description provided for @phoneLinkHandoffReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation Handoff Received'**
  String get phoneLinkHandoffReceivedTitle;

  /// No description provided for @phoneLinkHandoffReceivedMessage.
  ///
  /// In en, this message translates to:
  /// **'The conversation \"{title}\" from \"{device}\" has been synced. Open it now to continue?'**
  String phoneLinkHandoffReceivedMessage(String device, String title);

  /// No description provided for @phoneLinkHandoffOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open Now'**
  String get phoneLinkHandoffOpenNow;

  /// No description provided for @phoneLinkAutoSync.
  ///
  /// In en, this message translates to:
  /// **'Real-Time Cross-Device Sync'**
  String get phoneLinkAutoSync;

  /// No description provided for @phoneLinkAutoSyncDesc.
  ///
  /// In en, this message translates to:
  /// **'Synchronizes the active conversation bidirectionally over the same LAN and automatically catches up upon reconnecting'**
  String get phoneLinkAutoSyncDesc;

  /// No description provided for @builtinComputerUse.
  ///
  /// In en, this message translates to:
  /// **'Computer Use'**
  String get builtinComputerUse;

  /// No description provided for @builtinComputerUseDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow the model to capture the screen and control mouse and keyboard after your approval ({backend})'**
  String builtinComputerUseDesc(String backend);

  /// No description provided for @builtinComputerUseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No supported desktop control backend detected (Linux requires xdotool and scrot or grim)'**
  String get builtinComputerUseUnavailable;

  /// No description provided for @computerUseApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow Desktop Control Action?'**
  String get computerUseApprovalTitle;

  /// No description provided for @computerUseApprovalTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get computerUseApprovalTargetLabel;

  /// No description provided for @computerUseApprovalActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get computerUseApprovalActionLabel;

  /// No description provided for @computerUseApprovalControlBadge.
  ///
  /// In en, this message translates to:
  /// **'Desktop Control'**
  String get computerUseApprovalControlBadge;

  /// No description provided for @computerUseApprovalWarning.
  ///
  /// In en, this message translates to:
  /// **'This action will capture your desktop screen or simulate mouse and keyboard input. Review the parameters before approving; you may click Stop at any time to abort.'**
  String get computerUseApprovalWarning;

  /// No description provided for @computerUsePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Desktop View'**
  String get computerUsePreviewTitle;

  /// No description provided for @computerUseTakeControl.
  ///
  /// In en, this message translates to:
  /// **'Take control'**
  String get computerUseTakeControl;

  /// No description provided for @computerUseActionScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Captured desktop screen'**
  String get computerUseActionScreenshot;

  /// No description provided for @computerUseActionClick.
  ///
  /// In en, this message translates to:
  /// **'Clicked at'**
  String get computerUseActionClick;

  /// No description provided for @computerUseActionDrag.
  ///
  /// In en, this message translates to:
  /// **'Dragged on screen'**
  String get computerUseActionDrag;

  /// No description provided for @computerUseActionMove.
  ///
  /// In en, this message translates to:
  /// **'Moved cursor to'**
  String get computerUseActionMove;

  /// No description provided for @computerUseActionScroll.
  ///
  /// In en, this message translates to:
  /// **'Scrolled active view'**
  String get computerUseActionScroll;

  /// No description provided for @computerUseActionType.
  ///
  /// In en, this message translates to:
  /// **'Typed text'**
  String get computerUseActionType;

  /// No description provided for @computerUseActionKey.
  ///
  /// In en, this message translates to:
  /// **'Pressed key'**
  String get computerUseActionKey;

  /// No description provided for @computerUseActionHotkey.
  ///
  /// In en, this message translates to:
  /// **'Pressed shortcut'**
  String get computerUseActionHotkey;

  /// No description provided for @computerUseActionWait.
  ///
  /// In en, this message translates to:
  /// **'Waited for screen update'**
  String get computerUseActionWait;

  /// No description provided for @thinkingDisplaySection.
  ///
  /// In en, this message translates to:
  /// **'Thinking Process'**
  String get thinkingDisplaySection;

  /// No description provided for @autoExpandThinking.
  ///
  /// In en, this message translates to:
  /// **'Expand Thinking by Default'**
  String get autoExpandThinking;

  /// No description provided for @autoExpandThinkingDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically expand thinking traces and tool calls in responses; when disabled, they remain collapsed until opened'**
  String get autoExpandThinkingDesc;

  /// No description provided for @imageGenerationSection.
  ///
  /// In en, this message translates to:
  /// **'Image Generation'**
  String get imageGenerationSection;

  /// No description provided for @gptImageLowModeration.
  ///
  /// In en, this message translates to:
  /// **'Relaxed Content Filtering'**
  String get gptImageLowModeration;

  /// No description provided for @gptImageLowModerationDesc.
  ///
  /// In en, this message translates to:
  /// **'Use a lower content moderation level for GPT Image models; applies only to GPT Image models'**
  String get gptImageLowModerationDesc;

  /// No description provided for @builtinImageGeneration.
  ///
  /// In en, this message translates to:
  /// **'Image Generation'**
  String get builtinImageGeneration;

  /// No description provided for @builtinImageGenerationDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow chat models to automatically invoke an image model to create or edit images'**
  String get builtinImageGenerationDesc;

  /// No description provided for @imageGenerationTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Image Model'**
  String get imageGenerationTargetTitle;

  /// No description provided for @imageGenerationTargetAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get imageGenerationTargetAuto;

  /// No description provided for @imageGenerationModelPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Leave blank for automatic selection, or enter a model ID'**
  String get imageGenerationModelPlaceholder;

  /// No description provided for @webSearchSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Web Search Settings'**
  String get webSearchSettingsTitle;

  /// No description provided for @webSearchDirectEnginesSection.
  ///
  /// In en, this message translates to:
  /// **'Direct Search Engines'**
  String get webSearchDirectEnginesSection;

  /// No description provided for @webSearchApiEnginesSection.
  ///
  /// In en, this message translates to:
  /// **'Search APIs & Custom Instances'**
  String get webSearchApiEnginesSection;

  /// No description provided for @webSearchApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get webSearchApiKeyLabel;

  /// No description provided for @webSearchApiKeyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter API key'**
  String get webSearchApiKeyPlaceholder;

  /// No description provided for @webSearchGoogleCxLabel.
  ///
  /// In en, this message translates to:
  /// **'Search Engine ID'**
  String get webSearchGoogleCxLabel;

  /// No description provided for @webSearchGoogleCxPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter Custom Search Engine ID'**
  String get webSearchGoogleCxPlaceholder;

  /// No description provided for @webSearchSearxngUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Instance URL'**
  String get webSearchSearxngUrlLabel;

  /// No description provided for @webSearchSearxngUrlPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'https://searx.example.com'**
  String get webSearchSearxngUrlPlaceholder;

  /// No description provided for @webSearchEngineConfigured.
  ///
  /// In en, this message translates to:
  /// **'Configured'**
  String get webSearchEngineConfigured;

  /// No description provided for @webSearchEngineNeedsConfig.
  ///
  /// In en, this message translates to:
  /// **'Setup required'**
  String get webSearchEngineNeedsConfig;

  /// No description provided for @webSearchAtLeastOneEngine.
  ///
  /// In en, this message translates to:
  /// **'Please enable at least one available search engine.'**
  String get webSearchAtLeastOneEngine;

  /// No description provided for @webSearchEngineBingDesc.
  ///
  /// In en, this message translates to:
  /// **'Global and multilingual web search'**
  String get webSearchEngineBingDesc;

  /// No description provided for @webSearchEngineBaiduDesc.
  ///
  /// In en, this message translates to:
  /// **'Chinese-focused web search'**
  String get webSearchEngineBaiduDesc;

  /// No description provided for @webSearchEngineDuckDuckGoDesc.
  ///
  /// In en, this message translates to:
  /// **'Privacy-focused global web search'**
  String get webSearchEngineDuckDuckGoDesc;

  /// No description provided for @webSearchEngineYahooDesc.
  ///
  /// In en, this message translates to:
  /// **'General international web search'**
  String get webSearchEngineYahooDesc;

  /// No description provided for @webSearchEngineSogouDesc.
  ///
  /// In en, this message translates to:
  /// **'Chinese web and news search'**
  String get webSearchEngineSogouDesc;

  /// No description provided for @webSearchEngineWikipediaDesc.
  ///
  /// In en, this message translates to:
  /// **'Encyclopedia articles and reference knowledge'**
  String get webSearchEngineWikipediaDesc;

  /// No description provided for @webSearchEngineGoogleCseDesc.
  ///
  /// In en, this message translates to:
  /// **'Official Google Custom Search API'**
  String get webSearchEngineGoogleCseDesc;

  /// No description provided for @webSearchEngineSerperDesc.
  ///
  /// In en, this message translates to:
  /// **'Real-time Google search results API'**
  String get webSearchEngineSerperDesc;

  /// No description provided for @webSearchEngineTavilyDesc.
  ///
  /// In en, this message translates to:
  /// **'Search API designed for research and Q&A'**
  String get webSearchEngineTavilyDesc;

  /// No description provided for @webSearchEngineBraveDesc.
  ///
  /// In en, this message translates to:
  /// **'Independent privacy-focused search API'**
  String get webSearchEngineBraveDesc;

  /// No description provided for @webSearchEngineExaDesc.
  ///
  /// In en, this message translates to:
  /// **'Semantic search API for technical and research content'**
  String get webSearchEngineExaDesc;

  /// No description provided for @webSearchEngineBochaDesc.
  ///
  /// In en, this message translates to:
  /// **'Search API optimized for Chinese content'**
  String get webSearchEngineBochaDesc;

  /// No description provided for @webSearchEngineSearxngDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect to a self-hosted or custom SearXNG instance'**
  String get webSearchEngineSearxngDesc;

  /// No description provided for @comfyUiServerUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get comfyUiServerUrlLabel;

  /// No description provided for @comfyUiServerUrlPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'http://127.0.0.1:8188'**
  String get comfyUiServerUrlPlaceholder;

  /// No description provided for @comfyUiFetchModelsButton.
  ///
  /// In en, this message translates to:
  /// **'Fetch Models'**
  String get comfyUiFetchModelsButton;

  /// No description provided for @comfyUiFetchingModels.
  ///
  /// In en, this message translates to:
  /// **'Fetching…'**
  String get comfyUiFetchingModels;

  /// No description provided for @comfyUiModelsLoaded.
  ///
  /// In en, this message translates to:
  /// **'{count} models loaded'**
  String comfyUiModelsLoaded(int count);

  /// No description provided for @comfyUiNoModelsFound.
  ///
  /// In en, this message translates to:
  /// **'Connected, but no checkpoints were found'**
  String get comfyUiNoModelsFound;

  /// No description provided for @comfyUiConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to ComfyUI. Verify the server address and status'**
  String get comfyUiConnectionFailed;

  /// No description provided for @comfyUiWorkflowModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Workflow Mode'**
  String get comfyUiWorkflowModeLabel;

  /// No description provided for @comfyUiModeStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get comfyUiModeStandard;

  /// No description provided for @comfyUiModeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Workflow'**
  String get comfyUiModeCustom;

  /// No description provided for @comfyUiCheckpointLabel.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint'**
  String get comfyUiCheckpointLabel;

  /// No description provided for @comfyUiCheckpointPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select or enter a checkpoint filename'**
  String get comfyUiCheckpointPlaceholder;

  /// No description provided for @comfyUiNegativePromptLabel.
  ///
  /// In en, this message translates to:
  /// **'Negative Prompt (Optional)'**
  String get comfyUiNegativePromptLabel;

  /// No description provided for @comfyUiNegativePromptPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Elements to avoid in generated images'**
  String get comfyUiNegativePromptPlaceholder;

  /// No description provided for @comfyUiWidthLabel.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get comfyUiWidthLabel;

  /// No description provided for @comfyUiHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get comfyUiHeightLabel;

  /// No description provided for @comfyUiStepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get comfyUiStepsLabel;

  /// No description provided for @comfyUiCfgLabel.
  ///
  /// In en, this message translates to:
  /// **'CFG Scale'**
  String get comfyUiCfgLabel;

  /// No description provided for @comfyUiCustomWorkflowLabel.
  ///
  /// In en, this message translates to:
  /// **'Workflow JSON (API Format)'**
  String get comfyUiCustomWorkflowLabel;

  /// No description provided for @comfyUiCustomWorkflowPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Paste an API-format workflow JSON exported from ComfyUI, or import a file'**
  String get comfyUiCustomWorkflowPlaceholder;

  /// No description provided for @comfyUiImportWorkflowButton.
  ///
  /// In en, this message translates to:
  /// **'Import JSON'**
  String get comfyUiImportWorkflowButton;

  /// No description provided for @comfyUiCustomWorkflowHint.
  ///
  /// In en, this message translates to:
  /// **'Automatically detects prompt, seed, and LoadImage nodes, or use explicit placeholders: {placeholders}.'**
  String comfyUiCustomWorkflowHint(String placeholders);

  /// No description provided for @comfyUiInvalidServerUrl.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid ComfyUI server URL.'**
  String get comfyUiInvalidServerUrl;

  /// No description provided for @comfyUiCheckpointRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select or enter a checkpoint name.'**
  String get comfyUiCheckpointRequired;

  /// No description provided for @comfyUiWorkflowUiFormatError.
  ///
  /// In en, this message translates to:
  /// **'Detected a UI workflow file. Please export in API format from ComfyUI.'**
  String get comfyUiWorkflowUiFormatError;

  /// No description provided for @comfyUiWorkflowInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'Please provide a valid ComfyUI API-format workflow JSON.'**
  String get comfyUiWorkflowInvalidJson;

  /// No description provided for @richMediaPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get richMediaPreview;

  /// No description provided for @richMediaSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get richMediaSource;

  /// No description provided for @richMediaFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get richMediaFullscreen;

  /// No description provided for @richMediaMermaidFlowchart.
  ///
  /// In en, this message translates to:
  /// **'Mermaid Flowchart'**
  String get richMediaMermaidFlowchart;

  /// No description provided for @richMediaMermaidSequence.
  ///
  /// In en, this message translates to:
  /// **'Mermaid Sequence'**
  String get richMediaMermaidSequence;

  /// No description provided for @richMediaSvgDiagram.
  ///
  /// In en, this message translates to:
  /// **'SVG Graphic'**
  String get richMediaSvgDiagram;

  /// No description provided for @richMediaCanvasLight.
  ///
  /// In en, this message translates to:
  /// **'Light canvas'**
  String get richMediaCanvasLight;

  /// No description provided for @richMediaCanvasDark.
  ///
  /// In en, this message translates to:
  /// **'Dark canvas'**
  String get richMediaCanvasDark;

  /// No description provided for @voiceSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Voice'**
  String get voiceSettingsTitle;

  /// No description provided for @voiceRuntimeSection.
  ///
  /// In en, this message translates to:
  /// **'Offline Runtime'**
  String get voiceRuntimeSection;

  /// No description provided for @voiceRuntimeReady.
  ///
  /// In en, this message translates to:
  /// **'Offline Runtime Ready'**
  String get voiceRuntimeReady;

  /// No description provided for @voiceRuntimeVersion.
  ///
  /// In en, this message translates to:
  /// **'sherpa-onnx {sherpa} · ORT {ort}'**
  String voiceRuntimeVersion(String sherpa, String ort);

  /// No description provided for @voiceRuntimeOrtConfigEnabled.
  ///
  /// In en, this message translates to:
  /// **'ARM64 memory optimization active'**
  String get voiceRuntimeOrtConfigEnabled;

  /// No description provided for @voiceRuntimeProbing.
  ///
  /// In en, this message translates to:
  /// **'Probing local voice runtime…'**
  String get voiceRuntimeProbing;

  /// No description provided for @voiceRuntimeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Local voice runtime unavailable: {error}'**
  String voiceRuntimeUnavailable(String error);

  /// No description provided for @voiceDownloadSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Mirror'**
  String get voiceDownloadSourceTitle;

  /// No description provided for @voiceDownloadSourceModelScope.
  ///
  /// In en, this message translates to:
  /// **'China Mirror (Accelerated)'**
  String get voiceDownloadSourceModelScope;

  /// No description provided for @voiceDownloadSourceGithub.
  ///
  /// In en, this message translates to:
  /// **'GitHub Releases'**
  String get voiceDownloadSourceGithub;

  /// No description provided for @voiceModelsSection.
  ///
  /// In en, this message translates to:
  /// **'Offline Voice Models'**
  String get voiceModelsSection;

  /// No description provided for @voiceModelsNote.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition and synthesis run completely offline on your device. No audio is ever uploaded.'**
  String get voiceModelsNote;

  /// No description provided for @voiceRoleAsr.
  ///
  /// In en, this message translates to:
  /// **'Speech Recognition (ASR)'**
  String get voiceRoleAsr;

  /// No description provided for @voiceRoleTts.
  ///
  /// In en, this message translates to:
  /// **'Text-to-Speech (TTS)'**
  String get voiceRoleTts;

  /// No description provided for @voiceRoleVad.
  ///
  /// In en, this message translates to:
  /// **'Voice Activity (VAD)'**
  String get voiceRoleVad;

  /// No description provided for @voiceModelInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed · {size}'**
  String voiceModelInstalled(String size);

  /// No description provided for @voiceModelNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed · ~{size}'**
  String voiceModelNotInstalled(String size);

  /// No description provided for @voiceModelRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get voiceModelRecommended;

  /// No description provided for @voiceModelDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get voiceModelDownload;

  /// No description provided for @voiceModelCancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get voiceModelCancelDownload;

  /// No description provided for @voiceModelImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import Archive'**
  String get voiceModelImportFile;

  /// No description provided for @voiceModelImportFolder.
  ///
  /// In en, this message translates to:
  /// **'Import Folder'**
  String get voiceModelImportFolder;

  /// No description provided for @voiceModelDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get voiceModelDelete;

  /// No description provided for @voiceModelDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Local Model?'**
  String get voiceModelDeleteConfirmTitle;

  /// No description provided for @voiceModelDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove \"{name}\" and free about {size} of storage. You can re-download or import it anytime.'**
  String voiceModelDeleteConfirmMessage(String name, String size);

  /// No description provided for @voiceModelPhaseDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {received} / {total}'**
  String voiceModelPhaseDownloading(String received, String total);

  /// No description provided for @voiceModelPhaseDownloadingUnknown.
  ///
  /// In en, this message translates to:
  /// **'Downloading {received}'**
  String voiceModelPhaseDownloadingUnknown(String received);

  /// No description provided for @voiceModelPhaseExtracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting model archive…'**
  String get voiceModelPhaseExtracting;

  /// No description provided for @voiceModelPhaseVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying model files…'**
  String get voiceModelPhaseVerifying;

  /// No description provided for @voiceModelDownloadComplete.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is installed and ready'**
  String voiceModelDownloadComplete(String name);

  /// No description provided for @voiceModelDownloadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Download cancelled; partial progress saved for resume'**
  String get voiceModelDownloadCancelled;

  /// No description provided for @voiceModelDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download or import failed: {error}'**
  String voiceModelDownloadFailed(String error);

  /// No description provided for @voiceTtsSection.
  ///
  /// In en, this message translates to:
  /// **'Speech Synthesis'**
  String get voiceTtsSection;

  /// No description provided for @voiceTtsSpeakerLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice Speaker'**
  String get voiceTtsSpeakerLabel;

  /// No description provided for @voiceTtsSpeakerValue.
  ///
  /// In en, this message translates to:
  /// **'Voice #{index}'**
  String voiceTtsSpeakerValue(int index);

  /// No description provided for @voiceTtsSpeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Speaking Speed'**
  String get voiceTtsSpeedLabel;

  /// No description provided for @voiceTtsQualityLabel.
  ///
  /// In en, this message translates to:
  /// **'Synthesis Steps (Quality)'**
  String get voiceTtsQualityLabel;

  /// No description provided for @voiceTtsQualityFast.
  ///
  /// In en, this message translates to:
  /// **'Fast (3)'**
  String get voiceTtsQualityFast;

  /// No description provided for @voiceTtsQualityBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced (5)'**
  String get voiceTtsQualityBalanced;

  /// No description provided for @voiceTtsQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High (10)'**
  String get voiceTtsQualityHigh;

  /// No description provided for @voiceUseVadLabel.
  ///
  /// In en, this message translates to:
  /// **'Use Silero VAD Silence Trimming'**
  String get voiceUseVadLabel;

  /// No description provided for @voiceUseVadDesc.
  ///
  /// In en, this message translates to:
  /// **'Trim leading and trailing silence automatically when Silero VAD is installed'**
  String get voiceUseVadDesc;

  /// No description provided for @voiceTestSection.
  ///
  /// In en, this message translates to:
  /// **'Quick Test'**
  String get voiceTestSection;

  /// No description provided for @voiceTestTtsButton.
  ///
  /// In en, this message translates to:
  /// **'Preview Voice Output'**
  String get voiceTestTtsButton;

  /// No description provided for @voiceTestTtsStop.
  ///
  /// In en, this message translates to:
  /// **'Stop Preview'**
  String get voiceTestTtsStop;

  /// No description provided for @voiceTestTtsSampleText.
  ///
  /// In en, this message translates to:
  /// **'Hello! This is a local offline speech synthesis test in LumenFlow.'**
  String get voiceTestTtsSampleText;

  /// No description provided for @voiceTestAsrStart.
  ///
  /// In en, this message translates to:
  /// **'Test Mic Transcription'**
  String get voiceTestAsrStart;

  /// No description provided for @voiceTestAsrStop.
  ///
  /// In en, this message translates to:
  /// **'Stop & Transcribe'**
  String get voiceTestAsrStop;

  /// No description provided for @voiceTestAsrResult.
  ///
  /// In en, this message translates to:
  /// **'Transcript: {text}'**
  String voiceTestAsrResult(String text);

  /// No description provided for @voiceTestAsrEmpty.
  ///
  /// In en, this message translates to:
  /// **'No speech detected'**
  String get voiceTestAsrEmpty;

  /// No description provided for @voiceInputStartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get voiceInputStartTooltip;

  /// No description provided for @voiceInputRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording {duration}'**
  String voiceInputRecording(String duration);

  /// No description provided for @voiceInputTranscribing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing locally…'**
  String get voiceInputTranscribing;

  /// No description provided for @voiceInputTapToFinish.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get voiceInputTapToFinish;

  /// No description provided for @voiceInputCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get voiceInputCancel;

  /// No description provided for @voiceReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read Aloud'**
  String get voiceReadAloud;

  /// No description provided for @voiceStopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop Reading'**
  String get voiceStopReading;

  /// No description provided for @voiceModelMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice Model Not Installed'**
  String get voiceModelMissingTitle;

  /// No description provided for @voiceModelMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is required for this feature. Open Local Voice settings to download or import it now?'**
  String voiceModelMissingMessage(String name);

  /// No description provided for @voiceGoToSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get voiceGoToSettings;

  /// No description provided for @voiceMicPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission denied. Please allow microphone access in system settings.'**
  String get voiceMicPermissionDenied;

  /// No description provided for @voiceTestTtsDesc.
  ///
  /// In en, this message translates to:
  /// **'Synthesize and play a short offline voice sample'**
  String get voiceTestTtsDesc;

  /// No description provided for @voiceTestAsrDesc.
  ///
  /// In en, this message translates to:
  /// **'Record a short clip and transcribe it locally on device'**
  String get voiceTestAsrDesc;

  /// No description provided for @voiceTestTtsSupertonicFallbackHint.
  ///
  /// In en, this message translates to:
  /// **'Supertonic 3 does not support Chinese; previewing in English. Download Matcha ZH/EN for Chinese speech.'**
  String get voiceTestTtsSupertonicFallbackHint;

  /// No description provided for @exportNoConversationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No conversation available to export'**
  String get exportNoConversationAvailable;

  /// No description provided for @exportBackupDataEmpty.
  ///
  /// In en, this message translates to:
  /// **'Backup data is empty and cannot be exported'**
  String get exportBackupDataEmpty;

  /// No description provided for @exportSettingsDataEmpty.
  ///
  /// In en, this message translates to:
  /// **'Settings data is empty and cannot be exported'**
  String get exportSettingsDataEmpty;

  /// No description provided for @exportUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported export format: {format}'**
  String exportUnsupportedFormat(String format);

  /// No description provided for @exportAttachmentNotFound.
  ///
  /// In en, this message translates to:
  /// **'File not found'**
  String get exportAttachmentNotFound;

  /// No description provided for @exportImageTooLargeOmitted.
  ///
  /// In en, this message translates to:
  /// **'Image is too large; preview omitted'**
  String get exportImageTooLargeOmitted;

  /// No description provided for @exportImageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load image'**
  String get exportImageLoadFailed;

  /// No description provided for @exportContentPreviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to preview content'**
  String get exportContentPreviewFailed;

  /// No description provided for @exportDocumentFile.
  ///
  /// In en, this message translates to:
  /// **'Document file'**
  String get exportDocumentFile;

  /// No description provided for @exportTypedFile.
  ///
  /// In en, this message translates to:
  /// **'{type} file'**
  String exportTypedFile(String type);

  /// No description provided for @exportFileReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read file'**
  String get exportFileReadFailed;

  /// No description provided for @apiEmptyResponseError.
  ///
  /// In en, this message translates to:
  /// **'The API returned no response content'**
  String get apiEmptyResponseError;

  /// No description provided for @mcpDiscoveringTools.
  ///
  /// In en, this message translates to:
  /// **'Discovering MCP tools...'**
  String get mcpDiscoveringTools;

  /// No description provided for @mcpPartialConnectionFailure.
  ///
  /// In en, this message translates to:
  /// **'Some MCP servers failed to connect: {errors}'**
  String mcpPartialConnectionFailure(String errors);

  /// No description provided for @mcpNoAvailableTools.
  ///
  /// In en, this message translates to:
  /// **'No tools available on MCP servers'**
  String get mcpNoAvailableTools;

  /// No description provided for @aiResponseCompletedNotification.
  ///
  /// In en, this message translates to:
  /// **'AI response completed'**
  String get aiResponseCompletedNotification;

  /// No description provided for @webSearchEngineBaiduName.
  ///
  /// In en, this message translates to:
  /// **'Baidu'**
  String get webSearchEngineBaiduName;

  /// No description provided for @webSearchEngineSogouName.
  ///
  /// In en, this message translates to:
  /// **'Sogou'**
  String get webSearchEngineSogouName;

  /// No description provided for @webSearchEngineBochaName.
  ///
  /// In en, this message translates to:
  /// **'Bocha'**
  String get webSearchEngineBochaName;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @exportDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Export a full backup or app settings'**
  String get exportDataDesc;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get importData;

  /// No description provided for @importDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore from a full backup or import settings'**
  String get importDataDesc;

  /// No description provided for @settingsSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settingsSearchPlaceholder;

  /// No description provided for @settingsSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching settings'**
  String get settingsSearchNoResults;

  /// No description provided for @setAsDefaultPlatform.
  ///
  /// In en, this message translates to:
  /// **'Set as Default'**
  String get setAsDefaultPlatform;

  /// No description provided for @currentDefaultPlatform.
  ///
  /// In en, this message translates to:
  /// **'Current Default'**
  String get currentDefaultPlatform;

  /// No description provided for @moreBuiltinPlatforms.
  ///
  /// In en, this message translates to:
  /// **'More built-in platforms ({count})'**
  String moreBuiltinPlatforms(int count);

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get testConnection;

  /// No description provided for @testingConnection.
  ///
  /// In en, this message translates to:
  /// **'Testing connection...'**
  String get testingConnection;

  /// No description provided for @connectionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Connected ({latencyMs} ms, {count} models found)'**
  String connectionSuccess(int latencyMs, int count);

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed: {error}'**
  String connectionFailed(String error);

  /// No description provided for @globalModelParamsSection.
  ///
  /// In en, this message translates to:
  /// **'Global Default Parameters'**
  String get globalModelParamsSection;

  /// No description provided for @globalModelParamsFooter.
  ///
  /// In en, this message translates to:
  /// **'These parameters apply globally across all enabled platforms and models'**
  String get globalModelParamsFooter;

  /// No description provided for @resetToDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset to Defaults'**
  String get resetToDefaults;

  /// No description provided for @resetToDefaultsSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restored to default settings'**
  String get resetToDefaultsSuccess;

  /// No description provided for @coreCapabilityTools.
  ///
  /// In en, this message translates to:
  /// **'Core Capability Tools'**
  String get coreCapabilityTools;

  /// No description provided for @basicUtilityTools.
  ///
  /// In en, this message translates to:
  /// **'Basic Utility Tools'**
  String get basicUtilityTools;

  /// No description provided for @toolsEnabledCount.
  ///
  /// In en, this message translates to:
  /// **'{enabled}/{total} enabled'**
  String toolsEnabledCount(int enabled, int total);

  /// No description provided for @historyRoundsRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Valid range: {min}–{max} rounds'**
  String historyRoundsRangeHint(int min, int max);

  /// No description provided for @maxTokensRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Valid range: {min}–{max}'**
  String maxTokensRangeHint(int min, int max);

  /// No description provided for @manageAvailableModels.
  ///
  /// In en, this message translates to:
  /// **'Manage Available Models ({count})'**
  String manageAvailableModels(int count);

  /// No description provided for @searchModelsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search models'**
  String get searchModelsPlaceholder;

  /// No description provided for @phoneLinkHostIpLabel.
  ///
  /// In en, this message translates to:
  /// **'Host IP Address'**
  String get phoneLinkHostIpLabel;

  /// No description provided for @phoneLinkManualFieldsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the desktop IP address and 6-digit pairing code.'**
  String get phoneLinkManualFieldsRequired;

  /// No description provided for @aboutSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get aboutSourceCode;

  /// No description provided for @aboutFeatureMultiModel.
  ///
  /// In en, this message translates to:
  /// **'Multi-Model & Multimodal Chat'**
  String get aboutFeatureMultiModel;

  /// No description provided for @aboutFeatureMultiModelDesc.
  ///
  /// In en, this message translates to:
  /// **'13 AI platforms across 4 protocols with deep thinking, file attachments, and Mermaid / SVG rendering'**
  String get aboutFeatureMultiModelDesc;

  /// No description provided for @aboutFeatureOfflineVoice.
  ///
  /// In en, this message translates to:
  /// **'Offline Local Voice'**
  String get aboutFeatureOfflineVoice;

  /// No description provided for @aboutFeatureOfflineVoiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Built-in ONNX Runtime with Whisper speech-to-text and multilingual Matcha / Supertonic read-aloud'**
  String get aboutFeatureOfflineVoiceDesc;

  /// No description provided for @aboutFeatureToolsAndImage.
  ///
  /// In en, this message translates to:
  /// **'Agent Tools, Image Gen & MCP'**
  String get aboutFeatureToolsAndImage;

  /// No description provided for @aboutFeatureToolsAndImageDesc.
  ///
  /// In en, this message translates to:
  /// **'13-engine web search, cloud & ComfyUI image generation, Skills, MCP servers, and desktop terminal / Computer Use'**
  String get aboutFeatureToolsAndImageDesc;

  /// No description provided for @aboutFeatureMemoryRoleplay.
  ///
  /// In en, this message translates to:
  /// **'Long-Term Memory & Role-Play'**
  String get aboutFeatureMemoryRoleplay;

  /// No description provided for @aboutFeatureMemoryRoleplayDesc.
  ///
  /// In en, this message translates to:
  /// **'Rolling conversation summaries, global cross-chat memory, Character Card Studio, World Info, and growth stages'**
  String get aboutFeatureMemoryRoleplayDesc;

  /// No description provided for @aboutFeaturePhoneLink.
  ///
  /// In en, this message translates to:
  /// **'Phone Link (LAN Continuity)'**
  String get aboutFeaturePhoneLink;

  /// No description provided for @aboutFeaturePhoneLinkDesc.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted local Wi-Fi pairing for real-time cross-device chat, full sync, and remote desktop tools'**
  String get aboutFeaturePhoneLinkDesc;

  /// No description provided for @aboutFeatureLocalFirst.
  ///
  /// In en, this message translates to:
  /// **'Local-First & Encrypted Security'**
  String get aboutFeatureLocalFirst;

  /// No description provided for @aboutFeatureLocalFirstDesc.
  ///
  /// In en, this message translates to:
  /// **'Background SQLite full-text search, OS-encrypted credentials, passphrase-protected full backups, and 11 languages'**
  String get aboutFeatureLocalFirstDesc;

  /// No description provided for @viewAllLicenses.
  ///
  /// In en, this message translates to:
  /// **'View All Open Source Licenses'**
  String get viewAllLicenses;

  /// No description provided for @searchLicensesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search packages'**
  String get searchLicensesPlaceholder;

  /// No description provided for @licenseEntryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} licenses'**
  String licenseEntryCount(int count);

  /// No description provided for @noMatchingLicenses.
  ///
  /// In en, this message translates to:
  /// **'No matching packages found'**
  String get noMatchingLicenses;

  /// No description provided for @voiceModelIntegrityFailed.
  ///
  /// In en, this message translates to:
  /// **'Model integrity check failed for \"{name}\". Corrupted cache has been cleared; please retry or switch download source.'**
  String voiceModelIntegrityFailed(String name);

  /// No description provided for @dropFilesToAttachTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop files to attach'**
  String get dropFilesToAttachTitle;

  /// No description provided for @builtinLocation.
  ///
  /// In en, this message translates to:
  /// **'Location & Geocoding'**
  String get builtinLocation;

  /// No description provided for @builtinLocationDesc.
  ///
  /// In en, this message translates to:
  /// **'Get current location via OS permission (with direct no-proxy IP fallback) and convert between place names and coordinates'**
  String get builtinLocationDesc;

  /// No description provided for @builtinWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather Forecast'**
  String get builtinWeather;

  /// No description provided for @builtinWeatherDesc.
  ///
  /// In en, this message translates to:
  /// **'Query real-time weather and up to 9-day forecasts worldwide via MET Norway (supports city names, coordinates, or current location)'**
  String get builtinWeatherDesc;

  /// No description provided for @chatSelectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String chatSelectionCount(int count);

  /// No description provided for @chatSelectionSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get chatSelectionSelectAll;

  /// No description provided for @chatSelectionDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get chatSelectionDeselectAll;

  /// No description provided for @chatSelectionSelectRange.
  ///
  /// In en, this message translates to:
  /// **'Select range'**
  String get chatSelectionSelectRange;

  /// No description provided for @chatSelectionShareImage.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get chatSelectionShareImage;

  /// No description provided for @shareImagePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Long Image'**
  String get shareImagePreviewTitle;

  /// No description provided for @shareImageSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save Image'**
  String get shareImageSaveButton;

  /// No description provided for @shareImageGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating…'**
  String get shareImageGenerating;

  /// No description provided for @shareImageThemeFollow.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get shareImageThemeFollow;

  /// No description provided for @shareImageThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get shareImageThemeLight;

  /// No description provided for @shareImageThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get shareImageThemeDark;

  /// No description provided for @shareImageShowThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking & tools'**
  String get shareImageShowThinking;

  /// No description provided for @shareImageHideProfile.
  ///
  /// In en, this message translates to:
  /// **'Hide profile'**
  String get shareImageHideProfile;

  /// No description provided for @shareImageShowFooter.
  ///
  /// In en, this message translates to:
  /// **'Header artwork'**
  String get shareImageShowFooter;

  /// No description provided for @shareImageMessageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} messages'**
  String shareImageMessageCount(int count);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'de', 'en', 'es', 'fr', 'ja', 'ko', 'lzh', 'pt', 'ru', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'ja': return AppLocalizationsJa();
    case 'ko': return AppLocalizationsKo();
    case 'lzh': return AppLocalizationsLzh();
    case 'pt': return AppLocalizationsPt();
    case 'ru': return AppLocalizationsRu();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
