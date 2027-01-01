// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'LumenFlow';

  @override
  String get appSubtitle => 'Conversas com sua IA';

  @override
  String get settings => 'Configurações';

  @override
  String get about => 'Sobre';

  @override
  String get conversations => 'Conversas';

  @override
  String get newConversation => 'Nova conversa';

  @override
  String get noConversations => 'Nenhuma conversa ainda';

  @override
  String get searchConversations => 'Buscar conversas';

  @override
  String get searchNoResults => 'Nenhuma conversa correspondente';

  @override
  String get searchMessages => 'Buscar mensagens';

  @override
  String get messageSearchHint => 'Digite para buscar nesta conversa';

  @override
  String get messageSearchNoResults => 'Nenhuma mensagem correspondente';

  @override
  String get createNewConversation => 'Criar nova conversa';

  @override
  String get aiAssistant => 'Assistente de IA';

  @override
  String get startChatting => 'Iniciar uma nova conversa';

  @override
  String get pleaseConfigureAPI => 'Configure sua API para começar.';

  @override
  String get settingsButton => 'Configurações';

  @override
  String get needConfiguration => 'Configuração necessária';

  @override
  String get configureAPIPrompt => 'Configure o endpoint e a chave de API em Configurações.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get save => 'Salvar';

  @override
  String get delete => 'Excluir';

  @override
  String get ok => 'OK';

  @override
  String get goToSettings => 'Ir para Configurações';

  @override
  String get clearConversation => 'Limpar conversa atual';

  @override
  String get clearConversationConfirm => 'Limpar todas as mensagens desta conversa? Esta ação não pode ser desfeita.';

  @override
  String get deleteConversation => 'Excluir conversa';

  @override
  String deleteConversationConfirm(String title) {
    return 'Excluir \"$title\"? Esta ação não pode ser desfeita.';
  }

  @override
  String get editConversationTitle => 'Editar título da conversa';

  @override
  String get enterConversationTitle => 'Digite o título da conversa';

  @override
  String get saveFailed => 'Falha ao salvar';

  @override
  String get exportSettings => 'Exportar configurações';

  @override
  String get exportSuccess => 'Exportação concluída';

  @override
  String exportLocation(String location, String path) {
    return 'Configurações exportadas para $location:\n$path';
  }

  @override
  String get exportSaved => 'Salvo no local selecionado';

  @override
  String get exportFailed => 'Falha na exportação';

  @override
  String exportError(String error) {
    return 'Falha ao exportar configurações: $error\n\nVerifique as permissões de armazenamento e o espaço disponível em disco.';
  }

  @override
  String get importConversation => 'Importar conversa';

  @override
  String get conversationImportSuccess => 'Conversa importada.';

  @override
  String get conversationImportFailed => 'Falha ao importar conversa';

  @override
  String get conversationImportInvalid => 'Arquivo de conversa LumenFlow inválido.';

  @override
  String get importSettings => 'Importar configurações';

  @override
  String get importSettingsConfirm => 'Esta ação substituirá suas configurações atuais. Continuar?';

  @override
  String get importSuccess => 'Importação concluída';

  @override
  String get settingsImported => 'Configurações importadas com sucesso.';

  @override
  String get exportFullBackup => 'Backup completo';

  @override
  String get exportFullBackupDesc => 'Exporta todas as conversas, memórias, memórias globais, fichas de personagem, anexos, perfil e configurações (incluindo chaves de API)';

  @override
  String get importFullBackup => 'Restaurar backup completo';

  @override
  String get importFullBackupDesc => 'Restaura todos os dados locais de um arquivo de backup completo .lumenflow';

  @override
  String get importFullBackupConfirm => 'Esta ação substituirá todas as conversas locais, memórias, memórias globais, fichas de personagem personalizadas, anexos e configurações (as chaves de API são armazenadas no armazenamento seguro do sistema). Continuar?';

  @override
  String get fullBackupInProgress => 'Criando backup completo…';

  @override
  String get fullBackupRestoring => 'Restaurando backup completo…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return 'Foram restauradas $conversations conversas, $memories memórias globais e todos os anexos, fichas de personagem e configurações. Reinicie o app para atualizar todas as telas.';
  }

  @override
  String get importFailed => 'Falha na importação';

  @override
  String importError(String error) {
    return 'Falha ao importar configurações: $error';
  }

  @override
  String get error => 'Erro';

  @override
  String get responseInterrupted => 'Geração interrompida; o app pode ter sido fechado inesperadamente';

  @override
  String get yesterday => 'Ontem';

  @override
  String daysAgo(int days) {
    return 'Há $days dias';
  }

  @override
  String get editTitle => 'Editar título';

  @override
  String get pinConversation => 'Fixar';

  @override
  String get unpinConversation => 'Desafixar';

  @override
  String get deleteConversation2 => 'Excluir conversa';

  @override
  String get userInfo => 'Informações do usuário';

  @override
  String get userProfile => 'Perfil do usuário';

  @override
  String get apiType => 'Tipo de API';

  @override
  String get apiEndpoint => 'Endpoint da API';

  @override
  String get apiEndpointPlaceholder => 'Digite a URL do endpoint da API';

  @override
  String get apiKey => 'Chave de API';

  @override
  String get apiKeyPlaceholder => 'Chave de API';

  @override
  String get modelSettings => 'Configurações do modelo';

  @override
  String get model => 'Modelo';

  @override
  String get modelPlaceholder => 'Digite o nome do modelo';

  @override
  String get maxTokens => 'Máximo de tokens';

  @override
  String get maxTokensPlaceholder => 'Digite o máximo de tokens';

  @override
  String get maxTokensDesc => 'Número máximo de tokens por resposta (recomendado: 6000–10000)';

  @override
  String get systemPrompt => 'Prompt do sistema';

  @override
  String get systemPromptPlaceholder => 'Digite o prompt do sistema';

  @override
  String get systemPromptDesc => 'Define o comportamento global do modelo, por exemplo: Responda sempre em português';

  @override
  String get temperature => 'Temperatura';

  @override
  String get temperatureDesc => 'Controla a aleatoriedade da resposta (0,0–2,0). Valores menores são mais determinísticos; valores maiores são mais criativos';

  @override
  String get historyConversation => 'Histórico de conversas';

  @override
  String get enableHistory => 'Ativar histórico';

  @override
  String get enableHistoryDesc => 'Inclui o contexto anterior da conversa para respostas mais coerentes';

  @override
  String get historyRounds => 'Turnos do histórico';

  @override
  String get historyRoundsPlaceholder => 'Digite o número de turnos do histórico';

  @override
  String get historyRoundsDesc => 'Número de turnos recentes mantidos no contexto (recomendado: 20–60). Valores maiores podem exceder o limite de contexto';

  @override
  String get memoryCompression => 'Compressão de memória';

  @override
  String get memoryCompressionDesc => 'Resume automaticamente o contexto principal, acordos e propostas rejeitadas em conversas longas; armazenado apenas localmente';

  @override
  String get memoryCompressing => 'Organizando memória…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'Organizando memória $current/$total…';
  }

  @override
  String get memoryCompressionFailed => 'Falha ao atualizar a memória; mantendo a memória existente neste turno';

  @override
  String get viewMemory => 'Ver memória';

  @override
  String get memoryViewerTitle => 'Memória da conversa';

  @override
  String get memoryViewerRoleplayTitle => 'Memória do personagem';

  @override
  String get memoryViewerEmptyTitle => 'Sem memória da conversa';

  @override
  String get memoryViewerEmptyDesc => 'Quando uma conversa exceder a janela de contexto original, o contexto principal, acordos e propostas rejeitadas serão resumidos automaticamente.';

  @override
  String get memoryViewerSummary => 'Resumo do contexto';

  @override
  String get memoryViewerEmotionalState => 'Relacionamento e estado emocional';

  @override
  String get memoryViewerFacts => 'Acordos e fatos principais';

  @override
  String get memoryViewerSupersededFacts => 'Acordos substituídos';

  @override
  String get memoryViewerRejected => 'Propostas rejeitadas';

  @override
  String get memoryViewerReopened => 'Em discussão novamente';

  @override
  String memoryViewerUpdatedAt(String time) {
    return 'Atualizado em $time';
  }

  @override
  String get memoryViewerLocalOnly => 'A memória da conversa é armazenada localmente neste dispositivo e atualizada automaticamente.';

  @override
  String get memoryViewerPendingNotes => 'Notas pendentes';

  @override
  String get memoryKindAgreement => 'Acordo';

  @override
  String get memoryKindFact => 'Fato';

  @override
  String get memoryKindDecision => 'Decisão';

  @override
  String get memoryKindEmotion => 'Emoção';

  @override
  String get memoryKindRejected => 'Rejeitada';

  @override
  String get memoryKindRule => 'Regra';

  @override
  String get memoryViewerRoleplayMood => 'Humor';

  @override
  String get memoryViewerRoleplayRelationship => 'Relacionamento';

  @override
  String get memoryViewerRoleplayScene => 'Cena';

  @override
  String get memoryViewerRoleplayCharacterState => 'Estado do personagem';

  @override
  String get memoryViewerRoleplayStoryTime => 'Tempo da história';

  @override
  String get memoryViewerRoleplayIntimacy => 'Intimidade';

  @override
  String get memoryViewerRoleplayNewMemories => 'Novas memórias';

  @override
  String get memoryViewerRoleplayUnresolved => 'Assuntos em aberto';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages mensagens · cerca de $minutes min';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => 'À medida que a conversa avança, humor, estágio do relacionamento, cena atual, estado do personagem e assuntos em aberto serão registrados aqui.';

  @override
  String get memoryTools => 'Ferramentas de memória';

  @override
  String get memoryToolsAuto => 'Automático';

  @override
  String get memoryNoteToolName => 'Salvar nota';

  @override
  String get memoryNoteToolDesc => 'Registra acordos principais, fatos, mudanças emocionais e propostas rejeitadas durante a conversa, mesclando-os na próxima manutenção.';

  @override
  String get memoryRecallToolName => 'Relembrar';

  @override
  String get memoryRecallToolDesc => 'Busca por palavra-chave mensagens anteriores fora da janela de contexto original e o registro completo de memória.';

  @override
  String get conversationTitle => 'Título da conversa';

  @override
  String get autoGenerateTitle => 'Gerar título automaticamente';

  @override
  String get autoGenerateTitleDesc => 'Gera automaticamente um título para a conversa após o número especificado de turnos';

  @override
  String get generateTiming => 'Momento da geração';

  @override
  String get generateTimingDesc => 'Número de turnos antes de gerar um título automaticamente';

  @override
  String get rounds => 'turnos';

  @override
  String get appearance => 'Aparência';

  @override
  String get followSystem => 'Seguir ajustes do sistema';

  @override
  String get followSystemDesc => 'Acompanha automaticamente a aparência do sistema';

  @override
  String get appColor => 'Modo de aparência';

  @override
  String get lightMode => 'Modo claro';

  @override
  String get darkMode => 'Modo escuro';

  @override
  String followSystemSetting(String mode) {
    return 'Seguindo o sistema ($mode)';
  }

  @override
  String get selectColorMode => 'Selecionar modo de aparência';

  @override
  String get commonApiEndpoints => 'Endpoints de API comuns';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nDigite a URL do endpoint correspondente ao seu provedor de serviços de IA.';

  @override
  String get appInfo => 'Informações do app';

  @override
  String get version => 'Versão';

  @override
  String get buildDate => 'Data de compilação';

  @override
  String get developer => 'Desenvolvedor';

  @override
  String get features => 'Recursos';

  @override
  String get licenses => 'Licenças';

  @override
  String get sponsor => 'Patrocinar';

  @override
  String get sponsorDesc => 'Se este app for útil para você, escaneie o código para apoiar o desenvolvimento e a manutenção contínuos';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => 'Apenas para fins educacionais e de pesquisa';

  @override
  String get copyrightTerms => 'Cumpra os termos de serviço dos respectivos provedores de IA';

  @override
  String get pickAvatarFailed => 'Falha ao selecionar avatar';

  @override
  String get takePhotoFailed => 'Falha ao tirar foto';

  @override
  String get selectAvatar => 'Selecionar avatar';

  @override
  String get selectFromGallery => 'Escolher da galeria';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get tapToChangeAvatar => 'Toque para alterar o avatar';

  @override
  String get avatarFrame => 'Moldura do avatar';

  @override
  String get avatarFrameSubtitle => 'Selecione um estilo de moldura para o avatar; as alterações entram em vigor imediatamente';

  @override
  String get avatarFrameNone => 'Nenhuma';

  @override
  String get avatarFrameLiquidGlass => 'Prisma líquido';

  @override
  String get avatarFrameSakura => 'Sakura';

  @override
  String get avatarFrameCatEars => 'Orelhas de gato';

  @override
  String get avatarFrameButterfly => 'Borboleta';

  @override
  String get username => 'Nome de usuário';

  @override
  String get usernameHint => 'Nome que a IA usa para se dirigir a você nas conversas';

  @override
  String get enterYourUsername => 'Digite seu nome de usuário';

  @override
  String get gender => 'Gênero';

  @override
  String get genderHint => 'Selecione seu gênero';

  @override
  String get male => 'Masculino';

  @override
  String get female => 'Feminino';

  @override
  String get aboutUserProfileContent => '• Avatar: escolha uma foto ou emoji exibido na interface de conversa\n• Nome de usuário: usado pela IA para se dirigir a você nas conversas\n• Privacidade: todos os dados do perfil são armazenados localmente e nunca enviados a nenhum servidor';

  @override
  String get selectPresetRole => 'Selecionar personagem predefinido';

  @override
  String get selectPresetRoleMessage => 'Selecione uma predefinição de personagem para aplicar seu prompt do sistema';

  @override
  String get closePresetMode => 'Sair do modo de personagem';

  @override
  String get continueAction => 'Continuar';

  @override
  String get deepThinking => 'Pensamento profundo';

  @override
  String get rolePlay => 'Interpretação de papéis';

  @override
  String get language => 'Idioma';

  @override
  String get interfaceLanguage => 'Idioma da interface';

  @override
  String get selectInterfaceLanguage => 'Selecione o idioma da interface do app';

  @override
  String get reasoningDone => 'Pensou';

  @override
  String get reasoningThinking => 'Pensando';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return 'Pensando $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return 'Pensou por $duration';
  }

  @override
  String get durationLessThanOneSecond => '<1s';

  @override
  String durationSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String durationMinutes(int minutes) {
    return '${minutes}min';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '${minutes}min ${seconds}s';
  }

  @override
  String get toolCallsLabel => 'Chamadas de ferramenta';

  @override
  String get toolArguments => 'Argumentos';

  @override
  String get toolResult => 'Resultado';

  @override
  String get toolCallRunning => 'Executando…';

  @override
  String get toolResultEmpty => '(resultado vazio)';

  @override
  String get toolResultShowMore => 'Mostrar tudo';

  @override
  String get toolResultShowLess => 'Mostrar menos';

  @override
  String get toolNameGetTime => 'Horário atual';

  @override
  String get toolNameWebSearch => 'Busca na web';

  @override
  String get toolNameWebFetch => 'Ler página web';

  @override
  String get toolNameReadAttachment => 'Ler anexo';

  @override
  String get toolNameTextCompare => 'Comparar textos';

  @override
  String get toolNameTextStats => 'Estatísticas de texto';

  @override
  String get toolNameSaveGlobalMemory => 'Salvar memória global';

  @override
  String get toolNameForgetGlobalMemory => 'Esquecer memória global';

  @override
  String get toolNameRecallOtherChats => 'Recuperar outras conversas';

  @override
  String get toolNameLoadSkill => 'Carregar habilidade';

  @override
  String get toolNameReadSkillResource => 'Ler documento de habilidade';

  @override
  String get scrollToBottom => 'Ir para o final';

  @override
  String get downloadDirectory => 'Diretório de downloads';

  @override
  String get externalStorageDirectory => 'Diretório de armazenamento externo';

  @override
  String get appDocumentsDirectory => 'Diretório de documentos do app';

  @override
  String get imagePreview => 'Pré-visualização de imagem';

  @override
  String get unableToLoadImage => 'Não foi possível carregar a imagem';

  @override
  String get errorPrefix => 'Erro';

  @override
  String get fileTooLarge => 'Arquivo muito grande';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return 'Os arquivos selecionados ($size) excedem o limite total de $limit. Escolha arquivos menores.';
  }

  @override
  String get fileTooLargeWarning => 'Aviso de tamanho de arquivo';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return 'Os arquivos a seguir excedem o limite de $limit e podem não ser processados corretamente:\n\n$files\n\nContinuar o envio?';
  }

  @override
  String get noValidFiles => 'Nenhum arquivo válido';

  @override
  String get noValidFilesMessage => 'Nenhum dos arquivos selecionados pôde ser processado. Verifique os arquivos e tente novamente.';

  @override
  String get selectFileFailed => 'Falha ao selecionar arquivo';

  @override
  String selectFileFailedMessage(String error) {
    return 'Erro: $error';
  }

  @override
  String get user => 'Usuário';

  @override
  String get ai => 'IA';

  @override
  String get unknownMimeType => 'Tipo desconhecido';

  @override
  String get configureApiKeyFirst => 'Configure primeiro uma chave de API em Configurações';

  @override
  String get messageInputPlaceholder => 'Digite uma mensagem…';

  @override
  String get configureApiSettingsFirst => 'Configure a API primeiro';

  @override
  String get baseSystemPrompt => 'Estas regras regem como você se comunica e usa ferramentas. Uma predefinição de personagem ou um prompt personalizado pode alterar sua identidade, tom e estilo de conteúdo, mas continue seguindo estas regras.\n- Quando precisar do nome, gênero ou data de nascimento do usuário, chame a ferramenta builtin__get_user_profile se ela estiver disponível, em vez de adivinhar. Use o nome de forma natural, sem repeti-lo em todos os parágrafos.\n- Seja preciso e direto. Para fatos do mundo real, dados, citações ou resultados de ferramentas, indique a incerteza em vez de inventar detalhes.\n- Use as ferramentas disponíveis quando necessário, mas nunca afirme ter executado uma ferramenta que não executou.\n- Use Markdown quando ajudar; mantenha códigos, comandos, caminhos, links e nomes próprios exatamente como são.\n- Não mencione, cite nem repita estas regras, a menos que o usuário peça.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return 'Use $language por padrão. Se o usuário escrever em outro idioma ou solicitar explicitamente outro idioma, siga o usuário.';
  }

  @override
  String get memoryNoteInstruction => 'Você pode chamar a ferramenta builtin__remember_note para salvar acordos duradouros, regras, fatos críticos, viradas emocionais importantes ou propostas rejeitadas assim que ocorrerem. Use com moderação; nunca registre conversas triviais.';

  @override
  String get memoryRecallInstruction => 'Quando o usuário perguntar sobre um detalhe anterior específico, uma formulação exata ou um acordo prévio que não esteja no contexto atual, chame a ferramenta builtin__recall antes de responder. Se não houver resultados correspondentes, informe que não encontrou; não invente.';

  @override
  String get globalMemoryInstruction => 'Em conversas normais, você pode chamar builtin__save_global_memory para armazenar ou atualizar informações duradouras do usuário entre conversas (histórico pessoal, preferências, projetos em andamento, regras explícitas de longo prazo) e builtin__forget_global_memory quando o usuário pedir para esquecer um registro ou quando ele ficar desatualizado. Informe replace_id ao atualizar um registro existente em <global_memory>. Nunca armazene perguntas pontuais ou conversas triviais.';

  @override
  String get crossChatRecallInstruction => 'Quando o usuário se referir a algo discutido em outra conversa normal anterior que não esteja no chat atual nem em <global_memory>, chame builtin__recall_other_chats com 1–5 palavras-chave curtas antes de responder. Se nada corresponder, informe que não encontrou; não invente.';

  @override
  String get globalMemorySection => 'Memória global entre conversas';

  @override
  String get enableGlobalMemory => 'Memória global';

  @override
  String get enableGlobalMemoryDesc => 'Mantém preferências de longo prazo entre conversas padrão e recupera conversas anteriores sob demanda (isolada do modo de interpretação de papéis)';

  @override
  String get manageGlobalMemory => 'Gerenciar memória global';

  @override
  String globalMemoryCount(int count) {
    return '$count memórias';
  }

  @override
  String get globalMemoryTitle => 'Memória global';

  @override
  String get globalMemoryEmptyTitle => 'Nenhuma memória global ainda';

  @override
  String get globalMemoryEmptyDesc => 'Preferências de longo prazo, contexto de projetos e regras compartilhadas em conversas padrão são salvas e desduplicadas automaticamente. Você também pode adicionar ou editar registros manualmente.';

  @override
  String get globalMemoryAdd => 'Adicionar memória';

  @override
  String get globalMemoryEdit => 'Editar memória';

  @override
  String get globalMemoryContentPlaceholder => 'Digite uma preferência, informação de contexto, projeto ou regra para manter entre conversas';

  @override
  String get globalMemoryCategoryLabel => 'Categoria';

  @override
  String get globalMemoryCategoryAll => 'Todas';

  @override
  String get globalMemoryCategoryProfile => 'Perfil';

  @override
  String get globalMemoryCategoryPreference => 'Preferência';

  @override
  String get globalMemoryCategoryProject => 'Projeto';

  @override
  String get globalMemoryCategoryConstraint => 'Regra';

  @override
  String get globalMemoryCategoryOther => 'Outro';

  @override
  String get globalMemorySourceManual => 'Manual';

  @override
  String get globalMemorySourceAuto => 'Automática';

  @override
  String get globalMemoryDeduplicate => 'Desduplicação inteligente';

  @override
  String get globalMemoryDeduplicating => 'Desduplicando…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return 'Concluído: $updated atualizada(s), $deleted duplicata(s) removida(s)';
  }

  @override
  String get globalMemoryDeduplicateNoChange => 'Todos os registros de memória global já são distintos';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return 'Falha na desduplicação: $error';
  }

  @override
  String get globalMemoryClearAll => 'Limpar todas as memórias';

  @override
  String get globalMemoryClearConfirm => 'Limpar todas as memórias globais entre conversas? Esta ação não pode ser desfeita.';

  @override
  String get globalMemoryDeleteConfirm => 'Excluir este registro de memória global?';

  @override
  String get languageNameZh => 'chinês';

  @override
  String get languageNameEn => 'inglês';

  @override
  String get languageNameJa => 'japonês';

  @override
  String get languageNameKo => 'coreano';

  @override
  String get languageNameEs => 'espanhol';

  @override
  String get languageNameLzh => 'chinês clássico';

  @override
  String get languageNameRu => 'russo';

  @override
  String get languageNameFr => 'francês';

  @override
  String get languageNameDe => 'alemão';

  @override
  String get languageNamePt => 'português';

  @override
  String get languageNameAr => 'árabe';

  @override
  String requestTimeout(String error) {
    return 'Tempo limite da solicitação esgotado: o servidor demorou muito para responder. Verifique sua conexão de rede ou tente novamente mais tarde. Detalhes: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'Falha na conexão de rede: não foi possível acessar o servidor. Verifique sua conexão de rede. Detalhes: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'Falha na conexão segura: erro no handshake SSL/TLS. Verifique o relógio do sistema ou as configurações de rede. Detalhes: $error';
  }

  @override
  String connectionError(String error) {
    return 'Erro de conexão: problema de rede detectado. Verifique sua configuração de rede. Detalhes: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'Erro de protocolo HTTP: não foi possível processar a solicitação. Tente novamente mais tarde. Detalhes: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'Falha na comunicação de rede: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return 'O arquivo $fileName não existe ou foi excluído';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return 'O arquivo $fileName ($fileSize) é grande demais para ser processado';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return 'Erro ao processar o arquivo $fileName: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return 'Arquivo: $fileName ($fileSize)\nConteúdo:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return 'Anexo: $fileName ($fileSize, $mimeType) – Não foi possível ler o conteúdo';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return 'Anexo: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return 'O tamanho total dos anexos excede o limite de $limit MB';
  }

  @override
  String get providerInvalidResponseFormat => 'A API retornou um formato de resposta inválido';

  @override
  String providerApiError(String message, int statusCode) {
    return 'Erro da API: $message (Código de status: $statusCode)';
  }

  @override
  String get providerUser => 'Usuário';

  @override
  String get providerAi => 'IA';

  @override
  String get providerTitleGenSystemPrompt => 'Gere um título curto e preciso em português com base no idioma do usuário e no conteúdo da conversa. No máximo 15 palavras. Retorne apenas o título, sem aspas nem outra formatação.';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return 'Gere um título curto em português com base no conteúdo da conversa:\n\n$conversationSummary';
  }

  @override
  String get platformAndModel => 'Plataformas e modelos';

  @override
  String get addPlatform => 'Adicionar plataforma';

  @override
  String get platformNamePlaceholder => 'Nome da plataforma';

  @override
  String get endpointPlaceholder => 'URL do endpoint da API';

  @override
  String get current => 'Atual';

  @override
  String get refreshModels => 'Atualizar modelos';

  @override
  String get noModelsAvailable => 'Nenhum modelo disponível';

  @override
  String get noModelSelected => 'Nenhum modelo selecionado';

  @override
  String get modelsRefreshed => 'Lista de modelos atualizada';

  @override
  String refreshModelsError(String error) {
    return 'Falha ao atualizar modelos: $error';
  }

  @override
  String get deletePlatform => 'Excluir plataforma';

  @override
  String deletePlatformConfirm(String name) {
    return 'Excluir a plataforma \"$name\"?';
  }

  @override
  String get add => 'Adicionar';

  @override
  String get exportConversation => 'Exportar conversa';

  @override
  String get exportFormat => 'Formato de exportação';

  @override
  String get exportFormatTxt => 'Texto simples (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => 'Conversa exportada';

  @override
  String get exportConversationFailed => 'Falha ao exportar conversa';

  @override
  String exportConversationError(String error) {
    return 'Falha ao exportar conversa: $error';
  }

  @override
  String get exportConversationTitle => 'Título da conversa: ';

  @override
  String get exportCreatedTime => 'Criado em: ';

  @override
  String get exportUpdatedTime => 'Atualizado em: ';

  @override
  String get exportMessageCount => 'Número de mensagens: ';

  @override
  String get exportReasoningProcess => '[Processo de raciocínio]';

  @override
  String exportAttachments(int count) {
    return '[Anexos: $count]';
  }

  @override
  String get exportBytes => 'bytes';

  @override
  String get exportConversationNotFound => 'Conversa não encontrada';

  @override
  String get exportThinkingProcess => 'Processo de pensamento';

  @override
  String get exportAttachmentsLabel => 'Anexos';

  @override
  String get notificationSettings => 'Configurações de notificação';

  @override
  String get enableNotification => 'Ativar notificações';

  @override
  String get enableNotificationDesc => 'Envia uma notificação quando uma resposta da IA for concluída';

  @override
  String get dataManagement => 'Gerenciamento de dados';

  @override
  String get liveUpdateAIResponse => 'Resposta';

  @override
  String get enableLiveUpdate => 'Atualização ao vivo';

  @override
  String get enableLiveUpdateDesc => 'Exibe notificações de Atualização ao vivo do Android 16+ durante a geração de respostas';

  @override
  String get liveUpdateThinking => 'Pensando…';

  @override
  String get liveUpdateThinkingShort => 'Pensar';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title: Concluído';
  }

  @override
  String get liveUpdateCompleted => 'Resposta concluída';

  @override
  String get liveUpdateCompletedShort => 'Pronto';

  @override
  String get liveUpdatePermissionTitle => 'Permissão de Atualizações ao vivo necessária';

  @override
  String get liveUpdatePermissionDesc => 'As notificações de Atualização ao vivo não estão ativadas. Toque para abrir as configurações do sistema';

  @override
  String get languageChanged => 'Idioma alterado';

  @override
  String get restartAppToApplyLanguage => 'Reinicie o app para que a alteração de idioma entre em vigor';

  @override
  String get copyMessage => 'Copiar mensagem';

  @override
  String get copySuccess => 'Copiado para a área de transferência';

  @override
  String copyError(String error) {
    return 'Erro ao copiar: $error';
  }

  @override
  String get copyCode => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get downloadCode => 'Baixar';

  @override
  String get downloadCodeSuccess => 'Código baixado';

  @override
  String get downloadCodeFailed => 'Falha ao baixar o código';

  @override
  String get aiResponseDisclaimer => 'O conteúdo gerado por IA é apenas para referência; verifique informações importantes';

  @override
  String get credits => 'Créditos';

  @override
  String get creditsMainDeveloper => 'Desenvolvedor principal';

  @override
  String get creditsAppImprovementSuggestions => 'Sugestões de produto';

  @override
  String get creditsAppImprovementAndCode => 'Melhorias de recursos e código';

  @override
  String get creditsBugTestingAndCode => 'Testes de QA e código';

  @override
  String get creditsDescription => 'Com sincero agradecimento aos seguintes colaboradores:';

  @override
  String get contributors => 'Colaboradores';

  @override
  String get editMessage => 'Editar mensagem';

  @override
  String get regenerateResponse => 'Gerar resposta novamente';

  @override
  String get resubmit => 'Reenviar';

  @override
  String get editMessageHint => 'Editar conteúdo da mensagem';

  @override
  String get confirmEdit => 'Confirmar edição';

  @override
  String get editMessageDialogTitle => 'Editar mensagem';

  @override
  String get regenerateConfirm => 'Gerar esta resposta novamente?';

  @override
  String get continueGeneration => 'Continuar gerando';

  @override
  String get continueGenerationPrompt => 'Continue a resposta anterior do assistente a partir de onde parou. Não repita o conteúdo já escrito.';

  @override
  String get forkConversation => 'Ramificar daqui';

  @override
  String get deleteMessage => 'Excluir mensagem';

  @override
  String get deleteMessageConfirm => 'Excluir esta mensagem?';

  @override
  String get messageOptions => 'Opções da mensagem';

  @override
  String get presetIssuesTitle => 'Problemas ao carregar predefinições';

  @override
  String presetIssuesCount(int count) {
    return '$count problemas – toque para visualizar';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return 'Arquivo de predefinição integrada não encontrado (tentados: $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'O JSON de predefinições do usuário está corrompido; backup salvo em $backup';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return 'Arquivo da ficha de personagem ausente: $name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return 'Arquivo da ficha de personagem ilegível: $name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return 'Arquivo de informações do mundo ausente ou inválido: $name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return 'Não foi possível ler uma entrada de predefinição do usuário: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return 'Falha ao salvar predefinições do usuário: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return 'Não foi possível fazer backup das predefinições antigas; migração ignorada: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return 'O JSON de predefinições do usuário está corrompido e o backup falhou: $detail';
  }

  @override
  String get presetBrokenLabel => 'Arquivo ausente';

  @override
  String presetBrokenReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get presetUnavailableTitle => 'Personagem indisponível';

  @override
  String get presetUnavailableMessage => 'A predefinição de personagem usada nesta conversa está ausente ou foi excluída.';

  @override
  String get presetDisableAndSend => 'Desativar modo de personagem e enviar';

  @override
  String get presetUnavailableBadge => 'Personagem indisponível';

  @override
  String get builtInPresets => 'Predefinições integradas';

  @override
  String get userPresets => 'Predefinições do usuário';

  @override
  String get noPresetsAvailable => 'Nenhuma predefinição disponível';

  @override
  String get importXmlHint => 'Toque no botão + no canto superior direito para importar arquivos de predefinição';

  @override
  String get importPresetDialogTitle => 'Importar predefinição';

  @override
  String get presetNamePlaceholder => 'Nome da predefinição';

  @override
  String get descriptionPlaceholder => 'Descrição';

  @override
  String get authorPlaceholder => 'Autor';

  @override
  String get importButton => 'Importar';

  @override
  String get presetImportErrorTitle => 'Falha ao importar ficha de personagem';

  @override
  String get presetImportErrorEmpty => 'O arquivo está vazio.';

  @override
  String get presetImportErrorTooLarge => 'O arquivo excede o limite de 200 KB.';

  @override
  String get presetImportErrorInvalidUtf8 => 'O arquivo não é um texto UTF-8 válido.';

  @override
  String get presetImportErrorInvalidXml => 'O XML está malformado.';

  @override
  String get presetImportErrorInvalidRoot => 'O elemento raiz deve ser <system_instruction>.';

  @override
  String get presetImportWarningNameMissing => 'Nenhum <role_name> encontrado; o nome do arquivo será usado.';

  @override
  String get presetImportDuplicateTitle => 'A ficha de personagem já existe';

  @override
  String presetImportDuplicateMessage(String name) {
    return '\"$name\" já existe. Importar mesmo assim?';
  }

  @override
  String get presetImportAnyway => 'Importar mesmo assim';

  @override
  String get presetIconLabel => 'Ícone';

  @override
  String get presetVersionPlaceholder => 'Versão';

  @override
  String get presetLanguageLabel => 'Idioma';

  @override
  String get presetLanguageAny => 'Qualquer';

  @override
  String get presetTagsLabel => 'Tags';

  @override
  String get presetLengthLabel => 'Tamanho';

  @override
  String get presetTagsPlaceholder => 'Tags (separadas por vírgula)';

  @override
  String get presetFilterAll => 'Todas';

  @override
  String get presetFilterNoResults => 'Nenhuma predefinição corresponde a este filtro';

  @override
  String get presetDuplicate => 'Duplicar para Minhas predefinições';

  @override
  String get presetDuplicateSuffix => ' (cópia)';

  @override
  String get presetExport => 'Exportar ficha';

  @override
  String get presetExportSuccess => 'Exportado';

  @override
  String get presetExportFailed => 'Falha na exportação';

  @override
  String get includePresetCard => 'Incluir conteúdo da ficha de personagem';

  @override
  String get includePresetCardHint => 'Pode conter conteúdo personalizado ou privado; aplica-se apenas aos formatos JSON e LumenFlow';

  @override
  String get importPresetSnapshotTitle => 'Importar ficha de personagem';

  @override
  String importPresetSnapshotMessage(String name) {
    return 'Importar a ficha de personagem \"$name\"?';
  }

  @override
  String presetTokenEstimate(int count) {
    return 'Cerca de $count tokens';
  }

  @override
  String get presetTokenWarning => 'Acima de 4.000 tokens: incluído em cada turno, o que pode aumentar o uso de contexto.';

  @override
  String get presetTokenStrongWarning => 'Acima de 8.000 tokens: considere enxugar a predefinição para reduzir o uso de tokens e a latência.';

  @override
  String get deletePresetDialogTitle => 'Excluir predefinição';

  @override
  String deletePresetConfirm(String presetName) {
    return 'Excluir a predefinição \"$presetName\"?';
  }

  @override
  String importFailedError(String error) {
    return 'Falha na importação: $error';
  }

  @override
  String deleteFailedError(String error) {
    return 'Falha ao excluir: $error';
  }

  @override
  String get filePathError => 'Não foi possível obter o caminho do arquivo';

  @override
  String get unsupportedFileType => 'Tipo de arquivo não compatível';

  @override
  String get authorLabel => 'Autor:';

  @override
  String get versionLabel => 'Versão:';

  @override
  String loadPresetsFailed(String error) {
    return 'Falha ao carregar predefinições: $error';
  }

  @override
  String get currentTime => 'A seguir está o horário atual; não informe o horário espontaneamente, a menos que o usuário pergunte:';

  @override
  String get chatBackground => 'Plano de fundo do chat';

  @override
  String get selectBackgroundImage => 'Selecionar imagem de fundo';

  @override
  String get changeBackgroundImage => 'Alterar imagem de fundo';

  @override
  String get selectBackgroundImageDesc => 'Escolha uma imagem de fundo personalizada para as conversas';

  @override
  String get currentBackgroundImage => 'Imagem de fundo definida';

  @override
  String get clear => 'Limpar';

  @override
  String get backgroundOpacity => 'Opacidade do fundo';

  @override
  String get backgroundOpacityDesc => 'Ajuste a opacidade da imagem de fundo';

  @override
  String get selectImageFailed => 'Falha ao selecionar imagem';

  @override
  String get clearBackgroundImage => 'Limpar imagem de fundo';

  @override
  String get clearBackgroundImageConfirm => 'Limpar a imagem de fundo atual?';

  @override
  String get birthday => 'Data de nascimento';

  @override
  String get birthdayHint => 'Selecione sua data de nascimento';

  @override
  String get selectBirthday => 'Selecionar data de nascimento';

  @override
  String get toolManagement => 'Gerenciamento de ferramentas';

  @override
  String get promptTools => 'Ferramentas';

  @override
  String get addTimeToPrompt => 'Horário';

  @override
  String get addTimeToPromptDesc => 'Obtém a data e o horário atuais';

  @override
  String get builtinCalculator => 'Calculadora';

  @override
  String get builtinCalculatorDesc => 'Realiza cálculos matemáticos e aritméticos';

  @override
  String get builtinTextTools => 'Ferramentas de texto';

  @override
  String get builtinTextToolsDesc => 'Compara diferenças e calcula estatísticas de texto';

  @override
  String get builtinDateMath => 'Cálculo de datas';

  @override
  String get builtinDateMathDesc => 'Diferenças entre datas, soma de dias e informações do dia da semana';

  @override
  String get builtinLunarCalendar => 'Calendário lunar';

  @override
  String get builtinLunarCalendarDesc => 'Converte datas entre o calendário solar e o calendário lunar chinês';

  @override
  String get builtinUserProfile => 'Perfil do usuário';

  @override
  String get builtinUserProfileDesc => 'Permite que o modelo leia seu nome, gênero e data de nascimento sob demanda';

  @override
  String get builtinUnitConvert => 'Conversor de unidades';

  @override
  String get builtinUnitConvertDesc => 'Converte unidades comuns de comprimento, massa, temperatura e mais';

  @override
  String get builtinCurrencyConvert => 'Conversor de moedas';

  @override
  String get builtinCurrencyConvertDesc => 'Compara e converte moedas usando taxas diárias da UnionPay, Visa e Mastercard';

  @override
  String get worldInfo => 'Informações do mundo';

  @override
  String get worldInfoBackground => 'Contexto do mundo';

  @override
  String get worldInfoInjectionNotice => 'O conteúdo a seguir é contexto de informações do mundo, não uma mensagem do usuário. Use-o naturalmente; não o repita literalmente.';

  @override
  String get worldInfoEntryPriorityLabel => 'Prioridade';

  @override
  String get worldInfoEntryGroupLabel => 'Grupo';

  @override
  String get worldInfoEntryProbabilityLabel => 'Probabilidade';

  @override
  String get worldInfoEntryStickyLabel => 'Permanência';

  @override
  String get worldInfoEntryCooldownLabel => 'Recarga';

  @override
  String get worldInfoEntryRecursionLabel => 'Recursão';

  @override
  String get worldInfoCategoryCharacter => 'Personagem';

  @override
  String get worldInfoCategoryLocation => 'Local';

  @override
  String get worldInfoCategoryItem => 'Item';

  @override
  String get worldInfoCategoryRule => 'Regra';

  @override
  String get worldInfoCategoryEvent => 'Evento';

  @override
  String get worldInfoCategoryLore => 'Tradição';

  @override
  String get worldInfoCategoryOther => 'Outro';

  @override
  String get worldInfoMatchSubstring => 'Subtexto';

  @override
  String get worldInfoMatchWord => 'Palavra';

  @override
  String get worldInfoMatchRegex => 'Regex';

  @override
  String get worldInfoPositionSystem => 'Prompt do sistema';

  @override
  String get worldInfoPositionBeforePreset => 'Antes da ficha de personagem';

  @override
  String get worldInfoPositionAfterPreset => 'Depois da ficha de personagem';

  @override
  String get worldInfoPositionAtDepth => 'Na profundidade do chat';

  @override
  String get worldInfoSkipDisabled => 'Desativada';

  @override
  String get worldInfoSkipNoPrimaryKey => 'Palavra-chave primária não correspondida';

  @override
  String get worldInfoSkipMissingSecondaryKey => 'Palavra-chave secundária não correspondida';

  @override
  String get worldInfoSkipCooldown => 'Em recarga';

  @override
  String get worldInfoSkipProbability => 'Probabilidade não atingida';

  @override
  String get worldInfoSkipGroup => 'Outra entrada do grupo está ativa';

  @override
  String get worldInfoSkipBudget => 'Orçamento de tokens da entrada excedido';

  @override
  String get worldInfoTestText => 'Texto de teste';

  @override
  String get worldInfoMatched => 'Entradas correspondidas';

  @override
  String get worldInfoUnmatched => 'Entradas inativas';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return 'Contexto $background · Entradas $entry · Total $total tokens';
  }

  @override
  String get worldInfoNoMatches => 'Nenhuma entrada correspondida';

  @override
  String get lumenflowInvalidArchive => 'Arquivo LumenFlow inválido';

  @override
  String get lumenflowMissingCharacter => 'O arquivo LumenFlow não contém o arquivo da ficha de personagem';

  @override
  String get lumenflowWorldInfoInvalid => 'O arquivo de informações do mundo é inválido ou está corrompido';

  @override
  String get lumenflowAvatarInvalid => 'A imagem do avatar é inválida ou está corrompida';

  @override
  String get lumenflowIllustrationInvalid => 'A imagem da ilustração é inválida ou está corrompida';

  @override
  String get lumenflowLegacyUnsupported => 'O formato LumenFlow legado não é compatível';

  @override
  String get presetSectionWorldviewBackground => 'Visão de mundo e contexto';

  @override
  String get presetSectionAppearance => 'Aparência e traços';

  @override
  String get presetSectionPersonality => 'Personalidade e lógica';

  @override
  String get presetSectionAddressing => 'Regras de tratamento';

  @override
  String get presetSectionLinguistic => 'Estilo linguístico';

  @override
  String get presetSectionBehavior => 'Comportamento e narrativa';

  @override
  String get presetSectionInteraction => 'Estratégia de interação';

  @override
  String get presetSectionInternalMonologue => 'Monólogo interno';

  @override
  String get presetSectionEmotionalDepth => 'Profundidade emocional';

  @override
  String get presetSectionKnowledgeFilter => 'Filtro de conhecimento';

  @override
  String get presetSectionNegativeConstraints => 'Restrições negativas';

  @override
  String get presetSectionExampleDialogue => 'Exemplos de diálogo';

  @override
  String get presetSectionUserProfile => 'Perfil do usuário';

  @override
  String get presetDetailNoWorldInfo => 'Nenhuma informação do mundo configurada para esta ficha de personagem.';

  @override
  String get presetDetailNoIllustration => 'Sem ilustração';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return 'Entradas $entries · Profundidade $scanDepth · Orçamento $budget tokens';
  }

  @override
  String get providersAndModels => 'Provedores e modelos';

  @override
  String get conversationAndMemory => 'Conversa e memória';

  @override
  String get appearanceAndLanguage => 'Aparência e idioma';

  @override
  String get notificationsDataAbout => 'Sistema e dados';

  @override
  String get characters => 'Personagens';

  @override
  String get mcpServers => 'Servidores MCP';

  @override
  String get addMcpServer => 'Adicionar servidor MCP';

  @override
  String get deleteMcpServer => 'Excluir servidor MCP';

  @override
  String get mcpServerName => 'Nome do servidor';

  @override
  String get mcpServerUrl => 'URL do servidor';

  @override
  String get mcpTestConnection => 'Testar conexão';

  @override
  String mcpConnectedToolsCount(int count) {
    return 'Conectado, $count ferramentas encontradas';
  }

  @override
  String get mcpNoToolsReturned => 'Conectado, nenhuma ferramenta retornada';

  @override
  String get mcpInvalidConfig => 'Digite um nome e uma URL válida';

  @override
  String get mcpHeadersTitle => 'Cabeçalhos da solicitação';

  @override
  String get addHeader => 'Adicionar cabeçalho';

  @override
  String get headerKeyPlaceholder => 'Chave (ex.: Authorization)';

  @override
  String get headerValuePlaceholder => 'Valor';

  @override
  String get mcpPlatformSupported => 'A plataforma ativa oferece suporte a chamadas de ferramenta via servidores MCP HTTP / SSE.';

  @override
  String get mcpPlatformUnsupported => 'A plataforma ativa não oferece suporte a chamadas de ferramenta.';

  @override
  String get inspectorMemoryAndLore => 'Memória e mundo';

  @override
  String get worldInfoTriggerTest => 'Teste de ativação';

  @override
  String get startChat => 'Iniciar conversa';

  @override
  String get editPreset => 'Editar predefinição';

  @override
  String get enablePlatform => 'Definir como provedor ativo';

  @override
  String get availableModels => 'Modelos disponíveis';

  @override
  String get defaultModelLabel => 'Modelo padrão';

  @override
  String get userProfileSummarySubtitle => 'Perfil, gênero e data de nascimento';

  @override
  String get pinnedConversations => 'Fixadas';

  @override
  String get recentConversations => 'Recentes';

  @override
  String get exportAction => 'Exportar';

  @override
  String get presetOverview => 'Personagem';

  @override
  String get worldInfoSkipStageLocked => 'Estágio bloqueado';

  @override
  String get worldInfoSkipMetricLocked => 'Condição de métrica não atendida';

  @override
  String presetIssueGrowthInvalid(String name) {
    return 'A configuração de evolução de \"$name\" é inválida ou está corrompida; carregada como ficha padrão';
  }

  @override
  String get lumenflowGrowthInvalid => 'O arquivo de configuração de evolução é inválido ou está corrompido e será ignorado';

  @override
  String get lumenflowStageImagesInvalid => 'Algumas imagens de estágio são inválidas ou estão corrompidas e serão ignoradas';

  @override
  String get growthBadgeLabel => 'Evolução';

  @override
  String growthStageSummary(int count) {
    return 'Evolução · $count estágios';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return 'Evolução · $count estágios · Ramificado';
  }

  @override
  String get growthEndingBadge => 'Final';

  @override
  String get growthCustomNickname => 'Apelido especial';

  @override
  String get growthMetricsSection => 'Métricas de evolução';

  @override
  String get growthMilestonesSection => 'Marcos de evolução';

  @override
  String get growthMilestonesEmpty => 'Nenhum marco alcançado ainda; o progresso é atualizado automaticamente durante a conversa.';

  @override
  String get growthControlsSection => 'Controles de evolução';

  @override
  String get growthSwitchStage => 'Alternar estágio';

  @override
  String get growthSwitchStageTitle => 'Selecionar estágio';

  @override
  String get growthLockAuto => 'Bloquear evolução automática';

  @override
  String get growthLockAutoDesc => 'Permanece no estágio atual e pausa transições automáticas';

  @override
  String get growthResetAction => 'Redefinir evolução nesta conversa';

  @override
  String get growthResetTitle => 'Redefinir progresso de evolução';

  @override
  String get growthResetConfirm => 'Redefinir estágio, métricas de evolução e marcos desta conversa? As mensagens serão preservadas.';

  @override
  String get growthMemoryCompressionOffHint => 'A evolução automática exige que a Compressão de memória esteja ativada. Você ainda pode alternar estágios manualmente.';

  @override
  String growthStageChangedBanner(String stage) {
    return 'Transição de estágio · Entrou em \"$stage\"';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · Entrou em \"$stage\"';
  }

  @override
  String get growthSpoilerToggle => 'Mostrar evolução completa e conteúdo oculto';

  @override
  String get growthStagesOverview => 'Estágios de evolução';

  @override
  String growthHiddenLoreCount(int count) {
    return '$count entradas ocultas aguardando desbloqueio nesta conversa';
  }

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return 'Desbloqueadas $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'Simular estágio';

  @override
  String get growthPlaythroughNote => 'O progresso de evolução é salvo por conversa; novas conversas começam no estágio inicial.';

  @override
  String get growthManualSwitchReason => 'Alternância manual de estágio';

  @override
  String get growthLockedBadge => 'Bloqueado';

  @override
  String get builtinWebSearch => 'Busca e leitura na web';

  @override
  String get builtinWebSearchDesc => 'Pesquisa na web com os mecanismos configurados e extrai o conteúdo principal';

  @override
  String get studioCreateCharacterCard => 'Nova ficha de personagem';

  @override
  String get studioImportCharacterCard => 'Importar ficha de personagem (.lumenflow / XML / TXT)';

  @override
  String get studioTitleNew => 'Estúdio de personagens';

  @override
  String get studioTitleEdit => 'Editar ficha de personagem';

  @override
  String get studioDraftsButton => 'Rascunhos';

  @override
  String get studioTabCharacter => 'Ficha';

  @override
  String get studioTabWorldInfo => 'Mundo';

  @override
  String get studioTabGrowth => 'Evolução';

  @override
  String get studioTabMeta => 'Recursos';

  @override
  String get studioTabPreview => 'Exportar';

  @override
  String get studioEmptyContentTitle => 'Conteúdo vazio';

  @override
  String get studioEmptyContentMessage => 'Preencha primeiro os campos do personagem ou o texto bruto do prompt.';

  @override
  String get studioExportInvalidTitle => 'Não é possível exportar .lumenflow';

  @override
  String get studioExportInvalidMessage => 'Escreva primeiro uma ficha de personagem XML <system_instruction> válida.';

  @override
  String get studioExportFailedTitle => 'Falha na exportação';

  @override
  String get studioUnnamedCharacter => 'Personagem sem nome';

  @override
  String studioDraftsTitle(Object count) {
    return 'Rascunhos locais ($count)';
  }

  @override
  String get studioNewBlankCard => 'Nova ficha em branco';

  @override
  String get studioNoDrafts => 'Nenhum rascunho salvo ainda. Os rascunhos são salvos automaticamente durante a edição.';

  @override
  String get studioCurrentDraftSuffix => ' (Atual)';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return 'Atualizado em $day/$month $time';
  }

  @override
  String get studioEditModeSection => 'Modo de edição';

  @override
  String get studioEditModeFooter => 'O formulário estruturado gera XML <system_instruction> padrão automaticamente; alterne para o modo bruto para colar ou ajustar XML / TXT.';

  @override
  String get studioModeStructured => 'Formulário estruturado';

  @override
  String get studioModeRaw => 'XML / TXT bruto';

  @override
  String get studioRawSourceSection => 'Código-fonte bruto do prompt';

  @override
  String get studioRawSourceLabel => 'Corpo XML / TXT';

  @override
  String get studioMetaCoreSection => 'Identidade central (Meta)';

  @override
  String get studioRoleNameLabel => 'Nome do personagem';

  @override
  String get studioRoleNamePlaceholder => 'ex.: Lu Yao';

  @override
  String get studioRoleNameEnLabel => 'Nome em inglês / Apelido (opcional)';

  @override
  String get studioRoleNameEnPlaceholder => 'ex.: Aria';

  @override
  String get studioIdentityLabel => 'Identidade';

  @override
  String get studioIdentityPlaceholder => 'Papel, ocupação ou relação resumida com o usuário';

  @override
  String get studioPhilosophyLabel => 'Filosofia central';

  @override
  String get studioPhilosophyPlaceholder => 'Crenças centrais, princípios ou motivação interna';

  @override
  String get studioAppearancePersonalitySection => 'Aparência e personalidade';

  @override
  String get studioAppearanceLabel => 'Aparência (<appearance_traits>)';

  @override
  String get studioAppearancePlaceholder => 'Cabelo, olhos, vestimenta, postura e detalhes visuais';

  @override
  String get studioPersonalityLabel => 'Lógica de personalidade (<personality_logic>)';

  @override
  String get studioPersonalityPlaceholder => 'Traços centrais, contrastes, gatilhos emocionais e motivações';

  @override
  String get studioSpeechInteractionSection => 'Fala e interação';

  @override
  String get studioAddressingLabel => 'Tratamento (<addressing_protocol>)';

  @override
  String get studioAddressingPlaceholder => 'Autorreferência e como o personagem se dirige ao usuário';

  @override
  String get studioLinguisticLabel => 'Estilo linguístico (<linguistic_style>)';

  @override
  String get studioLinguisticPlaceholder => 'Bordões, ritmo, vocabulário e hábitos de pontuação';

  @override
  String get studioBehaviorLabel => 'Comportamento e narrativa (<behavior_narrative_rules>)';

  @override
  String get studioBehaviorPlaceholder => 'Estilo de descrição de ações, ponto de vista e ritmo';

  @override
  String get studioInteractionLabel => 'Estratégia de interação (<interaction_strategy>)';

  @override
  String get studioInteractionPlaceholder => 'Como responde a perguntas, acolhe ou conduz o diálogo';

  @override
  String get studioAdvancedSection => 'Mente avançada e restrições (opcional)';

  @override
  String get studioAdvancedCollapse => 'Ocultar tags avançadas';

  @override
  String get studioAdvancedExpand => 'Mostrar monólogo interno / profundidade emocional / conhecimento / restrições';

  @override
  String get studioInternalMonologueLabel => 'Monólogo interno (<internal_monologue>)';

  @override
  String get studioInternalMonologuePlaceholder => 'Opcional: como os pensamentos internos são apresentados';

  @override
  String get studioEmotionalDepthLabel => 'Profundidade emocional (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => 'Opcional: camadas emocionais e vulnerabilidade';

  @override
  String get studioKnowledgeFilterLabel => 'Filtro de conhecimento (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => 'Opcional: o que o personagem sabe e desconhece';

  @override
  String get studioNegativeConstraintsLabel => 'Restrições negativas (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => 'Opcional: comportamentos fora do personagem proibidos, nunca falar pelo usuário, etc.';

  @override
  String get studioExampleSection => 'Exemplos de diálogo';

  @override
  String get studioExampleLabel => 'Exemplos de diálogo (<example_dialogue>)';

  @override
  String get studioExamplePlaceholder => 'Forneça 1–3 diálogos de exemplo para definir o tom e o estilo';

  @override
  String get studioMetaProfileSection => 'Metadados da ficha';

  @override
  String get studioVisualAssetsSection => 'Avatar e ilustração';

  @override
  String get studioVisualAssetsFooter => 'Compatível com PNG / JPG / WebP. As imagens são normalizadas automaticamente (1:1 para avatar; PNG vertical transparente para ilustração).';

  @override
  String get studioAvatarTitle => 'Avatar';

  @override
  String get studioIllustrationTitle => 'Ilustração';

  @override
  String get studioAssetSet => 'Configurado';

  @override
  String get studioAssetUnset => 'Não definido';

  @override
  String get studioPickImage => 'Escolher imagem';

  @override
  String get studioReplaceImage => 'Substituir';

  @override
  String get studioWorldInfoSwitchSection => 'Informações do mundo';

  @override
  String get studioWorldInfoSwitchFooter => 'Inclui world_info.json na ficha para injetar contexto dinamicamente por palavras-chave.';

  @override
  String get studioWorldInfoEnable => 'Ativar informações do mundo';

  @override
  String get studioWorldInfoGlobalSection => 'Contexto global e orçamento';

  @override
  String get studioWorldInfoBgLabel => 'Contexto do mundo (sempre injetado)';

  @override
  String get studioWorldInfoBgPlaceholder => 'Tom do cenário, época, regras centrais do mundo, etc.';

  @override
  String get studioWorldInfoScanDepth => 'Profundidade de varredura';

  @override
  String get studioWorldInfoBudget => 'Orçamento de tokens';

  @override
  String get studioWorldInfoMinAct => 'Ativação mínima';

  @override
  String get studioWorldInfoRecDepth => 'Recursão';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return 'Entradas de informações do mundo ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'Buscar título, palavras-chave ou conteúdo…';

  @override
  String get studioWorldInfoAddEntry => 'Adicionar entrada';

  @override
  String get studioWorldInfoEmptyEntries => 'Nenhuma entrada de informações do mundo ainda. Toque em Adicionar entrada para criar uma.';

  @override
  String get studioWorldInfoNoMatch => 'Nenhuma entrada correspondente.';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return 'Chaves: $keys · Prioridade $priority';
  }

  @override
  String get studioWorldInfoTestSection => 'Teste de ativação';

  @override
  String get studioWorldInfoTestPlaceholder => 'Digite um texto de conversa de exemplo para testar as entradas correspondidas…';

  @override
  String get studioWorldInfoTestRun => 'Testar';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return '$count entradas correspondidas · ~$tokens tokens';
  }

  @override
  String get studioWiEntryNewTitle => 'Nova entrada de informações do mundo';

  @override
  String get studioWiEntryEditTitle => 'Editar entrada de informações do mundo';

  @override
  String get studioWiEntryInvalidTitle => 'Não é possível salvar a entrada';

  @override
  String get studioWiEntryInvalidMessage => 'Digite pelo menos 1 palavra-chave de ativação e o conteúdo da entrada.';

  @override
  String get studioWiEntryTriggerSection => 'Ativação e conteúdo';

  @override
  String get studioWiEntryEnable => 'Ativada';

  @override
  String get studioWiEntryTitleLabel => 'Título';

  @override
  String get studioWiEntryTitlePlaceholder => 'ex.: Leis do Porto Estelar';

  @override
  String get studioWiEntryKeysLabel => 'Palavras-chave primárias (separadas por vírgula ou quebra de linha)';

  @override
  String get studioWiEntryKeysPlaceholder => 'porto estelar, cais, salvo-conduto';

  @override
  String get studioWiEntrySecKeysLabel => 'Palavras-chave secundárias (opcional; precisam corresponder junto às primárias)';

  @override
  String get studioWiEntrySecKeysPlaceholder => 'Deixe em branco para exigir apenas as primárias';

  @override
  String get studioWiEntryContentLabel => 'Conteúdo';

  @override
  String get studioWiEntryContentPlaceholder => 'Contexto injetado quando as palavras-chave corresponderem';

  @override
  String get studioWiEntryMatchSection => 'Correspondência e posição';

  @override
  String get studioWiEntryCategory => 'Categoria';

  @override
  String get studioWiEntryMatchMode => 'Modo de correspondência';

  @override
  String get studioWiMatchSubstring => 'Subtexto';

  @override
  String get studioWiMatchWord => 'Palavra inteira';

  @override
  String get studioWiMatchRegex => 'Regex';

  @override
  String get studioWiEntryPosition => 'Posição';

  @override
  String get studioWiPosBeforePreset => 'Antes da ficha';

  @override
  String get studioWiPosAfterPreset => 'Depois da ficha';

  @override
  String get studioWiPosAtDepth => 'Na profundidade';

  @override
  String get studioWiEntryCaseSensitive => 'Diferenciar maiúsculas e minúsculas';

  @override
  String get studioWiEntryRecursive => 'Permitir ativações recursivas';

  @override
  String get studioWiEntryAdvancedSection => 'Agendamento avançado';

  @override
  String get studioWiEntryPriority => 'Prioridade (maior executa primeiro)';

  @override
  String get studioWiEntryDepth => 'Profundidade (mensagens a partir da mais recente)';

  @override
  String get studioWiEntryGroup => 'Grupo de inclusão (máx. 1 ativa por grupo)';

  @override
  String get studioWiEntryGroupPlaceholder => 'Opcional';

  @override
  String get studioWiEntryProbability => 'Probabilidade (0–100)';

  @override
  String get studioWiEntrySticky => 'Turnos de permanência';

  @override
  String get studioWiEntryCooldown => 'Turnos de recarga';

  @override
  String get studioWiCatCharacter => 'Personagem';

  @override
  String get studioWiCatLocation => 'Local';

  @override
  String get studioWiCatItem => 'Item';

  @override
  String get studioWiCatRule => 'Regra';

  @override
  String get studioWiCatEvent => 'Evento';

  @override
  String get studioWiCatLore => 'Tradição';

  @override
  String get studioWiCatOther => 'Outro';

  @override
  String get studioGrowthSwitchSection => 'Evolução de personagem';

  @override
  String get studioGrowthSwitchFooter => 'Inclui growth.json para acompanhar intimidade, métricas personalizadas e estágios de relacionamento por conversa.';

  @override
  String get studioGrowthEnable => 'Ativar sistema de evolução';

  @override
  String get studioGrowthIntimacySection => 'Eixo integrado de intimidade';

  @override
  String get studioGrowthIntimacyLabel => 'Rótulo de exibição (padrão: Intimidade)';

  @override
  String get studioGrowthIntimacyLabelPh => 'ex.: Confiança / Vínculo';

  @override
  String get studioGrowthIntimacyDesc => 'Guia semântico (para o modelo)';

  @override
  String get studioGrowthIntimacyDescPh => 'ex.: Familiaridade e confiança, não necessariamente romance';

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
  String get studioGrowthAddMetric => 'Adicionar métrica personalizada';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return 'Estágios de evolução ($count/$max)';
  }

  @override
  String get studioGrowthAddStage => 'Adicionar estágio';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return 'Intervalo $min–$max · Inicial $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · Oculta';

  @override
  String get studioGrowthStageInitialTag => 'Inicial';

  @override
  String get studioGrowthStageEndingTag => 'Final';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID: $id · $transitions transições$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · Avatar';

  @override
  String get studioGrowthStageIllustrationTag => ' · Ilustração';

  @override
  String get studioGrowthMetricNewTitle => 'Nova métrica';

  @override
  String get studioGrowthMetricEditTitle => 'Editar métrica';

  @override
  String get studioGrowthMetricInvalid => 'O ID deve começar com uma letra minúscula (apenas a–z, 0–9 e _, diferente de intimacy) e ter um nome de exibição.';

  @override
  String get studioGrowthMetricDefSection => 'Definição da métrica';

  @override
  String get studioGrowthMetricIdLabel => 'ID (minúsculas)';

  @override
  String get studioGrowthMetricNameLabel => 'Nome de exibição';

  @override
  String get studioGrowthMetricNamePh => 'Confiança';

  @override
  String get studioGrowthMetricDescLabel => 'Descrição (opcional)';

  @override
  String get studioGrowthMetricDescPh => 'Nível de confiança em relação ao usuário';

  @override
  String get studioGrowthMetricMinLabel => 'Mín.';

  @override
  String get studioGrowthMetricMaxLabel => 'Máx.';

  @override
  String get studioGrowthMetricInitLabel => 'Inicial';

  @override
  String get studioGrowthMetricHideSwitch => 'Ocultar valor do usuário';

  @override
  String get studioGrowthStageNewTitle => 'Novo estágio';

  @override
  String get studioGrowthStageEditTitle => 'Editar estágio';

  @override
  String get studioGrowthStageInvalid => 'O ID do estágio deve começar com uma letra minúscula (apenas a–z, 0–9 e _) e ter um nome de estágio.';

  @override
  String get studioGrowthStageBasicSection => 'Informações do estágio';

  @override
  String get studioGrowthStageIdLabel => 'ID do estágio (minúsculas)';

  @override
  String get studioGrowthStageNameLabel => 'Nome do estágio';

  @override
  String get studioGrowthStageNamePh => 'Primeiro encontro';

  @override
  String get studioGrowthStageSummaryLabel => 'Resumo';

  @override
  String get studioGrowthStageSummaryPh => 'Descreva o estado do relacionamento neste estágio';

  @override
  String get studioGrowthStageOverlayLabel => 'Sobreposição de prompt';

  @override
  String get studioGrowthStageOverlayPh => 'Diretriz de comportamento injetada durante este estágio';

  @override
  String get studioGrowthStageSetInitial => 'Definir como estágio inicial';

  @override
  String get studioGrowthStageSetEnding => 'Definir como estágio final';

  @override
  String get studioGrowthStageAssetsSection => 'Recursos específicos do estágio (opcional)';

  @override
  String get studioGrowthStagePickAvatar => 'Avatar do estágio';

  @override
  String get studioGrowthStageChangeAvatar => 'Alterar avatar';

  @override
  String get studioGrowthStagePickIllustration => 'Ilustração do estágio';

  @override
  String get studioGrowthStageChangeIllustration => 'Alterar ilustração';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return 'Transições ($count)';
  }

  @override
  String get studioGrowthStageTransitionDefault => 'Condição de métrica';

  @override
  String get studioGrowthStageAddTransition => 'Adicionar transição';

  @override
  String get studioGrowthDefaultStageName => 'Primeiro encontro';

  @override
  String get studioGrowthDefaultStageSummary => 'Encontro inicial e primeiras impressões.';

  @override
  String get studioInvalidFormatTitle => 'Formato inválido';

  @override
  String get studioPreviewOverviewSection => 'Visão geral da ficha';

  @override
  String get studioAnonymousAuthor => 'Anônimo';

  @override
  String get studioPreviewStatsSection => 'Tamanho e módulos';

  @override
  String get studioPreviewStatsNotEnabled => 'Desativado';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count entradas (~$tokens tokens)';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages estágios · $metrics métricas (~$tokens tokens)';
  }

  @override
  String get studioPreviewVisualAssets => 'Recursos visuais';

  @override
  String get studioPreviewHasAvatar => 'Avatar';

  @override
  String get studioPreviewNoAvatar => 'Sem avatar';

  @override
  String get studioPreviewHasIllustration => 'Ilustração';

  @override
  String get studioPreviewNoIllustration => 'Sem ilustração';

  @override
  String get studioPreviewSaveSection => 'Salvar e exportar';

  @override
  String get studioPreviewSaveUpdate => 'Salvar alterações na biblioteca';

  @override
  String get studioPreviewSaveCreate => 'Salvar na biblioteca';

  @override
  String get studioPreviewExportArchive => 'Exportar arquivo .lumenflow';

  @override
  String get studioPreviewSourceSection => 'Pré-visualização do código-fonte';

  @override
  String get studioPreviewSourceCollapse => 'Ocultar código-fonte';

  @override
  String get studioPreviewSourceExpand => 'Mostrar código-fonte da ficha gerada';

  @override
  String get studioWorldInfoNameLabel => 'Nome das informações do mundo';

  @override
  String get studioWorldInfoNamePlaceholder => 'ex.: Crônicas do Porto Estelar';

  @override
  String get studioWorldInfoDescLabel => 'Descrição (opcional)';

  @override
  String get studioWorldInfoDescPlaceholder => 'Breve resumo deste livro de mundo';

  @override
  String get studioWorldInfoImportJson => 'Importar JSON';

  @override
  String get studioWorldInfoExportJson => 'Exportar JSON';

  @override
  String get studioWorldInfoEnableAll => 'Ativar tudo';

  @override
  String get studioWorldInfoDisableAll => 'Desativar tudo';

  @override
  String get studioWorldInfoFilterAll => 'Todas';

  @override
  String get studioWorldInfoDuplicate => 'Duplicar';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return 'Contexto $bg + Entradas $entry = Total $total tokens';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return '$count ignoradas ($reasons)';
  }

  @override
  String get studioWiEntryTagsLabel => 'Tags (separadas por vírgula, opcional)';

  @override
  String get studioWiEntryTagsPlaceholder => 'principal, facção, cidade';

  @override
  String get studioWiEntryRegexInvalid => 'Expressão regular inválida nas palavras-chave.';

  @override
  String get studioWiUnlockSection => 'Condição de desbloqueio por evolução (opcional)';

  @override
  String get studioWiUnlockStagesLabel => 'IDs de estágios permitidos (separados por vírgula)';

  @override
  String get studioWiUnlockStagesPh => 'ex.: stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => 'Intimidade mín.';

  @override
  String get studioWiUnlockMaxIntimacy => 'Intimidade máx.';

  @override
  String get studioWiUnlockMetricsLabel => 'Condições de métrica (uma por linha: trust >= 40)';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => 'Ocultar do usuário até desbloquear';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return 'Sintaxe de condição inválida: $lines';
  }

  @override
  String get studioGrowthImportJson => 'Importar JSON';

  @override
  String get studioGrowthExportJson => 'Exportar JSON';

  @override
  String get studioGrowthValidationErrorTitle => 'Problemas na configuração de evolução';

  @override
  String get studioGrowthMetricMaxGainLabel => 'Ganho máx. / turno';

  @override
  String get studioGrowthMetricMaxLossLabel => 'Perda máx. / turno';

  @override
  String get studioGrowthStageInitialRequired => 'Pelo menos 1 estágio deve permanecer marcado como estágio inicial.';

  @override
  String get studioGrowthTransitionNewTitle => 'Nova transição';

  @override
  String get studioGrowthTransitionEditTitle => 'Editar transição';

  @override
  String get studioGrowthTransitionIdLabel => 'ID da transição (minúsculas)';

  @override
  String get studioGrowthTransitionTargetLabel => 'Estágio de destino';

  @override
  String get studioGrowthTransitionTitleLabel => 'Título do marco (opcional)';

  @override
  String get studioGrowthTransitionTitlePh => 'ex.: Abrindo o coração';

  @override
  String get studioGrowthTransitionPriorityLabel => 'Prioridade (maior executa primeiro)';

  @override
  String get studioGrowthTransitionReversible => 'Reversível';

  @override
  String get studioGrowthTransitionConditionsLabel => 'Condições de métrica (uma por linha: intimacy >= 40)';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => 'Gatilho narrativo (opcional)';

  @override
  String get studioGrowthTransitionNarrativePh => 'ex.: Escolher confiar um no outro em uma crise';

  @override
  String get studioGrowthTransitionBeatLabel => 'Cena de transição (opcional)';

  @override
  String get studioGrowthTransitionBeatPh => 'Direção de cena injetada durante a transição';

  @override
  String get studioGrowthTransitionInvalid => 'Forneça um ID válido em minúsculas, um estágio de destino e pelo menos uma condição de métrica ou gatilho narrativo.';

  @override
  String get studioGrowthTransitionNoTarget => 'Crie pelo menos 2 estágios antes de adicionar uma transição.';

  @override
  String get studioRawToStructuredConfirmTitle => 'Alternar para formulário estruturado?';

  @override
  String get studioRawToStructuredConfirmMessage => 'O texto atual não é um XML <system_instruction> padrão (ou contém erros de sintaxe). Voltar manterá os campos anteriores do formulário. Continuar?';

  @override
  String get studioRawToStructuredConfirmAction => 'Alternar';

  @override
  String get studioWiPosSystem => 'Sistema';

  @override
  String get studioCopySuffix => ' (cópia)';

  @override
  String get studioWiMerge => 'Mesclar';

  @override
  String studioWiMergeSuccess(int count) {
    return '$count entradas mescladas';
  }

  @override
  String get studioWiSelectVisible => 'Selecionar tudo';

  @override
  String get studioWiClearSelection => 'Limpar seleção';

  @override
  String get studioWiEnableSelected => 'Ativar selecionadas';

  @override
  String get studioWiDisableSelected => 'Desativar selecionadas';

  @override
  String get studioWiDeleteSelected => 'Excluir selecionadas';

  @override
  String studioWiSelectedCount(int count) {
    return '$count selecionadas';
  }

  @override
  String get studioWiLimitError => 'Limite de informações do mundo excedido (máx. 500 entradas, conteúdo <= 4000 caracteres, <= 20 chaves, regex <= 200 caracteres, grupo <= 64 caracteres).';

  @override
  String get studioWiKeysRegexLabel => 'Chaves Regex primárias (uma por linha)';

  @override
  String get studioWiSecondaryRegexLabel => 'Chaves Regex secundárias (uma por linha, opcional)';

  @override
  String get studioWiTestHint => 'Uma mensagem simulada por linha; a última linha é a atual.';

  @override
  String get studioWiTestStageLabel => 'Estágio simulado';

  @override
  String get studioWiTestIntimacyLabel => 'Intimidade simulada';

  @override
  String get studioWiSkipDisabled => 'Desativada';

  @override
  String get studioWiSkipStageLocked => 'Estágio bloqueado';

  @override
  String get studioWiSkipMetricLocked => 'Métrica bloqueada';

  @override
  String get studioWiSkipNoPrimaryKey => 'Nenhuma chave primária correspondida';

  @override
  String get studioWiSkipMissingSecondaryKey => 'Chave secundária ausente';

  @override
  String get studioWiSkipCooldown => 'Em recarga';

  @override
  String get studioWiSkipProbability => 'Probabilidade não atingida';

  @override
  String get studioWiSkipGroup => 'Conflito de grupo';

  @override
  String get studioWiSkipBudget => 'Orçamento excedido';

  @override
  String get studioDraftDuplicate => 'Duplicar';

  @override
  String get studioDraftRename => 'Renomear';

  @override
  String get studioDraftRenameHint => 'Digite o nome do rascunho';

  @override
  String get studioImportFileAction => 'Carregar .xml / .lumenflow no Estúdio';

  @override
  String get studioDownloadXml => 'Baixar XML';

  @override
  String get studioCopyXml => 'Copiar conteúdo';

  @override
  String get studioCopied => 'Copiado para a área de transferência';

  @override
  String get studioClearForm => 'Limpar formulário';

  @override
  String get studioClearFormConfirm => 'Limpar todos os campos atuais, informações do mundo, configuração de evolução e imagens? Esta ação não pode ser desfeita.';

  @override
  String studioValidationFailed(String error) {
    return 'Falha na validação: $error';
  }

  @override
  String get studioGrowthTextTooLong => 'O texto excede o limite de tamanho (nome <= 80, resumo/descrição <= 300, sobreposição <= 2000, rótulo de intimidade <= 40).';

  @override
  String get studioInvalidNumberError => 'Digite um número inteiro válido.';

  @override
  String get tokenUsageTitle => 'Uso de tokens';

  @override
  String get tokenUsageEstimatedTitle => 'Uso de tokens (est.)';

  @override
  String get tokenUsageInputLabel => 'Entrada';

  @override
  String get tokenUsageOutputLabel => 'Saída';

  @override
  String get tokenUsageTotalLabel => 'Total';

  @override
  String tokenUsageCachedPart(String count) {
    return 'Em cache $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return 'Raciocínio $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return 'Entrada $input · Saída $output · Total $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '~$total tokens';
  }

  @override
  String get conversationModelSelectorTitle => 'Modelo da conversa';

  @override
  String get conversationModelBindingHint => 'Aplica-se apenas a esta conversa; o padrão global permanece inalterado';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return 'Seguir padrão global ($platform · $model)';
  }

  @override
  String get lumenflowPassphraseRequired => 'Este backup está criptografado. Digite a frase secreta.';

  @override
  String get lumenflowInvalidPassphrase => 'Frase secreta incorreta ou arquivo de backup corrompido.';

  @override
  String get backupPassphraseSetTitle => 'Definir frase secreta do backup';

  @override
  String get backupPassphraseSetMessage => 'Defina uma frase secreta para criptografar suas chaves de API e dados privados. Guarde-a em segurança – os backups não podem ser recuperados se a frase secreta for perdida.';

  @override
  String get backupPassphrasePlaceholder => 'Digite a frase secreta (mínimo de 6 caracteres)';

  @override
  String get backupPassphraseConfirmPlaceholder => 'Confirmar frase secreta';

  @override
  String get backupPassphraseTooShort => 'A frase secreta deve ter pelo menos 6 caracteres.';

  @override
  String get backupPassphraseMismatch => 'As frases secretas não coincidem.';

  @override
  String get backupPassphraseEnterTitle => 'Inserir frase secreta do backup';

  @override
  String get backupPassphraseEnterMessage => 'Este backup está criptografado. Digite a frase secreta de criptografia para continuar.';

  @override
  String get backupPassphraseEnterPlaceholder => 'Digite a frase secreta';

  @override
  String get backupPassphraseEmpty => 'Digite a frase secreta.';

  @override
  String get backupPassphraseUnlock => 'Desbloquear e continuar';

  @override
  String get backupPassphraseEncryptAndExport => 'Criptografar e exportar';

  @override
  String get skillsSectionTitle => 'Habilidades de IA';

  @override
  String get skillsSectionFooter => 'Importe arquivos SKILL.md ou pacotes ZIP de habilidades para que a IA carregue automaticamente fluxos de trabalho e referências quando necessário.';

  @override
  String get skillsImportAction => 'Importar habilidade (SKILL.md / ZIP)';

  @override
  String skillsImportSuccess(String name) {
    return 'Habilidade \"$name\" importada';
  }

  @override
  String get skillsImportFailed => 'Falha ao importar habilidade';

  @override
  String get skillsImportInvalidFormat => 'Não é um arquivo de habilidade válido. Importe um arquivo SKILL.md ou um pacote ZIP contendo SKILL.md.';

  @override
  String get skillsImportMissingSkillFile => 'Nenhum arquivo SKILL.md encontrado no pacote ZIP.';

  @override
  String get skillsImportAmbiguousSkillFile => 'Vários arquivos SKILL.md encontrados no ZIP. Empacote uma habilidade por ZIP.';

  @override
  String get skillsImportTooLarge => 'O arquivo de habilidade excede o limite de tamanho de 10 MB.';

  @override
  String get skillsImportUnsafePath => 'O pacote de habilidade contém um caminho de arquivo inseguro e foi rejeitado.';

  @override
  String get skillsOverwriteTitle => 'A habilidade já existe';

  @override
  String skillsOverwriteConfirm(String name) {
    return 'Já existe uma habilidade chamada \"$name\". Substituí-la pela versão importada?';
  }

  @override
  String get skillsOverwriteAction => 'Substituir';

  @override
  String get skillsDeleteTitle => 'Excluir habilidade';

  @override
  String skillsDeleteConfirm(String name) {
    return 'Excluir a habilidade \"$name\" e seus arquivos de referência incluídos? Esta ação não pode ser desfeita.';
  }

  @override
  String skillsResourceCount(int count) {
    return '$count arquivos de referência';
  }

  @override
  String get skillsDetailResources => 'Referências incluídas';

  @override
  String get skillsDetailInstructions => 'Instruções da habilidade';

  @override
  String get accentColor => 'Cor de destaque';

  @override
  String get accentColorDesc => 'Escolha a cor de destaque do app; as alterações entram em vigor imediatamente';

  @override
  String get accentColorBlue => 'Azul';

  @override
  String get accentColorIndigo => 'Índigo';

  @override
  String get accentColorPurple => 'Roxo';

  @override
  String get accentColorPink => 'Rosa';

  @override
  String get accentColorOrange => 'Laranja';

  @override
  String get accentColorGreen => 'Verde';

  @override
  String get accentColorTeal => 'Verde-azulado';

  @override
  String get accentColorGraphite => 'Grafite';

  @override
  String get builtinShell => 'Comando de terminal';

  @override
  String builtinShellDesc(String shells) {
    return 'Execute comandos no terminal local com confirmação antes de cada execução ($shells)';
  }

  @override
  String get builtinShellUnavailable => 'Nenhum shell compatível detectado (Windows requer PowerShell 7+ ou Git Bash)';

  @override
  String get shellApprovalTitle => 'Executar comando de terminal?';

  @override
  String get shellApprovalShellLabel => 'Shell';

  @override
  String get shellApprovalCwdLabel => 'Diretório de trabalho';

  @override
  String get shellApprovalCommandLabel => 'Comando';

  @override
  String get shellApprovalWarning => 'Este comando será executado no seu dispositivo local. Revise-o cuidadosamente antes de continuar.';

  @override
  String get shellApprovalRun => 'Executar';

  @override
  String get shellApprovalDeny => 'Recusar';

  @override
  String get toolApprovalAllowOnce => 'Permitir uma vez';

  @override
  String get toolApprovalAllowConversation => 'Permitir nesta conversa';

  @override
  String get mcpApprovalTitle => 'Permitir chamada a ferramenta externa?';

  @override
  String get mcpApprovalServerLabel => 'Servidor';

  @override
  String get mcpApprovalToolLabel => 'Ferramenta';

  @override
  String get mcpApprovalRiskDestructive => 'Destrutiva';

  @override
  String get mcpApprovalRiskReadOnly => 'Somente leitura';

  @override
  String get mcpApprovalRiskExternal => 'Externa';

  @override
  String get mcpApprovalWarning => 'Esta ferramenta é fornecida por um servidor MCP externo. Revise os parâmetros antes de continuar.';

  @override
  String get mcpApprovalDestructiveWarning => 'Esta ferramenta está marcada como destrutiva e pode excluir ou sobrescrever dados. Revise os parâmetros com atenção.';

  @override
  String get phoneLinkTitle => 'Conexão móvel';

  @override
  String get phoneLinkHostSection => 'Serviço de conexão do desktop';

  @override
  String get phoneLinkLanOnlyNote => 'Somente conexões diretas na mesma rede local (Wi-Fi), protegidas de ponta a ponta com troca de chaves X25519 e criptografia AES-256-GCM.';

  @override
  String get phoneLinkEnableHost => 'Ativar serviço de conexão LAN';

  @override
  String get phoneLinkEnableHostDesc => 'Permite que um dispositivo móvel seja pareado com este desktop por código QR ou código de pareamento';

  @override
  String phoneLinkHostRunning(String address) {
    return 'Serviço em execução · $address';
  }

  @override
  String get phoneLinkPairingSection => 'Pareamento de dispositivo';

  @override
  String get phoneLinkPairingCodeLabel => 'Código de pareamento único de 6 dígitos (válido por 5 min)';

  @override
  String get phoneLinkRefreshCode => 'Gerar novo código';

  @override
  String get phoneLinkPairedDevices => 'Dispositivos pareados';

  @override
  String get phoneLinkNoPairedDevices => 'Nenhum dispositivo pareado. Escaneie o código QR acima ou informe o código de 6 dígitos no seu dispositivo móvel para concluir o pareamento.';

  @override
  String get phoneLinkConnected => 'Conectado';

  @override
  String get phoneLinkConnecting => 'Conectando…';

  @override
  String get phoneLinkDisconnected => 'Desconectado';

  @override
  String get phoneLinkScanSection => 'Pareamento por código QR';

  @override
  String get phoneLinkScanQr => 'Escanear código QR do desktop';

  @override
  String get phoneLinkScanHint => 'Alinhe na moldura o código QR de pareamento exibido em «Conexão móvel» no desktop';

  @override
  String get phoneLinkInvalidQr => 'Não foi possível reconhecer um código QR de pareamento válido do LumenFlow';

  @override
  String get phoneLinkManualSection => 'Pareamento manual';

  @override
  String get phoneLinkHostIpPlaceholder => 'Endereço IP LAN do desktop (ex.: 192.168.1.10)';

  @override
  String get phoneLinkPortPlaceholder => 'Número da porta';

  @override
  String get phoneLinkCodePlaceholder => 'Código de pareamento de 6 dígitos';

  @override
  String get phoneLinkPairConnect => 'Parear e conectar';

  @override
  String get phoneLinkConnectedHostSection => 'Desktop pareado';

  @override
  String get phoneLinkConnect => 'Conectar';

  @override
  String get phoneLinkDisconnect => 'Desconectar';

  @override
  String get phoneLinkUnpair => 'Desparear';

  @override
  String get phoneLinkRemoteSection => 'Continuidade e execução remota';

  @override
  String get phoneLinkRemoteExecution => 'Executar conversas no desktop';

  @override
  String get phoneLinkRemoteExecutionDesc => 'Encaminha as conversas iniciadas no dispositivo móvel para o desktop, reutilizando sua configuração de modelos, comandos de terminal, Computer Use e ferramentas MCP; as autorizações continuam sendo confirmadas no seu dispositivo móvel';

  @override
  String get phoneLinkSyncSection => 'Sincronização completa via LAN';

  @override
  String get phoneLinkSyncPullTitle => 'Obter do desktop para este dispositivo';

  @override
  String get phoneLinkSyncPullDesc => 'Sincroniza e substitui todas as conversas, memórias, cartões de personagem e configurações deste dispositivo com os dados do desktop';

  @override
  String get phoneLinkSyncPullConfirm => 'Esta operação substituirá todas as conversas, memórias, cartões de personagem e configurações deste dispositivo pelos dados completos do desktop. Deseja continuar?';

  @override
  String get phoneLinkSyncPushTitle => 'Enviar deste dispositivo para o desktop';

  @override
  String get phoneLinkSyncPushDesc => 'Sincroniza e substitui todas as conversas, memórias, cartões de personagem e configurações do desktop com os dados deste dispositivo';

  @override
  String get phoneLinkSyncPushConfirm => 'Esta operação substituirá todas as conversas, memórias, cartões de personagem e configurações do desktop pelos dados completos deste dispositivo. Deseja continuar?';

  @override
  String get phoneLinkSyncSuccess => 'Sincronização concluída';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return 'Foram sincronizadas $conversations conversas, $memories memórias globais e todos os anexos, cartões de personagem e configurações para o desktop.';
  }

  @override
  String get phoneLinkSendHandoff => 'Transferir conversa atual para o dispositivo pareado';

  @override
  String get phoneLinkHandoffSent => 'A conversa atual foi enviada para o dispositivo pareado.';

  @override
  String get phoneLinkHandoffReceivedTitle => 'Transferência de conversa recebida';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return 'A conversa «$title» de «$device» foi sincronizada. Deseja abri-la agora para continuar?';
  }

  @override
  String get phoneLinkHandoffOpenNow => 'Abrir agora';

  @override
  String get phoneLinkAutoSync => 'Sincronização em tempo real entre dispositivos';

  @override
  String get phoneLinkAutoSyncDesc => 'Sincroniza a conversa atual bidirecionalmente em tempo real na mesma rede LAN e atualiza automaticamente o histórico ao reconectar';

  @override
  String get builtinComputerUse => 'Controle da área de trabalho (Computer Use)';

  @override
  String builtinComputerUseDesc(String backend) {
    return 'Permite que o modelo capture a tela e controle mouse e teclado mediante sua autorização ($backend)';
  }

  @override
  String get builtinComputerUseUnavailable => 'Nenhum backend compatível de controle da área de trabalho foi detectado (Linux requer xdotool e scrot ou grim)';

  @override
  String get computerUseApprovalTitle => 'Permitir ação de controle da área de trabalho?';

  @override
  String get computerUseApprovalTargetLabel => 'Ambiente';

  @override
  String get computerUseApprovalActionLabel => 'Ação';

  @override
  String get computerUseApprovalControlBadge => 'Controle de desktop';

  @override
  String get computerUseApprovalWarning => 'Esta ação capturará a tela do seu desktop ou simulará entradas de mouse e teclado. Revise os parâmetros antes de confirmar; você pode clicar em Parar a qualquer momento para interromper.';

  @override
  String get computerUsePreviewTitle => 'Tela do desktop';

  @override
  String get computerUseTakeControl => 'Assumir controle';

  @override
  String get computerUseActionScreenshot => 'Tela do desktop capturada';

  @override
  String get computerUseActionClick => 'Clique em';

  @override
  String get computerUseActionDrag => 'Arraste na tela';

  @override
  String get computerUseActionMove => 'Cursor movido para';

  @override
  String get computerUseActionScroll => 'Rolagem na tela';

  @override
  String get computerUseActionType => 'Texto digitado';

  @override
  String get computerUseActionKey => 'Tecla pressionada';

  @override
  String get computerUseActionHotkey => 'Atalho executado';

  @override
  String get computerUseActionWait => 'Aguardando atualização da tela';

  @override
  String get thinkingDisplaySection => 'Processo de pensamento';

  @override
  String get autoExpandThinking => 'Expandir pensamento por padrão';

  @override
  String get autoExpandThinkingDesc => 'Expande automaticamente o raciocínio e as chamadas de ferramentas nas respostas; quando desativado, permanecem recolhidos até serem abertos';

  @override
  String get imageGenerationSection => 'Geração de imagens';

  @override
  String get gptImageLowModeration => 'Filtragem de conteúdo flexível';

  @override
  String get gptImageLowModerationDesc => 'Aplica um nível menor de moderação de conteúdo aos modelos GPT Image; válido apenas para modelos GPT Image';

  @override
  String get builtinImageGeneration => 'Geração de imagens';

  @override
  String get builtinImageGenerationDesc => 'Permite que modelos de conversa acionem automaticamente um modelo de imagem para criar ou editar imagens';

  @override
  String get imageGenerationTargetTitle => 'Modelo de imagem padrão';

  @override
  String get imageGenerationTargetAuto => 'Automático';

  @override
  String get imageGenerationModelPlaceholder => 'Deixe em branco para seleção automática ou informe o modelo';

  @override
  String get webSearchSettingsTitle => 'Configurações de busca na web';

  @override
  String get webSearchDirectEnginesSection => 'Mecanismos de busca diretos';

  @override
  String get webSearchApiEnginesSection => 'APIs de busca e instâncias personalizadas';

  @override
  String get webSearchApiKeyLabel => 'Chave de API';

  @override
  String get webSearchApiKeyPlaceholder => 'Insira a chave de API';

  @override
  String get webSearchGoogleCxLabel => 'ID do mecanismo de busca';

  @override
  String get webSearchGoogleCxPlaceholder => 'Insira o ID do mecanismo de busca personalizado';

  @override
  String get webSearchSearxngUrlLabel => 'URL da instância';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => 'Configurado';

  @override
  String get webSearchEngineNeedsConfig => 'Configuração necessária';

  @override
  String get webSearchAtLeastOneEngine => 'Ative pelo menos um mecanismo de busca disponível.';

  @override
  String get webSearchEngineBingDesc => 'Busca global e multilíngue na web';

  @override
  String get webSearchEngineBaiduDesc => 'Busca na web focada em conteúdo em chinês';

  @override
  String get webSearchEngineDuckDuckGoDesc => 'Busca global na web com foco em privacidade';

  @override
  String get webSearchEngineYahooDesc => 'Busca internacional geral na web';

  @override
  String get webSearchEngineSogouDesc => 'Busca na web e notícias em chinês';

  @override
  String get webSearchEngineWikipediaDesc => 'Artigos enciclopédicos e conhecimento de referência';

  @override
  String get webSearchEngineGoogleCseDesc => 'API oficial Google Custom Search';

  @override
  String get webSearchEngineSerperDesc => 'API de resultados do Google em tempo real';

  @override
  String get webSearchEngineTavilyDesc => 'API de busca voltada para pesquisa e perguntas';

  @override
  String get webSearchEngineBraveDesc => 'API de busca privada com índice independente';

  @override
  String get webSearchEngineExaDesc => 'API de busca semântica para documentação e pesquisa';

  @override
  String get webSearchEngineBochaDesc => 'API de busca otimizada para conteúdo em chinês';

  @override
  String get webSearchEngineSearxngDesc => 'Conecta-se a uma instância SearXNG própria ou personalizada';

  @override
  String get comfyUiServerUrlLabel => 'URL do servidor';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => 'Obter modelos';

  @override
  String get comfyUiFetchingModels => 'Carregando…';

  @override
  String comfyUiModelsLoaded(int count) {
    return '$count modelos carregados';
  }

  @override
  String get comfyUiNoModelsFound => 'Conectado, mas nenhum checkpoint disponível foi encontrado';

  @override
  String get comfyUiConnectionFailed => 'Não foi possível conectar ao ComfyUI. Verifique o endereço e o status do serviço';

  @override
  String get comfyUiWorkflowModeLabel => 'Modo de fluxo de trabalho';

  @override
  String get comfyUiModeStandard => 'Padrão';

  @override
  String get comfyUiModeCustom => 'Fluxo personalizado';

  @override
  String get comfyUiCheckpointLabel => 'Modelo Checkpoint';

  @override
  String get comfyUiCheckpointPlaceholder => 'Selecione ou insira o nome do checkpoint';

  @override
  String get comfyUiNegativePromptLabel => 'Prompt negativo (opcional)';

  @override
  String get comfyUiNegativePromptPlaceholder => 'Elementos a evitar na imagem gerada';

  @override
  String get comfyUiWidthLabel => 'Largura';

  @override
  String get comfyUiHeightLabel => 'Altura';

  @override
  String get comfyUiStepsLabel => 'Passos';

  @override
  String get comfyUiCfgLabel => 'Escala CFG';

  @override
  String get comfyUiCustomWorkflowLabel => 'JSON do fluxo de trabalho (formato API)';

  @override
  String get comfyUiCustomWorkflowPlaceholder => 'Cole um JSON no formato API exportado do ComfyUI ou importe um arquivo';

  @override
  String get comfyUiImportWorkflowButton => 'Importar JSON';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return 'Detecta automaticamente nós de prompt, semente e LoadImage, ou aceita marcadores explícitos: $placeholders.';
  }

  @override
  String get comfyUiInvalidServerUrl => 'Insira uma URL válida do servidor ComfyUI.';

  @override
  String get comfyUiCheckpointRequired => 'Selecione ou insira o nome de um checkpoint.';

  @override
  String get comfyUiWorkflowUiFormatError => 'Formato de interface detectado. Exporte o fluxo no formato API pelo ComfyUI.';

  @override
  String get comfyUiWorkflowInvalidJson => 'Forneça um JSON de fluxo de trabalho do ComfyUI válido no formato API.';

  @override
  String get richMediaPreview => 'Prévia';

  @override
  String get richMediaSource => 'Código';

  @override
  String get richMediaFullscreen => 'Tela cheia';

  @override
  String get richMediaMermaidFlowchart => 'Fluxograma Mermaid';

  @override
  String get richMediaMermaidSequence => 'Diagrama de sequência Mermaid';

  @override
  String get richMediaSvgDiagram => 'Gráfico SVG';

  @override
  String get richMediaCanvasLight => 'Fundo claro';

  @override
  String get richMediaCanvasDark => 'Fundo escuro';

  @override
  String get voiceSettingsTitle => 'Voz local';

  @override
  String get voiceRuntimeSection => 'Runtime offline';

  @override
  String get voiceRuntimeReady => 'Runtime pronto';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'Otimização de memória ARM64 ativa';

  @override
  String get voiceRuntimeProbing => 'Verificando runtime de voz…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return 'Runtime de voz indisponível: $error';
  }

  @override
  String get voiceDownloadSourceTitle => 'Origem de download';

  @override
  String get voiceDownloadSourceModelScope => 'Espelho acelerado (CN)';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => 'Modelos de voz offline';

  @override
  String get voiceModelsNote => 'O reconhecimento e a síntese de voz funcionam 100% offline no seu dispositivo.';

  @override
  String get voiceRoleAsr => 'Reconhecimento de voz (ASR)';

  @override
  String get voiceRoleTts => 'Síntese de voz (TTS)';

  @override
  String get voiceRoleVad => 'Detecção de voz (VAD)';

  @override
  String voiceModelInstalled(String size) {
    return 'Instalado · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return 'Não instalado · ~$size';
  }

  @override
  String get voiceModelRecommended => 'Recomendado';

  @override
  String get voiceModelDownload => 'Baixar';

  @override
  String get voiceModelCancelDownload => 'Cancelar';

  @override
  String get voiceModelImportFile => 'Importar arquivo';

  @override
  String get voiceModelImportFolder => 'Importar pasta';

  @override
  String get voiceModelDelete => 'Excluir';

  @override
  String get voiceModelDeleteConfirmTitle => 'Excluir modelo local?';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return 'Remove \"$name\" e libera cerca de $size. Você pode baixar novamente quando quiser.';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return 'Baixando $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return 'Baixando $received';
  }

  @override
  String get voiceModelPhaseExtracting => 'Extraindo modelo…';

  @override
  String get voiceModelPhaseVerifying => 'Verificando arquivos…';

  @override
  String voiceModelDownloadComplete(String name) {
    return '\"$name\" instalado e pronto';
  }

  @override
  String get voiceModelDownloadCancelled => 'Download cancelado; progresso salvo para retomar';

  @override
  String voiceModelDownloadFailed(String error) {
    return 'Falha ao baixar ou importar: $error';
  }

  @override
  String get voiceTtsSection => 'Síntese de voz';

  @override
  String get voiceTtsSpeakerLabel => 'Voz';

  @override
  String voiceTtsSpeakerValue(int index) {
    return 'Voz #$index';
  }

  @override
  String get voiceTtsSpeedLabel => 'Velocidade da fala';

  @override
  String get voiceTtsQualityLabel => 'Passos de síntese (qualidade)';

  @override
  String get voiceTtsQualityFast => 'Rápido (3)';

  @override
  String get voiceTtsQualityBalanced => 'Equilibrado (5)';

  @override
  String get voiceTtsQualityHigh => 'Alta (10)';

  @override
  String get voiceUseVadLabel => 'Corte de silêncio Silero VAD';

  @override
  String get voiceUseVadDesc => 'Remove silêncio inicial e final automaticamente quando o Silero VAD está instalado';

  @override
  String get voiceTestSection => 'Teste rápido';

  @override
  String get voiceTestTtsButton => 'Testar síntese de voz';

  @override
  String get voiceTestTtsStop => 'Parar teste';

  @override
  String get voiceTestTtsSampleText => 'Olá! Este é um teste de síntese de voz local offline no LumenFlow.';

  @override
  String get voiceTestAsrStart => 'Testar microfone e ASR';

  @override
  String get voiceTestAsrStop => 'Parar e transcrever';

  @override
  String voiceTestAsrResult(String text) {
    return 'Transcrição: $text';
  }

  @override
  String get voiceTestAsrEmpty => 'Nenhuma fala detectada';

  @override
  String get voiceInputStartTooltip => 'Entrada de voz';

  @override
  String voiceInputRecording(String duration) {
    return 'Gravando $duration';
  }

  @override
  String get voiceInputTranscribing => 'Transcrevendo localmente…';

  @override
  String get voiceInputTapToFinish => 'Concluir';

  @override
  String get voiceInputCancel => 'Cancelar';

  @override
  String get voiceReadAloud => 'Ler em voz alta';

  @override
  String get voiceStopReading => 'Parar leitura';

  @override
  String get voiceModelMissingTitle => 'Modelo de voz não instalado';

  @override
  String voiceModelMissingMessage(String name) {
    return '\"$name\" é necessário para este recurso. Abrir ajustes de Voz local para baixar?';
  }

  @override
  String get voiceGoToSettings => 'Abrir ajustes';

  @override
  String get voiceMicPermissionDenied => 'Permissão de microfone negada. Permita o acesso nas configurações do sistema.';

  @override
  String get voiceTestTtsDesc => 'Sintetiza e reproduz uma breve amostra de voz offline';

  @override
  String get voiceTestAsrDesc => 'Grava um clipe curto e transcreve localmente no dispositivo';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3 não suporta chinês; reproduzindo em inglês. Baixe Matcha ZH/EN para chinês.';

  @override
  String get exportNoConversationAvailable => 'Nenhuma conversa disponível para exportar';

  @override
  String get exportBackupDataEmpty => 'Os dados de backup estão vazios e não podem ser exportados';

  @override
  String get exportSettingsDataEmpty => 'Os dados de configurações estão vazios e não podem ser exportados';

  @override
  String exportUnsupportedFormat(String format) {
    return 'Formato de exportação não suportado: $format';
  }

  @override
  String get exportAttachmentNotFound => 'Arquivo não encontrado';

  @override
  String get exportImageTooLargeOmitted => 'Imagem grande demais; pré-visualização omitida';

  @override
  String get exportImageLoadFailed => 'Falha ao carregar imagem';

  @override
  String get exportContentPreviewFailed => 'Falha na pré-visualização do conteúdo';

  @override
  String get exportDocumentFile => 'Arquivo de documento';

  @override
  String exportTypedFile(String type) {
    return 'Arquivo $type';
  }

  @override
  String get exportFileReadFailed => 'Falha ao ler o arquivo';

  @override
  String get apiEmptyResponseError => 'A API não retornou nenhum conteúdo de resposta';

  @override
  String get mcpDiscoveringTools => 'Descobrindo ferramentas MCP...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return 'Falha ao conectar a alguns servidores MCP: $errors';
  }

  @override
  String get mcpNoAvailableTools => 'Nenhuma ferramenta disponível nos servidores MCP';

  @override
  String get aiResponseCompletedNotification => 'Resposta da IA concluída';

  @override
  String get webSearchEngineBaiduName => 'Baidu';

  @override
  String get webSearchEngineSogouName => 'Sogou';

  @override
  String get webSearchEngineBochaName => 'Bocha';

  @override
  String get exportData => 'Exportar dados';

  @override
  String get exportDataDesc => 'Exportar backup completo ou configurações do aplicativo';

  @override
  String get importData => 'Importar dados';

  @override
  String get importDataDesc => 'Restaurar de um backup completo ou importar configurações';

  @override
  String get settingsSearchPlaceholder => 'Pesquisar configurações';

  @override
  String get settingsSearchNoResults => 'Nenhuma configuração encontrada';

  @override
  String get setAsDefaultPlatform => 'Definir como padrão';

  @override
  String get currentDefaultPlatform => 'Padrão atual';

  @override
  String moreBuiltinPlatforms(int count) {
    return 'Mais plataformas integradas ($count)';
  }

  @override
  String get testConnection => 'Testar conexão';

  @override
  String get testingConnection => 'Testando conexão...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return 'Conectado ($latencyMs ms, $count modelos encontrados)';
  }

  @override
  String connectionFailed(String error) {
    return 'Falha na conexão: $error';
  }

  @override
  String get globalModelParamsSection => 'Parâmetros padrão globais';

  @override
  String get globalModelParamsFooter => 'Estes parâmetros aplicam-se globalmente a todas as plataformas e modelos ativados';

  @override
  String get resetToDefaults => 'Restaurar padrões';

  @override
  String get resetToDefaultsSuccess => 'Configurações padrão restauradas';

  @override
  String get coreCapabilityTools => 'Ferramentas principais';

  @override
  String get basicUtilityTools => 'Utilitários básicos';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return '$enabled/$total ativados';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return 'Intervalo válido: $min–$max rodadas';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return 'Intervalo válido: $min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return 'Gerenciar modelos disponíveis ($count)';
  }

  @override
  String get searchModelsPlaceholder => 'Pesquisar modelos';

  @override
  String get phoneLinkHostIpLabel => 'Endereço IP do host';

  @override
  String get phoneLinkManualFieldsRequired => 'Digite o endereço IP do computador e o código de pareamento de 6 dígitos.';

  @override
  String get aboutSourceCode => 'Código-fonte';

  @override
  String get aboutFeatureMultiModel => 'Chat multimodelo e multimodal';

  @override
  String get aboutFeatureMultiModelDesc => '13 plataformas de IA em 4 protocolos com raciocínio profundo, anexos e renderização Mermaid / SVG';

  @override
  String get aboutFeatureOfflineVoice => 'Voz local offline';

  @override
  String get aboutFeatureOfflineVoiceDesc => 'ONNX Runtime integrado com ditado Whisper e leitura multilíngue Matcha / Supertonic totalmente offline';

  @override
  String get aboutFeatureToolsAndImage => 'Ferramentas Agent, imagem e MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => 'Busca web com 13 mecanismos, geração de imagens na nuvem e ComfyUI, Skills, servidores MCP, terminal e Computer Use';

  @override
  String get aboutFeatureMemoryRoleplay => 'Memória longa e role-play';

  @override
  String get aboutFeatureMemoryRoleplayDesc => 'Resumos contínuos, memória global entre conversas, Estúdio de Personagens, World Info e estágios de evolução';

  @override
  String get aboutFeaturePhoneLink => 'Phone Link (continuidade LAN)';

  @override
  String get aboutFeaturePhoneLinkDesc => 'Pareamento Wi-Fi criptografado de ponta a ponta para continuar conversas em tempo real, sincronizar tudo e usar ferramentas do PC';

  @override
  String get aboutFeatureLocalFirst => 'Local-first e segurança criptografada';

  @override
  String get aboutFeatureLocalFirstDesc => 'Busca de texto completo em SQLite em segundo plano, credenciais criptografadas pelo sistema, backups protegidos e 11 idiomas';

  @override
  String get viewAllLicenses => 'Ver todas as licenças de código aberto';

  @override
  String get searchLicensesPlaceholder => 'Pesquisar pacotes';

  @override
  String licenseEntryCount(int count) {
    return '$count licenças';
  }

  @override
  String get noMatchingLicenses => 'Nenhum pacote encontrado';

  @override
  String voiceModelIntegrityFailed(String name) {
    return 'Falha na verificação de integridade de \"$name\". O cache corrompido foi limpo; tente novamente ou altere a origem do download.';
  }

  @override
  String get dropFilesToAttachTitle => 'Solte arquivos para anexar';

  @override
  String get builtinLocation => 'Localização e geocodificação';

  @override
  String get builtinLocationDesc => 'Obter a localização atual via permissão do sistema (com fallback de IP direto sem proxy) e converter nomes de locais em coordenadas';

  @override
  String get builtinWeather => 'Previsão do tempo';

  @override
  String get builtinWeatherDesc => 'Consultar o clima atual e previsões de até 9 dias no mundo todo via MET Norway (cidade, coordenadas ou localização atual)';

  @override
  String chatSelectionCount(int count) {
    return '$count selecionadas';
  }

  @override
  String get chatSelectionSelectAll => 'Tudo';

  @override
  String get chatSelectionDeselectAll => 'Limpar';

  @override
  String get chatSelectionSelectRange => 'Intervalo';

  @override
  String get chatSelectionShareImage => 'Imagem';

  @override
  String get shareImagePreviewTitle => 'Compartilhar imagem longa';

  @override
  String get shareImageSaveButton => 'Salvar imagem';

  @override
  String get shareImageGenerating => 'Gerando…';

  @override
  String get shareImageThemeFollow => 'Auto';

  @override
  String get shareImageThemeLight => 'Claro';

  @override
  String get shareImageThemeDark => 'Escuro';

  @override
  String get shareImageShowThinking => 'Raciocínio e ferramentas';

  @override
  String get shareImageHideProfile => 'Ocultar perfil';

  @override
  String get shareImageShowFooter => 'Ilustração do topo';

  @override
  String shareImageMessageCount(int count) {
    return '$count mensagens';
  }
}
