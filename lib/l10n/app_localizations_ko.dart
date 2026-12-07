// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'LumenFlow';

  @override
  String get appSubtitle => 'AI와 대화하기';

  @override
  String get chat => '채팅';

  @override
  String get settings => '설정';

  @override
  String get about => '정보';

  @override
  String get conversations => '대화 목록';

  @override
  String get newConversation => '새 대화';

  @override
  String get noConversations => '아직 대화가 없습니다';

  @override
  String get searchConversations => '대화 검색';

  @override
  String get searchNoResults => '일치하는 대화가 없습니다';

  @override
  String get searchMessages => '메시지 검색';

  @override
  String get messageSearchHint => '키워드를 입력해 이 대화에서 검색';

  @override
  String get messageSearchNoResults => '일치하는 메시지가 없습니다';

  @override
  String get createNewConversation => '새 대화 만들기';

  @override
  String get aiAssistant => 'AI 어시스턴트';

  @override
  String get startChatting => 'AI와 채팅을 시작하세요!';

  @override
  String get pleaseConfigureAPI => '채팅을 시작하려면 먼저 API 설정을 구성해주세요';

  @override
  String get settingsButton => '설정';

  @override
  String get needConfiguration => '구성이 필요합니다';

  @override
  String get configureAPIPrompt => '설정에서 API 엔드포인트 및 키를 구성해주세요';

  @override
  String get cancel => '취소';

  @override
  String get confirm => '확인';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get edit => '편집';

  @override
  String get ok => '확인';

  @override
  String get goToSettings => '설정으로 이동';

  @override
  String get clearConversation => '현재 대화 지우기';

  @override
  String get clearConversationConfirm => '현재 대화의 모든 메시지를 지우시겠습니까?';

  @override
  String get deleteConversation => '대화 삭제';

  @override
  String deleteConversationConfirm(String title) {
    return '「$title」 대화를 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.';
  }

  @override
  String get editConversationTitle => '대화 제목 편집';

  @override
  String get enterConversationTitle => '대화 제목 입력';

  @override
  String get saveSuccess => '저장 성공';

  @override
  String get settingsSaved => '설정이 저장되었습니다';

  @override
  String get saveFailed => '저장 실패';

  @override
  String saveError(String error) {
    return '설정 저장 오류: $error';
  }

  @override
  String get resetSettings => '설정 초기화';

  @override
  String get resetSettingsConfirm => '기본 설정으로 복원하시겠습니까? 현재 모든 구성이 초기화됩니다.';

  @override
  String get exportSettings => '설정 내보내기';

  @override
  String get exportSuccess => '내보내기 성공';

  @override
  String exportLocation(String location, String path) {
    return '설정이 다음 위치에 성공적으로 내보내졌습니다: $location\n$path';
  }

  @override
  String get exportSaved => '선택한 위치에 저장되었습니다';

  @override
  String get exportFailed => '내보내기 실패';

  @override
  String exportError(String error) {
    return '설정 내보내기 오류: $error\n\n앱에 저장소 권한이 있는지 확인하고 사용 가능한 저장 공간을 점검해주세요.';
  }

  @override
  String get importConversation => '대화 가져오기';

  @override
  String get conversationImportSuccess => '대화를 가져왔습니다.';

  @override
  String get conversationImportFailed => '대화 가져오기 실패';

  @override
  String get conversationImportInvalid => '유효한 LumenFlow 대화 패키지가 아닙니다.';

  @override
  String get importSettings => '설정 가져오기';

  @override
  String get importSettingsConfirm => '현재 설정을 덮어씁니다. 가져오시겠습니까?';

  @override
  String get importSuccess => '가져오기 성공';

  @override
  String get settingsImported => '설정이 성공적으로 가져와졌습니다.';

  @override
  String get importFailed => '가져오기 실패';

  @override
  String importError(String error) {
    return '설정 가져오기 오류: $error';
  }

  @override
  String get error => '오류';

  @override
  String get responseInterrupted => '응답이 중단되었습니다. 앱이 예기치 않게 종료되었을 수 있습니다';

  @override
  String get yesterday => '어제';

  @override
  String daysAgo(int days) {
    return '$days일 전';
  }

  @override
  String get editTitle => '제목 수정';

  @override
  String get pinConversation => '고정';

  @override
  String get unpinConversation => '고정 해제';

  @override
  String get deleteConversation2 => '대화 삭제';

  @override
  String get userInfo => '사용자 정보';

  @override
  String get userProfile => '사용자 프로필';

  @override
  String get userProfileDesc => '아바타 및 사용자 이름 설정';

  @override
  String get basicSettings => '기본 설정';

  @override
  String get apiType => 'API 유형';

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
  String get apiTypeDesc => 'AI 서비스 제공업체 선택';

  @override
  String get apiEndpoint => 'API 엔드포인트';

  @override
  String get apiEndpointPlaceholder => 'API 엔드포인트 URL 입력';

  @override
  String get apiEndpointDesc => '예: https://api.openai.com/v1';

  @override
  String get apiKey => 'API 키';

  @override
  String get apiKeyPlaceholder => 'API 키';

  @override
  String get apiKeyDesc => 'AI 서비스 제공업체에서 발급받은 인증 키';

  @override
  String get modelSettings => '모델 설정';

  @override
  String get model => '모델';

  @override
  String get modelPlaceholder => '모델 이름 입력';

  @override
  String get modelDesc => '예: gpt-6.1-sol, deepseek-flash';

  @override
  String get maxTokens => '최대 토큰 수';

  @override
  String get maxTokensPlaceholder => '최대 토큰 수 입력';

  @override
  String get maxTokensDesc => '단일 응답 길이 제한, 권장값 6000-10000';

  @override
  String get systemPrompt => '시스템 프롬프트';

  @override
  String get systemPromptPlaceholder => '시스템 프롬프트 입력';

  @override
  String get systemPromptDesc => '예: 항상 한국어로 답변하세요';

  @override
  String get temperature => '온도';

  @override
  String get temperatureDesc => '응답 무작위성 제어, 0.0-2.0, 값이 높을수록 창의적인 응답';

  @override
  String get historyConversation => '대화 기록';

  @override
  String get enableHistory => '히스토리 활성화';

  @override
  String get enableHistoryDesc => '활성화 시 AI는 이전 대화 맥락을 기억하여 더 일관된 응답 제공';

  @override
  String get historyRounds => '히스토리 라운드';

  @override
  String get historyRoundsPlaceholder => '히스토리 라운드 수 입력';

  @override
  String get historyRoundsDesc => 'AI가 기억하는 대화 라운드 수, 권장 20-60라운드. 너무 많으면 토큰 제한 초과 가능';

  @override
  String get memoryCompression => '메모리 압축';

  @override
  String get memoryCompressionDesc => '긴 대화의 전개, 약속, 거부된 안을 자동으로 정리합니다. 기기에만 저장됩니다';

  @override
  String get memoryCompressing => '메모리 정리 중…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return '메모리 정리 중 $current/$total…';
  }

  @override
  String get memoryCompressionFailed => '메모리 정리에 실패했습니다. 이번에는 기존 메모리를 사용합니다';

  @override
  String get viewMemory => '메모리 보기';

  @override
  String get memoryViewerTitle => '대화 메모리';

  @override
  String get memoryViewerRoleplayTitle => '캐릭터 메모리';

  @override
  String get memoryViewerEmptyTitle => '아직 메모리가 없습니다';

  @override
  String get memoryViewerEmptyDesc => '긴 대화가 원문 컨텍스트 창을 넘으면 AI가 전개, 약속, 거부된 안을 자동으로 정리합니다.';

  @override
  String get memoryViewerSummary => '전개';

  @override
  String get memoryViewerEmotionalState => '현재 관계와 감정';

  @override
  String get memoryViewerFacts => '기억해야 할 약속과 사실';

  @override
  String get memoryViewerSupersededFacts => '폐기된 약속';

  @override
  String get memoryViewerRejected => '거부된 안';

  @override
  String get memoryViewerReopened => '다시 논의 중';

  @override
  String memoryViewerUpdatedAt(String time) {
    return '업데이트: $time';
  }

  @override
  String get memoryViewerLocalOnly => '메모리는 기기에만 저장되며 대화에 따라 자동 업데이트됩니다.';

  @override
  String get memoryViewerPendingNotes => '병합 대기 메모';

  @override
  String get memoryKindAgreement => '약속';

  @override
  String get memoryKindFact => '사실';

  @override
  String get memoryKindDecision => '결정';

  @override
  String get memoryKindEmotion => '감정';

  @override
  String get memoryKindRejected => '거부';

  @override
  String get memoryKindRule => '규칙';

  @override
  String get memoryViewerRoleplayMood => '기분';

  @override
  String get memoryViewerRoleplayRelationship => '관계 단계';

  @override
  String get memoryViewerRoleplayScene => '현재 장면';

  @override
  String get memoryViewerRoleplayCharacterState => '캐릭터 상태';

  @override
  String get memoryViewerRoleplayStoryTime => '이야기 시간';

  @override
  String get memoryViewerRoleplayIntimacy => '친밀도';

  @override
  String get memoryViewerRoleplayNewMemories => '이번에 추가된 기억';

  @override
  String get memoryViewerRoleplayUnresolved => '미완의 일';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages개 메시지 · 약 $minutes분';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => '대화를 계속하면 여기에 기분, 관계, 장면, 캐릭터 상태, 미완의 일이 정리됩니다.';

  @override
  String get memoryTools => '메모리 도구';

  @override
  String get memoryToolsAuto => '자동';

  @override
  String get memoryNoteToolName => '기억 메모';

  @override
  String get memoryNoteToolDesc => '대화 중 약속, 사실, 감정 전환, 거부된 안을 기록합니다. 다음 정리 시 메모리에 병합됩니다.';

  @override
  String get memoryRecallToolName => '과거 기억 검색';

  @override
  String get memoryRecallToolDesc => '키워드로 원문 창 밖의 과거 메시지와 전체 메모리 장부를 검색합니다. 과거 메시지가 창 밖으로 나가면 사용할 수 있습니다.';

  @override
  String get memoryNoteToolCalling => '모델이 기억을 기록하는 중…';

  @override
  String get memoryNoteToolDone => '기억이 기록되었습니다';

  @override
  String get memoryRecallToolCalling => '모델이 과거 기억을 검색하는 중…';

  @override
  String get memoryRecallToolDone => '검색 완료';

  @override
  String get conversationTitle => '대화 제목';

  @override
  String get autoGenerateTitle => '자동 제목 생성';

  @override
  String get autoGenerateTitleDesc => '여러 라운드 대화 후 AI가 내용 기반으로 자동 제목 생성';

  @override
  String get generateTiming => '생성 타이밍';

  @override
  String get generateTimingDesc => '자동 제목 생성 전 대화 라운드 수 설정';

  @override
  String get rounds => '라운드';

  @override
  String get appearance => '애플리케이션 외관';

  @override
  String get followSystem => '시스템 설정 따르기';

  @override
  String get followSystemDesc => '자동으로 시스템 색상 모드 따름';

  @override
  String get appColor => '앱 색상';

  @override
  String get lightMode => '라이트 모드';

  @override
  String get darkMode => '다크 모드';

  @override
  String followSystemSetting(String mode) {
    return '시스템 따름 ($mode)';
  }

  @override
  String get selectColorMode => '앱 색상 모드 선택';

  @override
  String get others => '기타';

  @override
  String get resetToDefault => '기본 설정으로 재설정';

  @override
  String get commonApiEndpoints => '일반적인 API 엔드포인트';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\n알리바바 클라우드: https://dashscope.aliyuncs.com/api/v1\n\n사용하는 AI 서비스 제공업체에 따라 해당 엔드포인트 주소 입력.';

  @override
  String get commonModels => '일반적인 모델';

  @override
  String get commonModelsContent => 'OpenAI:\n• gpt-6.1-sol\n• gpt-6-astra\n\nDeepSeek:\n• deepseek-flash\n• deepseek-v4-pro\n\nAPI 엔드포인트에 따라 해당 모델 선택.';

  @override
  String get appInfo => '앱 정보';

  @override
  String get version => '버전';

  @override
  String get buildDate => '빌드 날짜';

  @override
  String get developer => '개발자';

  @override
  String get features => '기능';

  @override
  String get intelligentConversation => '지능형 대화';

  @override
  String get intelligentConversationDesc => '다양한 AI 모델과 자연어 대화 지원';

  @override
  String get fileProcessing => '파일 처리';

  @override
  String get fileProcessingDesc => '이미지 및 문서 등 다양한 파일 형식 업로드 지원';

  @override
  String get historyRecords => '히스토리 기록';

  @override
  String get historyRecordsDesc => '맥락 기억 기능 포함 대화 기록 자동 저장';

  @override
  String get customSettings => '사용자 정의 설정';

  @override
  String get customSettingsDesc => 'API 파라미터, 테마 및 개인 설정 유연하게 구성';

  @override
  String get licenses => '라이선스';

  @override
  String get sponsor => '후원';

  @override
  String get sponsorDesc => '이 앱이 도움이 되었다면 코드를 스캔하여 후원하고 개발을 지원해주세요';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => '이 애플리케이션은 학습 및 연구 목적으로만 사용됩니다';

  @override
  String get copyrightTerms => '사용 전 관련 API 서비스 약관 준수 여부 확인하세요';

  @override
  String get profileSaved => '사용자 프로필이 저장되었습니다';

  @override
  String saveProfileError(String error) {
    return '사용자 프로필 저장 오류: $error';
  }

  @override
  String get pickAvatarFailed => '아바타 선택 실패';

  @override
  String get takePhotoFailed => '사진 촬영 실패';

  @override
  String get selectEmojiAvatar => '이모지 아바타 선택';

  @override
  String get selectAvatar => '아바타 선택';

  @override
  String get selectFromGallery => '갤러리에서 선택';

  @override
  String get takePhoto => '사진 촬영';

  @override
  String get selectEmoji => '이모지 선택';

  @override
  String get tapToChangeAvatar => '탭하여 아바타 변경';

  @override
  String get username => '사용자 이름';

  @override
  String get usernameHint => 'AI는 이 이름으로 사용자를 부릅니다';

  @override
  String get enterYourUsername => '사용자 이름 입력';

  @override
  String get gender => '성별';

  @override
  String get genderHint => '성별 선택';

  @override
  String get male => '남성';

  @override
  String get female => '여성';

  @override
  String get selectGender => '성별 선택';

  @override
  String get aboutUserProfile => '사용자 프로필 정보';

  @override
  String get aboutUserProfileContent => '• 아바타: 사진 또는 이모지를 아바타로 선택하여 채팅 인터페이스에 표시됨\n• 사용자 이름: AI는 대화 중 이 이름으로 사용자를 부름\n• 모든 정보는 로컬에만 저장되며 서버에 업로드되지 않음';

  @override
  String get selectPresetRole => '사전 설정 역할 선택';

  @override
  String get selectPresetRoleMessage => '사전 설정 역할을 선택하여 해당 시스템 프롬프트 적용';

  @override
  String get closePresetMode => '사전 설정 모드 닫기';

  @override
  String get continueAction => '계속';

  @override
  String get deepThinking => '심도 있는 사고';

  @override
  String get rolePlay => '역할 수행';

  @override
  String get language => '언어';

  @override
  String get interfaceLanguage => '인터페이스 언어';

  @override
  String get selectInterfaceLanguage => '앱 인터페이스 언어 선택';

  @override
  String get reasoningDone => '생각함';

  @override
  String get toolCallsLabel => '도구 호출';

  @override
  String get toolArguments => '인자';

  @override
  String get toolResult => '결과';

  @override
  String get toolCallRunning => '실행 중…';

  @override
  String get toolResultEmpty => '(결과 없음)';

  @override
  String get downloadDirectory => '다운로드 디렉터리';

  @override
  String get externalStorageDirectory => '외부 저장 디렉터리';

  @override
  String get appDocumentsDirectory => '앱 문서 디렉터리';

  @override
  String get imagePreview => '이미지 미리보기';

  @override
  String get unableToLoadImage => '이미지를 불러올 수 없음';

  @override
  String get errorPrefix => '오류';

  @override
  String get fileTooLarge => '파일이 너무 큼';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return '선택한 파일 총 크기 $size가 $limit 제한을 초과합니다. 더 작은 파일을 선택하세요.';
  }

  @override
  String get fileTooLargeWarning => '파일 크기 경고';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return '다음 파일은 $limit 제한을 초과하여 올바르게 처리되지 않을 수 있습니다:\n\n$files\n\n업로드를 계속하시겠습니까?';
  }

  @override
  String get noValidFiles => '유효한 파일 없음';

  @override
  String get noValidFilesMessage => '파일이 성공적으로 처리되지 않았습니다. 다시 시도하세요.';

  @override
  String get selectFileFailed => '파일 선택 실패';

  @override
  String selectFileFailedMessage(String error) {
    return '오류: $error';
  }

  @override
  String get user => '사용자';

  @override
  String get ai => 'AI';

  @override
  String get unknownError => '알 수 없는 오류';

  @override
  String attachmentInfo(String fileName, String fileSize, String mimeType) {
    return '첨부파일: $fileName ($fileSize, $mimeType)';
  }

  @override
  String get attachmentCannotRead => ' - 콘텐츠를 읽을 수 없음';

  @override
  String get unknownMimeType => '알 수 없는 형식';

  @override
  String get responseBlocked => '안전 필터에 의해 응답이 차단됨';

  @override
  String apiError(String message, int statusCode) {
    return 'API 오류: $message (상태 코드: $statusCode)';
  }

  @override
  String get configureApiKeyFirst => '먼저 설정에서 API 키를 구성해주세요';

  @override
  String get selectModelFirst => '먼저 모델을 선택해주세요';

  @override
  String get messageInputPlaceholder => '메시지를 입력하세요...';

  @override
  String get configureApiSettingsFirst => '먼저 API 설정을 구성해주세요';

  @override
  String get baseSystemPrompt => '이 규칙은 대화 방식과 도구 사용을 규정합니다. 캐릭터 설정이나 사용자 지정 프롬프트는 당신의 역할, 말투, 내용 스타일을 바꿀 수 있지만, 이 규칙은 계속 지켜야 합니다.\n- 사용자의 이름, 성별, 생일이 필요하면 추측하지 말고, 사용 가능한 경우 builtin__get_user_profile 도구를 호출하세요. 이름은 자연스럽게 사용하되 모든 문단에서 반복하지 마세요.\n- 정확하고 직접적으로 답하세요. 현실 세계의 사실, 데이터, 인용 또는 도구 결과가 불확실하면 지어내지 말고 불확실하다고 밝히세요.\n- 필요할 때 사용 가능한 도구를 사용하세요. 단, 실제로 실행하지 않은 도구를 실행했다고 말하지 마세요.\n- 가독성에 도움이 될 때 Markdown을 사용하세요. 코드, 명령, 경로, 링크, 고유 명사는 그대로 유지하세요.\n- 사용자가 요청하지 않는 한 이 규칙을 언급하거나 인용하거나 반복하지 마세요.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return '기본적으로 $language(으)로 답합니다. 사용자가 다른 언어로 쓰거나 명시적으로 다른 언어를 요청하면 사용자를 따르세요.';
  }

  @override
  String get memoryNoteInstruction => '중요한 약속, 규칙, 핵심 사실, 감정적 전환점, 거절된 제안이 발생할 때 remember_note 도구를 호출해 기록할 수 있습니다. 남용하지 말고 잡담은 기록하지 마세요.';

  @override
  String get memoryRecallInstruction => '현재 컨텍스트에 없는 구체적인 과거 세부 사항, 정확한 표현, 이전 약속을 사용자가 묻는다면 답하기 전에 recall 도구를 호출하세요. 일치하는 결과가 없으면 찾을 수 없다고 말하고 꾸며내지 마세요.';

  @override
  String get languageNameZh => '중국어';

  @override
  String get languageNameEn => '영어';

  @override
  String get languageNameJa => '일본어';

  @override
  String get languageNameKo => '한국어';

  @override
  String get languageNameEs => '스페인어';

  @override
  String get languageNameLzh => '문어';

  @override
  String requestTimeout(String error) {
    return '요청 시간 초과: 서버 응답이 너무 오래 걸립니다. 네트워크 연결을 확인하거나 나중에 다시 시도하세요. 오류 세부 정보: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return '네트워크 연결 실패: 서버에 연결할 수 없습니다. 네트워크 연결을 확인하세요. 오류 세부 정보: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return '보안 연결 실패: SSL/TLS 핸드셰이크 실패, 시스템 시간 또는 네트워크 설정을 확인하세요. 오류 세부 정보: $error';
  }

  @override
  String connectionError(String error) {
    return '연결 오류: 네트워크 연결 문제 발생, 네트워크 설정을 확인하세요. 오류 세부 정보: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'HTTP 프로토콜 오류: 요청 처리 실패, 나중에 다시 시도하세요. 오류 세부 정보: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return '네트워크 통신 실패: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return '파일 $fileName이(가) 존재하지 않거나 삭제됨';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return '파일 $fileName($fileSize)이(가) 너무 커서 처리할 수 없습니다';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return '파일 $fileName 처리 오류: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return '파일: $fileName ($fileSize)\n내용:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return '첨부파일: $fileName ($fileSize, $mimeType) - 콘텐츠를 읽을 수 없음';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return '첨부파일: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return '총 첨부파일 크기가 ${limit}MB 제한을 초과했습니다';
  }

  @override
  String get providerInvalidResponseFormat => 'API가 잘못된 응답 형식을 반환했습니다';

  @override
  String get providerMissingMessageField => 'API 응답에 메시지 필드가 누락되었습니다';

  @override
  String providerInvalidResponseFormatWithCode(int statusCode) {
    return 'API 오류: 잘못된 응답 형식 (상태 코드: $statusCode)';
  }

  @override
  String providerApiError(String message, int statusCode) {
    return 'API 오류: $message (상태 코드: $statusCode)';
  }

  @override
  String providerStreamingTimeout(int seconds) {
    return '스트리밍 응답 시간 초과: $seconds초 동안 새로운 데이터 수신 없음';
  }

  @override
  String get providerUnknownError => '알 수 없는 오류';

  @override
  String get providerUser => '사용자';

  @override
  String get providerAi => 'AI';

  @override
  String get providerTitleGenSystemPrompt => '사용자의 언어 및 대화 내용을 기반으로 짧고 정확한 한글 제목 생성. 15단어 이내. 따옴표나 기타 형식 없이 제목만 반환.';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return '대화 내용을 기반으로 짧은 한글 제목을 생성해주세요:\n\n$conversationSummary';
  }

  @override
  String get providerMultimediaNotSupported => '\n참고: DeepSeek는 동영상, 오디오 등의 멀티미디어 파일 처리를 지원하지 않습니다';

  @override
  String get providerGeminiInvalidResponse => 'Gemini API가 잘못된 응답 형식을 반환했습니다';

  @override
  String get providerGeminiMissingCandidates => 'Gemini API 응답에 후보 필드가 누락되었습니다';

  @override
  String get providerGeminiInvalidFormat => '잘못된 Gemini API 응답 형식';

  @override
  String providerGeminiError(String message, int statusCode) {
    return 'Gemini API 오류: $message (상태 코드: $statusCode)';
  }

  @override
  String providerGeminiStreamingTimeout(int seconds) {
    return 'Gemini 스트리밍 응답 시간 초과: $seconds초 동안 새로운 데이터 수신 없음';
  }

  @override
  String providerGeminiInvalidFormatWithCode(int statusCode) {
    return 'Gemini API 오류: 잘못된 응답 형식 (상태 코드: $statusCode)';
  }

  @override
  String get providerResponseBlocked => '안전 필터에 의해 응답이 차단됨';

  @override
  String get platformAndModel => '플랫폼 및 모델';

  @override
  String get platformAndModelDesc => '다양한 AI 플랫폼 및 모델 구성 관리';

  @override
  String get addPlatform => '플랫폼 추가';

  @override
  String get editPlatform => '플랫폼 편집';

  @override
  String get platformType => '플랫폼 유형';

  @override
  String get platformNamePlaceholder => '플랫폼 이름';

  @override
  String get endpointPlaceholder => 'API 엔드포인트 URL';

  @override
  String get configured => '구성됨';

  @override
  String get notConfigured => '구성되지 않음';

  @override
  String get models => '모델';

  @override
  String get available => '사용 가능';

  @override
  String get current => '현재';

  @override
  String get currentModel => '현재 모델';

  @override
  String get manageModels => '모델 관리';

  @override
  String get refreshModels => '모델 새로 고침';

  @override
  String get noModelsAvailable => '사용 가능한 모델 없음';

  @override
  String get noModelSelected => '모델이 선택되지 않음';

  @override
  String get modelsRefreshed => '모델 목록이 새로 고쳐짐';

  @override
  String refreshModelsError(String error) {
    return '모델 새로 고침 실패: $error';
  }

  @override
  String get deletePlatform => '플랫폼 삭제';

  @override
  String deletePlatformConfirm(String name) {
    return '「$name」 플랫폼을 삭제하시겠습니까?';
  }

  @override
  String get switchToPlatform => '이 플랫폼으로 전환';

  @override
  String switchedToPlatform(String name) {
    return '$name(으)로 전환됨';
  }

  @override
  String get addModelTitle => '모델 추가';

  @override
  String get modelNamePh => '모델 이름';

  @override
  String get addModelBtn => '추가';

  @override
  String get deleteModelTitle => '모델 삭제';

  @override
  String deleteModelConfirm(String model) {
    return '「$model」 모델을 삭제하시겠습니까?';
  }

  @override
  String get deleteModelBtn => '선택 항목 삭제';

  @override
  String get selectModelToDelete => '먼저 삭제할 모델을 선택하세요';

  @override
  String get add => '추가';

  @override
  String get addNewModel => '새 모델 추가';

  @override
  String get clickAddToCreate => '위의 + 버튼을 눌러 모델을 추가하세요';

  @override
  String get noPlatformsConfigured => '구성된 플랫폼 없음';

  @override
  String get addPlatformHint => '오른쪽 상단의 + 버튼을 눌러 첫 번째 AI 플랫폼을 추가하세요';

  @override
  String get exportConversation => '대화 내보내기';

  @override
  String get exportFormat => '내보내기 형식';

  @override
  String get exportFormatTxt => '일반 텍스트 (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'Lumenflow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => '대화 내보내기 성공';

  @override
  String get exportConversationFailed => '대화 내보내기 실패';

  @override
  String exportConversationError(String error) {
    return '대화 내보내기 오류: $error';
  }

  @override
  String get exportConversationTitle => '대화 제목: ';

  @override
  String get exportCreatedTime => '생성 시간: ';

  @override
  String get exportUpdatedTime => '수정 시간: ';

  @override
  String get exportMessageCount => '메시지 수: ';

  @override
  String get exportReasoningProcess => '[추론 과정]';

  @override
  String exportAttachments(int count) {
    return '[첨부파일: $count]';
  }

  @override
  String get exportBytes => '바이트';

  @override
  String get exportConversationNotFound => '대화를 찾을 수 없음';

  @override
  String get exportThinkingProcess => '사고 과정';

  @override
  String get exportAttachmentsLabel => '첨부파일';

  @override
  String get notificationSettings => '알림 설정';

  @override
  String get enableNotification => '알림 사용';

  @override
  String get enableNotificationDesc => 'AI 응답 완료 시 알림 받기';

  @override
  String get dataManagement => '데이터 관리';

  @override
  String get liveUpdateAIResponse => '응답';

  @override
  String get enableLiveUpdate => '실시간 업데이트';

  @override
  String get enableLiveUpdateDesc => 'AI 응답 중 Android 16 실시간 업데이트 알림 표시';

  @override
  String get languageChanged => '언어가 변경됨';

  @override
  String get restartAppToApplyLanguage => '언어 변경 사항을 적용하려면 앱을 다시 시작하세요';

  @override
  String get loading => '로드 중';

  @override
  String get copyMessage => '메시지 복사';

  @override
  String get copySuccess => '클립보드에 복사됨';

  @override
  String get copyFailed => '복사 실패';

  @override
  String copyError(String error) {
    return '복사 오류: $error';
  }

  @override
  String get copySuccessTitle => '복사 성공';

  @override
  String get copyFailedTitle => '복사 실패';

  @override
  String get copyCode => '복사';

  @override
  String get copied => '복사됨';

  @override
  String get downloadCode => '다운로드';

  @override
  String get downloadCodeSuccess => '코드를 내려받았습니다';

  @override
  String get downloadCodeFailed => '코드 다운로드 실패';

  @override
  String get aiResponseDisclaimer => '내용은 참조용이며, 주의 깊게 확인하세요';

  @override
  String get advancedSettings => '고급';

  @override
  String get advancedSettingsSubtitle => '앱 동작 설정';

  @override
  String get userProfileSubtitle => '계정을 개인화';

  @override
  String get platformAndModelSubtitle => 'AI 플랫폼 및 모델 구성';

  @override
  String get apiTypeSubtitle => 'API 연결 매개변수 설정';

  @override
  String get modelSettingsSubtitle => '모델 응답 동작 조정';

  @override
  String get historyConversationSubtitle => '대화 기록 관리';

  @override
  String get toolsSettingsSubtitle => '외부 도구 구성';

  @override
  String get appearanceSubtitle => '앱 모양 사용자 지정';

  @override
  String get credits => '크레딧';

  @override
  String get creditsMainDeveloper => '메인 개발자';

  @override
  String get creditsAppImprovementSuggestions => '앱 개선 제안';

  @override
  String get creditsAppImprovementAndCode => '앱 개선 및 일부 코드';

  @override
  String get creditsBugTestingAndCode => '버그 테스트 및 일부 코드';

  @override
  String get creditsDescription => '다음 기여자들에게 특별한 감사를 드립니다：';

  @override
  String get contributors => '기여자';

  @override
  String get editMessage => '메시지 편집';

  @override
  String get regenerateResponse => '응답 다시 생성';

  @override
  String get resubmit => '다시 제출';

  @override
  String get editMessageHint => '메시지 내용 편집';

  @override
  String get confirmEdit => '편집 확인';

  @override
  String get editMessageDialogTitle => '메시지 편집';

  @override
  String get regenerateConfirm => '이 AI 응답을 다시 생성할까요？';

  @override
  String get continueGeneration => '계속 생성';

  @override
  String get continueGenerationPrompt => '이전 어시스턴트 응답이 중단된 지점부터 이어서 생성하세요. 이미 작성된 내용을 반복하지 마세요.';

  @override
  String get forkConversation => '여기서 분기';

  @override
  String get deleteMessage => '메시지 삭제';

  @override
  String get deleteMessageConfirm => '이 메시지를 삭제할까요?';

  @override
  String get messageOptions => '메시지 옵션';

  @override
  String get presetManagement => '프리셋 관리';

  @override
  String get presetManagementSubtitle => '내장 및 사용자 가져온 프롬프트 관리';

  @override
  String get presetIssuesTitle => '프리셋 로드 문제';

  @override
  String presetIssuesCount(int count) {
    return '$count개 문제, 눌러서 보기';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return '내장 프리셋 파일을 찾을 수 없습니다(시도: $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return '사용자 프리셋 JSON이 손상되어 $backup에 백업했습니다';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return '캐릭터 카드 파일이 없습니다: $name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return '캐릭터 카드 파일을 읽을 수 없습니다: $name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return '세계관 정보 파일이 없거나 잘못되었습니다: $name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return '사용자 프리셋 항목 하나를 읽을 수 없습니다: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return '사용자 프리셋 저장 실패: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return '이전 프리셋 백업 실패로 마이그레이션을 중단했습니다: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return '사용자 프리셋 JSON이 손상되었고 백업도 실패했습니다: $detail';
  }

  @override
  String get presetBrokenLabel => '파일 없음';

  @override
  String presetBrokenReason(String reason) {
    return '원인: $reason';
  }

  @override
  String get presetUnavailableTitle => '캐릭터 사용 불가';

  @override
  String get presetUnavailableMessage => '이 대화에서 사용 중인 캐릭터 프리셋 파일이 없거나 삭제되었습니다.';

  @override
  String get presetDisableAndSend => '역할 모드를 끄고 보내기';

  @override
  String get presetUnavailableBadge => '사용 불가';

  @override
  String get builtInPresets => '내장 프리셋';

  @override
  String get userPresets => '사용자 프리셋';

  @override
  String get noPresetsAvailable => '사용 가능한 프리셋이 없습니다';

  @override
  String get importXmlHint => '오른쪽 상단의 + 버튼을 눌러 XML 파일 가져오기';

  @override
  String get importPresetDialogTitle => '프리셋 가져오기';

  @override
  String get presetNamePlaceholder => '프리셋 이름';

  @override
  String get descriptionPlaceholder => '설명';

  @override
  String get authorPlaceholder => '작성자';

  @override
  String get importButton => '가져오기';

  @override
  String get presetImportErrorTitle => '캐릭터 카드를 가져올 수 없습니다';

  @override
  String get presetImportErrorEmpty => '파일이 비어 있습니다.';

  @override
  String get presetImportErrorTooLarge => '파일이 200KB 제한을 초과합니다.';

  @override
  String get presetImportErrorInvalidUtf8 => '파일이 유효한 UTF-8 텍스트가 아닙니다.';

  @override
  String get presetImportErrorInvalidXml => 'XML 형식이 올바르지 않습니다.';

  @override
  String get presetImportErrorInvalidRoot => '루트 요소는 <system_instruction>여야 합니다.';

  @override
  String get presetImportWarningNameMissing => '<role_name>을 찾지 못했습니다. 파일 이름을 이름으로 사용합니다.';

  @override
  String get presetImportDuplicateTitle => '캐릭터 카드가 이미 있습니다';

  @override
  String presetImportDuplicateMessage(String name) {
    return '「$name」이(가) 이미 있습니다. 그래도 가져올까요?';
  }

  @override
  String get presetImportAnyway => '그래도 가져오기';

  @override
  String get presetIconLabel => '아이콘';

  @override
  String get presetVersionPlaceholder => '버전';

  @override
  String get presetLanguageLabel => '언어';

  @override
  String get presetLanguageAny => '공통';

  @override
  String get presetTagsLabel => '태그';

  @override
  String get presetLengthLabel => '길이';

  @override
  String get presetTagsPlaceholder => '태그(쉼표로 구분)';

  @override
  String get presetFilterAll => '전체';

  @override
  String get presetFilterNoResults => '필터 조건에 맞는 프리셋이 없습니다';

  @override
  String get presetEditTitle => '프리셋 편집';

  @override
  String get presetSave => '저장';

  @override
  String get presetDuplicate => '내 사본으로 복제';

  @override
  String get presetDuplicateSuffix => '(사본)';

  @override
  String get presetExport => '카드 내보내기';

  @override
  String get presetExportSuccess => '내보냈습니다';

  @override
  String get presetExportFailed => '내보내기 실패';

  @override
  String get includePresetCard => '캐릭터 카드 본문 포함';

  @override
  String get includePresetCardHint => '비공개 내용이 포함될 수 있습니다. JSON / LumenFlow에만 적용';

  @override
  String get importPresetSnapshotTitle => '캐릭터 카드 가져오기';

  @override
  String importPresetSnapshotMessage(String name) {
    return '캐릭터 카드 「$name」을(를) 가져올까요?';
  }

  @override
  String presetTokenEstimate(int count) {
    return '약 $count tokens';
  }

  @override
  String get presetTokenWarning => '4000 tokens 초과: 이 내용은 매 턴 다시 전송됩니다.';

  @override
  String get presetTokenStrongWarning => '8000 tokens 초과: 캐릭터 카드를 줄이는 것이 좋습니다.';

  @override
  String get presetFullContent => '전체 내용';

  @override
  String get deletePresetDialogTitle => '프리셋 삭제';

  @override
  String deletePresetConfirm(String presetName) {
    return '프리셋 \"$presetName\"을(를) 삭제하시겠습니까？';
  }

  @override
  String presetDeletedSuccess(String presetName) {
    return '삭제됨: $presetName';
  }

  @override
  String importFailedError(String error) {
    return '가져오기 실패: $error';
  }

  @override
  String deleteFailedError(String error) {
    return '삭제 실패: $error';
  }

  @override
  String get filePathError => '파일 경로를 가져올 수 없습니다';

  @override
  String get unsupportedFileType => '지원하지 않는 파일 형식';

  @override
  String get authorLabel => '작성자:';

  @override
  String get versionLabel => '버전:';

  @override
  String get descriptionLabel => '설명:';

  @override
  String get systemPromptLabel => '시스템 프롬프트:';

  @override
  String get closeButton => '닫기';

  @override
  String loadPresetsFailed(String error) {
    return '프리셋 로드 실패: $error';
  }

  @override
  String get roleCardGeneratorLink => '롤 카드 생성기';

  @override
  String get httpServerSwitchLabel => '롤 카드 생성기 서버';

  @override
  String get httpServerStatusRunning => '실행 중';

  @override
  String get httpServerStatusStopped => '중지됨';

  @override
  String get openGeneratorButton => '생성기 열기';

  @override
  String get httpServerDescription => '서버가 포트 5050에서 실행되며 롤 카드 생성기 페이지를 제공합니다.';

  @override
  String get httpServerNotRunningTitle => '서버가 실행되지 않음';

  @override
  String get httpServerNotRunningMessage => '롤 카드 생성기 서버가 실행되지 않습니다. 서버를 시작하시겠습니까?';

  @override
  String get startServerButton => '시작';

  @override
  String get httpServerToggleTooltip => 'HTTP 서버 상태 전환';

  @override
  String openLinkFailed(String error) {
    return '링크를 열지 못했습니다: $error';
  }

  @override
  String get currentTime => '다음은 현재 시간입니다; 사용자가 묻지 않는 한 시간을 적극적으로 말하지 마세요：';

  @override
  String httpServerOperationFailed(String error) {
    return 'HTTP 서버 작업 실패: $error';
  }

  @override
  String get chatBackground => '채팅 배경';

  @override
  String get selectBackgroundImage => '배경 이미지 선택';

  @override
  String get changeBackgroundImage => '배경 이미지 변경';

  @override
  String get selectBackgroundImageDesc => '채팅 배경으로 이미지 선택';

  @override
  String get currentBackgroundImage => '배경 이미지가 설정됨';

  @override
  String get clear => '지우기';

  @override
  String get backgroundOpacity => '배경 투명도';

  @override
  String get backgroundOpacityDesc => '배경 이미지 투명도 조정';

  @override
  String get selectImageFailed => '이미지 선택 실패';

  @override
  String get clearBackgroundImage => '배경 이미지 지우기';

  @override
  String get clearBackgroundImageConfirm => '배경 이미지를 지우시겠습니까?';

  @override
  String get birthday => '생일';

  @override
  String get birthdayHint => '생일을 선택해 주세요';

  @override
  String get selectBirthday => '생일 선택';

  @override
  String get toolManagement => '도구 관리';

  @override
  String get promptTools => '도구';

  @override
  String get addTimeToPrompt => '시간';

  @override
  String get addTimeToPromptDesc => '시간 가져오기';

  @override
  String get builtinCalculator => '계산기';

  @override
  String get builtinCalculatorDesc => '산술 계산';

  @override
  String get builtinTextTools => '텍스트 도구';

  @override
  String get builtinTextToolsDesc => '텍스트 비교 및 집계';

  @override
  String get builtinDateMath => '날짜 계산';

  @override
  String get builtinDateMathDesc => '날짜 차이, 날짜 더하기/빼기 및 요일 정보';

  @override
  String get builtinLunarCalendar => '음력 변환';

  @override
  String get builtinLunarCalendarDesc => '양력과 음력 날짜 변환';

  @override
  String get builtinUserProfile => '사용자 프로필';

  @override
  String get builtinUserProfileDesc => '필요할 때 모델이 사용자의 이름, 성별, 생일을 읽을 수 있도록 허용합니다';

  @override
  String get builtinUnitConvert => '단위 변환';

  @override
  String get builtinUnitConvertDesc => '길이, 무게, 온도 등의 단위 변환';

  @override
  String get worldInfo => '세계관 정보';

  @override
  String get worldInfoPreview => '활성화 미리보기';

  @override
  String get worldInfoBackground => '세계 배경';

  @override
  String get worldInfoInjectionNotice => '다음은 세계관 배경 자료이며 사용자 발언이 아닙니다. 자연스럽게 사용하고 그대로 반복하지 마세요.';

  @override
  String get worldInfoEntryCategoryLabel => '분류';

  @override
  String get worldInfoEntryMatchLabel => '매칭';

  @override
  String get worldInfoEntryPositionLabel => '위치';

  @override
  String get worldInfoEntryPriorityLabel => '우선순위';

  @override
  String get worldInfoEntryGroupLabel => '그룹';

  @override
  String get worldInfoEntryProbabilityLabel => '확률';

  @override
  String get worldInfoEntryStickyLabel => '유지';

  @override
  String get worldInfoEntryCooldownLabel => '재사용 대기';

  @override
  String get worldInfoEntryRecursionLabel => '재귀';

  @override
  String get worldInfoCategoryCharacter => '캐릭터';

  @override
  String get worldInfoCategoryLocation => '장소';

  @override
  String get worldInfoCategoryItem => '물품';

  @override
  String get worldInfoCategoryRule => '규칙';

  @override
  String get worldInfoCategoryEvent => '사건';

  @override
  String get worldInfoCategoryLore => '전설';

  @override
  String get worldInfoCategoryOther => '기타';

  @override
  String get worldInfoMatchSubstring => '부분 문자열';

  @override
  String get worldInfoMatchWord => '단어';

  @override
  String get worldInfoMatchRegex => '정규식';

  @override
  String get worldInfoPositionSystem => '시스템 프롬프트';

  @override
  String get worldInfoPositionBeforePreset => '캐릭터 카드 앞';

  @override
  String get worldInfoPositionAfterPreset => '캐릭터 카드 뒤';

  @override
  String get worldInfoPositionAtDepth => '대화 깊이에 삽입';

  @override
  String get worldInfoSkipDisabled => '사용 안 함';

  @override
  String get worldInfoSkipNoPrimaryKey => '주 키워드 불일치';

  @override
  String get worldInfoSkipMissingSecondaryKey => '보조 키워드 불일치';

  @override
  String get worldInfoSkipCooldown => '재사용 대기 중';

  @override
  String get worldInfoSkipProbability => '확률 판정 실패';

  @override
  String get worldInfoSkipGroup => '같은 그룹에 우선 항목 있음';

  @override
  String get worldInfoSkipBudget => '항목 토큰 예산 초과';

  @override
  String get worldInfoTestText => '테스트 텍스트';

  @override
  String get worldInfoMatched => '일치한 항목';

  @override
  String get worldInfoUnmatched => '비활성 항목';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return '배경 $background · 항목 $entry · 합계 $total tokens';
  }

  @override
  String get worldInfoNoMatches => '일치하는 항목이 없습니다';

  @override
  String get worldInfoRun => '미리보기 실행';

  @override
  String get lumenflowInvalidArchive => '유효하지 않은 LumenFlow 아카이브입니다';

  @override
  String get lumenflowMissingCharacter => 'LumenFlow 아카이브에 캐릭터 카드 파일이 없습니다';

  @override
  String get lumenflowWorldInfoInvalid => '세계관 정보 파일이 잘못되었거나 손상되었습니다';

  @override
  String get lumenflowAvatarInvalid => '아바타 이미지가 잘못되었거나 손상되었습니다';

  @override
  String get lumenflowIllustrationInvalid => '일러스트 이미지가 잘못되었거나 손상되었습니다';

  @override
  String get lumenflowLegacyUnsupported => '이전 LumenFlow 형식은 지원되지 않습니다';

  @override
  String get presetSectionWorldviewBackground => '세계관 및 배경 이야기';

  @override
  String get presetSectionAppearance => '외모 및 특징';

  @override
  String get presetSectionPersonality => '성격·심리 구조';

  @override
  String get presetSectionAddressing => '호칭 규칙';

  @override
  String get presetSectionLinguistic => '언어 스타일';

  @override
  String get presetSectionBehavior => '행동·비인간 특성';

  @override
  String get presetSectionInteraction => '상호작용 전략';

  @override
  String get presetSectionInternalMonologue => '내면의 독백';

  @override
  String get presetSectionEmotionalDepth => '감정 임계값';

  @override
  String get presetSectionKnowledgeFilter => '지식 필터';

  @override
  String get presetSectionNegativeConstraints => '절대 금기 / 네거티브 프롬프트';

  @override
  String get presetSectionExampleDialogue => '대화 예시';

  @override
  String get presetSectionUserProfile => '사용자 프로필';

  @override
  String get presetDetailOverview => '개요';

  @override
  String get presetDetailExample => '대화 예시';

  @override
  String get presetDetailNoWorldInfo => '이 카드에는 세계관 정보가 없습니다.';

  @override
  String get presetDetailNoExample => '대화 예시가 없습니다.';

  @override
  String get presetDetailNoIllustration => '일러스트 없음';

  @override
  String get presetDetailViewIllustration => '일러스트 보기';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return '항목 $entries · 스캔 깊이 $scanDepth · 예산 $budget tokens';
  }

  @override
  String get providersAndModels => '제공자 및 모델';

  @override
  String get conversationAndMemory => '대화 및 메모리';

  @override
  String get appearanceAndLanguage => '외관 및 언어';

  @override
  String get notificationsDataAbout => '알림, 데이터 및 정보';

  @override
  String get characters => '캐릭터';

  @override
  String get mcpServers => 'MCP 서버';

  @override
  String get addMcpServer => 'MCP 서버 추가';

  @override
  String get editMcpServer => 'MCP 서버 편집';

  @override
  String get deleteMcpServer => 'MCP 서버 삭제';

  @override
  String get mcpServerName => '서버 이름';

  @override
  String get mcpServerUrl => '서버 URL';

  @override
  String get mcpTransportLabel => '전송 방식';

  @override
  String get mcpTestConnection => '연결 테스트';

  @override
  String mcpConnectedToolsCount(int count) {
    return '연결 성공, $count개 도구 발견';
  }

  @override
  String get mcpNoToolsReturned => '연결됨, 반환된 도구 없음';

  @override
  String get mcpInvalidConfig => '이름과 유효한 URL을 입력하세요';

  @override
  String get mcpHeadersTitle => '요청 헤더';

  @override
  String get addHeader => '헤더 추가';

  @override
  String get headerKeyPlaceholder => '키 (예: Authorization)';

  @override
  String get headerValuePlaceholder => '값';

  @override
  String get mcpPlatformSupported => '현재 플랫폼은 HTTP / SSE MCP 도구 호출을 지원합니다.';

  @override
  String get mcpPlatformUnsupported => '현재 플랫폼은 도구 호출을 지원하지 않습니다.';

  @override
  String get inspectorMemoryAndLore => '메모리 및 세계관';

  @override
  String get worldInfoTriggerTest => '트리거 테스트';

  @override
  String get startChat => '대화 시작';

  @override
  String get editPreset => '프리셋 편집';

  @override
  String get enablePlatform => '이 제공자 활성화';

  @override
  String get availableModels => '사용 가능한 모델';

  @override
  String get defaultModelLabel => '기본 모델';

  @override
  String get addCustomModel => '사용자 정의 모델 추가';

  @override
  String get userProfileSummarySubtitle => '프로필, 성별 및 생일';

  @override
  String get pinnedConversations => '고정됨';

  @override
  String get recentConversations => '최근';

  @override
  String get exportAction => '내보내기';

  @override
  String get presetOverview => '캐릭터 설정';

  @override
  String get worldInfoSkipStageLocked => '단계 잠김';

  @override
  String get worldInfoSkipMetricLocked => '수치 조건 미충족';

  @override
  String presetIssueGrowthInvalid(String name) {
    return '\'$name\'의 성장 설정이 잘못되었거나 손상되어 일반 카드로 불러왔습니다';
  }

  @override
  String get lumenflowGrowthInvalid => '성장 설정 파일이 잘못되었거나 손상되어 건너뜁니다';

  @override
  String get lumenflowStageImagesInvalid => '일부 단계별 이미지가 잘못되었거나 손상되어 건너뜁니다';

  @override
  String get growthBadgeLabel => '성장형';

  @override
  String growthStageSummary(int count) {
    return '성장형 · $count단계';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return '성장형 · $count단계 · 다중 분기';
  }

  @override
  String get growthCurrentStage => '현재 단계';

  @override
  String get growthEndingBadge => '엔딩';

  @override
  String get growthCustomNickname => '특별 호칭';

  @override
  String get growthMetricsSection => '성장 지표';

  @override
  String get growthMilestonesSection => '성장 마일스톤';

  @override
  String get growthMilestonesEmpty => '아직 단계 전환이 일어나지 않았습니다. 대화를 이어가며 관계를 발전시켜 보세요.';

  @override
  String get growthControlsSection => '성장 제어';

  @override
  String get growthSwitchStage => '단계 전환';

  @override
  String get growthSwitchStageTitle => '단계 선택';

  @override
  String get growthLockAuto => '자동 성장 잠금';

  @override
  String get growthLockAutoDesc => '켜면 현재 단계를 유지하고 자동 전환을 일시 중지합니다';

  @override
  String get growthResetAction => '이 대화의 성장 초기화';

  @override
  String get growthResetTitle => '성장 진행도 초기화';

  @override
  String get growthResetConfirm => '이 대화의 단계, 성장 지표 및 마일스톤을 초기 상태로 되돌릴까요? 대화 내역은 삭제되지 않습니다.';

  @override
  String get growthMemoryCompressionOffHint => '자동 성장은 \'메모리 압축\'을 켜야 작동합니다. 현재도 수동으로 단계를 전환할 수 있습니다.';

  @override
  String growthStageChangedBanner(String stage) {
    return '단계 전환 · \'$stage\' 진입';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · \'$stage\' 진입';
  }

  @override
  String get growthSpoilerToggle => '전체 성장 단계 및 숨겨진 설정 보기';

  @override
  String get growthStagesOverview => '성장 단계 개요';

  @override
  String growthHiddenLoreCount(int count) {
    return '이 대화에서 해금 대기 중인 숨겨진 설정 $count개';
  }

  @override
  String get growthLockedEntryTitle => '잠긴 설정';

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return '해금됨 $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => '시뮬레이션 단계';

  @override
  String get growthPlaythroughNote => '성장 진행도는 이 대화에만 저장됩니다. 새 대화는 항상 초기 단계에서 시작합니다.';

  @override
  String get growthManualSwitchReason => '수동 단계 전환';

  @override
  String get growthLockedBadge => '잠금됨';

  @override
  String get premiumLiquidGlass => '고급 3D 리퀴드 글래스 굴절';

  @override
  String get premiumLiquidGlassDesc => 'Windows 및 Linux에서 전체 3D 렌즈 굴절 셰이더를 활성화합니다. 전환 시나 실행 직후 예열 중 잠시 버벅임이 발생할 수 있습니다.';

  @override
  String get builtinWebSearch => '웹 검색 및 가져오기';

  @override
  String get builtinWebSearchDesc => 'DeepSeek API로 실시간 웹 검색 및 웹페이지 본문 추출 수행';

  @override
  String get webSearchConfigTitle => '웹 검색 및 가져오기 설정';

  @override
  String get webSearchConfigDesc => 'DeepSeek 공식 검색 및 가져오기 API(/v1/tools/search, /v1/tools/fetch)를 통해 모델에 실시간 웹 검색과 Markdown 본문 추출 기능을 제공합니다.';

  @override
  String get webSearchApiKeyLabel => 'DeepSeek API Key';

  @override
  String get webSearchApiKeyPlaceholder => 'DeepSeek API Key 입력 (sk-...)';

  @override
  String get webSearchConfigured => 'DeepSeek API Key 설정됨';

  @override
  String get webSearchNotConfigured => 'DeepSeek API Key 미설정';

  @override
  String get webSearchConfigureButton => '설정';

  @override
  String get webSearchFillFromPlatform => 'DeepSeek 플랫폼에서 불러오기';

  @override
  String get webSearchTestConnection => '연결 테스트';

  @override
  String get webSearchTesting => '테스트 중...';

  @override
  String webSearchTestSuccess(int count) {
    return '연결 성공 ($count개 검색 결과 반환)';
  }

  @override
  String get webSearchApiKeyRequired => '먼저 DeepSeek API Key를 입력해 주세요';
}
