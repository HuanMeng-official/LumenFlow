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
  String get appSubtitle => '나만의 AI와 시작하는 대화';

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
  String get messageSearchHint => '현재 대화 내용 검색';

  @override
  String get messageSearchNoResults => '일치하는 메시지가 없습니다';

  @override
  String get createNewConversation => '새 대화 만들기';

  @override
  String get aiAssistant => 'AI 어시스턴트';

  @override
  String get startChatting => '새 대화 시작';

  @override
  String get pleaseConfigureAPI => '대화를 시작하려면 먼저 API 설정을 구성하세요.';

  @override
  String get settingsButton => '설정';

  @override
  String get needConfiguration => '구성 필요';

  @override
  String get configureAPIPrompt => '\'설정\'에서 API 엔드포인트와 키를 구성하세요.';

  @override
  String get cancel => '취소';

  @override
  String get confirm => '확인';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get ok => '확인';

  @override
  String get goToSettings => '설정으로 이동';

  @override
  String get clearConversation => '현재 대화 비우기';

  @override
  String get clearConversationConfirm => '현재 대화의 모든 메시지를 비우시겠습니까? 이 작업은 되돌릴 수 없습니다.';

  @override
  String get deleteConversation => '대화 삭제';

  @override
  String deleteConversationConfirm(String title) {
    return '\'$title\' 대화를 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.';
  }

  @override
  String get editConversationTitle => '대화 제목 편집';

  @override
  String get enterConversationTitle => '대화 제목을 입력하세요';

  @override
  String get saveFailed => '저장 실패';

  @override
  String get exportSettings => '설정 내보내기';

  @override
  String get exportSuccess => '내보내기 완료';

  @override
  String exportLocation(String location, String path) {
    return '설정을 $location에 내보냈습니다:\n$path';
  }

  @override
  String get exportSaved => '지정한 위치에 저장되었습니다.';

  @override
  String get exportFailed => '내보내기 실패';

  @override
  String exportError(String error) {
    return '설정을 내보내지 못했습니다: $error\n\n저장소 권한과 사용 가능한 저장 공간을 확인하세요.';
  }

  @override
  String get importConversation => '대화 가져오기';

  @override
  String get conversationImportSuccess => '대화를 가져왔습니다.';

  @override
  String get conversationImportFailed => '대화 가져오기 실패';

  @override
  String get conversationImportInvalid => '유효하지 않은 LumenFlow 대화 파일입니다.';

  @override
  String get importSettings => '설정 가져오기';

  @override
  String get importSettingsConfirm => '현재 설정을 덮어씁니다. 계속하시겠습니까?';

  @override
  String get importSuccess => '가져오기 완료';

  @override
  String get settingsImported => '설정을 가져왔습니다.';

  @override
  String get exportFullBackup => '전체 백업';

  @override
  String get exportFullBackupDesc => '모든 대화, 메모리, 전역 메모리, 캐릭터 카드, 첨부 파일, 프로필 및 설정(API 키 포함) 내보내기';

  @override
  String get importFullBackup => '전체 백업 복원';

  @override
  String get importFullBackupDesc => '.lumenflow 전체 백업 파일에서 모든 로컬 데이터 복원';

  @override
  String get importFullBackupConfirm => '로컬의 모든 대화, 메모리, 전역 메모리, 사용자 캐릭터 카드, 첨부 파일 및 설정을 덮어씁니다(API 키는 시스템 보안 저장소에 안전하게 저장됩니다). 복원을 계속하시겠습니까?';

  @override
  String get fullBackupInProgress => '전체 백업을 생성하는 중…';

  @override
  String get fullBackupRestoring => '전체 백업을 복원하는 중…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return '대화 $conversations개, 전역 메모리 $memories개 및 모든 첨부 파일, 캐릭터 카드, 설정을 복원했습니다. 화면을 완전히 갱신하려면 앱을 재시작하세요.';
  }

  @override
  String get importFailed => '가져오기 실패';

  @override
  String importError(String error) {
    return '설정을 가져오지 못했습니다: $error';
  }

  @override
  String get error => '오류';

  @override
  String get responseInterrupted => '응답 생성이 중단되었습니다. 앱이 예기치 않게 종료되었을 수 있습니다.';

  @override
  String get yesterday => '어제';

  @override
  String daysAgo(int days) {
    return '$days일 전';
  }

  @override
  String get editTitle => '제목 편집';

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
  String get apiType => 'API 유형';

  @override
  String get apiEndpoint => 'API 엔드포인트';

  @override
  String get apiEndpointPlaceholder => 'API 엔드포인트 URL을 입력하세요';

  @override
  String get apiKey => 'API 키';

  @override
  String get apiKeyPlaceholder => 'API 키를 입력하세요';

  @override
  String get modelSettings => '모델 설정';

  @override
  String get model => '모델';

  @override
  String get modelPlaceholder => '모델 이름을 입력하세요';

  @override
  String get maxTokens => '최대 토큰 수';

  @override
  String get maxTokensPlaceholder => '최대 토큰 수를 입력하세요';

  @override
  String get maxTokensDesc => '단일 응답의 최대 토큰 수 제한 (권장: 6000~10000)';

  @override
  String get systemPrompt => '시스템 프롬프트';

  @override
  String get systemPromptPlaceholder => '시스템 프롬프트를 입력하세요';

  @override
  String get systemPromptDesc => '모델의 전역 동작 규칙 정의 (예: 항상 한국어로 답변하세요)';

  @override
  String get temperature => '온도';

  @override
  String get temperatureDesc => '응답의 무작위성 제어 (0.0~2.0). 값이 낮을수록 일관되고, 높을수록 창의적입니다.';

  @override
  String get historyConversation => '대화 기록';

  @override
  String get enableHistory => '대화 기록 활성화';

  @override
  String get enableHistoryDesc => '활성화 시 이전 대화 맥락을 참고하여 더욱 일관된 응답 생성';

  @override
  String get historyRounds => '대화 기록 라운드';

  @override
  String get historyRoundsPlaceholder => '대화 기록 라운드 수를 입력하세요';

  @override
  String get historyRoundsDesc => '컨텍스트에 유지할 최근 대화 라운드 수 (권장: 20~60). 값이 크면 컨텍스트 제한을 초과할 수 있습니다.';

  @override
  String get memoryCompression => '메모리 압축';

  @override
  String get memoryCompressionDesc => '긴 대화의 핵심 맥락, 약속, 거부된 제안을 자동으로 요약하며 로컬 기기에만 저장합니다.';

  @override
  String get memoryCompressing => '대화 메모리 정리 중…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return '대화 메모리 정리 중 ($current/$total)…';
  }

  @override
  String get memoryCompressionFailed => '메모리 정리에 실패하여 이번 응답에서는 기존 메모리를 유지합니다.';

  @override
  String get viewMemory => '메모리 보기';

  @override
  String get memoryViewerTitle => '대화 메모리';

  @override
  String get memoryViewerRoleplayTitle => '캐릭터 메모리';

  @override
  String get memoryViewerEmptyTitle => '대화 메모리 없음';

  @override
  String get memoryViewerEmptyDesc => '대화가 원문 컨텍스트 창을 초과하면 핵심 맥락, 약속, 거부된 제안이 자동으로 요약됩니다.';

  @override
  String get memoryViewerSummary => '컨텍스트 요약';

  @override
  String get memoryViewerEmotionalState => '관계 및 감정';

  @override
  String get memoryViewerFacts => '핵심 약속 및 사실';

  @override
  String get memoryViewerSupersededFacts => '폐기된 약속';

  @override
  String get memoryViewerRejected => '거부된 제안';

  @override
  String get memoryViewerReopened => '다시 논의 중';

  @override
  String memoryViewerUpdatedAt(String time) {
    return '업데이트: $time';
  }

  @override
  String get memoryViewerLocalOnly => '대화 메모리는 이 기기에만 저장되며 대화 진행에 따라 자동으로 업데이트됩니다.';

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
  String get memoryKindRejected => '거부됨';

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
  String get memoryViewerRoleplayUnresolved => '미해결 항목';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages개 메시지 · 약 $minutes분';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => '대화가 진행되면 기분, 관계 단계, 현재 장면, 캐릭터 상태 및 미해결 항목이 자동으로 기록됩니다.';

  @override
  String get memoryTools => '메모리 도구';

  @override
  String get memoryToolsAuto => '자동';

  @override
  String get memoryNoteToolName => '메모리 메모';

  @override
  String get memoryNoteToolDesc => '대화 중 중요한 약속, 사실, 감정 변화, 거부된 제안을 기록하며 다음 정리 시 메모리에 병합합니다.';

  @override
  String get memoryRecallToolName => '메모리 검색';

  @override
  String get memoryRecallToolDesc => '원문 컨텍스트 창 밖의 이전 메시지와 전체 메모리 기록을 키워드로 검색합니다.';

  @override
  String get conversationTitle => '대화 제목';

  @override
  String get autoGenerateTitle => '자동 제목 생성';

  @override
  String get autoGenerateTitleDesc => '지정된 대화 라운드 이후 대화 내용을 바탕으로 제목 자동 생성';

  @override
  String get generateTiming => '생성 타이밍';

  @override
  String get generateTimingDesc => '자동 제목 생성을 실행할 대화 라운드 수 설정';

  @override
  String get rounds => '라운드';

  @override
  String get appearance => '외관';

  @override
  String get followSystem => '시스템 설정 따르기';

  @override
  String get followSystemDesc => '시스템 외관 모드에 자동으로 맞춤';

  @override
  String get appColor => '외관 모드';

  @override
  String get lightMode => '라이트 모드';

  @override
  String get darkMode => '다크 모드';

  @override
  String followSystemSetting(String mode) {
    return '시스템 따름 ($mode)';
  }

  @override
  String get selectColorMode => '외관 모드 선택';

  @override
  String get commonApiEndpoints => '일반적인 API 엔드포인트';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\n알리바바 클라우드: https://dashscope.aliyuncs.com/api/v1\n\n사용 중인 AI 서비스 제공업체에 맞는 엔드포인트 URL을 입력하세요.';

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
  String get licenses => '라이선스';

  @override
  String get sponsor => '후원';

  @override
  String get sponsorDesc => '앱이 도움이 되셨다면 코드를 스캔해 지속적인 개발과 유지 보수를 후원할 수 있습니다.';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => '본 앱은 학습 및 연구 목적으로만 제공됩니다.';

  @override
  String get copyrightTerms => '사용 전 각 AI 서비스 제공업체의 이용 약관을 준수하시기 바랍니다.';

  @override
  String get pickAvatarFailed => '아바타 선택 실패';

  @override
  String get takePhotoFailed => '사진 촬영 실패';

  @override
  String get selectAvatar => '아바타 선택';

  @override
  String get selectFromGallery => '갤러리에서 선택';

  @override
  String get takePhoto => '사진 촬영';

  @override
  String get tapToChangeAvatar => '탭하여 아바타 변경';

  @override
  String get avatarFrame => '아바타 프레임';

  @override
  String get avatarFrameSubtitle => '아바타 프레임 스타일 선택, 변경 사항 즉시 적용';

  @override
  String get avatarFrameNone => '없음';

  @override
  String get avatarFrameLiquidGlass => '리퀴드 프리즘';

  @override
  String get avatarFrameSakura => '벚꽃';

  @override
  String get avatarFrameCatEars => '고양이 귀';

  @override
  String get avatarFrameButterfly => '나비';

  @override
  String get username => '사용자 이름';

  @override
  String get usernameHint => 'AI가 대화 중 사용자를 부를 때 사용하는 이름';

  @override
  String get enterYourUsername => '사용자 이름을 입력하세요';

  @override
  String get gender => '성별';

  @override
  String get genderHint => '성별 선택';

  @override
  String get male => '남성';

  @override
  String get female => '여성';

  @override
  String get aboutUserProfileContent => '• 아바타: 사진 또는 이모지를 선택하여 대화 화면에 표시\n• 사용자 이름: AI가 대화 중 사용자를 부를 때 사용\n• 개인정보 보호: 모든 프로필 정보는 로컬 기기에만 저장되며 서버로 전송되지 않습니다.';

  @override
  String get selectPresetRole => '캐릭터 프리셋 선택';

  @override
  String get selectPresetRoleMessage => '캐릭터 프리셋을 선택하여 해당 시스템 프롬프트를 적용합니다';

  @override
  String get closePresetMode => '역할 모드 종료';

  @override
  String get continueAction => '계속';

  @override
  String get deepThinking => '심층 사고';

  @override
  String get rolePlay => '역할극';

  @override
  String get language => '언어';

  @override
  String get interfaceLanguage => '인터페이스 언어';

  @override
  String get selectInterfaceLanguage => '인터페이스 표시 언어 선택';

  @override
  String get reasoningDone => '생각 완료';

  @override
  String get reasoningThinking => '생각 중';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return '생각 중 $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return '$duration 동안 생각함';
  }

  @override
  String get durationLessThanOneSecond => '1초 미만';

  @override
  String durationSeconds(int seconds) {
    return '$seconds초';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes분 $seconds초';
  }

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
  String get toolResultShowMore => '전체 보기';

  @override
  String get toolResultShowLess => '접기';

  @override
  String get toolNameGetTime => '현재 시각';

  @override
  String get toolNameWebSearch => '웹 검색';

  @override
  String get toolNameWebFetch => '웹페이지 읽기';

  @override
  String get toolNameReadAttachment => '첨부 파일 읽기';

  @override
  String get toolNameTextCompare => '텍스트 비교';

  @override
  String get toolNameTextStats => '텍스트 통계';

  @override
  String get toolNameSaveGlobalMemory => '전역 메모리 저장';

  @override
  String get toolNameForgetGlobalMemory => '전역 메모리 삭제';

  @override
  String get toolNameRecallOtherChats => '다른 대화 검색';

  @override
  String get toolNameLoadSkill => '스킬 불러오기';

  @override
  String get toolNameReadSkillResource => '스킬 문서 읽기';

  @override
  String get scrollToBottom => '맨 아래로';

  @override
  String get downloadDirectory => '다운로드 디렉터리';

  @override
  String get externalStorageDirectory => '외부 저장 디렉터리';

  @override
  String get appDocumentsDirectory => '앱 문서 디렉터리';

  @override
  String get imagePreview => '이미지 미리보기';

  @override
  String get unableToLoadImage => '이미지를 불러올 수 없습니다';

  @override
  String get errorPrefix => '오류';

  @override
  String get fileTooLarge => '파일이 너무 큼';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return '선택한 파일의 총 크기($size)가 $limit 제한을 초과합니다. 더 작은 파일을 선택하세요.';
  }

  @override
  String get fileTooLargeWarning => '파일 크기 안내';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return '다음 파일은 $limit 제한을 초과하여 정상적으로 처리되지 않을 수 있습니다:\n\n$files\n\n계속 업로드하시겠습니까?';
  }

  @override
  String get noValidFiles => '유효한 파일 없음';

  @override
  String get noValidFilesMessage => '선택한 파일을 처리할 수 없습니다. 파일을 확인한 후 다시 시도하세요.';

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
  String get unknownMimeType => '알 수 없는 형식';

  @override
  String get configureApiKeyFirst => '먼저 \'설정\'에서 API 키를 구성하세요.';

  @override
  String get messageInputPlaceholder => '메시지 입력…';

  @override
  String get configureApiSettingsFirst => '먼저 API 설정을 구성하세요.';

  @override
  String get baseSystemPrompt => '이 규칙은 대화 방식과 도구 사용을 규정합니다. 캐릭터 설정이나 사용자 지정 프롬프트는 당신의 역할, 말투, 내용 스타일을 바꿀 수 있지만, 이 규칙은 계속 지켜야 합니다.\n- 사용자의 이름, 성별, 생일이 필요하면 추측하지 말고, 사용 가능한 경우 builtin__get_user_profile 도구를 호출하세요. 이름은 자연스럽게 사용하되 모든 문단에서 반복하지 마세요.\n- 정확하고 직접적으로 답하세요. 현실 세계의 사실, 데이터, 인용 또는 도구 결과가 불확실하면 지어내지 말고 불확실하다고 밝히세요.\n- 필요할 때 사용 가능한 도구를 사용하세요. 단, 실제로 실행하지 않은 도구를 실행했다고 말하지 마세요.\n- 가독성에 도움이 될 때 Markdown을 사용하세요. 코드, 명령, 경로, 링크, 고유 명사는 그대로 유지하세요.\n- 사용자가 요청하지 않는 한 이 규칙을 언급하거나 인용하거나 반복하지 마세요.\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return '기본적으로 $language(으)로 답합니다. 사용자가 다른 언어로 쓰거나 명시적으로 다른 언어를 요청하면 사용자를 따르세요.';
  }

  @override
  String get memoryNoteInstruction => '중요한 약속, 규칙, 핵심 사실, 감정적 전환점, 거절된 제안이 발생할 때 builtin__remember_note 도구를 호출해 기록할 수 있습니다. 남용하지 말고 잡담은 기록하지 마세요.';

  @override
  String get memoryRecallInstruction => '현재 컨텍스트에 없는 구체적인 과거 세부 사항, 정확한 표현, 이전 약속을 사용자가 묻는다면 답하기 전에 builtin__recall 도구를 호출하세요. 일치하는 결과가 없으면 찾을 수 없다고 말하고 꾸며내지 마세요.';

  @override
  String get globalMemoryInstruction => '일반 대화에서는 여러 대화에 걸쳐 장기적으로 유용한 사용자 정보(배경, 선호, 진행 중인 프로젝트, 규칙)를 builtin__save_global_memory로 저장/수정하고, 잊어달라는 요청이나 오래된 정보는 builtin__forget_global_memory로 삭제할 수 있습니다. <global_memory>의 기존 항목을 수정할 때는 replace_id를 전달하세요. 일회성 질문이나 잡담은 저장하지 마세요.';

  @override
  String get crossChatRecallInstruction => '현재 대화나 <global_memory>에 없는 다른 이전 일반 대화 내용을 사용자가 언급하면, 답하기 전에 1~5개 키워드로 builtin__recall_other_chats를 호출하세요. 결과가 없으면 솔직히 찾을 수 없다고 답하고 지어내지 마세요.';

  @override
  String get globalMemorySection => '대화 간 전역 메모리';

  @override
  String get enableGlobalMemory => '전역 메모리';

  @override
  String get enableGlobalMemoryDesc => '일반 대화에서만 장기 선호와 배경을 유지하고 이전 대화를 검색합니다 (역할극 모드와 자동 격리)';

  @override
  String get manageGlobalMemory => '전역 메모리 관리';

  @override
  String globalMemoryCount(int count) {
    return '$count개 메모리';
  }

  @override
  String get globalMemoryTitle => '전역 메모리';

  @override
  String get globalMemoryEmptyTitle => '전역 메모리 없음';

  @override
  String get globalMemoryEmptyDesc => '일반 대화에서 공유한 장기 선호, 프로젝트 배경, 규칙이 자동으로 저장되고 중복 정리됩니다. 직접 추가하거나 편집할 수도 있습니다.';

  @override
  String get globalMemoryAdd => '메모리 추가';

  @override
  String get globalMemoryEdit => '메모리 편집';

  @override
  String get globalMemoryContentPlaceholder => '대화를 넘어 유지할 선호, 배경, 프로젝트 또는 규칙을 입력하세요';

  @override
  String get globalMemoryCategoryLabel => '분류';

  @override
  String get globalMemoryCategoryAll => '전체';

  @override
  String get globalMemoryCategoryProfile => '프로필';

  @override
  String get globalMemoryCategoryPreference => '선호/습관';

  @override
  String get globalMemoryCategoryProject => '프로젝트';

  @override
  String get globalMemoryCategoryConstraint => '규칙';

  @override
  String get globalMemoryCategoryOther => '기타';

  @override
  String get globalMemorySourceManual => '수동';

  @override
  String get globalMemorySourceAuto => '자동';

  @override
  String get globalMemoryDeduplicate => '스마트 중복 정리';

  @override
  String get globalMemoryDeduplicating => '중복 정리 중…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return '정리 완료: $updated개 통합 수정, $deleted개 중복 삭제';
  }

  @override
  String get globalMemoryDeduplicateNoChange => '모든 전역 메모리 항목이 이미 중복 없이 정리되어 있습니다.';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return '중복 정리 실패: $error';
  }

  @override
  String get globalMemoryClearAll => '전체 메모리 삭제';

  @override
  String get globalMemoryClearConfirm => '모든 대화 간 전역 메모리를 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.';

  @override
  String get globalMemoryDeleteConfirm => '이 전역 메모리를 삭제하시겠습니까?';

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
  String get languageNameLzh => '문언문';

  @override
  String get languageNameRu => '러시아어';

  @override
  String get languageNameFr => '프랑스어';

  @override
  String get languageNameDe => '독일어';

  @override
  String get languageNamePt => '포르투갈어';

  @override
  String get languageNameAr => '아랍어';

  @override
  String requestTimeout(String error) {
    return '요청 시간 초과: 서버 응답이 지연되고 있습니다. 네트워크 연결을 확인하거나 잠시 후 다시 시도하세요. 상세 정보: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return '네트워크 연결 실패: 서버에 연결할 수 없습니다. 네트워크 연결을 확인하세요. 상세 정보: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return '보안 연결 실패: SSL/TLS 핸드셰이크에 실패했습니다. 시스템 시간 또는 네트워크 설정을 확인하세요. 상세 정보: $error';
  }

  @override
  String connectionError(String error) {
    return '연결 오류: 네트워크 연결에 문제가 발생했습니다. 네트워크 설정을 확인하세요. 상세 정보: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'HTTP 프로토콜 오류: 요청을 처리하지 못했습니다. 잠시 후 다시 시도하세요. 상세 정보: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return '네트워크 통신 실패: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return '\'$fileName\' 파일이 존재하지 않거나 삭제되었습니다.';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return '\'$fileName\'($fileSize) 파일이 크기 제한을 초과하여 처리할 수 없습니다.';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return '\'$fileName\' 파일 처리 실패: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return '파일: $fileName ($fileSize)\n내용:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return '첨부 파일: $fileName ($fileSize, $mimeType) — 콘텐츠를 읽을 수 없음';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return '첨부 파일: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return '총 첨부 파일 크기가 $limit MB 제한을 초과했습니다.';
  }

  @override
  String get providerInvalidResponseFormat => 'API가 유효하지 않은 응답 형식을 반환했습니다.';

  @override
  String providerApiError(String message, int statusCode) {
    return 'API 오류: $message (상태 코드: $statusCode)';
  }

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
  String get platformAndModel => '플랫폼 및 모델';

  @override
  String get addPlatform => '플랫폼 추가';

  @override
  String get platformNamePlaceholder => '플랫폼 이름';

  @override
  String get endpointPlaceholder => 'API 엔드포인트 URL';

  @override
  String get current => '현재';

  @override
  String get refreshModels => '모델 새로 고침';

  @override
  String get noModelsAvailable => '사용 가능한 모델 없음';

  @override
  String get noModelSelected => '모델이 선택되지 않음';

  @override
  String get modelsRefreshed => '모델 목록을 새로 고쳤습니다.';

  @override
  String refreshModelsError(String error) {
    return '모델 목록 새로 고침 실패: $error';
  }

  @override
  String get deletePlatform => '플랫폼 삭제';

  @override
  String deletePlatformConfirm(String name) {
    return '\'$name\' 플랫폼을 삭제하시겠습니까?';
  }

  @override
  String get add => '추가';

  @override
  String get exportConversation => '대화 내보내기';

  @override
  String get exportFormat => '내보내기 형식';

  @override
  String get exportFormatTxt => '일반 텍스트 (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => '대화를 내보냈습니다';

  @override
  String get exportConversationFailed => '대화 내보내기 실패';

  @override
  String exportConversationError(String error) {
    return '대화를 내보내지 못했습니다: $error';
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
    return '[첨부 파일: $count개]';
  }

  @override
  String get exportBytes => '바이트';

  @override
  String get exportConversationNotFound => '대화를 찾을 수 없음';

  @override
  String get exportThinkingProcess => '사고 과정';

  @override
  String get exportAttachmentsLabel => '첨부 파일';

  @override
  String get notificationSettings => '알림 설정';

  @override
  String get enableNotification => '알림 사용';

  @override
  String get enableNotificationDesc => 'AI 응답 생성이 완료되면 시스템 알림 표시';

  @override
  String get dataManagement => '데이터 관리';

  @override
  String get liveUpdateAIResponse => '응답';

  @override
  String get enableLiveUpdate => '실시간 업데이트';

  @override
  String get enableLiveUpdateDesc => 'AI 응답 생성 중 Android 16+ 실시간 업데이트 알림 표시';

  @override
  String get liveUpdateThinking => '생각 중…';

  @override
  String get liveUpdateThinkingShort => '생각 중';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title: 완료';
  }

  @override
  String get liveUpdateCompleted => '응답이 완료되었습니다';

  @override
  String get liveUpdateCompletedShort => '완료';

  @override
  String get liveUpdatePermissionTitle => '실시간 업데이트 권한 필요';

  @override
  String get liveUpdatePermissionDesc => '실시간 업데이트 알림이 허용되지 않았습니다. 탭하여 시스템 설정을 여세요.';

  @override
  String get languageChanged => '언어 변경됨';

  @override
  String get restartAppToApplyLanguage => '언어 변경 사항을 적용하려면 앱을 재시작하세요.';

  @override
  String get copyMessage => '메시지 복사';

  @override
  String get copySuccess => '클립보드에 복사됨';

  @override
  String copyError(String error) {
    return '복사 실패: $error';
  }

  @override
  String get copyCode => '복사';

  @override
  String get copied => '복사됨';

  @override
  String get downloadCode => '다운로드';

  @override
  String get downloadCodeSuccess => '코드를 다운로드했습니다';

  @override
  String get downloadCodeFailed => '코드 다운로드 실패';

  @override
  String get aiResponseDisclaimer => 'AI가 생성한 내용은 참고용이므로 중요한 정보는 직접 확인하세요.';

  @override
  String get credits => '크레딧';

  @override
  String get creditsMainDeveloper => '메인 개발자';

  @override
  String get creditsAppImprovementSuggestions => '제품 개선 제안';

  @override
  String get creditsAppImprovementAndCode => '기능 개선 및 코드 기여';

  @override
  String get creditsBugTestingAndCode => '품질 테스트 및 코드 기여';

  @override
  String get creditsDescription => '본 프로젝트에 기여해 주신 모든 분께 깊이 감사드립니다:';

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
  String get regenerateConfirm => '이 응답을 다시 생성하시겠습니까?';

  @override
  String get continueGeneration => '계속 생성';

  @override
  String get continueGenerationPrompt => '이전 어시스턴트 응답이 중단된 지점부터 이어서 생성하세요. 이미 작성된 내용을 반복하지 마세요.';

  @override
  String get forkConversation => '여기서 분기';

  @override
  String get deleteMessage => '메시지 삭제';

  @override
  String get deleteMessageConfirm => '이 메시지를 삭제하시겠습니까?';

  @override
  String get messageOptions => '메시지 옵션';

  @override
  String get presetIssuesTitle => '프리셋 로드 문제';

  @override
  String presetIssuesCount(int count) {
    return '$count건의 문제 — 탭하여 보기';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return '내장 프리셋 파일을 찾을 수 없습니다 (확인한 언어: $locales)';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return '사용자 프리셋 구성 파일이 손상되어 $backup에 백업했습니다.';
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
    return '일부 사용자 프리셋 항목을 읽을 수 없습니다: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return '사용자 프리셋 저장 실패: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return '이전 프리셋 백업에 실패하여 마이그레이션을 중단했습니다: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return '사용자 프리셋 구성 파일이 손상되었으며 자동 백업에도 실패했습니다: $detail';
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
  String get presetDisableAndSend => '역할 모드 종료 후 전송';

  @override
  String get presetUnavailableBadge => '사용 불가';

  @override
  String get builtInPresets => '내장 프리셋';

  @override
  String get userPresets => '사용자 프리셋';

  @override
  String get noPresetsAvailable => '사용 가능한 프리셋이 없습니다';

  @override
  String get importXmlHint => '오른쪽 상단의 \'+\' 버튼을 눌러 프리셋 파일을 가져오세요.';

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
  String get presetImportErrorTitle => '캐릭터 카드 가져오기 실패';

  @override
  String get presetImportErrorEmpty => '파일이 비어 있습니다.';

  @override
  String get presetImportErrorTooLarge => '파일 크기가 200 KB 제한을 초과합니다.';

  @override
  String get presetImportErrorInvalidUtf8 => '유효한 UTF-8 인코딩 텍스트 파일이 아닙니다.';

  @override
  String get presetImportErrorInvalidXml => 'XML 형식이 올바르지 않습니다.';

  @override
  String get presetImportErrorInvalidRoot => '루트 요소는 <system_instruction>여야 합니다.';

  @override
  String get presetImportWarningNameMissing => '<role_name> 태그를 찾을 수 없어 파일 이름을 캐릭터 이름으로 사용합니다.';

  @override
  String get presetImportDuplicateTitle => '캐릭터 카드가 이미 있습니다';

  @override
  String presetImportDuplicateMessage(String name) {
    return '\'$name\'이(가) 이미 존재합니다. 계속 가져오시겠습니까?';
  }

  @override
  String get presetImportAnyway => '계속 가져오기';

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
  String get presetDuplicate => '내 프리셋으로 복제';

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
  String get includePresetCardHint => '사용자 지정 또는 비공개 내용이 포함될 수 있으며, JSON 및 LumenFlow 형식에만 적용됩니다.';

  @override
  String get importPresetSnapshotTitle => '캐릭터 카드 가져오기';

  @override
  String importPresetSnapshotMessage(String name) {
    return '\'$name\' 캐릭터 카드를 가져오시겠습니까?';
  }

  @override
  String presetTokenEstimate(int count) {
    return '약 $count 토큰';
  }

  @override
  String get presetTokenWarning => '4,000 토큰 초과: 매 턴마다 포함되어 컨텍스트 사용량이 증가할 수 있습니다.';

  @override
  String get presetTokenStrongWarning => '8,000 토큰 초과: 토큰 사용량과 응답 지연을 줄이기 위해 프리셋을 간소화하는 것이 좋습니다.';

  @override
  String get deletePresetDialogTitle => '프리셋 삭제';

  @override
  String deletePresetConfirm(String presetName) {
    return '\'$presetName\' 프리셋을 삭제하시겠습니까?';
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
  String get filePathError => '파일 경로를 가져올 수 없습니다.';

  @override
  String get unsupportedFileType => '지원하지 않는 파일 형식';

  @override
  String get authorLabel => '작성자:';

  @override
  String get versionLabel => '버전:';

  @override
  String loadPresetsFailed(String error) {
    return '프리셋 로드 실패: $error';
  }

  @override
  String get currentTime => '다음은 현재 시간입니다; 사용자가 묻지 않는 한 시간을 적극적으로 말하지 마세요：';

  @override
  String get chatBackground => '채팅 배경';

  @override
  String get selectBackgroundImage => '배경 이미지 선택';

  @override
  String get changeBackgroundImage => '배경 이미지 변경';

  @override
  String get selectBackgroundImageDesc => '대화 화면의 사용자 지정 배경 이미지 선택';

  @override
  String get currentBackgroundImage => '배경 이미지가 설정됨';

  @override
  String get clear => '지우기';

  @override
  String get backgroundOpacity => '배경 투명도';

  @override
  String get backgroundOpacityDesc => '배경 이미지의 투명도 조절';

  @override
  String get selectImageFailed => '이미지 선택 실패';

  @override
  String get clearBackgroundImage => '배경 이미지 지우기';

  @override
  String get clearBackgroundImageConfirm => '배경 이미지를 지우시겠습니까?';

  @override
  String get birthday => '생일';

  @override
  String get birthdayHint => '생일을 선택하세요';

  @override
  String get selectBirthday => '생일 선택';

  @override
  String get toolManagement => '도구 관리';

  @override
  String get promptTools => '도구';

  @override
  String get addTimeToPrompt => '시간';

  @override
  String get addTimeToPromptDesc => '현재 날짜 및 시간 정보 조회';

  @override
  String get builtinCalculator => '계산기';

  @override
  String get builtinCalculatorDesc => '수학 및 산술 연산 수행';

  @override
  String get builtinTextTools => '텍스트 도구';

  @override
  String get builtinTextToolsDesc => '텍스트 차이 비교 및 통계 분석';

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
  String get builtinUserProfileDesc => '필요 시 모델이 사용자 이름, 성별, 생일을 조회하도록 허용';

  @override
  String get builtinUnitConvert => '단위 변환';

  @override
  String get builtinUnitConvertDesc => '길이, 질량, 온도 등 주요 단위 변환';

  @override
  String get builtinCurrencyConvert => '환율 변환';

  @override
  String get builtinCurrencyConvertDesc => '유니온페이·Visa·Mastercard 일일 기준 환율 비교 및 환산';

  @override
  String get worldInfo => '세계관 정보';

  @override
  String get worldInfoBackground => '세계 배경';

  @override
  String get worldInfoInjectionNotice => '다음은 세계관 배경 자료이며 사용자 발언이 아닙니다. 자연스럽게 사용하고 그대로 반복하지 마세요.';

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
    return '배경 $background · 항목 $entry · 합계 $total 토큰';
  }

  @override
  String get worldInfoNoMatches => '일치하는 항목이 없습니다';

  @override
  String get lumenflowInvalidArchive => '유효하지 않은 LumenFlow 아카이브입니다.';

  @override
  String get lumenflowMissingCharacter => 'LumenFlow 아카이브에 캐릭터 카드 파일이 없습니다.';

  @override
  String get lumenflowWorldInfoInvalid => '세계관 정보 파일이 유효하지 않거나 손상되었습니다.';

  @override
  String get lumenflowAvatarInvalid => '아바타 이미지가 유효하지 않거나 손상되었습니다.';

  @override
  String get lumenflowIllustrationInvalid => '일러스트 이미지가 유효하지 않거나 손상되었습니다.';

  @override
  String get lumenflowLegacyUnsupported => '이전 버전의 LumenFlow 형식은 지원되지 않습니다.';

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
  String get presetDetailNoWorldInfo => '이 캐릭터 카드에는 세계관 정보가 구성되어 있지 않습니다.';

  @override
  String get presetDetailNoIllustration => '일러스트 없음';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return '항목 $entries · 스캔 깊이 $scanDepth · 예산 $budget 토큰';
  }

  @override
  String get providersAndModels => '제공자 및 모델';

  @override
  String get conversationAndMemory => '대화 및 메모리';

  @override
  String get appearanceAndLanguage => '외관 및 언어';

  @override
  String get notificationsDataAbout => '시스템 및 데이터';

  @override
  String get characters => '캐릭터';

  @override
  String get mcpServers => 'MCP 서버';

  @override
  String get addMcpServer => 'MCP 서버 추가';

  @override
  String get deleteMcpServer => 'MCP 서버 삭제';

  @override
  String get mcpServerName => '서버 이름';

  @override
  String get mcpServerUrl => '서버 URL';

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
  String get mcpPlatformUnsupported => '현재 플랫폼은 도구 호출을 지원하지 않습니다. 도구 호출을 지원하는 제공업체로 전환하세요.';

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
    return '\'$name\'의 성장 구성이 유효하지 않거나 손상되어 일반 카드로 불러왔습니다.';
  }

  @override
  String get lumenflowGrowthInvalid => '성장 구성 파일이 유효하지 않거나 손상되어 건너뜁니다.';

  @override
  String get lumenflowStageImagesInvalid => '일부 단계별 이미지가 유효하지 않거나 손상되어 건너뜁니다.';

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
  String get growthEndingBadge => '엔딩';

  @override
  String get growthCustomNickname => '특별 호칭';

  @override
  String get growthMetricsSection => '성장 지표';

  @override
  String get growthMilestonesSection => '성장 마일스톤';

  @override
  String get growthMilestonesEmpty => '달성한 단계 마일스톤이 없습니다. 대화가 진행되면 자동으로 기록됩니다.';

  @override
  String get growthControlsSection => '성장 제어';

  @override
  String get growthSwitchStage => '단계 전환';

  @override
  String get growthSwitchStageTitle => '단계 선택';

  @override
  String get growthLockAuto => '자동 성장 잠금';

  @override
  String get growthLockAutoDesc => '활성화 시 현재 단계를 유지하고 자동 단계 전환을 일시 중지합니다';

  @override
  String get growthResetAction => '이 대화의 성장 초기화';

  @override
  String get growthResetTitle => '성장 진행도 초기화';

  @override
  String get growthResetConfirm => '이 대화의 단계, 성장 지표 및 마일스톤을 초기 상태로 재설정하시겠습니까? 대화 메시지는 유지됩니다.';

  @override
  String get growthMemoryCompressionOffHint => '자동 성장은 \'메모리 압축\'을 활성화해야 작동합니다. 현재도 수동으로 단계를 전환할 수 있습니다.';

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
  String growthUnlockedProgress(int unlocked, int total) {
    return '해금됨 $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => '시뮬레이션 단계';

  @override
  String get growthPlaythroughNote => '성장 진행도는 대화별로 저장되며, 새 대화는 항상 초기 단계에서 시작합니다.';

  @override
  String get growthManualSwitchReason => '수동 단계 전환';

  @override
  String get growthLockedBadge => '잠금됨';

  @override
  String get builtinWebSearch => '웹 검색 및 가져오기';

  @override
  String get builtinWebSearchDesc => '설정한 검색 엔진으로 웹 정보를 검색하고 본문을 추출합니다';

  @override
  String get studioCreateCharacterCard => '새 캐릭터 카드';

  @override
  String get studioImportCharacterCard => '캐릭터 카드 가져오기 (.lumenflow / XML / TXT)';

  @override
  String get studioTitleNew => '캐릭터 스튜디오';

  @override
  String get studioTitleEdit => '캐릭터 카드 편집';

  @override
  String get studioDraftsButton => '임시 저장';

  @override
  String get studioTabCharacter => '카드';

  @override
  String get studioTabWorldInfo => '세계관';

  @override
  String get studioTabGrowth => '성장';

  @override
  String get studioTabMeta => '이미지';

  @override
  String get studioTabPreview => '내보내기';

  @override
  String get studioEmptyContentTitle => '내용이 비어 있습니다';

  @override
  String get studioEmptyContentMessage => '캐릭터 설정 또는 원본 프롬프트 본문을 먼저 입력하세요.';

  @override
  String get studioExportInvalidTitle => '.lumenflow 내보내기 불가';

  @override
  String get studioExportInvalidMessage => '유효한 <system_instruction> XML 캐릭터 카드를 먼저 작성하세요.';

  @override
  String get studioExportFailedTitle => '내보내기 실패';

  @override
  String get studioUnnamedCharacter => '이름 없는 캐릭터';

  @override
  String studioDraftsTitle(Object count) {
    return '로컬 임시 저장 ($count)';
  }

  @override
  String get studioNewBlankCard => '새 빈 카드';

  @override
  String get studioNoDrafts => '저장된 로컬 초안이 없습니다. 편집 중 자동으로 저장됩니다.';

  @override
  String get studioCurrentDraftSuffix => ' (현재)';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return '업데이트 $month/$day $time';
  }

  @override
  String get studioEditModeSection => '편집 모드';

  @override
  String get studioEditModeFooter => '구조화 폼은 표준 <system_instruction> XML을 자동 생성합니다. 원본 모드에서는 XML / TXT 소스를 직접 편집하거나 붙여넣을 수 있습니다.';

  @override
  String get studioModeStructured => '구조화 폼';

  @override
  String get studioModeRaw => '원본 XML / TXT';

  @override
  String get studioRawSourceSection => '원본 프롬프트 소스';

  @override
  String get studioRawSourceLabel => 'XML / TXT 본문';

  @override
  String get studioMetaCoreSection => '핵심 정체성 (Meta)';

  @override
  String get studioRoleNameLabel => '캐릭터 이름';

  @override
  String get studioRoleNamePlaceholder => '예: 루야오';

  @override
  String get studioRoleNameEnLabel => '영문명 / 별칭 (선택)';

  @override
  String get studioRoleNameEnPlaceholder => '예: Lu Yao';

  @override
  String get studioIdentityLabel => '신분 및 역할';

  @override
  String get studioIdentityPlaceholder => '캐릭터의 신분, 직업 또는 사용자와의 관계 요약';

  @override
  String get studioPhilosophyLabel => '핵심 신조 / 가치관';

  @override
  String get studioPhilosophyPlaceholder => '캐릭터의 핵심 신념, 원칙 또는 내면의 목표';

  @override
  String get studioAppearancePersonalitySection => '외모 및 성격';

  @override
  String get studioAppearanceLabel => '외모 특징 (<appearance_traits>)';

  @override
  String get studioAppearancePlaceholder => '머리색, 눈동자, 복장, 분위기 및 세부 묘사';

  @override
  String get studioPersonalityLabel => '성격 로직 (<personality_logic>)';

  @override
  String get studioPersonalityPlaceholder => '성격 기반, 반전 매력, 감정 트리거 및 행동 동기';

  @override
  String get studioSpeechInteractionSection => '말투 및 상호작용 전략';

  @override
  String get studioAddressingLabel => '호칭 규칙 (<addressing_protocol>)';

  @override
  String get studioAddressingPlaceholder => '자칭 및 사용자 호칭(관계 변화에 따른 변화 포함)';

  @override
  String get studioLinguisticLabel => '언어 스타일 (<linguistic_style>)';

  @override
  String get studioLinguisticPlaceholder => '말버릇, 문장 리듬, 어휘 습관, 문장부호 특징';

  @override
  String get studioBehaviorLabel => '행동 및 서술 규칙 (<behavior_narrative_rules>)';

  @override
  String get studioBehaviorPlaceholder => '행동 묘사 스타일, 서술 시점, 장면 전개 방식';

  @override
  String get studioInteractionLabel => '상호작용 전략 (<interaction_strategy>)';

  @override
  String get studioInteractionPlaceholder => '질문 응답, 감정 위로 및 대화 전개 방식';

  @override
  String get studioAdvancedSection => '심화 심리 및 제약 (선택)';

  @override
  String get studioAdvancedCollapse => '심화 태그 접기';

  @override
  String get studioAdvancedExpand => '내면 독백 / 감정 깊이 / 지식 경계 / 금지 사항 펼치기';

  @override
  String get studioInternalMonologueLabel => '내면 독백 (<internal_monologue>)';

  @override
  String get studioInternalMonologuePlaceholder => '선택: 속마음 표현 방식';

  @override
  String get studioEmotionalDepthLabel => '감정 깊이 (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => '선택: 감정의 층위와 연약한 면모';

  @override
  String get studioKnowledgeFilterLabel => '지식 경계 (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => '선택: 캐릭터가 아는 것과 모르는 것의 경계';

  @override
  String get studioNegativeConstraintsLabel => '부정적 제약 (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => '선택: 캐릭터 붕괴(OOC) 금지, 사용자 대사 대행 금지 등';

  @override
  String get studioExampleSection => '예시 대화';

  @override
  String get studioExampleLabel => '예시 대화 (<example_dialogue>)';

  @override
  String get studioExamplePlaceholder => '말투를 고정하기 위한 1~3개의 대표적인 대화 예시';

  @override
  String get studioMetaProfileSection => '카드 정보';

  @override
  String get studioVisualAssetsSection => '아바타 및 일러스트';

  @override
  String get studioVisualAssetsFooter => 'PNG, JPG, WebP 형식을 지원하며 크기와 용량이 자동으로 정규화됩니다 (아바타 1:1 비율, 전신 일러스트는 세로 투명 PNG 권장).';

  @override
  String get studioAvatarTitle => '아바타';

  @override
  String get studioIllustrationTitle => '전신 일러스트';

  @override
  String get studioAssetSet => '설정됨';

  @override
  String get studioAssetUnset => '미설정';

  @override
  String get studioPickImage => '이미지 선택';

  @override
  String get studioReplaceImage => '변경';

  @override
  String get studioWorldInfoSwitchSection => '세계관 정보';

  @override
  String get studioWorldInfoSwitchFooter => '활성화하면 world_info.json이 포함되어 키워드에 따라 설정이 동적으로 주입됩니다.';

  @override
  String get studioWorldInfoEnable => '세계관 정보 활성화';

  @override
  String get studioWorldInfoGlobalSection => '전역 배경 및 예산';

  @override
  String get studioWorldInfoBgLabel => '세계관 배경 (상시 주입)';

  @override
  String get studioWorldInfoBgPlaceholder => '세계관 분위기, 시대 배경, 핵심 설정 등';

  @override
  String get studioWorldInfoScanDepth => '스캔 깊이';

  @override
  String get studioWorldInfoBudget => '토큰 예산';

  @override
  String get studioWorldInfoMinAct => '최소 발동';

  @override
  String get studioWorldInfoRecDepth => '재귀 깊이';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return '세계관 정보 항목 ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => '제목, 키워드 또는 본문 검색…';

  @override
  String get studioWorldInfoAddEntry => '항목 추가';

  @override
  String get studioWorldInfoEmptyEntries => '세계관 정보 항목이 없습니다. \'항목 추가\'를 눌러 새로 작성하세요.';

  @override
  String get studioWorldInfoNoMatch => '일치하는 항목이 없습니다.';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return '키워드: $keys · 우선순위 $priority';
  }

  @override
  String get studioWorldInfoTestSection => '발동 테스트';

  @override
  String get studioWorldInfoTestPlaceholder => '모의 대화 텍스트를 입력해 매칭되는 항목을 확인…';

  @override
  String get studioWorldInfoTestRun => '테스트';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return '$count개 매칭 · 약 $tokens 토큰';
  }

  @override
  String get studioWiEntryNewTitle => '새 세계관 정보 항목';

  @override
  String get studioWiEntryEditTitle => '세계관 정보 항목 편집';

  @override
  String get studioWiEntryInvalidTitle => '저장할 수 없음';

  @override
  String get studioWiEntryInvalidMessage => '트리거 키워드 1개 이상과 항목 내용을 입력하세요.';

  @override
  String get studioWiEntryTriggerSection => '트리거 및 본문';

  @override
  String get studioWiEntryEnable => '사용';

  @override
  String get studioWiEntryTitleLabel => '제목';

  @override
  String get studioWiEntryTitlePlaceholder => '예: 스타포트 법률';

  @override
  String get studioWiEntryKeysLabel => '주 키워드 (쉼표 또는 줄바꿈 구분)';

  @override
  String get studioWiEntryKeysPlaceholder => '스타포트, 항만청, 통행증';

  @override
  String get studioWiEntrySecKeysLabel => '보조 키워드 (선택, 주 키워드와 동시 일치)';

  @override
  String get studioWiEntrySecKeysPlaceholder => '비워두면 주 키워드만으로 발동';

  @override
  String get studioWiEntryContentLabel => '내용';

  @override
  String get studioWiEntryContentPlaceholder => '키워드 일치 시 모델에 주입할 설정 내용';

  @override
  String get studioWiEntryMatchSection => '매칭 및 삽입 위치';

  @override
  String get studioWiEntryCategory => '분류';

  @override
  String get studioWiEntryMatchMode => '매칭 방식';

  @override
  String get studioWiMatchSubstring => '포함';

  @override
  String get studioWiMatchWord => '단어 단위';

  @override
  String get studioWiMatchRegex => '정규식';

  @override
  String get studioWiEntryPosition => '삽입 위치';

  @override
  String get studioWiPosBeforePreset => '카드 앞';

  @override
  String get studioWiPosAfterPreset => '카드 뒤';

  @override
  String get studioWiPosAtDepth => '지정 깊이';

  @override
  String get studioWiEntryCaseSensitive => '대소문자 구분';

  @override
  String get studioWiEntryRecursive => '재귀 트리거 허용';

  @override
  String get studioWiEntryAdvancedSection => '고급 스케줄링';

  @override
  String get studioWiEntryPriority => '우선순위 (높을수록 우선)';

  @override
  String get studioWiEntryDepth => '삽입 깊이 (최신 메시지 기준)';

  @override
  String get studioWiEntryGroup => '배타 그룹 (동일 그룹 최대 1개 발동)';

  @override
  String get studioWiEntryGroupPlaceholder => '선택';

  @override
  String get studioWiEntryProbability => '발동 확률 (0~100)';

  @override
  String get studioWiEntrySticky => '지속 턴 수 (Sticky)';

  @override
  String get studioWiEntryCooldown => '재사용 대기 (Cooldown)';

  @override
  String get studioWiCatCharacter => '인물';

  @override
  String get studioWiCatLocation => '장소';

  @override
  String get studioWiCatItem => '아이템';

  @override
  String get studioWiCatRule => '규칙';

  @override
  String get studioWiCatEvent => '사건';

  @override
  String get studioWiCatLore => '설정';

  @override
  String get studioWiCatOther => '기타';

  @override
  String get studioGrowthSwitchSection => '성장 시스템';

  @override
  String get studioGrowthSwitchFooter => '활성화하면 growth.json이 포함되어 대화별로 친밀도, 사용자 지정 지표, 관계 단계를 추적합니다.';

  @override
  String get studioGrowthEnable => '성장 시스템 활성화';

  @override
  String get studioGrowthIntimacySection => '기본 친밀도 축 (Intimacy)';

  @override
  String get studioGrowthIntimacyLabel => '표시 이름 (비워두면 친밀도)';

  @override
  String get studioGrowthIntimacyLabelPh => '예: 신뢰도 / 유대감';

  @override
  String get studioGrowthIntimacyDesc => '의미 판정 가이드 (모델 참고용)';

  @override
  String get studioGrowthIntimacyDescPh => '예: 단순 연애가 아닌 친숙함과 신뢰 정도';

  @override
  String get studioGrowthInitVal => '초기값 (0~100)';

  @override
  String get studioGrowthMaxGain => '턴당 최대+';

  @override
  String get studioGrowthMaxLoss => '턴당 최대-';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return '사용자 지정 지표 ($count/$max)';
  }

  @override
  String get studioGrowthAddMetric => '지표 추가';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return '성장 단계 ($count/$max)';
  }

  @override
  String get studioGrowthAddStage => '단계 추가';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return '범위 $min~$max · 초기 $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · 숨김';

  @override
  String get studioGrowthStageInitialTag => '초기';

  @override
  String get studioGrowthStageEndingTag => '엔딩';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID: $id · 분기 $transitions개$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · 아바타';

  @override
  String get studioGrowthStageIllustrationTag => ' · 일러스트';

  @override
  String get studioGrowthMetricNewTitle => '새 지표';

  @override
  String get studioGrowthMetricEditTitle => '지표 편집';

  @override
  String get studioGrowthMetricInvalid => 'ID는 소문자 영문으로 시작(소문자/숫자/_ 만 허용, intimacy 불가)하고 표시 이름을 입력해야 합니다.';

  @override
  String get studioGrowthMetricDefSection => '지표 정의';

  @override
  String get studioGrowthMetricIdLabel => '식별자 ID (소문자 영문)';

  @override
  String get studioGrowthMetricNameLabel => '표시 이름';

  @override
  String get studioGrowthMetricNamePh => '신뢰도';

  @override
  String get studioGrowthMetricDescLabel => '설명 (선택)';

  @override
  String get studioGrowthMetricDescPh => '사용자에 대한 경계/신뢰 수준';

  @override
  String get studioGrowthMetricMinLabel => '최솟값';

  @override
  String get studioGrowthMetricMaxLabel => '최댓값';

  @override
  String get studioGrowthMetricInitLabel => '초기값';

  @override
  String get studioGrowthMetricHideSwitch => '사용자에게 수치 숨기기';

  @override
  String get studioGrowthStageNewTitle => '새 성장 단계';

  @override
  String get studioGrowthStageEditTitle => '성장 단계 편집';

  @override
  String get studioGrowthStageInvalid => '단계 ID는 소문자 영문으로 시작(소문자/숫자/_ 만 허용)하고 단계 이름을 입력해야 합니다.';

  @override
  String get studioGrowthStageBasicSection => '단계 기본 정보';

  @override
  String get studioGrowthStageIdLabel => '단계 ID (소문자 영문)';

  @override
  String get studioGrowthStageNameLabel => '단계 이름';

  @override
  String get studioGrowthStageNamePh => '첫 만남';

  @override
  String get studioGrowthStageSummaryLabel => '요약';

  @override
  String get studioGrowthStageSummaryPh => '이 단계의 관계 상태 설명';

  @override
  String get studioGrowthStageOverlayLabel => '프롬프트 오버레이 (Prompt Overlay)';

  @override
  String get studioGrowthStageOverlayPh => '이 단계에 머무는 동안 모델에 추가 주입되는 행동 지침';

  @override
  String get studioGrowthStageSetInitial => '초기 단계로 설정';

  @override
  String get studioGrowthStageSetEnding => '엔딩 단계로 설정';

  @override
  String get studioGrowthStageAssetsSection => '단계 전용 이미지 (선택)';

  @override
  String get studioGrowthStagePickAvatar => '단계 아바타 선택';

  @override
  String get studioGrowthStageChangeAvatar => '단계 아바타 변경';

  @override
  String get studioGrowthStagePickIllustration => '단계 일러스트 선택';

  @override
  String get studioGrowthStageChangeIllustration => '단계 일러스트 변경';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return '단계 전이 분기 ($count)';
  }

  @override
  String get studioGrowthStageTransitionDefault => '수치 조건';

  @override
  String get studioGrowthStageAddTransition => '전이 분기 추가';

  @override
  String get studioGrowthDefaultStageName => '첫 만남';

  @override
  String get studioGrowthDefaultStageSummary => '첫 만남과 첫인상 형성.';

  @override
  String get studioInvalidFormatTitle => '형식 오류';

  @override
  String get studioPreviewOverviewSection => '카드 개요';

  @override
  String get studioAnonymousAuthor => '익명';

  @override
  String get studioPreviewStatsSection => '크기 및 구성';

  @override
  String get studioPreviewStatsNotEnabled => '비활성';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count개 항목 (약 $tokens 토큰)';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages단계 · $metrics개 지표 (약 $tokens 토큰)';
  }

  @override
  String get studioPreviewVisualAssets => '시각 자산';

  @override
  String get studioPreviewHasAvatar => '아바타 있음';

  @override
  String get studioPreviewNoAvatar => '아바타 없음';

  @override
  String get studioPreviewHasIllustration => '일러스트 있음';

  @override
  String get studioPreviewNoIllustration => '일러스트 없음';

  @override
  String get studioPreviewSaveSection => '저장 및 배포';

  @override
  String get studioPreviewSaveUpdate => '변경 사항을 라이브러리에 저장';

  @override
  String get studioPreviewSaveCreate => '라이브러리에 저장';

  @override
  String get studioPreviewExportArchive => '.lumenflow 아카이브 내보내기';

  @override
  String get studioPreviewSourceSection => '소스 미리보기';

  @override
  String get studioPreviewSourceCollapse => '소스 접기';

  @override
  String get studioPreviewSourceExpand => '생성된 카드 본문 보기';

  @override
  String get studioWorldInfoNameLabel => '세계관 정보 이름';

  @override
  String get studioWorldInfoNamePlaceholder => '예: 스타포트 연대기';

  @override
  String get studioWorldInfoDescLabel => '설명 (선택)';

  @override
  String get studioWorldInfoDescPlaceholder => '설정집 개요 및 활용 안내';

  @override
  String get studioWorldInfoImportJson => 'JSON 가져오기';

  @override
  String get studioWorldInfoExportJson => 'JSON 내보내기';

  @override
  String get studioWorldInfoEnableAll => '모두 켜기';

  @override
  String get studioWorldInfoDisableAll => '모두 끄기';

  @override
  String get studioWorldInfoFilterAll => '전체';

  @override
  String get studioWorldInfoDuplicate => '복제';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return '배경 $bg + 항목 $entry = 합계 $total 토큰';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return '$count개 건너뜀 ($reasons)';
  }

  @override
  String get studioWiEntryTagsLabel => '태그 (쉼표 구분, 선택)';

  @override
  String get studioWiEntryTagsPlaceholder => '핵심, 세력, 도시';

  @override
  String get studioWiEntryRegexInvalid => '정규식 문법이 올바르지 않습니다.';

  @override
  String get studioWiUnlockSection => '성장 해금 조건 (선택)';

  @override
  String get studioWiUnlockStagesLabel => '허용 단계 ID (쉼표 구분)';

  @override
  String get studioWiUnlockStagesPh => '예: stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => '최소 친밀도';

  @override
  String get studioWiUnlockMaxIntimacy => '최대 친밀도';

  @override
  String get studioWiUnlockMetricsLabel => '지표 조건 (줄당 하나: trust >= 40)';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => '해금 전까지 숨기기 (스포일러 방지)';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return '조건 문법 오류: $lines';
  }

  @override
  String get studioGrowthImportJson => 'JSON 가져오기';

  @override
  String get studioGrowthExportJson => 'JSON 내보내기';

  @override
  String get studioGrowthValidationErrorTitle => '성장 설정 오류';

  @override
  String get studioGrowthMetricMaxGainLabel => '턴당 최대 증가';

  @override
  String get studioGrowthMetricMaxLossLabel => '턴당 최대 감소';

  @override
  String get studioGrowthStageInitialRequired => '최소 1개의 초기 단계가 유지되어야 합니다.';

  @override
  String get studioGrowthTransitionNewTitle => '새 단계 전이';

  @override
  String get studioGrowthTransitionEditTitle => '단계 전이 편집';

  @override
  String get studioGrowthTransitionIdLabel => '전이 ID (소문자 영문)';

  @override
  String get studioGrowthTransitionTargetLabel => '대상 단계';

  @override
  String get studioGrowthTransitionTitleLabel => '마일스톤 제목 (선택)';

  @override
  String get studioGrowthTransitionTitlePh => '예: 마음 열기';

  @override
  String get studioGrowthTransitionPriorityLabel => '우선순위 (높을수록 우선)';

  @override
  String get studioGrowthTransitionReversible => '조건 미충족 시 되돌아가기 허용';

  @override
  String get studioGrowthTransitionConditionsLabel => '수치 조건 (줄당 하나: intimacy >= 40)';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => '서사 트리거 (선택)';

  @override
  String get studioGrowthTransitionNarrativePh => '예: 위기 상황에서 서로를 믿기로 선택함';

  @override
  String get studioGrowthTransitionBeatLabel => '전이 연출 가이드 (선택)';

  @override
  String get studioGrowthTransitionBeatPh => '단계 전이 시 모델이 참고할 연출 가이드';

  @override
  String get studioGrowthTransitionInvalid => '유효한 소문자 ID, 대상 단계, 그리고 수치 조건 또는 서사 트리거를 1개 이상 입력하세요.';

  @override
  String get studioGrowthTransitionNoTarget => '전이 분기를 추가하려면 최소 2개의 단계가 필요합니다.';

  @override
  String get studioRawToStructuredConfirmTitle => '구조화 폼으로 전환하시겠습니까?';

  @override
  String get studioRawToStructuredConfirmMessage => '현재 원본이 표준 <system_instruction> XML 형식이 아니거나 구문 오류가 있습니다. 구조화 폼으로 전환하면 이전 폼 내용이 유지되며 현재 원본을 덮어씁니다. 계속하시겠습니까?';

  @override
  String get studioRawToStructuredConfirmAction => '전환';

  @override
  String get studioWiPosSystem => '시스템 주입';

  @override
  String get studioCopySuffix => ' (복사본)';

  @override
  String get studioWiMerge => '병합';

  @override
  String studioWiMergeSuccess(int count) {
    return '$count개 항목을 병합했습니다';
  }

  @override
  String get studioWiSelectVisible => '표시 항목 선택';

  @override
  String get studioWiClearSelection => '선택 해제';

  @override
  String get studioWiEnableSelected => '선택 활성화';

  @override
  String get studioWiDisableSelected => '선택 비활성화';

  @override
  String get studioWiDeleteSelected => '선택 삭제';

  @override
  String studioWiSelectedCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get studioWiLimitError => '세계관 정보 제한을 초과했습니다 (최대 500개 항목, 내용 4,000자 이하, 키워드 20개 이하, 정규식 200자 이하, 그룹명 64자 이하).';

  @override
  String get studioWiKeysRegexLabel => '주 정규식 키워드 (줄당 하나)';

  @override
  String get studioWiSecondaryRegexLabel => '보조 정규식 키워드 (줄당 하나, 선택)';

  @override
  String get studioWiTestHint => '한 줄에 메시지 하나, 마지막 줄이 현재 메시지입니다.';

  @override
  String get studioWiTestStageLabel => '시뮬레이션 단계';

  @override
  String get studioWiTestIntimacyLabel => '시뮬레이션 친밀도';

  @override
  String get studioWiSkipDisabled => '비활성화됨';

  @override
  String get studioWiSkipStageLocked => '단계 잠김';

  @override
  String get studioWiSkipMetricLocked => '수치 조건 미충족';

  @override
  String get studioWiSkipNoPrimaryKey => '주 키워드 불일치';

  @override
  String get studioWiSkipMissingSecondaryKey => '보조 키워드 불일치';

  @override
  String get studioWiSkipCooldown => '재사용 대기 중';

  @override
  String get studioWiSkipProbability => '확률 미발동';

  @override
  String get studioWiSkipGroup => '그룹 충돌';

  @override
  String get studioWiSkipBudget => '토큰 예산 초과';

  @override
  String get studioDraftDuplicate => '복제';

  @override
  String get studioDraftRename => '이름 변경';

  @override
  String get studioDraftRenameHint => '초안 이름 입력';

  @override
  String get studioImportFileAction => '.xml / .lumenflow 불러오기';

  @override
  String get studioDownloadXml => 'XML 다운로드';

  @override
  String get studioCopyXml => '본문 복사';

  @override
  String get studioCopied => '클립보드에 복사되었습니다';

  @override
  String get studioClearForm => '양식 비우기';

  @override
  String get studioClearFormConfirm => '현재 입력 내용, 세계관 정보, 성장 구성 및 이미지를 모두 비우시겠습니까? 이 작업은 되돌릴 수 없습니다.';

  @override
  String studioValidationFailed(String error) {
    return '유효성 검사 실패: $error';
  }

  @override
  String get studioGrowthTextTooLong => '글자 수 제한을 초과했습니다 (이름 80자, 설명 300자, 오버레이 2,000자, 친밀도명 40자 이하).';

  @override
  String get studioInvalidNumberError => '유효한 정수를 입력하세요.';

  @override
  String get tokenUsageTitle => '토큰 사용량';

  @override
  String get tokenUsageEstimatedTitle => '토큰 사용량(추정)';

  @override
  String get tokenUsageInputLabel => '입력';

  @override
  String get tokenUsageOutputLabel => '출력';

  @override
  String get tokenUsageTotalLabel => '합계';

  @override
  String tokenUsageCachedPart(String count) {
    return '캐시 $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return '추론 $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return '입력 $input · 출력 $output · 합계 $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '약 $total 토큰';
  }

  @override
  String get conversationModelSelectorTitle => '이 대화의 모델';

  @override
  String get conversationModelBindingHint => '이 대화에만 적용되며 전역 기본 설정은 유지됩니다';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return '전역 기본값 따르기 ($platform · $model)';
  }

  @override
  String get lumenflowPassphraseRequired => '이 백업 파일은 암호화되어 있습니다. 암호를 입력하세요.';

  @override
  String get lumenflowInvalidPassphrase => '암호가 올바르지 않거나 백업 파일이 손상되었습니다.';

  @override
  String get backupPassphraseSetTitle => '백업 암호 설정';

  @override
  String get backupPassphraseSetMessage => 'API 키와 개인 데이터를 보호하기 위해 백업 암호를 설정하세요. 암호를 분실하면 백업을 복원할 수 없으므로 안전하게 보관하시기 바랍니다.';

  @override
  String get backupPassphrasePlaceholder => '암호를 입력하세요 (최소 6자)';

  @override
  String get backupPassphraseConfirmPlaceholder => '암호를 다시 입력하세요';

  @override
  String get backupPassphraseTooShort => '암호는 최소 6자 이상이어야 합니다.';

  @override
  String get backupPassphraseMismatch => '입력한 암호가 일치하지 않습니다.';

  @override
  String get backupPassphraseEnterTitle => '백업 암호 입력';

  @override
  String get backupPassphraseEnterMessage => '이 백업 파일은 암호화되어 있습니다. 계속하려면 암호화 시 설정한 암호를 입력하세요.';

  @override
  String get backupPassphraseEnterPlaceholder => '암호를 입력하세요';

  @override
  String get backupPassphraseEmpty => '암호를 입력하세요.';

  @override
  String get backupPassphraseUnlock => '잠금 해제 후 계속';

  @override
  String get backupPassphraseEncryptAndExport => '암호화하여 내보내기';

  @override
  String get skillsSectionTitle => 'AI 스킬';

  @override
  String get skillsSectionFooter => 'SKILL.md 또는 ZIP 스킬 패키지를 가져오면 대화 중 필요할 때 AI가 해당 스킬과 참고 자료를 자동으로 불러옵니다.';

  @override
  String get skillsImportAction => '스킬 가져오기 (SKILL.md / ZIP)';

  @override
  String skillsImportSuccess(String name) {
    return '\'$name\' 스킬을 가져왔습니다.';
  }

  @override
  String get skillsImportFailed => '스킬 가져오기 실패';

  @override
  String get skillsImportInvalidFormat => '유효한 스킬 파일이 아닙니다. SKILL.md 또는 SKILL.md가 포함된 ZIP 파일을 선택하세요.';

  @override
  String get skillsImportMissingSkillFile => 'ZIP 패키지에서 SKILL.md 파일을 찾을 수 없습니다.';

  @override
  String get skillsImportAmbiguousSkillFile => 'ZIP 파일에 여러 개의 SKILL.md가 포함되어 있습니다. 패키지 하나당 하나의 스킬만 포함하세요.';

  @override
  String get skillsImportTooLarge => '스킬 파일 크기가 10 MB 제한을 초과했습니다.';

  @override
  String get skillsImportUnsafePath => '안전하지 않은 파일 경로가 포함되어 가져오기가 거부되었습니다.';

  @override
  String get skillsOverwriteTitle => '스킬이 이미 존재합니다';

  @override
  String skillsOverwriteConfirm(String name) {
    return '\'$name\' 스킬이 이미 존재합니다. 새 파일로 덮어쓰시겠습니까?';
  }

  @override
  String get skillsOverwriteAction => '덮어쓰기';

  @override
  String get skillsDeleteTitle => '스킬 삭제';

  @override
  String skillsDeleteConfirm(String name) {
    return '\'$name\' 스킬과 포함된 참고 자료를 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.';
  }

  @override
  String skillsResourceCount(int count) {
    return '참고 자료 $count개';
  }

  @override
  String get skillsDetailResources => '포함된 참고 자료';

  @override
  String get skillsDetailInstructions => '스킬 지침';

  @override
  String get accentColor => '강조 색상';

  @override
  String get accentColorDesc => '앱 강조 색상을 선택합니다. 변경 사항은 즉시 적용됩니다.';

  @override
  String get accentColorBlue => '블루';

  @override
  String get accentColorIndigo => '인디고';

  @override
  String get accentColorPurple => '퍼플';

  @override
  String get accentColorPink => '핑크';

  @override
  String get accentColorOrange => '오렌지';

  @override
  String get accentColorGreen => '그린';

  @override
  String get accentColorTeal => '틸';

  @override
  String get accentColorGraphite => '그래파이트';

  @override
  String get builtinShell => '터미널 명령';

  @override
  String builtinShellDesc(String shells) {
    return '로컬 터미널에서 명령을 실행합니다. 매 실행 전 확인이 필요합니다 ($shells)';
  }

  @override
  String get builtinShellUnavailable => '지원되는 셸이 감지되지 않았습니다 (Windows에서는 PowerShell 7+ 또는 Git Bash 필요)';

  @override
  String get shellApprovalTitle => '터미널 명령을 실행하시겠습니까?';

  @override
  String get shellApprovalShellLabel => '셸';

  @override
  String get shellApprovalCwdLabel => '작업 디렉터리';

  @override
  String get shellApprovalCommandLabel => '실행할 명령';

  @override
  String get shellApprovalWarning => '이 명령은 현재 기기에서 실행됩니다. 내용을 확인한 후 실행해 주세요.';

  @override
  String get shellApprovalRun => '실행';

  @override
  String get shellApprovalDeny => '거부';

  @override
  String get toolApprovalAllowOnce => '이번만 허용';

  @override
  String get toolApprovalAllowConversation => '이 대화에서 항상 허용';

  @override
  String get mcpApprovalTitle => '외부 도구 호출을 허용하시겠습니까?';

  @override
  String get mcpApprovalServerLabel => '서버';

  @override
  String get mcpApprovalToolLabel => '도구';

  @override
  String get mcpApprovalRiskDestructive => '위험 작업';

  @override
  String get mcpApprovalRiskReadOnly => '읽기 전용';

  @override
  String get mcpApprovalRiskExternal => '외부 호출';

  @override
  String get mcpApprovalWarning => '이 도구는 외부 MCP 서버에서 제공됩니다. 매개변수를 확인한 후 호출을 허용하세요.';

  @override
  String get mcpApprovalDestructiveWarning => '이 도구는 데이터를 삭제하거나 덮어쓸 수 있는 파괴적 작업으로 표시되어 있습니다. 매개변수를 신중히 확인하세요.';

  @override
  String get phoneLinkTitle => '휴대폰 연결';

  @override
  String get phoneLinkHostSection => '데스크톱 연결 서비스';

  @override
  String get phoneLinkLanOnlyNote => '동일한 로컬 네트워크(Wi-Fi) 내 직접 통신만 지원하며, X25519 키 교환 및 AES-256-GCM 종단 간 암호화로 보호됩니다.';

  @override
  String get phoneLinkEnableHost => 'LAN 연결 서비스 활성화';

  @override
  String get phoneLinkEnableHostDesc => '활성화하면 모바일 기기에서 QR 코드 스캔 또는 페어링 코드 입력을 통해 현재 데스크톱에 연결할 수 있습니다';

  @override
  String phoneLinkHostRunning(String address) {
    return '서비스 실행 중 · $address';
  }

  @override
  String get phoneLinkPairingSection => '기기 페어링';

  @override
  String get phoneLinkPairingCodeLabel => '6자리 일회용 페어링 코드(유효 시간 5분)';

  @override
  String get phoneLinkRefreshCode => '페어링 코드 다시 생성';

  @override
  String get phoneLinkPairedDevices => '페어링된 기기';

  @override
  String get phoneLinkNoPairedDevices => '페어링된 기기가 없습니다. 모바일 기기에서 위 QR 코드를 스캔하거나 6자리 페어링 코드를 입력하여 페어링을 완료하십시오.';

  @override
  String get phoneLinkConnected => '연결됨';

  @override
  String get phoneLinkConnecting => '연결 중…';

  @override
  String get phoneLinkDisconnected => '연결되지 않음';

  @override
  String get phoneLinkScanSection => 'QR 코드 페어링';

  @override
  String get phoneLinkScanQr => '데스크톱 페어링 QR 코드 스캔';

  @override
  String get phoneLinkScanHint => '데스크톱의 「휴대폰 연결」 화면에 표시된 페어링 QR 코드를 프레임 안에 맞춰 주십시오';

  @override
  String get phoneLinkInvalidQr => '유효한 LumenFlow 페어링 QR 코드를 인식할 수 없습니다';

  @override
  String get phoneLinkManualSection => '수동 페어링';

  @override
  String get phoneLinkHostIpPlaceholder => '데스크톱 LAN IP 주소(예: 192.168.1.10)';

  @override
  String get phoneLinkPortPlaceholder => '포트 번호';

  @override
  String get phoneLinkCodePlaceholder => '6자리 페어링 코드';

  @override
  String get phoneLinkPairConnect => '페어링 및 연결';

  @override
  String get phoneLinkConnectedHostSection => '페어링된 데스크톱';

  @override
  String get phoneLinkConnect => '연결';

  @override
  String get phoneLinkDisconnect => '연결 해제';

  @override
  String get phoneLinkUnpair => '페어링 해제';

  @override
  String get phoneLinkRemoteSection => '연동 및 원격 실행';

  @override
  String get phoneLinkRemoteExecution => '데스크톱에서 대화 실행';

  @override
  String get phoneLinkRemoteExecutionDesc => '활성화하면 모바일 기기에서 시작한 대화를 데스크톱에서 실행하며 모델 구성, 터미널 명령, Computer Use 및 MCP 도구를 공유합니다. 승인이 필요한 작업은 계속 모바일 기기에서 확인합니다';

  @override
  String get phoneLinkSyncSection => 'LAN 전체 동기화';

  @override
  String get phoneLinkSyncPullTitle => '데스크톱에서 현재 기기로 가져오기';

  @override
  String get phoneLinkSyncPullDesc => '데스크톱의 모든 대화, 메모리, 캐릭터 카드 및 설정을 현재 기기로 동기화하여 덮어씁니다';

  @override
  String get phoneLinkSyncPullConfirm => '데스크톱의 전체 데이터로 현재 기기의 대화, 메모리, 캐릭터 카드 및 설정을 덮어씁니다. 계속하시겠습니까?';

  @override
  String get phoneLinkSyncPushTitle => '현재 기기에서 데스크톱으로 보내기';

  @override
  String get phoneLinkSyncPushDesc => '현재 기기의 모든 대화, 메모리, 캐릭터 카드 및 설정을 데스크톱으로 동기화하여 덮어씁니다';

  @override
  String get phoneLinkSyncPushConfirm => '현재 기기의 전체 데이터로 데스크톱의 대화, 메모리, 캐릭터 카드 및 설정을 덮어씁니다. 계속하시겠습니까?';

  @override
  String get phoneLinkSyncSuccess => '동기화 완료';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return '데스크톱으로 대화 $conversations건, 전역 메모리 $memories건 및 모든 첨부 파일, 캐릭터 카드, 설정을 동기화했습니다.';
  }

  @override
  String get phoneLinkSendHandoff => '현재 대화를 연결된 기기로 이어가기';

  @override
  String get phoneLinkHandoffSent => '현재 대화를 연결된 기기로 전송했습니다.';

  @override
  String get phoneLinkHandoffReceivedTitle => '기기 간 대화 이어가기 수신';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return '「$device」의 대화 「$title」이(가) 동기화되었습니다. 지금 열어 대화를 계속하시겠습니까?';
  }

  @override
  String get phoneLinkHandoffOpenNow => '지금 열기';

  @override
  String get phoneLinkAutoSync => '기기 간 실시간 대화 동기화';

  @override
  String get phoneLinkAutoSyncDesc => '동일한 LAN에 연결된 상태에서 데스크톱과 모바일 기기 간 현재 대화를 실시간 양방향 동기화하며, 다시 연결되면 최신 기록을 자동으로 동기화합니다';

  @override
  String get builtinComputerUse => '데스크톱 제어(Computer Use)';

  @override
  String builtinComputerUseDesc(String backend) {
    return '승인 후 모델이 화면을 캡처하고 마우스 및 키보드를 제어합니다($backend)';
  }

  @override
  String get builtinComputerUseUnavailable => '사용 가능한 데스크톱 제어 백엔드를 찾을 수 없습니다(Linux에서는 xdotool 및 scrot 또는 grim 필요)';

  @override
  String get computerUseApprovalTitle => '데스크톱 제어 작업을 허용하시겠습니까?';

  @override
  String get computerUseApprovalTargetLabel => '대상 환경';

  @override
  String get computerUseApprovalActionLabel => '실행 작업';

  @override
  String get computerUseApprovalControlBadge => '데스크톱 제어';

  @override
  String get computerUseApprovalWarning => '이 작업은 사용자의 데스크톱 화면을 캡처하거나 마우스·키보드 입력을 수행합니다. 매개변수를 확인한 뒤 승인하십시오. 실행 중 언제든지 「중지」를 눌러 중단할 수 있습니다.';

  @override
  String get computerUsePreviewTitle => '데스크톱 화면';

  @override
  String get computerUseTakeControl => '제어권 가져오기';

  @override
  String get computerUseActionScreenshot => '현재 데스크톱 화면 캡처';

  @override
  String get computerUseActionClick => '화면 클릭';

  @override
  String get computerUseActionDrag => '화면 드래그';

  @override
  String get computerUseActionMove => '커서 이동';

  @override
  String get computerUseActionScroll => '화면 스크롤';

  @override
  String get computerUseActionType => '텍스트 입력';

  @override
  String get computerUseActionKey => '키 입력';

  @override
  String get computerUseActionHotkey => '단축키 실행';

  @override
  String get computerUseActionWait => '화면 응답 대기';

  @override
  String get thinkingDisplaySection => '사고 과정';

  @override
  String get autoExpandThinking => '사고 과정 기본 펼치기';

  @override
  String get autoExpandThinkingDesc => '활성화하면 응답의 사고 과정과 도구 호출 기록이 자동으로 펼쳐집니다. 비활성화 시 접힌 상태로 유지되며 언제든 열어볼 수 있습니다';

  @override
  String get imageGenerationSection => '이미지 생성';

  @override
  String get gptImageLowModeration => '완화된 콘텐츠 필터링';

  @override
  String get gptImageLowModerationDesc => 'GPT Image 계열 모델에 낮은 수준의 콘텐츠 필터링을 적용합니다(GPT Image 모델 전용)';

  @override
  String get builtinImageGeneration => '이미지 생성';

  @override
  String get builtinImageGenerationDesc => '대화 모델이 필요 시 이미지 모델을 자동으로 호출하여 이미지를 생성하거나 편집할 수 있습니다';

  @override
  String get imageGenerationTargetTitle => '기본 이미지 모델';

  @override
  String get imageGenerationTargetAuto => '자동 선택';

  @override
  String get imageGenerationModelPlaceholder => '비워 두면 자동 선택되며, 모델명을 직접 입력할 수 있습니다';

  @override
  String get webSearchSettingsTitle => '웹 검색 설정';

  @override
  String get webSearchDirectEnginesSection => '직접 검색 엔진';

  @override
  String get webSearchApiEnginesSection => '검색 API 및 사용자 지정 인스턴스';

  @override
  String get webSearchApiKeyLabel => 'API 키';

  @override
  String get webSearchApiKeyPlaceholder => 'API 키 입력';

  @override
  String get webSearchGoogleCxLabel => '검색 엔진 ID';

  @override
  String get webSearchGoogleCxPlaceholder => '맞춤 검색 엔진 ID 입력';

  @override
  String get webSearchSearxngUrlLabel => '인스턴스 주소';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => '설정됨';

  @override
  String get webSearchEngineNeedsConfig => '설정 필요';

  @override
  String get webSearchAtLeastOneEngine => '사용 가능한 검색 엔진을 하나 이상 활성화해 주세요.';

  @override
  String get webSearchEngineBingDesc => '글로벌 및 다국어 웹 검색';

  @override
  String get webSearchEngineBaiduDesc => '중국어 웹 정보 중심 검색';

  @override
  String get webSearchEngineDuckDuckGoDesc => '개인정보 보호 중심의 글로벌 웹 검색';

  @override
  String get webSearchEngineYahooDesc => '국제 종합 웹 검색';

  @override
  String get webSearchEngineSogouDesc => '중국어 웹 및 뉴스 검색';

  @override
  String get webSearchEngineWikipediaDesc => '백과사전 문서 및 공개 지식 검색';

  @override
  String get webSearchEngineGoogleCseDesc => 'Google 공식 맞춤 검색 API';

  @override
  String get webSearchEngineSerperDesc => '실시간 Google 검색 결과 API';

  @override
  String get webSearchEngineTavilyDesc => '리서치 및 질의응답용 검색 API';

  @override
  String get webSearchEngineBraveDesc => '독립 색인 기반 개인정보 보호 검색 API';

  @override
  String get webSearchEngineExaDesc => '기술 문서 및 의미 검색용 API';

  @override
  String get webSearchEngineBochaDesc => '중국어 콘텐츠에 최적화된 검색 API';

  @override
  String get webSearchEngineSearxngDesc => '자체 호스팅 또는 지정된 SearXNG 인스턴스에 연결';

  @override
  String get comfyUiServerUrlLabel => '서버 주소';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => '모델 가져오기';

  @override
  String get comfyUiFetchingModels => '가져오는 중…';

  @override
  String comfyUiModelsLoaded(int count) {
    return '모델 $count개를 불러왔습니다';
  }

  @override
  String get comfyUiNoModelsFound => '연결되었으나 사용 가능한 모델을 찾지 못했습니다';

  @override
  String get comfyUiConnectionFailed => 'ComfyUI 서버에 연결할 수 없습니다. 주소와 실행 상태를 확인해 주세요';

  @override
  String get comfyUiWorkflowModeLabel => '워크플로 모드';

  @override
  String get comfyUiModeStandard => '표준 모드';

  @override
  String get comfyUiModeCustom => '사용자 지정 워크플로';

  @override
  String get comfyUiCheckpointLabel => '체크포인트 모델';

  @override
  String get comfyUiCheckpointPlaceholder => '체크포인트 파일 이름을 선택하거나 입력';

  @override
  String get comfyUiNegativePromptLabel => '부정 프롬프트(선택)';

  @override
  String get comfyUiNegativePromptPlaceholder => '이미지에서 제외할 요소를 입력';

  @override
  String get comfyUiWidthLabel => '너비';

  @override
  String get comfyUiHeightLabel => '높이';

  @override
  String get comfyUiStepsLabel => '샘플링 단계';

  @override
  String get comfyUiCfgLabel => 'CFG 강도';

  @override
  String get comfyUiCustomWorkflowLabel => '워크플로 구성(API 형식 JSON)';

  @override
  String get comfyUiCustomWorkflowPlaceholder => 'ComfyUI에서 내보낸 API 형식 JSON을 붙여넣거나 파일을 가져오세요';

  @override
  String get comfyUiImportWorkflowButton => 'JSON 가져오기';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return '프롬프트, 시드, LoadImage 노드를 자동으로 감지하며 $placeholders 자리 표시자로 명시할 수도 있습니다.';
  }

  @override
  String get comfyUiInvalidServerUrl => '유효한 ComfyUI 서버 주소를 입력해 주세요.';

  @override
  String get comfyUiCheckpointRequired => '체크포인트 모델 이름을 선택하거나 입력해 주세요.';

  @override
  String get comfyUiWorkflowUiFormatError => 'UI 형식의 워크플로 파일입니다. ComfyUI에서 API 형식으로 내보낸 JSON을 사용해 주세요.';

  @override
  String get comfyUiWorkflowInvalidJson => '유효한 ComfyUI API 형식 워크플로 JSON을 입력해 주세요.';

  @override
  String get richMediaPreview => '미리보기';

  @override
  String get richMediaSource => '소스';

  @override
  String get richMediaFullscreen => '전체 화면';

  @override
  String get richMediaMermaidFlowchart => 'Mermaid 순서도';

  @override
  String get richMediaMermaidSequence => 'Mermaid 시퀀스 다이어그램';

  @override
  String get richMediaSvgDiagram => 'SVG 그래픽';

  @override
  String get richMediaCanvasLight => '밝은 캔버스';

  @override
  String get richMediaCanvasDark => '어두운 캔버스';

  @override
  String get voiceSettingsTitle => '로컬 음성';

  @override
  String get voiceRuntimeSection => '오프라인 런타임';

  @override
  String get voiceRuntimeReady => '오프라인 런타임 준비됨';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'ARM64 메모리 최적화 활성';

  @override
  String get voiceRuntimeProbing => '로컬 음성 런타임 확인 중…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return '로컬 음성 런타임 사용 불가: $error';
  }

  @override
  String get voiceDownloadSourceTitle => '다운로드 미러';

  @override
  String get voiceDownloadSourceModelScope => '중국 가속 미러 (추천)';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => '오프라인 음성 모델';

  @override
  String get voiceModelsNote => '음성 인식과 합성은 기기 내에서 완전히 오프라인으로 실행되며 오디오는 외부로 전송되지 않습니다.';

  @override
  String get voiceRoleAsr => '음성 인식 (ASR)';

  @override
  String get voiceRoleTts => '음성 합성 (TTS)';

  @override
  String get voiceRoleVad => '음성 구간 감지 (VAD)';

  @override
  String voiceModelInstalled(String size) {
    return '설치됨 · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return '미설치 · 약 $size';
  }

  @override
  String get voiceModelRecommended => '추천';

  @override
  String get voiceModelDownload => '다운로드';

  @override
  String get voiceModelCancelDownload => '취소';

  @override
  String get voiceModelImportFile => '압축 파일 가져오기';

  @override
  String get voiceModelImportFolder => '폴더 가져오기';

  @override
  String get voiceModelDelete => '삭제';

  @override
  String get voiceModelDeleteConfirmTitle => '로컬 모델을 삭제할까요?';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return '\"$name\"을(를) 삭제하고 약 $size의 공간을 확보합니다. 언제든 다시 다운로드할 수 있습니다.';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return '다운로드 중 $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return '다운로드 중 $received';
  }

  @override
  String get voiceModelPhaseExtracting => '모델 압축 해제 중…';

  @override
  String get voiceModelPhaseVerifying => '모델 무결성 확인 중…';

  @override
  String voiceModelDownloadComplete(String name) {
    return '\"$name\" 설치 완료';
  }

  @override
  String get voiceModelDownloadCancelled => '다운로드 취소됨 (이어받기 진행률 보존)';

  @override
  String voiceModelDownloadFailed(String error) {
    return '다운로드 또는 가져오기 실패: $error';
  }

  @override
  String get voiceTtsSection => '음성 읽기 설정';

  @override
  String get voiceTtsSpeakerLabel => '화자 목소리';

  @override
  String voiceTtsSpeakerValue(int index) {
    return '목소리 #$index';
  }

  @override
  String get voiceTtsSpeedLabel => '읽기 속도';

  @override
  String get voiceTtsQualityLabel => '합성 스텝 (음질)';

  @override
  String get voiceTtsQualityFast => '빠름 (3)';

  @override
  String get voiceTtsQualityBalanced => '균형 (5)';

  @override
  String get voiceTtsQualityHigh => '고품질 (10)';

  @override
  String get voiceUseVadLabel => 'Silero VAD 무음 구간 제거';

  @override
  String get voiceUseVadDesc => 'Silero VAD 설치 시 녹음 앞뒤 무음을 자동으로 잘라 인식 속도와 정확도를 높입니다';

  @override
  String get voiceTestSection => '빠른 테스트';

  @override
  String get voiceTestTtsButton => '음성 합성 미리듣기';

  @override
  String get voiceTestTtsStop => '미리듣기 중지';

  @override
  String get voiceTestTtsSampleText => '안녕하세요, LumenFlow 로컬 오프라인 음성 합성 테스트입니다.';

  @override
  String get voiceTestAsrStart => '녹음 전사 테스트';

  @override
  String get voiceTestAsrStop => '중지 및 인식';

  @override
  String voiceTestAsrResult(String text) {
    return '인식 결과: $text';
  }

  @override
  String get voiceTestAsrEmpty => '유효한 음성이 감지되지 않았습니다';

  @override
  String get voiceInputStartTooltip => '음성 입력';

  @override
  String voiceInputRecording(String duration) {
    return '녹음 중 $duration';
  }

  @override
  String get voiceInputTranscribing => '로컬에서 전사 중…';

  @override
  String get voiceInputTapToFinish => '완료';

  @override
  String get voiceInputCancel => '취소';

  @override
  String get voiceReadAloud => '소리 내어 읽기';

  @override
  String get voiceStopReading => '읽기 중지';

  @override
  String get voiceModelMissingTitle => '음성 모델이 설치되지 않음';

  @override
  String voiceModelMissingMessage(String name) {
    return '이 기능을 사용하려면 \"$name\"이(가) 필요합니다. 로컬 음성 설정으로 이동할까요?';
  }

  @override
  String get voiceGoToSettings => '설정 열기';

  @override
  String get voiceMicPermissionDenied => '마이크 권한이 거부되었습니다. 시스템 설정에서 권한을 허용해 주세요.';

  @override
  String get voiceTestTtsDesc => '현재 화자와 속도로 오프라인 샘플 음성을 합성해 재생합니다';

  @override
  String get voiceTestAsrDesc => '짧은 음성을 녹음하고 기기 내에서 오프라인으로 전사합니다';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3는 중국어를 지원하지 않아 영어로 미리듣기합니다. 중국어 읽기는 Matcha ZH/EN을 설치해 주세요.';

  @override
  String get exportNoConversationAvailable => '내보낼 수 있는 대화가 없습니다';

  @override
  String get exportBackupDataEmpty => '백업 데이터가 비어 있어 내보낼 수 없습니다';

  @override
  String get exportSettingsDataEmpty => '설정 데이터가 비어 있어 내보낼 수 없습니다';

  @override
  String exportUnsupportedFormat(String format) {
    return '지원하지 않는 내보내기 형식: $format';
  }

  @override
  String get exportAttachmentNotFound => '파일을 찾을 수 없습니다';

  @override
  String get exportImageTooLargeOmitted => '이미지 크기가 너무 커서 미리보기를 생략했습니다';

  @override
  String get exportImageLoadFailed => '이미지를 불러오지 못했습니다';

  @override
  String get exportContentPreviewFailed => '내용 미리보기에 실패했습니다';

  @override
  String get exportDocumentFile => '문서 파일';

  @override
  String exportTypedFile(String type) {
    return '$type 파일';
  }

  @override
  String get exportFileReadFailed => '파일을 읽지 못했습니다';

  @override
  String get apiEmptyResponseError => 'API에서 응답 내용을 반환하지 않았습니다';

  @override
  String get mcpDiscoveringTools => 'MCP 도구 검색 중...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return '일부 MCP 서버 연결 실패: $errors';
  }

  @override
  String get mcpNoAvailableTools => 'MCP 서버에 사용 가능한 도구가 없습니다';

  @override
  String get aiResponseCompletedNotification => 'AI 응답이 완료되었습니다';

  @override
  String get webSearchEngineBaiduName => 'Baidu';

  @override
  String get webSearchEngineSogouName => 'Sogou';

  @override
  String get webSearchEngineBochaName => 'Bocha';

  @override
  String get exportData => '데이터 내보내기';

  @override
  String get exportDataDesc => '전체 백업 또는 앱 설정 내보내기';

  @override
  String get importData => '데이터 가져오기';

  @override
  String get importDataDesc => '전체 백업 복원 또는 앱 설정 가져오기';

  @override
  String get settingsSearchPlaceholder => '설정 검색';

  @override
  String get settingsSearchNoResults => '일치하는 설정이 없습니다';

  @override
  String get setAsDefaultPlatform => '기본 플랫폼으로 설정';

  @override
  String get currentDefaultPlatform => '현재 기본값';

  @override
  String moreBuiltinPlatforms(int count) {
    return '기타 기본 제공 플랫폼 ($count)';
  }

  @override
  String get testConnection => '연결 테스트';

  @override
  String get testingConnection => '연결 테스트 중...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return '연결 성공 ($latencyMs ms, 모델 $count개 발견)';
  }

  @override
  String connectionFailed(String error) {
    return '연결 실패: $error';
  }

  @override
  String get globalModelParamsSection => '전역 기본 매개변수';

  @override
  String get globalModelParamsFooter => '이 매개변수는 활성화된 모든 플랫폼과 모델에 전역으로 적용됩니다';

  @override
  String get resetToDefaults => '기본값으로 재설정';

  @override
  String get resetToDefaultsSuccess => '기본 설정으로 복원되었습니다';

  @override
  String get coreCapabilityTools => '핵심 기능 도구';

  @override
  String get basicUtilityTools => '기본 유틸리티 도구';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return '$enabled/$total 활성화됨';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return '유효 범위: $min–$max회';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return '유효 범위: $min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return '사용 가능한 모델 관리 ($count)';
  }

  @override
  String get searchModelsPlaceholder => '모델 검색';

  @override
  String get phoneLinkHostIpLabel => '호스트 IP 주소';

  @override
  String get phoneLinkManualFieldsRequired => '데스크톱 IP 주소와 6자리 페어링 코드를 입력하세요';

  @override
  String get aboutSourceCode => '소스 코드';

  @override
  String get aboutFeatureMultiModel => '멀티 모델 및 멀티모달 대화';

  @override
  String get aboutFeatureMultiModelDesc => '4개 프로토콜의 13개 AI 플랫폼 지원, 깊은 사고, 파일 첨부 분석 및 Mermaid / SVG 렌더링 제공';

  @override
  String get aboutFeatureOfflineVoice => '오프라인 로컬 음성';

  @override
  String get aboutFeatureOfflineVoiceDesc => '내장 ONNX Runtime으로 Whisper 음성 입력 및 Matcha / Supertonic 다국어 오프라인 음성 읽기 지원';

  @override
  String get aboutFeatureToolsAndImage => '에이전트 도구, 이미지 생성 및 MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => '13개 엔진 웹 검색, 클라우드 및 ComfyUI 이미지 생성, Skills, MCP 서버, 데스크톱 터미널 및 화면 제어 지원';

  @override
  String get aboutFeatureMemoryRoleplay => '장기 기억 및 롤플레이';

  @override
  String get aboutFeatureMemoryRoleplayDesc => '자동 롤링 요약, 대화 간 전역 기억, 캐릭터 카드 스튜디오, 월드 정보 및 성장 단계 지원';

  @override
  String get aboutFeaturePhoneLink => 'Phone Link (LAN 연동)';

  @override
  String get aboutFeaturePhoneLinkDesc => '로컬 Wi-Fi 종단간 암호화 페어링으로 실시간 대화 이어가기, 전체 동기화 및 원격 데스크톱 도구 실행 지원';

  @override
  String get aboutFeatureLocalFirst => '로컬 우선 및 암호화 보안';

  @override
  String get aboutFeatureLocalFirstDesc => '백그라운드 SQLite 전문 검색, OS 암호화 자격 증명 저장, 암호 보호 전체 백업 및 11개 언어 지원';

  @override
  String get viewAllLicenses => '모든 오픈소스 라이선스 보기';

  @override
  String get searchLicensesPlaceholder => '패키지 검색';

  @override
  String licenseEntryCount(int count) {
    return '라이선스 $count개';
  }

  @override
  String get noMatchingLicenses => '일치하는 패키지가 없습니다';

  @override
  String voiceModelIntegrityFailed(String name) {
    return '\"$name\" 모델 무결성 검증에 실패했습니다. 손상된 캐시를 정리했으니 다시 시도하거나 다운로드 소스를 변경해 주세요.';
  }

  @override
  String get dropFilesToAttachTitle => '파일을 놓아 첨부';

  @override
  String get builtinLocation => '위치 및 지오코딩';

  @override
  String get builtinLocationDesc => 'OS 위치 권한으로 현재 위치 가져오기(불가 시 프록시 미경유 직접 IP 위치로 폴백) 및 지명과 좌표 상호 변환';

  @override
  String get builtinWeather => '날씨 예보';

  @override
  String get builtinWeatherDesc => 'MET Norway를 통해 전 세계 실시간 날씨와 최대 9일 예보 조회(도시명, 좌표 또는 현재 위치 지원)';

  @override
  String chatSelectionCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get chatSelectionSelectAll => '전체 선택';

  @override
  String get chatSelectionDeselectAll => '선택 해제';

  @override
  String get chatSelectionSelectRange => '범위 선택';

  @override
  String get chatSelectionShareImage => '이미지 공유';

  @override
  String get shareImagePreviewTitle => '긴 이미지 공유';

  @override
  String get shareImageSaveButton => '이미지 저장';

  @override
  String get shareImageGenerating => '생성 중…';

  @override
  String get shareImageThemeFollow => '자동';

  @override
  String get shareImageThemeLight => '라이트';

  @override
  String get shareImageThemeDark => '다크';

  @override
  String get shareImageShowThinking => '사고 및 도구';

  @override
  String get shareImageHideProfile => '프로필 숨기기';

  @override
  String get shareImageShowFooter => '상단 일러스트';

  @override
  String shareImageMessageCount(int count) {
    return '메시지 $count개';
  }
}
