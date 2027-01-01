// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'LumenFlow';

  @override
  String get appSubtitle => 'Échangez avec votre IA';

  @override
  String get settings => 'Réglages';

  @override
  String get about => 'À propos';

  @override
  String get conversations => 'Conversations';

  @override
  String get newConversation => 'Nouvelle conversation';

  @override
  String get noConversations => 'Aucune conversation';

  @override
  String get searchConversations => 'Rechercher des conversations';

  @override
  String get searchNoResults => 'Aucune conversation correspondante';

  @override
  String get searchMessages => 'Rechercher des messages';

  @override
  String get messageSearchHint => 'Saisissez un texte pour rechercher dans cette conversation';

  @override
  String get messageSearchNoResults => 'Aucun message correspondant';

  @override
  String get createNewConversation => 'Créer une nouvelle conversation';

  @override
  String get aiAssistant => 'Assistant IA';

  @override
  String get startChatting => 'Démarrer une nouvelle conversation';

  @override
  String get pleaseConfigureAPI => 'Configurez vos paramètres API pour commencer.';

  @override
  String get settingsButton => 'Réglages';

  @override
  String get needConfiguration => 'Configuration requise';

  @override
  String get configureAPIPrompt => 'Configurez votre point de terminaison et votre clé API dans les Réglages.';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get ok => 'OK';

  @override
  String get goToSettings => 'Accéder aux Réglages';

  @override
  String get clearConversation => 'Effacer la conversation actuelle';

  @override
  String get clearConversationConfirm => 'Effacer tous les messages de cette conversation ? Cette action est irréversible.';

  @override
  String get deleteConversation => 'Supprimer la conversation';

  @override
  String deleteConversationConfirm(String title) {
    return 'Supprimer « $title » ? Cette action est irréversible.';
  }

  @override
  String get editConversationTitle => 'Modifier le titre de la conversation';

  @override
  String get enterConversationTitle => 'Saisissez le titre de la conversation';

  @override
  String get saveFailed => 'Échec de l’enregistrement';

  @override
  String get exportSettings => 'Exporter les réglages';

  @override
  String get exportSuccess => 'Exportation terminée';

  @override
  String exportLocation(String location, String path) {
    return 'Réglages exportés vers $location :\n$path';
  }

  @override
  String get exportSaved => 'Enregistré à l’emplacement sélectionné';

  @override
  String get exportFailed => 'Échec de l’exportation';

  @override
  String exportError(String error) {
    return 'Échec de l’exportation des réglages : $error\n\nVérifiez les autorisations de stockage et l’espace disque disponible.';
  }

  @override
  String get importConversation => 'Importer une conversation';

  @override
  String get conversationImportSuccess => 'Conversation importée.';

  @override
  String get conversationImportFailed => 'Échec de l’importation de la conversation';

  @override
  String get conversationImportInvalid => 'Fichier de conversation LumenFlow invalide.';

  @override
  String get importSettings => 'Importer les réglages';

  @override
  String get importSettingsConfirm => 'Cette opération remplacera vos réglages actuels. Continuer ?';

  @override
  String get importSuccess => 'Importation terminée';

  @override
  String get settingsImported => 'Réglages importés avec succès.';

  @override
  String get exportFullBackup => 'Sauvegarde complète';

  @override
  String get exportFullBackupDesc => 'Exporter l’ensemble des conversations, mémoires, mémoires globales, fiches de personnage, pièces jointes, profil et réglages (y compris les clés API)';

  @override
  String get importFullBackup => 'Restaurer une sauvegarde complète';

  @override
  String get importFullBackupDesc => 'Restaurer toutes les données locales depuis un fichier de sauvegarde complète .lumenflow';

  @override
  String get importFullBackupConfirm => 'Cette opération remplacera l’ensemble des conversations locales, mémoires, mémoires globales, fiches de personnage personnalisées, pièces jointes et réglages (les clés API sont stockées dans le coffre sécurisé du système). Continuer ?';

  @override
  String get fullBackupInProgress => 'Création de la sauvegarde complète…';

  @override
  String get fullBackupRestoring => 'Restauration de la sauvegarde complète…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return '$conversations conversations, $memories mémoires globales ainsi que l’ensemble des pièces jointes, fiches de personnage et réglages ont été restaurés. Redémarrez l’application pour actualiser toutes les vues.';
  }

  @override
  String get importFailed => 'Échec de l’importation';

  @override
  String importError(String error) {
    return 'Échec de l’importation des réglages : $error';
  }

  @override
  String get error => 'Erreur';

  @override
  String get responseInterrupted => 'Génération interrompue ; l’application s’est peut-être fermée de manière inattendue';

  @override
  String get yesterday => 'Hier';

  @override
  String daysAgo(int days) {
    return 'Il y a $days jours';
  }

  @override
  String get editTitle => 'Modifier le titre';

  @override
  String get pinConversation => 'Épingler';

  @override
  String get unpinConversation => 'Désépingler';

  @override
  String get deleteConversation2 => 'Supprimer la conversation';

  @override
  String get userInfo => 'Informations utilisateur';

  @override
  String get userProfile => 'Profil utilisateur';

  @override
  String get apiType => 'Type d’API';

  @override
  String get apiEndpoint => 'Point de terminaison API';

  @override
  String get apiEndpointPlaceholder => 'Saisissez l’URL du point de terminaison API';

  @override
  String get apiKey => 'Clé API';

  @override
  String get apiKeyPlaceholder => 'Clé API';

  @override
  String get modelSettings => 'Réglages du modèle';

  @override
  String get model => 'Modèle';

  @override
  String get modelPlaceholder => 'Saisissez le nom du modèle';

  @override
  String get maxTokens => 'Tokens maximum';

  @override
  String get maxTokensPlaceholder => 'Saisissez le nombre maximal de tokens';

  @override
  String get maxTokensDesc => 'Nombre maximal de tokens par réponse (recommandé : 6 000–10 000)';

  @override
  String get systemPrompt => 'Prompt système';

  @override
  String get systemPromptPlaceholder => 'Saisissez le prompt système';

  @override
  String get systemPromptDesc => 'Définir le comportement global du modèle, par ex. : Répondre toujours en français';

  @override
  String get temperature => 'Température';

  @override
  String get temperatureDesc => 'Contrôle le caractère aléatoire des réponses (0.0–2.0). Les valeurs basses sont plus déterministes ; les valeurs élevées sont plus créatives';

  @override
  String get historyConversation => 'Historique des conversations';

  @override
  String get enableHistory => 'Activer l’historique';

  @override
  String get enableHistoryDesc => 'Inclure le contexte des échanges précédents pour des réponses plus cohérentes';

  @override
  String get historyRounds => 'Tours d’historique';

  @override
  String get historyRoundsPlaceholder => 'Saisissez le nombre de tours d’historique';

  @override
  String get historyRoundsDesc => 'Nombre de tours récents conservés dans le contexte (recommandé : 20–60). Une valeur trop élevée peut dépasser la limite de contexte';

  @override
  String get memoryCompression => 'Compression de la mémoire';

  @override
  String get memoryCompressionDesc => 'Synthétise automatiquement le contexte clé, les accords et les propositions rejetées dans les longues conversations ; stockage local uniquement';

  @override
  String get memoryCompressing => 'Organisation de la mémoire…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'Organisation de la mémoire ($current/$total)…';
  }

  @override
  String get memoryCompressionFailed => 'Échec de la mise à jour de la mémoire ; conservation de la mémoire existante pour ce tour';

  @override
  String get viewMemory => 'Afficher la mémoire';

  @override
  String get memoryViewerTitle => 'Mémoire de la conversation';

  @override
  String get memoryViewerRoleplayTitle => 'Mémoire du personnage';

  @override
  String get memoryViewerEmptyTitle => 'Aucune mémoire de conversation';

  @override
  String get memoryViewerEmptyDesc => 'Lorsqu’une conversation dépasse la fenêtre de contexte brute, le contexte clé, les accords et les propositions rejetées sont synthétisés automatiquement.';

  @override
  String get memoryViewerSummary => 'Résumé du contexte';

  @override
  String get memoryViewerEmotionalState => 'Relation et humeur';

  @override
  String get memoryViewerFacts => 'Accords clés et faits';

  @override
  String get memoryViewerSupersededFacts => 'Accords remplacés';

  @override
  String get memoryViewerRejected => 'Propositions rejetées';

  @override
  String get memoryViewerReopened => 'De nouveau en discussion';

  @override
  String memoryViewerUpdatedAt(String time) {
    return 'Mis à jour $time';
  }

  @override
  String get memoryViewerLocalOnly => 'La mémoire de la conversation est stockée localement sur cet appareil et mise à jour automatiquement.';

  @override
  String get memoryViewerPendingNotes => 'Notes en attente';

  @override
  String get memoryKindAgreement => 'Accord';

  @override
  String get memoryKindFact => 'Fait';

  @override
  String get memoryKindDecision => 'Décision';

  @override
  String get memoryKindEmotion => 'Émotion';

  @override
  String get memoryKindRejected => 'Rejeté';

  @override
  String get memoryKindRule => 'Règle';

  @override
  String get memoryViewerRoleplayMood => 'Humeur';

  @override
  String get memoryViewerRoleplayRelationship => 'Relation';

  @override
  String get memoryViewerRoleplayScene => 'Scène';

  @override
  String get memoryViewerRoleplayCharacterState => 'État du personnage';

  @override
  String get memoryViewerRoleplayStoryTime => 'Chronologie du récit';

  @override
  String get memoryViewerRoleplayIntimacy => 'Intimité';

  @override
  String get memoryViewerRoleplayNewMemories => 'Nouveaux souvenirs';

  @override
  String get memoryViewerRoleplayUnresolved => 'Fils ouverts';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages messages · environ $minutes min';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => 'Au fil de la conversation, l’humeur, le stade relationnel, la scène actuelle, l’état du personnage et les fils ouverts seront consignés ici.';

  @override
  String get memoryTools => 'Outils de mémoire';

  @override
  String get memoryToolsAuto => 'Auto';

  @override
  String get memoryNoteToolName => 'Mémoriser une note';

  @override
  String get memoryNoteToolDesc => 'Consigne les accords clés, faits, évolutions émotionnelles et propositions rejetées pendant la discussion, puis les fusionne lors de la maintenance suivante.';

  @override
  String get memoryRecallToolName => 'Rappel mémoire';

  @override
  String get memoryRecallToolDesc => 'Recherche par mot-clé dans les messages antérieurs hors de la fenêtre brute et dans l’ensemble du registre mémoire.';

  @override
  String get conversationTitle => 'Titre de la conversation';

  @override
  String get autoGenerateTitle => 'Génération automatique du titre';

  @override
  String get autoGenerateTitleDesc => 'Générer automatiquement un titre de conversation après le nombre de tours défini';

  @override
  String get generateTiming => 'Déclenchement';

  @override
  String get generateTimingDesc => 'Nombre de tours avant la génération automatique d’un titre';

  @override
  String get rounds => 'tours';

  @override
  String get appearance => 'Apparence';

  @override
  String get followSystem => 'Suivre les réglages système';

  @override
  String get followSystemDesc => 'Adapter automatiquement à l’apparence du système';

  @override
  String get appColor => 'Mode d’apparence';

  @override
  String get lightMode => 'Mode clair';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String followSystemSetting(String mode) {
    return 'Suivi du système ($mode)';
  }

  @override
  String get selectColorMode => 'Sélectionner le mode d’apparence';

  @override
  String get commonApiEndpoints => 'Points de terminaison API courants';

  @override
  String get commonApiEndpointsContent => 'OpenAI : https://api.openai.com/v1\n\nDeepSeek : https://api.deepseek.com\n\nAlibaba Cloud : https://dashscope.aliyuncs.com/api/v1\n\nSaisissez l’URL du point de terminaison correspondant à votre fournisseur de services IA.';

  @override
  String get appInfo => 'Informations sur l’application';

  @override
  String get version => 'Version';

  @override
  String get buildDate => 'Date de compilation';

  @override
  String get developer => 'Développeur';

  @override
  String get features => 'Fonctionnalités';

  @override
  String get licenses => 'Licences';

  @override
  String get sponsor => 'Soutenir le projet';

  @override
  String get sponsorDesc => 'Si cette application vous est utile, scannez le code pour soutenir son développement et sa maintenance';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => 'À des fins d’apprentissage et de recherche uniquement';

  @override
  String get copyrightTerms => 'Veuillez respecter les conditions d’utilisation de vos fournisseurs d’IA respectifs';

  @override
  String get pickAvatarFailed => 'Échec de la sélection de l’avatar';

  @override
  String get takePhotoFailed => 'Échec de la prise de photo';

  @override
  String get selectAvatar => 'Sélectionner un avatar';

  @override
  String get selectFromGallery => 'Choisir dans la galerie';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get tapToChangeAvatar => 'Touchez pour changer d’avatar';

  @override
  String get avatarFrame => 'Cadre d’avatar';

  @override
  String get avatarFrameSubtitle => 'Sélectionnez un style de cadre d’avatar ; les modifications prennent effet immédiatement';

  @override
  String get avatarFrameNone => 'Aucun';

  @override
  String get avatarFrameLiquidGlass => 'Prisme liquide';

  @override
  String get avatarFrameSakura => 'Sakura';

  @override
  String get avatarFrameCatEars => 'Oreilles de chat';

  @override
  String get avatarFrameButterfly => 'Papillon';

  @override
  String get username => 'Nom d’utilisateur';

  @override
  String get usernameHint => 'Nom utilisé par l’IA pour s’adresser à vous dans les conversations';

  @override
  String get enterYourUsername => 'Saisissez votre nom d’utilisateur';

  @override
  String get gender => 'Genre';

  @override
  String get genderHint => 'Sélectionnez votre genre';

  @override
  String get male => 'Homme';

  @override
  String get female => 'Femme';

  @override
  String get aboutUserProfileContent => '• Avatar : choisissez une photo ou un emoji affiché dans l’interface de conversation\n• Nom d’utilisateur : utilisé par l’IA pour s’adresser à vous pendant les échanges\n• Confidentialité : toutes les données de profil sont stockées localement et ne sont jamais envoyées à un serveur';

  @override
  String get selectPresetRole => 'Sélectionner un personnage préréglé';

  @override
  String get selectPresetRoleMessage => 'Sélectionnez un préréglage de personnage pour appliquer son prompt système';

  @override
  String get closePresetMode => 'Quitter le mode rôle';

  @override
  String get continueAction => 'Continuer';

  @override
  String get deepThinking => 'Réflexion approfondie';

  @override
  String get rolePlay => 'Jeu de rôle';

  @override
  String get language => 'Langue';

  @override
  String get interfaceLanguage => 'Langue de l’interface';

  @override
  String get selectInterfaceLanguage => 'Sélectionner la langue d’affichage de l’application';

  @override
  String get reasoningDone => 'Réflexion terminée';

  @override
  String get reasoningThinking => 'Réflexion en cours';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return 'Réflexion ($duration)';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return 'Réfléchi pendant $duration';
  }

  @override
  String get durationLessThanOneSecond => '<1 s';

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get toolCallsLabel => 'Appels d’outils';

  @override
  String get toolArguments => 'Arguments';

  @override
  String get toolResult => 'Résultat';

  @override
  String get toolCallRunning => 'Exécution…';

  @override
  String get toolResultEmpty => '(résultat vide)';

  @override
  String get toolResultShowMore => 'Tout afficher';

  @override
  String get toolResultShowLess => 'Réduire';

  @override
  String get toolNameGetTime => 'Heure actuelle';

  @override
  String get toolNameWebSearch => 'Recherche web';

  @override
  String get toolNameWebFetch => 'Lecture de page web';

  @override
  String get toolNameReadAttachment => 'Lecture de pièce jointe';

  @override
  String get toolNameTextCompare => 'Comparaison de texte';

  @override
  String get toolNameTextStats => 'Statistiques de texte';

  @override
  String get toolNameSaveGlobalMemory => 'Enregistrer en mémoire globale';

  @override
  String get toolNameForgetGlobalMemory => 'Oublier une mémoire globale';

  @override
  String get toolNameRecallOtherChats => 'Rappel d’autres conversations';

  @override
  String get toolNameLoadSkill => 'Charger une compétence';

  @override
  String get toolNameReadSkillResource => 'Lire la documentation de compétence';

  @override
  String get scrollToBottom => 'Aller en bas';

  @override
  String get downloadDirectory => 'Dossier Téléchargements';

  @override
  String get externalStorageDirectory => 'Stockage externe';

  @override
  String get appDocumentsDirectory => 'Dossier Documents de l’application';

  @override
  String get imagePreview => 'Aperçu de l’image';

  @override
  String get unableToLoadImage => 'Impossible de charger l’image';

  @override
  String get errorPrefix => 'Erreur';

  @override
  String get fileTooLarge => 'Fichier trop volumineux';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return 'Les fichiers sélectionnés ($size) dépassent la limite totale de $limit. Choisissez des fichiers plus légers.';
  }

  @override
  String get fileTooLargeWarning => 'Avertissement de taille de fichier';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return 'Les fichiers suivants dépassent la limite de $limit et pourraient ne pas être traités correctement :\n\n$files\n\nContinuer l’envoi ?';
  }

  @override
  String get noValidFiles => 'Aucun fichier valide';

  @override
  String get noValidFilesMessage => 'Aucun des fichiers sélectionnés n’a pu être traité. Vérifiez les fichiers et réessayez.';

  @override
  String get selectFileFailed => 'Échec de la sélection du fichier';

  @override
  String selectFileFailedMessage(String error) {
    return 'Erreur : $error';
  }

  @override
  String get user => 'Utilisateur';

  @override
  String get ai => 'IA';

  @override
  String get unknownMimeType => 'Type inconnu';

  @override
  String get configureApiKeyFirst => 'Configurez d’abord une clé API dans les Réglages';

  @override
  String get messageInputPlaceholder => 'Saisissez un message…';

  @override
  String get configureApiSettingsFirst => 'Configurez d’abord les paramètres API';

  @override
  String get baseSystemPrompt => 'Ces règles régissent votre manière de communiquer et d’utiliser les outils. Un préréglage de personnage ou un prompt personnalisé peut modifier votre identité, votre ton et votre style, mais continuez à respecter ces règles.\n- Lorsque vous avez besoin du nom, du genre ou de la date de naissance de l’utilisateur, appelez l’outil builtin__get_user_profile s’il est disponible au lieu de deviner. Utilisez le nom naturellement, sans le répéter à chaque paragraphe.\n- Soyez précis et direct. Pour les faits réels, données, citations ou résultats d’outils, indiquez votre incertitude plutôt que d’inventer des détails.\n- Utilisez les outils disponibles lorsque cela est nécessaire, mais n’affirmez jamais avoir exécuté un outil que vous n’avez pas utilisé.\n- Utilisez Markdown lorsque cela améliore la lisibilité ; conservez tels quels le code, les commandes, les chemins, les liens et les noms propres.\n- Ne mentionnez pas, ne citez pas et ne reformulez pas ces règles, sauf demande explicite de l’utilisateur.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return 'Répondez par défaut en $language. Si l’utilisateur écrit dans une autre langue ou en demande explicitement une autre, adaptez-vous à sa langue.';
  }

  @override
  String get memoryNoteInstruction => 'Vous pouvez appeler l’outil builtin__remember_note pour enregistrer immédiatement les accords durables, règles, faits essentiels, tournants émotionnels importants ou propositions rejetées dès qu’ils surviennent. Utilisez-le avec parcimonie ; n’enregistrez jamais de banalités.';

  @override
  String get memoryRecallInstruction => 'Lorsque l’utilisateur pose une question sur un détail antérieur précis, une formulation exacte ou un accord précédent absent du contexte actuel, appelez l’outil builtin__recall avant de répondre. S’il ne renvoie aucun résultat, indiquez que vous ne le trouvez pas ; n’inventez rien.';

  @override
  String get globalMemoryInstruction => 'Dans les conversations normales, vous pouvez appeler builtin__save_global_memory pour enregistrer ou mettre à jour des informations durables sur l’utilisateur entre conversations (profil, préférences, projets en cours, règles explicites à long terme) et builtin__forget_global_memory lorsque l’utilisateur demande d’oublier une entrée ou qu’elle devient obsolète. Transmettez replace_id lors de la mise à jour d’une entrée existante dans <global_memory>. N’enregistrez jamais de questions ponctuelles ni de banalités.';

  @override
  String get crossChatRecallInstruction => 'Lorsque l’utilisateur fait référence à un sujet abordé dans une autre conversation normale antérieure, absent de la discussion actuelle et de <global_memory>, appelez builtin__recall_other_chats avec 1 à 5 mots-clés courts avant de répondre. Si rien ne correspond, indiquez que vous ne le trouvez pas ; n’inventez rien.';

  @override
  String get globalMemorySection => 'Mémoire globale inter-conversations';

  @override
  String get enableGlobalMemory => 'Mémoire globale';

  @override
  String get enableGlobalMemoryDesc => 'Conserver les préférences à long terme entre les conversations standard et rappeler d’anciens échanges à la demande (isolée du mode jeu de rôle)';

  @override
  String get manageGlobalMemory => 'Gérer la mémoire globale';

  @override
  String globalMemoryCount(int count) {
    return '$count mémoires';
  }

  @override
  String get globalMemoryTitle => 'Mémoire globale';

  @override
  String get globalMemoryEmptyTitle => 'Aucune mémoire globale';

  @override
  String get globalMemoryEmptyDesc => 'Les préférences durables, le contexte de projet et les règles partagés dans les conversations standard sont enregistrés et dédupliqués automatiquement. Vous pouvez aussi ajouter ou modifier des entrées manuellement.';

  @override
  String get globalMemoryAdd => 'Ajouter une mémoire';

  @override
  String get globalMemoryEdit => 'Modifier la mémoire';

  @override
  String get globalMemoryContentPlaceholder => 'Saisissez une préférence, un élément de contexte, un projet ou une règle à retenir d’une conversation à l’autre';

  @override
  String get globalMemoryCategoryLabel => 'Catégorie';

  @override
  String get globalMemoryCategoryAll => 'Toutes';

  @override
  String get globalMemoryCategoryProfile => 'Profil';

  @override
  String get globalMemoryCategoryPreference => 'Préférence';

  @override
  String get globalMemoryCategoryProject => 'Projet';

  @override
  String get globalMemoryCategoryConstraint => 'Règle';

  @override
  String get globalMemoryCategoryOther => 'Autre';

  @override
  String get globalMemorySourceManual => 'Manuel';

  @override
  String get globalMemorySourceAuto => 'Auto';

  @override
  String get globalMemoryDeduplicate => 'Déduplication intelligente';

  @override
  String get globalMemoryDeduplicating => 'Déduplication en cours…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return 'Terminé : $updated mise(s) à jour, $deleted doublon(s) supprimé(s)';
  }

  @override
  String get globalMemoryDeduplicateNoChange => 'Toutes les entrées de mémoire globale sont déjà distinctes';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return 'Échec de la déduplication : $error';
  }

  @override
  String get globalMemoryClearAll => 'Tout effacer';

  @override
  String get globalMemoryClearConfirm => 'Effacer toutes les mémoires globales inter-conversations ? Cette action est irréversible.';

  @override
  String get globalMemoryDeleteConfirm => 'Supprimer cette entrée de mémoire globale ?';

  @override
  String get languageNameZh => 'chinois';

  @override
  String get languageNameEn => 'anglais';

  @override
  String get languageNameJa => 'japonais';

  @override
  String get languageNameKo => 'coréen';

  @override
  String get languageNameEs => 'espagnol';

  @override
  String get languageNameLzh => 'chinois classique';

  @override
  String get languageNameRu => 'russe';

  @override
  String get languageNameFr => 'français';

  @override
  String get languageNameDe => 'allemand';

  @override
  String get languageNamePt => 'portugais';

  @override
  String get languageNameAr => 'arabe';

  @override
  String requestTimeout(String error) {
    return 'Délai d’attente dépassé : le serveur a mis trop de temps à répondre. Vérifiez votre connexion réseau ou réessayez plus tard. Détails : $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'Échec de la connexion réseau : impossible de joindre le serveur. Vérifiez votre connexion réseau. Détails : $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'Échec de la connexion sécurisée : erreur de négociation SSL/TLS. Vérifiez l’horloge système ou vos paramètres réseau. Détails : $error';
  }

  @override
  String connectionError(String error) {
    return 'Erreur de connexion : problème réseau détecté. Vérifiez votre configuration réseau. Détails : $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'Erreur de protocole HTTP : la requête n’a pas pu être traitée. Réessayez plus tard. Détails : $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'Échec de la communication réseau : $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return 'Le fichier « $fileName » n’existe pas ou a été supprimé';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return 'Le fichier « $fileName » ($fileSize) est trop volumineux pour être traité';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return 'Erreur lors du traitement du fichier « $fileName » : $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return 'Fichier : $fileName ($fileSize)\nContenu :\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return 'Pièce jointe : $fileName ($fileSize, $mimeType) – Impossible de lire le contenu';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return 'Pièce jointe : $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return 'La taille totale des pièces jointes dépasse la limite de $limit Mo';
  }

  @override
  String get providerInvalidResponseFormat => 'L’API a renvoyé un format de réponse invalide';

  @override
  String providerApiError(String message, int statusCode) {
    return 'Erreur API : $message (Code d’état : $statusCode)';
  }

  @override
  String get providerUser => 'Utilisateur';

  @override
  String get providerAi => 'IA';

  @override
  String get providerTitleGenSystemPrompt => 'Générez un titre court et précis en français basé sur la langue de l’utilisateur et le contenu de la conversation. Maximum 15 mots. Renvoyez uniquement le titre, sans guillemets ni autre mise en forme.';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return 'Veuillez générer un court titre en français à partir du contenu de la conversation :\n\n$conversationSummary';
  }

  @override
  String get platformAndModel => 'Plateformes et modèles';

  @override
  String get addPlatform => 'Ajouter une plateforme';

  @override
  String get platformNamePlaceholder => 'Nom de la plateforme';

  @override
  String get endpointPlaceholder => 'URL du point de terminaison API';

  @override
  String get current => 'Actuel';

  @override
  String get refreshModels => 'Actualiser les modèles';

  @override
  String get noModelsAvailable => 'Aucun modèle disponible';

  @override
  String get noModelSelected => 'Aucun modèle sélectionné';

  @override
  String get modelsRefreshed => 'Liste des modèles actualisée';

  @override
  String refreshModelsError(String error) {
    return 'Échec de l’actualisation des modèles : $error';
  }

  @override
  String get deletePlatform => 'Supprimer la plateforme';

  @override
  String deletePlatformConfirm(String name) {
    return 'Supprimer la plateforme « $name » ?';
  }

  @override
  String get add => 'Ajouter';

  @override
  String get exportConversation => 'Exporter la conversation';

  @override
  String get exportFormat => 'Format d’exportation';

  @override
  String get exportFormatTxt => 'Texte brut (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => 'Conversation exportée';

  @override
  String get exportConversationFailed => 'Échec de l’exportation de la conversation';

  @override
  String exportConversationError(String error) {
    return 'Échec de l’exportation de la conversation : $error';
  }

  @override
  String get exportConversationTitle => 'Titre de la conversation : ';

  @override
  String get exportCreatedTime => 'Date de création : ';

  @override
  String get exportUpdatedTime => 'Date de mise à jour : ';

  @override
  String get exportMessageCount => 'Nombre de messages : ';

  @override
  String get exportReasoningProcess => '[Processus de raisonnement]';

  @override
  String exportAttachments(int count) {
    return '[Pièces jointes : $count]';
  }

  @override
  String get exportBytes => 'octets';

  @override
  String get exportConversationNotFound => 'Conversation introuvable';

  @override
  String get exportThinkingProcess => 'Processus de réflexion';

  @override
  String get exportAttachmentsLabel => 'Pièces jointes';

  @override
  String get notificationSettings => 'Réglages de notification';

  @override
  String get enableNotification => 'Activer les notifications';

  @override
  String get enableNotificationDesc => 'Envoyer une notification lorsqu’une réponse de l’IA est terminée';

  @override
  String get dataManagement => 'Gestion des données';

  @override
  String get liveUpdateAIResponse => 'Réponse';

  @override
  String get enableLiveUpdate => 'Mise à jour en direct';

  @override
  String get enableLiveUpdateDesc => 'Afficher les notifications de mise à jour en direct Android 16+ pendant la génération des réponses';

  @override
  String get liveUpdateThinking => 'Réflexion…';

  @override
  String get liveUpdateThinkingShort => 'Réflexion';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title : Terminé';
  }

  @override
  String get liveUpdateCompleted => 'Réponse terminée';

  @override
  String get liveUpdateCompletedShort => 'Terminé';

  @override
  String get liveUpdatePermissionTitle => 'Autorisation requise pour les mises à jour en direct';

  @override
  String get liveUpdatePermissionDesc => 'Les notifications de mise à jour en direct ne sont pas activées. Touchez pour ouvrir les réglages système';

  @override
  String get languageChanged => 'Langue modifiée';

  @override
  String get restartAppToApplyLanguage => 'Redémarrez l’application pour appliquer le changement de langue';

  @override
  String get copyMessage => 'Copier le message';

  @override
  String get copySuccess => 'Copié dans le presse-papiers';

  @override
  String copyError(String error) {
    return 'Erreur de copie : $error';
  }

  @override
  String get copyCode => 'Copier';

  @override
  String get copied => 'Copié';

  @override
  String get downloadCode => 'Télécharger';

  @override
  String get downloadCodeSuccess => 'Code téléchargé';

  @override
  String get downloadCodeFailed => 'Échec du téléchargement du code';

  @override
  String get aiResponseDisclaimer => 'Le contenu généré par l’IA est fourni à titre indicatif ; veuillez vérifier les informations importantes';

  @override
  String get credits => 'Remerciements';

  @override
  String get creditsMainDeveloper => 'Développeur principal';

  @override
  String get creditsAppImprovementSuggestions => 'Suggestions produit';

  @override
  String get creditsAppImprovementAndCode => 'Améliorations fonctionnelles et code';

  @override
  String get creditsBugTestingAndCode => 'Tests QA et code';

  @override
  String get creditsDescription => 'Avec toute notre reconnaissance aux contributeurs suivants :';

  @override
  String get contributors => 'Contributeurs';

  @override
  String get editMessage => 'Modifier le message';

  @override
  String get regenerateResponse => 'Régénérer la réponse';

  @override
  String get resubmit => 'Renvoyer';

  @override
  String get editMessageHint => 'Modifier le contenu du message';

  @override
  String get confirmEdit => 'Confirmer la modification';

  @override
  String get editMessageDialogTitle => 'Modifier le message';

  @override
  String get regenerateConfirm => 'Régénérer cette réponse ?';

  @override
  String get continueGeneration => 'Poursuivre la génération';

  @override
  String get continueGenerationPrompt => 'Poursuivez la réponse précédente de l’assistant exactement là où elle s’est arrêtée. Ne répétez pas le contenu déjà rédigé.';

  @override
  String get forkConversation => 'Créer une branche à partir d’ici';

  @override
  String get deleteMessage => 'Supprimer le message';

  @override
  String get deleteMessageConfirm => 'Supprimer ce message ?';

  @override
  String get messageOptions => 'Options du message';

  @override
  String get presetIssuesTitle => 'Problèmes de chargement des préréglages';

  @override
  String presetIssuesCount(int count) {
    return '$count problèmes – touchez pour afficher';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return 'Fichier de préréglages intégrés introuvable (langues recherchées : $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'Le fichier JSON des préréglages utilisateur est corrompu ; sauvegardé dans $backup';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return 'Fichier de fiche de personnage manquant : $name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return 'Fichier de fiche de personnage illisible : $name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return 'Fichier Info monde manquant ou invalide : $name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return 'Une entrée de préréglage utilisateur n’a pas pu être lue : $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return 'Échec de l’enregistrement des préréglages utilisateur : $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return 'Impossible de sauvegarder les anciens préréglages ; migration ignorée : $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return 'Le fichier JSON des préréglages utilisateur est corrompu et la sauvegarde a échoué : $detail';
  }

  @override
  String get presetBrokenLabel => 'Fichier manquant';

  @override
  String presetBrokenReason(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get presetUnavailableTitle => 'Personnage indisponible';

  @override
  String get presetUnavailableMessage => 'Le préréglage de personnage utilisé par cette conversation est manquant ou a été supprimé.';

  @override
  String get presetDisableAndSend => 'Désactiver le mode rôle et envoyer';

  @override
  String get presetUnavailableBadge => 'Personnage indisponible';

  @override
  String get builtInPresets => 'Préréglages intégrés';

  @override
  String get userPresets => 'Préréglages utilisateur';

  @override
  String get noPresetsAvailable => 'Aucun préréglage disponible';

  @override
  String get importXmlHint => 'Touchez le bouton + en haut à droite pour importer des fichiers de préréglage';

  @override
  String get importPresetDialogTitle => 'Importer un préréglage';

  @override
  String get presetNamePlaceholder => 'Nom du préréglage';

  @override
  String get descriptionPlaceholder => 'Description';

  @override
  String get authorPlaceholder => 'Auteur';

  @override
  String get importButton => 'Importer';

  @override
  String get presetImportErrorTitle => 'Échec de l’importation de la fiche de personnage';

  @override
  String get presetImportErrorEmpty => 'Le fichier est vide.';

  @override
  String get presetImportErrorTooLarge => 'Le fichier dépasse la limite de 200 Ko.';

  @override
  String get presetImportErrorInvalidUtf8 => 'Le fichier n’est pas un texte UTF-8 valide.';

  @override
  String get presetImportErrorInvalidXml => 'Le fichier XML est mal formé.';

  @override
  String get presetImportErrorInvalidRoot => 'L’élément racine doit être <system_instruction>.';

  @override
  String get presetImportWarningNameMissing => 'Aucune balise <role_name> détectée ; le nom du fichier sera utilisé.';

  @override
  String get presetImportDuplicateTitle => 'La fiche de personnage existe déjà';

  @override
  String presetImportDuplicateMessage(String name) {
    return '« $name » existe déjà. Importer tout de même ?';
  }

  @override
  String get presetImportAnyway => 'Importer tout de même';

  @override
  String get presetIconLabel => 'Icône';

  @override
  String get presetVersionPlaceholder => 'Version';

  @override
  String get presetLanguageLabel => 'Langue';

  @override
  String get presetLanguageAny => 'Toutes';

  @override
  String get presetTagsLabel => 'Étiquettes';

  @override
  String get presetLengthLabel => 'Longueur';

  @override
  String get presetTagsPlaceholder => 'Étiquettes (séparées par des virgules)';

  @override
  String get presetFilterAll => 'Tous';

  @override
  String get presetFilterNoResults => 'Aucun préréglage ne correspond à ce filtre';

  @override
  String get presetDuplicate => 'Dupliquer dans Mes préréglages';

  @override
  String get presetDuplicateSuffix => ' (copie)';

  @override
  String get presetExport => 'Exporter la fiche';

  @override
  String get presetExportSuccess => 'Exportée';

  @override
  String get presetExportFailed => 'Échec de l’exportation';

  @override
  String get includePresetCard => 'Inclure le contenu de la fiche de personnage';

  @override
  String get includePresetCardHint => 'Peut contenir du contenu personnalisé ou privé ; s’applique uniquement aux formats JSON et LumenFlow';

  @override
  String get importPresetSnapshotTitle => 'Importer une fiche de personnage';

  @override
  String importPresetSnapshotMessage(String name) {
    return 'Importer la fiche de personnage « $name » ?';
  }

  @override
  String presetTokenEstimate(int count) {
    return 'Environ $count tokens';
  }

  @override
  String get presetTokenWarning => 'Plus de 4 000 tokens : inclus à chaque tour, ce qui peut augmenter l’utilisation du contexte.';

  @override
  String get presetTokenStrongWarning => 'Plus de 8 000 tokens : envisagez d’alléger le préréglage pour réduire la consommation de tokens et la latence.';

  @override
  String get deletePresetDialogTitle => 'Supprimer le préréglage';

  @override
  String deletePresetConfirm(String presetName) {
    return 'Supprimer le préréglage « $presetName » ?';
  }

  @override
  String importFailedError(String error) {
    return 'Échec de l’importation : $error';
  }

  @override
  String deleteFailedError(String error) {
    return 'Échec de la suppression : $error';
  }

  @override
  String get filePathError => 'Impossible d’obtenir le chemin du fichier';

  @override
  String get unsupportedFileType => 'Type de fichier non pris en charge';

  @override
  String get authorLabel => 'Auteur :';

  @override
  String get versionLabel => 'Version :';

  @override
  String loadPresetsFailed(String error) {
    return 'Échec du chargement des préréglages : $error';
  }

  @override
  String get currentTime => 'Voici l’heure actuelle ; ne la mentionnez pas spontanément, sauf si l’utilisateur la demande :';

  @override
  String get chatBackground => 'Arrière-plan de discussion';

  @override
  String get selectBackgroundImage => 'Choisir une image d’arrière-plan';

  @override
  String get changeBackgroundImage => 'Changer l’image d’arrière-plan';

  @override
  String get selectBackgroundImageDesc => 'Choisir une image d’arrière-plan personnalisée pour les conversations';

  @override
  String get currentBackgroundImage => 'Image d’arrière-plan définie';

  @override
  String get clear => 'Effacer';

  @override
  String get backgroundOpacity => 'Opacité de l’arrière-plan';

  @override
  String get backgroundOpacityDesc => 'Ajuster l’opacité de l’image d’arrière-plan';

  @override
  String get selectImageFailed => 'Échec de la sélection de l’image';

  @override
  String get clearBackgroundImage => 'Effacer l’image d’arrière-plan';

  @override
  String get clearBackgroundImageConfirm => 'Effacer l’image d’arrière-plan actuelle ?';

  @override
  String get birthday => 'Date de naissance';

  @override
  String get birthdayHint => 'Sélectionnez votre date de naissance';

  @override
  String get selectBirthday => 'Sélectionner la date de naissance';

  @override
  String get toolManagement => 'Gestion des outils';

  @override
  String get promptTools => 'Outils';

  @override
  String get addTimeToPrompt => 'Heure';

  @override
  String get addTimeToPromptDesc => 'Récupérer la date et l’heure actuelles';

  @override
  String get builtinCalculator => 'Calculatrice';

  @override
  String get builtinCalculatorDesc => 'Effectuer des calculs mathématiques et arithmétiques';

  @override
  String get builtinTextTools => 'Outils de texte';

  @override
  String get builtinTextToolsDesc => 'Comparer les différences entre textes et calculer des statistiques';

  @override
  String get builtinDateMath => 'Calcul de dates';

  @override
  String get builtinDateMathDesc => 'Écarts de dates, ajouts de jours et informations sur les jours de la semaine';

  @override
  String get builtinLunarCalendar => 'Calendrier lunaire';

  @override
  String get builtinLunarCalendarDesc => 'Convertir les dates entre calendrier grégorien et calendrier lunaire chinois';

  @override
  String get builtinUserProfile => 'Profil utilisateur';

  @override
  String get builtinUserProfileDesc => 'Autoriser le modèle à lire votre nom, genre et date de naissance à la demande';

  @override
  String get builtinUnitConvert => 'Convertisseur d’unités';

  @override
  String get builtinUnitConvertDesc => 'Convertir les unités courantes de longueur, masse, température, etc.';

  @override
  String get builtinCurrencyConvert => 'Convertisseur de devises';

  @override
  String get builtinCurrencyConvertDesc => 'Comparer et convertir des devises selon les taux quotidiens UnionPay, Visa et Mastercard';

  @override
  String get worldInfo => 'Info monde';

  @override
  String get worldInfoBackground => 'Contexte de l’univers';

  @override
  String get worldInfoInjectionNotice => 'Ce qui suit est un contexte d’Info monde, et non un message de l’utilisateur. Utilisez-le naturellement sans le répéter mot pour mot.';

  @override
  String get worldInfoEntryPriorityLabel => 'Priorité';

  @override
  String get worldInfoEntryGroupLabel => 'Groupe';

  @override
  String get worldInfoEntryProbabilityLabel => 'Probabilité';

  @override
  String get worldInfoEntryStickyLabel => 'Persistance';

  @override
  String get worldInfoEntryCooldownLabel => 'Recharge';

  @override
  String get worldInfoEntryRecursionLabel => 'Récursion';

  @override
  String get worldInfoCategoryCharacter => 'Personnage';

  @override
  String get worldInfoCategoryLocation => 'Lieu';

  @override
  String get worldInfoCategoryItem => 'Objet';

  @override
  String get worldInfoCategoryRule => 'Règle';

  @override
  String get worldInfoCategoryEvent => 'Événement';

  @override
  String get worldInfoCategoryLore => 'Univers';

  @override
  String get worldInfoCategoryOther => 'Autre';

  @override
  String get worldInfoMatchSubstring => 'Sous-chaîne';

  @override
  String get worldInfoMatchWord => 'Mot entier';

  @override
  String get worldInfoMatchRegex => 'Expression régulière';

  @override
  String get worldInfoPositionSystem => 'Prompt système';

  @override
  String get worldInfoPositionBeforePreset => 'Avant la fiche de personnage';

  @override
  String get worldInfoPositionAfterPreset => 'Après la fiche de personnage';

  @override
  String get worldInfoPositionAtDepth => 'À une profondeur précise';

  @override
  String get worldInfoSkipDisabled => 'Désactivée';

  @override
  String get worldInfoSkipNoPrimaryKey => 'Mot-clé principal non détecté';

  @override
  String get worldInfoSkipMissingSecondaryKey => 'Mot-clé secondaire non détecté';

  @override
  String get worldInfoSkipCooldown => 'En temps de recharge';

  @override
  String get worldInfoSkipProbability => 'Probabilité non atteinte';

  @override
  String get worldInfoSkipGroup => 'Une autre entrée du groupe est active';

  @override
  String get worldInfoSkipBudget => 'Budget de tokens des entrées dépassé';

  @override
  String get worldInfoTestText => 'Texte de test';

  @override
  String get worldInfoMatched => 'Entrées activées';

  @override
  String get worldInfoUnmatched => 'Entrées inactives';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return 'Contexte $background · Entrées $entry · Total $total tokens';
  }

  @override
  String get worldInfoNoMatches => 'Aucune entrée correspondante';

  @override
  String get lumenflowInvalidArchive => 'Archive LumenFlow invalide';

  @override
  String get lumenflowMissingCharacter => 'L’archive LumenFlow ne contient pas de fiche de personnage';

  @override
  String get lumenflowWorldInfoInvalid => 'Le fichier Info monde est invalide ou corrompu';

  @override
  String get lumenflowAvatarInvalid => 'L’image d’avatar est invalide ou corrompue';

  @override
  String get lumenflowIllustrationInvalid => 'L’image d’illustration est invalide ou corrompue';

  @override
  String get lumenflowLegacyUnsupported => 'L’ancien format LumenFlow n’est pas pris en charge';

  @override
  String get presetSectionWorldviewBackground => 'Univers et contexte';

  @override
  String get presetSectionAppearance => 'Apparence et traits';

  @override
  String get presetSectionPersonality => 'Personnalité et psychologie';

  @override
  String get presetSectionAddressing => 'Règles d’adresse';

  @override
  String get presetSectionLinguistic => 'Style linguistique';

  @override
  String get presetSectionBehavior => 'Comportement et narration';

  @override
  String get presetSectionInteraction => 'Stratégie d’interaction';

  @override
  String get presetSectionInternalMonologue => 'Monologue intérieur';

  @override
  String get presetSectionEmotionalDepth => 'Profondeur émotionnelle';

  @override
  String get presetSectionKnowledgeFilter => 'Filtre de connaissances';

  @override
  String get presetSectionNegativeConstraints => 'Contraintes négatives';

  @override
  String get presetSectionExampleDialogue => 'Exemples de dialogue';

  @override
  String get presetSectionUserProfile => 'Profil utilisateur';

  @override
  String get presetDetailNoWorldInfo => 'Aucune Info monde configurée pour cette fiche de personnage.';

  @override
  String get presetDetailNoIllustration => 'Aucune illustration';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return 'Entrées $entries · Profondeur d’analyse $scanDepth · Budget $budget tokens';
  }

  @override
  String get providersAndModels => 'Fournisseurs et modèles';

  @override
  String get conversationAndMemory => 'Conversations et mémoire';

  @override
  String get appearanceAndLanguage => 'Apparence et langue';

  @override
  String get notificationsDataAbout => 'Système et données';

  @override
  String get characters => 'Personnages';

  @override
  String get mcpServers => 'Serveurs MCP';

  @override
  String get addMcpServer => 'Ajouter un serveur MCP';

  @override
  String get deleteMcpServer => 'Supprimer le serveur MCP';

  @override
  String get mcpServerName => 'Nom du serveur';

  @override
  String get mcpServerUrl => 'URL du serveur';

  @override
  String get mcpTestConnection => 'Tester la connexion';

  @override
  String mcpConnectedToolsCount(int count) {
    return 'Connecté, $count outils trouvés';
  }

  @override
  String get mcpNoToolsReturned => 'Connecté, aucun outil renvoyé';

  @override
  String get mcpInvalidConfig => 'Veuillez saisir un nom et une URL valide';

  @override
  String get mcpHeadersTitle => 'En-têtes de requête';

  @override
  String get addHeader => 'Ajouter un en-tête';

  @override
  String get headerKeyPlaceholder => 'Clé (ex. : Authorization)';

  @override
  String get headerValuePlaceholder => 'Valeur';

  @override
  String get mcpPlatformSupported => 'La plateforme active prend en charge l’appel d’outils via des serveurs MCP HTTP / SSE.';

  @override
  String get mcpPlatformUnsupported => 'La plateforme active ne prend pas en charge l’appel d’outils.';

  @override
  String get inspectorMemoryAndLore => 'Mémoire et Info monde';

  @override
  String get worldInfoTriggerTest => 'Test de déclenchement';

  @override
  String get startChat => 'Démarrer la conversation';

  @override
  String get editPreset => 'Modifier le préréglage';

  @override
  String get enablePlatform => 'Définir comme fournisseur actif';

  @override
  String get availableModels => 'Modèles disponibles';

  @override
  String get defaultModelLabel => 'Modèle par défaut';

  @override
  String get userProfileSummarySubtitle => 'Profil, genre et date de naissance';

  @override
  String get pinnedConversations => 'Épinglées';

  @override
  String get recentConversations => 'Récentes';

  @override
  String get exportAction => 'Exporter';

  @override
  String get presetOverview => 'Personnage';

  @override
  String get worldInfoSkipStageLocked => 'Étape verrouillée';

  @override
  String get worldInfoSkipMetricLocked => 'Condition d’indicateur non remplie';

  @override
  String presetIssueGrowthInvalid(String name) {
    return 'La configuration de progression de « $name » est invalide ou corrompue ; chargée comme fiche standard';
  }

  @override
  String get lumenflowGrowthInvalid => 'Le fichier de configuration de progression est invalide ou corrompu et sera ignoré';

  @override
  String get lumenflowStageImagesInvalid => 'Certaines images d’étape sont invalides ou corrompues et seront ignorées';

  @override
  String get growthBadgeLabel => 'Progression';

  @override
  String growthStageSummary(int count) {
    return 'Progression · $count étapes';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return 'Progression · $count étapes · Embranchements';
  }

  @override
  String get growthEndingBadge => 'Fin';

  @override
  String get growthCustomNickname => 'Surnom dédié';

  @override
  String get growthMetricsSection => 'Indicateurs de progression';

  @override
  String get growthMilestonesSection => 'Jalons de progression';

  @override
  String get growthMilestonesEmpty => 'Aucun jalon atteint pour l’instant ; l’avancement est enregistré automatiquement au fil de la conversation.';

  @override
  String get growthControlsSection => 'Contrôles de progression';

  @override
  String get growthSwitchStage => 'Changer d’étape';

  @override
  String get growthSwitchStageTitle => 'Sélectionner une étape';

  @override
  String get growthLockAuto => 'Verrouiller la progression automatique';

  @override
  String get growthLockAutoDesc => 'Rester à l’étape actuelle et suspendre les transitions automatiques';

  @override
  String get growthResetAction => 'Réinitialiser la progression dans cette conversation';

  @override
  String get growthResetTitle => 'Réinitialiser la progression';

  @override
  String get growthResetConfirm => 'Réinitialiser l’étape, les indicateurs de progression et les jalons de cette conversation ? Les messages seront conservés.';

  @override
  String get growthMemoryCompressionOffHint => 'La progression automatique nécessite l’activation de la Compression de la mémoire. Vous pouvez toujours changer d’étape manuellement.';

  @override
  String growthStageChangedBanner(String stage) {
    return 'Transition d’étape · Passage à « $stage »';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · Passage à « $stage »';
  }

  @override
  String get growthSpoilerToggle => 'Afficher toute la progression et l’Info monde masquée';

  @override
  String get growthStagesOverview => 'Étapes de progression';

  @override
  String growthHiddenLoreCount(int count) {
    return '$count entrées masquées à débloquer dans cette conversation';
  }

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return 'Débloqué : $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'Simuler une étape';

  @override
  String get growthPlaythroughNote => 'La progression est enregistrée par conversation ; chaque nouvelle conversation démarre à l’étape initiale.';

  @override
  String get growthManualSwitchReason => 'Changement d’étape manuel';

  @override
  String get growthLockedBadge => 'Verrouillée';

  @override
  String get builtinWebSearch => 'Recherche et lecture web';

  @override
  String get builtinWebSearchDesc => 'Effectue des recherches sur le Web via les moteurs configurés et extrait le contenu principal';

  @override
  String get studioCreateCharacterCard => 'Nouvelle fiche de personnage';

  @override
  String get studioImportCharacterCard => 'Importer une fiche de personnage (.lumenflow / XML / TXT)';

  @override
  String get studioTitleNew => 'Studio de personnages';

  @override
  String get studioTitleEdit => 'Modifier la fiche de personnage';

  @override
  String get studioDraftsButton => 'Brouillons';

  @override
  String get studioTabCharacter => 'Fiche';

  @override
  String get studioTabWorldInfo => 'Info monde';

  @override
  String get studioTabGrowth => 'Progression';

  @override
  String get studioTabMeta => 'Ressources';

  @override
  String get studioTabPreview => 'Exporter';

  @override
  String get studioEmptyContentTitle => 'Contenu vide';

  @override
  String get studioEmptyContentMessage => 'Veuillez d’abord renseigner les champs du personnage ou le prompt brut.';

  @override
  String get studioExportInvalidTitle => 'Impossible d’exporter en .lumenflow';

  @override
  String get studioExportInvalidMessage => 'Veuillez d’abord rédiger une fiche de personnage XML <system_instruction> valide.';

  @override
  String get studioExportFailedTitle => 'Échec de l’exportation';

  @override
  String get studioUnnamedCharacter => 'Personnage sans nom';

  @override
  String studioDraftsTitle(Object count) {
    return 'Brouillons locaux ($count)';
  }

  @override
  String get studioNewBlankCard => 'Nouvelle fiche vierge';

  @override
  String get studioNoDrafts => 'Aucun brouillon enregistré. Les brouillons sont sauvegardés automatiquement pendant l’édition.';

  @override
  String get studioCurrentDraftSuffix => ' (Actuel)';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return 'Mis à jour le $day/$month à $time';
  }

  @override
  String get studioEditModeSection => 'Mode d’édition';

  @override
  String get studioEditModeFooter => 'Le formulaire structuré génère automatiquement un XML <system_instruction> standard ; passez en mode Brut pour coller ou ajuster directement du XML / TXT.';

  @override
  String get studioModeStructured => 'Formulaire structuré';

  @override
  String get studioModeRaw => 'XML / TXT brut';

  @override
  String get studioRawSourceSection => 'Source brute du prompt';

  @override
  String get studioRawSourceLabel => 'Corps XML / TXT';

  @override
  String get studioMetaCoreSection => 'Identité principale (Meta)';

  @override
  String get studioRoleNameLabel => 'Nom du personnage';

  @override
  String get studioRoleNamePlaceholder => 'ex. : Lu Yao';

  @override
  String get studioRoleNameEnLabel => 'Nom anglais / Alias (facultatif)';

  @override
  String get studioRoleNameEnPlaceholder => 'ex. : Aria';

  @override
  String get studioIdentityLabel => 'Identité';

  @override
  String get studioIdentityPlaceholder => 'Rôle, profession ou relation avec l’utilisateur';

  @override
  String get studioPhilosophyLabel => 'Philosophie centrale';

  @override
  String get studioPhilosophyPlaceholder => 'Convictions, principes ou moteur intérieur';

  @override
  String get studioAppearancePersonalitySection => 'Apparence et personnalité';

  @override
  String get studioAppearanceLabel => 'Apparence (<appearance_traits>)';

  @override
  String get studioAppearancePlaceholder => 'Cheveux, yeux, tenue, allure et détails visuels';

  @override
  String get studioPersonalityLabel => 'Logique de personnalité (<personality_logic>)';

  @override
  String get studioPersonalityPlaceholder => 'Traits principaux, contrastes, déclencheurs émotionnels, motivations';

  @override
  String get studioSpeechInteractionSection => 'Expression et interaction';

  @override
  String get studioAddressingLabel => 'Règles d’adresse (<addressing_protocol>)';

  @override
  String get studioAddressingPlaceholder => 'Manière de se désigner et de s’adresser à l’utilisateur';

  @override
  String get studioLinguisticLabel => 'Style linguistique (<linguistic_style>)';

  @override
  String get studioLinguisticPlaceholder => 'Expressions récurrentes, rythme, vocabulaire, ponctuation';

  @override
  String get studioBehaviorLabel => 'Comportement et narration (<behavior_narrative_rules>)';

  @override
  String get studioBehaviorPlaceholder => 'Style de description des actions, point de vue, rythme narratif';

  @override
  String get studioInteractionLabel => 'Stratégie d’interaction (<interaction_strategy>)';

  @override
  String get studioInteractionPlaceholder => 'Manière de répondre, réconforter ou faire avancer le dialogue';

  @override
  String get studioAdvancedSection => 'Psychologie avancée et contraintes (facultatif)';

  @override
  String get studioAdvancedCollapse => 'Masquer les balises avancées';

  @override
  String get studioAdvancedExpand => 'Afficher monologue intérieur / profondeur émotionnelle / connaissances / contraintes';

  @override
  String get studioInternalMonologueLabel => 'Monologue intérieur (<internal_monologue>)';

  @override
  String get studioInternalMonologuePlaceholder => 'Facultatif : manière d’exprimer les pensées intérieures';

  @override
  String get studioEmotionalDepthLabel => 'Profondeur émotionnelle (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => 'Facultatif : nuances affectives et vulnérabilité';

  @override
  String get studioKnowledgeFilterLabel => 'Filtre de connaissances (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => 'Facultatif : ce que le personnage sait ou ignore';

  @override
  String get studioNegativeConstraintsLabel => 'Contraintes négatives (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => 'Facultatif : comportements hors personnage interdits, ne jamais parler à la place de l’utilisateur, etc.';

  @override
  String get studioExampleSection => 'Exemples de dialogue';

  @override
  String get studioExampleLabel => 'Exemples de dialogue (<example_dialogue>)';

  @override
  String get studioExamplePlaceholder => 'Fournissez 1–3 échanges types pour ancrer le ton et le style';

  @override
  String get studioMetaProfileSection => 'Métadonnées de la fiche';

  @override
  String get studioVisualAssetsSection => 'Avatar et illustration';

  @override
  String get studioVisualAssetsFooter => 'Prend en charge PNG / JPG / WebP. Les images sont normalisées automatiquement (format 1:1 pour l’avatar, PNG vertical à fond transparent pour l’illustration).';

  @override
  String get studioAvatarTitle => 'Avatar';

  @override
  String get studioIllustrationTitle => 'Illustration';

  @override
  String get studioAssetSet => 'Configuré';

  @override
  String get studioAssetUnset => 'Non défini';

  @override
  String get studioPickImage => 'Choisir une image';

  @override
  String get studioReplaceImage => 'Remplacer';

  @override
  String get studioWorldInfoSwitchSection => 'Info monde';

  @override
  String get studioWorldInfoSwitchFooter => 'Inclut world_info.json avec la fiche pour injecter dynamiquement des éléments d’univers par mots-clés.';

  @override
  String get studioWorldInfoEnable => 'Activer Info monde';

  @override
  String get studioWorldInfoGlobalSection => 'Contexte global et budget';

  @override
  String get studioWorldInfoBgLabel => 'Contexte de l’univers (toujours injecté)';

  @override
  String get studioWorldInfoBgPlaceholder => 'Ambiance, époque, règles fondamentales de l’univers, etc.';

  @override
  String get studioWorldInfoScanDepth => 'Profondeur d’analyse';

  @override
  String get studioWorldInfoBudget => 'Budget de tokens';

  @override
  String get studioWorldInfoMinAct => 'Activation min.';

  @override
  String get studioWorldInfoRecDepth => 'Récursion';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return 'Entrées Info monde ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'Rechercher par titre, mot-clé ou contenu…';

  @override
  String get studioWorldInfoAddEntry => 'Ajouter une entrée';

  @override
  String get studioWorldInfoEmptyEntries => 'Aucune entrée Info monde pour l’instant. Touchez « Ajouter une entrée » pour en créer une.';

  @override
  String get studioWorldInfoNoMatch => 'Aucune entrée correspondante.';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return 'Mots-clés : $keys · Priorité $priority';
  }

  @override
  String get studioWorldInfoTestSection => 'Test d’activation';

  @override
  String get studioWorldInfoTestPlaceholder => 'Saisissez un texte de conversation simulé pour tester les entrées activées…';

  @override
  String get studioWorldInfoTestRun => 'Tester';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return '$count entrées activées · ~$tokens tokens';
  }

  @override
  String get studioWiEntryNewTitle => 'Nouvelle entrée Info monde';

  @override
  String get studioWiEntryEditTitle => 'Modifier l’entrée Info monde';

  @override
  String get studioWiEntryInvalidTitle => 'Impossible d’enregistrer l’entrée';

  @override
  String get studioWiEntryInvalidMessage => 'Veuillez saisir au moins 1 mot-clé déclencheur ainsi que le contenu de l’entrée.';

  @override
  String get studioWiEntryTriggerSection => 'Déclencheurs et contenu';

  @override
  String get studioWiEntryEnable => 'Activée';

  @override
  String get studioWiEntryTitleLabel => 'Titre';

  @override
  String get studioWiEntryTitlePlaceholder => 'ex. : Lois du port spatial';

  @override
  String get studioWiEntryKeysLabel => 'Mots-clés principaux (séparés par des virgules ou retours à la ligne)';

  @override
  String get studioWiEntryKeysPlaceholder => 'port spatial, capitainerie, laissez-passer';

  @override
  String get studioWiEntrySecKeysLabel => 'Mots-clés secondaires (facultatif, doivent correspondre avec un mot-clé principal)';

  @override
  String get studioWiEntrySecKeysPlaceholder => 'Laissez vide pour n’exiger que les mots-clés principaux';

  @override
  String get studioWiEntryContentLabel => 'Contenu';

  @override
  String get studioWiEntryContentPlaceholder => 'Texte d’univers injecté lorsque les mots-clés correspondent';

  @override
  String get studioWiEntryMatchSection => 'Correspondance et position';

  @override
  String get studioWiEntryCategory => 'Catégorie';

  @override
  String get studioWiEntryMatchMode => 'Mode de correspondance';

  @override
  String get studioWiMatchSubstring => 'Sous-chaîne';

  @override
  String get studioWiMatchWord => 'Mot entier';

  @override
  String get studioWiMatchRegex => 'Regex';

  @override
  String get studioWiEntryPosition => 'Position';

  @override
  String get studioWiPosBeforePreset => 'Avant la fiche';

  @override
  String get studioWiPosAfterPreset => 'Après la fiche';

  @override
  String get studioWiPosAtDepth => 'À une profondeur';

  @override
  String get studioWiEntryCaseSensitive => 'Sensible à la casse';

  @override
  String get studioWiEntryRecursive => 'Autoriser les déclenchements récursifs';

  @override
  String get studioWiEntryAdvancedSection => 'Planification avancée';

  @override
  String get studioWiEntryPriority => 'Priorité (plus élevée = prioritaire)';

  @override
  String get studioWiEntryDepth => 'Profondeur (messages depuis le plus récent)';

  @override
  String get studioWiEntryGroup => 'Groupe d’exclusion (max. 1 entrée active par groupe)';

  @override
  String get studioWiEntryGroupPlaceholder => 'Facultatif';

  @override
  String get studioWiEntryProbability => 'Probabilité (0–100)';

  @override
  String get studioWiEntrySticky => 'Tours de persistance';

  @override
  String get studioWiEntryCooldown => 'Tours de recharge';

  @override
  String get studioWiCatCharacter => 'Personnage';

  @override
  String get studioWiCatLocation => 'Lieu';

  @override
  String get studioWiCatItem => 'Objet';

  @override
  String get studioWiCatRule => 'Règle';

  @override
  String get studioWiCatEvent => 'Événement';

  @override
  String get studioWiCatLore => 'Univers';

  @override
  String get studioWiCatOther => 'Autre';

  @override
  String get studioGrowthSwitchSection => 'Progression du personnage';

  @override
  String get studioGrowthSwitchFooter => 'Inclut growth.json pour suivre l’intimité, des indicateurs personnalisés et les étapes relationnelles par conversation.';

  @override
  String get studioGrowthEnable => 'Activer le système de progression';

  @override
  String get studioGrowthIntimacySection => 'Axe d’intimité intégré';

  @override
  String get studioGrowthIntimacyLabel => 'Libellé affiché (Intimité par défaut)';

  @override
  String get studioGrowthIntimacyLabelPh => 'ex. : Confiance / Lien';

  @override
  String get studioGrowthIntimacyDesc => 'Guide sémantique (pour le modèle)';

  @override
  String get studioGrowthIntimacyDescPh => 'ex. : Familiarité et confiance, pas nécessairement romantique';

  @override
  String get studioGrowthInitVal => 'Initial (0–100)';

  @override
  String get studioGrowthMaxGain => 'Max +/tour';

  @override
  String get studioGrowthMaxLoss => 'Max -/tour';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return 'Indicateurs personnalisés ($count/$max)';
  }

  @override
  String get studioGrowthAddMetric => 'Ajouter un indicateur personnalisé';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return 'Étapes de progression ($count/$max)';
  }

  @override
  String get studioGrowthAddStage => 'Ajouter une étape';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return 'Plage $min–$max · Initial $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · Masqué';

  @override
  String get studioGrowthStageInitialTag => 'Initiale';

  @override
  String get studioGrowthStageEndingTag => 'Finale';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID : $id · $transitions transitions$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · Avatar';

  @override
  String get studioGrowthStageIllustrationTag => ' · Illustration';

  @override
  String get studioGrowthMetricNewTitle => 'Nouvel indicateur';

  @override
  String get studioGrowthMetricEditTitle => 'Modifier l’indicateur';

  @override
  String get studioGrowthMetricInvalid => 'L’ID doit commencer par une lettre minuscule (a-z, 0-9, _ uniquement, sauf intimacy) et comporter un nom d’affichage.';

  @override
  String get studioGrowthMetricDefSection => 'Définition de l’indicateur';

  @override
  String get studioGrowthMetricIdLabel => 'ID (minuscules)';

  @override
  String get studioGrowthMetricNameLabel => 'Nom d’affichage';

  @override
  String get studioGrowthMetricNamePh => 'Confiance';

  @override
  String get studioGrowthMetricDescLabel => 'Description (facultatif)';

  @override
  String get studioGrowthMetricDescPh => 'Niveau de confiance envers l’utilisateur';

  @override
  String get studioGrowthMetricMinLabel => 'Min';

  @override
  String get studioGrowthMetricMaxLabel => 'Max';

  @override
  String get studioGrowthMetricInitLabel => 'Initial';

  @override
  String get studioGrowthMetricHideSwitch => 'Masquer la valeur à l’utilisateur';

  @override
  String get studioGrowthStageNewTitle => 'Nouvelle étape';

  @override
  String get studioGrowthStageEditTitle => 'Modifier l’étape';

  @override
  String get studioGrowthStageInvalid => 'L’ID d’étape doit commencer par une lettre minuscule (a-z, 0-9, _ uniquement) et comporter un nom d’étape.';

  @override
  String get studioGrowthStageBasicSection => 'Informations sur l’étape';

  @override
  String get studioGrowthStageIdLabel => 'ID d’étape (minuscules)';

  @override
  String get studioGrowthStageNameLabel => 'Nom de l’étape';

  @override
  String get studioGrowthStageNamePh => 'Première rencontre';

  @override
  String get studioGrowthStageSummaryLabel => 'Résumé';

  @override
  String get studioGrowthStageSummaryPh => 'Décrivez l’état de la relation à cette étape';

  @override
  String get studioGrowthStageOverlayLabel => 'Surcharge de prompt';

  @override
  String get studioGrowthStageOverlayPh => 'Consignes de comportement injectées durant cette étape';

  @override
  String get studioGrowthStageSetInitial => 'Définir comme étape initiale';

  @override
  String get studioGrowthStageSetEnding => 'Définir comme étape finale';

  @override
  String get studioGrowthStageAssetsSection => 'Visuels propres à l’étape (facultatif)';

  @override
  String get studioGrowthStagePickAvatar => 'Avatar d’étape';

  @override
  String get studioGrowthStageChangeAvatar => 'Changer l’avatar';

  @override
  String get studioGrowthStagePickIllustration => 'Illustration d’étape';

  @override
  String get studioGrowthStageChangeIllustration => 'Changer l’illustration';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return 'Transitions ($count)';
  }

  @override
  String get studioGrowthStageTransitionDefault => 'Condition d’indicateur';

  @override
  String get studioGrowthStageAddTransition => 'Ajouter une transition';

  @override
  String get studioGrowthDefaultStageName => 'Première rencontre';

  @override
  String get studioGrowthDefaultStageSummary => 'Première rencontre et premières impressions.';

  @override
  String get studioInvalidFormatTitle => 'Format invalide';

  @override
  String get studioPreviewOverviewSection => 'Aperçu de la fiche';

  @override
  String get studioAnonymousAuthor => 'Anonyme';

  @override
  String get studioPreviewStatsSection => 'Taille et modules';

  @override
  String get studioPreviewStatsNotEnabled => 'Désactivé';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count entrées (~$tokens tokens)';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages étapes · $metrics indicateurs (~$tokens tokens)';
  }

  @override
  String get studioPreviewVisualAssets => 'Ressources visuelles';

  @override
  String get studioPreviewHasAvatar => 'Avatar';

  @override
  String get studioPreviewNoAvatar => 'Sans avatar';

  @override
  String get studioPreviewHasIllustration => 'Illustration';

  @override
  String get studioPreviewNoIllustration => 'Sans illustration';

  @override
  String get studioPreviewSaveSection => 'Enregistrement et exportation';

  @override
  String get studioPreviewSaveUpdate => 'Enregistrer les modifications dans la bibliothèque';

  @override
  String get studioPreviewSaveCreate => 'Enregistrer dans la bibliothèque';

  @override
  String get studioPreviewExportArchive => 'Exporter l’archive .lumenflow';

  @override
  String get studioPreviewSourceSection => 'Aperçu de la source';

  @override
  String get studioPreviewSourceCollapse => 'Masquer la source';

  @override
  String get studioPreviewSourceExpand => 'Afficher la source générée de la fiche';

  @override
  String get studioWorldInfoNameLabel => 'Nom de l’Info monde';

  @override
  String get studioWorldInfoNamePlaceholder => 'ex. : Chroniques du port spatial';

  @override
  String get studioWorldInfoDescLabel => 'Description (facultatif)';

  @override
  String get studioWorldInfoDescPlaceholder => 'Bref résumé de ce recueil d’univers';

  @override
  String get studioWorldInfoImportJson => 'Importer JSON';

  @override
  String get studioWorldInfoExportJson => 'Exporter JSON';

  @override
  String get studioWorldInfoEnableAll => 'Tout activer';

  @override
  String get studioWorldInfoDisableAll => 'Tout désactiver';

  @override
  String get studioWorldInfoFilterAll => 'Toutes';

  @override
  String get studioWorldInfoDuplicate => 'Dupliquer';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return 'Contexte $bg + Entrées $entry = Total $total tokens';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return '$count ignorée(s) ($reasons)';
  }

  @override
  String get studioWiEntryTagsLabel => 'Étiquettes (séparées par des virgules, facultatif)';

  @override
  String get studioWiEntryTagsPlaceholder => 'principal, faction, cité';

  @override
  String get studioWiEntryRegexInvalid => 'Expression régulière invalide dans les mots-clés.';

  @override
  String get studioWiUnlockSection => 'Condition de déblocage (facultatif)';

  @override
  String get studioWiUnlockStagesLabel => 'ID d’étapes autorisés (séparés par des virgules)';

  @override
  String get studioWiUnlockStagesPh => 'ex. : stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => 'Intimité min.';

  @override
  String get studioWiUnlockMaxIntimacy => 'Intimité max.';

  @override
  String get studioWiUnlockMetricsLabel => 'Conditions d’indicateur (une par ligne : trust >= 40)';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => 'Masquer à l’utilisateur jusqu’au déblocage';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return 'Syntaxe de condition invalide : $lines';
  }

  @override
  String get studioGrowthImportJson => 'Importer JSON';

  @override
  String get studioGrowthExportJson => 'Exporter JSON';

  @override
  String get studioGrowthValidationErrorTitle => 'Problèmes de configuration de progression';

  @override
  String get studioGrowthMetricMaxGainLabel => 'Gain max / tour';

  @override
  String get studioGrowthMetricMaxLossLabel => 'Perte max / tour';

  @override
  String get studioGrowthStageInitialRequired => 'Au moins 1 étape doit rester définie comme étape initiale.';

  @override
  String get studioGrowthTransitionNewTitle => 'Nouvelle transition';

  @override
  String get studioGrowthTransitionEditTitle => 'Modifier la transition';

  @override
  String get studioGrowthTransitionIdLabel => 'ID de transition (minuscules)';

  @override
  String get studioGrowthTransitionTargetLabel => 'Étape cible';

  @override
  String get studioGrowthTransitionTitleLabel => 'Titre du jalon (facultatif)';

  @override
  String get studioGrowthTransitionTitlePh => 'ex. : Se confier';

  @override
  String get studioGrowthTransitionPriorityLabel => 'Priorité (plus élevée = prioritaire)';

  @override
  String get studioGrowthTransitionReversible => 'Réversible';

  @override
  String get studioGrowthTransitionConditionsLabel => 'Conditions d’indicateur (une par ligne : intimacy >= 40)';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => 'Déclencheur narratif (facultatif)';

  @override
  String get studioGrowthTransitionNarrativePh => 'ex. : Choisir de se faire confiance en situation de crise';

  @override
  String get studioGrowthTransitionBeatLabel => 'Indication de scène de transition (facultatif)';

  @override
  String get studioGrowthTransitionBeatPh => 'Directive scénique injectée lors de la transition';

  @override
  String get studioGrowthTransitionInvalid => 'Veuillez renseigner un ID valide en minuscules, une étape cible et au moins une condition d’indicateur ou un déclencheur narratif.';

  @override
  String get studioGrowthTransitionNoTarget => 'Créez au moins 2 étapes avant d’ajouter une transition.';

  @override
  String get studioRawToStructuredConfirmTitle => 'Passer au formulaire structuré ?';

  @override
  String get studioRawToStructuredConfirmMessage => 'Le texte actuel n’est pas un XML <system_instruction> standard (ou comporte des erreurs de syntaxe). Le retour conservera les champs précédents du formulaire. Continuer ?';

  @override
  String get studioRawToStructuredConfirmAction => 'Basculer';

  @override
  String get studioWiPosSystem => 'Système';

  @override
  String get studioCopySuffix => ' (Copie)';

  @override
  String get studioWiMerge => 'Fusionner';

  @override
  String studioWiMergeSuccess(int count) {
    return '$count entrées fusionnées';
  }

  @override
  String get studioWiSelectVisible => 'Tout sélectionner';

  @override
  String get studioWiClearSelection => 'Effacer la sélection';

  @override
  String get studioWiEnableSelected => 'Activer la sélection';

  @override
  String get studioWiDisableSelected => 'Désactiver la sélection';

  @override
  String get studioWiDeleteSelected => 'Supprimer la sélection';

  @override
  String studioWiSelectedCount(int count) {
    return '$count sélectionnée(s)';
  }

  @override
  String get studioWiLimitError => 'Limite Info monde dépassée (max. 500 entrées, contenu ≤ 4 000 caractères, ≤ 20 mots-clés, regex ≤ 200 caractères, groupe ≤ 64 caractères).';

  @override
  String get studioWiKeysRegexLabel => 'Mots-clés regex principaux (un par ligne)';

  @override
  String get studioWiSecondaryRegexLabel => 'Mots-clés regex secondaires (un par ligne, facultatif)';

  @override
  String get studioWiTestHint => 'Un message simulé par ligne ; la dernière ligne correspond au message actuel.';

  @override
  String get studioWiTestStageLabel => 'Étape simulée';

  @override
  String get studioWiTestIntimacyLabel => 'Intimité simulée';

  @override
  String get studioWiSkipDisabled => 'Désactivée';

  @override
  String get studioWiSkipStageLocked => 'Étape verrouillée';

  @override
  String get studioWiSkipMetricLocked => 'Indicateur non atteint';

  @override
  String get studioWiSkipNoPrimaryKey => 'Aucun mot-clé principal détecté';

  @override
  String get studioWiSkipMissingSecondaryKey => 'Mot-clé secondaire manquant';

  @override
  String get studioWiSkipCooldown => 'En recharge';

  @override
  String get studioWiSkipProbability => 'Probabilité non atteinte';

  @override
  String get studioWiSkipGroup => 'Conflit de groupe';

  @override
  String get studioWiSkipBudget => 'Budget dépassé';

  @override
  String get studioDraftDuplicate => 'Dupliquer';

  @override
  String get studioDraftRename => 'Renommer';

  @override
  String get studioDraftRenameHint => 'Saisissez le nom du brouillon';

  @override
  String get studioImportFileAction => 'Charger .xml / .lumenflow dans le Studio';

  @override
  String get studioDownloadXml => 'Télécharger en XML';

  @override
  String get studioCopyXml => 'Copier le contenu';

  @override
  String get studioCopied => 'Copié dans le presse-papiers';

  @override
  String get studioClearForm => 'Effacer le formulaire';

  @override
  String get studioClearFormConfirm => 'Effacer tous les champs actuels, l’Info monde, la configuration de progression et les ressources visuelles ? Cette action est irréversible.';

  @override
  String studioValidationFailed(String error) {
    return 'Échec de la validation : $error';
  }

  @override
  String get studioGrowthTextTooLong => 'Le texte dépasse la limite autorisée (nom ≤ 80, résumé/description ≤ 300, surcharge ≤ 2 000, libellé d’intimité ≤ 40).';

  @override
  String get studioInvalidNumberError => 'Veuillez saisir un nombre entier valide.';

  @override
  String get tokenUsageTitle => 'Utilisation des tokens';

  @override
  String get tokenUsageEstimatedTitle => 'Utilisation des tokens (est.)';

  @override
  String get tokenUsageInputLabel => 'Entrée';

  @override
  String get tokenUsageOutputLabel => 'Sortie';

  @override
  String get tokenUsageTotalLabel => 'Total';

  @override
  String tokenUsageCachedPart(String count) {
    return 'En cache $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return 'Raisonnement $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return 'Entrée $input · Sortie $output · Total $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '~$total tokens';
  }

  @override
  String get conversationModelSelectorTitle => 'Modèle de la conversation';

  @override
  String get conversationModelBindingHint => 'S’applique uniquement à cette conversation ; le choix global par défaut reste inchangé';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return 'Suivre le réglage global ($platform · $model)';
  }

  @override
  String get lumenflowPassphraseRequired => 'Cette sauvegarde est chiffrée. Veuillez saisir la phrase secrète.';

  @override
  String get lumenflowInvalidPassphrase => 'Phrase secrète incorrecte ou fichier de sauvegarde corrompu.';

  @override
  String get backupPassphraseSetTitle => 'Définir la phrase secrète de sauvegarde';

  @override
  String get backupPassphraseSetMessage => 'Définissez une phrase secrète pour chiffrer vos clés API et données privées. Conservez-la précieusement : les sauvegardes ne peuvent pas être récupérées en cas de perte.';

  @override
  String get backupPassphrasePlaceholder => 'Saisissez une phrase secrète (6 caractères minimum)';

  @override
  String get backupPassphraseConfirmPlaceholder => 'Confirmez la phrase secrète';

  @override
  String get backupPassphraseTooShort => 'La phrase secrète doit comporter au moins 6 caractères.';

  @override
  String get backupPassphraseMismatch => 'Les phrases secrètes ne correspondent pas.';

  @override
  String get backupPassphraseEnterTitle => 'Saisir la phrase secrète de sauvegarde';

  @override
  String get backupPassphraseEnterMessage => 'Cette sauvegarde est chiffrée. Saisissez la phrase secrète de chiffrement pour continuer.';

  @override
  String get backupPassphraseEnterPlaceholder => 'Saisissez la phrase secrète';

  @override
  String get backupPassphraseEmpty => 'Veuillez saisir la phrase secrète.';

  @override
  String get backupPassphraseUnlock => 'Déverrouiller et continuer';

  @override
  String get backupPassphraseEncryptAndExport => 'Chiffrer et exporter';

  @override
  String get skillsSectionTitle => 'Compétences IA';

  @override
  String get skillsSectionFooter => 'Importez des fichiers SKILL.md ou des archives ZIP de compétences afin que l’IA puisse charger automatiquement les flux et références adaptés selon vos besoins.';

  @override
  String get skillsImportAction => 'Importer une compétence (SKILL.md / ZIP)';

  @override
  String skillsImportSuccess(String name) {
    return 'Compétence « $name » importée';
  }

  @override
  String get skillsImportFailed => 'Échec de l’importation de la compétence';

  @override
  String get skillsImportInvalidFormat => 'Fichier de compétence invalide. Veuillez importer un fichier SKILL.md ou une archive ZIP contenant SKILL.md.';

  @override
  String get skillsImportMissingSkillFile => 'Aucun fichier SKILL.md trouvé dans l’archive ZIP.';

  @override
  String get skillsImportAmbiguousSkillFile => 'Plusieurs fichiers SKILL.md trouvés dans l’archive ZIP. Veuillez empaqueter une seule compétence par archive ZIP.';

  @override
  String get skillsImportTooLarge => 'Le fichier de compétence dépasse la limite de 10 Mo.';

  @override
  String get skillsImportUnsafePath => 'L’archive de compétence contient un chemin de fichier non sécurisé et a été rejetée.';

  @override
  String get skillsOverwriteTitle => 'La compétence existe déjà';

  @override
  String skillsOverwriteConfirm(String name) {
    return 'Une compétence nommée « $name » existe déjà. La remplacer par la version importée ?';
  }

  @override
  String get skillsOverwriteAction => 'Remplacer';

  @override
  String get skillsDeleteTitle => 'Supprimer la compétence';

  @override
  String skillsDeleteConfirm(String name) {
    return 'Supprimer la compétence « $name » et ses fichiers de référence intégrés ? Cette action est irréversible.';
  }

  @override
  String skillsResourceCount(int count) {
    return '$count fichiers de référence';
  }

  @override
  String get skillsDetailResources => 'Références intégrées';

  @override
  String get skillsDetailInstructions => 'Instructions de la compétence';

  @override
  String get accentColor => 'Couleur d’accentuation';

  @override
  String get accentColorDesc => 'Choisissez la couleur d’accentuation de l’application ; les modifications prennent effet immédiatement';

  @override
  String get accentColorBlue => 'Bleu';

  @override
  String get accentColorIndigo => 'Indigo';

  @override
  String get accentColorPurple => 'Violet';

  @override
  String get accentColorPink => 'Rose';

  @override
  String get accentColorOrange => 'Orange';

  @override
  String get accentColorGreen => 'Vert';

  @override
  String get accentColorTeal => 'Sarcelle';

  @override
  String get accentColorGraphite => 'Graphite';

  @override
  String get builtinShell => 'Commande de terminal';

  @override
  String builtinShellDesc(String shells) {
    return 'Exécuter des commandes dans le terminal local avec confirmation avant chaque exécution ($shells)';
  }

  @override
  String get builtinShellUnavailable => 'Aucun terminal pris en charge détecté (Windows requiert PowerShell 7+ ou Git Bash)';

  @override
  String get shellApprovalTitle => 'Exécuter la commande de terminal ?';

  @override
  String get shellApprovalShellLabel => 'Terminal';

  @override
  String get shellApprovalCwdLabel => 'Répertoire de travail';

  @override
  String get shellApprovalCommandLabel => 'Commande';

  @override
  String get shellApprovalWarning => 'Cette commande sera exécutée sur votre appareil local. Vérifiez-la attentivement avant de continuer.';

  @override
  String get shellApprovalRun => 'Exécuter';

  @override
  String get shellApprovalDeny => 'Refuser';

  @override
  String get toolApprovalAllowOnce => 'Autoriser une fois';

  @override
  String get toolApprovalAllowConversation => 'Autoriser dans cette conversation';

  @override
  String get mcpApprovalTitle => 'Autoriser l’appel d’un outil externe ?';

  @override
  String get mcpApprovalServerLabel => 'Serveur';

  @override
  String get mcpApprovalToolLabel => 'Outil';

  @override
  String get mcpApprovalRiskDestructive => 'Destructif';

  @override
  String get mcpApprovalRiskReadOnly => 'Lecture seule';

  @override
  String get mcpApprovalRiskExternal => 'Externe';

  @override
  String get mcpApprovalWarning => 'Cet outil est fourni par un serveur MCP externe. Vérifiez les paramètres avant de continuer.';

  @override
  String get mcpApprovalDestructiveWarning => 'Cet outil est déclaré comme destructif et peut supprimer ou écraser des données. Vérifiez attentivement les paramètres.';

  @override
  String get phoneLinkTitle => 'Liaison mobile';

  @override
  String get phoneLinkHostSection => 'Service de connexion de bureau';

  @override
  String get phoneLinkLanOnlyNote => 'Connexions directes sur le même réseau local (Wi-Fi) uniquement, protégées de bout en bout par échange de clés X25519 et chiffrement AES-256-GCM.';

  @override
  String get phoneLinkEnableHost => 'Activer le service de connexion LAN';

  @override
  String get phoneLinkEnableHostDesc => 'Autorise un appareil mobile à s\'associer à cet ordinateur de bureau par code QR ou code d\'association';

  @override
  String phoneLinkHostRunning(String address) {
    return 'Service actif · $address';
  }

  @override
  String get phoneLinkPairingSection => 'Association d\'appareil';

  @override
  String get phoneLinkPairingCodeLabel => 'Code d\'association à usage unique à 6 chiffres (valide 5 min)';

  @override
  String get phoneLinkRefreshCode => 'Régénérer le code';

  @override
  String get phoneLinkPairedDevices => 'Appareils associés';

  @override
  String get phoneLinkNoPairedDevices => 'Aucun appareil associé. Scannez le code QR ci-dessus ou saisissez le code à 6 chiffres sur votre appareil mobile pour procéder à l\'association.';

  @override
  String get phoneLinkConnected => 'Connecté';

  @override
  String get phoneLinkConnecting => 'Connexion en cours…';

  @override
  String get phoneLinkDisconnected => 'Déconnecté';

  @override
  String get phoneLinkScanSection => 'Association par code QR';

  @override
  String get phoneLinkScanQr => 'Scanner le code QR du bureau';

  @override
  String get phoneLinkScanHint => 'Placez dans le cadre le code QR d\'association affiché dans « Liaison mobile » sur le bureau';

  @override
  String get phoneLinkInvalidQr => 'Impossible de reconnaître un code QR d\'association LumenFlow valide';

  @override
  String get phoneLinkManualSection => 'Association manuelle';

  @override
  String get phoneLinkHostIpPlaceholder => 'Adresse IP LAN du bureau (ex. 192.168.1.10)';

  @override
  String get phoneLinkPortPlaceholder => 'Numéro de port';

  @override
  String get phoneLinkCodePlaceholder => 'Code d\'association à 6 chiffres';

  @override
  String get phoneLinkPairConnect => 'Associer et connecter';

  @override
  String get phoneLinkConnectedHostSection => 'Bureau associé';

  @override
  String get phoneLinkConnect => 'Connecter';

  @override
  String get phoneLinkDisconnect => 'Déconnecter';

  @override
  String get phoneLinkUnpair => 'Dissocier';

  @override
  String get phoneLinkRemoteSection => 'Continuité et exécution distante';

  @override
  String get phoneLinkRemoteExecution => 'Exécuter les conversations sur le bureau';

  @override
  String get phoneLinkRemoteExecutionDesc => 'Achemine les conversations mobiles vers l\'ordinateur de bureau afin de réutiliser sa configuration de modèles, son terminal, Computer Use et ses outils MCP ; les demandes d\'autorisation restent confirmées sur votre appareil mobile';

  @override
  String get phoneLinkSyncSection => 'Synchronisation complète sur le réseau local';

  @override
  String get phoneLinkSyncPullTitle => 'Récupérer du bureau vers cet appareil';

  @override
  String get phoneLinkSyncPullDesc => 'Synchronise et remplace toutes les conversations, mémoires, fiches de personnage et paramètres de cet appareil depuis le bureau';

  @override
  String get phoneLinkSyncPullConfirm => 'Cette opération remplacera toutes les conversations, mémoires, fiches de personnage et paramètres de cet appareil par les données complètes du bureau. Confirmez-vous la poursuite ?';

  @override
  String get phoneLinkSyncPushTitle => 'Transférer de cet appareil vers le bureau';

  @override
  String get phoneLinkSyncPushDesc => 'Synchronise et remplace toutes les conversations, mémoires, fiches de personnage et paramètres du bureau depuis cet appareil';

  @override
  String get phoneLinkSyncPushConfirm => 'Cette opération remplacera toutes les conversations, mémoires, fiches de personnage et paramètres du bureau par les données complètes de cet appareil. Confirmez-vous la poursuite ?';

  @override
  String get phoneLinkSyncSuccess => 'Synchronisation terminée';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return '$conversations conversations, $memories mémoires globales ainsi que l\'ensemble des pièces jointes, fiches de personnage et paramètres ont été synchronisés vers le bureau.';
  }

  @override
  String get phoneLinkSendHandoff => 'Transférer la conversation vers l\'appareil associé';

  @override
  String get phoneLinkHandoffSent => 'La conversation actuelle a été envoyée vers l\'appareil associé.';

  @override
  String get phoneLinkHandoffReceivedTitle => 'Relais de conversation reçu';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return 'La conversation « $title » provenant de « $device » a été synchronisée. Souhaitez-vous l\'ouvrir immédiatement pour poursuivre ?';
  }

  @override
  String get phoneLinkHandoffOpenNow => 'Ouvrir maintenant';

  @override
  String get phoneLinkAutoSync => 'Synchronisation en temps réel entre appareils';

  @override
  String get phoneLinkAutoSyncDesc => 'Synchronise la conversation en cours de manière bidirectionnelle et en temps réel sur le même réseau local, et rattrape automatiquement l\'historique après reconnexion';

  @override
  String get builtinComputerUse => 'Contrôle du bureau (Computer Use)';

  @override
  String builtinComputerUseDesc(String backend) {
    return 'Autorise le modèle à capturer l\'écran et à piloter la souris et le clavier après votre validation ($backend)';
  }

  @override
  String get builtinComputerUseUnavailable => 'Aucun moteur de contrôle du bureau pris en charge n\'a été détecté (Linux requiert xdotool ainsi que scrot ou grim)';

  @override
  String get computerUseApprovalTitle => 'Autoriser l\'action de contrôle du bureau ?';

  @override
  String get computerUseApprovalTargetLabel => 'Environnement';

  @override
  String get computerUseApprovalActionLabel => 'Action';

  @override
  String get computerUseApprovalControlBadge => 'Contrôle du bureau';

  @override
  String get computerUseApprovalWarning => 'Cette action capturera l\'écran de votre bureau ou simulera des entrées clavier et souris. Vérifiez les paramètres avant de confirmer ; vous pouvez interrompre l\'exécution à tout moment.';

  @override
  String get computerUsePreviewTitle => 'Vue du bureau';

  @override
  String get computerUseTakeControl => 'Prendre le contrôle';

  @override
  String get computerUseActionScreenshot => 'Capture de l\'écran du bureau';

  @override
  String get computerUseActionClick => 'Clic à la position';

  @override
  String get computerUseActionDrag => 'Glisser-déposer à l\'écran';

  @override
  String get computerUseActionMove => 'Curseur déplacé vers';

  @override
  String get computerUseActionScroll => 'Défilement de la vue';

  @override
  String get computerUseActionType => 'Texte saisi';

  @override
  String get computerUseActionKey => 'Touche appuyée';

  @override
  String get computerUseActionHotkey => 'Raccourci exécuté';

  @override
  String get computerUseActionWait => 'En attente de mise à jour';

  @override
  String get thinkingDisplaySection => 'Processus de réflexion';

  @override
  String get autoExpandThinking => 'Déplier la réflexion par défaut';

  @override
  String get autoExpandThinkingDesc => 'Déplie automatiquement le raisonnement et les appels d\'outils dans les réponses ; lorsqu\'elle est désactivée, la section reste repliée jusqu\'à ouverture';

  @override
  String get imageGenerationSection => 'Génération d\'images';

  @override
  String get gptImageLowModeration => 'Filtrage de contenu assoupli';

  @override
  String get gptImageLowModerationDesc => 'Applique un niveau de modération de contenu moins strict aux modèles GPT Image ; s\'applique uniquement aux modèles GPT Image';

  @override
  String get builtinImageGeneration => 'Génération d\'images';

  @override
  String get builtinImageGenerationDesc => 'Autorise les modèles de discussion à appeler automatiquement un modèle d\'image pour créer ou modifier des images';

  @override
  String get imageGenerationTargetTitle => 'Modèle d\'image par défaut';

  @override
  String get imageGenerationTargetAuto => 'Automatique';

  @override
  String get imageGenerationModelPlaceholder => 'Laissez vide pour la sélection automatique ou saisissez un modèle';

  @override
  String get webSearchSettingsTitle => 'Paramètres de recherche Web';

  @override
  String get webSearchDirectEnginesSection => 'Moteurs de recherche directs';

  @override
  String get webSearchApiEnginesSection => 'API de recherche et instances personnalisées';

  @override
  String get webSearchApiKeyLabel => 'Clé API';

  @override
  String get webSearchApiKeyPlaceholder => 'Saisissez la clé API';

  @override
  String get webSearchGoogleCxLabel => 'ID du moteur de recherche';

  @override
  String get webSearchGoogleCxPlaceholder => 'Saisissez l’ID du moteur de recherche personnalisé';

  @override
  String get webSearchSearxngUrlLabel => 'Adresse de l’instance';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => 'Configuré';

  @override
  String get webSearchEngineNeedsConfig => 'Configuration requise';

  @override
  String get webSearchAtLeastOneEngine => 'Veuillez activer au moins un moteur de recherche disponible.';

  @override
  String get webSearchEngineBingDesc => 'Recherche Web mondiale et multilingue';

  @override
  String get webSearchEngineBaiduDesc => 'Recherche Web axée sur les contenus en chinois';

  @override
  String get webSearchEngineDuckDuckGoDesc => 'Recherche Web mondiale respectueuse de la vie privée';

  @override
  String get webSearchEngineYahooDesc => 'Recherche Web internationale généraliste';

  @override
  String get webSearchEngineSogouDesc => 'Recherche Web et d’actualités en chinois';

  @override
  String get webSearchEngineWikipediaDesc => 'Articles encyclopédiques et connaissances de référence';

  @override
  String get webSearchEngineGoogleCseDesc => 'API officielle Google Custom Search';

  @override
  String get webSearchEngineSerperDesc => 'API de résultats Google en temps réel';

  @override
  String get webSearchEngineTavilyDesc => 'API de recherche dédiée à l’analyse et aux questions-réponses';

  @override
  String get webSearchEngineBraveDesc => 'API de recherche privée à index indépendant';

  @override
  String get webSearchEngineExaDesc => 'API de recherche sémantique pour la documentation et la recherche';

  @override
  String get webSearchEngineBochaDesc => 'API de recherche optimisée pour les contenus en chinois';

  @override
  String get webSearchEngineSearxngDesc => 'Connexion à une instance SearXNG auto-hébergée ou dédiée';

  @override
  String get comfyUiServerUrlLabel => 'Adresse du serveur';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => 'Charger les modèles';

  @override
  String get comfyUiFetchingModels => 'Chargement…';

  @override
  String comfyUiModelsLoaded(int count) {
    return '$count modèles chargés';
  }

  @override
  String get comfyUiNoModelsFound => 'Connexion établie, mais aucun modèle disponible n’a été détecté';

  @override
  String get comfyUiConnectionFailed => 'Impossible de se connecter à ComfyUI. Vérifiez l’adresse et l’état du serveur';

  @override
  String get comfyUiWorkflowModeLabel => 'Mode de workflow';

  @override
  String get comfyUiModeStandard => 'Standard';

  @override
  String get comfyUiModeCustom => 'Workflow personnalisé';

  @override
  String get comfyUiCheckpointLabel => 'Modèle Checkpoint';

  @override
  String get comfyUiCheckpointPlaceholder => 'Sélectionnez ou saisissez un fichier checkpoint';

  @override
  String get comfyUiNegativePromptLabel => 'Prompt négatif (facultatif)';

  @override
  String get comfyUiNegativePromptPlaceholder => 'Éléments à éviter dans l’image générée';

  @override
  String get comfyUiWidthLabel => 'Largeur';

  @override
  String get comfyUiHeightLabel => 'Hauteur';

  @override
  String get comfyUiStepsLabel => 'Étapes';

  @override
  String get comfyUiCfgLabel => 'Échelle CFG';

  @override
  String get comfyUiCustomWorkflowLabel => 'JSON du workflow (format API)';

  @override
  String get comfyUiCustomWorkflowPlaceholder => 'Collez un workflow JSON au format API exporté depuis ComfyUI ou importez un fichier';

  @override
  String get comfyUiImportWorkflowButton => 'Importer JSON';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return 'Détecte automatiquement les nœuds de prompt, graine et LoadImage, ou prend en charge les variables explicites : $placeholders.';
  }

  @override
  String get comfyUiInvalidServerUrl => 'Veuillez saisir une adresse de serveur ComfyUI valide.';

  @override
  String get comfyUiCheckpointRequired => 'Veuillez sélectionner ou saisir un modèle checkpoint.';

  @override
  String get comfyUiWorkflowUiFormatError => 'Format d’interface détecté. Veuillez exporter le workflow au format API depuis ComfyUI.';

  @override
  String get comfyUiWorkflowInvalidJson => 'Veuillez fournir un JSON de workflow ComfyUI valide au format API.';

  @override
  String get richMediaPreview => 'Aperçu';

  @override
  String get richMediaSource => 'Source';

  @override
  String get richMediaFullscreen => 'Plein écran';

  @override
  String get richMediaMermaidFlowchart => 'Organigramme Mermaid';

  @override
  String get richMediaMermaidSequence => 'Diagramme de séquence Mermaid';

  @override
  String get richMediaSvgDiagram => 'Graphique SVG';

  @override
  String get richMediaCanvasLight => 'Fond clair';

  @override
  String get richMediaCanvasDark => 'Fond sombre';

  @override
  String get voiceSettingsTitle => 'Voix locale';

  @override
  String get voiceRuntimeSection => 'Moteur hors ligne';

  @override
  String get voiceRuntimeReady => 'Moteur prêt';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'Optimisation mémoire ARM64 active';

  @override
  String get voiceRuntimeProbing => 'Vérification du moteur vocal…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return 'Moteur vocal indisponible : $error';
  }

  @override
  String get voiceDownloadSourceTitle => 'Miroir de téléchargement';

  @override
  String get voiceDownloadSourceModelScope => 'Miroir accéléré (CN)';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => 'Modèles vocaux hors ligne';

  @override
  String get voiceModelsNote => 'La reconnaissance et la synthèse vocales fonctionnent 100 % hors ligne sur votre appareil.';

  @override
  String get voiceRoleAsr => 'Reconnaissance vocale (ASR)';

  @override
  String get voiceRoleTts => 'Synthèse vocale (TTS)';

  @override
  String get voiceRoleVad => 'Détection vocale (VAD)';

  @override
  String voiceModelInstalled(String size) {
    return 'Installé · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return 'Non installé · ~$size';
  }

  @override
  String get voiceModelRecommended => 'Recommandé';

  @override
  String get voiceModelDownload => 'Télécharger';

  @override
  String get voiceModelCancelDownload => 'Annuler';

  @override
  String get voiceModelImportFile => 'Importer archive';

  @override
  String get voiceModelImportFolder => 'Importer dossier';

  @override
  String get voiceModelDelete => 'Supprimer';

  @override
  String get voiceModelDeleteConfirmTitle => 'Supprimer le modèle local ?';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return 'Supprimera « $name » et libérera environ $size. Vous pourrez le retélécharger à tout moment.';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return 'Téléchargement $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return 'Téléchargement $received';
  }

  @override
  String get voiceModelPhaseExtracting => 'Extraction de l\'archive…';

  @override
  String get voiceModelPhaseVerifying => 'Vérification des fichiers…';

  @override
  String voiceModelDownloadComplete(String name) {
    return '« $name » installé et prêt';
  }

  @override
  String get voiceModelDownloadCancelled => 'Téléchargement annulé ; progression conservée';

  @override
  String voiceModelDownloadFailed(String error) {
    return 'Échec du téléchargement ou de l\'import : $error';
  }

  @override
  String get voiceTtsSection => 'Synthèse vocale';

  @override
  String get voiceTtsSpeakerLabel => 'Voix';

  @override
  String voiceTtsSpeakerValue(int index) {
    return 'Voix #$index';
  }

  @override
  String get voiceTtsSpeedLabel => 'Vitesse de lecture';

  @override
  String get voiceTtsQualityLabel => 'Étapes de synthèse (qualité)';

  @override
  String get voiceTtsQualityFast => 'Rapide (3)';

  @override
  String get voiceTtsQualityBalanced => 'Équilibré (5)';

  @override
  String get voiceTtsQualityHigh => 'Haute (10)';

  @override
  String get voiceUseVadLabel => 'Découpe des silences Silero VAD';

  @override
  String get voiceUseVadDesc => 'Supprime automatiquement les silences au début et à la fin si Silero VAD est installé';

  @override
  String get voiceTestSection => 'Test rapide';

  @override
  String get voiceTestTtsButton => 'Tester la synthèse';

  @override
  String get voiceTestTtsStop => 'Arrêter le test';

  @override
  String get voiceTestTtsSampleText => 'Bonjour, ceci est un test de synthèse vocale locale hors ligne dans LumenFlow.';

  @override
  String get voiceTestAsrStart => 'Tester le micro et l\'ASR';

  @override
  String get voiceTestAsrStop => 'Arrêter et transcrire';

  @override
  String voiceTestAsrResult(String text) {
    return 'Transcription : $text';
  }

  @override
  String get voiceTestAsrEmpty => 'Aucune voix détectée';

  @override
  String get voiceInputStartTooltip => 'Saisie vocale';

  @override
  String voiceInputRecording(String duration) {
    return 'Enregistrement $duration';
  }

  @override
  String get voiceInputTranscribing => 'Transcription locale…';

  @override
  String get voiceInputTapToFinish => 'Terminer';

  @override
  String get voiceInputCancel => 'Annuler';

  @override
  String get voiceReadAloud => 'Lire à voix haute';

  @override
  String get voiceStopReading => 'Arrêter la lecture';

  @override
  String get voiceModelMissingTitle => 'Modèle vocal non installé';

  @override
  String voiceModelMissingMessage(String name) {
    return '« $name » est requis pour cette fonction. Ouvrir les réglages Voix locale pour le télécharger ?';
  }

  @override
  String get voiceGoToSettings => 'Ouvrir réglages';

  @override
  String get voiceMicPermissionDenied => 'Accès au microphone refusé. Veuillez l\'autoriser dans les réglages système.';

  @override
  String get voiceTestTtsDesc => 'Synthétise et lit un court extrait vocal hors ligne';

  @override
  String get voiceTestAsrDesc => 'Enregistre un court extrait et le transcrit localement';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3 ne prend pas en charge le chinois ; aperçu en anglais. Téléchargez Matcha ZH/EN pour le chinois.';

  @override
  String get exportNoConversationAvailable => 'Aucune conversation disponible à exporter';

  @override
  String get exportBackupDataEmpty => 'Les données de sauvegarde sont vides et ne peuvent pas être exportées';

  @override
  String get exportSettingsDataEmpty => 'Les données de paramètres sont vides et ne peuvent pas être exportées';

  @override
  String exportUnsupportedFormat(String format) {
    return 'Format d\'exportation non pris en charge : $format';
  }

  @override
  String get exportAttachmentNotFound => 'Fichier introuvable';

  @override
  String get exportImageTooLargeOmitted => 'Image trop volumineuse ; aperçu omis';

  @override
  String get exportImageLoadFailed => 'Échec du chargement de l\'image';

  @override
  String get exportContentPreviewFailed => 'Échec de l\'aperçu du contenu';

  @override
  String get exportDocumentFile => 'Fichier document';

  @override
  String exportTypedFile(String type) {
    return 'Fichier $type';
  }

  @override
  String get exportFileReadFailed => 'Échec de la lecture du fichier';

  @override
  String get apiEmptyResponseError => 'L\'API n\'a renvoyé aucun contenu';

  @override
  String get mcpDiscoveringTools => 'Découverte des outils MCP...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return 'Échec de connexion à certains serveurs MCP : $errors';
  }

  @override
  String get mcpNoAvailableTools => 'Aucun outil disponible sur les serveurs MCP';

  @override
  String get aiResponseCompletedNotification => 'Réponse de l\'IA terminée';

  @override
  String get webSearchEngineBaiduName => 'Baidu';

  @override
  String get webSearchEngineSogouName => 'Sogou';

  @override
  String get webSearchEngineBochaName => 'Bocha';

  @override
  String get exportData => 'Exporter les données';

  @override
  String get exportDataDesc => 'Exporter une sauvegarde complète ou les paramètres';

  @override
  String get importData => 'Importer les données';

  @override
  String get importDataDesc => 'Restaurer depuis une sauvegarde complète ou importer les paramètres';

  @override
  String get settingsSearchPlaceholder => 'Rechercher dans les paramètres';

  @override
  String get settingsSearchNoResults => 'Aucun paramètre correspondant';

  @override
  String get setAsDefaultPlatform => 'Définir par défaut';

  @override
  String get currentDefaultPlatform => 'Par défaut';

  @override
  String moreBuiltinPlatforms(int count) {
    return 'Autres plateformes intégrées ($count)';
  }

  @override
  String get testConnection => 'Tester la connexion';

  @override
  String get testingConnection => 'Test de connexion...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return 'Connecté ($latencyMs ms, $count modèles trouvés)';
  }

  @override
  String connectionFailed(String error) {
    return 'Échec de connexion : $error';
  }

  @override
  String get globalModelParamsSection => 'Paramètres globaux par défaut';

  @override
  String get globalModelParamsFooter => 'Ces paramètres s\'appliquent globalement à toutes les plateformes et tous les modèles activés';

  @override
  String get resetToDefaults => 'Réinitialiser par défaut';

  @override
  String get resetToDefaultsSuccess => 'Paramètres par défaut restaurés';

  @override
  String get coreCapabilityTools => 'Outils principaux';

  @override
  String get basicUtilityTools => 'Utilitaires de base';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return '$enabled/$total activés';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return 'Plage valide : $min–$max tours';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return 'Plage valide : $min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return 'Gérer les modèles disponibles ($count)';
  }

  @override
  String get searchModelsPlaceholder => 'Rechercher des modèles';

  @override
  String get phoneLinkHostIpLabel => 'Adresse IP de l\'hôte';

  @override
  String get phoneLinkManualFieldsRequired => 'Veuillez saisir l\'adresse IP du bureau et le code d\'appairage à 6 chiffres.';

  @override
  String get aboutSourceCode => 'Code source';

  @override
  String get aboutFeatureMultiModel => 'Chat multi-modèles et multimodal';

  @override
  String get aboutFeatureMultiModelDesc => '13 plateformes d’IA sur 4 protocoles avec réflexion approfondie, pièces jointes et rendu Mermaid / SVG';

  @override
  String get aboutFeatureOfflineVoice => 'Voix locale hors ligne';

  @override
  String get aboutFeatureOfflineVoiceDesc => 'ONNX Runtime intégré avec dictée Whisper et lecture vocale multilingue Matcha / Supertonic hors ligne';

  @override
  String get aboutFeatureToolsAndImage => 'Outils Agent, images et MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => 'Recherche web à 13 moteurs, génération d’images cloud et ComfyUI, Skills, serveurs MCP, terminal et Computer Use';

  @override
  String get aboutFeatureMemoryRoleplay => 'Mémoire longue et jeu de rôle';

  @override
  String get aboutFeatureMemoryRoleplayDesc => 'Résumés glissants, mémoire globale inter-chats, Studio de fiches de personnage, World Info et paliers d’évolution';

  @override
  String get aboutFeaturePhoneLink => 'Phone Link (continuité LAN)';

  @override
  String get aboutFeaturePhoneLinkDesc => 'Appairage Wi-Fi chiffré de bout en bout pour reprendre un chat en direct, tout synchroniser et piloter les outils du PC';

  @override
  String get aboutFeatureLocalFirst => 'Local-first et sécurité chiffrée';

  @override
  String get aboutFeatureLocalFirstDesc => 'Recherche plein texte SQLite en arrière-plan, identifiants chiffrés par l’OS, sauvegardes protégées et 11 langues';

  @override
  String get viewAllLicenses => 'Voir toutes les licences open source';

  @override
  String get searchLicensesPlaceholder => 'Rechercher un paquet';

  @override
  String licenseEntryCount(int count) {
    return '$count licences';
  }

  @override
  String get noMatchingLicenses => 'Aucun paquet correspondant';

  @override
  String voiceModelIntegrityFailed(String name) {
    return 'Échec de la vérification d’intégrité de « $name ». Le cache corrompu a été nettoyé ; veuillez réessayer ou changer de source.';
  }

  @override
  String get dropFilesToAttachTitle => 'Déposez des fichiers à joindre';

  @override
  String get builtinLocation => 'Localisation et géocodage';

  @override
  String get builtinLocationDesc => 'Obtenir la position actuelle via l’autorisation système (avec repli IP direct sans proxy) et convertir lieux et coordonnées';

  @override
  String get builtinWeather => 'Prévisions météo';

  @override
  String get builtinWeatherDesc => 'Consulter la météo en temps réel et les prévisions jusqu’à 9 jours via MET Norway (ville, coordonnées ou position actuelle)';

  @override
  String chatSelectionCount(int count) {
    return '$count sélectionnés';
  }

  @override
  String get chatSelectionSelectAll => 'Tout';

  @override
  String get chatSelectionDeselectAll => 'Aucun';

  @override
  String get chatSelectionSelectRange => 'Plage';

  @override
  String get chatSelectionShareImage => 'Image';

  @override
  String get shareImagePreviewTitle => 'Partager en image';

  @override
  String get shareImageSaveButton => 'Enregistrer l\'image';

  @override
  String get shareImageGenerating => 'Génération…';

  @override
  String get shareImageThemeFollow => 'Auto';

  @override
  String get shareImageThemeLight => 'Clair';

  @override
  String get shareImageThemeDark => 'Sombre';

  @override
  String get shareImageShowThinking => 'Réflexion et outils';

  @override
  String get shareImageHideProfile => 'Masquer le profil';

  @override
  String get shareImageShowFooter => 'Illustration d’en-tête';

  @override
  String shareImageMessageCount(int count) {
    return '$count messages';
  }
}
