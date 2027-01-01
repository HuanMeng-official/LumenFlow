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
  String get appSubtitle => 'Conversaciones con tu IA';

  @override
  String get settings => 'Ajustes';

  @override
  String get about => 'Acerca de';

  @override
  String get conversations => 'Conversaciones';

  @override
  String get newConversation => 'Nueva conversación';

  @override
  String get noConversations => 'Aún no hay conversaciones';

  @override
  String get searchConversations => 'Buscar conversaciones';

  @override
  String get searchNoResults => 'No se encontraron conversaciones coincidentes';

  @override
  String get searchMessages => 'Buscar mensajes';

  @override
  String get messageSearchHint => 'Buscar en esta conversación';

  @override
  String get messageSearchNoResults => 'No se encontraron mensajes coincidentes';

  @override
  String get createNewConversation => 'Crear nueva conversación';

  @override
  String get aiAssistant => 'Asistente IA';

  @override
  String get startChatting => 'Inicia una nueva conversación';

  @override
  String get pleaseConfigureAPI => 'Configura los ajustes de la API para comenzar.';

  @override
  String get settingsButton => 'Ajustes';

  @override
  String get needConfiguration => 'Configuración requerida';

  @override
  String get configureAPIPrompt => 'Configura el punto de acceso y la clave API en Ajustes.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get ok => 'Aceptar';

  @override
  String get goToSettings => 'Ir a Ajustes';

  @override
  String get clearConversation => 'Vaciar conversación actual';

  @override
  String get clearConversationConfirm => '¿Vaciar todos los mensajes de esta conversación? Esta acción no se puede deshacer.';

  @override
  String get deleteConversation => 'Eliminar conversación';

  @override
  String deleteConversationConfirm(String title) {
    return '¿Eliminar la conversación «$title»? Esta acción no se puede deshacer.';
  }

  @override
  String get editConversationTitle => 'Editar título de la conversación';

  @override
  String get enterConversationTitle => 'Introduce el título de la conversación';

  @override
  String get saveFailed => 'Error al guardar';

  @override
  String get exportSettings => 'Exportar ajustes';

  @override
  String get exportSuccess => 'Exportación completada';

  @override
  String exportLocation(String location, String path) {
    return 'Ajustes exportados a $location:\n$path';
  }

  @override
  String get exportSaved => 'Guardado en la ubicación seleccionada';

  @override
  String get exportFailed => 'Error al exportar';

  @override
  String exportError(String error) {
    return 'Error al exportar los ajustes: $error\n\nVerifica los permisos de almacenamiento y el espacio disponible.';
  }

  @override
  String get importConversation => 'Importar conversación';

  @override
  String get conversationImportSuccess => 'Conversación importada.';

  @override
  String get conversationImportFailed => 'Error al importar la conversación';

  @override
  String get conversationImportInvalid => 'Archivo de conversación de LumenFlow no válido.';

  @override
  String get importSettings => 'Importar ajustes';

  @override
  String get importSettingsConfirm => 'Esto sobrescribirá tus ajustes actuales. ¿Continuar?';

  @override
  String get importSuccess => 'Importación completada';

  @override
  String get settingsImported => 'Ajustes importados correctamente.';

  @override
  String get exportFullBackup => 'Copia de seguridad completa';

  @override
  String get exportFullBackupDesc => 'Exporta todas las conversaciones, memorias, memorias globales, tarjetas de personaje, adjuntos, perfil y ajustes (incluye claves API)';

  @override
  String get importFullBackup => 'Restaurar copia completa';

  @override
  String get importFullBackupDesc => 'Restaura todos los datos locales desde un archivo de copia de seguridad completa .lumenflow';

  @override
  String get importFullBackupConfirm => 'Esto sobrescribirá todas las conversaciones locales, memorias, memorias globales, tarjetas de personaje personalizadas, adjuntos y ajustes (las claves API se guardarán en el almacén seguro del sistema). ¿Continuar?';

  @override
  String get fullBackupInProgress => 'Creando copia de seguridad completa…';

  @override
  String get fullBackupRestoring => 'Restaurando copia de seguridad completa…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return 'Se restauraron $conversations conversaciones, $memories memorias globales y todos los adjuntos, tarjetas de personaje y ajustes. Reinicia la aplicación para actualizar todas las vistas.';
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
  String get responseInterrupted => 'Generación interrumpida; es posible que la aplicación se haya cerrado inesperadamente';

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
  String get unpinConversation => 'Desfijar';

  @override
  String get deleteConversation2 => 'Eliminar conversación';

  @override
  String get userInfo => 'Información de usuario';

  @override
  String get userProfile => 'Perfil de usuario';

  @override
  String get apiType => 'Tipo de API';

  @override
  String get apiEndpoint => 'Punto de acceso API';

  @override
  String get apiEndpointPlaceholder => 'Introduce la URL del punto de acceso API';

  @override
  String get apiKey => 'Clave API';

  @override
  String get apiKeyPlaceholder => 'Introduce la clave API';

  @override
  String get modelSettings => 'Ajustes del modelo';

  @override
  String get model => 'Modelo';

  @override
  String get modelPlaceholder => 'Introduce el nombre del modelo';

  @override
  String get maxTokens => 'Tokens máximos';

  @override
  String get maxTokensPlaceholder => 'Introduce los tokens máximos';

  @override
  String get maxTokensDesc => 'Límite máximo de tokens por respuesta (recomendado: 6000–10000)';

  @override
  String get systemPrompt => 'Prompt del sistema';

  @override
  String get systemPromptPlaceholder => 'Introduce el prompt del sistema';

  @override
  String get systemPromptDesc => 'Define el comportamiento global del modelo (p. ej., «Responde siempre en español»)';

  @override
  String get temperature => 'Temperatura';

  @override
  String get temperatureDesc => 'Controla la aleatoriedad de la respuesta (0.0–2.0). Valores más bajos son más deterministas; valores más altos, más creativos';

  @override
  String get historyConversation => 'Historial de conversaciones';

  @override
  String get enableHistory => 'Activar historial';

  @override
  String get enableHistoryDesc => 'Incluye el contexto de la conversación anterior para generar respuestas más coherentes';

  @override
  String get historyRounds => 'Rondas de historial';

  @override
  String get historyRoundsPlaceholder => 'Introduce el número de rondas';

  @override
  String get historyRoundsDesc => 'Número de turnos recientes conservados en el contexto (recomendado: 20–60). Valores altos pueden superar el límite de contexto';

  @override
  String get memoryCompression => 'Compresión de memoria';

  @override
  String get memoryCompressionDesc => 'Resume automáticamente el contexto clave, los acuerdos y las propuestas rechazadas en conversaciones largas; solo se guarda en este dispositivo';

  @override
  String get memoryCompressing => 'Organizando memoria de la conversación…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'Organizando memoria ($current/$total)…';
  }

  @override
  String get memoryCompressionFailed => 'Error al actualizar la memoria; se conservará la memoria existente en este turno';

  @override
  String get viewMemory => 'Ver memoria';

  @override
  String get memoryViewerTitle => 'Memoria de la conversación';

  @override
  String get memoryViewerRoleplayTitle => 'Memoria del personaje';

  @override
  String get memoryViewerEmptyTitle => 'Sin memoria de conversación';

  @override
  String get memoryViewerEmptyDesc => 'Cuando una conversación supera la ventana de contexto original, el contexto clave, los acuerdos y las propuestas rechazadas se resumen automáticamente.';

  @override
  String get memoryViewerSummary => 'Resumen de contexto';

  @override
  String get memoryViewerEmotionalState => 'Relación y estado de ánimo';

  @override
  String get memoryViewerFacts => 'Acuerdos y hechos clave';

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
  String get memoryViewerLocalOnly => 'La memoria de la conversación se guarda localmente en este dispositivo y se actualiza automáticamente.';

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
  String get memoryViewerRoleplayIntimacy => 'Afinidad';

  @override
  String get memoryViewerRoleplayNewMemories => 'Nuevos recuerdos';

  @override
  String get memoryViewerRoleplayUnresolved => 'Asuntos pendientes';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages mensajes · aprox. $minutes min';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => 'A medida que avance la conversación, aquí se registrarán el ánimo, la etapa de relación, la escena actual, el estado del personaje y los asuntos pendientes.';

  @override
  String get memoryTools => 'Herramientas de memoria';

  @override
  String get memoryToolsAuto => 'Automático';

  @override
  String get memoryNoteToolName => 'Nota de memoria';

  @override
  String get memoryNoteToolDesc => 'Registra acuerdos clave, hechos, giros emocionales y propuestas rechazadas durante la conversación; se integran en la memoria en el siguiente mantenimiento.';

  @override
  String get memoryRecallToolName => 'Recuperar memoria';

  @override
  String get memoryRecallToolDesc => 'Busca por palabra clave mensajes anteriores fuera de la ventana de contexto original y en el registro completo de memoria.';

  @override
  String get conversationTitle => 'Título de la conversación';

  @override
  String get autoGenerateTitle => 'Generar título automáticamente';

  @override
  String get autoGenerateTitleDesc => 'Genera automáticamente un título para la conversación tras el número especificado de turnos';

  @override
  String get generateTiming => 'Momento de generación';

  @override
  String get generateTimingDesc => 'Número de turnos antes de generar el título automáticamente';

  @override
  String get rounds => 'rondas';

  @override
  String get appearance => 'Apariencia';

  @override
  String get followSystem => 'Seguir al sistema';

  @override
  String get followSystemDesc => 'Adaptar automáticamente al modo de apariencia del sistema';

  @override
  String get appColor => 'Modo de apariencia';

  @override
  String get lightMode => 'Modo claro';

  @override
  String get darkMode => 'Modo oscuro';

  @override
  String followSystemSetting(String mode) {
    return 'Siguiendo al sistema ($mode)';
  }

  @override
  String get selectColorMode => 'Seleccionar modo de apariencia';

  @override
  String get commonApiEndpoints => 'Puntos de acceso comunes';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nIntroduce la URL del punto de acceso correspondiente a tu proveedor de servicios de IA.';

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
  String get licenses => 'Licencias';

  @override
  String get sponsor => 'Patrocinar';

  @override
  String get sponsorDesc => 'Si esta aplicación te resulta útil, escanea el código para apoyar su desarrollo y mantenimiento';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => 'Solo para fines educativos y de investigación';

  @override
  String get copyrightTerms => 'Cumple con los términos de servicio de tu proveedor de IA correspondiente';

  @override
  String get pickAvatarFailed => 'Error al elegir avatar';

  @override
  String get takePhotoFailed => 'Error al tomar foto';

  @override
  String get selectAvatar => 'Seleccionar avatar';

  @override
  String get selectFromGallery => 'Seleccionar de la galería';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get tapToChangeAvatar => 'Toca para cambiar el avatar';

  @override
  String get avatarFrame => 'Marco de avatar';

  @override
  String get avatarFrameSubtitle => 'Elige un estilo de marco para tu avatar; los cambios se aplican al instante';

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
  String get usernameHint => 'Nombre que usará la IA para dirigirse a ti en las conversaciones';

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
  String get aboutUserProfileContent => '• Avatar: elige una foto o emoji para mostrar en la interfaz de conversación\n• Nombre de usuario: la IA usará este nombre para dirigirse a ti\n• Privacidad: todos los datos del perfil se guardan localmente y nunca se suben a ningún servidor';

  @override
  String get selectPresetRole => 'Seleccionar rol predefinido';

  @override
  String get selectPresetRoleMessage => 'Selecciona un preajuste de personaje para aplicar su prompt del sistema';

  @override
  String get closePresetMode => 'Salir del modo de rol';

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
  String get selectInterfaceLanguage => 'Seleccionar idioma de la interfaz';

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
  String get toolNameForgetGlobalMemory => 'Eliminar memoria global';

  @override
  String get toolNameRecallOtherChats => 'Buscar en otras conversaciones';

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
  String get appDocumentsDirectory => 'Directorio de documentos de la aplicación';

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
    return 'Los archivos seleccionados ($size) superan el límite total de $limit. Selecciona archivos más pequeños.';
  }

  @override
  String get fileTooLargeWarning => 'Aviso de tamaño de archivo';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return 'Los siguientes archivos superan el límite de $limit y podrían no procesarse correctamente:\n\n$files\n\n¿Continuar con la carga?';
  }

  @override
  String get noValidFiles => 'Sin archivos válidos';

  @override
  String get noValidFilesMessage => 'No se pudo procesar ninguno de los archivos seleccionados. Compruébalos e inténtalo de nuevo.';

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
  String get unknownMimeType => 'Tipo desconocido';

  @override
  String get configureApiKeyFirst => 'Configura primero una clave API en Ajustes';

  @override
  String get messageInputPlaceholder => 'Escribe un mensaje…';

  @override
  String get configureApiSettingsFirst => 'Configura primero los ajustes de la API';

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
  String get enableGlobalMemoryDesc => 'Mantiene preferencias duraderas entre conversaciones estándar y busca en chats anteriores bajo demanda (aislada del modo de rol)';

  @override
  String get manageGlobalMemory => 'Gestionar memoria global';

  @override
  String globalMemoryCount(int count) {
    return '$count memorias';
  }

  @override
  String get globalMemoryTitle => 'Memoria global';

  @override
  String get globalMemoryEmptyTitle => 'Sin memorias globales';

  @override
  String get globalMemoryEmptyDesc => 'Las preferencias duraderas, el contexto de proyectos y las reglas compartidas en conversaciones estándar se guardan y deduplican automáticamente. También puedes añadir o editar entradas manualmente.';

  @override
  String get globalMemoryAdd => 'Añadir memoria';

  @override
  String get globalMemoryEdit => 'Editar memoria';

  @override
  String get globalMemoryContentPlaceholder => 'Introduce una preferencia, contexto, proyecto o regla para conservar entre conversaciones';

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
  String get globalMemoryCategoryOther => 'Otro';

  @override
  String get globalMemorySourceManual => 'Manual';

  @override
  String get globalMemorySourceAuto => 'Auto';

  @override
  String get globalMemoryDeduplicate => 'Deduplicación inteligente';

  @override
  String get globalMemoryDeduplicating => 'Deduplicando…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return 'Completado: $updated actualizadas y $deleted duplicadas eliminadas';
  }

  @override
  String get globalMemoryDeduplicateNoChange => 'Todas las entradas de memoria global ya son distintas';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return 'Error al deduplicar: $error';
  }

  @override
  String get globalMemoryClearAll => 'Vaciar todas las memorias';

  @override
  String get globalMemoryClearConfirm => '¿Vaciar todas las memorias globales entre chats? Esta acción no se puede deshacer.';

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
  String get languageNameRu => 'ruso';

  @override
  String get languageNameFr => 'francés';

  @override
  String get languageNameDe => 'alemán';

  @override
  String get languageNamePt => 'portugués';

  @override
  String get languageNameAr => 'árabe';

  @override
  String requestTimeout(String error) {
    return 'Tiempo de espera agotado: el servidor tardó demasiado en responder. Comprueba tu conexión o inténtalo más tarde. Detalles: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'Error de conexión de red: no se pudo conectar con el servidor. Comprueba tu conexión. Detalles: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'Error de conexión segura: fallo en la negociación SSL/TLS. Comprueba la hora del sistema o los ajustes de red. Detalles: $error';
  }

  @override
  String connectionError(String error) {
    return 'Error de conexión: problema de red detectado. Comprueba tu configuración de red. Detalles: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'Error de protocolo HTTP: no se pudo procesar la solicitud. Inténtalo más tarde. Detalles: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'Error de comunicación de red: $error';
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
    return 'El tamaño total de los adjuntos supera el límite de $limit MB';
  }

  @override
  String get providerInvalidResponseFormat => 'La API devolvió un formato de respuesta no válido';

  @override
  String providerApiError(String message, int statusCode) {
    return 'Error de API: $message (código: $statusCode)';
  }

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
  String get platformAndModel => 'Plataformas y modelos';

  @override
  String get addPlatform => 'Añadir plataforma';

  @override
  String get platformNamePlaceholder => 'Nombre de la plataforma';

  @override
  String get endpointPlaceholder => 'URL del punto de acceso';

  @override
  String get current => 'Actual';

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
    return '¿Eliminar la plataforma «$name»?';
  }

  @override
  String get add => 'Añadir';

  @override
  String get exportConversation => 'Exportar conversación';

  @override
  String get exportFormat => 'Formato de exportación';

  @override
  String get exportFormatTxt => 'Texto plano (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => 'Conversación exportada';

  @override
  String get exportConversationFailed => 'Error al exportar la conversación';

  @override
  String exportConversationError(String error) {
    return 'Error al exportar la conversación: $error';
  }

  @override
  String get exportConversationTitle => 'Título de la conversación: ';

  @override
  String get exportCreatedTime => 'Creado el: ';

  @override
  String get exportUpdatedTime => 'Actualizado el: ';

  @override
  String get exportMessageCount => 'Número de mensajes: ';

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
  String get enableNotification => 'Activar notificaciones';

  @override
  String get enableNotificationDesc => 'Enviar una notificación cuando finalice la respuesta de la IA';

  @override
  String get dataManagement => 'Gestión de datos';

  @override
  String get liveUpdateAIResponse => 'Respuesta';

  @override
  String get enableLiveUpdate => 'Live Update';

  @override
  String get enableLiveUpdateDesc => 'Mostrar notificaciones Live Update de Android 16+ durante la generación de respuestas';

  @override
  String get liveUpdateThinking => 'Pensando…';

  @override
  String get liveUpdateThinkingShort => 'Pens.';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title: Listo';
  }

  @override
  String get liveUpdateCompleted => 'Respuesta completada';

  @override
  String get liveUpdateCompletedShort => 'Listo';

  @override
  String get liveUpdatePermissionTitle => 'Permiso de Live Update requerido';

  @override
  String get liveUpdatePermissionDesc => 'Las notificaciones Live Update no están activadas. Toca para abrir los ajustes del sistema';

  @override
  String get languageChanged => 'Idioma cambiado';

  @override
  String get restartAppToApplyLanguage => 'Reinicia la aplicación para aplicar el cambio de idioma';

  @override
  String get copyMessage => 'Copiar mensaje';

  @override
  String get copySuccess => 'Copiado al portapapeles';

  @override
  String copyError(String error) {
    return 'Error al copiar: $error';
  }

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
  String get aiResponseDisclaimer => 'El contenido generado por IA es solo de referencia; verifica la información importante';

  @override
  String get credits => 'Créditos';

  @override
  String get creditsMainDeveloper => 'Desarrollador principal';

  @override
  String get creditsAppImprovementSuggestions => 'Sugerencias de producto';

  @override
  String get creditsAppImprovementAndCode => 'Mejoras de funciones y código';

  @override
  String get creditsBugTestingAndCode => 'Pruebas de calidad y código';

  @override
  String get creditsDescription => 'Con sincero agradecimiento a los siguientes colaboradores:';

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
  String get regenerateConfirm => '¿Regenerar esta respuesta?';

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
  String get presetIssuesTitle => 'Problemas al cargar preajustes';

  @override
  String presetIssuesCount(int count) {
    return '$count problemas — toca para ver';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return 'No se encontró el archivo de preajustes integrados (buscado en: $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'El JSON de preajustes del usuario está dañado; se guardó una copia en $backup';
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
    return 'No se pudo leer una entrada de preajustes del usuario: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return 'No se pudieron guardar los preajustes del usuario: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return 'No se pudo crear una copia de seguridad de los preajustes anteriores; migración omitida: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return 'El JSON de preajustes del usuario está dañado y falló la copia de seguridad: $detail';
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
  String get presetUnavailableMessage => 'El preajuste de personaje de esta conversación falta o fue eliminado.';

  @override
  String get presetDisableAndSend => 'Desactivar modo de rol y enviar';

  @override
  String get presetUnavailableBadge => 'No disponible';

  @override
  String get builtInPresets => 'Integrados';

  @override
  String get userPresets => 'Preajustes de usuario';

  @override
  String get noPresetsAvailable => 'No hay preajustes disponibles';

  @override
  String get importXmlHint => 'Toca el botón + en la esquina superior derecha para importar archivos de preajuste';

  @override
  String get importPresetDialogTitle => 'Importar preajuste';

  @override
  String get presetNamePlaceholder => 'Nombre del preajuste';

  @override
  String get descriptionPlaceholder => 'Descripción';

  @override
  String get authorPlaceholder => 'Autor';

  @override
  String get importButton => 'Importar';

  @override
  String get presetImportErrorTitle => 'Error al importar la tarjeta de personaje';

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
  String get presetFilterNoResults => 'Ningún preajuste coincide con el filtro';

  @override
  String get presetDuplicate => 'Duplicar en mis preajustes';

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
  String get includePresetCardHint => 'Puede contener contenido personalizado o privado; se aplica solo a los formatos JSON y LumenFlow';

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
  String get presetTokenWarning => 'Más de 4000 tokens: se incluye en cada turno, lo que puede aumentar el uso de contexto.';

  @override
  String get presetTokenStrongWarning => 'Más de 8000 tokens: considera simplificar el preajuste para reducir el consumo de tokens y la latencia.';

  @override
  String get deletePresetDialogTitle => 'Eliminar preajuste';

  @override
  String deletePresetConfirm(String presetName) {
    return '¿Eliminar el preajuste «$presetName»?';
  }

  @override
  String importFailedError(String error) {
    return 'Error al importar: $error';
  }

  @override
  String deleteFailedError(String error) {
    return 'Error al eliminar: $error';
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
  String loadPresetsFailed(String error) {
    return 'Error al cargar preajustes: $error';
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
  String get selectBackgroundImageDesc => 'Elige una imagen de fondo personalizada para las conversaciones';

  @override
  String get currentBackgroundImage => 'Imagen de fondo establecida';

  @override
  String get clear => 'Vaciar';

  @override
  String get backgroundOpacity => 'Opacidad del fondo';

  @override
  String get backgroundOpacityDesc => 'Ajusta la opacidad de la imagen de fondo';

  @override
  String get selectImageFailed => 'Error al seleccionar la imagen';

  @override
  String get clearBackgroundImage => 'Quitar fondo';

  @override
  String get clearBackgroundImageConfirm => '¿Quitar la imagen de fondo actual?';

  @override
  String get birthday => 'Cumpleaños';

  @override
  String get birthdayHint => 'Selecciona tu cumpleaños';

  @override
  String get selectBirthday => 'Seleccionar cumpleaños';

  @override
  String get toolManagement => 'Gestión de herramientas';

  @override
  String get promptTools => 'Herramientas';

  @override
  String get addTimeToPrompt => 'Hora';

  @override
  String get addTimeToPromptDesc => 'Obtener la fecha y hora actuales';

  @override
  String get builtinCalculator => 'Calculadora';

  @override
  String get builtinCalculatorDesc => 'Realizar cálculos matemáticos y aritméticos';

  @override
  String get builtinTextTools => 'Herramientas de texto';

  @override
  String get builtinTextToolsDesc => 'Comparar diferencias y calcular estadísticas de texto';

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
  String get builtinUserProfileDesc => 'Permite que el modelo lea tu nombre, género y cumpleaños bajo demanda';

  @override
  String get builtinUnitConvert => 'Conversor de unidades';

  @override
  String get builtinUnitConvertDesc => 'Convierte unidades comunes de longitud, masa, temperatura y más';

  @override
  String get builtinCurrencyConvert => 'Conversor de divisas';

  @override
  String get builtinCurrencyConvertDesc => 'Compara y convierte divisas con las tasas diarias de UnionPay, Visa y Mastercard';

  @override
  String get worldInfo => 'Información del mundo';

  @override
  String get worldInfoBackground => 'Trasfondo del mundo';

  @override
  String get worldInfoInjectionNotice => 'Lo siguiente es información de trasfondo del mundo, no un mensaje del usuario. Úsala con naturalidad; no la repitas literalmente.';

  @override
  String get worldInfoEntryPriorityLabel => 'Prioridad';

  @override
  String get worldInfoEntryGroupLabel => 'Grupo';

  @override
  String get worldInfoEntryProbabilityLabel => 'Probabilidad';

  @override
  String get worldInfoEntryStickyLabel => 'Permanencia';

  @override
  String get worldInfoEntryCooldownLabel => 'Enfriamiento';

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
  String get worldInfoCategoryLore => 'Trasfondo';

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
  String get worldInfoSkipCooldown => 'En enfriamiento';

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
  String get presetDetailNoWorldInfo => 'Esta tarjeta de personaje no tiene información del mundo configurada.';

  @override
  String get presetDetailNoIllustration => 'Sin ilustración';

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
  String get notificationsDataAbout => 'Sistema y datos';

  @override
  String get characters => 'Personajes';

  @override
  String get mcpServers => 'Servidores MCP';

  @override
  String get addMcpServer => 'Añadir servidor MCP';

  @override
  String get deleteMcpServer => 'Eliminar servidor MCP';

  @override
  String get mcpServerName => 'Nombre del servidor';

  @override
  String get mcpServerUrl => 'URL del servidor';

  @override
  String get mcpTestConnection => 'Probar conexión';

  @override
  String mcpConnectedToolsCount(int count) {
    return 'Conectado, $count herramientas encontradas';
  }

  @override
  String get mcpNoToolsReturned => 'Conectado, sin herramientas';

  @override
  String get mcpInvalidConfig => 'Introduce un nombre y una URL válida';

  @override
  String get mcpHeadersTitle => 'Cabeceras';

  @override
  String get addHeader => 'Añadir cabecera';

  @override
  String get headerKeyPlaceholder => 'Clave (p. ej., Authorization)';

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
  String get editPreset => 'Editar preajuste';

  @override
  String get enablePlatform => 'Usar este proveedor';

  @override
  String get availableModels => 'Modelos disponibles';

  @override
  String get defaultModelLabel => 'Modelo predeterminado';

  @override
  String get userProfileSummarySubtitle => 'Perfil, género y cumpleaños';

  @override
  String get pinnedConversations => 'Fijadas';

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
    return 'La configuración de crecimiento de «$name» no es válida o está dañada; se cargó como tarjeta estándar';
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
  String get growthEndingBadge => 'Final';

  @override
  String get growthCustomNickname => 'Apodo especial';

  @override
  String get growthMetricsSection => 'Métricas de crecimiento';

  @override
  String get growthMilestonesSection => 'Hitos de crecimiento';

  @override
  String get growthMilestonesEmpty => 'Aún no se han alcanzado hitos; el progreso se actualiza automáticamente durante la conversación.';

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
  String get growthResetConfirm => '¿Restablecer la etapa, las métricas de crecimiento y los hitos de esta conversación? Los mensajes se conservarán.';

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
  String get growthSpoilerToggle => 'Mostrar crecimiento completo y trasfondo oculto';

  @override
  String get growthStagesOverview => 'Resumen de etapas';

  @override
  String growthHiddenLoreCount(int count) {
    return '$count entradas ocultas por desbloquear en este chat';
  }

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return 'Desbloqueado $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'Simular etapa';

  @override
  String get growthPlaythroughNote => 'El progreso de crecimiento se guarda por conversación; las conversaciones nuevas empiezan desde la etapa inicial.';

  @override
  String get growthManualSwitchReason => 'Cambio manual de etapa';

  @override
  String get growthLockedBadge => 'Bloqueado';

  @override
  String get builtinWebSearch => 'Búsqueda y obtención web';

  @override
  String get builtinWebSearchDesc => 'Busca en la web mediante los motores configurados y extrae el contenido principal';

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
  String get studioNoDrafts => 'Aún no hay borradores guardados. Se guardan automáticamente al editar.';

  @override
  String get studioCurrentDraftSuffix => ' (actual)';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return 'Actualizado $month/$day $time';
  }

  @override
  String get studioEditModeSection => 'Modo de edición';

  @override
  String get studioEditModeFooter => 'El formulario estructurado genera XML <system_instruction> estándar automáticamente; cambia al modo Sin formato para editar o pegar XML / TXT.';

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
  String get studioRoleNamePlaceholder => 'p. ej., Lu Yao';

  @override
  String get studioRoleNameEnLabel => 'Nombre en inglés / Alias (opcional)';

  @override
  String get studioRoleNameEnPlaceholder => 'p. ej., Aria';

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
  String get studioVisualAssetsFooter => 'Admite PNG, JPG y WebP. Las imágenes se normalizan automáticamente (avatar 1:1, ilustración vertical en PNG con fondo transparente).';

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
  String get studioWorldInfoEnable => 'Activar información del mundo';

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
    return 'Entradas de información del mundo ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'Buscar título, claves o contenido…';

  @override
  String get studioWorldInfoAddEntry => 'Nueva entrada';

  @override
  String get studioWorldInfoEmptyEntries => 'Aún no hay entradas de información del mundo. Toca «Nueva entrada» para crear una.';

  @override
  String get studioWorldInfoNoMatch => 'No se encontraron entradas coincidentes.';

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
  String get studioWiEntryTitlePlaceholder => 'p. ej., Leyes del puerto';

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
  String get studioWiPosBeforePreset => 'Antes de la tarjeta';

  @override
  String get studioWiPosAfterPreset => 'Después de la tarjeta';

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
  String get studioWiEntryProbability => 'Probabilidad (0–100)';

  @override
  String get studioWiEntrySticky => 'Turnos de permanencia';

  @override
  String get studioWiEntryCooldown => 'Turnos de enfriamiento';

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
  String get studioGrowthIntimacyLabel => 'Etiqueta visible (por defecto: Afinidad)';

  @override
  String get studioGrowthIntimacyLabelPh => 'p. ej., Confianza / Vínculo';

  @override
  String get studioGrowthIntimacyDesc => 'Guía semántica (para el modelo)';

  @override
  String get studioGrowthIntimacyDescPh => 'p. ej., Cercanía y confianza, no necesariamente romance';

  @override
  String get studioGrowthInitVal => 'Inicial (0–100)';

  @override
  String get studioGrowthMaxGain => 'Máx. +/turno';

  @override
  String get studioGrowthMaxLoss => 'Máx. -/turno';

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
    return 'Rango $min–$max · Inicial $initial$hidden';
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
  String get studioGrowthDefaultStageName => 'Primer encuentro';

  @override
  String get studioGrowthDefaultStageSummary => 'Encuentro inicial y primeras impresiones.';

  @override
  String get studioInvalidFormatTitle => 'Formato no válido';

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
  String get studioWorldInfoNameLabel => 'Nombre de la información del mundo';

  @override
  String get studioWorldInfoNamePlaceholder => 'p. ej., Crónicas del Puerto';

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
  String get studioWiEntryRegexInvalid => 'Expresión regular no válida en las palabras clave.';

  @override
  String get studioWiUnlockSection => 'Desbloqueo por crecimiento (opcional)';

  @override
  String get studioWiUnlockStagesLabel => 'IDs de etapa permitidos (por comas)';

  @override
  String get studioWiUnlockStagesPh => 'p. ej., stage_2, stage_3';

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
    return 'Sintaxis de condición no válida: $lines';
  }

  @override
  String get studioGrowthImportJson => 'Importar JSON';

  @override
  String get studioGrowthExportJson => 'Exportar JSON';

  @override
  String get studioGrowthValidationErrorTitle => 'Problemas en el crecimiento';

  @override
  String get studioGrowthMetricMaxGainLabel => 'Incremento máx. / turno';

  @override
  String get studioGrowthMetricMaxLossLabel => 'Descenso máx. / turno';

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
  String get studioGrowthTransitionTitlePh => 'p. ej., Abriendo el corazón';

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
  String get studioGrowthTransitionNarrativePh => 'p. ej., Decidir confiar el uno en el otro en crisis';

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
  String get studioRawToStructuredConfirmMessage => 'El texto actual no es un XML <system_instruction> estándar o tiene errores de sintaxis. Al volver al formulario se conservarán los campos anteriores. ¿Continuar?';

  @override
  String get studioRawToStructuredConfirmAction => 'Cambiar';

  @override
  String get studioWiPosSystem => 'Sistema';

  @override
  String get studioCopySuffix => ' (copia)';

  @override
  String get studioWiMerge => 'Combinar';

  @override
  String studioWiMergeSuccess(int count) {
    return 'Se combinaron $count entradas';
  }

  @override
  String get studioWiSelectVisible => 'Seleccionar todo';

  @override
  String get studioWiClearSelection => 'Anular selección';

  @override
  String get studioWiEnableSelected => 'Activar selección';

  @override
  String get studioWiDisableSelected => 'Desactivar selección';

  @override
  String get studioWiDeleteSelected => 'Eliminar selección';

  @override
  String studioWiSelectedCount(int count) {
    return '$count seleccionadas';
  }

  @override
  String get studioWiLimitError => 'Se superó el límite de información del mundo (máx. 500 entradas, contenido <= 4000, <= 20 claves, regex <= 200, grupo <= 64).';

  @override
  String get studioWiKeysRegexLabel => 'Claves regex principales (una por línea)';

  @override
  String get studioWiSecondaryRegexLabel => 'Claves regex secundarias (una por línea, opcional)';

  @override
  String get studioWiTestHint => 'Un mensaje por línea; la última línea es el mensaje actual.';

  @override
  String get studioWiTestStageLabel => 'Etapa simulada';

  @override
  String get studioWiTestIntimacyLabel => 'Afinidad simulada';

  @override
  String get studioWiSkipDisabled => 'Desactivada';

  @override
  String get studioWiSkipStageLocked => 'Etapa bloqueada';

  @override
  String get studioWiSkipMetricLocked => 'Métrica bloqueada';

  @override
  String get studioWiSkipNoPrimaryKey => 'Sin clave principal';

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
  String get studioClearForm => 'Vaciar formulario';

  @override
  String get studioClearFormConfirm => '¿Vaciar todos los campos, la información del mundo, la configuración de crecimiento y las imágenes? Esta acción no se puede deshacer.';

  @override
  String studioValidationFailed(String error) {
    return 'Validación fallida: $error';
  }

  @override
  String get studioGrowthTextTooLong => 'El texto supera el límite (nombre <= 80, descripción <= 300, superposición <= 2000, etiqueta de afinidad <= 40).';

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
    return 'Ent. $input · Sal. $output · Total $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '~$total tokens';
  }

  @override
  String get conversationModelSelectorTitle => 'Modelo de esta conversación';

  @override
  String get conversationModelBindingHint => 'Se aplica solo a esta conversación; el valor global no cambia';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return 'Seguir predeterminado global ($platform · $model)';
  }

  @override
  String get lumenflowPassphraseRequired => 'Esta copia de seguridad está cifrada. Introduce la contraseña.';

  @override
  String get lumenflowInvalidPassphrase => 'Contraseña incorrecta o archivo de copia de seguridad dañado.';

  @override
  String get backupPassphraseSetTitle => 'Establecer contraseña de la copia';

  @override
  String get backupPassphraseSetMessage => 'Establece una contraseña para cifrar y proteger tus claves API y datos privados. Guárdala en un lugar seguro: no podrás recuperar la copia si la pierdes.';

  @override
  String get backupPassphrasePlaceholder => 'Introduce la contraseña (mín. 6 caracteres)';

  @override
  String get backupPassphraseConfirmPlaceholder => 'Confirma la contraseña';

  @override
  String get backupPassphraseTooShort => 'La contraseña debe tener al menos 6 caracteres.';

  @override
  String get backupPassphraseMismatch => 'Las contraseñas no coinciden.';

  @override
  String get backupPassphraseEnterTitle => 'Introducir contraseña de la copia';

  @override
  String get backupPassphraseEnterMessage => 'Esta copia de seguridad está cifrada. Introduce la contraseña de cifrado para continuar.';

  @override
  String get backupPassphraseEnterPlaceholder => 'Introduce la contraseña';

  @override
  String get backupPassphraseEmpty => 'Introduce la contraseña.';

  @override
  String get backupPassphraseUnlock => 'Desbloquear y continuar';

  @override
  String get backupPassphraseEncryptAndExport => 'Cifrar y exportar';

  @override
  String get skillsSectionTitle => 'Habilidades de IA';

  @override
  String get skillsSectionFooter => 'Importa archivos SKILL.md o paquetes ZIP para que la IA cargue automáticamente los flujos y referencias adecuados cuando los necesite.';

  @override
  String get skillsImportAction => 'Importar habilidad (SKILL.md / ZIP)';

  @override
  String skillsImportSuccess(String name) {
    return 'Habilidad «$name» importada';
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
    return 'Ya existe una habilidad llamada «$name». ¿Sobrescribirla con la versión importada?';
  }

  @override
  String get skillsOverwriteAction => 'Sobrescribir';

  @override
  String get skillsDeleteTitle => 'Eliminar habilidad';

  @override
  String skillsDeleteConfirm(String name) {
    return '¿Eliminar la habilidad «$name» y sus archivos de referencia incluidos? Esta acción no se puede deshacer.';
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
  String get accentColorDesc => 'Elige el color de acento de la aplicación; los cambios se aplican al instante';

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

  @override
  String get builtinShell => 'Comando de terminal';

  @override
  String builtinShellDesc(String shells) {
    return 'Ejecuta comandos en la terminal local con confirmación previa en cada uso ($shells)';
  }

  @override
  String get builtinShellUnavailable => 'No se detectó ningún intérprete compatible (Windows requiere PowerShell 7+ o Git Bash)';

  @override
  String get shellApprovalTitle => '¿Ejecutar comando de terminal?';

  @override
  String get shellApprovalShellLabel => 'Terminal';

  @override
  String get shellApprovalCwdLabel => 'Directorio de trabajo';

  @override
  String get shellApprovalCommandLabel => 'Comando';

  @override
  String get shellApprovalWarning => 'Este comando se ejecutará en tu equipo local. Revísalo antes de continuar.';

  @override
  String get shellApprovalRun => 'Ejecutar';

  @override
  String get shellApprovalDeny => 'Rechazar';

  @override
  String get toolApprovalAllowOnce => 'Permitir esta vez';

  @override
  String get toolApprovalAllowConversation => 'Permitir en este chat';

  @override
  String get mcpApprovalTitle => '¿Permitir llamada a herramienta externa?';

  @override
  String get mcpApprovalServerLabel => 'Servidor';

  @override
  String get mcpApprovalToolLabel => 'Herramienta';

  @override
  String get mcpApprovalRiskDestructive => 'Destructiva';

  @override
  String get mcpApprovalRiskReadOnly => 'Solo lectura';

  @override
  String get mcpApprovalRiskExternal => 'Externa';

  @override
  String get mcpApprovalWarning => 'Esta herramienta proviene de un servidor MCP externo. Revisa los parámetros antes de continuar.';

  @override
  String get mcpApprovalDestructiveWarning => 'Esta herramienta está marcada como destructiva y puede eliminar o sobrescribir datos. Revisa los parámetros con atención.';

  @override
  String get phoneLinkTitle => 'Enlace móvil';

  @override
  String get phoneLinkHostSection => 'Servicio de conexión de escritorio';

  @override
  String get phoneLinkLanOnlyNote => 'Solo conexiones directas en la misma red local (Wi-Fi), protegidas de extremo a extremo mediante intercambio de claves X25519 y cifrado AES-256-GCM.';

  @override
  String get phoneLinkEnableHost => 'Activar servicio de conexión LAN';

  @override
  String get phoneLinkEnableHostDesc => 'Permite que un dispositivo móvil se vincule con este escritorio mediante código QR o código de vinculación';

  @override
  String phoneLinkHostRunning(String address) {
    return 'Servicio activo · $address';
  }

  @override
  String get phoneLinkPairingSection => 'Vinculación de dispositivos';

  @override
  String get phoneLinkPairingCodeLabel => 'Código de vinculación de un solo uso de 6 dígitos (válido 5 min)';

  @override
  String get phoneLinkRefreshCode => 'Regenerar código';

  @override
  String get phoneLinkPairedDevices => 'Dispositivos vinculados';

  @override
  String get phoneLinkNoPairedDevices => 'No hay dispositivos vinculados. Escanee el código QR superior o introduzca el código de 6 dígitos en su dispositivo móvil para completar la vinculación.';

  @override
  String get phoneLinkConnected => 'Conectado';

  @override
  String get phoneLinkConnecting => 'Conectando…';

  @override
  String get phoneLinkDisconnected => 'Desconectado';

  @override
  String get phoneLinkScanSection => 'Vinculación por código QR';

  @override
  String get phoneLinkScanQr => 'Escanear código QR del escritorio';

  @override
  String get phoneLinkScanHint => 'Centre dentro del marco el código QR de vinculación mostrado en «Enlace móvil» del escritorio';

  @override
  String get phoneLinkInvalidQr => 'No se reconoce un código QR de vinculación válido de LumenFlow';

  @override
  String get phoneLinkManualSection => 'Vinculación manual';

  @override
  String get phoneLinkHostIpPlaceholder => 'Dirección IP LAN del escritorio (p. ej., 192.168.1.10)';

  @override
  String get phoneLinkPortPlaceholder => 'Número de puerto';

  @override
  String get phoneLinkCodePlaceholder => 'Código de vinculación de 6 dígitos';

  @override
  String get phoneLinkPairConnect => 'Vincular y conectar';

  @override
  String get phoneLinkConnectedHostSection => 'Escritorio vinculado';

  @override
  String get phoneLinkConnect => 'Conectar';

  @override
  String get phoneLinkDisconnect => 'Desconectar';

  @override
  String get phoneLinkUnpair => 'Desvincular';

  @override
  String get phoneLinkRemoteSection => 'Continuidad y ejecución remota';

  @override
  String get phoneLinkRemoteExecution => 'Ejecutar conversaciones desde el escritorio';

  @override
  String get phoneLinkRemoteExecutionDesc => 'Redirige las conversaciones iniciadas en el dispositivo móvil al escritorio para reutilizar su configuración de modelos, comandos de terminal, Computer Use y herramientas MCP; las autorizaciones seguirán solicitándose en su dispositivo móvil';

  @override
  String get phoneLinkSyncSection => 'Sincronización completa por LAN';

  @override
  String get phoneLinkSyncPullTitle => 'Traer del escritorio a este dispositivo';

  @override
  String get phoneLinkSyncPullDesc => 'Sincroniza y sobrescribe todas las conversaciones, memorias, tarjetas de personaje y ajustes de este dispositivo desde el escritorio';

  @override
  String get phoneLinkSyncPullConfirm => 'Esta acción sobrescribirá todas las conversaciones, memorias, tarjetas de personaje y ajustes de este dispositivo con los datos completos del escritorio. ¿Desea continuar?';

  @override
  String get phoneLinkSyncPushTitle => 'Enviar de este dispositivo al escritorio';

  @override
  String get phoneLinkSyncPushDesc => 'Sincroniza y sobrescribe todas las conversaciones, memorias, tarjetas de personaje y ajustes del escritorio desde este dispositivo';

  @override
  String get phoneLinkSyncPushConfirm => 'Esta acción sobrescribirá todas las conversaciones, memorias, tarjetas de personaje y ajustes del escritorio con los datos completos de este dispositivo. ¿Desea continuar?';

  @override
  String get phoneLinkSyncSuccess => 'Sincronización completada';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return 'Se sincronizaron $conversations conversaciones, $memories memorias globales y todos los adjuntos, tarjetas de personaje y ajustes con el escritorio.';
  }

  @override
  String get phoneLinkSendHandoff => 'Transferir conversación actual al dispositivo vinculado';

  @override
  String get phoneLinkHandoffSent => 'La conversación actual se ha enviado al dispositivo vinculado.';

  @override
  String get phoneLinkHandoffReceivedTitle => 'Transferencia de conversación recibida';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return 'Se ha sincronizado la conversación «$title» procedente de «$device». ¿Desea abrirla ahora para continuar?';
  }

  @override
  String get phoneLinkHandoffOpenNow => 'Abrir ahora';

  @override
  String get phoneLinkAutoSync => 'Sincronización en tiempo real entre dispositivos';

  @override
  String get phoneLinkAutoSyncDesc => 'Sincroniza la conversación activa de forma bidireccional y en tiempo real en la misma red LAN y actualiza el historial automáticamente al reconectar';

  @override
  String get builtinComputerUse => 'Control de escritorio (Computer Use)';

  @override
  String builtinComputerUseDesc(String backend) {
    return 'Permite que el modelo capture la pantalla y controle el ratón y el teclado previa confirmación suya ($backend)';
  }

  @override
  String get builtinComputerUseUnavailable => 'No se detectó un motor de control de escritorio compatible (Linux requiere xdotool y scrot o grim)';

  @override
  String get computerUseApprovalTitle => '¿Permitir la acción de control de escritorio?';

  @override
  String get computerUseApprovalTargetLabel => 'Entorno';

  @override
  String get computerUseApprovalActionLabel => 'Acción';

  @override
  String get computerUseApprovalControlBadge => 'Control de escritorio';

  @override
  String get computerUseApprovalWarning => 'Esta acción capturará la pantalla de su escritorio o simulará entradas de ratón y teclado. Revise los parámetros antes de autorizar; puede detener el proceso en cualquier momento.';

  @override
  String get computerUsePreviewTitle => 'Vista del escritorio';

  @override
  String get computerUseTakeControl => 'Tomar el control';

  @override
  String get computerUseActionScreenshot => 'Captura del escritorio';

  @override
  String get computerUseActionClick => 'Clic en';

  @override
  String get computerUseActionDrag => 'Arrastre en pantalla';

  @override
  String get computerUseActionMove => 'Cursor movido a';

  @override
  String get computerUseActionScroll => 'Desplazamiento en pantalla';

  @override
  String get computerUseActionType => 'Texto introducido';

  @override
  String get computerUseActionKey => 'Tecla pulsada';

  @override
  String get computerUseActionHotkey => 'Atajo ejecutado';

  @override
  String get computerUseActionWait => 'Esperando respuesta de pantalla';

  @override
  String get thinkingDisplaySection => 'Proceso de pensamiento';

  @override
  String get autoExpandThinking => 'Expandir el pensamiento por defecto';

  @override
  String get autoExpandThinkingDesc => 'Expande automáticamente el proceso de pensamiento y las llamadas a herramientas en las respuestas; si está desactivado, permanecen contraídos hasta abrirlos';

  @override
  String get imageGenerationSection => 'Generación de imágenes';

  @override
  String get gptImageLowModeration => 'Filtrado de contenido moderado';

  @override
  String get gptImageLowModerationDesc => 'Aplica un nivel de filtrado de contenido más bajo para los modelos GPT Image; válido solo para modelos GPT Image';

  @override
  String get builtinImageGeneration => 'Generación de imágenes';

  @override
  String get builtinImageGenerationDesc => 'Permite a los modelos de chat invocar automáticamente un modelo de imagen para crear o editar imágenes';

  @override
  String get imageGenerationTargetTitle => 'Modelo de imagen predeterminado';

  @override
  String get imageGenerationTargetAuto => 'Automático';

  @override
  String get imageGenerationModelPlaceholder => 'Deje vacío para selección automática o introduzca un modelo';

  @override
  String get webSearchSettingsTitle => 'Configuración de búsqueda web';

  @override
  String get webSearchDirectEnginesSection => 'Motores de búsqueda directos';

  @override
  String get webSearchApiEnginesSection => 'API de búsqueda e instancias personalizadas';

  @override
  String get webSearchApiKeyLabel => 'Clave de API';

  @override
  String get webSearchApiKeyPlaceholder => 'Introduzca la clave de API';

  @override
  String get webSearchGoogleCxLabel => 'ID del motor de búsqueda';

  @override
  String get webSearchGoogleCxPlaceholder => 'Introduzca el ID del motor de búsqueda personalizado';

  @override
  String get webSearchSearxngUrlLabel => 'URL de la instancia';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => 'Configurado';

  @override
  String get webSearchEngineNeedsConfig => 'Requiere configuración';

  @override
  String get webSearchAtLeastOneEngine => 'Active al menos un motor de búsqueda disponible.';

  @override
  String get webSearchEngineBingDesc => 'Búsqueda web global y multilingüe';

  @override
  String get webSearchEngineBaiduDesc => 'Búsqueda web enfocada en contenido en chino';

  @override
  String get webSearchEngineDuckDuckGoDesc => 'Búsqueda web global centrada en la privacidad';

  @override
  String get webSearchEngineYahooDesc => 'Búsqueda web internacional general';

  @override
  String get webSearchEngineSogouDesc => 'Búsqueda web y de noticias en chino';

  @override
  String get webSearchEngineWikipediaDesc => 'Artículos enciclopédicos y conocimiento de referencia';

  @override
  String get webSearchEngineGoogleCseDesc => 'API oficial de búsqueda personalizada de Google';

  @override
  String get webSearchEngineSerperDesc => 'Resultados de búsqueda de Google en tiempo real';

  @override
  String get webSearchEngineTavilyDesc => 'API de búsqueda diseñada para investigación y consultas';

  @override
  String get webSearchEngineBraveDesc => 'API de búsqueda privada con índice independiente';

  @override
  String get webSearchEngineExaDesc => 'API de búsqueda semántica para documentación e investigación';

  @override
  String get webSearchEngineBochaDesc => 'API de búsqueda optimizada para contenido en chino';

  @override
  String get webSearchEngineSearxngDesc => 'Conecte una instancia propia o personalizada de SearXNG';

  @override
  String get comfyUiServerUrlLabel => 'URL del servidor';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => 'Obtener modelos';

  @override
  String get comfyUiFetchingModels => 'Obteniendo…';

  @override
  String comfyUiModelsLoaded(int count) {
    return '$count modelos cargados';
  }

  @override
  String get comfyUiNoModelsFound => 'Conexión correcta, pero no se encontraron modelos disponibles';

  @override
  String get comfyUiConnectionFailed => 'No se pudo conectar con ComfyUI. Compruebe la URL y el estado del servicio';

  @override
  String get comfyUiWorkflowModeLabel => 'Modo de flujo de trabajo';

  @override
  String get comfyUiModeStandard => 'Estándar';

  @override
  String get comfyUiModeCustom => 'Flujo personalizado';

  @override
  String get comfyUiCheckpointLabel => 'Modelo Checkpoint';

  @override
  String get comfyUiCheckpointPlaceholder => 'Seleccione o introduzca el nombre del checkpoint';

  @override
  String get comfyUiNegativePromptLabel => 'Indicación negativa (opcional)';

  @override
  String get comfyUiNegativePromptPlaceholder => 'Elementos que desea evitar en la imagen';

  @override
  String get comfyUiWidthLabel => 'Ancho';

  @override
  String get comfyUiHeightLabel => 'Alto';

  @override
  String get comfyUiStepsLabel => 'Pasos';

  @override
  String get comfyUiCfgLabel => 'Escala CFG';

  @override
  String get comfyUiCustomWorkflowLabel => 'JSON del flujo de trabajo (formato API)';

  @override
  String get comfyUiCustomWorkflowPlaceholder => 'Pegue el JSON en formato API exportado desde ComfyUI o importe un archivo';

  @override
  String get comfyUiImportWorkflowButton => 'Importar JSON';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return 'Detecta automáticamente nodos de prompt, semilla y LoadImage, o admite marcadores explícitos: $placeholders.';
  }

  @override
  String get comfyUiInvalidServerUrl => 'Introduzca una URL válida del servidor ComfyUI.';

  @override
  String get comfyUiCheckpointRequired => 'Seleccione o introduzca un modelo checkpoint.';

  @override
  String get comfyUiWorkflowUiFormatError => 'Se detectó un archivo de formato de interfaz. Exporte el flujo en formato API desde ComfyUI.';

  @override
  String get comfyUiWorkflowInvalidJson => 'Proporcione un JSON de flujo de trabajo de ComfyUI en formato API válido.';

  @override
  String get richMediaPreview => 'Vista previa';

  @override
  String get richMediaSource => 'Código';

  @override
  String get richMediaFullscreen => 'Pantalla completa';

  @override
  String get richMediaMermaidFlowchart => 'Diagrama de flujo Mermaid';

  @override
  String get richMediaMermaidSequence => 'Diagrama de secuencia Mermaid';

  @override
  String get richMediaSvgDiagram => 'Gráfico SVG';

  @override
  String get richMediaCanvasLight => 'Fondo claro';

  @override
  String get richMediaCanvasDark => 'Fondo oscuro';

  @override
  String get voiceSettingsTitle => 'Voz local';

  @override
  String get voiceRuntimeSection => 'Motor sin conexión';

  @override
  String get voiceRuntimeReady => 'Motor listo';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'Optimización de memoria ARM64 activa';

  @override
  String get voiceRuntimeProbing => 'Comprobando motor de voz local…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return 'Motor de voz no disponible: $error';
  }

  @override
  String get voiceDownloadSourceTitle => 'Origen de descarga';

  @override
  String get voiceDownloadSourceModelScope => 'Espejo acelerado (CN)';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => 'Modelos de voz sin conexión';

  @override
  String get voiceModelsNote => 'El reconocimiento y la síntesis se ejecutan completamente en tu dispositivo. Nunca se sube audio.';

  @override
  String get voiceRoleAsr => 'Reconocimiento (ASR)';

  @override
  String get voiceRoleTts => 'Síntesis de voz (TTS)';

  @override
  String get voiceRoleVad => 'Detección de voz (VAD)';

  @override
  String voiceModelInstalled(String size) {
    return 'Instalado · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return 'No instalado · ~$size';
  }

  @override
  String get voiceModelRecommended => 'Recomendado';

  @override
  String get voiceModelDownload => 'Descargar';

  @override
  String get voiceModelCancelDownload => 'Cancelar';

  @override
  String get voiceModelImportFile => 'Importar archivo';

  @override
  String get voiceModelImportFolder => 'Importar carpeta';

  @override
  String get voiceModelDelete => 'Eliminar';

  @override
  String get voiceModelDeleteConfirmTitle => '¿Eliminar modelo local?';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return 'Se eliminará \"$name\" y se liberarán unos $size. Podrás descargarlo de nuevo cuando quieras.';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return 'Descargando $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return 'Descargando $received';
  }

  @override
  String get voiceModelPhaseExtracting => 'Extrayendo modelo…';

  @override
  String get voiceModelPhaseVerifying => 'Verificando archivos…';

  @override
  String voiceModelDownloadComplete(String name) {
    return '\"$name\" instalado y listo';
  }

  @override
  String get voiceModelDownloadCancelled => 'Descarga cancelada; progreso guardado para reanudar';

  @override
  String voiceModelDownloadFailed(String error) {
    return 'Error al descargar o importar: $error';
  }

  @override
  String get voiceTtsSection => 'Síntesis de voz';

  @override
  String get voiceTtsSpeakerLabel => 'Voz';

  @override
  String voiceTtsSpeakerValue(int index) {
    return 'Voz #$index';
  }

  @override
  String get voiceTtsSpeedLabel => 'Velocidad de lectura';

  @override
  String get voiceTtsQualityLabel => 'Pasos de síntesis (calidad)';

  @override
  String get voiceTtsQualityFast => 'Rápido (3)';

  @override
  String get voiceTtsQualityBalanced => 'Equilibrado (5)';

  @override
  String get voiceTtsQualityHigh => 'Alta (10)';

  @override
  String get voiceUseVadLabel => 'Recorte de silencio Silero VAD';

  @override
  String get voiceUseVadDesc => 'Recorta silencios al inicio y final automáticamente cuando Silero VAD está instalado';

  @override
  String get voiceTestSection => 'Prueba rápida';

  @override
  String get voiceTestTtsButton => 'Probar síntesis de voz';

  @override
  String get voiceTestTtsStop => 'Detener prueba';

  @override
  String get voiceTestTtsSampleText => 'Hola, esta es una prueba de síntesis de voz local sin conexión en LumenFlow.';

  @override
  String get voiceTestAsrStart => 'Probar micrófono y ASR';

  @override
  String get voiceTestAsrStop => 'Detener y transcribir';

  @override
  String voiceTestAsrResult(String text) {
    return 'Transcripción: $text';
  }

  @override
  String get voiceTestAsrEmpty => 'No se detectó voz';

  @override
  String get voiceInputStartTooltip => 'Entrada de voz';

  @override
  String voiceInputRecording(String duration) {
    return 'Grabando $duration';
  }

  @override
  String get voiceInputTranscribing => 'Transcribiendo localmente…';

  @override
  String get voiceInputTapToFinish => 'Listo';

  @override
  String get voiceInputCancel => 'Cancelar';

  @override
  String get voiceReadAloud => 'Leer en voz alta';

  @override
  String get voiceStopReading => 'Detener lectura';

  @override
  String get voiceModelMissingTitle => 'Modelo de voz no instalado';

  @override
  String voiceModelMissingMessage(String name) {
    return 'Se requiere \"$name\" para esta función. ¿Abrir ajustes de Voz local para descargarlo?';
  }

  @override
  String get voiceGoToSettings => 'Abrir ajustes';

  @override
  String get voiceMicPermissionDenied => 'Permiso de micrófono denegado. Actívalo en los ajustes del sistema.';

  @override
  String get voiceTestTtsDesc => 'Sintetiza y reproduce una breve muestra de voz sin conexión';

  @override
  String get voiceTestAsrDesc => 'Graba un clip corto y transcríbelo localmente en el dispositivo';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3 no admite chino; reproduciendo muestra en inglés. Descarga Matcha ZH/EN para voz en chino.';

  @override
  String get exportNoConversationAvailable => 'No hay ninguna conversación disponible para exportar';

  @override
  String get exportBackupDataEmpty => 'Los datos de copia de seguridad están vacíos y no se pueden exportar';

  @override
  String get exportSettingsDataEmpty => 'Los datos de configuración están vacíos y no se pueden exportar';

  @override
  String exportUnsupportedFormat(String format) {
    return 'Formato de exportación no compatible: $format';
  }

  @override
  String get exportAttachmentNotFound => 'Archivo no encontrado';

  @override
  String get exportImageTooLargeOmitted => 'La imagen es demasiado grande; se omitió la vista previa';

  @override
  String get exportImageLoadFailed => 'Error al cargar la imagen';

  @override
  String get exportContentPreviewFailed => 'Error al previsualizar el contenido';

  @override
  String get exportDocumentFile => 'Archivo de documento';

  @override
  String exportTypedFile(String type) {
    return 'Archivo $type';
  }

  @override
  String get exportFileReadFailed => 'Error al leer el archivo';

  @override
  String get apiEmptyResponseError => 'La API no devolvió ningún contenido de respuesta';

  @override
  String get mcpDiscoveringTools => 'Buscando herramientas MCP...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return 'Error al conectar con algunos servidores MCP: $errors';
  }

  @override
  String get mcpNoAvailableTools => 'No hay herramientas disponibles en los servidores MCP';

  @override
  String get aiResponseCompletedNotification => 'Respuesta de IA completada';

  @override
  String get webSearchEngineBaiduName => 'Baidu';

  @override
  String get webSearchEngineSogouName => 'Sogou';

  @override
  String get webSearchEngineBochaName => 'Bocha';

  @override
  String get exportData => 'Exportar datos';

  @override
  String get exportDataDesc => 'Exportar copia de seguridad completa o ajustes de la aplicación';

  @override
  String get importData => 'Importar datos';

  @override
  String get importDataDesc => 'Restaurar desde una copia completa o importar ajustes';

  @override
  String get settingsSearchPlaceholder => 'Buscar ajustes';

  @override
  String get settingsSearchNoResults => 'No se encontraron ajustes coincidentes';

  @override
  String get setAsDefaultPlatform => 'Establecer como predeterminada';

  @override
  String get currentDefaultPlatform => 'Predeterminada';

  @override
  String moreBuiltinPlatforms(int count) {
    return 'Más plataformas integradas ($count)';
  }

  @override
  String get testConnection => 'Probar conexión';

  @override
  String get testingConnection => 'Probando conexión...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return 'Conectado ($latencyMs ms, $count modelos encontrados)';
  }

  @override
  String connectionFailed(String error) {
    return 'Error de conexión: $error';
  }

  @override
  String get globalModelParamsSection => 'Parámetros globales predeterminados';

  @override
  String get globalModelParamsFooter => 'Estos parámetros se aplican globalmente a todas las plataformas y modelos habilitados';

  @override
  String get resetToDefaults => 'Restablecer valores predeterminados';

  @override
  String get resetToDefaultsSuccess => 'Valores predeterminados restaurados';

  @override
  String get coreCapabilityTools => 'Herramientas principales';

  @override
  String get basicUtilityTools => 'Utilidades básicas';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return '$enabled/$total activadas';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return 'Rango válido: $min–$max turnos';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return 'Rango válido: $min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return 'Administrar modelos disponibles ($count)';
  }

  @override
  String get searchModelsPlaceholder => 'Buscar modelos';

  @override
  String get phoneLinkHostIpLabel => 'Dirección IP del host';

  @override
  String get phoneLinkManualFieldsRequired => 'Introduce la dirección IP del escritorio y el código de emparejamiento de 6 dígitos.';

  @override
  String get aboutSourceCode => 'Código fuente';

  @override
  String get aboutFeatureMultiModel => 'Chat multimodelo y multimodal';

  @override
  String get aboutFeatureMultiModelDesc => '13 plataformas de IA en 4 protocolos con razonamiento profundo, adjuntos y renderizado Mermaid / SVG';

  @override
  String get aboutFeatureOfflineVoice => 'Voz local sin conexión';

  @override
  String get aboutFeatureOfflineVoiceDesc => 'ONNX Runtime integrado con dictado Whisper y lectura multilingüe Matcha / Supertonic sin conexión';

  @override
  String get aboutFeatureToolsAndImage => 'Herramientas Agent, imágenes y MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => 'Búsqueda web con 13 motores, generación de imágenes en nube y ComfyUI, Skills, servidores MCP, terminal y Computer Use';

  @override
  String get aboutFeatureMemoryRoleplay => 'Memoria a largo plazo y rol';

  @override
  String get aboutFeatureMemoryRoleplayDesc => 'Resúmenes continuos, memoria global entre chats, Estudio de Tarjetas de Personaje, World Info y etapas de crecimiento';

  @override
  String get aboutFeaturePhoneLink => 'Phone Link (continuidad LAN)';

  @override
  String get aboutFeaturePhoneLinkDesc => 'Emparejamiento Wi-Fi cifrado de extremo a extremo para continuar chats en tiempo real, sincronización completa y control remoto';

  @override
  String get aboutFeatureLocalFirst => 'Local-first y seguridad cifrada';

  @override
  String get aboutFeatureLocalFirstDesc => 'Búsqueda de texto completo en SQLite en segundo plano, credenciales cifradas por el sistema, copias cifradas y 11 idiomas';

  @override
  String get viewAllLicenses => 'Ver todas las licencias de código abierto';

  @override
  String get searchLicensesPlaceholder => 'Buscar paquetes';

  @override
  String licenseEntryCount(int count) {
    return '$count licencias';
  }

  @override
  String get noMatchingLicenses => 'No se encontraron paquetes coincidentes';

  @override
  String voiceModelIntegrityFailed(String name) {
    return 'Error en la verificación de integridad de \"$name\". Se limpió la caché dañada; vuelve a intentarlo o cambia el origen de descarga.';
  }

  @override
  String get dropFilesToAttachTitle => 'Suelta archivos para adjuntar';

  @override
  String get builtinLocation => 'Ubicación y geocodificación';

  @override
  String get builtinLocationDesc => 'Obtén la ubicación actual con permiso del sistema (con respaldo de IP directa sin proxy) y convierte entre lugares y coordenadas';

  @override
  String get builtinWeather => 'Pronóstico del tiempo';

  @override
  String get builtinWeatherDesc => 'Consulta el clima actual y pronósticos de hasta 9 días en todo el mundo con MET Norway (ciudad, coordenadas o ubicación actual)';

  @override
  String chatSelectionCount(int count) {
    return '$count seleccionadas';
  }

  @override
  String get chatSelectionSelectAll => 'Todo';

  @override
  String get chatSelectionDeselectAll => 'Desmarcar';

  @override
  String get chatSelectionSelectRange => 'Rango';

  @override
  String get chatSelectionShareImage => 'Imagen';

  @override
  String get shareImagePreviewTitle => 'Compartir imagen larga';

  @override
  String get shareImageSaveButton => 'Guardar imagen';

  @override
  String get shareImageGenerating => 'Generando…';

  @override
  String get shareImageThemeFollow => 'Auto';

  @override
  String get shareImageThemeLight => 'Claro';

  @override
  String get shareImageThemeDark => 'Oscuro';

  @override
  String get shareImageShowThinking => 'Razonamiento y herramientas';

  @override
  String get shareImageHideProfile => 'Ocultar perfil';

  @override
  String get shareImageShowFooter => 'Ilustración superior';

  @override
  String shareImageMessageCount(int count) {
    return '$count mensajes';
  }
}
