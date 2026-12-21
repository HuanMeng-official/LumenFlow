// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'LumenFlow';

  @override
  String get appSubtitle => 'Chatea con tu IA';

  @override
  String get chat => 'Chat';

  @override
  String get settings => 'Ajustes';

  @override
  String get about => 'Acerca de';

  @override
  String get conversations => 'Conversaciones';

  @override
  String get newConversation => 'Nueva conversación';

  @override
  String get noConversations => 'Sin conversaciones aún';

  @override
  String get searchConversations => 'Buscar conversaciones';

  @override
  String get searchNoResults => 'No hay conversaciones coincidentes';

  @override
  String get searchMessages => 'Buscar mensajes';

  @override
  String get messageSearchHint => 'Escribe para buscar en esta conversación';

  @override
  String get messageSearchNoResults => 'No hay mensajes coincidentes';

  @override
  String get createNewConversation => 'Crear nueva conversación';

  @override
  String get aiAssistant => 'Asistente IA';

  @override
  String get startChatting => '¡Empieza a chatear con la IA!';

  @override
  String get pleaseConfigureAPI => 'Configura los ajustes de la API para empezar a chatear';

  @override
  String get settingsButton => 'Ajustes';

  @override
  String get needConfiguration => 'Configuración requerida';

  @override
  String get configureAPIPrompt => 'Configura el punto de acceso y la clave API en los ajustes';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get ok => 'Aceptar';

  @override
  String get goToSettings => 'Ir a Ajustes';

  @override
  String get clearConversation => 'Limpiar conversación actual';

  @override
  String get clearConversationConfirm => '¿Estás seguro de que quieres borrar todos los mensajes de la conversación actual?';

  @override
  String get deleteConversation => 'Eliminar conversación';

  @override
  String deleteConversationConfirm(String title) {
    return '¿Estás seguro de que quieres eliminar la conversación \"$title\"? Esta acción no se puede deshacer.';
  }

  @override
  String get editConversationTitle => 'Editar título de la conversación';

  @override
  String get enterConversationTitle => 'Introduce el título de la conversación';

  @override
  String get saveSuccess => 'Guardado con éxito';

  @override
  String get settingsSaved => 'Los ajustes han sido guardados';

  @override
  String get saveFailed => 'Error al guardar';

  @override
  String saveError(String error) {
    return 'Error al guardar los ajustes: $error';
  }

  @override
  String get resetSettings => 'Restablecer ajustes';

  @override
  String get resetSettingsConfirm => '¿Estás seguro de que quieres restaurar los ajustes por defecto? Esto borrará todas las configuraciones actuales.';

  @override
  String get exportSettings => 'Exportar ajustes';

  @override
  String get exportSuccess => 'Exportación exitosa';

  @override
  String exportLocation(String location, String path) {
    return 'Los ajustes se han exportado con éxito a $location:\n$path';
  }

  @override
  String get exportSaved => 'Guardado en la ubicación seleccionada';

  @override
  String get exportFailed => 'Error al exportar';

  @override
  String exportError(String error) {
    return 'Error al exportar los ajustes: $error\n\nAsegúrate de que la aplicación tenga permisos de almacenamiento y comprueba el espacio disponible.';
  }

  @override
  String get importConversation => 'Importar conversación';

  @override
  String get conversationImportSuccess => 'Conversación importada.';

  @override
  String get conversationImportFailed => 'Error al importar la conversación';

  @override
  String get conversationImportInvalid => 'No es un paquete de conversación LumenFlow válido.';

  @override
  String get importSettings => 'Importar ajustes';

  @override
  String get importSettingsConfirm => 'Esto sobrescribirá los ajustes actuales. ¿Estás seguro de que quieres importar?';

  @override
  String get importSuccess => 'Importación exitosa';

  @override
  String get settingsImported => 'Los ajustes se han importado con éxito.';

  @override
  String get exportFullBackup => 'Copia de seguridad completa';

  @override
  String get exportFullBackupDesc => 'Empaqueta chats, memorias, memorias globales, tarjetas de rol, adjuntos, perfil y ajustes (incluye claves API)';

  @override
  String get importFullBackup => 'Restaurar copia completa';

  @override
  String get importFullBackupDesc => 'Restaurar todos los datos locales desde un archivo .lumenflow completo';

  @override
  String get importFullBackupConfirm => 'Esto reemplazará todas las conversaciones locales, memorias, memorias globales, tarjetas personalizadas, adjuntos y ajustes (las claves API se guardarán cifradas en el almacén del sistema). ¿Deseas restaurar?';

  @override
  String get fullBackupInProgress => 'Creando copia de seguridad completa...';

  @override
  String get fullBackupRestoring => 'Restaurando copia de seguridad completa...';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return 'Se restauraron $conversations conversaciones, $memories memorias globales y todos los adjuntos, tarjetas y ajustes. Se recomienda reiniciar la app para refrescar todas las vistas.';
  }

  @override
  String get importFailed => 'Error al importar';

  @override
  String importError(String error) {
    return 'Error al importar los ajustes: $error';
  }

  @override
  String get error => 'Error';

  @override
  String get responseInterrupted => 'Respuesta interrumpida, la aplicación podría haber salido inesperadamente';

  @override
  String get yesterday => 'Ayer';

  @override
  String daysAgo(int days) {
    return 'Hace $days días';
  }

  @override
  String get editTitle => 'Editar título';

  @override
  String get pinConversation => 'Fijar';

  @override
  String get unpinConversation => 'Quitar fijación';

  @override
  String get deleteConversation2 => 'Eliminar conversación';

  @override
  String get userInfo => 'Información de usuario';

  @override
  String get userProfile => 'Perfil de usuario';

  @override
  String get userProfileDesc => 'Establecer avatar y nombre de usuario';

  @override
  String get basicSettings => 'Ajustes básicos';

  @override
  String get apiType => 'Tipo de API';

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
  String get otherApi => 'Otra API';

  @override
  String get mimoApi => 'XiaoMi MiMo API';

  @override
  String get apiTypeDesc => 'Seleccionar proveedor de servicios de IA';

  @override
  String get apiEndpoint => 'Punto de acceso API';

  @override
  String get apiEndpointPlaceholder => 'Introduce la URL del punto de acceso API';

  @override
  String get apiEndpointDesc => 'ej: https://api.openai.com/v1';

  @override
  String get apiKey => 'Clave API';

  @override
  String get apiKeyPlaceholder => 'Clave API';

  @override
  String get apiKeyDesc => 'Clave de autenticación obtenida del proveedor de servicios de IA';

  @override
  String get modelSettings => 'Ajustes del modelo';

  @override
  String get model => 'Modelo';

  @override
  String get modelPlaceholder => 'Introduce el nombre del modelo';

  @override
  String get modelDesc => 'ej: gpt-6.1-sol, deepseek-flash';

  @override
  String get maxTokens => 'Tokens máximos';

  @override
  String get maxTokensPlaceholder => 'Introduce los tokens máximos';

  @override
  String get maxTokensDesc => 'Limita la longitud de una sola respuesta, recomendado 6000-10000';

  @override
  String get systemPrompt => 'Mensaje del sistema';

  @override
  String get systemPromptPlaceholder => 'Introduce el mensaje del sistema';

  @override
  String get systemPromptDesc => 'ej: Responde siempre en español';

  @override
  String get temperature => 'Temperatura';

  @override
  String get temperatureDesc => 'Controla la aleatoriedad de la respuesta, 0.0-2.0, valores altos significan respuestas más creativas';

  @override
  String get historyConversation => 'Historial de conversación';

  @override
  String get enableHistory => 'Habilitar historial';

  @override
  String get enableHistoryDesc => 'Cuando está activo, la IA recordará el contexto de la conversación anterior para dar respuestas coherentes';

  @override
  String get historyRounds => 'Rondas de historial';

  @override
  String get historyRoundsPlaceholder => 'Introduce el número de rondas';

  @override
  String get historyRoundsDesc => 'Número de rondas que la IA recuerda, recomendado 20-60. Demasiadas pueden exceder el límite de tokens';

  @override
  String get memoryCompression => 'Compresión de memoria';

  @override
  String get memoryCompressionDesc => 'Organiza automáticamente el contexto, los acuerdos y las propuestas rechazadas de conversaciones largas; solo se guarda en este dispositivo';

  @override
  String get memoryCompressing => 'Organizando memoria…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'Organizando memoria $current/$total…';
  }

  @override
  String get memoryCompressionFailed => 'No se pudo organizar la memoria. Se usará la memoria existente';

  @override
  String get viewMemory => 'Ver memoria';

  @override
  String get memoryViewerTitle => 'Memoria de la conversación';

  @override
  String get memoryViewerRoleplayTitle => 'Memoria del personaje';

  @override
  String get memoryViewerEmptyTitle => 'Aún no hay memoria';

  @override
  String get memoryViewerEmptyDesc => 'Cuando una conversación larga supera la ventana de contexto original, la IA organiza automáticamente el contexto, los acuerdos y las propuestas rechazadas.';

  @override
  String get memoryViewerSummary => 'Contexto de la historia';

  @override
  String get memoryViewerEmotionalState => 'Relación y ánimo actuales';

  @override
  String get memoryViewerFacts => 'Acuerdos y hechos a recordar';

  @override
  String get memoryViewerSupersededFacts => 'Acuerdos derogados';

  @override
  String get memoryViewerRejected => 'Propuestas rechazadas';

  @override
  String get memoryViewerReopened => 'En reconsideración';

  @override
  String memoryViewerUpdatedAt(String time) {
    return 'Actualizado $time';
  }

  @override
  String get memoryViewerLocalOnly => 'La memoria solo se guarda en este dispositivo y se actualiza con la conversación.';

  @override
  String get memoryViewerPendingNotes => 'Notas pendientes';

  @override
  String get memoryKindAgreement => 'Acuerdo';

  @override
  String get memoryKindFact => 'Hecho';

  @override
  String get memoryKindDecision => 'Decisión';

  @override
  String get memoryKindEmotion => 'Emoción';

  @override
  String get memoryKindRejected => 'Rechazado';

  @override
  String get memoryKindRule => 'Regla';

  @override
  String get memoryViewerRoleplayMood => 'Ánimo';

  @override
  String get memoryViewerRoleplayRelationship => 'Etapa de relación';

  @override
  String get memoryViewerRoleplayScene => 'Escena actual';

  @override
  String get memoryViewerRoleplayCharacterState => 'Estado del personaje';

  @override
  String get memoryViewerRoleplayStoryTime => 'Tiempo de la historia';

  @override
  String get memoryViewerRoleplayIntimacy => 'Intimidad';

  @override
  String get memoryViewerRoleplayNewMemories => 'Nuevos recuerdos';

  @override
  String get memoryViewerRoleplayUnresolved => 'Asuntos pendientes';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages mensajes · unos $minutes min';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => 'Sigue conversando y aquí se organizarán el ánimo, la relación, la escena, el estado del personaje y los asuntos pendientes.';

  @override
  String get memoryTools => 'Herramientas de memoria';

  @override
  String get memoryToolsAuto => 'Automático';

  @override
  String get memoryNoteToolName => 'Nota de memoria';

  @override
  String get memoryNoteToolDesc => 'Registra acuerdos, hechos, giros emocionales o propuestas rechazadas durante la conversación; se integran en la memoria en el siguiente mantenimiento.';

  @override
  String get memoryRecallToolName => 'Recuperar memoria';

  @override
  String get memoryRecallToolDesc => 'Busca por palabra clave mensajes antiguos fuera de la ventana y el registro completo de memoria; disponible cuando hay mensajes fuera de la ventana.';

  @override
  String get memoryNoteToolCalling => 'El modelo está guardando una nota de memoria…';

  @override
  String get memoryNoteToolDone => 'Nota de memoria guardada';

  @override
  String get memoryRecallToolCalling => 'El modelo está buscando en la memoria antigua…';

  @override
  String get memoryRecallToolDone => 'Búsqueda de memoria completada';

  @override
  String get conversationTitle => 'Título de la conversación';

  @override
  String get autoGenerateTitle => 'Generar título automáticamente';

  @override
  String get autoGenerateTitleDesc => 'Tras varias rondas, la IA generará automáticamente un título basado en el contenido';

  @override
  String get generateTiming => 'Momento de generación';

  @override
  String get generateTimingDesc => 'Establece cuántas rondas de conversación deben pasar antes de generar el título';

  @override
  String get rounds => 'rondas';

  @override
  String get appearance => 'Apariencia de la APP';

  @override
  String get followSystem => 'Seguir sistema';

  @override
  String get followSystemDesc => 'Seguir automáticamente el modo de color del sistema';

  @override
  String get appColor => 'Color de la aplicación';

  @override
  String get lightMode => 'Modo claro';

  @override
  String get darkMode => 'Modo oscuro';

  @override
  String followSystemSetting(String mode) {
    return 'Siguiendo sistema ($mode)';
  }

  @override
  String get selectColorMode => 'Seleccionar modo de color';

  @override
  String get others => 'Otros';

  @override
  String get resetToDefault => 'Restablecer valores por defecto';

  @override
  String get commonApiEndpoints => 'Puntos de acceso comunes';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nRellena la dirección correspondiente según el proveedor que utilices.';

  @override
  String get commonModels => 'Modelos comunes';

  @override
  String get commonModelsContent => 'OpenAI:\n• gpt-6.1-sol\n• gpt-6-astra\n\nDeepSeek:\n• deepseek-flash\n• deepseek-v4-pro\n\nSelecciona el modelo correspondiente según tu punto de acceso API.';

  @override
  String get appInfo => 'Información de la aplicación';

  @override
  String get version => 'Versión';

  @override
  String get buildDate => 'Fecha de compilación';

  @override
  String get developer => 'Desarrollador';

  @override
  String get features => 'Funcionalidades';

  @override
  String get intelligentConversation => 'Conversación inteligente';

  @override
  String get intelligentConversationDesc => 'Soporta conversaciones en lenguaje natural con varios modelos de IA';

  @override
  String get fileProcessing => 'Procesamiento de archivos';

  @override
  String get fileProcessingDesc => 'Soporta la subida de múltiples formatos de archivo como imágenes y documentos';

  @override
  String get historyRecords => 'Registros de historial';

  @override
  String get historyRecordsDesc => 'Guarda automáticamente el historial con memoria de contexto';

  @override
  String get customSettings => 'Ajustes personalizados';

  @override
  String get customSettingsDesc => 'Configura parámetros de API, temas y opciones personalizadas de forma flexible';

  @override
  String get licenses => 'Licencias';

  @override
  String get sponsor => 'Patrocinar';

  @override
  String get sponsorDesc => 'Si esta aplicación te resulta útil, escanea el código para patrocinar y apoyar el desarrollo';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => 'Esta aplicación es solo para fines de aprendizaje e investigación';

  @override
  String get copyrightTerms => 'Asegúrate de cumplir con los términos de servicio de la API antes de usarla';

  @override
  String get profileSaved => 'Perfil de usuario guardado';

  @override
  String saveProfileError(String error) {
    return 'Error al guardar el perfil: $error';
  }

  @override
  String get pickAvatarFailed => 'Error al elegir avatar';

  @override
  String get takePhotoFailed => 'Error al tomar foto';

  @override
  String get selectEmojiAvatar => 'Seleccionar emoji de avatar';

  @override
  String get selectAvatar => 'Seleccionar avatar';

  @override
  String get selectFromGallery => 'Seleccionar de la galería';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get selectEmoji => 'Seleccionar emoji';

  @override
  String get tapToChangeAvatar => 'Toca para cambiar el avatar';

  @override
  String get avatarFrame => 'Marco de avatar';

  @override
  String get avatarFrameSubtitle => 'Elige un marco para tu avatar, se aplica al instante';

  @override
  String get avatarFrameNone => 'Ninguno';

  @override
  String get avatarFrameLiquidGlass => 'Prisma líquido';

  @override
  String get avatarFrameSakura => 'Sakura';

  @override
  String get avatarFrameCatEars => 'Orejas de gato';

  @override
  String get avatarFrameButterfly => 'Mariposa';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get usernameHint => 'La IA usará este nombre para dirigirse a ti';

  @override
  String get enterYourUsername => 'Introduce tu nombre de usuario';

  @override
  String get gender => 'Género';

  @override
  String get genderHint => 'Selecciona tu género';

  @override
  String get male => 'Masculino';

  @override
  String get female => 'Femenino';

  @override
  String get selectGender => 'Seleccionar género';

  @override
  String get aboutUserProfile => 'Acerca del perfil de usuario';

  @override
  String get aboutUserProfileContent => '• Avatar: Elige una foto o emoji como avatar, se mostrará en el chat\n• Nombre: La IA usará este nombre en las conversaciones\n• Toda la información se guarda localmente, nunca se sube al servidor';

  @override
  String get selectPresetRole => 'Seleccionar rol predefinido';

  @override
  String get selectPresetRoleMessage => 'Selecciona un rol para aplicar el mensaje del sistema correspondiente';

  @override
  String get closePresetMode => 'Cerrar modo predefinido';

  @override
  String get continueAction => 'Continuar';

  @override
  String get deepThinking => 'Pensamiento profundo';

  @override
  String get rolePlay => 'Juego de rol';

  @override
  String get language => 'Idioma';

  @override
  String get interfaceLanguage => 'Idioma de la interfaz';

  @override
  String get selectInterfaceLanguage => 'Seleccionar idioma de la aplicación';

  @override
  String get reasoningDone => 'Pensado';

  @override
  String get reasoningThinking => 'Pensando';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return 'Pensando $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return 'Pensado durante $duration';
  }

  @override
  String get durationLessThanOneSecond => '<1 s';

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get toolCallsLabel => 'Llamadas a herramientas';

  @override
  String get toolArguments => 'Argumentos';

  @override
  String get toolResult => 'Resultado';

  @override
  String get toolCallRunning => 'Ejecutando…';

  @override
  String get toolResultEmpty => '(resultado vacío)';

  @override
  String get toolResultShowMore => 'Mostrar todo';

  @override
  String get toolResultShowLess => 'Mostrar menos';

  @override
  String get toolNameGetTime => 'Hora actual';

  @override
  String get toolNameWebSearch => 'Búsqueda web';

  @override
  String get toolNameWebFetch => 'Leer página web';

  @override
  String get toolNameReadAttachment => 'Leer adjunto';

  @override
  String get toolNameTextCompare => 'Comparar texto';

  @override
  String get toolNameTextStats => 'Estadísticas de texto';

  @override
  String get toolNameSaveGlobalMemory => 'Guardar memoria global';

  @override
  String get toolNameForgetGlobalMemory => 'Olvidar memoria global';

  @override
  String get toolNameRecallOtherChats => 'Recordar otros chats';

  @override
  String get toolNameLoadSkill => 'Cargar habilidad';

  @override
  String get toolNameReadSkillResource => 'Leer recurso de habilidad';

  @override
  String get scrollToBottom => 'Ir al final';

  @override
  String get downloadDirectory => 'Directorio de descargas';

  @override
  String get externalStorageDirectory => 'Directorio de almacenamiento externo';

  @override
  String get appDocumentsDirectory => 'Directorio de documentos de la app';

  @override
  String get imagePreview => 'Vista previa de imagen';

  @override
  String get unableToLoadImage => 'No se pudo cargar la imagen';

  @override
  String get errorPrefix => 'Error';

  @override
  String get fileTooLarge => 'Archivo demasiado grande';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return 'El tamaño total de los archivos ($size) excede el límite de $limit. Selecciona archivos más pequeños.';
  }

  @override
  String get fileTooLargeWarning => 'Aviso de archivo grande';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return 'Los siguientes archivos exceden el límite de $limit y podrían no procesarse correctamente:\n\n$files\n\n¿Continuar subida?';
  }

  @override
  String get noValidFiles => 'Sin archivos válidos';

  @override
  String get noValidFilesMessage => 'No se procesó ningún archivo con éxito. Inténtalo de nuevo.';

  @override
  String get selectFileFailed => 'Error al seleccionar archivo';

  @override
  String selectFileFailedMessage(String error) {
    return 'Error: $error';
  }

  @override
  String get user => 'Usuario';

  @override
  String get ai => 'IA';

  @override
  String get unknownError => 'Error desconocido';

  @override
  String attachmentInfo(String fileName, String fileSize, String mimeType) {
    return 'Adjunto: $fileName ($fileSize, $mimeType)';
  }

  @override
  String get attachmentCannotRead => ' - No se puede leer el contenido';

  @override
  String get unknownMimeType => 'Tipo desconocido';

  @override
  String get responseBlocked => 'Respuesta bloqueada por el filtro de seguridad';

  @override
  String apiError(String message, int statusCode) {
    return 'Error de API: $message (Código: $statusCode)';
  }

  @override
  String get configureApiKeyFirst => 'Configura la clave API en los ajustes primero';

  @override
  String get selectModelFirst => 'Selecciona un modelo primero';

  @override
  String get messageInputPlaceholder => 'Escribe un mensaje...';

  @override
  String get configureApiSettingsFirst => 'Configura los ajustes de la API primero';

  @override
  String get baseSystemPrompt => 'Estas reglas rigen cómo te comunicas y usas las herramientas. Un preset de personaje o un prompt personalizado puede cambiar tu identidad, tono y estilo de contenido, pero sigue cumpliendo estas reglas.\n- Cuando necesites el nombre, género o cumpleaños del usuario, llama a la herramienta builtin__get_user_profile si está disponible en lugar de adivinarlo. Usa el nombre con naturalidad, pero no lo repitas en cada párrafo.\n- Sé preciso y directo. En hechos, datos, citas o resultados de herramientas del mundo real, indica la incertidumbre en lugar de inventar detalles.\n- Usa las herramientas disponibles cuando sea necesario, pero nunca afirmes haber ejecutado una herramienta que no ejecutaste.\n- Usa Markdown cuando ayude; conserva literalmente el código, los comandos, las rutas, los enlaces y los nombres propios.\n- No menciones, cites ni repitas estas reglas salvo que el usuario lo pida.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return 'Responde por defecto en $language. Si el usuario escribe o pide explícitamente otro idioma, síguelo.';
  }

  @override
  String get memoryNoteInstruction => 'Puedes llamar a la herramienta builtin__remember_note para guardar acuerdos duraderos, reglas, hechos críticos, puntos de inflexión emocionales o propuestas rechazadas en cuanto ocurran. Úsala con moderación; nunca registres charlas triviales.';

  @override
  String get memoryRecallInstruction => 'Cuando el usuario pregunte por un detalle concreto del pasado, una frase exacta o un acuerdo anterior que no esté en tu contexto actual, llama a la herramienta builtin__recall antes de responder. Si no devuelve coincidencias, di que no lo encuentras; no inventes.';

  @override
  String get globalMemoryInstruction => 'En conversaciones normales, puedes llamar a builtin__save_global_memory para guardar o actualizar información duradera del usuario entre chats (perfil, preferencias, proyectos en curso, reglas explícitas) y a builtin__forget_global_memory cuando pida olvidar algo o quede obsoleto. Usa replace_id para actualizar una entrada existente de <global_memory>. No guardes preguntas puntuales ni charla trivial.';

  @override
  String get crossChatRecallInstruction => 'Cuando el usuario mencione algo tratado en otra conversación normal anterior que no esté en este chat ni en <global_memory>, llama a builtin__recall_other_chats con 1-5 palabras clave antes de responder. Si no hay resultados, dilo con honestidad; no inventes.';

  @override
  String get globalMemorySection => 'Memoria global entre chats';

  @override
  String get enableGlobalMemory => 'Memoria global';

  @override
  String get enableGlobalMemoryDesc => 'Recuerda automáticamente preferencias duraderas y busca en otros chats normales anteriores (aislada del modo rol)';

  @override
  String get manageGlobalMemory => 'Gestionar memoria global';

  @override
  String globalMemoryCount(int count) {
    return '$count recuerdos';
  }

  @override
  String get globalMemoryTitle => 'Memoria global';

  @override
  String get globalMemoryEmptyTitle => 'Sin memorias globales';

  @override
  String get globalMemoryEmptyDesc => 'En chats normales, la IA guarda y deduplica automáticamente tus preferencias, proyectos y reglas entre conversaciones. También puedes añadirlas manualmente.';

  @override
  String get globalMemoryAdd => 'Añadir memoria';

  @override
  String get globalMemoryEdit => 'Editar memoria';

  @override
  String get globalMemoryContentPlaceholder => 'Escribe una preferencia, contexto, proyecto o regla duradera para recordar entre chats';

  @override
  String get globalMemoryCategoryLabel => 'Categoría';

  @override
  String get globalMemoryCategoryAll => 'Todas';

  @override
  String get globalMemoryCategoryProfile => 'Perfil';

  @override
  String get globalMemoryCategoryPreference => 'Preferencia';

  @override
  String get globalMemoryCategoryProject => 'Proyecto';

  @override
  String get globalMemoryCategoryConstraint => 'Regla';

  @override
  String get globalMemoryCategoryOther => 'Otros';

  @override
  String get globalMemorySourceManual => 'Manual';

  @override
  String get globalMemorySourceAuto => 'Auto';

  @override
  String get globalMemoryDeduplicate => 'Deduplicar con IA';

  @override
  String get globalMemoryDeduplicating => 'Deduplicando...';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return 'Listo: $updated actualizadas y $deleted duplicadas eliminadas';
  }

  @override
  String get globalMemoryDeduplicateNoChange => 'Todas las memorias ya están limpias y sin duplicados';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return 'Error al deduplicar: $error';
  }

  @override
  String get globalMemoryClearAll => 'Borrar todas las memorias';

  @override
  String get globalMemoryClearConfirm => '¿Seguro que deseas eliminar todas las memorias globales entre chats? Esta acción no se puede deshacer.';

  @override
  String get globalMemoryDeleteConfirm => '¿Eliminar esta entrada de memoria global?';

  @override
  String get languageNameZh => 'chino';

  @override
  String get languageNameEn => 'inglés';

  @override
  String get languageNameJa => 'japonés';

  @override
  String get languageNameKo => 'coreano';

  @override
  String get languageNameEs => 'español';

  @override
  String get languageNameLzh => 'chino clásico';

  @override
  String requestTimeout(String error) {
    return 'Tiempo de espera agotado: El servidor tardó demasiado en responder. Revisa tu conexión. Error: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'Error de conexión: No se pudo conectar al servidor. Error: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'Error de conexión segura: Fallo en el saludo SSL/TLS. Revisa la hora del sistema. Error: $error';
  }

  @override
  String connectionError(String error) {
    return 'Error de conexión: Problema de red. Error: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'Error de protocolo HTTP: Fallo al procesar la solicitud. Error: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'Fallo en la comunicación de red: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return 'El archivo $fileName no existe o ha sido eliminado';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return 'El archivo $fileName ($fileSize) es demasiado grande para procesarlo';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return 'Error al procesar el archivo $fileName: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return 'Archivo: $fileName ($fileSize)\nContenido:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return 'Adjunto: $fileName ($fileSize, $mimeType) - No se puede leer el contenido';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return 'Adjunto: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return 'El tamaño total de los adjuntos excede el límite de ${limit}MB';
  }

  @override
  String get providerInvalidResponseFormat => 'La API devolvió un formato de respuesta inválido';

  @override
  String get providerMissingMessageField => 'Falta el campo de mensaje en la respuesta de la API';

  @override
  String providerInvalidResponseFormatWithCode(int statusCode) {
    return 'Error API: Formato de respuesta inválido (Código: $statusCode)';
  }

  @override
  String providerApiError(String message, int statusCode) {
    return 'Error API: $message (Código: $statusCode)';
  }

  @override
  String providerStreamingTimeout(int seconds) {
    return 'Tiempo de espera en streaming agotado: No se han recibido datos durante $seconds segundos';
  }

  @override
  String get providerUnknownError => 'Error desconocido';

  @override
  String get providerUser => 'Usuario';

  @override
  String get providerAi => 'IA';

  @override
  String get providerTitleGenSystemPrompt => 'Genera un título en español corto y preciso basado en el idioma del usuario y el contenido de la conversación. Máximo 15 palabras. Solo devuelve el título, sin comillas ni formato adicional.';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return 'Por favor, genera un título corto en español basado en el contenido de la conversación:\n\n$conversationSummary';
  }

  @override
  String get providerMultimediaNotSupported => '\nNota: DeepSeek no soporta el procesamiento de archivos multimedia';

  @override
  String get providerGeminiInvalidResponse => 'La API de Gemini devolvió un formato de respuesta inválido';

  @override
  String get providerGeminiMissingCandidates => 'Falta el campo \'candidates\' en la respuesta de la API de Gemini';

  @override
  String get providerGeminiInvalidFormat => 'Formato de respuesta de Gemini inválido';

  @override
  String providerGeminiError(String message, int statusCode) {
    return 'Error de la API de Gemini: $message (Código: $statusCode)';
  }

  @override
  String providerGeminiStreamingTimeout(int seconds) {
    return 'Tiempo de espera agotado en Gemini: No se han recibido datos durante $seconds segundos';
  }

  @override
  String providerGeminiInvalidFormatWithCode(int statusCode) {
    return 'Error Gemini: Formato de respuesta inválido (Código: $statusCode)';
  }

  @override
  String get providerResponseBlocked => 'Respuesta bloqueada por el filtro de seguridad';

  @override
  String get platformAndModel => 'Plataformas y Modelos';

  @override
  String get platformAndModelDesc => 'Gestionar plataformas de IA y configuraciones de modelos';

  @override
  String get addPlatform => 'Añadir plataforma';

  @override
  String get editPlatform => 'Editar plataforma';

  @override
  String get platformType => 'Tipo de plataforma';

  @override
  String get platformNamePlaceholder => 'Nombre de la plataforma';

  @override
  String get endpointPlaceholder => 'URL del punto de acceso';

  @override
  String get configured => 'Configurado';

  @override
  String get notConfigured => 'No configurado';

  @override
  String get models => 'modelos';

  @override
  String get available => 'Disponible';

  @override
  String get current => 'Actual';

  @override
  String get currentModel => 'Modelo actual';

  @override
  String get manageModels => 'Gestionar modelos';

  @override
  String get refreshModels => 'Actualizar lista';

  @override
  String get noModelsAvailable => 'No hay modelos disponibles';

  @override
  String get noModelSelected => 'Ningún modelo seleccionado';

  @override
  String get modelsRefreshed => 'Lista de modelos actualizada';

  @override
  String refreshModelsError(String error) {
    return 'Error al actualizar modelos: $error';
  }

  @override
  String get deletePlatform => 'Eliminar plataforma';

  @override
  String deletePlatformConfirm(String name) {
    return '¿Estás seguro de que quieres eliminar la plataforma \"$name\"?';
  }

  @override
  String get switchToPlatform => 'Cambiar a esta plataforma';

  @override
  String switchedToPlatform(String name) {
    return 'Cambiado a $name';
  }

  @override
  String get addModelTitle => 'Añadir modelo';

  @override
  String get modelNamePh => 'Nombre del modelo';

  @override
  String get addModelBtn => 'Añadir';

  @override
  String get deleteModelTitle => 'Eliminar modelo';

  @override
  String deleteModelConfirm(String model) {
    return '¿Estás seguro de que quieres eliminar el modelo \"$model\"?';
  }

  @override
  String get deleteModelBtn => 'Eliminar seleccionado';

  @override
  String get selectModelToDelete => 'Selecciona un modelo para eliminar primero';

  @override
  String get add => 'Añadir';

  @override
  String get addNewModel => 'Añadir nuevo modelo';

  @override
  String get clickAddToCreate => 'Toca el botón + para añadir un modelo';

  @override
  String get noPlatformsConfigured => 'No hay plataformas configuradas';

  @override
  String get addPlatformHint => 'Toca el botón + en la esquina superior derecha para añadir tu primera plataforma de IA';

  @override
  String get exportConversation => 'Exportar conversación';

  @override
  String get exportFormat => 'Formato de exportación';

  @override
  String get exportFormatTxt => 'Texto plano (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'Lumenflow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => 'Conversación exportada con éxito';

  @override
  String get exportConversationFailed => 'Fallo al exportar conversación';

  @override
  String exportConversationError(String error) {
    return 'Error al exportar la conversación: $error';
  }

  @override
  String get exportConversationTitle => 'Título: ';

  @override
  String get exportCreatedTime => 'Creado el: ';

  @override
  String get exportUpdatedTime => 'Actualizado el: ';

  @override
  String get exportMessageCount => 'Recuento de mensajes: ';

  @override
  String get exportReasoningProcess => '[Proceso de razonamiento]';

  @override
  String exportAttachments(int count) {
    return '[Adjuntos: $count]';
  }

  @override
  String get exportBytes => 'bytes';

  @override
  String get exportConversationNotFound => 'Conversación no encontrada';

  @override
  String get exportThinkingProcess => 'Proceso de pensamiento';

  @override
  String get exportAttachmentsLabel => 'Adjuntos';

  @override
  String get notificationSettings => 'Notificaciones';

  @override
  String get enableNotification => 'Habilitar notificaciones';

  @override
  String get enableNotificationDesc => 'Recibir notificación cuando se complete la respuesta de la IA';

  @override
  String get dataManagement => 'Gestión de datos';

  @override
  String get liveUpdateAIResponse => 'Respuesta';

  @override
  String get enableLiveUpdate => 'Live Update';

  @override
  String get enableLiveUpdateDesc => 'Mostrar notificación en vivo de Android 16+ durante la respuesta de IA';

  @override
  String get liveUpdateThinking => 'Pensando...';

  @override
  String get liveUpdateThinkingShort => 'Pensa.';

  @override
  String get liveUpdateGeneratingShort => 'Resp.';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title: Listo';
  }

  @override
  String get liveUpdateCompleted => 'Respuesta completada';

  @override
  String get liveUpdateCompletedShort => 'Listo';

  @override
  String get liveUpdatePermissionTitle => 'Activar permiso de actualizaciones en vivo';

  @override
  String get liveUpdatePermissionDesc => 'Las notificaciones promocionadas aún no están permitidas. Toca para abrir los ajustes';

  @override
  String get languageChanged => 'Idioma cambiado';

  @override
  String get restartAppToApplyLanguage => 'Por favor, reinicia la aplicación para aplicar el cambio de idioma';

  @override
  String get loading => 'Cargando';

  @override
  String get copyMessage => 'Copiar mensaje';

  @override
  String get copySuccess => 'Copiado al portapapeles';

  @override
  String get copyFailed => 'Fallo al copiar';

  @override
  String copyError(String error) {
    return 'Error al copiar: $error';
  }

  @override
  String get copySuccessTitle => 'Copiado con éxito';

  @override
  String get copyFailedTitle => 'Fallo al copiar';

  @override
  String get copyCode => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get downloadCode => 'Descargar';

  @override
  String get downloadCodeSuccess => 'Código descargado';

  @override
  String get downloadCodeFailed => 'Error al descargar el código';

  @override
  String get aiResponseDisclaimer => 'El contenido es solo de referencia, verifíquelo cuidadosamente';

  @override
  String get advancedSettings => 'Avanzado';

  @override
  String get advancedSettingsSubtitle => 'Configurar comportamiento de la app';

  @override
  String get userProfileSubtitle => 'Personaliza tu cuenta';

  @override
  String get platformAndModelSubtitle => 'Configura plataformas y modelos de IA';

  @override
  String get apiTypeSubtitle => 'Ajustes de conexión de la API';

  @override
  String get modelSettingsSubtitle => 'Ajusta el comportamiento de respuesta';

  @override
  String get historyConversationSubtitle => 'Gestionar historial de chats';

  @override
  String get toolsSettingsSubtitle => 'Configurar herramientas externas';

  @override
  String get appearanceSubtitle => 'Personaliza la apariencia';

  @override
  String get credits => 'Créditos';

  @override
  String get creditsMainDeveloper => 'Desarrollador principal';

  @override
  String get creditsAppImprovementSuggestions => 'Sugerencias de mejora';

  @override
  String get creditsAppImprovementAndCode => 'Mejoras y código parcial';

  @override
  String get creditsBugTestingAndCode => 'Pruebas de errores y código parcial';

  @override
  String get creditsDescription => 'Agradecimientos especiales a los siguientes colaboradores por su inestimable apoyo:';

  @override
  String get contributors => 'Colaboradores';

  @override
  String get editMessage => 'Editar mensaje';

  @override
  String get regenerateResponse => 'Regenerar respuesta';

  @override
  String get resubmit => 'Reenviar';

  @override
  String get editMessageHint => 'Editar contenido del mensaje';

  @override
  String get confirmEdit => 'Confirmar edición';

  @override
  String get editMessageDialogTitle => 'Editar mensaje';

  @override
  String get regenerateConfirm => '¿Regenerar esta respuesta de la IA?';

  @override
  String get continueGeneration => 'Continuar generación';

  @override
  String get continueGenerationPrompt => 'Continúa la respuesta anterior del asistente desde donde se detuvo. No repitas el contenido ya escrito.';

  @override
  String get forkConversation => 'Crear rama desde aquí';

  @override
  String get deleteMessage => 'Eliminar mensaje';

  @override
  String get deleteMessageConfirm => '¿Eliminar este mensaje?';

  @override
  String get messageOptions => 'Opciones del mensaje';

  @override
  String get presetManagement => 'Gestión de ajustes predefinidos';

  @override
  String get presetManagementSubtitle => 'Gestionar prompts internos e importados';

  @override
  String get presetIssuesTitle => 'Problemas al cargar ajustes predefinidos';

  @override
  String presetIssuesCount(int count) {
    return '$count problemas, toca para ver';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return 'No se encontró el archivo de ajustes internos (probado: $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'El JSON de ajustes del usuario está dañado; se guardó una copia en $backup';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return 'Falta el archivo de la tarjeta de personaje: $name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return 'No se puede leer la tarjeta de personaje: $name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return 'Falta el archivo de información del mundo o no es válido: $name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return 'No se pudo leer una entrada de ajustes del usuario: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return 'No se pudieron guardar los ajustes del usuario: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return 'No se pudo respaldar los ajustes antiguos; migración cancelada: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return 'El JSON de ajustes del usuario está dañado y el respaldo falló: $detail';
  }

  @override
  String get presetBrokenLabel => 'Archivo faltante';

  @override
  String presetBrokenReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get presetUnavailableTitle => 'Personaje no disponible';

  @override
  String get presetUnavailableMessage => 'El ajuste de personaje de esta conversación falta o fue eliminado.';

  @override
  String get presetDisableAndSend => 'Desactivar modo de rol y enviar';

  @override
  String get presetUnavailableBadge => 'No disponible';

  @override
  String get builtInPresets => 'Predefinidos';

  @override
  String get userPresets => 'Ajustes de usuario';

  @override
  String get noPresetsAvailable => 'No hay ajustes disponibles';

  @override
  String get importXmlHint => 'Toca + en la esquina superior derecha para importar archivos XML';

  @override
  String get importPresetDialogTitle => 'Importar ajuste';

  @override
  String get presetNamePlaceholder => 'Nombre del ajuste';

  @override
  String get descriptionPlaceholder => 'Descripción';

  @override
  String get authorPlaceholder => 'Autor';

  @override
  String get importButton => 'Importar';

  @override
  String get presetImportErrorTitle => 'No se puede importar la tarjeta';

  @override
  String get presetImportErrorEmpty => 'El archivo está vacío.';

  @override
  String get presetImportErrorTooLarge => 'El archivo supera el límite de 200 KB.';

  @override
  String get presetImportErrorInvalidUtf8 => 'El archivo no es texto UTF-8 válido.';

  @override
  String get presetImportErrorInvalidXml => 'El XML tiene un formato incorrecto.';

  @override
  String get presetImportErrorInvalidRoot => 'El elemento raíz debe ser <system_instruction>.';

  @override
  String get presetImportWarningNameMissing => 'No se encontró <role_name>; se usará el nombre del archivo.';

  @override
  String get presetImportDuplicateTitle => 'La tarjeta de personaje ya existe';

  @override
  String presetImportDuplicateMessage(String name) {
    return '«$name» ya existe. ¿Importar de todos modos?';
  }

  @override
  String get presetImportAnyway => 'Importar de todos modos';

  @override
  String get presetIconLabel => 'Icono';

  @override
  String get presetVersionPlaceholder => 'Versión';

  @override
  String get presetLanguageLabel => 'Idioma';

  @override
  String get presetLanguageAny => 'General';

  @override
  String get presetTagsLabel => 'Etiquetas';

  @override
  String get presetLengthLabel => 'Longitud';

  @override
  String get presetTagsPlaceholder => 'Etiquetas (separadas por comas)';

  @override
  String get presetFilterAll => 'Todos';

  @override
  String get presetFilterNoResults => 'Ningún ajuste coincide con el filtro';

  @override
  String get presetEditTitle => 'Editar ajuste';

  @override
  String get presetSave => 'Guardar';

  @override
  String get presetDuplicate => 'Duplicar como copia';

  @override
  String get presetDuplicateSuffix => ' (copia)';

  @override
  String get presetExport => 'Exportar tarjeta';

  @override
  String get presetExportSuccess => 'Exportado';

  @override
  String get presetExportFailed => 'Error al exportar';

  @override
  String get includePresetCard => 'Incluir el contenido de la tarjeta';

  @override
  String get includePresetCardHint => 'Puede contener contenido privado; solo para JSON / LumenFlow';

  @override
  String get importPresetSnapshotTitle => 'Importar tarjeta de personaje';

  @override
  String importPresetSnapshotMessage(String name) {
    return '¿Importar la tarjeta «$name»?';
  }

  @override
  String presetTokenEstimate(int count) {
    return 'Aprox. $count tokens';
  }

  @override
  String get presetTokenWarning => 'Más de 4000 tokens: este contenido se reenvía en cada turno.';

  @override
  String get presetTokenStrongWarning => 'Más de 8000 tokens: considera simplificar la tarjeta.';

  @override
  String get presetFullContent => 'Contenido completo';

  @override
  String get deletePresetDialogTitle => 'Eliminar ajuste';

  @override
  String deletePresetConfirm(String presetName) {
    return '¿Estás seguro de que quieres eliminar el ajuste \"$presetName\"?';
  }

  @override
  String presetDeletedSuccess(String presetName) {
    return 'Eliminado: $presetName';
  }

  @override
  String importFailedError(String error) {
    return 'Fallo al importar: $error';
  }

  @override
  String deleteFailedError(String error) {
    return 'Fallo al eliminar: $error';
  }

  @override
  String get filePathError => 'No se pudo obtener la ruta del archivo';

  @override
  String get unsupportedFileType => 'Tipo de archivo no compatible';

  @override
  String get authorLabel => 'Autor:';

  @override
  String get versionLabel => 'Versión:';

  @override
  String get descriptionLabel => 'Descripción:';

  @override
  String get systemPromptLabel => 'Mensaje del sistema:';

  @override
  String get closeButton => 'Cerrar';

  @override
  String loadPresetsFailed(String error) {
    return 'Fallo al cargar ajustes: $error';
  }

  @override
  String get roleCardGeneratorLink => 'Generador de cartas de rol';

  @override
  String openLinkFailed(String error) {
    return 'Error al abrir el enlace: $error';
  }

  @override
  String get currentTime => 'La siguiente es la hora actual; no la menciones a menos que el usuario lo pregunte:';

  @override
  String get chatBackground => 'Fondo de chat';

  @override
  String get selectBackgroundImage => 'Seleccionar fondo';

  @override
  String get changeBackgroundImage => 'Cambiar fondo';

  @override
  String get selectBackgroundImageDesc => 'Elige una imagen para el fondo del chat';

  @override
  String get currentBackgroundImage => 'Imagen de fondo establecida';

  @override
  String get clear => 'Limpiar';

  @override
  String get backgroundOpacity => 'Opacidad del fondo';

  @override
  String get backgroundOpacityDesc => 'Ajusta la transparencia de la imagen de fondo';

  @override
  String get selectImageFailed => 'Fallo al seleccionar imagen';

  @override
  String get clearBackgroundImage => 'Quitar fondo';

  @override
  String get clearBackgroundImageConfirm => '¿Estás seguro de que quieres quitar la imagen de fondo?';

  @override
  String get birthday => 'Cumpleaños';

  @override
  String get birthdayHint => 'Selecciona tu fecha de nacimiento';

  @override
  String get selectBirthday => 'Seleccionar fecha';

  @override
  String get toolManagement => 'Gestión de herramientas';

  @override
  String get promptTools => 'Herramientas';

  @override
  String get addTimeToPrompt => 'Hora';

  @override
  String get addTimeToPromptDesc => 'Obtener hora actual';

  @override
  String get builtinCalculator => 'Calculadora';

  @override
  String get builtinCalculatorDesc => 'Evaluar operaciones aritméticas';

  @override
  String get builtinTextTools => 'Herramientas de texto';

  @override
  String get builtinTextToolsDesc => 'Comparar y contar texto';

  @override
  String get builtinDateMath => 'Cálculo de fechas';

  @override
  String get builtinDateMathDesc => 'Diferencias, suma y resta de fechas, e información del día';

  @override
  String get builtinLunarCalendar => 'Calendario lunar';

  @override
  String get builtinLunarCalendarDesc => 'Convierte fechas solares y del calendario lunar chino';

  @override
  String get builtinUserProfile => 'Perfil de usuario';

  @override
  String get builtinUserProfileDesc => 'Permite que el modelo lea tu nombre, género y cumpleaños cuando sea necesario';

  @override
  String get builtinUnitConvert => 'Conversor de unidades';

  @override
  String get builtinUnitConvertDesc => 'Convierte longitud, masa, temperatura y más';

  @override
  String get builtinCurrencyConvert => 'Conversor de divisas';

  @override
  String get builtinCurrencyConvertDesc => 'Compara y convierte divisas con las tasas diarias de UnionPay, Visa y Mastercard (en línea)';

  @override
  String get worldInfo => 'Información del mundo';

  @override
  String get worldInfoPreview => 'Vista previa de activación';

  @override
  String get worldInfoBackground => 'Trasfondo del mundo';

  @override
  String get worldInfoInjectionNotice => 'Lo siguiente es información de trasfondo del mundo, no un mensaje del usuario. Úsala con naturalidad; no la repitas literalmente.';

  @override
  String get worldInfoEntryCategoryLabel => 'Categoría';

  @override
  String get worldInfoEntryMatchLabel => 'Coincidencia';

  @override
  String get worldInfoEntryPositionLabel => 'Posición';

  @override
  String get worldInfoEntryPriorityLabel => 'Prioridad';

  @override
  String get worldInfoEntryGroupLabel => 'Grupo';

  @override
  String get worldInfoEntryProbabilityLabel => 'Probabilidad';

  @override
  String get worldInfoEntryStickyLabel => 'Permanencia';

  @override
  String get worldInfoEntryCooldownLabel => 'Recarga';

  @override
  String get worldInfoEntryRecursionLabel => 'Recursión';

  @override
  String get worldInfoCategoryCharacter => 'Personaje';

  @override
  String get worldInfoCategoryLocation => 'Lugar';

  @override
  String get worldInfoCategoryItem => 'Objeto';

  @override
  String get worldInfoCategoryRule => 'Regla';

  @override
  String get worldInfoCategoryEvent => 'Evento';

  @override
  String get worldInfoCategoryLore => 'Lore';

  @override
  String get worldInfoCategoryOther => 'Otro';

  @override
  String get worldInfoMatchSubstring => 'Subcadena';

  @override
  String get worldInfoMatchWord => 'Palabra';

  @override
  String get worldInfoMatchRegex => 'Regex';

  @override
  String get worldInfoPositionSystem => 'Prompt del sistema';

  @override
  String get worldInfoPositionBeforePreset => 'Antes de la tarjeta';

  @override
  String get worldInfoPositionAfterPreset => 'Después de la tarjeta';

  @override
  String get worldInfoPositionAtDepth => 'A profundidad del chat';

  @override
  String get worldInfoSkipDisabled => 'Desactivada';

  @override
  String get worldInfoSkipNoPrimaryKey => 'Clave principal no encontrada';

  @override
  String get worldInfoSkipMissingSecondaryKey => 'Clave secundaria no encontrada';

  @override
  String get worldInfoSkipCooldown => 'En recarga';

  @override
  String get worldInfoSkipProbability => 'No superó la probabilidad';

  @override
  String get worldInfoSkipGroup => 'Ya hay una entrada del grupo activa';

  @override
  String get worldInfoSkipBudget => 'Se superó el presupuesto de tokens';

  @override
  String get worldInfoTestText => 'Texto de prueba';

  @override
  String get worldInfoMatched => 'Entradas coincidentes';

  @override
  String get worldInfoUnmatched => 'Entradas inactivas';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return 'Trasfondo $background · Entradas $entry · Total $total tokens';
  }

  @override
  String get worldInfoNoMatches => 'Ninguna entrada coincide';

  @override
  String get worldInfoRun => 'Ejecutar vista previa';

  @override
  String get lumenflowInvalidArchive => 'Archivo LumenFlow no válido';

  @override
  String get lumenflowMissingCharacter => 'Al archivo LumenFlow le falta la tarjeta de personaje';

  @override
  String get lumenflowWorldInfoInvalid => 'El archivo de información del mundo no es válido o está dañado';

  @override
  String get lumenflowAvatarInvalid => 'La imagen del avatar no es válida o está dañada';

  @override
  String get lumenflowIllustrationInvalid => 'La imagen de la ilustración no es válida o está dañada';

  @override
  String get lumenflowLegacyUnsupported => 'El formato LumenFlow anterior no es compatible';

  @override
  String get presetSectionWorldviewBackground => 'Mundo y trasfondo';

  @override
  String get presetSectionAppearance => 'Apariencia y rasgos';

  @override
  String get presetSectionPersonality => 'Personalidad y lógica';

  @override
  String get presetSectionAddressing => 'Reglas de tratamiento';

  @override
  String get presetSectionLinguistic => 'Estilo lingüístico';

  @override
  String get presetSectionBehavior => 'Conducta y narrativa';

  @override
  String get presetSectionInteraction => 'Estrategia de interacción';

  @override
  String get presetSectionInternalMonologue => 'Monólogo interno';

  @override
  String get presetSectionEmotionalDepth => 'Profundidad emocional';

  @override
  String get presetSectionKnowledgeFilter => 'Filtro de conocimiento';

  @override
  String get presetSectionNegativeConstraints => 'Restricciones negativas';

  @override
  String get presetSectionExampleDialogue => 'Ejemplos de diálogo';

  @override
  String get presetSectionUserProfile => 'Perfil del usuario';

  @override
  String get presetDetailOverview => 'Resumen';

  @override
  String get presetDetailExample => 'Diálogo de ejemplo';

  @override
  String get presetDetailNoWorldInfo => 'Esta tarjeta no tiene información del mundo.';

  @override
  String get presetDetailNoExample => 'No hay diálogo de ejemplo.';

  @override
  String get presetDetailNoIllustration => 'Sin ilustración';

  @override
  String get presetDetailViewIllustration => 'Ver ilustración';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return 'Entradas $entries · Profundidad $scanDepth · Presupuesto $budget tokens';
  }

  @override
  String get providersAndModels => 'Proveedores y modelos';

  @override
  String get conversationAndMemory => 'Chat y memoria';

  @override
  String get appearanceAndLanguage => 'Apariencia e idioma';

  @override
  String get notificationsDataAbout => 'Notificaciones, datos y acerca de';

  @override
  String get characters => 'Personajes';

  @override
  String get mcpServers => 'Servidores MCP';

  @override
  String get addMcpServer => 'Añadir servidor MCP';

  @override
  String get editMcpServer => 'Editar servidor MCP';

  @override
  String get deleteMcpServer => 'Eliminar servidor MCP';

  @override
  String get mcpServerName => 'Nombre del servidor';

  @override
  String get mcpServerUrl => 'URL del servidor';

  @override
  String get mcpTransportLabel => 'Transporte';

  @override
  String get mcpTestConnection => 'Probar conexión';

  @override
  String mcpConnectedToolsCount(int count) {
    return 'Conectado, $count herramientas encontradas';
  }

  @override
  String get mcpNoToolsReturned => 'Conectado, sin herramientas';

  @override
  String get mcpInvalidConfig => 'Ingresa un nombre y una URL válida';

  @override
  String get mcpHeadersTitle => 'Cabeceras';

  @override
  String get addHeader => 'Añadir cabecera';

  @override
  String get headerKeyPlaceholder => 'Clave (ej. Authorization)';

  @override
  String get headerValuePlaceholder => 'Valor';

  @override
  String get mcpPlatformSupported => 'La plataforma actual admite llamadas a herramientas MCP HTTP / SSE.';

  @override
  String get mcpPlatformUnsupported => 'La plataforma actual no admite llamadas a herramientas.';

  @override
  String get inspectorMemoryAndLore => 'Memoria y mundo';

  @override
  String get worldInfoTriggerTest => 'Prueba de activación';

  @override
  String get startChat => 'Iniciar chat';

  @override
  String get editPreset => 'Editar ajuste';

  @override
  String get enablePlatform => 'Usar este proveedor';

  @override
  String get availableModels => 'Modelos disponibles';

  @override
  String get defaultModelLabel => 'Modelo predeterminado';

  @override
  String get addCustomModel => 'Añadir modelo';

  @override
  String get userProfileSummarySubtitle => 'Perfil, género y cumpleaños';

  @override
  String get pinnedConversations => 'Fijados';

  @override
  String get recentConversations => 'Recientes';

  @override
  String get exportAction => 'Exportar';

  @override
  String get presetOverview => 'Personaje';

  @override
  String get worldInfoSkipStageLocked => 'Etapa bloqueada';

  @override
  String get worldInfoSkipMetricLocked => 'Condición de métrica no cumplida';

  @override
  String presetIssueGrowthInvalid(String name) {
    return 'La configuración de crecimiento de \"$name\" no es válida o está dañada; se cargó como tarjeta estándar';
  }

  @override
  String get lumenflowGrowthInvalid => 'El archivo de crecimiento no es válido o está dañado y se omitirá';

  @override
  String get lumenflowStageImagesInvalid => 'Algunas imágenes de etapa no son válidas o están dañadas y se omitirán';

  @override
  String get growthBadgeLabel => 'Evolutivo';

  @override
  String growthStageSummary(int count) {
    return 'Evolutivo · $count etapas';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return 'Evolutivo · $count etapas · Ramificado';
  }

  @override
  String get growthCurrentStage => 'Etapa actual';

  @override
  String get growthEndingBadge => 'Final';

  @override
  String get growthCustomNickname => 'Apodo especial';

  @override
  String get growthMetricsSection => 'Métricas de crecimiento';

  @override
  String get growthMilestonesSection => 'Hitos de crecimiento';

  @override
  String get growthMilestonesEmpty => 'Aún no hay transiciones de etapa. Sigue conversando para avanzar.';

  @override
  String get growthControlsSection => 'Controles de crecimiento';

  @override
  String get growthSwitchStage => 'Cambiar etapa';

  @override
  String get growthSwitchStageTitle => 'Seleccionar etapa';

  @override
  String get growthLockAuto => 'Bloquear crecimiento automático';

  @override
  String get growthLockAutoDesc => 'Mantén la etapa actual y pausa las transiciones automáticas';

  @override
  String get growthResetAction => 'Restablecer crecimiento en este chat';

  @override
  String get growthResetTitle => 'Restablecer progreso de crecimiento';

  @override
  String get growthResetConfirm => '¿Restablecer las etapas, métricas e hitos de esta conversación a sus valores iniciales? Los mensajes no se eliminarán.';

  @override
  String get growthMemoryCompressionOffHint => 'El crecimiento automático requiere activar «Compresión de memoria». Aún puedes cambiar de etapa manualmente.';

  @override
  String growthStageChangedBanner(String stage) {
    return 'Transición de etapa · Entraste en «$stage»';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · Entraste en «$stage»';
  }

  @override
  String get growthSpoilerToggle => 'Mostrar crecimiento completo y lore oculto';

  @override
  String get growthStagesOverview => 'Resumen de etapas';

  @override
  String growthHiddenLoreCount(int count) {
    return '$count entradas ocultas por desbloquear en este chat';
  }

  @override
  String get growthLockedEntryTitle => 'Lore bloqueado';

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return 'Desbloqueado $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'Simular etapa';

  @override
  String get growthPlaythroughNote => 'El progreso de crecimiento solo se guarda en esta conversación. Los chats nuevos siempre empiezan desde cero.';

  @override
  String get growthManualSwitchReason => 'Cambio manual de etapa';

  @override
  String get growthLockedBadge => 'Bloqueado';

  @override
  String get premiumLiquidGlass => 'Vidrio líquido 3D avanzado';

  @override
  String get premiumLiquidGlassDesc => 'Activa los sombreadores completos de refracción 3D en Windows y Linux. Puede causar una breve pausa al activarlo o justo tras iniciar.';

  @override
  String get builtinWebSearch => 'Búsqueda y obtención web';

  @override
  String get builtinWebSearchDesc => 'Busca localmente en Bing y Baidu y lee el contenido web sin clave API';

  @override
  String get webSearchConfigTitle => 'Configuración de búsqueda y obtención web';

  @override
  String get webSearchConfigDesc => 'Utiliza las API oficiales de DeepSeek (/v1/tools/search y /v1/tools/fetch) para ofrecer búsqueda en vivo y extracción de contenido en Markdown.';

  @override
  String get webSearchApiKeyLabel => 'Clave API de DeepSeek';

  @override
  String get webSearchApiKeyPlaceholder => 'Introduce la clave API de DeepSeek (sk-...)';

  @override
  String get webSearchConfigured => 'Clave API de DeepSeek configurada';

  @override
  String get webSearchNotConfigured => 'Clave API de DeepSeek sin configurar';

  @override
  String get webSearchConfigureButton => 'Configurar';

  @override
  String get webSearchFillFromPlatform => 'Rellenar desde la plataforma DeepSeek';

  @override
  String get webSearchTestConnection => 'Probar conexión';

  @override
  String get webSearchTesting => 'Probando...';

  @override
  String webSearchTestSuccess(int count) {
    return 'Conexión exitosa ($count resultados devueltos)';
  }

  @override
  String get webSearchApiKeyRequired => 'Introduce primero una clave API de DeepSeek';

  @override
  String get studioCreateCharacterCard => 'Nueva tarjeta de personaje';

  @override
  String get studioImportCharacterCard => 'Importar tarjeta (.lumenflow / XML / TXT)';

  @override
  String get studioTitleNew => 'Estudio de personajes';

  @override
  String get studioTitleEdit => 'Editar tarjeta';

  @override
  String get studioDraftsButton => 'Borradores';

  @override
  String get studioTabCharacter => 'Tarjeta';

  @override
  String get studioTabWorldInfo => 'Mundo';

  @override
  String get studioTabGrowth => 'Crecimiento';

  @override
  String get studioTabMeta => 'Recursos';

  @override
  String get studioTabPreview => 'Exportar';

  @override
  String get studioEmptyContentTitle => 'Contenido vacío';

  @override
  String get studioEmptyContentMessage => 'Completa primero los campos del personaje o el texto del prompt.';

  @override
  String get studioExportInvalidTitle => 'No se puede exportar .lumenflow';

  @override
  String get studioExportInvalidMessage => 'Escribe primero una tarjeta XML <system_instruction> válida.';

  @override
  String get studioExportFailedTitle => 'Error al exportar';

  @override
  String get studioUnnamedCharacter => 'Personaje sin nombre';

  @override
  String studioDraftsTitle(Object count) {
    return 'Borradores locales ($count)';
  }

  @override
  String get studioNewBlankCard => 'Nueva tarjeta en blanco';

  @override
  String get studioNoDrafts => 'Aún no hay borradores. Se guardan automáticamente al editar.';

  @override
  String get studioCurrentDraftSuffix => ' (Actual)';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return 'Actualizado $month/$day $time';
  }

  @override
  String get studioEditModeSection => 'Modo de edición';

  @override
  String get studioEditModeFooter => 'El formulario estructurado genera XML <system_instruction> estándar; cambia a modo Sin formato para editar XML o TXT.';

  @override
  String get studioModeStructured => 'Formulario';

  @override
  String get studioModeRaw => 'XML / TXT sin formato';

  @override
  String get studioRawSourceSection => 'Código fuente del prompt';

  @override
  String get studioRawSourceLabel => 'Contenido XML / TXT';

  @override
  String get studioMetaCoreSection => 'Identidad principal (Meta)';

  @override
  String get studioRoleNameLabel => 'Nombre del personaje';

  @override
  String get studioRoleNamePlaceholder => 'ej. Lu Yao';

  @override
  String get studioRoleNameEnLabel => 'Nombre en inglés / Alias (opcional)';

  @override
  String get studioRoleNameEnPlaceholder => 'ej. Aria';

  @override
  String get studioIdentityLabel => 'Identidad';

  @override
  String get studioIdentityPlaceholder => 'Rol, ocupación o relación breve con el usuario';

  @override
  String get studioPhilosophyLabel => 'Filosofía central';

  @override
  String get studioPhilosophyPlaceholder => 'Creencias principales, principios o motivación interna';

  @override
  String get studioAppearancePersonalitySection => 'Apariencia y personalidad';

  @override
  String get studioAppearanceLabel => 'Apariencia (<appearance_traits>)';

  @override
  String get studioAppearancePlaceholder => 'Cabello, ojos, vestimenta, porte y detalles visuales';

  @override
  String get studioPersonalityLabel => 'Lógica de personalidad (<personality_logic>)';

  @override
  String get studioPersonalityPlaceholder => 'Rasgos base, contrastes, detonantes emocionales y motivos';

  @override
  String get studioSpeechInteractionSection => 'Habla e interacción';

  @override
  String get studioAddressingLabel => 'Tratamiento (<addressing_protocol>)';

  @override
  String get studioAddressingPlaceholder => 'Autorreferencia y cómo llama al usuario';

  @override
  String get studioLinguisticLabel => 'Estilo lingüístico (<linguistic_style>)';

  @override
  String get studioLinguisticPlaceholder => 'Muletillas, ritmo, vocabulario y puntuación';

  @override
  String get studioBehaviorLabel => 'Reglas de conducta (<behavior_narrative_rules>)';

  @override
  String get studioBehaviorPlaceholder => 'Estilo narrativo, perspectiva y ritmo de escena';

  @override
  String get studioInteractionLabel => 'Estrategia de interacción (<interaction_strategy>)';

  @override
  String get studioInteractionPlaceholder => 'Cómo responde preguntas, consuela o avanza el diálogo';

  @override
  String get studioAdvancedSection => 'Mente y restricciones avanzadas (opcional)';

  @override
  String get studioAdvancedCollapse => 'Ocultar etiquetas avanzadas';

  @override
  String get studioAdvancedExpand => 'Mostrar monólogo / profundidad / conocimiento / restricciones';

  @override
  String get studioInternalMonologueLabel => 'Monólogo interno (<internal_monologue>)';

  @override
  String get studioInternalMonologuePlaceholder => 'Opcional: cómo muestra sus pensamientos';

  @override
  String get studioEmotionalDepthLabel => 'Profundidad emocional (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => 'Opcional: matices emocionales y vulnerabilidad';

  @override
  String get studioKnowledgeFilterLabel => 'Filtro de conocimiento (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => 'Opcional: qué sabe y qué desconoce el personaje';

  @override
  String get studioNegativeConstraintsLabel => 'Restricciones negativas (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => 'Opcional: prohibiciones de OOC, no hablar por el usuario, etc.';

  @override
  String get studioExampleSection => 'Diálogo de ejemplo';

  @override
  String get studioExampleLabel => 'Diálogo de ejemplo (<example_dialogue>)';

  @override
  String get studioExamplePlaceholder => 'Incluye 1 a 3 intercambios para fijar el tono';

  @override
  String get studioMetaProfileSection => 'Metadatos de la tarjeta';

  @override
  String get studioVisualAssetsSection => 'Avatar e ilustración';

  @override
  String get studioVisualAssetsFooter => 'Compatible con PNG / JPG / WebP. Se normaliza automáticamente (avatar 1:1, ilustración vertical transparente).';

  @override
  String get studioAvatarTitle => 'Avatar';

  @override
  String get studioIllustrationTitle => 'Ilustración';

  @override
  String get studioAssetSet => 'Configurado';

  @override
  String get studioAssetUnset => 'Sin configurar';

  @override
  String get studioPickImage => 'Elegir imagen';

  @override
  String get studioReplaceImage => 'Cambiar';

  @override
  String get studioWorldInfoSwitchSection => 'Información del mundo';

  @override
  String get studioWorldInfoSwitchFooter => 'Incluye world_info.json para inyectar trasfondo dinámicamente por palabras clave.';

  @override
  String get studioWorldInfoEnable => 'Activar World Info';

  @override
  String get studioWorldInfoGlobalSection => 'Trasfondo global y presupuesto';

  @override
  String get studioWorldInfoBgLabel => 'Trasfondo del mundo (siempre activo)';

  @override
  String get studioWorldInfoBgPlaceholder => 'Tono del mundo, época, reglas básicas, etc.';

  @override
  String get studioWorldInfoScanDepth => 'Profundidad';

  @override
  String get studioWorldInfoBudget => 'Presupuesto';

  @override
  String get studioWorldInfoMinAct => 'Mín. activas';

  @override
  String get studioWorldInfoRecDepth => 'Recursión';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return 'Entradas de World Info ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'Buscar título, claves o contenido…';

  @override
  String get studioWorldInfoAddEntry => 'Nueva entrada';

  @override
  String get studioWorldInfoEmptyEntries => 'Sin entradas. Pulsa \"Nueva entrada\" para crear una.';

  @override
  String get studioWorldInfoNoMatch => 'No hay entradas coincidentes.';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return 'Claves: $keys · Prioridad $priority';
  }

  @override
  String get studioWorldInfoTestSection => 'Prueba de activación';

  @override
  String get studioWorldInfoTestPlaceholder => 'Escribe un texto de prueba para ver qué entradas se activan…';

  @override
  String get studioWorldInfoTestRun => 'Probar';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return '$count coincidencias · ~$tokens tokens';
  }

  @override
  String get studioWiEntryNewTitle => 'Nueva entrada';

  @override
  String get studioWiEntryEditTitle => 'Editar entrada';

  @override
  String get studioWiEntryInvalidTitle => 'No se puede guardar';

  @override
  String get studioWiEntryInvalidMessage => 'Introduce al menos 1 palabra clave y el contenido de la entrada.';

  @override
  String get studioWiEntryTriggerSection => 'Activadores y contenido';

  @override
  String get studioWiEntryEnable => 'Activada';

  @override
  String get studioWiEntryTitleLabel => 'Título';

  @override
  String get studioWiEntryTitlePlaceholder => 'ej. Leyes del puerto';

  @override
  String get studioWiEntryKeysLabel => 'Claves principales (coma o salto de línea)';

  @override
  String get studioWiEntryKeysPlaceholder => 'puerto, aduana, pase';

  @override
  String get studioWiEntrySecKeysLabel => 'Claves secundarias (opcional, requiere principal)';

  @override
  String get studioWiEntrySecKeysPlaceholder => 'Vacío para requerir solo claves principales';

  @override
  String get studioWiEntryContentLabel => 'Contenido';

  @override
  String get studioWiEntryContentPlaceholder => 'Texto inyectado al coincidir las claves';

  @override
  String get studioWiEntryMatchSection => 'Coincidencia y posición';

  @override
  String get studioWiEntryCategory => 'Categoría';

  @override
  String get studioWiEntryMatchMode => 'Modo';

  @override
  String get studioWiMatchSubstring => 'Subcadena';

  @override
  String get studioWiMatchWord => 'Palabra';

  @override
  String get studioWiMatchRegex => 'Regex';

  @override
  String get studioWiEntryPosition => 'Posición';

  @override
  String get studioWiPosBeforePreset => 'Antes de tarjeta';

  @override
  String get studioWiPosAfterPreset => 'Después de tarjeta';

  @override
  String get studioWiPosAtDepth => 'A profundidad';

  @override
  String get studioWiEntryCaseSensitive => 'Distinguir mayúsculas';

  @override
  String get studioWiEntryRecursive => 'Permitir recursión';

  @override
  String get studioWiEntryAdvancedSection => 'Programación avanzada';

  @override
  String get studioWiEntryPriority => 'Prioridad (mayor va primero)';

  @override
  String get studioWiEntryDepth => 'Profundidad (desde el último mensaje)';

  @override
  String get studioWiEntryGroup => 'Grupo de exclusión (máx. 1 activa)';

  @override
  String get studioWiEntryGroupPlaceholder => 'Opcional';

  @override
  String get studioWiEntryProbability => 'Probabilidad (0-100)';

  @override
  String get studioWiEntrySticky => 'Turnos fijos (Sticky)';

  @override
  String get studioWiEntryCooldown => 'Enfriamiento (Cooldown)';

  @override
  String get studioWiCatCharacter => 'Personaje';

  @override
  String get studioWiCatLocation => 'Lugar';

  @override
  String get studioWiCatItem => 'Objeto';

  @override
  String get studioWiCatRule => 'Regla';

  @override
  String get studioWiCatEvent => 'Evento';

  @override
  String get studioWiCatLore => 'Trasfondo';

  @override
  String get studioWiCatOther => 'Otro';

  @override
  String get studioGrowthSwitchSection => 'Sistema de crecimiento';

  @override
  String get studioGrowthSwitchFooter => 'Incluye growth.json para seguir afinidad, métricas y etapas por conversación.';

  @override
  String get studioGrowthEnable => 'Activar sistema de crecimiento';

  @override
  String get studioGrowthIntimacySection => 'Eje de afinidad integrado';

  @override
  String get studioGrowthIntimacyLabel => 'Etiqueta visible (por defecto Afinidad)';

  @override
  String get studioGrowthIntimacyLabelPh => 'ej. Confianza / Vínculo';

  @override
  String get studioGrowthIntimacyDesc => 'Guía semántica (para el modelo)';

  @override
  String get studioGrowthIntimacyDescPh => 'ej. Cercanía y confianza, no necesariamente romance';

  @override
  String get studioGrowthInitVal => 'Inicial (0-100)';

  @override
  String get studioGrowthMaxGain => 'Máx +/turno';

  @override
  String get studioGrowthMaxLoss => 'Máx -/turno';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return 'Métricas personalizadas ($count/$max)';
  }

  @override
  String get studioGrowthAddMetric => 'Añadir métrica';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return 'Etapas ($count/$max)';
  }

  @override
  String get studioGrowthAddStage => 'Añadir etapa';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return 'Rango $min~$max · Inicial $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · Oculta';

  @override
  String get studioGrowthStageInitialTag => 'Inicial';

  @override
  String get studioGrowthStageEndingTag => 'Final';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID: $id · $transitions transiciones$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · Avatar';

  @override
  String get studioGrowthStageIllustrationTag => ' · Ilustración';

  @override
  String get studioGrowthMetricNewTitle => 'Nueva métrica';

  @override
  String get studioGrowthMetricEditTitle => 'Editar métrica';

  @override
  String get studioGrowthMetricInvalid => 'El ID debe empezar por minúscula (a-z, 0-9, _, no intimacy) y tener nombre.';

  @override
  String get studioGrowthMetricDefSection => 'Definición de métrica';

  @override
  String get studioGrowthMetricIdLabel => 'ID (minúsculas)';

  @override
  String get studioGrowthMetricNameLabel => 'Nombre visible';

  @override
  String get studioGrowthMetricNamePh => 'Confianza';

  @override
  String get studioGrowthMetricDescLabel => 'Descripción (opcional)';

  @override
  String get studioGrowthMetricDescPh => 'Nivel de confianza hacia el usuario';

  @override
  String get studioGrowthMetricMinLabel => 'Mínimo';

  @override
  String get studioGrowthMetricMaxLabel => 'Máximo';

  @override
  String get studioGrowthMetricInitLabel => 'Inicial';

  @override
  String get studioGrowthMetricHideSwitch => 'Ocultar valor al usuario';

  @override
  String get studioGrowthStageNewTitle => 'Nueva etapa';

  @override
  String get studioGrowthStageEditTitle => 'Editar etapa';

  @override
  String get studioGrowthStageInvalid => 'El ID de etapa debe empezar por minúscula (a-z, 0-9, _) y tener nombre.';

  @override
  String get studioGrowthStageBasicSection => 'Información de la etapa';

  @override
  String get studioGrowthStageIdLabel => 'ID de etapa (minúsculas)';

  @override
  String get studioGrowthStageNameLabel => 'Nombre de etapa';

  @override
  String get studioGrowthStageNamePh => 'Primer encuentro';

  @override
  String get studioGrowthStageSummaryLabel => 'Resumen';

  @override
  String get studioGrowthStageSummaryPh => 'Describe la relación en esta etapa';

  @override
  String get studioGrowthStageOverlayLabel => 'Superposición de prompt';

  @override
  String get studioGrowthStageOverlayPh => 'Guía de conducta inyectada durante esta etapa';

  @override
  String get studioGrowthStageSetInitial => 'Establecer como etapa inicial';

  @override
  String get studioGrowthStageSetEnding => 'Establecer como etapa final';

  @override
  String get studioGrowthStageAssetsSection => 'Recursos de la etapa (opcional)';

  @override
  String get studioGrowthStagePickAvatar => 'Avatar de etapa';

  @override
  String get studioGrowthStageChangeAvatar => 'Cambiar avatar';

  @override
  String get studioGrowthStagePickIllustration => 'Ilustración de etapa';

  @override
  String get studioGrowthStageChangeIllustration => 'Cambiar ilustración';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return 'Transiciones ($count)';
  }

  @override
  String get studioGrowthStageTransitionDefault => 'Condición numérica';

  @override
  String get studioGrowthStageAddTransition => 'Añadir transición';

  @override
  String get studioGrowthDefaultTransitionTrigger => 'Ocurre un punto de inflexión en la relación';

  @override
  String get studioGrowthDefaultStageName => 'Primer encuentro';

  @override
  String get studioGrowthDefaultStageSummary => 'Encuentro inicial y primeras impresiones.';

  @override
  String get studioInvalidFormatTitle => 'Formato inválido';

  @override
  String get studioPreviewOverviewSection => 'Resumen de la tarjeta';

  @override
  String get studioAnonymousAuthor => 'Anónimo';

  @override
  String get studioPreviewStatsSection => 'Tamaño y módulos';

  @override
  String get studioPreviewStatsNotEnabled => 'Desactivado';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count entradas (~$tokens tokens)';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages etapas · $metrics métricas (~$tokens tokens)';
  }

  @override
  String get studioPreviewVisualAssets => 'Recursos visuales';

  @override
  String get studioPreviewHasAvatar => 'Con avatar';

  @override
  String get studioPreviewNoAvatar => 'Sin avatar';

  @override
  String get studioPreviewHasIllustration => 'Con ilustración';

  @override
  String get studioPreviewNoIllustration => 'Sin ilustración';

  @override
  String get studioPreviewSaveSection => 'Guardar y exportar';

  @override
  String get studioPreviewSaveUpdate => 'Guardar cambios en biblioteca';

  @override
  String get studioPreviewSaveCreate => 'Guardar en biblioteca';

  @override
  String get studioPreviewExportArchive => 'Exportar archivo .lumenflow';

  @override
  String get studioPreviewSourceSection => 'Vista previa del código';

  @override
  String get studioPreviewSourceCollapse => 'Ocultar código';

  @override
  String get studioPreviewSourceExpand => 'Mostrar código generado';

  @override
  String get studioWorldInfoNameLabel => 'Nombre de World Info';

  @override
  String get studioWorldInfoNamePlaceholder => 'ej. Crónicas del Puerto';

  @override
  String get studioWorldInfoDescLabel => 'Descripción (opcional)';

  @override
  String get studioWorldInfoDescPlaceholder => 'Resumen breve del mundo y su uso';

  @override
  String get studioWorldInfoImportJson => 'Importar JSON';

  @override
  String get studioWorldInfoExportJson => 'Exportar JSON';

  @override
  String get studioWorldInfoEnableAll => 'Activar todo';

  @override
  String get studioWorldInfoDisableAll => 'Desactivar todo';

  @override
  String get studioWorldInfoFilterAll => 'Todas';

  @override
  String get studioWorldInfoDuplicate => 'Duplicar';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return 'Trasfondo $bg + Entradas $entry = Total $total tokens';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return 'Omitidas $count ($reasons)';
  }

  @override
  String get studioWiEntryTagsLabel => 'Etiquetas (por comas, opcional)';

  @override
  String get studioWiEntryTagsPlaceholder => 'clave, facción, ciudad';

  @override
  String get studioWiEntryRegexInvalid => 'Expresión regular inválida en las palabras clave.';

  @override
  String get studioWiUnlockSection => 'Desbloqueo por crecimiento (opcional)';

  @override
  String get studioWiUnlockStagesLabel => 'IDs de etapa permitidos (por comas)';

  @override
  String get studioWiUnlockStagesPh => 'ej. stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => 'Afinidad mínima';

  @override
  String get studioWiUnlockMaxIntimacy => 'Afinidad máxima';

  @override
  String get studioWiUnlockMetricsLabel => 'Condiciones (una por línea: trust >= 40)';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => 'Ocultar hasta desbloquear';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return 'Sintaxis inválida: $lines';
  }

  @override
  String get studioGrowthImportJson => 'Importar JSON';

  @override
  String get studioGrowthExportJson => 'Exportar JSON';

  @override
  String get studioGrowthValidationErrorTitle => 'Problemas en el crecimiento';

  @override
  String get studioGrowthMetricMaxGainLabel => 'Máx. subida / turno';

  @override
  String get studioGrowthMetricMaxLossLabel => 'Máx. bajada / turno';

  @override
  String get studioGrowthMetricSpanError => 'La subida y bajada máxima deben estar entre 1 y (máx - mín).';

  @override
  String get studioGrowthStageInitialRequired => 'Debe mantenerse al menos 1 etapa inicial.';

  @override
  String get studioGrowthTransitionNewTitle => 'Nueva transición';

  @override
  String get studioGrowthTransitionEditTitle => 'Editar transición';

  @override
  String get studioGrowthTransitionIdLabel => 'ID de transición (minúsculas)';

  @override
  String get studioGrowthTransitionTargetLabel => 'Etapa destino';

  @override
  String get studioGrowthTransitionTitleLabel => 'Título del hito (opcional)';

  @override
  String get studioGrowthTransitionTitlePh => 'ej. Abriendo el corazón';

  @override
  String get studioGrowthTransitionPriorityLabel => 'Prioridad (mayor va primero)';

  @override
  String get studioGrowthTransitionReversible => 'Reversible';

  @override
  String get studioGrowthTransitionConditionsLabel => 'Condiciones numéricas (una por línea: intimacy >= 40)';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => 'Disparador narrativo (opcional)';

  @override
  String get studioGrowthTransitionNarrativePh => 'ej. Decidir confiar el uno en el otro en crisis';

  @override
  String get studioGrowthTransitionBeatLabel => 'Pauta narrativa (opcional)';

  @override
  String get studioGrowthTransitionBeatPh => 'Indicaciones para la escena de transición';

  @override
  String get studioGrowthTransitionInvalid => 'Introduce un ID en minúsculas válido, etapa destino y al menos una condición o disparador narrativo.';

  @override
  String get studioGrowthTransitionNoTarget => 'Crea al menos 2 etapas antes de añadir una transición.';

  @override
  String get studioRawToStructuredConfirmTitle => '¿Cambiar al formulario?';

  @override
  String get studioRawToStructuredConfirmMessage => 'El texto actual no es un XML <system_instruction> estándar. Al volver al formulario se conservarán los campos anteriores. ¿Continuar?';

  @override
  String get studioRawToStructuredConfirmAction => 'Cambiar';

  @override
  String get studioWiPosSystem => 'Sistema';

  @override
  String get studioCopySuffix => ' (Copia)';

  @override
  String get studioWiNameLabel => 'Nombre del mundo';

  @override
  String get studioWiNamePlaceholder => 'p. ej., Lore de Starport';

  @override
  String get studioWiDescLabel => 'Descripción';

  @override
  String get studioWiDescPlaceholder => 'Descripción breve';

  @override
  String get studioWiMerge => 'Combinar';

  @override
  String studioWiMergeSuccess(int count) {
    return 'Se combinaron $count entradas';
  }

  @override
  String get studioWiSelectVisible => 'Seleccionar todo';

  @override
  String get studioWiClearSelection => 'Limpiar selección';

  @override
  String get studioWiEnableSelected => 'Activar selección';

  @override
  String get studioWiDisableSelected => 'Desactivar selección';

  @override
  String get studioWiDeleteSelected => 'Eliminar selección';

  @override
  String studioWiSelectedCount(int count) {
    return '$count seleccionados';
  }

  @override
  String get studioWiLimitError => 'Se superó el límite de información del mundo (máx. 500 entradas, contenido <= 4000, <= 20 claves, regex <= 200, grupo <= 64).';

  @override
  String get studioWiKeysRegexLabel => 'Claves Regex primarias (una por línea)';

  @override
  String get studioWiSecondaryRegexLabel => 'Claves Regex secundarias (una por línea, opcional)';

  @override
  String get studioWiTestHint => 'Un mensaje por línea; la última línea es el mensaje actual.';

  @override
  String get studioWiTestStageLabel => 'Etapa simulada';

  @override
  String get studioWiTestIntimacyLabel => 'Intimidad simulada';

  @override
  String get studioWiSkipDisabled => 'Desactivada';

  @override
  String get studioWiSkipStageLocked => 'Etapa bloqueada';

  @override
  String get studioWiSkipMetricLocked => 'Métrica bloqueada';

  @override
  String get studioWiSkipNoPrimaryKey => 'Sin clave primaria';

  @override
  String get studioWiSkipMissingSecondaryKey => 'Falta clave secundaria';

  @override
  String get studioWiSkipCooldown => 'En enfriamiento';

  @override
  String get studioWiSkipProbability => 'Probabilidad no activada';

  @override
  String get studioWiSkipGroup => 'Conflicto de grupo';

  @override
  String get studioWiSkipBudget => 'Presupuesto excedido';

  @override
  String get studioDraftDuplicate => 'Duplicar';

  @override
  String get studioDraftRename => 'Renombrar';

  @override
  String get studioDraftRenameHint => 'Nombre del borrador';

  @override
  String get studioImportFileAction => 'Cargar .xml / .lumenflow en el estudio';

  @override
  String get studioDownloadXml => 'Descargar XML';

  @override
  String get studioCopyXml => 'Copiar contenido';

  @override
  String get studioCopied => 'Copiado al portapapeles';

  @override
  String get studioClearForm => 'Limpiar formulario';

  @override
  String get studioClearFormConfirm => '¿Limpiar todos los campos, mundo, crecimiento e imágenes?';

  @override
  String studioValidationFailed(String error) {
    return 'Validación fallida: $error';
  }

  @override
  String get studioGrowthTextTooLong => 'El texto supera el límite (nombre <= 80, descripción <= 300, overlay <= 2000, etiqueta de intimidad <= 40).';

  @override
  String get studioAutoSavedIndicator => 'Guardado auto.';

  @override
  String get studioInvalidNumberError => 'Introduce un número entero válido.';

  @override
  String get tokenUsageTitle => 'Uso de tokens';

  @override
  String get tokenUsageEstimatedTitle => 'Uso de tokens (est.)';

  @override
  String get tokenUsageInputLabel => 'Entrada';

  @override
  String get tokenUsageOutputLabel => 'Salida';

  @override
  String get tokenUsageTotalLabel => 'Total';

  @override
  String tokenUsageCachedPart(String count) {
    return 'Caché $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return 'Razonamiento $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return 'Ent $input · Sal $output · Total $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '~$total tokens';
  }

  @override
  String get conversationModelSelectorTitle => 'Modelo de esta conversación';

  @override
  String get conversationModelBindingHint => 'Solo aplica a esta conversación; el valor global no cambia';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return 'Seguir predeterminado global ($platform · $model)';
  }

  @override
  String get conversationModelBoundBadge => 'Propio';

  @override
  String get lumenflowPassphraseRequired => 'Esta copia de seguridad está cifrada. Introduce la contraseña.';

  @override
  String get lumenflowInvalidPassphrase => 'Contraseña incorrecta o archivo de copia dañado.';

  @override
  String get backupPassphraseSetTitle => 'Establecer contraseña de copia';

  @override
  String get backupPassphraseSetMessage => 'Establece una contraseña para cifrar y proteger tus claves API y datos privados. Guárdala bien: si la olvidas, no podrás recuperar la copia.';

  @override
  String get backupPassphrasePlaceholder => 'Introduce la contraseña (mín. 6 caracteres)';

  @override
  String get backupPassphraseConfirmPlaceholder => 'Confirma la contraseña';

  @override
  String get backupPassphraseTooShort => 'La contraseña debe tener al menos 6 caracteres.';

  @override
  String get backupPassphraseMismatch => 'Las contraseñas no coinciden.';

  @override
  String get backupPassphraseEnterTitle => 'Introducir contraseña de copia';

  @override
  String get backupPassphraseEnterMessage => 'Esta copia de seguridad está cifrada. Introduce la contraseña que elegiste al exportarla para continuar.';

  @override
  String get backupPassphraseEnterPlaceholder => 'Introduce la contraseña';

  @override
  String get backupPassphraseEmpty => 'Por favor, introduce la contraseña.';

  @override
  String get backupPassphraseUnlock => 'Desbloquear y continuar';

  @override
  String get backupPassphraseEncryptAndExport => 'Cifrar y exportar';

  @override
  String get skillsSectionTitle => 'Habilidades de IA';

  @override
  String get skillsSectionFooter => 'Importa archivos SKILL.md o paquetes ZIP para que la IA cargue automáticamente los flujos y referencias adecuados cuando los necesite.';

  @override
  String get skillsEmptyTitle => 'Sin habilidades importadas';

  @override
  String get skillsEmptyDesc => 'Admite un archivo SKILL.md individual o un paquete ZIP con SKILL.md y documentos de referencia.';

  @override
  String get skillsImportAction => 'Importar habilidad (SKILL.md / ZIP)';

  @override
  String skillsImportSuccess(String name) {
    return 'Habilidad \"$name\" importada';
  }

  @override
  String get skillsImportFailed => 'Error al importar habilidad';

  @override
  String get skillsImportInvalidFormat => 'No es un archivo de habilidad válido. Selecciona un SKILL.md o un ZIP que contenga SKILL.md.';

  @override
  String get skillsImportMissingSkillFile => 'No se encontró ningún archivo SKILL.md en el paquete ZIP.';

  @override
  String get skillsImportAmbiguousSkillFile => 'El ZIP contiene varios archivos SKILL.md. Empaqueta solo una habilidad por ZIP.';

  @override
  String get skillsImportTooLarge => 'El archivo de habilidad supera el límite de 10 MB.';

  @override
  String get skillsImportUnsafePath => 'El paquete contiene una ruta de archivo no segura y fue rechazado.';

  @override
  String get skillsOverwriteTitle => 'La habilidad ya existe';

  @override
  String skillsOverwriteConfirm(String name) {
    return 'Ya existe una habilidad llamada \"$name\". ¿Deseas sobrescribirla con el nuevo archivo?';
  }

  @override
  String get skillsOverwriteAction => 'Sobrescribir';

  @override
  String get skillsDeleteTitle => 'Eliminar habilidad';

  @override
  String skillsDeleteConfirm(String name) {
    return '¿Eliminar la habilidad \"$name\" y sus documentos adjuntos?';
  }

  @override
  String skillsResourceCount(int count) {
    return '$count archivos de referencia';
  }

  @override
  String get skillsDetailResources => 'Referencias incluidas';

  @override
  String get skillsDetailInstructions => 'Instrucciones de la habilidad';

  @override
  String get accentColor => 'Color de acento';

  @override
  String get accentColorDesc => 'Elige el color principal de la aplicación';

  @override
  String get accentColorBlue => 'Azul';

  @override
  String get accentColorIndigo => 'Índigo';

  @override
  String get accentColorPurple => 'Púrpura';

  @override
  String get accentColorPink => 'Rosa';

  @override
  String get accentColorOrange => 'Naranja';

  @override
  String get accentColorGreen => 'Verde';

  @override
  String get accentColorTeal => 'Verde azulado';

  @override
  String get accentColorGraphite => 'Grafito';
}
