// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'LumenFlow';

  @override
  String get appSubtitle => 'AIとチャット';

  @override
  String get chat => 'チャット';

  @override
  String get settings => '設定';

  @override
  String get about => 'アプリについて';

  @override
  String get conversations => '会話履歴';

  @override
  String get newConversation => '新しい会話';

  @override
  String get noConversations => 'まだ会話がありません';

  @override
  String get searchConversations => '会話を検索';

  @override
  String get searchNoResults => '一致する会話がありません';

  @override
  String get searchMessages => 'メッセージを検索';

  @override
  String get messageSearchHint => 'キーワードを入力して会話内を検索';

  @override
  String get messageSearchNoResults => '一致するメッセージがありません';

  @override
  String get createNewConversation => '新しい会話を開始';

  @override
  String get aiAssistant => 'AIアシスタント';

  @override
  String get startChatting => 'AIとのチャットを開始しましょう！';

  @override
  String get pleaseConfigureAPI => 'チャットを始めるには、まずAPI設定を行ってください';

  @override
  String get settingsButton => '設定';

  @override
  String get needConfiguration => '設定が必要です';

  @override
  String get configureAPIPrompt => '設定画面でAPIエンドポイントとキーを構成してください';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get edit => '編集';

  @override
  String get ok => 'OK';

  @override
  String get goToSettings => '設定へ移動';

  @override
  String get clearConversation => '現在の会話をクリア';

  @override
  String get clearConversationConfirm => '現在の会話のすべてのメッセージをクリアしてもよろしいですか？';

  @override
  String get deleteConversation => '会話を削除';

  @override
  String deleteConversationConfirm(String title) {
    return '「$title」の会話を削除してもよろしいですか？この操作は元に戻せません。';
  }

  @override
  String get editConversationTitle => '会話タイトルを編集';

  @override
  String get enterConversationTitle => '会話タイトルを入力';

  @override
  String get saveSuccess => '保存に成功しました';

  @override
  String get settingsSaved => '設定が保存されました';

  @override
  String get saveFailed => '保存に失敗しました';

  @override
  String saveError(String error) {
    return '設定の保存中にエラーが発生しました: $error';
  }

  @override
  String get resetSettings => '設定をリセット';

  @override
  String get resetSettingsConfirm => 'デフォルト設定を復元してもよろしいですか？現在のすべての構成がクリアされます。';

  @override
  String get exportSettings => '設定をエクスポート';

  @override
  String get exportSuccess => 'エクスポートに成功しました';

  @override
  String exportLocation(String location, String path) {
    return '設定は $location に正常にエクスポートされました:\n$path';
  }

  @override
  String get exportSaved => '選択した場所に保存しました';

  @override
  String get exportFailed => 'エクスポートに失敗しました';

  @override
  String exportError(String error) {
    return '設定のエクスポート中にエラーが発生しました: $error\n\nアプリがストレージへのアクセス許可を持っていること、および利用可能なストレージ容量を確認してください。';
  }

  @override
  String get importConversation => '会話をインポート';

  @override
  String get conversationImportSuccess => '会話をインポートしました。';

  @override
  String get conversationImportFailed => '会話のインポートに失敗しました';

  @override
  String get conversationImportInvalid => '有効な LumenFlow 会話パッケージではありません。';

  @override
  String get importSettings => '設定をインポート';

  @override
  String get importSettingsConfirm => 'これにより現在の設定が上書きされます。本当にインポートしますか？';

  @override
  String get importSuccess => 'インポートに成功しました';

  @override
  String get settingsImported => '設定が正常にインポートされました。';

  @override
  String get exportFullBackup => 'フルバックアップ';

  @override
  String get exportFullBackupDesc => '全会話・記憶・グローバル記憶・キャラカード・添付ファイル・プロフィール・設定（APIキー含む）を一括保存';

  @override
  String get importFullBackup => 'フルバックアップから復元';

  @override
  String get importFullBackupDesc => '.lumenflow フルバックアップからすべてのローカルデータを復元';

  @override
  String get importFullBackupConfirm => 'ローカルの全会話・記憶・グローバル記憶・カスタムキャラカード・添付ファイル・設定が上書きされます（APIキーはOSの安全なストレージに暗号化保存されます）。復元しますか？';

  @override
  String get fullBackupInProgress => 'フルバックアップを作成中...';

  @override
  String get fullBackupRestoring => 'フルバックアップを復元中...';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return '$conversations 件の会話、$memories 件のグローバル記憶、および全添付ファイル・キャラカード・設定を復元しました。全画面を最新化するためアプリの再起動をおすすめします。';
  }

  @override
  String get importFailed => 'インポートに失敗しました';

  @override
  String importError(String error) {
    return '設定のインポート中にエラーが発生しました: $error';
  }

  @override
  String get error => 'エラー';

  @override
  String get responseInterrupted => '応答が中断されました。アプリが予期せず終了した可能性があります';

  @override
  String get yesterday => '昨日';

  @override
  String daysAgo(int days) {
    return '$days日前';
  }

  @override
  String get editTitle => 'タイトルを編集';

  @override
  String get pinConversation => 'ピン留め';

  @override
  String get unpinConversation => 'ピン留めを解除';

  @override
  String get deleteConversation2 => '会話を削除';

  @override
  String get userInfo => 'ユーザー情報';

  @override
  String get userProfile => 'ユーザープロファイル';

  @override
  String get userProfileDesc => 'アバターとユーザー名を設定';

  @override
  String get basicSettings => '基本設定';

  @override
  String get apiType => 'APIタイプ';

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
  String get apiTypeDesc => 'AIサービスプロバイダーを選択';

  @override
  String get apiEndpoint => 'APIエンドポイント';

  @override
  String get apiEndpointPlaceholder => 'APIエンドポイントURLを入力';

  @override
  String get apiEndpointDesc => '例: https://api.openai.com/v1';

  @override
  String get apiKey => 'APIキー';

  @override
  String get apiKeyPlaceholder => 'APIキー';

  @override
  String get apiKeyDesc => 'AIサービスプロバイダーから取得した認証キー';

  @override
  String get modelSettings => 'モデル設定';

  @override
  String get model => 'モデル';

  @override
  String get modelPlaceholder => 'モデル名を入力';

  @override
  String get modelDesc => '例: gpt-6.1-sol, deepseek-flash';

  @override
  String get maxTokens => '最大トークン数';

  @override
  String get maxTokensPlaceholder => '最大トークン数を入力';

  @override
  String get maxTokensDesc => '単一応答の長さを制限します。推奨値: 6000-10000';

  @override
  String get systemPrompt => 'システムプロンプト';

  @override
  String get systemPromptPlaceholder => 'システムプロンプトを入力';

  @override
  String get systemPromptDesc => '例: 必ず日本語で回答してください';

  @override
  String get temperature => '温度';

  @override
  String get temperatureDesc => '応答のランダム性を制御します（0.0-2.0）。値が高いほど創造的な応答になります';

  @override
  String get historyConversation => '履歴会話';

  @override
  String get enableHistory => '履歴を有効化';

  @override
  String get enableHistoryDesc => '有効にすると、AIは以前の会話コンテキストを記憶し、より連続性のある応答を提供します';

  @override
  String get historyRounds => '履歴ラウンド数';

  @override
  String get historyRoundsPlaceholder => '履歴ラウンド数を入力';

  @override
  String get historyRoundsDesc => 'AIが記憶する会話ラウンド数。推奨値: 20-60ラウンド。多すぎるとトークン制限を超える可能性があります';

  @override
  String get memoryCompression => 'メモリ圧縮';

  @override
  String get memoryCompressionDesc => '長い会話の前情、約定、却下された案を自動で整理します。端末内にのみ保存されます';

  @override
  String get memoryCompressing => 'メモリを整理中…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return 'メモリを整理中 $current/$total…';
  }

  @override
  String get memoryCompressionFailed => 'メモリの整理に失敗しました。今回は既存のメモリを使用します';

  @override
  String get viewMemory => 'メモリを表示';

  @override
  String get memoryViewerTitle => '会話メモリ';

  @override
  String get memoryViewerRoleplayTitle => 'キャラクターメモリ';

  @override
  String get memoryViewerEmptyTitle => 'まだメモリはありません';

  @override
  String get memoryViewerEmptyDesc => '長い会話が原文のコンテキスト枠を超えると、AI が前情、約定、却下された案を自動で整理します。';

  @override
  String get memoryViewerSummary => '前情';

  @override
  String get memoryViewerEmotionalState => '現在の関係と感情';

  @override
  String get memoryViewerFacts => '覚えておくべき約定と事実';

  @override
  String get memoryViewerSupersededFacts => '廃止された約定';

  @override
  String get memoryViewerRejected => '却下された案';

  @override
  String get memoryViewerReopened => '再検討中';

  @override
  String memoryViewerUpdatedAt(String time) {
    return '更新: $time';
  }

  @override
  String get memoryViewerLocalOnly => 'メモリは端末内にのみ保存され、会話に合わせて自動更新されます。';

  @override
  String get memoryViewerPendingNotes => '統合待ちのメモ';

  @override
  String get memoryKindAgreement => '約定';

  @override
  String get memoryKindFact => '事実';

  @override
  String get memoryKindDecision => '決定';

  @override
  String get memoryKindEmotion => '感情';

  @override
  String get memoryKindRejected => '却下';

  @override
  String get memoryKindRule => 'ルール';

  @override
  String get memoryViewerRoleplayMood => '気分';

  @override
  String get memoryViewerRoleplayRelationship => '関係段階';

  @override
  String get memoryViewerRoleplayScene => '現在の場面';

  @override
  String get memoryViewerRoleplayCharacterState => 'キャラクターの状態';

  @override
  String get memoryViewerRoleplayStoryTime => '物語の時間';

  @override
  String get memoryViewerRoleplayIntimacy => '親密度';

  @override
  String get memoryViewerRoleplayNewMemories => '今回の新しい記憶';

  @override
  String get memoryViewerRoleplayUnresolved => '未解決のこと';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages 件のメッセージ · 約 $minutes 分';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => '会話を続けると、ここに気分、関係、場面、キャラクターの状態、未解決のことが整理されます。';

  @override
  String get memoryTools => 'メモリツール';

  @override
  String get memoryToolsAuto => '自動';

  @override
  String get memoryNoteToolName => '記憶メモ';

  @override
  String get memoryNoteToolDesc => '会話中に約定、事実、感情の転換、却下された案を記録します。次回の整理時にメモリへ統合されます。';

  @override
  String get memoryRecallToolName => '過去の記憶を検索';

  @override
  String get memoryRecallToolDesc => 'キーワードで原文ウィンドウ外の過去メッセージと完全なメモリ台帳を検索します。過去メッセージがウィンドウ外に出ると利用できます。';

  @override
  String get memoryNoteToolCalling => 'モデルが記憶を記録しています…';

  @override
  String get memoryNoteToolDone => '記憶を記録しました';

  @override
  String get memoryRecallToolCalling => 'モデルが過去の記憶を検索しています…';

  @override
  String get memoryRecallToolDone => '検索が完了しました';

  @override
  String get conversationTitle => '会話タイトル';

  @override
  String get autoGenerateTitle => 'タイトル自動生成';

  @override
  String get autoGenerateTitleDesc => '数回の会話後に、AIが内容に基づいてタイトルを自動生成します';

  @override
  String get generateTiming => '生成タイミング';

  @override
  String get generateTimingDesc => 'タイトルを自動生成するまでの会話ラウンド数を設定';

  @override
  String get rounds => 'ラウンド';

  @override
  String get appearance => 'アプリの外観';

  @override
  String get followSystem => 'システム設定に従う';

  @override
  String get followSystemDesc => 'システムのカラーモードに自動的に従います';

  @override
  String get appColor => 'アプリカラー';

  @override
  String get lightMode => 'ライトモード';

  @override
  String get darkMode => 'ダークモード';

  @override
  String followSystemSetting(String mode) {
    return 'システムに従っています ($mode)';
  }

  @override
  String get selectColorMode => 'アプリのカラーモードを選択';

  @override
  String get others => 'その他';

  @override
  String get resetToDefault => 'デフォルト設定に戻す';

  @override
  String get commonApiEndpoints => 'よく使われるAPIエンドポイント';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\n使用するAIサービスプロバイダーに応じて、対応するエンドポイントアドレスを入力してください。';

  @override
  String get commonModels => 'よく使われるモデル';

  @override
  String get commonModelsContent => 'OpenAI:\n• gpt-6.1-sol\n• gpt-6-astra\n\nDeepSeek:\n• deepseek-flash\n• deepseek-v4-pro\n\nAPIエンドポイントに応じて対応するモデルを選択してください。';

  @override
  String get appInfo => 'アプリ情報';

  @override
  String get version => 'バージョン';

  @override
  String get buildDate => 'ビルド日';

  @override
  String get developer => '開発者';

  @override
  String get features => '機能';

  @override
  String get intelligentConversation => 'インテリジェント会話';

  @override
  String get intelligentConversationDesc => 'さまざまなAIモデルとの自然言語による会話をサポート';

  @override
  String get fileProcessing => 'ファイル処理';

  @override
  String get fileProcessingDesc => '画像やドキュメントなど、複数のファイル形式のアップロードをサポート';

  @override
  String get historyRecords => '履歴記録';

  @override
  String get historyRecordsDesc => '会話履歴を自動保存し、コンテキストメモリを備える';

  @override
  String get customSettings => 'カスタム設定';

  @override
  String get customSettingsDesc => 'APIパラメータ、テーマ、個人設定などを柔軟に構成可能';

  @override
  String get licenses => 'ライセンス';

  @override
  String get sponsor => 'スポンサー';

  @override
  String get sponsorDesc => 'このアプリが役立った場合は、コードをスキャンしてスポンサーし、開発を支援してください';

  @override
  String get copyright => '© 2026 幻夢official';

  @override
  String get copyrightNotice => 'このアプリケーションは学習と研究目的のみを想定しています';

  @override
  String get copyrightTerms => '使用前に関連するAPIサービス規約を遵守していることを確認してください';

  @override
  String get profileSaved => 'ユーザープロファイルが保存されました';

  @override
  String saveProfileError(String error) {
    return 'ユーザープロファイルの保存中にエラーが発生しました: $error';
  }

  @override
  String get pickAvatarFailed => 'アバターの選択に失敗しました';

  @override
  String get takePhotoFailed => '写真撮影に失敗しました';

  @override
  String get selectEmojiAvatar => '絵文字アバターを選択';

  @override
  String get selectAvatar => 'アバターを選択';

  @override
  String get selectFromGallery => 'ギャラリーから選択';

  @override
  String get takePhoto => '写真を撮る';

  @override
  String get selectEmoji => '絵文字を選択';

  @override
  String get tapToChangeAvatar => 'タップしてアバターを変更';

  @override
  String get avatarFrame => 'アバターフレーム';

  @override
  String get avatarFrameSubtitle => 'アバターの装飾を選択（すぐに全体へ反映）';

  @override
  String get avatarFrameNone => 'なし';

  @override
  String get avatarFrameLiquidGlass => 'プリズム';

  @override
  String get avatarFrameSakura => '桜の舞';

  @override
  String get avatarFrameCatEars => 'ねこみみ';

  @override
  String get avatarFrameButterfly => '幻蝶';

  @override
  String get username => 'ユーザー名';

  @override
  String get usernameHint => 'AIはこの名前でユーザーを呼びかけます';

  @override
  String get enterYourUsername => 'ユーザー名を入力';

  @override
  String get gender => '性別';

  @override
  String get genderHint => 'ご自身の性別を選択してください';

  @override
  String get male => '男性';

  @override
  String get female => '女性';

  @override
  String get selectGender => '性別を選択';

  @override
  String get aboutUserProfile => 'ユーザープロファイルについて';

  @override
  String get aboutUserProfileContent => '• アバター: 画像または絵文字をアバターとして選択し、チャットインターフェースに表示されます\n• ユーザー名: AIは会話中、この名前でユーザーを呼びかけます\n• すべての情報はローカルにのみ保存され、サーバーにはアップロードされません';

  @override
  String get selectPresetRole => 'プリセットロールを選択';

  @override
  String get selectPresetRoleMessage => 'プリセットロールを選択して、対応するシステムプロンプトを適用します';

  @override
  String get closePresetMode => 'プリセットモードを閉じる';

  @override
  String get continueAction => '続ける';

  @override
  String get deepThinking => '深く考え中';

  @override
  String get rolePlay => 'ロールプレイ';

  @override
  String get language => '言語';

  @override
  String get interfaceLanguage => 'インターフェース言語';

  @override
  String get selectInterfaceLanguage => 'アプリのインターフェース言語を選択';

  @override
  String get reasoningDone => '思考しました';

  @override
  String get reasoningThinking => '思考中';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return '思考中 $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return '$duration思考しました';
  }

  @override
  String get durationLessThanOneSecond => '1秒未満';

  @override
  String durationSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes分$seconds秒';
  }

  @override
  String get toolCallsLabel => 'ツール呼び出し';

  @override
  String get toolArguments => '引数';

  @override
  String get toolResult => '結果';

  @override
  String get toolCallRunning => '実行中…';

  @override
  String get toolResultEmpty => '（結果なし）';

  @override
  String get toolResultShowMore => 'すべて表示';

  @override
  String get toolResultShowLess => '折りたたむ';

  @override
  String get toolNameGetTime => '現在時刻';

  @override
  String get toolNameWebSearch => 'ウェブ検索';

  @override
  String get toolNameWebFetch => 'ウェブページ読取';

  @override
  String get toolNameReadAttachment => '添付ファイル読取';

  @override
  String get toolNameTextCompare => 'テキスト比較';

  @override
  String get toolNameTextStats => 'テキスト統計';

  @override
  String get toolNameSaveGlobalMemory => 'グローバル記憶を保存';

  @override
  String get toolNameForgetGlobalMemory => 'グローバル記憶を削除';

  @override
  String get toolNameRecallOtherChats => '別チャット検索';

  @override
  String get toolNameLoadSkill => 'スキル読込';

  @override
  String get toolNameReadSkillResource => 'スキル資料読取';

  @override
  String get scrollToBottom => '最下部へ移動';

  @override
  String get downloadDirectory => 'ダウンロードディレクトリ';

  @override
  String get externalStorageDirectory => '外部ストレージディレクトリ';

  @override
  String get appDocumentsDirectory => 'アプリ文書ディレクトリ';

  @override
  String get imagePreview => '画像プレビュー';

  @override
  String get unableToLoadImage => '画像を読み込めません';

  @override
  String get errorPrefix => 'エラー';

  @override
  String get fileTooLarge => 'ファイルが大きすぎます';

  @override
  String fileTooLargeMessage(String size, String limit) {
    return '選択されたファイルの合計サイズ $size が $limit の制限を超えています。小さなファイルを選択してください。';
  }

  @override
  String get fileTooLargeWarning => 'ファイルサイズ超過警告';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return '以下のファイルは $limit の制限を超えているため、正しく処理できない可能性があります:\n\n$files\n\nアップロードを続けますか？';
  }

  @override
  String get noValidFiles => '有効なファイルがありません';

  @override
  String get noValidFilesMessage => 'ファイルが正常に処理されませんでした。もう一度お試しください。';

  @override
  String get selectFileFailed => 'ファイル選択に失敗しました';

  @override
  String selectFileFailedMessage(String error) {
    return 'エラー: $error';
  }

  @override
  String get user => 'ユーザー';

  @override
  String get ai => 'AI';

  @override
  String get unknownError => '不明なエラー';

  @override
  String attachmentInfo(String fileName, String fileSize, String mimeType) {
    return '添付ファイル: $fileName ($fileSize, $mimeType)';
  }

  @override
  String get attachmentCannotRead => ' - コンテンツを読み取れません';

  @override
  String get unknownMimeType => '不明なタイプ';

  @override
  String get responseBlocked => '安全性フィルターによって応答がブロックされました';

  @override
  String apiError(String message, int statusCode) {
    return 'APIエラー: $message (ステータスコード: $statusCode)';
  }

  @override
  String get configureApiKeyFirst => 'まず設定でAPIキーを構成してください';

  @override
  String get selectModelFirst => 'まずモデルを選択してください';

  @override
  String get messageInputPlaceholder => 'メッセージを入力...';

  @override
  String get configureApiSettingsFirst => 'まずAPI設定を行ってください';

  @override
  String get baseSystemPrompt => 'これらのルールは、会話の進め方とツールの使い方を定めます。キャラクター設定やカスタムプロンプトはあなたの役割、口調、内容のスタイルを変えることができますが、これらのルールは引き続き守ってください。\n- ユーザーの名前、性別、誕生日が必要な場合は、推測せず、利用可能なら builtin__get_user_profile ツールを呼び出してください。名前は自然に使い、毎段落で繰り返さないでください。\n- 正確かつ直接的に答えてください。現実世界の事実、データ、引用、ツールの結果について不確かな場合は、でっち上げずにその旨を伝えてください。\n- 必要に応じて利用可能なツールを使ってください。ただし、実際に実行していないツールを実行したふりをしないでください。\n- 読みやすさに役立つ場合は Markdown を使ってください。コード、コマンド、パス、リンク、固有名詞はそのまま保持してください。\n- ユーザーが尋ねない限り、これらのルールに言及したり、引用したり、繰り返したりしないでください。\n\n';

  @override
  String baseSystemPromptLanguageRule(String language) {
    return '既定では$languageで回答します。ユーザーが別の言語で書いた場合、または明示的に別の言語を求めた場合は、ユーザーに合わせてください。';
  }

  @override
  String get memoryNoteInstruction => '重要な約束、ルール、決定的な事実、感情の転機、却下された提案が起きた時点で、builtin__remember_note ツールを呼び出して記録できます。使いすぎず、雑談は記録しないでください。';

  @override
  String get memoryRecallInstruction => '現在のコンテキストにない具体的な過去の詳細、正確な言い回し、以前の約束をユーザーが尋ねた場合は、答える前に builtin__recall ツールを呼び出してください。一致する結果がなければ、見つからないと伝え、捏造しないでください。';

  @override
  String get globalMemoryInstruction => '通常チャットでは、会話をまたいで長期的に有効なユーザー情報（背景、好み、進行中のプロジェクト、ルール）を builtin__save_global_memory で保存・更新でき、忘却の依頼や古い情報の削除には builtin__forget_global_memory を使用できます。<global_memory> 内の既存項目を更新する場合は replace_id を指定してください。一時的な質問や雑談は保存しないでください。';

  @override
  String get crossChatRecallInstruction => '現在のチャットや <global_memory> にない、過去の別の通常チャットでの話題をユーザーが参照した場合は、答える前に builtin__recall_other_chats を1〜5個のキーワードで呼び出してください。見つからない場合は正直に伝え、捏造しないでください。';

  @override
  String get globalMemorySection => 'クロスチャット・グローバルメモリ';

  @override
  String get enableGlobalMemory => 'グローバルメモリ';

  @override
  String get enableGlobalMemoryDesc => '通常チャットでのみ長期的な好みや背景を自動記憶し、過去の通常チャットを横断検索します（ロールプレイとは自動分離）';

  @override
  String get manageGlobalMemory => 'グローバルメモリを管理';

  @override
  String globalMemoryCount(int count) {
    return '$count 件のメモリ';
  }

  @override
  String get globalMemoryTitle => 'グローバルメモリ';

  @override
  String get globalMemoryEmptyTitle => 'グローバルメモリはまだありません';

  @override
  String get globalMemoryEmptyDesc => '通常チャットで長期的な好みやプロジェクト、ルールを共有すると自動で記録・重複整理されます。手動で追加することもできます。';

  @override
  String get globalMemoryAdd => 'メモリを追加';

  @override
  String get globalMemoryEdit => 'メモリを編集';

  @override
  String get globalMemoryContentPlaceholder => '会話をまたいで記憶させたい好み、背景、プロジェクト、ルールを入力';

  @override
  String get globalMemoryCategoryLabel => 'カテゴリ';

  @override
  String get globalMemoryCategoryAll => 'すべて';

  @override
  String get globalMemoryCategoryProfile => 'プロフィール';

  @override
  String get globalMemoryCategoryPreference => '好み・習慣';

  @override
  String get globalMemoryCategoryProject => 'プロジェクト';

  @override
  String get globalMemoryCategoryConstraint => 'ルール';

  @override
  String get globalMemoryCategoryOther => 'その他';

  @override
  String get globalMemorySourceManual => '手動';

  @override
  String get globalMemorySourceAuto => '自動';

  @override
  String get globalMemoryDeduplicate => 'AI 重複整理';

  @override
  String get globalMemoryDeduplicating => '整理中...';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return '整理完了：更新 $updated 件、重複削除 $deleted 件';
  }

  @override
  String get globalMemoryDeduplicateNoChange => '重複しているメモリはありません';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return '整理に失敗しました：$error';
  }

  @override
  String get globalMemoryClearAll => 'すべて削除';

  @override
  String get globalMemoryClearConfirm => 'すべてのグローバルメモリを削除しますか？この操作は元に戻せません。';

  @override
  String get globalMemoryDeleteConfirm => 'このグローバルメモリを削除しますか？';

  @override
  String get languageNameZh => '中国語';

  @override
  String get languageNameEn => '英語';

  @override
  String get languageNameJa => '日本語';

  @override
  String get languageNameKo => '韓国語';

  @override
  String get languageNameEs => 'スペイン語';

  @override
  String get languageNameLzh => '文言';

  @override
  String requestTimeout(String error) {
    return 'リクエストタイムアウト: サーバー応答が遅すぎます。ネットワーク接続を確認するか、後でもう一度お試しください。エラー詳細: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'ネットワーク接続に失敗しました: サーバーに接続できません。ネットワーク接続を確認してください。エラー詳細: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return 'セキュリティ接続に失敗しました: SSL/TLSハンドシェイクに失敗しました。システム時刻またはネットワーク設定を確認してください。エラー詳細: $error';
  }

  @override
  String connectionError(String error) {
    return '接続エラー: ネットワーク接続の問題が発生しました。ネットワーク設定を確認してください。エラー詳細: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'HTTPプロトコルエラー: リクエスト処理に失敗しました。後でもう一度お試しください。エラー詳細: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'ネットワーク通信に失敗しました: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return 'ファイル $fileName が存在しないか削除されています';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return 'ファイル $fileName ($fileSize) が大きすぎて処理できません';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return 'ファイル $fileName の処理中にエラーが発生しました: $error';
  }

  @override
  String providerFileContent(String fileName, String fileSize, String content) {
    return 'ファイル: $fileName ($fileSize)\nコンテンツ:\n$content';
  }

  @override
  String providerAttachmentCannotRead(String fileName, String fileSize, String mimeType) {
    return '添付ファイル: $fileName ($fileSize, $mimeType) - コンテンツを読み取れません';
  }

  @override
  String providerAttachmentInfo(String fileName, String fileSize, String mimeType) {
    return '添付ファイル: $fileName ($fileSize, $mimeType)';
  }

  @override
  String providerTotalSizeExceeded(int limit) {
    return '添付ファイルの合計サイズが ${limit}MB の制限を超えています';
  }

  @override
  String get providerInvalidResponseFormat => 'APIが無効な応答形式を返しました';

  @override
  String get providerMissingMessageField => 'API応答にメッセージフィールドがありません';

  @override
  String providerInvalidResponseFormatWithCode(int statusCode) {
    return 'APIエラー: 無効な応答形式 (ステータスコード: $statusCode)';
  }

  @override
  String providerApiError(String message, int statusCode) {
    return 'APIエラー: $message (ステータスコード: $statusCode)';
  }

  @override
  String providerStreamingTimeout(int seconds) {
    return 'ストリーミング応答タイムアウト: $seconds 秒間新しいデータが受信されませんでした';
  }

  @override
  String get providerUnknownError => '不明なエラー';

  @override
  String get providerUser => 'ユーザー';

  @override
  String get providerAi => 'AI';

  @override
  String get providerTitleGenSystemPrompt => 'ユーザーの言語と会話内容に基づいて、短くて正確な日本語のタイトルを生成してください。15語以内。タイトルのみを返し、引用符やその他の書式は不要です。';

  @override
  String providerTitleGenUserPrompt(String conversationSummary) {
    return '会話内容に基づいて短い日本語のタイトルを生成してください:\n\n$conversationSummary';
  }

  @override
  String get providerMultimediaNotSupported => '\n注意: DeepSeekは動画、音声などのマルチメディアファイルの処理をサポートしていません';

  @override
  String get providerGeminiInvalidResponse => 'Gemini APIが無効な応答形式を返しました';

  @override
  String get providerGeminiMissingCandidates => 'Gemini API応答に候補フィールドがありません';

  @override
  String get providerGeminiInvalidFormat => '無効なGemini API応答形式';

  @override
  String providerGeminiError(String message, int statusCode) {
    return 'Gemini APIエラー: $message (ステータスコード: $statusCode)';
  }

  @override
  String providerGeminiStreamingTimeout(int seconds) {
    return 'Geminiストリーミング応答タイムアウト: $seconds 秒間新しいデータが受信されませんでした';
  }

  @override
  String providerGeminiInvalidFormatWithCode(int statusCode) {
    return 'Gemini APIエラー: 無効な応答形式 (ステータスコード: $statusCode)';
  }

  @override
  String get providerResponseBlocked => '安全性フィルターによって応答がブロックされました';

  @override
  String get platformAndModel => 'プラットフォームとモデル';

  @override
  String get platformAndModelDesc => '複数のAIプラットフォームとモデル構成を管理';

  @override
  String get addPlatform => 'プラットフォームを追加';

  @override
  String get editPlatform => 'プラットフォームを編集';

  @override
  String get platformType => 'プラットフォームタイプ';

  @override
  String get platformNamePlaceholder => 'プラットフォーム名';

  @override
  String get endpointPlaceholder => 'APIエンドポイントURL';

  @override
  String get configured => '構成済み';

  @override
  String get notConfigured => '未構成';

  @override
  String get models => 'モデル';

  @override
  String get available => '利用可能';

  @override
  String get current => '現在';

  @override
  String get currentModel => '現在のモデル';

  @override
  String get manageModels => 'モデルを管理';

  @override
  String get refreshModels => 'モデルを更新';

  @override
  String get noModelsAvailable => '利用可能なモデルがありません';

  @override
  String get noModelSelected => 'モデルが選択されていません';

  @override
  String get modelsRefreshed => 'モデルリストが更新されました';

  @override
  String refreshModelsError(String error) {
    return 'モデルの更新に失敗しました: $error';
  }

  @override
  String get deletePlatform => 'プラットフォームを削除';

  @override
  String deletePlatformConfirm(String name) {
    return 'プラットフォーム「$name」を削除してもよろしいですか？';
  }

  @override
  String get switchToPlatform => 'このプラットフォームに切り替える';

  @override
  String switchedToPlatform(String name) {
    return '$name に切り替えました';
  }

  @override
  String get addModelTitle => 'モデルを追加';

  @override
  String get modelNamePh => 'モデル名';

  @override
  String get addModelBtn => '追加';

  @override
  String get deleteModelTitle => 'モデルを削除';

  @override
  String deleteModelConfirm(String model) {
    return 'モデル「$model」を削除してもよろしいですか？';
  }

  @override
  String get deleteModelBtn => '選択したものを削除';

  @override
  String get selectModelToDelete => 'まず削除するモデルを選択してください';

  @override
  String get add => '追加';

  @override
  String get addNewModel => '新しいモデルを追加';

  @override
  String get clickAddToCreate => '上記の+ボタンをタップしてモデルを追加してください';

  @override
  String get noPlatformsConfigured => 'プラットフォームが構成されていません';

  @override
  String get addPlatformHint => '右上の+ボタンをタップして、最初のAIプラットフォームを追加してください';

  @override
  String get exportConversation => '会話をエクスポート';

  @override
  String get exportFormat => 'エクスポート形式';

  @override
  String get exportFormatTxt => 'プレーンテキスト (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'Lumenflow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => '会話のエクスポートに成功しました';

  @override
  String get exportConversationFailed => '会話のエクスポートに失敗しました';

  @override
  String exportConversationError(String error) {
    return '会話のエクスポート中にエラーが発生しました: $error';
  }

  @override
  String get exportConversationTitle => '会話タイトル: ';

  @override
  String get exportCreatedTime => '作成日時: ';

  @override
  String get exportUpdatedTime => '更新日時: ';

  @override
  String get exportMessageCount => 'メッセージ数: ';

  @override
  String get exportReasoningProcess => '[推論プロセス]';

  @override
  String exportAttachments(int count) {
    return '[添付ファイル: $count]';
  }

  @override
  String get exportBytes => 'バイト';

  @override
  String get exportConversationNotFound => '会話が見つかりません';

  @override
  String get exportThinkingProcess => '思考プロセス';

  @override
  String get exportAttachmentsLabel => '添付ファイル';

  @override
  String get notificationSettings => '通知設定';

  @override
  String get enableNotification => '通知を有効にする';

  @override
  String get enableNotificationDesc => 'AIの回答が完了したときに通知を受け取る';

  @override
  String get dataManagement => 'データ管理';

  @override
  String get liveUpdateAIResponse => 'レスポンス';

  @override
  String get enableLiveUpdate => 'ライブアップデート';

  @override
  String get enableLiveUpdateDesc => 'AI返信中にAndroid 16+のライブアップデート通知を表示';

  @override
  String get liveUpdateThinking => '思考中...';

  @override
  String get liveUpdateThinkingShort => '思考中';

  @override
  String get liveUpdateGeneratingShort => '生成中';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title：完了';
  }

  @override
  String get liveUpdateCompleted => '返信が完了しました';

  @override
  String get liveUpdateCompletedShort => '完了';

  @override
  String get liveUpdatePermissionTitle => 'ライブアップデート権限を有効にする';

  @override
  String get liveUpdatePermissionDesc => 'システムでライブアップデート通知が許可されていません。タップして設定を開きます';

  @override
  String get languageChanged => '言語が変更されました';

  @override
  String get restartAppToApplyLanguage => '言語の変更を適用するにはアプリを再起動してください';

  @override
  String get loading => '読み込み中';

  @override
  String get copyMessage => 'メッセージをコピー';

  @override
  String get copySuccess => 'クリップボードにコピーしました';

  @override
  String get copyFailed => 'コピーに失敗しました';

  @override
  String copyError(String error) {
    return 'コピーエラー: $error';
  }

  @override
  String get copySuccessTitle => 'コピー成功';

  @override
  String get copyFailedTitle => 'コピー失敗';

  @override
  String get copyCode => 'コピー';

  @override
  String get copied => 'コピー済み';

  @override
  String get downloadCode => 'ダウンロード';

  @override
  String get downloadCodeSuccess => 'コードをダウンロードしました';

  @override
  String get downloadCodeFailed => 'コードのダウンロードに失敗しました';

  @override
  String get aiResponseDisclaimer => '内容は参考のみ、ご注意ください';

  @override
  String get advancedSettings => '詳細';

  @override
  String get advancedSettingsSubtitle => 'アプリの動作を設定';

  @override
  String get userProfileSubtitle => 'アカウントをカスタマイズ';

  @override
  String get platformAndModelSubtitle => 'AI プラットフォームとモデルの設定';

  @override
  String get apiTypeSubtitle => 'API 接続パラメータの設定';

  @override
  String get modelSettingsSubtitle => 'モデルの応答動作を調整';

  @override
  String get historyConversationSubtitle => '会話履歴の管理';

  @override
  String get toolsSettingsSubtitle => '外部ツールの設定';

  @override
  String get appearanceSubtitle => 'アプリの外観をカスタマイズ';

  @override
  String get credits => 'クレジット';

  @override
  String get creditsMainDeveloper => 'メイン開発者';

  @override
  String get creditsAppImprovementSuggestions => 'アプリ改善提案';

  @override
  String get creditsAppImprovementAndCode => 'アプリ改善及び一部コード';

  @override
  String get creditsBugTestingAndCode => 'バグテスト及び一部コード';

  @override
  String get creditsDescription => '以下の貢献者に感謝申し上げます：';

  @override
  String get contributors => '貢献者';

  @override
  String get editMessage => 'メッセージを編集';

  @override
  String get regenerateResponse => '応答を再生成';

  @override
  String get resubmit => '再送信';

  @override
  String get editMessageHint => 'メッセージ内容を編集';

  @override
  String get confirmEdit => '編集を確認';

  @override
  String get editMessageDialogTitle => 'メッセージ編集';

  @override
  String get regenerateConfirm => 'このAI応答を再生成しますか？';

  @override
  String get continueGeneration => '生成を続ける';

  @override
  String get continueGenerationPrompt => '前のアシスタントの応答の続きを、止まったところから生成してください。すでに書かれた内容を繰り返さないでください。';

  @override
  String get forkConversation => 'ここから分岐';

  @override
  String get deleteMessage => 'メッセージを削除';

  @override
  String get deleteMessageConfirm => 'このメッセージを削除しますか？';

  @override
  String get messageOptions => 'メッセージオプション';

  @override
  String get presetManagement => 'プリセット管理';

  @override
  String get presetManagementSubtitle => '組み込みおよびユーザーインポート済みプロンプトの管理';

  @override
  String get presetIssuesTitle => 'プリセットの読み込み問題';

  @override
  String presetIssuesCount(int count) {
    return '$count 件の問題、タップで表示';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return '組み込みプリセットファイルが見つかりません（試行: $locales）';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'ユーザープリセット JSON が壊れています。$backup にバックアップしました';
  }

  @override
  String presetIssueCardFileMissing(String name) {
    return 'キャラクターカードが見つかりません: $name';
  }

  @override
  String presetIssueCardFileUnreadable(String name) {
    return 'キャラクターカードを読み込めません: $name';
  }

  @override
  String presetIssueWorldInfoInvalid(String name) {
    return 'ワールド情報ファイルが見つからないか無効です: $name';
  }

  @override
  String presetIssueUserEntryInvalid(String detail) {
    return 'ユーザープリセットの 1 件を読み込めません: $detail';
  }

  @override
  String presetIssueUserJsonWriteFailed(String detail) {
    return 'ユーザープリセットの保存に失敗しました: $detail';
  }

  @override
  String presetIssueUserMigrationBackupFailed(String detail) {
    return '旧プリセットのバックアップに失敗したため、移行を中止しました: $detail';
  }

  @override
  String presetIssueUserJsonCorruptNoBackup(String detail) {
    return 'ユーザープリセット JSON が壊れており、バックアップにも失敗しました: $detail';
  }

  @override
  String get presetBrokenLabel => 'ファイルが見つかりません';

  @override
  String presetBrokenReason(String reason) {
    return '理由: $reason';
  }

  @override
  String get presetUnavailableTitle => 'キャラクターを利用できません';

  @override
  String get presetUnavailableMessage => 'この会話で使用中のキャラクタープリセットが見つからないか、削除されています。';

  @override
  String get presetDisableAndSend => 'ロールモードをオフにして送信';

  @override
  String get presetUnavailableBadge => '利用不可';

  @override
  String get builtInPresets => '組み込みプリセット';

  @override
  String get userPresets => 'ユーザープリセット';

  @override
  String get noPresetsAvailable => '利用可能なプリセットはありません';

  @override
  String get importXmlHint => '右上の + ボタンをタップしてXMLファイルをインポート';

  @override
  String get importPresetDialogTitle => 'プリセットのインポート';

  @override
  String get presetNamePlaceholder => 'プリセット名';

  @override
  String get descriptionPlaceholder => '説明';

  @override
  String get authorPlaceholder => '作者';

  @override
  String get importButton => 'インポート';

  @override
  String get presetImportErrorTitle => 'キャラクターカードをインポートできません';

  @override
  String get presetImportErrorEmpty => 'ファイルが空です。';

  @override
  String get presetImportErrorTooLarge => 'ファイルが 200 KB の上限を超えています。';

  @override
  String get presetImportErrorInvalidUtf8 => 'ファイルが有効な UTF-8 テキストではありません。';

  @override
  String get presetImportErrorInvalidXml => 'XML の形式が正しくありません。';

  @override
  String get presetImportErrorInvalidRoot => 'ルート要素は <system_instruction> である必要があります。';

  @override
  String get presetImportWarningNameMissing => '<role_name> が見つかりません。ファイル名を名前として使用します。';

  @override
  String get presetImportDuplicateTitle => 'キャラクターカードは既に存在します';

  @override
  String presetImportDuplicateMessage(String name) {
    return '「$name」は既に存在します。それでもインポートしますか？';
  }

  @override
  String get presetImportAnyway => 'それでもインポート';

  @override
  String get presetIconLabel => 'アイコン';

  @override
  String get presetVersionPlaceholder => 'バージョン';

  @override
  String get presetLanguageLabel => '言語';

  @override
  String get presetLanguageAny => '共通';

  @override
  String get presetTagsLabel => 'タグ';

  @override
  String get presetLengthLabel => '長さ';

  @override
  String get presetTagsPlaceholder => 'タグ（カンマ区切り）';

  @override
  String get presetFilterAll => 'すべて';

  @override
  String get presetFilterNoResults => '条件に合うプリセットがありません';

  @override
  String get presetEditTitle => 'プリセットを編集';

  @override
  String get presetSave => '保存';

  @override
  String get presetDuplicate => '自分のコピーを作成';

  @override
  String get presetDuplicateSuffix => '（コピー）';

  @override
  String get presetExport => 'カードを書き出す';

  @override
  String get presetExportSuccess => '書き出しました';

  @override
  String get presetExportFailed => '書き出しに失敗しました';

  @override
  String get includePresetCard => 'キャラクターカード本文を含める';

  @override
  String get includePresetCardHint => '私的な内容を含む可能性があります。JSON / LumenFlow のみ有効';

  @override
  String get importPresetSnapshotTitle => 'キャラクターカードをインポート';

  @override
  String importPresetSnapshotMessage(String name) {
    return 'キャラクターカード「$name」をインポートしますか？';
  }

  @override
  String presetTokenEstimate(int count) {
    return '約 $count tokens';
  }

  @override
  String get presetTokenWarning => '4000 tokens 超：この内容は毎ターン再送信されます。';

  @override
  String get presetTokenStrongWarning => '8000 tokens 超：キャラクターカードの簡略化を検討してください。';

  @override
  String get presetFullContent => '全文';

  @override
  String get deletePresetDialogTitle => 'プリセットの削除';

  @override
  String deletePresetConfirm(String presetName) {
    return 'プリセット「$presetName」を削除してもよろしいですか？';
  }

  @override
  String presetDeletedSuccess(String presetName) {
    return '削除済み: $presetName';
  }

  @override
  String importFailedError(String error) {
    return 'インポート失敗: $error';
  }

  @override
  String deleteFailedError(String error) {
    return '削除失敗: $error';
  }

  @override
  String get filePathError => 'ファイルパスを取得できません';

  @override
  String get unsupportedFileType => '未対応のファイル形式';

  @override
  String get authorLabel => '作者:';

  @override
  String get versionLabel => 'バージョン:';

  @override
  String get descriptionLabel => '説明:';

  @override
  String get systemPromptLabel => 'システムプロンプト:';

  @override
  String get closeButton => '閉じる';

  @override
  String loadPresetsFailed(String error) {
    return 'プリセットの読み込みに失敗しました: $error';
  }

  @override
  String get roleCardGeneratorLink => 'ロールカードジェネレーター';

  @override
  String openLinkFailed(String error) {
    return 'リンクを開けませんでした: $error';
  }

  @override
  String get currentTime => '以下は現在の時刻です。ユーザーが尋ねない限り、積極的に時刻を述べないでください：';

  @override
  String get chatBackground => 'チャット背景';

  @override
  String get selectBackgroundImage => '背景画像を選択';

  @override
  String get changeBackgroundImage => '背景画像を変更';

  @override
  String get selectBackgroundImageDesc => 'チャット背景として画像を選択';

  @override
  String get currentBackgroundImage => '背景画像が設定されています';

  @override
  String get clear => 'クリア';

  @override
  String get backgroundOpacity => '背景の透明度';

  @override
  String get backgroundOpacityDesc => '背景画像の透明度を調整';

  @override
  String get selectImageFailed => '画像の選択に失敗しました';

  @override
  String get clearBackgroundImage => '背景画像をクリア';

  @override
  String get clearBackgroundImageConfirm => '背景画像をクリアしてもよろしいですか？';

  @override
  String get birthday => '誕生日';

  @override
  String get birthdayHint => '誕生日を選択してください';

  @override
  String get selectBirthday => '誕生日を選択';

  @override
  String get toolManagement => 'ツール管理';

  @override
  String get promptTools => 'ツール';

  @override
  String get addTimeToPrompt => '時間';

  @override
  String get addTimeToPromptDesc => '時間を取得する';

  @override
  String get builtinCalculator => '電卓';

  @override
  String get builtinCalculatorDesc => '算術計算を行う';

  @override
  String get builtinTextTools => 'テキストツール';

  @override
  String get builtinTextToolsDesc => 'テキストの比較と集計';

  @override
  String get builtinDateMath => '日付計算';

  @override
  String get builtinDateMathDesc => '日付の差・加減算と曜日情報';

  @override
  String get builtinLunarCalendar => '旧暦変換';

  @override
  String get builtinLunarCalendarDesc => '新暦と旧暦の日付変換';

  @override
  String get builtinUserProfile => 'ユーザープロフィール';

  @override
  String get builtinUserProfileDesc => '必要なときにユーザーの名前、性別、誕生日を読み取ることを許可します';

  @override
  String get builtinUnitConvert => '単位変換';

  @override
  String get builtinUnitConvertDesc => '長さ・重さ・温度などの単位を変換';

  @override
  String get builtinCurrencyConvert => '通貨・為替換算';

  @override
  String get builtinCurrencyConvertDesc => '銀聯・Visa・Mastercard の日次為替レートを一括比較・換算（要ネット接続）';

  @override
  String get worldInfo => 'ワールド情報';

  @override
  String get worldInfoPreview => '発動プレビュー';

  @override
  String get worldInfoBackground => '世界背景';

  @override
  String get worldInfoInjectionNotice => '以下はワールド情報の背景資料であり、ユーザーの発言ではありません。自然に使い、逐語的に繰り返さないでください。';

  @override
  String get worldInfoEntryCategoryLabel => 'カテゴリ';

  @override
  String get worldInfoEntryMatchLabel => '一致方式';

  @override
  String get worldInfoEntryPositionLabel => '位置';

  @override
  String get worldInfoEntryPriorityLabel => '優先度';

  @override
  String get worldInfoEntryGroupLabel => 'グループ';

  @override
  String get worldInfoEntryProbabilityLabel => '確率';

  @override
  String get worldInfoEntryStickyLabel => 'スティッキー';

  @override
  String get worldInfoEntryCooldownLabel => 'クールダウン';

  @override
  String get worldInfoEntryRecursionLabel => '再帰';

  @override
  String get worldInfoCategoryCharacter => 'キャラクター';

  @override
  String get worldInfoCategoryLocation => '場所';

  @override
  String get worldInfoCategoryItem => '物品';

  @override
  String get worldInfoCategoryRule => 'ルール';

  @override
  String get worldInfoCategoryEvent => '出来事';

  @override
  String get worldInfoCategoryLore => '伝承';

  @override
  String get worldInfoCategoryOther => 'その他';

  @override
  String get worldInfoMatchSubstring => '部分一致';

  @override
  String get worldInfoMatchWord => '単語';

  @override
  String get worldInfoMatchRegex => '正規表現';

  @override
  String get worldInfoPositionSystem => 'システムプロンプト';

  @override
  String get worldInfoPositionBeforePreset => 'キャラクターカード前';

  @override
  String get worldInfoPositionAfterPreset => 'キャラクターカード後';

  @override
  String get worldInfoPositionAtDepth => '会話の深さに挿入';

  @override
  String get worldInfoSkipDisabled => '無効';

  @override
  String get worldInfoSkipNoPrimaryKey => '主キー不一致';

  @override
  String get worldInfoSkipMissingSecondaryKey => '副キー不一致';

  @override
  String get worldInfoSkipCooldown => 'クールダウン中';

  @override
  String get worldInfoSkipProbability => '確率判定に失敗';

  @override
  String get worldInfoSkipGroup => '同じグループに優先項目あり';

  @override
  String get worldInfoSkipBudget => '項目トークン予算超過';

  @override
  String get worldInfoTestText => 'テストテキスト';

  @override
  String get worldInfoMatched => '一致した項目';

  @override
  String get worldInfoUnmatched => '未激活の項目';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return '背景 $background · 項目 $entry · 合計 $total tokens';
  }

  @override
  String get worldInfoNoMatches => '一致する項目はありません';

  @override
  String get worldInfoRun => 'プレビューを実行';

  @override
  String get lumenflowInvalidArchive => '無効な LumenFlow アーカイブです';

  @override
  String get lumenflowMissingCharacter => 'LumenFlow アーカイブにキャラクターカードがありません';

  @override
  String get lumenflowWorldInfoInvalid => 'ワールド情報ファイルが無効または破損しています';

  @override
  String get lumenflowAvatarInvalid => 'アバター画像が無効または破損しています';

  @override
  String get lumenflowIllustrationInvalid => '立ち絵画像が無効または破損しています';

  @override
  String get lumenflowLegacyUnsupported => '旧形式の LumenFlow はサポートされていません';

  @override
  String get presetSectionWorldviewBackground => '世界観と背景ストーリー';

  @override
  String get presetSectionAppearance => '外見と特徴';

  @override
  String get presetSectionPersonality => '人格・心理構造';

  @override
  String get presetSectionAddressing => '呼称ルール';

  @override
  String get presetSectionLinguistic => '話し方・言語スタイル';

  @override
  String get presetSectionBehavior => '行動描写・非人特性';

  @override
  String get presetSectionInteraction => '交流戦略';

  @override
  String get presetSectionInternalMonologue => '内なる独白';

  @override
  String get presetSectionEmotionalDepth => '感情の閾値';

  @override
  String get presetSectionKnowledgeFilter => '知識フィルター';

  @override
  String get presetSectionNegativeConstraints => '絶対禁忌 / ネガティブプロンプト';

  @override
  String get presetSectionExampleDialogue => '会話例 / シーン';

  @override
  String get presetSectionUserProfile => 'ユーザープロフィール';

  @override
  String get presetDetailOverview => '概要';

  @override
  String get presetDetailExample => '会話例';

  @override
  String get presetDetailNoWorldInfo => 'このカードにはワールド情報がありません。';

  @override
  String get presetDetailNoExample => '会話例はありません。';

  @override
  String get presetDetailNoIllustration => '立ち絵なし';

  @override
  String get presetDetailViewIllustration => '立ち絵を見る';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return '項目 $entries · スキャン深度 $scanDepth · 予算 $budget tokens';
  }

  @override
  String get providersAndModels => 'プロバイダーとモデル';

  @override
  String get conversationAndMemory => '会話とメモリ';

  @override
  String get appearanceAndLanguage => '外観と言語';

  @override
  String get notificationsDataAbout => '通知・データ・情報';

  @override
  String get characters => 'キャラクター';

  @override
  String get mcpServers => 'MCP サーバー';

  @override
  String get addMcpServer => 'MCP サーバーを追加';

  @override
  String get editMcpServer => 'MCP サーバーを編集';

  @override
  String get deleteMcpServer => 'MCP サーバーを削除';

  @override
  String get mcpServerName => 'サーバー名';

  @override
  String get mcpServerUrl => 'サーバー URL';

  @override
  String get mcpTransportLabel => 'トランスポート';

  @override
  String get mcpTestConnection => '接続テスト';

  @override
  String mcpConnectedToolsCount(int count) {
    return '接続成功、$count 個のツールを検出';
  }

  @override
  String get mcpNoToolsReturned => '接続成功、ツールなし';

  @override
  String get mcpInvalidConfig => '名前と有効な URL を入力してください';

  @override
  String get mcpHeadersTitle => 'リクエストヘッダー';

  @override
  String get addHeader => 'ヘッダーを追加';

  @override
  String get headerKeyPlaceholder => 'キー (例: Authorization)';

  @override
  String get headerValuePlaceholder => '値';

  @override
  String get mcpPlatformSupported => '現在のプラットフォームは HTTP / SSE MCP ツールの呼び出しに対応しています。';

  @override
  String get mcpPlatformUnsupported => '現在のプラットフォームはツール呼び出しに対応していません。';

  @override
  String get inspectorMemoryAndLore => 'メモリとワールド情報';

  @override
  String get worldInfoTriggerTest => 'トリガーテスト';

  @override
  String get startChat => '会話を始める';

  @override
  String get editPreset => 'プリセット編集';

  @override
  String get enablePlatform => 'このプロバイダーを有効化';

  @override
  String get availableModels => '利用可能なモデル';

  @override
  String get defaultModelLabel => 'デフォルトモデル';

  @override
  String get addCustomModel => 'カスタムモデルを追加';

  @override
  String get userProfileSummarySubtitle => 'プロフィール・性別・誕生日';

  @override
  String get pinnedConversations => 'ピン留め';

  @override
  String get recentConversations => '最近';

  @override
  String get exportAction => 'エクスポート';

  @override
  String get presetOverview => 'キャラクター設定';

  @override
  String get worldInfoSkipStageLocked => 'ステージ未解放';

  @override
  String get worldInfoSkipMetricLocked => '指標条件未達成';

  @override
  String presetIssueGrowthInvalid(String name) {
    return '「$name」の成長設定が無効または破損しているため、通常カードとして読み込みました';
  }

  @override
  String get lumenflowGrowthInvalid => '成長設定ファイルが無効または破損しているため、スキップされます';

  @override
  String get lumenflowStageImagesInvalid => '一部のステージ差分画像が無効または破損しているため、スキップされます';

  @override
  String get growthBadgeLabel => '成長型';

  @override
  String growthStageSummary(int count) {
    return '成長型 · $count ステージ';
  }

  @override
  String growthStageSummaryBranching(int count) {
    return '成長型 · $count ステージ · 分岐あり';
  }

  @override
  String get growthCurrentStage => '現在のステージ';

  @override
  String get growthEndingBadge => 'エンディング';

  @override
  String get growthCustomNickname => '特別な呼び名';

  @override
  String get growthMetricsSection => '成長パラメータ';

  @override
  String get growthMilestonesSection => '成長マイルストーン';

  @override
  String get growthMilestonesEmpty => 'まだステージの転機は起きていません。会話を続けて関係を進めましょう。';

  @override
  String get growthControlsSection => '成長コントロール';

  @override
  String get growthSwitchStage => 'ステージを切り替え';

  @override
  String get growthSwitchStageTitle => 'ステージを選択';

  @override
  String get growthLockAuto => '自動成長をロック';

  @override
  String get growthLockAutoDesc => 'オンにすると現在のステージを維持し、自動遷移を一時停止します';

  @override
  String get growthResetAction => 'この会話の成長をリセット';

  @override
  String get growthResetTitle => '成長進捗をリセット';

  @override
  String get growthResetConfirm => 'この会話のステージ・成長指標・マイルストーンを初期状態に戻しますか？会話履歴は削除されません。';

  @override
  String get growthMemoryCompressionOffHint => '自動成長には「メモリ圧縮」の有効化が必要です。手動でステージを切り替えることはできます。';

  @override
  String growthStageChangedBanner(String stage) {
    return 'ステージ移行 · 「$stage」に入りました';
  }

  @override
  String growthStageChangedBannerWithTitle(String title, String stage) {
    return '$title · 「$stage」に入りました';
  }

  @override
  String get growthSpoilerToggle => 'すべての成長段階と隠し設定を表示';

  @override
  String get growthStagesOverview => '成長ステージ一覧';

  @override
  String growthHiddenLoreCount(int count) {
    return 'この会話で解放待ちの隠し設定が $count 件あります';
  }

  @override
  String get growthLockedEntryTitle => '未解放の設定';

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return '解放済み $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'シミュレーション用ステージ';

  @override
  String get growthPlaythroughNote => '成長の進捗はこの会話内にのみ保存されます。新しい会話は常に初期ステージから始まります。';

  @override
  String get growthManualSwitchReason => '手動でステージを切り替え';

  @override
  String get growthLockedBadge => 'ロック中';

  @override
  String get premiumLiquidGlass => '高度な 3D リキッドガラス屈折';

  @override
  String get premiumLiquidGlassDesc => 'Windows と Linux で完全な 3D レンズ屈折シェーダーを有効にします。切り替え時や起動直後のウォームアップ時にわずかな引っかかりが生じる場合があります。';

  @override
  String get builtinWebSearch => 'Web検索と取得';

  @override
  String get builtinWebSearchDesc => 'Bing と Baidu をローカルで検索し、API キー不要で Web ページの本文を読み取ります';

  @override
  String get webSearchConfigTitle => 'Web検索と取得の設定';

  @override
  String get webSearchConfigDesc => 'DeepSeek 公式の検索・取得 API（/v1/tools/search および /v1/tools/fetch）を使用して、モデルに最新情報の検索と Markdown 本文取得を提供します。';

  @override
  String get webSearchApiKeyLabel => 'DeepSeek API Key';

  @override
  String get webSearchApiKeyPlaceholder => 'DeepSeek API Key を入力 (sk-...)';

  @override
  String get webSearchConfigured => 'DeepSeek API Key 設定済み';

  @override
  String get webSearchNotConfigured => 'DeepSeek API Key 未設定';

  @override
  String get webSearchConfigureButton => '設定';

  @override
  String get webSearchFillFromPlatform => 'DeepSeek プラットフォームから入力';

  @override
  String get webSearchTestConnection => '接続テスト';

  @override
  String get webSearchTesting => 'テスト中...';

  @override
  String webSearchTestSuccess(int count) {
    return '接続成功（$count 件の検索結果を取得）';
  }

  @override
  String get webSearchApiKeyRequired => '先に DeepSeek API Key を入力してください';

  @override
  String get studioCreateCharacterCard => '新規キャラクターカード';

  @override
  String get studioImportCharacterCard => 'キャラクターカードをインポート (.lumenflow / XML / TXT)';

  @override
  String get studioTitleNew => 'キャラクタースタジオ';

  @override
  String get studioTitleEdit => 'キャラクターカードを編集';

  @override
  String get studioDraftsButton => '下書き';

  @override
  String get studioTabCharacter => 'カード';

  @override
  String get studioTabWorldInfo => '世界書';

  @override
  String get studioTabGrowth => '成長';

  @override
  String get studioTabMeta => '画像';

  @override
  String get studioTabPreview => '書き出し';

  @override
  String get studioEmptyContentTitle => '内容が空です';

  @override
  String get studioEmptyContentMessage => 'キャラクター設定またはプロンプト本文を入力してください。';

  @override
  String get studioExportInvalidTitle => '.lumenflow を書き出せません';

  @override
  String get studioExportInvalidMessage => '有効な <system_instruction> XML キャラクターカードを作成してください。';

  @override
  String get studioExportFailedTitle => '書き出し失敗';

  @override
  String get studioUnnamedCharacter => '名称未設定のキャラクター';

  @override
  String studioDraftsTitle(Object count) {
    return 'ローカル下書き ($count)';
  }

  @override
  String get studioNewBlankCard => '新規白紙カード';

  @override
  String get studioNoDrafts => '保存された下書きはまだありません。編集内容は自動保存されます。';

  @override
  String get studioCurrentDraftSuffix => '（現在）';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return '更新 $month/$day $time';
  }

  @override
  String get studioEditModeSection => '編集モード';

  @override
  String get studioEditModeFooter => '構造化フォームは標準 <system_instruction> XML を自動生成します。生データモードでは XML / TXT を直接編集できます。';

  @override
  String get studioModeStructured => '構造化フォーム';

  @override
  String get studioModeRaw => '生 XML / TXT';

  @override
  String get studioRawSourceSection => 'プロンプトソース';

  @override
  String get studioRawSourceLabel => 'XML / TXT 本文';

  @override
  String get studioMetaCoreSection => '基本アイデンティティ (Meta)';

  @override
  String get studioRoleNameLabel => 'キャラクター名';

  @override
  String get studioRoleNamePlaceholder => '例：陸遥';

  @override
  String get studioRoleNameEnLabel => '英名・別名（任意）';

  @override
  String get studioRoleNameEnPlaceholder => '例：Lu Yao';

  @override
  String get studioIdentityLabel => '身分・立場';

  @override
  String get studioIdentityPlaceholder => '役割、職業、またはユーザーとの関係性を簡潔に記述';

  @override
  String get studioPhilosophyLabel => '核となる信条・価値観';

  @override
  String get studioPhilosophyPlaceholder => 'キャラクターの最も重要な信念、原則、内面の望み';

  @override
  String get studioAppearancePersonalitySection => '外見と性格';

  @override
  String get studioAppearanceLabel => '外見の特徴 (<appearance_traits>)';

  @override
  String get studioAppearancePlaceholder => '髪色、瞳の色、服装、佇まい、外見の細部';

  @override
  String get studioPersonalityLabel => '性格ロジック (<personality_logic>)';

  @override
  String get studioPersonalityPlaceholder => '性格の土台、ギャップ、感情のトリガーと行動動機';

  @override
  String get studioSpeechInteractionSection => '口調と対話方針';

  @override
  String get studioAddressingLabel => '呼称ルール (<addressing_protocol>)';

  @override
  String get studioAddressingPlaceholder => '一人称とユーザーの呼び方（関係変化による推移など）';

  @override
  String get studioLinguisticLabel => '話し方・文体 (<linguistic_style>)';

  @override
  String get studioLinguisticPlaceholder => '口癖、文のリズム、語彙の癖、句読点の使い方';

  @override
  String get studioBehaviorLabel => '行動・描写ルール (<behavior_narrative_rules>)';

  @override
  String get studioBehaviorPlaceholder => 'ト書きの描写スタイル、視点、シーンの進め方';

  @override
  String get studioInteractionLabel => '対話戦略 (<interaction_strategy>)';

  @override
  String get studioInteractionPlaceholder => '質問への応答、慰め方、会話の広げ方';

  @override
  String get studioAdvancedSection => '高度な心理・制約（任意）';

  @override
  String get studioAdvancedCollapse => '高度なタグを閉じる';

  @override
  String get studioAdvancedExpand => '内心の独白・感情の深み・知識境界・禁止事項を表示';

  @override
  String get studioInternalMonologueLabel => '内心の独白 (<internal_monologue>)';

  @override
  String get studioInternalMonologuePlaceholder => '任意：心理描写の表現方法';

  @override
  String get studioEmotionalDepthLabel => '感情の深み (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => '任意：感情の層や脆さの表現';

  @override
  String get studioKnowledgeFilterLabel => '知識境界 (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => '任意：キャラクターが知っていること・知らないこと';

  @override
  String get studioNegativeConstraintsLabel => '禁止事項 (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => '任意：キャラ崩壊の禁止、ユーザー発言の代弁禁止など';

  @override
  String get studioExampleSection => '会話例';

  @override
  String get studioExampleLabel => '会話例 (<example_dialogue>)';

  @override
  String get studioExamplePlaceholder => '口調を安定させるための典型的な会話例を 1〜3 組記述';

  @override
  String get studioMetaProfileSection => 'カード情報';

  @override
  String get studioVisualAssetsSection => 'アバターと立ち絵';

  @override
  String get studioVisualAssetsFooter => 'PNG / JPG / WebP 対応。サイズと容量は自動最適化されます（アバター 1:1、立ち絵は縦長透過 PNG 推奨）。';

  @override
  String get studioAvatarTitle => 'アバター';

  @override
  String get studioIllustrationTitle => '立ち絵';

  @override
  String get studioAssetSet => '設定済み';

  @override
  String get studioAssetUnset => '未設定';

  @override
  String get studioPickImage => '画像を選択';

  @override
  String get studioReplaceImage => '変更';

  @override
  String get studioWorldInfoSwitchSection => '世界書 (World Info)';

  @override
  String get studioWorldInfoSwitchFooter => '有効にすると world_info.json が同梱され、キーワードに応じて設定が動的に挿入されます。';

  @override
  String get studioWorldInfoEnable => '世界書を有効にする';

  @override
  String get studioWorldInfoGlobalSection => '共通背景と予算';

  @override
  String get studioWorldInfoBgLabel => '世界背景（常時挿入）';

  @override
  String get studioWorldInfoBgPlaceholder => '世界観のトーン、時代背景、基本ルールなど';

  @override
  String get studioWorldInfoScanDepth => '走査深度';

  @override
  String get studioWorldInfoBudget => 'Token 上限';

  @override
  String get studioWorldInfoMinAct => '最小発動';

  @override
  String get studioWorldInfoRecDepth => '再帰深度';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return '世界書エントリ ($count)';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'タイトル・キーワード・本文を検索…';

  @override
  String get studioWorldInfoAddEntry => '新規エントリ';

  @override
  String get studioWorldInfoEmptyEntries => 'エントリがありません。「新規エントリ」から作成してください。';

  @override
  String get studioWorldInfoNoMatch => '一致するエントリがありません。';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return 'キーワード: $keys · 優先度 $priority';
  }

  @override
  String get studioWorldInfoTestSection => '発動テスト';

  @override
  String get studioWorldInfoTestPlaceholder => '模擬会話テキストを入力してヒットするエントリを確認…';

  @override
  String get studioWorldInfoTestRun => 'テスト実行';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return '$count 件ヒット · 約 $tokens tokens';
  }

  @override
  String get studioWiEntryNewTitle => '新規世界書エントリ';

  @override
  String get studioWiEntryEditTitle => '世界書エントリを編集';

  @override
  String get studioWiEntryInvalidTitle => '保存できません';

  @override
  String get studioWiEntryInvalidMessage => 'トリガーキーワードを 1 つ以上と本文を入力してください。';

  @override
  String get studioWiEntryTriggerSection => 'トリガーと本文';

  @override
  String get studioWiEntryEnable => '有効';

  @override
  String get studioWiEntryTitleLabel => 'タイトル';

  @override
  String get studioWiEntryTitlePlaceholder => '例：星港法規';

  @override
  String get studioWiEntryKeysLabel => '主キーワード（カンマまたは改行区切り）';

  @override
  String get studioWiEntryKeysPlaceholder => '星港, 港務局, 通行証';

  @override
  String get studioWiEntrySecKeysLabel => '副キーワード（任意・主キーワードと同時一致が必要）';

  @override
  String get studioWiEntrySecKeysPlaceholder => '空欄の場合は主キーワードのみで発動';

  @override
  String get studioWiEntryContentLabel => '内容';

  @override
  String get studioWiEntryContentPlaceholder => 'キーワード一致時にモデルへ渡す設定文';

  @override
  String get studioWiEntryMatchSection => '一致条件と挿入位置';

  @override
  String get studioWiEntryCategory => 'カテゴリ';

  @override
  String get studioWiEntryMatchMode => '一致モード';

  @override
  String get studioWiMatchSubstring => '部分一致';

  @override
  String get studioWiMatchWord => '単語一致';

  @override
  String get studioWiMatchRegex => '正規表現';

  @override
  String get studioWiEntryPosition => '挿入位置';

  @override
  String get studioWiPosBeforePreset => 'カード前';

  @override
  String get studioWiPosAfterPreset => 'カード後';

  @override
  String get studioWiPosAtDepth => '深度指定';

  @override
  String get studioWiEntryCaseSensitive => '大文字・小文字を区別';

  @override
  String get studioWiEntryRecursive => '再帰トリガーを許可';

  @override
  String get studioWiEntryAdvancedSection => '高度なスケジュール設定';

  @override
  String get studioWiEntryPriority => '優先度（大きいほど優先）';

  @override
  String get studioWiEntryDepth => '挿入深度（最新メッセージからの数）';

  @override
  String get studioWiEntryGroup => '排他グループ（同グループ内は最大 1 件発動）';

  @override
  String get studioWiEntryGroupPlaceholder => '任意';

  @override
  String get studioWiEntryProbability => '発動確率 (0〜100)';

  @override
  String get studioWiEntrySticky => '持続ターン数 (Sticky)';

  @override
  String get studioWiEntryCooldown => 'クールダウン (Cooldown)';

  @override
  String get studioWiCatCharacter => '人物';

  @override
  String get studioWiCatLocation => '場所';

  @override
  String get studioWiCatItem => 'アイテム';

  @override
  String get studioWiCatRule => 'ルール';

  @override
  String get studioWiCatEvent => 'イベント';

  @override
  String get studioWiCatLore => '設定';

  @override
  String get studioWiCatOther => 'その他';

  @override
  String get studioGrowthSwitchSection => '成長システム';

  @override
  String get studioGrowthSwitchFooter => '有効にすると growth.json が同梱され、会話ごとに親密度・独自指標・関係段階を追跡できます。';

  @override
  String get studioGrowthEnable => '成長システムを有効にする';

  @override
  String get studioGrowthIntimacySection => '組み込み親密度軸 (Intimacy)';

  @override
  String get studioGrowthIntimacyLabel => '表示名（空欄時は「親密度」）';

  @override
  String get studioGrowthIntimacyLabelPh => '例：信頼度・絆';

  @override
  String get studioGrowthIntimacyDesc => '判定ガイド（モデル向け）';

  @override
  String get studioGrowthIntimacyDescPh => '例：恋愛感情に限らない親しさと信頼の度合い';

  @override
  String get studioGrowthInitVal => '初期値 (0-100)';

  @override
  String get studioGrowthMaxGain => '1ターン最大+';

  @override
  String get studioGrowthMaxLoss => '1ターン最大-';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return 'カスタム指標 ($count/$max)';
  }

  @override
  String get studioGrowthAddMetric => 'カスタム指標を追加';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return '成長段階 ($count/$max)';
  }

  @override
  String get studioGrowthAddStage => '段階を追加';

  @override
  String studioGrowthMetricSummary(Object hidden, Object initial, Object max, Object min) {
    return '範囲 $min~$max · 初期 $initial$hidden';
  }

  @override
  String get studioGrowthMetricHiddenTag => ' · 非表示';

  @override
  String get studioGrowthStageInitialTag => '初期';

  @override
  String get studioGrowthStageEndingTag => 'エンディング';

  @override
  String studioGrowthStageSummary(Object avatar, Object id, Object illustration, Object transitions) {
    return 'ID: $id · 分岐 $transitions 件$avatar$illustration';
  }

  @override
  String get studioGrowthStageAvatarTag => ' · アバター';

  @override
  String get studioGrowthStageIllustrationTag => ' · 立ち絵';

  @override
  String get studioGrowthMetricNewTitle => '新規指標';

  @override
  String get studioGrowthMetricEditTitle => '指標を編集';

  @override
  String get studioGrowthMetricInvalid => 'ID は小文字英字で始まり（小文字・数字・_ のみ、intimacy 不可）、表示名を入力してください。';

  @override
  String get studioGrowthMetricDefSection => '指標の定義';

  @override
  String get studioGrowthMetricIdLabel => '識別子 ID（小文字英数字）';

  @override
  String get studioGrowthMetricNameLabel => '表示名';

  @override
  String get studioGrowthMetricNamePh => '信頼度';

  @override
  String get studioGrowthMetricDescLabel => '説明（任意）';

  @override
  String get studioGrowthMetricDescPh => 'ユーザーに対する警戒心・信頼の度合い';

  @override
  String get studioGrowthMetricMinLabel => '最小値';

  @override
  String get studioGrowthMetricMaxLabel => '最大値';

  @override
  String get studioGrowthMetricInitLabel => '初期値';

  @override
  String get studioGrowthMetricHideSwitch => 'ユーザーに数値を非表示';

  @override
  String get studioGrowthStageNewTitle => '新規成長段階';

  @override
  String get studioGrowthStageEditTitle => '成長段階を編集';

  @override
  String get studioGrowthStageInvalid => '段階 ID は小文字英字で始まり（小文字・数字・_ のみ）、段階名を入力してください。';

  @override
  String get studioGrowthStageBasicSection => '段階の基本情報';

  @override
  String get studioGrowthStageIdLabel => '段階 ID（小文字英数字）';

  @override
  String get studioGrowthStageNameLabel => '段階名';

  @override
  String get studioGrowthStageNamePh => '初対面';

  @override
  String get studioGrowthStageSummaryLabel => '概要';

  @override
  String get studioGrowthStageSummaryPh => 'この段階における関係性を説明';

  @override
  String get studioGrowthStageOverlayLabel => 'プロンプト上書き (Prompt Overlay)';

  @override
  String get studioGrowthStageOverlayPh => 'この段階にいる間、モデルに追加注入する振る舞いの指示';

  @override
  String get studioGrowthStageSetInitial => '初期段階に設定';

  @override
  String get studioGrowthStageSetEnding => 'エンディング段階に設定';

  @override
  String get studioGrowthStageAssetsSection => '段階専用画像（任意）';

  @override
  String get studioGrowthStagePickAvatar => '段階アバターを選択';

  @override
  String get studioGrowthStageChangeAvatar => '段階アバターを変更';

  @override
  String get studioGrowthStagePickIllustration => '段階立ち絵を選択';

  @override
  String get studioGrowthStageChangeIllustration => '段階立ち絵を変更';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return '遷移分岐 ($count)';
  }

  @override
  String get studioGrowthStageTransitionDefault => '数値条件';

  @override
  String get studioGrowthStageAddTransition => '遷移分岐を追加';

  @override
  String get studioGrowthDefaultTransitionTrigger => '二人の関係に重要な転機が訪れる';

  @override
  String get studioGrowthDefaultStageName => '初対面';

  @override
  String get studioGrowthDefaultStageSummary => '初めての出会いと第一印象。';

  @override
  String get studioInvalidFormatTitle => '形式エラー';

  @override
  String get studioPreviewOverviewSection => 'カード概要';

  @override
  String get studioAnonymousAuthor => '匿名';

  @override
  String get studioPreviewStatsSection => 'サイズと構成';

  @override
  String get studioPreviewStatsNotEnabled => '無効';

  @override
  String studioPreviewStatsWorldInfo(Object count, Object tokens) {
    return '$count 件（約 $tokens tokens）';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages 段階 · $metrics 指標（約 $tokens tokens）';
  }

  @override
  String get studioPreviewVisualAssets => 'ビジュアル素材';

  @override
  String get studioPreviewHasAvatar => 'アバターあり';

  @override
  String get studioPreviewNoAvatar => 'アバターなし';

  @override
  String get studioPreviewHasIllustration => '立ち絵あり';

  @override
  String get studioPreviewNoIllustration => '立ち絵なし';

  @override
  String get studioPreviewSaveSection => '保存と配布';

  @override
  String get studioPreviewSaveUpdate => '変更をライブラリに保存';

  @override
  String get studioPreviewSaveCreate => 'ライブラリに保存';

  @override
  String get studioPreviewExportArchive => '.lumenflow アーカイブとして書き出し';

  @override
  String get studioPreviewSourceSection => 'ソースプレビュー';

  @override
  String get studioPreviewSourceCollapse => 'ソースを閉じる';

  @override
  String get studioPreviewSourceExpand => '生成されたカード本文を表示';

  @override
  String get studioWorldInfoNameLabel => '世界書名';

  @override
  String get studioWorldInfoNamePlaceholder => '例：星港年代記';

  @override
  String get studioWorldInfoDescLabel => '説明（任意）';

  @override
  String get studioWorldInfoDescPlaceholder => '世界書・設定集の概要';

  @override
  String get studioWorldInfoImportJson => 'JSON 読込';

  @override
  String get studioWorldInfoExportJson => 'JSON 書出';

  @override
  String get studioWorldInfoEnableAll => 'すべて有効';

  @override
  String get studioWorldInfoDisableAll => 'すべて無効';

  @override
  String get studioWorldInfoFilterAll => 'すべて';

  @override
  String get studioWorldInfoDuplicate => '複製';

  @override
  String studioWorldInfoTestTokensDetail(Object bg, Object entry, Object total) {
    return '背景 $bg + エントリ $entry = 合計 $total tokens';
  }

  @override
  String studioWorldInfoTestSkipped(Object count, Object reasons) {
    return '$count 件スキップ（$reasons）';
  }

  @override
  String get studioWiEntryTagsLabel => 'タグ（カンマ区切り・任意）';

  @override
  String get studioWiEntryTagsPlaceholder => '重要, 勢力, 都市';

  @override
  String get studioWiEntryRegexInvalid => '正規表現の構文が無効です。';

  @override
  String get studioWiUnlockSection => '成長アンロック条件（任意）';

  @override
  String get studioWiUnlockStagesLabel => '許可段階 ID（カンマ区切り）';

  @override
  String get studioWiUnlockStagesPh => '例：stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => '最小親密度';

  @override
  String get studioWiUnlockMaxIntimacy => '最大親密度';

  @override
  String get studioWiUnlockMetricsLabel => 'カスタム指標条件（1行に1つ: trust >= 40）';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => 'アンロック前まで非表示（ネタバレ防止）';

  @override
  String studioWiUnlockConditionSyntaxError(Object lines) {
    return '条件の構文が不正です: $lines';
  }

  @override
  String get studioGrowthImportJson => 'JSON 読込';

  @override
  String get studioGrowthExportJson => 'JSON 書出';

  @override
  String get studioGrowthValidationErrorTitle => '成長設定に問題があります';

  @override
  String get studioGrowthMetricMaxGainLabel => '1ターン最大増加';

  @override
  String get studioGrowthMetricMaxLossLabel => '1ターン最大減少';

  @override
  String get studioGrowthMetricSpanError => '増減上限は 1 〜 (最大値 - 最小値) の範囲にしてください。';

  @override
  String get studioGrowthStageInitialRequired => '少なくとも 1 つの初期段階が必要です。';

  @override
  String get studioGrowthTransitionNewTitle => '新規段階遷移';

  @override
  String get studioGrowthTransitionEditTitle => '段階遷移を編集';

  @override
  String get studioGrowthTransitionIdLabel => '遷移 ID（小文字英数字）';

  @override
  String get studioGrowthTransitionTargetLabel => '遷移先の段階';

  @override
  String get studioGrowthTransitionTitleLabel => 'マイルストーン名（任意）';

  @override
  String get studioGrowthTransitionTitlePh => '例：心を開く';

  @override
  String get studioGrowthTransitionPriorityLabel => '優先度（大きいほど優先）';

  @override
  String get studioGrowthTransitionReversible => '条件未達時に戻ることを許可';

  @override
  String get studioGrowthTransitionConditionsLabel => '数値条件（1行に1つ: intimacy >= 40）';

  @override
  String get studioGrowthTransitionConditionsPh => 'intimacy >= 40';

  @override
  String get studioGrowthTransitionNarrativeLabel => '物語トリガー条件（任意）';

  @override
  String get studioGrowthTransitionNarrativePh => '例：危機の中で互いを信じる選択をする';

  @override
  String get studioGrowthTransitionBeatLabel => '遷移演出ガイド（任意）';

  @override
  String get studioGrowthTransitionBeatPh => '遷移時にモデルへ与える演出指示';

  @override
  String get studioGrowthTransitionInvalid => '有効な小文字 ID、遷移先、および数値条件または物語トリガーを 1 つ以上設定してください。';

  @override
  String get studioGrowthTransitionNoTarget => '遷移を追加するには 2 つ以上の段階が必要です。';

  @override
  String get studioRawToStructuredConfirmTitle => '構造化フォームに切り替えますか？';

  @override
  String get studioRawToStructuredConfirmMessage => '現在の本文は標準 <system_instruction> XML ではない（または構文エラーがある）ため、切り替え後は以前のフォーム内容に戻ります。続行しますか？';

  @override
  String get studioRawToStructuredConfirmAction => '切り替える';

  @override
  String get studioWiPosSystem => 'システム注入';

  @override
  String get studioCopySuffix => '（コピー）';

  @override
  String get studioWiNameLabel => 'ワールド情報名';

  @override
  String get studioWiNamePlaceholder => '例：スターポート世界観';

  @override
  String get studioWiDescLabel => '説明';

  @override
  String get studioWiDescPlaceholder => '簡単な説明';

  @override
  String get studioWiMerge => 'マージ';

  @override
  String studioWiMergeSuccess(int count) {
    return '$count 件の項目をマージしました';
  }

  @override
  String get studioWiSelectVisible => '表示中を選択';

  @override
  String get studioWiClearSelection => '選択解除';

  @override
  String get studioWiEnableSelected => '選択を有効化';

  @override
  String get studioWiDisableSelected => '選択を無効化';

  @override
  String get studioWiDeleteSelected => '選択を削除';

  @override
  String studioWiSelectedCount(int count) {
    return '$count 件選択中';
  }

  @override
  String get studioWiLimitError => 'ワールド情報の制限を超過しました（最大500項目、本文4000文字以内、キー20個以内、正規表現200文字以内、グループ名64文字以内）。';

  @override
  String get studioWiKeysRegexLabel => '主要正規表現キー（1行1件）';

  @override
  String get studioWiSecondaryRegexLabel => '補助正規表現キー（1行1件、任意）';

  @override
  String get studioWiTestHint => '1行1メッセージ、最終行が現在のメッセージです。';

  @override
  String get studioWiTestStageLabel => '模擬ステージ';

  @override
  String get studioWiTestIntimacyLabel => '模擬親密度';

  @override
  String get studioWiSkipDisabled => '無効';

  @override
  String get studioWiSkipStageLocked => 'ステージ未解放';

  @override
  String get studioWiSkipMetricLocked => '指標条件未達';

  @override
  String get studioWiSkipNoPrimaryKey => '主キー不一致';

  @override
  String get studioWiSkipMissingSecondaryKey => '補助キー不一致';

  @override
  String get studioWiSkipCooldown => 'クールダウン中';

  @override
  String get studioWiSkipProbability => '確率未発動';

  @override
  String get studioWiSkipGroup => 'グループ競合';

  @override
  String get studioWiSkipBudget => 'トークン予算超過';

  @override
  String get studioDraftDuplicate => '複製';

  @override
  String get studioDraftRename => '名前変更';

  @override
  String get studioDraftRenameHint => '下書き名を入力';

  @override
  String get studioImportFileAction => '.xml / .lumenflow を読み込む';

  @override
  String get studioDownloadXml => 'XML を保存';

  @override
  String get studioCopyXml => '本文をコピー';

  @override
  String get studioCopied => 'クリップボードにコピーしました';

  @override
  String get studioClearForm => 'フォームをクリア';

  @override
  String get studioClearFormConfirm => '現在の入力・ワールド情報・成長設定・画像をすべて消去しますか？';

  @override
  String studioValidationFailed(String error) {
    return '検証エラー：$error';
  }

  @override
  String get studioGrowthTextTooLong => '文字数上限を超えています（名前80文字、説明300文字、上書き2000文字、親密度名40文字以内）。';

  @override
  String get studioAutoSavedIndicator => '自動保存済み';

  @override
  String get studioInvalidNumberError => '有効な整数を入力してください。';

  @override
  String get tokenUsageTitle => 'トークン使用量';

  @override
  String get tokenUsageEstimatedTitle => 'トークン使用量（推定）';

  @override
  String get tokenUsageInputLabel => '入力';

  @override
  String get tokenUsageOutputLabel => '出力';

  @override
  String get tokenUsageTotalLabel => '合計';

  @override
  String tokenUsageCachedPart(String count) {
    return 'キャッシュ $count';
  }

  @override
  String tokenUsageReasoningPart(String count) {
    return '思考 $count';
  }

  @override
  String tokenUsageCompact(String input, String output, String total) {
    return '入力 $input · 出力 $output · 計 $total';
  }

  @override
  String tokenUsageEstimatedCompact(String total) {
    return '約 $total tokens';
  }

  @override
  String get conversationModelSelectorTitle => 'この会話のモデル';

  @override
  String get conversationModelBindingHint => 'この会話のみに適用され、グローバル既定は変更されません';

  @override
  String conversationModelFollowGlobal(String platform, String model) {
    return 'グローバル既定に従う（$platform · $model）';
  }

  @override
  String get conversationModelBoundBadge => '個別';

  @override
  String get lumenflowPassphraseRequired => 'このバックアップは暗号化されています。パスワードを入力してください。';

  @override
  String get lumenflowInvalidPassphrase => 'パスワードが正しくないか、バックアップファイルが破損しています。';

  @override
  String get backupPassphraseSetTitle => 'バックアップのパスワードを設定';

  @override
  String get backupPassphraseSetMessage => 'API キーやプライバシーデータを守るため、バックアップをパスワードで暗号化します。忘れると復元できないため、大切に保管してください。';

  @override
  String get backupPassphrasePlaceholder => 'パスワードを入力（6文字以上）';

  @override
  String get backupPassphraseConfirmPlaceholder => 'パスワードを再入力';

  @override
  String get backupPassphraseTooShort => 'パスワードは6文字以上で入力してください。';

  @override
  String get backupPassphraseMismatch => '入力されたパスワードが一致しません。';

  @override
  String get backupPassphraseEnterTitle => 'バックアップのパスワードを入力';

  @override
  String get backupPassphraseEnterMessage => 'このバックアップは暗号化されています。エクスポート時に設定したパスワードを入力してください。';

  @override
  String get backupPassphraseEnterPlaceholder => 'パスワードを入力';

  @override
  String get backupPassphraseEmpty => 'パスワードを入力してください。';

  @override
  String get backupPassphraseUnlock => 'ロック解除して続行';

  @override
  String get backupPassphraseEncryptAndExport => '暗号化してエクスポート';

  @override
  String get skillsSectionTitle => 'AI スキル';

  @override
  String get skillsSectionFooter => 'SKILL.md または ZIP スキルパッケージをインポートすると、会話内容に応じて AI が自動でスキルと参考資料を読み込みます。';

  @override
  String get skillsEmptyTitle => 'インポート済みのスキルはありません';

  @override
  String get skillsEmptyDesc => '単体の SKILL.md ファイル、または SKILL.md と参考資料を含む ZIP パッケージに対応しています。';

  @override
  String get skillsImportAction => 'スキルをインポート（SKILL.md / ZIP）';

  @override
  String skillsImportSuccess(String name) {
    return 'スキル「$name」をインポートしました';
  }

  @override
  String get skillsImportFailed => 'スキルのインポートに失敗しました';

  @override
  String get skillsImportInvalidFormat => '有効なスキルファイルではありません。SKILL.md または SKILL.md を含む ZIP ファイルを指定してください。';

  @override
  String get skillsImportMissingSkillFile => 'ZIP パッケージ内に SKILL.md が見つかりませんでした。';

  @override
  String get skillsImportAmbiguousSkillFile => 'ZIP 内に複数の SKILL.md が含まれています。1 つの ZIP につき 1 スキルにしてください。';

  @override
  String get skillsImportTooLarge => 'スキルファイルが 10 MB の上限を超えています。';

  @override
  String get skillsImportUnsafePath => '安全でないファイルパスが含まれているため、インポートを拒否しました。';

  @override
  String get skillsOverwriteTitle => 'スキルは既に存在します';

  @override
  String skillsOverwriteConfirm(String name) {
    return '同名のスキル「$name」が既に存在します。新しいファイルで上書き更新しますか？';
  }

  @override
  String get skillsOverwriteAction => '上書き更新';

  @override
  String get skillsDeleteTitle => 'スキルを削除';

  @override
  String skillsDeleteConfirm(String name) {
    return 'スキル「$name」と付属の参考資料を削除しますか？';
  }

  @override
  String skillsResourceCount(int count) {
    return '参考資料 $count 件';
  }

  @override
  String get skillsDetailResources => '付属の参考資料';

  @override
  String get skillsDetailInstructions => 'スキル手順';

  @override
  String get accentColor => 'アクセントカラー';

  @override
  String get accentColorDesc => 'アプリのメインカラーを選択（即時反映）';

  @override
  String get accentColorBlue => 'ブルー';

  @override
  String get accentColorIndigo => 'インディゴ';

  @override
  String get accentColorPurple => 'パープル';

  @override
  String get accentColorPink => 'ピンク';

  @override
  String get accentColorOrange => 'オレンジ';

  @override
  String get accentColorGreen => 'グリーン';

  @override
  String get accentColorTeal => 'ティール';

  @override
  String get accentColorGraphite => 'グラファイト';
}
