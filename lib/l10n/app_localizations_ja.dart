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
  String get appSubtitle => '専属 AI との対話';

  @override
  String get settings => '設定';

  @override
  String get about => 'アプリについて';

  @override
  String get conversations => '会話履歴';

  @override
  String get newConversation => '新しい会話';

  @override
  String get noConversations => '会話履歴がありません';

  @override
  String get searchConversations => '会話を検索';

  @override
  String get searchNoResults => '一致する会話がありません';

  @override
  String get searchMessages => 'メッセージを検索';

  @override
  String get messageSearchHint => 'この会話内を検索';

  @override
  String get messageSearchNoResults => '一致するメッセージがありません';

  @override
  String get createNewConversation => '新しい会話を開始';

  @override
  String get aiAssistant => 'AI アシスタント';

  @override
  String get startChatting => '新しい会話を開始';

  @override
  String get pleaseConfigureAPI => '会話を始めるには、先に API 設定を完了してください。';

  @override
  String get settingsButton => '設定';

  @override
  String get needConfiguration => '設定が必要です';

  @override
  String get configureAPIPrompt => '「設定」で API エンドポイントと API キーを設定してください。';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get ok => 'OK';

  @override
  String get goToSettings => '設定へ移動';

  @override
  String get clearConversation => '現在の会話をクリア';

  @override
  String get clearConversationConfirm => '現在の会話のすべてのメッセージをクリアしますか？この操作は元に戻せません。';

  @override
  String get deleteConversation => '会話を削除';

  @override
  String deleteConversationConfirm(String title) {
    return '会話「$title」を削除しますか？この操作は元に戻せません。';
  }

  @override
  String get editConversationTitle => '会話タイトルを編集';

  @override
  String get enterConversationTitle => '会話タイトルを入力';

  @override
  String get saveFailed => '保存に失敗しました';

  @override
  String get exportSettings => '設定をエクスポート';

  @override
  String get exportSuccess => 'エクスポート完了';

  @override
  String exportLocation(String location, String path) {
    return '設定を $location にエクスポートしました:\n$path';
  }

  @override
  String get exportSaved => '指定した場所に保存しました';

  @override
  String get exportFailed => 'エクスポートに失敗しました';

  @override
  String exportError(String error) {
    return '設定のエクスポートに失敗しました: $error\n\nストレージ権限と空き容量をご確認ください。';
  }

  @override
  String get importConversation => '会話をインポート';

  @override
  String get conversationImportSuccess => '会話をインポートしました。';

  @override
  String get conversationImportFailed => '会話のインポートに失敗しました';

  @override
  String get conversationImportInvalid => '無効な LumenFlow 会話ファイルです。';

  @override
  String get importSettings => '設定をインポート';

  @override
  String get importSettingsConfirm => '現在の設定が上書きされます。続行しますか？';

  @override
  String get importSuccess => 'インポート完了';

  @override
  String get settingsImported => '設定をインポートしました。';

  @override
  String get exportFullBackup => 'フルバックアップ';

  @override
  String get exportFullBackupDesc => '全会話・メモリ・グローバルメモリ・キャラクターカード・添付ファイル・プロフィール・設定（API キーを含む）を一括エクスポート';

  @override
  String get importFullBackup => 'フルバックアップから復元';

  @override
  String get importFullBackupDesc => '.lumenflow フルバックアップファイルからすべてのローカルデータを復元';

  @override
  String get importFullBackupConfirm => 'ローカルの全会話・メモリ・グローバルメモリ・カスタムキャラクターカード・添付ファイル・設定が上書きされます（API キーは OS の暗号化ストレージに保存されます）。復元を続行しますか？';

  @override
  String get fullBackupInProgress => 'フルバックアップを作成中…';

  @override
  String get fullBackupRestoring => 'フルバックアップを復元中…';

  @override
  String fullBackupRestored(int conversations, int memories) {
    return '$conversations 件の会話、$memories 件のグローバルメモリ、およびすべての添付ファイル・キャラクターカード・設定を復元しました。すべての画面に反映するため、アプリを再起動してください。';
  }

  @override
  String get importFailed => 'インポートに失敗しました';

  @override
  String importError(String error) {
    return '設定のインポートに失敗しました: $error';
  }

  @override
  String get error => 'エラー';

  @override
  String get responseInterrupted => '生成が中断されました。アプリが予期せず終了した可能性があります。';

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
  String get userProfile => 'ユーザープロフィール';

  @override
  String get apiType => 'API タイプ';

  @override
  String get apiEndpoint => 'API エンドポイント';

  @override
  String get apiEndpointPlaceholder => 'API エンドポイント URL を入力';

  @override
  String get apiKey => 'API キー';

  @override
  String get apiKeyPlaceholder => 'API キーを入力';

  @override
  String get modelSettings => 'モデル設定';

  @override
  String get model => 'モデル';

  @override
  String get modelPlaceholder => 'モデル名を入力';

  @override
  String get maxTokens => '最大トークン数';

  @override
  String get maxTokensPlaceholder => '最大トークン数を入力';

  @override
  String get maxTokensDesc => '1回の応答の最大トークン数を制限します（推奨値: 6000–10000）';

  @override
  String get systemPrompt => 'システムプロンプト';

  @override
  String get systemPromptPlaceholder => 'システムプロンプトを入力';

  @override
  String get systemPromptDesc => 'モデルの全般的な動作を定義します（例: 必ず日本語で回答してください）';

  @override
  String get temperature => '温度';

  @override
  String get temperatureDesc => '生成のランダム性を制御します（0.0–2.0）。値が低いほど一貫性が高く、高いほど創造的になります';

  @override
  String get historyConversation => '会話履歴';

  @override
  String get enableHistory => '履歴を有効化';

  @override
  String get enableHistoryDesc => '有効にすると、これまでの会話コンテキストを参照して一貫性のある応答を生成します';

  @override
  String get historyRounds => '履歴ラウンド数';

  @override
  String get historyRoundsPlaceholder => '履歴ラウンド数を入力';

  @override
  String get historyRoundsDesc => 'コンテキストに保持する履歴ラウンド数（推奨値: 20–60）。大きすぎるとコンテキスト上限を超える場合があります';

  @override
  String get memoryCompression => 'メモリ圧縮';

  @override
  String get memoryCompressionDesc => '長い会話の要点、合意事項、却下された案を自動で整理します（端末内にのみ保存）';

  @override
  String get memoryCompressing => '会話メモリを整理中…';

  @override
  String memoryCompressingProgress(int current, int total) {
    return '会話メモリを整理中（$current/$total）…';
  }

  @override
  String get memoryCompressionFailed => 'メモリの整理に失敗したため、今回は既存のメモリを使用します';

  @override
  String get viewMemory => 'メモリを表示';

  @override
  String get memoryViewerTitle => '会話メモリ';

  @override
  String get memoryViewerRoleplayTitle => 'キャラクターメモリ';

  @override
  String get memoryViewerEmptyTitle => '会話メモリはありません';

  @override
  String get memoryViewerEmptyDesc => '会話が原文のコンテキスト枠を超えると、要点、合意事項、却下された案が自動で整理されます。';

  @override
  String get memoryViewerSummary => 'コンテキスト概要';

  @override
  String get memoryViewerEmotionalState => '現在の関係と感情';

  @override
  String get memoryViewerFacts => '重要な合意と事実';

  @override
  String get memoryViewerSupersededFacts => '廃止された合意';

  @override
  String get memoryViewerRejected => '却下された案';

  @override
  String get memoryViewerReopened => '再検討中';

  @override
  String memoryViewerUpdatedAt(String time) {
    return '更新: $time';
  }

  @override
  String get memoryViewerLocalOnly => '会話メモリは端末内にのみ保存され、会話の進行に合わせて自動更新されます。';

  @override
  String get memoryViewerPendingNotes => '統合待ちのメモ';

  @override
  String get memoryKindAgreement => '合意';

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
  String get memoryViewerRoleplayNewMemories => '今回追加されたメモリ';

  @override
  String get memoryViewerRoleplayUnresolved => '未解決の事項';

  @override
  String memoryViewerRoleplayStats(int messages, int minutes) {
    return '$messages 件のメッセージ · 約 $minutes 分';
  }

  @override
  String get memoryViewerRoleplayEmptyHint => '会話が進むにつれ、気分、関係段階、現在の場面、キャラクターの状態、未解決の事項が自動で記録されます。';

  @override
  String get memoryTools => 'メモリツール';

  @override
  String get memoryToolsAuto => '自動';

  @override
  String get memoryNoteToolName => 'メモリ記録';

  @override
  String get memoryNoteToolDesc => '会話中の重要な合意、事実、感情の変化、却下された案を記録し、次回の整理時にメモリへ統合します。';

  @override
  String get memoryRecallToolName => 'メモリ検索';

  @override
  String get memoryRecallToolDesc => 'キーワードで原文ウィンドウ外の過去メッセージとメモリ履歴を検索します。';

  @override
  String get conversationTitle => '会話タイトル';

  @override
  String get autoGenerateTitle => 'タイトル自動生成';

  @override
  String get autoGenerateTitleDesc => '指定したラウンド数に達すると、会話内容に基づいてタイトルを自動生成します';

  @override
  String get generateTiming => '生成タイミング';

  @override
  String get generateTimingDesc => 'タイトル自動生成を実行するまでの会話ラウンド数';

  @override
  String get rounds => 'ラウンド';

  @override
  String get appearance => '外観';

  @override
  String get followSystem => 'システム設定に従う';

  @override
  String get followSystemDesc => 'システムの外観モードに自動で合わせます';

  @override
  String get appColor => '外観モード';

  @override
  String get lightMode => 'ライトモード';

  @override
  String get darkMode => 'ダークモード';

  @override
  String followSystemSetting(String mode) {
    return 'システムに従う（現在: $mode）';
  }

  @override
  String get selectColorMode => '外観モードを選択';

  @override
  String get commonApiEndpoints => '主な API エンドポイント';

  @override
  String get commonApiEndpointsContent => 'OpenAI: https://api.openai.com/v1\n\nDeepSeek: https://api.deepseek.com\n\nAlibaba Cloud: https://dashscope.aliyuncs.com/api/v1\n\nご利用の AI サービスプロバイダーに対応するエンドポイント URL を入力してください。';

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
  String get licenses => 'ライセンス';

  @override
  String get sponsor => 'スポンサー';

  @override
  String get sponsorDesc => '本アプリがお役に立ちましたら、コードをスキャンして継続的な開発・保守をご支援いただけますと幸いです';

  @override
  String get copyright => '© 2026 幻梦official';

  @override
  String get copyrightNotice => '本アプリは学習および研究目的でのみ提供されています';

  @override
  String get copyrightTerms => 'ご利用前に、各 AI サービスプロバイダーの利用規約を遵守していることをご確認ください';

  @override
  String get pickAvatarFailed => 'アバターの選択に失敗しました';

  @override
  String get takePhotoFailed => '写真撮影に失敗しました';

  @override
  String get selectAvatar => 'アバターを選択';

  @override
  String get selectFromGallery => 'ギャラリーから選択';

  @override
  String get takePhoto => '写真を撮る';

  @override
  String get tapToChangeAvatar => 'タップしてアバターを変更';

  @override
  String get avatarFrame => 'アバターフレーム';

  @override
  String get avatarFrameSubtitle => 'アバターフレームを選択（変更は即座に反映されます）';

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
  String get usernameHint => '会話中に AI があなたを呼ぶ際の名前';

  @override
  String get enterYourUsername => 'ユーザー名を入力';

  @override
  String get gender => '性別';

  @override
  String get genderHint => '性別を選択';

  @override
  String get male => '男性';

  @override
  String get female => '女性';

  @override
  String get aboutUserProfileContent => '• アバター: 写真または絵文字を選択でき、チャット画面に表示されます\n• ユーザー名: 会話中に AI がこの名前であなたを呼びかけます\n• プライバシー: すべてのプロフィール情報は端末内にのみ保存され、サーバーには送信されません';

  @override
  String get selectPresetRole => 'キャラクタープリセットを選択';

  @override
  String get selectPresetRoleMessage => 'キャラクタープリセットを選択し、対応するシステムプロンプトを適用します';

  @override
  String get closePresetMode => 'ロールモードを終了';

  @override
  String get continueAction => '続ける';

  @override
  String get deepThinking => '深い思考';

  @override
  String get rolePlay => 'ロールプレイ';

  @override
  String get language => '言語';

  @override
  String get interfaceLanguage => 'インターフェース言語';

  @override
  String get selectInterfaceLanguage => '表示言語を選択';

  @override
  String get reasoningDone => '思考完了';

  @override
  String get reasoningThinking => '思考中';

  @override
  String reasoningThinkingWithDuration(String duration) {
    return '思考中 $duration';
  }

  @override
  String reasoningDoneWithDuration(String duration) {
    return '思考完了 $duration';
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
  String get toolNameWebSearch => 'Web 検索';

  @override
  String get toolNameWebFetch => 'Web ページ取得';

  @override
  String get toolNameReadAttachment => '添付ファイル読込';

  @override
  String get toolNameTextCompare => 'テキスト比較';

  @override
  String get toolNameTextStats => 'テキスト統計';

  @override
  String get toolNameSaveGlobalMemory => 'グローバルメモリを保存';

  @override
  String get toolNameForgetGlobalMemory => 'グローバルメモリを削除';

  @override
  String get toolNameRecallOtherChats => '他の会話を検索';

  @override
  String get toolNameLoadSkill => 'スキル読込';

  @override
  String get toolNameReadSkillResource => 'スキル資料読込';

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
    return '選択したファイルの合計サイズ（$size）が上限（$limit）を超えています。より小さいファイルを選択してください。';
  }

  @override
  String get fileTooLargeWarning => 'ファイルサイズの確認';

  @override
  String fileTooLargeWarningMessage(String limit, String files) {
    return '以下のファイルは上限（$limit）を超えているため、正常に処理できない可能性があります:\n\n$files\n\nアップロードを続行しますか？';
  }

  @override
  String get noValidFiles => '有効なファイルがありません';

  @override
  String get noValidFilesMessage => '選択したファイルを処理できませんでした。ファイルを確認のうえ、再度お試しください。';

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
  String get unknownMimeType => '不明なタイプ';

  @override
  String get configureApiKeyFirst => '先に「設定」で API キーを設定してください';

  @override
  String get messageInputPlaceholder => 'メッセージを入力…';

  @override
  String get configureApiSettingsFirst => '先に API 設定を完了してください';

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
  String get enableGlobalMemoryDesc => '通常チャットで長期的な好みや背景を自動管理し、過去の通常チャットを必要に応じて横断検索します（ロールプレイとは自動分離）';

  @override
  String get manageGlobalMemory => 'グローバルメモリを管理';

  @override
  String globalMemoryCount(int count) {
    return '$count 件のメモリ';
  }

  @override
  String get globalMemoryTitle => 'グローバルメモリ';

  @override
  String get globalMemoryEmptyTitle => 'グローバルメモリはありません';

  @override
  String get globalMemoryEmptyDesc => '通常チャットで共有した長期的な好み、プロジェクト背景、ルールが自動で記録・重複整理されます。手動での追加や編集も可能です。';

  @override
  String get globalMemoryAdd => 'メモリを追加';

  @override
  String get globalMemoryEdit => 'メモリを編集';

  @override
  String get globalMemoryContentPlaceholder => '会話をまたいで保持したい好み、背景、プロジェクト、ルールを入力';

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
  String get globalMemoryDeduplicate => 'スマート重複整理';

  @override
  String get globalMemoryDeduplicating => '重複を整理中…';

  @override
  String globalMemoryDeduplicateDone(int updated, int deleted) {
    return '整理完了: 更新 $updated 件、重複削除 $deleted 件';
  }

  @override
  String get globalMemoryDeduplicateNoChange => '重複するグローバルメモリはありません';

  @override
  String globalMemoryDeduplicateFailed(String error) {
    return '重複整理に失敗しました: $error';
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
  String get languageNameRu => 'ロシア語';

  @override
  String get languageNameFr => 'フランス語';

  @override
  String get languageNameDe => 'ドイツ語';

  @override
  String get languageNamePt => 'ポルトガル語';

  @override
  String get languageNameAr => 'アラビア語';

  @override
  String requestTimeout(String error) {
    return 'リクエストがタイムアウトしました: サーバーの応答に時間がかかっています。ネットワーク接続を確認するか、しばらくしてから再度お試しください。詳細: $error';
  }

  @override
  String networkConnectionFailed(String error) {
    return 'ネットワーク接続に失敗しました: サーバーに接続できません。ネットワーク接続をご確認ください。詳細: $error';
  }

  @override
  String securityConnectionFailed(String error) {
    return '安全な接続に失敗しました: SSL/TLS ハンドシェイクエラーが発生しました。システム時刻またはネットワーク設定をご確認ください。詳細: $error';
  }

  @override
  String connectionError(String error) {
    return '接続エラー: ネットワークに問題が発生しました。ネットワーク設定をご確認ください。詳細: $error';
  }

  @override
  String httpProtocolError(String error) {
    return 'HTTP プロトコルエラー: リクエストを正常に処理できませんでした。しばらくしてから再度お試しください。詳細: $error';
  }

  @override
  String networkCommunicationFailed(String error) {
    return 'ネットワーク通信に失敗しました: $error';
  }

  @override
  String providerFileNotFound(String fileName) {
    return 'ファイル「$fileName」が存在しないか、削除されています';
  }

  @override
  String providerFileTooLarge(String fileName, String fileSize) {
    return 'ファイル「$fileName」（$fileSize）はサイズ上限を超えているため処理できません';
  }

  @override
  String providerFileProcessError(String fileName, String error) {
    return 'ファイル「$fileName」の処理に失敗しました: $error';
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
    return '添付ファイルの合計サイズが $limit MB の上限を超えています';
  }

  @override
  String get providerInvalidResponseFormat => 'API から無効な応答形式が返されました';

  @override
  String providerApiError(String message, int statusCode) {
    return 'API エラー: $message（ステータスコード: $statusCode）';
  }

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
  String get platformAndModel => 'プラットフォームとモデル';

  @override
  String get addPlatform => 'プラットフォームを追加';

  @override
  String get platformNamePlaceholder => 'プラットフォーム名';

  @override
  String get endpointPlaceholder => 'API エンドポイント URL';

  @override
  String get current => '現在';

  @override
  String get refreshModels => 'モデルを更新';

  @override
  String get noModelsAvailable => '利用可能なモデルがありません';

  @override
  String get noModelSelected => 'モデルが選択されていません';

  @override
  String get modelsRefreshed => 'モデル一覧を更新しました';

  @override
  String refreshModelsError(String error) {
    return 'モデル一覧の更新に失敗しました: $error';
  }

  @override
  String get deletePlatform => 'プラットフォームを削除';

  @override
  String deletePlatformConfirm(String name) {
    return 'プラットフォーム「$name」を削除しますか？';
  }

  @override
  String get add => '追加';

  @override
  String get exportConversation => '会話をエクスポート';

  @override
  String get exportFormat => 'エクスポート形式';

  @override
  String get exportFormatTxt => 'プレーンテキスト (.txt)';

  @override
  String get exportFormatJson => 'JSON (.json)';

  @override
  String get exportFormatLumenflow => 'LumenFlow (.lumenflow)';

  @override
  String get exportFormatPdf => 'PDF (.pdf)';

  @override
  String get exportConversationSuccess => '会話をエクスポートしました';

  @override
  String get exportConversationFailed => '会話のエクスポートに失敗しました';

  @override
  String exportConversationError(String error) {
    return '会話のエクスポートに失敗しました: $error';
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
  String get exportReasoningProcess => '[思考プロセス]';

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
  String get enableNotificationDesc => 'AI の応答生成が完了したときにシステム通知を送信します';

  @override
  String get dataManagement => 'データ管理';

  @override
  String get liveUpdateAIResponse => '応答';

  @override
  String get enableLiveUpdate => 'ライブアップデート';

  @override
  String get enableLiveUpdateDesc => 'AI の応答生成中に Android 16+ のライブアップデート通知を表示します';

  @override
  String get liveUpdateThinking => '思考中…';

  @override
  String get liveUpdateThinkingShort => '思考中';

  @override
  String liveUpdateCompletedTitle(String title) {
    return '$title: 完了';
  }

  @override
  String get liveUpdateCompleted => '応答が完了しました';

  @override
  String get liveUpdateCompletedShort => '完了';

  @override
  String get liveUpdatePermissionTitle => 'ライブアップデート権限が必要です';

  @override
  String get liveUpdatePermissionDesc => 'ライブアップデート通知が許可されていません。タップしてシステム設定を開きます';

  @override
  String get languageChanged => '言語を変更しました';

  @override
  String get restartAppToApplyLanguage => '言語の変更を反映するには、アプリを再起動してください';

  @override
  String get copyMessage => 'メッセージをコピー';

  @override
  String get copySuccess => 'クリップボードにコピーしました';

  @override
  String copyError(String error) {
    return 'コピーエラー: $error';
  }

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
  String get aiResponseDisclaimer => 'AI によって生成された内容は参考情報です。重要な情報は必ずご確認ください';

  @override
  String get credits => 'クレジット';

  @override
  String get creditsMainDeveloper => 'メイン開発者';

  @override
  String get creditsAppImprovementSuggestions => 'プロダクト改善提案';

  @override
  String get creditsAppImprovementAndCode => '機能改善およびコード貢献';

  @override
  String get creditsBugTestingAndCode => 'QA テストおよびコード貢献';

  @override
  String get creditsDescription => '本プロジェクトをご支援いただいた以下の貢献者の皆さまに心より感謝申し上げます:';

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
  String get editMessageDialogTitle => 'メッセージを編集';

  @override
  String get regenerateConfirm => 'この応答を再生成しますか？';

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
  String get presetIssuesTitle => 'プリセットの読み込み問題';

  @override
  String presetIssuesCount(int count) {
    return '$count 件の問題（タップして表示）';
  }

  @override
  String presetIssueBuiltInMetaMissing(String locales) {
    return '組み込みプリセットファイルが見つかりません（試行: $locales）';
  }

  @override
  String presetIssueUserJsonCorrupt(String backup) {
    return 'ユーザープリセット設定ファイルが破損しているため、$backup にバックアップしました';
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
    return 'ユーザープリセット設定ファイルが破損しており、自動バックアップにも失敗しました: $detail';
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
  String get importXmlHint => '右上の「+」ボタンをタップしてプリセットファイルをインポート';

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
  String get presetImportErrorTitle => 'キャラクターカードのインポートに失敗しました';

  @override
  String get presetImportErrorEmpty => 'ファイルの内容が空です。';

  @override
  String get presetImportErrorTooLarge => 'ファイルが 200 KB の上限を超えています。';

  @override
  String get presetImportErrorInvalidUtf8 => '有効な UTF-8 エンコードのテキストファイルではありません。';

  @override
  String get presetImportErrorInvalidXml => 'XML の形式が正しくありません。';

  @override
  String get presetImportErrorInvalidRoot => 'ルート要素は <system_instruction> である必要があります。';

  @override
  String get presetImportWarningNameMissing => '<role_name> タグが見つかりません。ファイル名をキャラクター名として使用します。';

  @override
  String get presetImportDuplicateTitle => 'キャラクターカードは既に存在します';

  @override
  String presetImportDuplicateMessage(String name) {
    return '「$name」は既に存在します。インポートを続行しますか？';
  }

  @override
  String get presetImportAnyway => 'インポートを続行';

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
  String get presetDuplicate => 'マイプリセットに複製';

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
  String get includePresetCardHint => 'カスタムまたは私的な設定を含む場合があります（JSON / LumenFlow 形式のみ有効）';

  @override
  String get importPresetSnapshotTitle => 'キャラクターカードをインポート';

  @override
  String importPresetSnapshotMessage(String name) {
    return 'キャラクターカード「$name」をインポートしますか？';
  }

  @override
  String presetTokenEstimate(int count) {
    return '約 $count トークン';
  }

  @override
  String get presetTokenWarning => '4,000 トークン超: 毎ターン送信されるため、コンテキスト消費が増加する可能性があります。';

  @override
  String get presetTokenStrongWarning => '8,000 トークン超: トークン消費と応答遅延を抑えるため、設定の簡略化を推奨します。';

  @override
  String get deletePresetDialogTitle => 'プリセットの削除';

  @override
  String deletePresetConfirm(String presetName) {
    return 'プリセット「$presetName」を削除しますか？';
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
  String loadPresetsFailed(String error) {
    return 'プリセットの読み込みに失敗しました: $error';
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
  String get selectBackgroundImageDesc => 'チャット画面の背景画像をカスタマイズ';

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
  String get clearBackgroundImageConfirm => '背景画像をクリアしますか？';

  @override
  String get birthday => '誕生日';

  @override
  String get birthdayHint => '誕生日を選択';

  @override
  String get selectBirthday => '誕生日を選択';

  @override
  String get toolManagement => 'ツール管理';

  @override
  String get promptTools => 'ツール';

  @override
  String get addTimeToPrompt => '時間';

  @override
  String get addTimeToPromptDesc => '現在の日時情報を取得';

  @override
  String get builtinCalculator => '電卓';

  @override
  String get builtinCalculatorDesc => '数学・算術計算を実行';

  @override
  String get builtinTextTools => 'テキストツール';

  @override
  String get builtinTextToolsDesc => 'テキストの差分比較と文字数集計を実行';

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
  String get builtinUserProfileDesc => '必要に応じて、ユーザー名・性別・誕生日をモデルが参照することを許可します';

  @override
  String get builtinUnitConvert => '単位変換';

  @override
  String get builtinUnitConvertDesc => '長さ・質量・温度などの一般的な単位を変換';

  @override
  String get builtinCurrencyConvert => '通貨・為替換算';

  @override
  String get builtinCurrencyConvertDesc => '銀聯・Visa・Mastercard の日次参考レートで通貨を比較・換算';

  @override
  String get worldInfo => 'ワールド情報';

  @override
  String get worldInfoBackground => '世界背景';

  @override
  String get worldInfoInjectionNotice => '以下はワールド情報の背景資料であり、ユーザーの発言ではありません。自然に使い、逐語的に繰り返さないでください。';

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
  String get worldInfoUnmatched => '未発動の項目';

  @override
  String worldInfoTokens(int background, int entry, int total) {
    return '背景 $background · 項目 $entry · 合計 $total トークン';
  }

  @override
  String get worldInfoNoMatches => '一致する項目はありません';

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
  String get presetDetailNoWorldInfo => 'このキャラクターカードにはワールド情報が設定されていません。';

  @override
  String get presetDetailNoIllustration => '立ち絵なし';

  @override
  String presetDetailWorldInfoStats(int entries, int scanDepth, int budget) {
    return '項目 $entries · スキャン深度 $scanDepth · 予算 $budget トークン';
  }

  @override
  String get providersAndModels => 'プロバイダーとモデル';

  @override
  String get conversationAndMemory => '会話とメモリ';

  @override
  String get appearanceAndLanguage => '外観と言語';

  @override
  String get notificationsDataAbout => 'システムとデータ';

  @override
  String get characters => 'キャラクター';

  @override
  String get mcpServers => 'MCP サーバー';

  @override
  String get addMcpServer => 'MCP サーバーを追加';

  @override
  String get deleteMcpServer => 'MCP サーバーを削除';

  @override
  String get mcpServerName => 'サーバー名';

  @override
  String get mcpServerUrl => 'サーバー URL';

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
  String get mcpPlatformUnsupported => '現在のプラットフォームはツール呼び出しに対応していません。対応するプロバイダーに切り替えてください。';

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
  String get growthEndingBadge => 'エンディング';

  @override
  String get growthCustomNickname => '特別な呼び名';

  @override
  String get growthMetricsSection => '成長パラメータ';

  @override
  String get growthMilestonesSection => '成長マイルストーン';

  @override
  String get growthMilestonesEmpty => 'マイルストーンはまだ達成されていません。会話の進行に応じて自動で記録されます。';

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
  String get growthResetConfirm => 'この会話のステージ・成長指標・マイルストーンを初期状態にリセットしますか？会話メッセージは保持されます。';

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
  String get growthSpoilerToggle => 'すべての成長ステージと隠し設定を表示';

  @override
  String get growthStagesOverview => '成長ステージ一覧';

  @override
  String growthHiddenLoreCount(int count) {
    return 'この会話で解放待ちの隠し設定が $count 件あります';
  }

  @override
  String growthUnlockedProgress(int unlocked, int total) {
    return '解放済み $unlocked / $total';
  }

  @override
  String get growthSimulatorStage => 'シミュレーション用ステージ';

  @override
  String get growthPlaythroughNote => '成長の進捗はこの会話ごとに保存されます。新しい会話は初期ステージから開始されます。';

  @override
  String get growthManualSwitchReason => '手動でステージを切り替え';

  @override
  String get growthLockedBadge => 'ロック中';

  @override
  String get builtinWebSearch => 'Web 検索と取得';

  @override
  String get builtinWebSearchDesc => '設定済みの検索エンジンでウェブを検索し、本文を抽出します';

  @override
  String get studioCreateCharacterCard => '新規キャラクターカード';

  @override
  String get studioImportCharacterCard => 'キャラクターカードをインポート（.lumenflow / XML / TXT）';

  @override
  String get studioTitleNew => 'キャラクタースタジオ';

  @override
  String get studioTitleEdit => 'キャラクターカードを編集';

  @override
  String get studioDraftsButton => '下書き';

  @override
  String get studioTabCharacter => 'カード';

  @override
  String get studioTabWorldInfo => 'ワールド';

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
    return 'ローカル下書き（$count）';
  }

  @override
  String get studioNewBlankCard => '新規白紙カード';

  @override
  String get studioNoDrafts => '下書きはありません。編集内容は自動で保存されます。';

  @override
  String get studioCurrentDraftSuffix => '（現在）';

  @override
  String studioDraftUpdatedAt(Object day, Object month, Object time) {
    return '更新 $month/$day $time';
  }

  @override
  String get studioEditModeSection => '編集モード';

  @override
  String get studioEditModeFooter => '構造化フォームは標準の <system_instruction> XML を自動生成します。生データモードでは XML / TXT ソースを直接編集できます。';

  @override
  String get studioModeStructured => '構造化フォーム';

  @override
  String get studioModeRaw => '生 XML / TXT';

  @override
  String get studioRawSourceSection => 'プロンプトソース';

  @override
  String get studioRawSourceLabel => 'XML / TXT 本文';

  @override
  String get studioMetaCoreSection => '基本アイデンティティ（Meta）';

  @override
  String get studioRoleNameLabel => 'キャラクター名';

  @override
  String get studioRoleNamePlaceholder => '例: 陸遥';

  @override
  String get studioRoleNameEnLabel => '英名・別名（任意）';

  @override
  String get studioRoleNameEnPlaceholder => '例: Lu Yao';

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
  String get studioInternalMonologuePlaceholder => '任意: 心理描写の表現方法';

  @override
  String get studioEmotionalDepthLabel => '感情の深み (<emotional_depth>)';

  @override
  String get studioEmotionalDepthPlaceholder => '任意: 感情の層や脆さの表現';

  @override
  String get studioKnowledgeFilterLabel => '知識境界 (<knowledge_filter>)';

  @override
  String get studioKnowledgeFilterPlaceholder => '任意: キャラクターが知っていること・知らないこと';

  @override
  String get studioNegativeConstraintsLabel => '禁止事項 (<negative_constraints>)';

  @override
  String get studioNegativeConstraintsPlaceholder => '任意: キャラ崩壊の禁止、ユーザー発言の代弁禁止など';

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
  String get studioVisualAssetsFooter => 'PNG / JPG / WebP に対応し、サイズと容量は自動で最適化されます（アバターは 1:1、立ち絵は縦長の透過 PNG を推奨）。';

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
  String get studioWorldInfoSwitchSection => 'ワールド情報';

  @override
  String get studioWorldInfoSwitchFooter => '有効にすると world_info.json が同梱され、キーワードに応じて設定が動的に挿入されます。';

  @override
  String get studioWorldInfoEnable => 'ワールド情報を有効にする';

  @override
  String get studioWorldInfoGlobalSection => '共通背景と予算';

  @override
  String get studioWorldInfoBgLabel => '世界背景（常時挿入）';

  @override
  String get studioWorldInfoBgPlaceholder => '世界観のトーン、時代背景、基本ルールなど';

  @override
  String get studioWorldInfoScanDepth => 'スキャン深度';

  @override
  String get studioWorldInfoBudget => 'トークン上限';

  @override
  String get studioWorldInfoMinAct => '最小発動';

  @override
  String get studioWorldInfoRecDepth => '再帰深度';

  @override
  String studioWorldInfoEntriesSection(Object count) {
    return 'ワールド情報の項目（$count）';
  }

  @override
  String get studioWorldInfoSearchPlaceholder => 'タイトル・キーワード・本文を検索…';

  @override
  String get studioWorldInfoAddEntry => '項目を追加';

  @override
  String get studioWorldInfoEmptyEntries => 'ワールド情報の項目がありません。「項目を追加」から作成してください。';

  @override
  String get studioWorldInfoNoMatch => '一致する項目がありません。';

  @override
  String studioWorldInfoEntrySummary(Object keys, Object priority) {
    return 'キーワード: $keys · 優先度 $priority';
  }

  @override
  String get studioWorldInfoTestSection => '発動テスト';

  @override
  String get studioWorldInfoTestPlaceholder => 'テスト用の会話テキストを入力して一致する項目を確認…';

  @override
  String get studioWorldInfoTestRun => 'テスト実行';

  @override
  String studioWorldInfoTestResult(Object count, Object tokens) {
    return '$count 件一致 · 約 $tokens トークン';
  }

  @override
  String get studioWiEntryNewTitle => '新規ワールド情報項目';

  @override
  String get studioWiEntryEditTitle => 'ワールド情報項目を編集';

  @override
  String get studioWiEntryInvalidTitle => '保存できません';

  @override
  String get studioWiEntryInvalidMessage => 'トリガーキーワードを 1 つ以上設定し、本文を入力してください。';

  @override
  String get studioWiEntryTriggerSection => 'トリガーと本文';

  @override
  String get studioWiEntryEnable => '有効';

  @override
  String get studioWiEntryTitleLabel => 'タイトル';

  @override
  String get studioWiEntryTitlePlaceholder => '例: 星港法規';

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
  String get studioWiEntryProbability => '発動確率（0〜100）';

  @override
  String get studioWiEntrySticky => '持続ターン数（Sticky）';

  @override
  String get studioWiEntryCooldown => 'クールダウン（Cooldown）';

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
  String get studioGrowthSwitchFooter => '有効にすると growth.json が同梱され、会話ごとに親密度・カスタム指標・関係ステージを追跡できます。';

  @override
  String get studioGrowthEnable => '成長システムを有効にする';

  @override
  String get studioGrowthIntimacySection => '組み込み親密度軸（Intimacy）';

  @override
  String get studioGrowthIntimacyLabel => '表示名（空欄時は「親密度」）';

  @override
  String get studioGrowthIntimacyLabelPh => '例: 信頼度・絆';

  @override
  String get studioGrowthIntimacyDesc => '判定ガイド（モデル参照用）';

  @override
  String get studioGrowthIntimacyDescPh => '例: 恋愛感情に限らない親しさと信頼の度合い';

  @override
  String get studioGrowthInitVal => '初期値 (0-100)';

  @override
  String get studioGrowthMaxGain => '1ターン最大+';

  @override
  String get studioGrowthMaxLoss => '1ターン最大-';

  @override
  String studioGrowthMetricsSection(Object count, Object max) {
    return 'カスタム指標（$count/$max）';
  }

  @override
  String get studioGrowthAddMetric => 'カスタム指標を追加';

  @override
  String studioGrowthStagesSection(Object count, Object max) {
    return '成長ステージ（$count/$max）';
  }

  @override
  String get studioGrowthAddStage => 'ステージを追加';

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
  String get studioGrowthMetricInvalid => 'ID は小文字英字で始め（小文字・数字・_ のみ、intimacy は不可）、表示名を入力してください。';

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
  String get studioGrowthStageNewTitle => '新規成長ステージ';

  @override
  String get studioGrowthStageEditTitle => '成長ステージを編集';

  @override
  String get studioGrowthStageInvalid => 'ステージ ID は小文字英字で始め（小文字・数字・_ のみ）、ステージ名を入力してください。';

  @override
  String get studioGrowthStageBasicSection => 'ステージの基本情報';

  @override
  String get studioGrowthStageIdLabel => 'ステージ ID（小文字英数字）';

  @override
  String get studioGrowthStageNameLabel => 'ステージ名';

  @override
  String get studioGrowthStageNamePh => '初対面';

  @override
  String get studioGrowthStageSummaryLabel => '概要';

  @override
  String get studioGrowthStageSummaryPh => 'このステージにおける関係性を説明';

  @override
  String get studioGrowthStageOverlayLabel => 'プロンプト上書き（Prompt Overlay）';

  @override
  String get studioGrowthStageOverlayPh => 'このステージにいる間、モデルに追加注入する振る舞いの指示';

  @override
  String get studioGrowthStageSetInitial => '初期ステージに設定';

  @override
  String get studioGrowthStageSetEnding => 'エンディングステージに設定';

  @override
  String get studioGrowthStageAssetsSection => 'ステージ専用画像（任意）';

  @override
  String get studioGrowthStagePickAvatar => 'ステージアバターを選択';

  @override
  String get studioGrowthStageChangeAvatar => 'ステージアバターを変更';

  @override
  String get studioGrowthStagePickIllustration => 'ステージ立ち絵を選択';

  @override
  String get studioGrowthStageChangeIllustration => 'ステージ立ち絵を変更';

  @override
  String studioGrowthStageTransitionsSection(Object count) {
    return '遷移分岐（$count）';
  }

  @override
  String get studioGrowthStageTransitionDefault => '数値条件';

  @override
  String get studioGrowthStageAddTransition => '遷移分岐を追加';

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
    return '$count 件（約 $tokens トークン）';
  }

  @override
  String studioPreviewStatsGrowth(Object metrics, Object stages, Object tokens) {
    return '$stages ステージ · $metrics 指標（約 $tokens トークン）';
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
  String get studioWorldInfoNameLabel => 'ワールド情報名';

  @override
  String get studioWorldInfoNamePlaceholder => '例: 星港年代記';

  @override
  String get studioWorldInfoDescLabel => '説明（任意）';

  @override
  String get studioWorldInfoDescPlaceholder => 'ワールド情報・設定集の概要';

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
    return '背景 $bg + 項目 $entry = 合計 $total トークン';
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
  String get studioWiUnlockStagesLabel => '許可ステージ ID（カンマ区切り）';

  @override
  String get studioWiUnlockStagesPh => '例: stage_2, stage_3';

  @override
  String get studioWiUnlockMinIntimacy => '最小親密度';

  @override
  String get studioWiUnlockMaxIntimacy => '最大親密度';

  @override
  String get studioWiUnlockMetricsLabel => 'カスタム指標条件（1行に1つ: trust >= 40）';

  @override
  String get studioWiUnlockMetricsPh => 'trust >= 40';

  @override
  String get studioWiUnlockHidden => '解放前までユーザーに非表示（ネタバレ防止）';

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
  String get studioGrowthStageInitialRequired => '少なくとも 1 つの初期ステージが必要です。';

  @override
  String get studioGrowthTransitionNewTitle => '新規ステージ遷移';

  @override
  String get studioGrowthTransitionEditTitle => 'ステージ遷移を編集';

  @override
  String get studioGrowthTransitionIdLabel => '遷移 ID（小文字英数字）';

  @override
  String get studioGrowthTransitionTargetLabel => '遷移先ステージ';

  @override
  String get studioGrowthTransitionTitleLabel => 'マイルストーン名（任意）';

  @override
  String get studioGrowthTransitionTitlePh => '例: 心を開く';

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
  String get studioGrowthTransitionNarrativePh => '例: 危機の中で互いを信じる選択をする';

  @override
  String get studioGrowthTransitionBeatLabel => '遷移演出ガイド（任意）';

  @override
  String get studioGrowthTransitionBeatPh => 'ステージ遷移時にモデルが参照する演出ガイド';

  @override
  String get studioGrowthTransitionInvalid => '有効な小文字 ID、遷移先、および数値条件または物語トリガーを 1 つ以上設定してください。';

  @override
  String get studioGrowthTransitionNoTarget => '遷移を追加するには 2 つ以上のステージが必要です。';

  @override
  String get studioRawToStructuredConfirmTitle => '構造化フォームに切り替えますか？';

  @override
  String get studioRawToStructuredConfirmMessage => '現在のソースは標準の <system_instruction> XML 形式に適合していないか、構文エラーがあります。構造化フォームに切り替えると以前のフォーム内容に戻り、現在のソースが上書きされます。続行しますか？';

  @override
  String get studioRawToStructuredConfirmAction => '切り替える';

  @override
  String get studioWiPosSystem => 'システム注入';

  @override
  String get studioCopySuffix => '（コピー）';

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
  String get studioWiKeysRegexLabel => '主正規表現キー（1行に1件）';

  @override
  String get studioWiSecondaryRegexLabel => '副正規表現キー（1行に1件・任意）';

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
  String get studioWiSkipMissingSecondaryKey => '副キー不一致';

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
  String get studioClearFormConfirm => '現在の入力内容・ワールド情報・成長設定・画像をすべて消去しますか？この操作は元に戻せません。';

  @override
  String studioValidationFailed(String error) {
    return '検証エラー: $error';
  }

  @override
  String get studioGrowthTextTooLong => '文字数上限を超えています（名前80文字、説明300文字、上書き2000文字、親密度名40文字以内）。';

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
    return '約 $total トークン';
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
  String get lumenflowPassphraseRequired => 'このバックアップは暗号化されています。パスワードを入力してください。';

  @override
  String get lumenflowInvalidPassphrase => 'パスワードが正しくないか、バックアップファイルが破損しています。';

  @override
  String get backupPassphraseSetTitle => 'バックアップのパスワードを設定';

  @override
  String get backupPassphraseSetMessage => 'API キーやプライバシーデータを保護するため、バックアップをパスワードで暗号化します。紛失すると復元できないため、大切に保管してください。';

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
  String get backupPassphraseEnterMessage => 'このバックアップは暗号化されています。続行するには暗号化パスワードを入力してください。';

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
  String get skillsImportAmbiguousSkillFile => 'ZIP 内に複数の SKILL.md が含まれています。1 つの ZIP パッケージにつき 1 スキルのみを含めてください。';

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
    return 'スキル「$name」と付属の参考資料を削除しますか？この操作は元に戻せません。';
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
  String get accentColorDesc => 'アプリのアクセントカラーを選択（変更は即座に反映されます）';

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

  @override
  String get builtinShell => 'ターミナルコマンド';

  @override
  String builtinShellDesc(String shells) {
    return 'ローカル環境でシェルコマンドを実行します（毎回実行前に確認・$shells）';
  }

  @override
  String get builtinShellUnavailable => '利用可能なシェルが検出されませんでした（Windows では PowerShell 7+ または Git Bash が必要です）';

  @override
  String get shellApprovalTitle => 'ターミナルコマンドを実行しますか？';

  @override
  String get shellApprovalShellLabel => 'シェル';

  @override
  String get shellApprovalCwdLabel => '作業ディレクトリ';

  @override
  String get shellApprovalCommandLabel => '実行するコマンド';

  @override
  String get shellApprovalWarning => 'このコマンドはお使いの端末上で実行されます。内容を確認のうえ実行してください。';

  @override
  String get shellApprovalRun => '実行';

  @override
  String get shellApprovalDeny => '拒否';

  @override
  String get toolApprovalAllowOnce => '今回のみ許可';

  @override
  String get toolApprovalAllowConversation => 'この会話で許可';

  @override
  String get mcpApprovalTitle => '外部ツールの呼び出しを許可しますか？';

  @override
  String get mcpApprovalServerLabel => 'サーバー';

  @override
  String get mcpApprovalToolLabel => 'ツール';

  @override
  String get mcpApprovalRiskDestructive => '破壊的操作';

  @override
  String get mcpApprovalRiskReadOnly => '読み取り専用';

  @override
  String get mcpApprovalRiskExternal => '外部呼び出し';

  @override
  String get mcpApprovalWarning => 'このツールは外部 MCP サーバーによって提供されています。引数を確認のうえ実行してください。';

  @override
  String get mcpApprovalDestructiveWarning => 'このツールは破壊的操作としてマークされており、データを削除・上書きする可能性があります。引数を慎重に確認してください。';

  @override
  String get phoneLinkTitle => 'スマートフォン連携';

  @override
  String get phoneLinkHostSection => 'デスクトップ接続サービス';

  @override
  String get phoneLinkLanOnlyNote => '同一 LAN（Wi-Fi）内での直接通信のみに対応し、X25519 鍵交換および AES-256-GCM によるエンドツーエンド暗号化で保護されます。';

  @override
  String get phoneLinkEnableHost => 'LAN 接続サービスを有効化';

  @override
  String get phoneLinkEnableHostDesc => '有効にすると、モバイル端末から QR コードまたはペアリングコードで現在のデスクトップへ接続できます';

  @override
  String phoneLinkHostRunning(String address) {
    return 'サービス稼働中 · $address';
  }

  @override
  String get phoneLinkPairingSection => 'デバイスペアリング';

  @override
  String get phoneLinkPairingCodeLabel => '6 桁のワンタイムペアリングコード（有効期限 5 分）';

  @override
  String get phoneLinkRefreshCode => 'ペアリングコードを再生成';

  @override
  String get phoneLinkPairedDevices => 'ペアリング済みデバイス';

  @override
  String get phoneLinkNoPairedDevices => 'ペアリング済みのデバイスはありません。モバイル端末で上の QR コードをスキャンするか、6 桁のペアリングコードを入力してペアリングしてください。';

  @override
  String get phoneLinkConnected => '接続済み';

  @override
  String get phoneLinkConnecting => '接続中…';

  @override
  String get phoneLinkDisconnected => '未接続';

  @override
  String get phoneLinkScanSection => 'QR コードペアリング';

  @override
  String get phoneLinkScanQr => 'デスクトップのペアリング QR コードをスキャン';

  @override
  String get phoneLinkScanHint => 'デスクトップの「スマートフォン連携」画面に表示されたペアリング QR コードを枠内に合わせてください';

  @override
  String get phoneLinkInvalidQr => '有効な LumenFlow ペアリング QR コードを認識できませんでした';

  @override
  String get phoneLinkManualSection => '手動ペアリング';

  @override
  String get phoneLinkHostIpPlaceholder => 'デスクトップの LAN IP アドレス（例：192.168.1.10）';

  @override
  String get phoneLinkPortPlaceholder => 'ポート番号';

  @override
  String get phoneLinkCodePlaceholder => '6 桁のペアリングコード';

  @override
  String get phoneLinkPairConnect => 'ペアリングして接続';

  @override
  String get phoneLinkConnectedHostSection => 'ペアリング済みデスクトップ';

  @override
  String get phoneLinkConnect => '接続';

  @override
  String get phoneLinkDisconnect => '接続を解除';

  @override
  String get phoneLinkUnpair => 'ペアリングを解除';

  @override
  String get phoneLinkRemoteSection => '連携とリモート実行';

  @override
  String get phoneLinkRemoteExecution => 'デスクトップで会話を実行';

  @override
  String get phoneLinkRemoteExecutionDesc => '有効にすると、モバイル端末からの会話をデスクトップで実行し、モデル設定・ターミナルコマンド・Computer Use・MCP ツールを共用します。承認が必要な操作は引き続きモバイル端末でご確認いただけます';

  @override
  String get phoneLinkSyncSection => 'LAN 全量同期';

  @override
  String get phoneLinkSyncPullTitle => 'デスクトップからこの端末へ同期';

  @override
  String get phoneLinkSyncPullDesc => 'デスクトップのすべての会話、メモリ、キャラクターカード、設定をこの端末へ同期して上書きします';

  @override
  String get phoneLinkSyncPullConfirm => 'デスクトップの完全なデータでこの端末の会話、メモリ、キャラクターカード、設定を上書きします。続行しますか？';

  @override
  String get phoneLinkSyncPushTitle => 'この端末からデスクトップへ同期';

  @override
  String get phoneLinkSyncPushDesc => 'この端末のすべての会話、メモリ、キャラクターカード、設定をデスクトップへ同期して上書きします';

  @override
  String get phoneLinkSyncPushConfirm => 'この端末の完全なデータでデスクトップの会話、メモリ、キャラクターカード、設定を上書きします。続行しますか？';

  @override
  String get phoneLinkSyncSuccess => '同期が完了しました';

  @override
  String phoneLinkSyncPushDone(int conversations, int memories) {
    return 'デスクトップへ会話 $conversations 件、グローバルメモリ $memories 件、およびすべての添付ファイル・キャラクターカード・設定を同期しました。';
  }

  @override
  String get phoneLinkSendHandoff => '現在の会話をペアリング済みデバイスへ引き継ぐ';

  @override
  String get phoneLinkHandoffSent => '現在の会話をペアリング済みデバイスへ送信しました。';

  @override
  String get phoneLinkHandoffReceivedTitle => 'デバイス間の会話引き継ぎを受信';

  @override
  String phoneLinkHandoffReceivedMessage(String device, String title) {
    return '「$device」からの会話「$title」が同期されました。今すぐ開いて会話を続行しますか？';
  }

  @override
  String get phoneLinkHandoffOpenNow => '今すぐ開く';

  @override
  String get phoneLinkAutoSync => 'デバイス間で会話をリアルタイム同期';

  @override
  String get phoneLinkAutoSyncDesc => '同一 LAN 接続中、デスクトップとモバイル端末の間で現在の会話を双方向にリアルタイム同期し、再接続時に最新履歴を自動補完します';

  @override
  String get builtinComputerUse => 'デスクトップ操作（Computer Use）';

  @override
  String builtinComputerUseDesc(String backend) {
    return '承認後にモデルが画面キャプチャおよびマウス・キーボード操作を実行します（$backend）';
  }

  @override
  String get builtinComputerUseUnavailable => '利用可能なデスクトップ操作バックエンドが検出されませんでした（Linux では xdotool および scrot または grim が必要です）';

  @override
  String get computerUseApprovalTitle => 'デスクトップ操作を許可しますか？';

  @override
  String get computerUseApprovalTargetLabel => '対象環境';

  @override
  String get computerUseApprovalActionLabel => '実行内容';

  @override
  String get computerUseApprovalControlBadge => 'デスクトップ操作';

  @override
  String get computerUseApprovalWarning => 'この操作はお使いのデスクトップで画面取得またはマウス・キーボード入力を実行します。内容をご確認のうえ許可してください。実行中はいつでも「停止」で中断できます。';

  @override
  String get computerUsePreviewTitle => 'デスクトップ画面';

  @override
  String get computerUseTakeControl => '操作を引き継ぐ';

  @override
  String get computerUseActionScreenshot => '現在のデスクトップ画面を取得';

  @override
  String get computerUseActionClick => '画面をクリック';

  @override
  String get computerUseActionDrag => '画面をドラッグ';

  @override
  String get computerUseActionMove => 'カーソルを移動';

  @override
  String get computerUseActionScroll => '画面をスクロール';

  @override
  String get computerUseActionType => 'テキストを入力';

  @override
  String get computerUseActionKey => 'キーを入力';

  @override
  String get computerUseActionHotkey => 'ショートカットを実行';

  @override
  String get computerUseActionWait => '画面の応答を待機';

  @override
  String get thinkingDisplaySection => '思考プロセス';

  @override
  String get autoExpandThinking => '思考プロセスを既定で展開';

  @override
  String get autoExpandThinkingDesc => 'オンにすると、応答内の思考プロセスとツール呼び出しが自動的に展開されます。オフの場合は折りたたまれ、必要に応じて開けます';

  @override
  String get imageGenerationSection => '画像生成';

  @override
  String get gptImageLowModeration => 'コンテンツフィルタを緩和';

  @override
  String get gptImageLowModerationDesc => 'GPT Image 系列モデルに低レベルのコンテンツフィルタを適用します（GPT Image モデルのみ有効）';

  @override
  String get builtinImageGeneration => '画像生成';

  @override
  String get builtinImageGenerationDesc => 'チャットモデルが必要に応じて画像モデルを自動呼び出しし、画像の作成や編集を行えます';

  @override
  String get imageGenerationTargetTitle => '既定の画像モデル';

  @override
  String get imageGenerationTargetAuto => '自動選択';

  @override
  String get imageGenerationModelPlaceholder => '空欄の場合は自動選択、またはモデル名を入力';

  @override
  String get webSearchSettingsTitle => 'ウェブ検索設定';

  @override
  String get webSearchDirectEnginesSection => '直接検索エンジン';

  @override
  String get webSearchApiEnginesSection => '検索 API とカスタムインスタンス';

  @override
  String get webSearchApiKeyLabel => 'API キー';

  @override
  String get webSearchApiKeyPlaceholder => 'API キーを入力';

  @override
  String get webSearchGoogleCxLabel => '検索エンジン ID';

  @override
  String get webSearchGoogleCxPlaceholder => 'カスタム検索エンジン ID を入力';

  @override
  String get webSearchSearxngUrlLabel => 'インスタンス URL';

  @override
  String get webSearchSearxngUrlPlaceholder => 'https://searx.example.com';

  @override
  String get webSearchEngineConfigured => '設定済み';

  @override
  String get webSearchEngineNeedsConfig => '要設定';

  @override
  String get webSearchAtLeastOneEngine => '利用可能な検索エンジンを少なくとも 1 つ有効にしてください。';

  @override
  String get webSearchEngineBingDesc => '世界および多言語のウェブ検索';

  @override
  String get webSearchEngineBaiduDesc => '中国語ウェブ情報に特化した検索';

  @override
  String get webSearchEngineDuckDuckGoDesc => 'プライバシー重視のグローバル検索';

  @override
  String get webSearchEngineYahooDesc => '総合的な国際ウェブ検索';

  @override
  String get webSearchEngineSogouDesc => '中国語ウェブおよびニュース検索';

  @override
  String get webSearchEngineWikipediaDesc => '百科事典および公開知識の検索';

  @override
  String get webSearchEngineGoogleCseDesc => 'Google 公式カスタム検索 API';

  @override
  String get webSearchEngineSerperDesc => 'リアルタイムの Google 検索結果 API';

  @override
  String get webSearchEngineTavilyDesc => '調査・質疑応答向け検索 API';

  @override
  String get webSearchEngineBraveDesc => '独自インデックスのプライバシー検索 API';

  @override
  String get webSearchEngineExaDesc => '技術資料・セマンティック検索向け API';

  @override
  String get webSearchEngineBochaDesc => '中国語コンテンツ向け検索 API';

  @override
  String get webSearchEngineSearxngDesc => 'セルフホストまたは指定の SearXNG インスタンスに接続';

  @override
  String get comfyUiServerUrlLabel => 'サーバー URL';

  @override
  String get comfyUiServerUrlPlaceholder => 'http://127.0.0.1:8188';

  @override
  String get comfyUiFetchModelsButton => 'モデルを取得';

  @override
  String get comfyUiFetchingModels => '取得中…';

  @override
  String comfyUiModelsLoaded(int count) {
    return '$count 件のモデルを取得しました';
  }

  @override
  String get comfyUiNoModelsFound => '接続できましたが、利用可能なモデルが見つかりませんでした';

  @override
  String get comfyUiConnectionFailed => 'ComfyUI サーバーに接続できません。アドレスと起動状態を確認してください';

  @override
  String get comfyUiWorkflowModeLabel => 'ワークフローモード';

  @override
  String get comfyUiModeStandard => '標準モード';

  @override
  String get comfyUiModeCustom => 'カスタムワークフロー';

  @override
  String get comfyUiCheckpointLabel => 'モデルファイル';

  @override
  String get comfyUiCheckpointPlaceholder => 'チェックポイント名を選択または入力';

  @override
  String get comfyUiNegativePromptLabel => 'ネガティブプロンプト（任意）';

  @override
  String get comfyUiNegativePromptPlaceholder => '画像に含めたくない要素を入力';

  @override
  String get comfyUiWidthLabel => '幅';

  @override
  String get comfyUiHeightLabel => '高さ';

  @override
  String get comfyUiStepsLabel => 'ステップ数';

  @override
  String get comfyUiCfgLabel => 'CFG スケール';

  @override
  String get comfyUiCustomWorkflowLabel => 'ワークフロー設定（API 形式 JSON）';

  @override
  String get comfyUiCustomWorkflowPlaceholder => 'ComfyUI からエクスポートした API 形式の JSON を貼り付けるか、ファイルをインポートしてください';

  @override
  String get comfyUiImportWorkflowButton => 'JSON をインポート';

  @override
  String comfyUiCustomWorkflowHint(String placeholders) {
    return 'プロンプト・シード・画像ノードを自動認識します。$placeholders で明示指定することもできます。';
  }

  @override
  String get comfyUiInvalidServerUrl => '有効な ComfyUI サーバー URL を入力してください。';

  @override
  String get comfyUiCheckpointRequired => 'モデルファイル名を選択または入力してください。';

  @override
  String get comfyUiWorkflowUiFormatError => 'UI 形式のワークフローが検出されました。ComfyUI から API 形式でエクスポートしてください。';

  @override
  String get comfyUiWorkflowInvalidJson => '有効な ComfyUI API 形式のワークフロー JSON を入力してください。';

  @override
  String get richMediaPreview => 'プレビュー';

  @override
  String get richMediaSource => 'ソース';

  @override
  String get richMediaFullscreen => '全画面';

  @override
  String get richMediaMermaidFlowchart => 'Mermaid フローチャート';

  @override
  String get richMediaMermaidSequence => 'Mermaid シーケンス図';

  @override
  String get richMediaSvgDiagram => 'SVG グラフィック';

  @override
  String get richMediaCanvasLight => '明るい背景';

  @override
  String get richMediaCanvasDark => '暗い背景';

  @override
  String get voiceSettingsTitle => 'ローカル音声';

  @override
  String get voiceRuntimeSection => 'オフラインランタイム';

  @override
  String get voiceRuntimeReady => 'オフラインランタイム準備完了';

  @override
  String voiceRuntimeVersion(String sherpa, String ort) {
    return 'sherpa-onnx $sherpa · ORT $ort';
  }

  @override
  String get voiceRuntimeOrtConfigEnabled => 'ARM64 メモリ最適化有効';

  @override
  String get voiceRuntimeProbing => 'ローカル音声ランタイムを確認中…';

  @override
  String voiceRuntimeUnavailable(String error) {
    return 'ローカル音声ランタイム利用不可：$error';
  }

  @override
  String get voiceDownloadSourceTitle => 'ダウンロードミラー';

  @override
  String get voiceDownloadSourceModelScope => '中国高速ミラー（推奨）';

  @override
  String get voiceDownloadSourceGithub => 'GitHub Releases';

  @override
  String get voiceModelsSection => 'オフライン音声モデル';

  @override
  String get voiceModelsNote => '音声認識と音声合成はすべて端末内でオフライン実行され、音声データは外部送信されません。';

  @override
  String get voiceRoleAsr => '音声認識（ASR）';

  @override
  String get voiceRoleTts => '音声合成（TTS）';

  @override
  String get voiceRoleVad => '発話区間検出（VAD）';

  @override
  String voiceModelInstalled(String size) {
    return 'インストール済み · $size';
  }

  @override
  String voiceModelNotInstalled(String size) {
    return '未インストール · 約 $size';
  }

  @override
  String get voiceModelRecommended => '推奨';

  @override
  String get voiceModelDownload => 'ダウンロード';

  @override
  String get voiceModelCancelDownload => 'キャンセル';

  @override
  String get voiceModelImportFile => 'アーカイブ導入';

  @override
  String get voiceModelImportFolder => 'フォルダ導入';

  @override
  String get voiceModelDelete => '削除';

  @override
  String get voiceModelDeleteConfirmTitle => 'モデルを削除しますか？';

  @override
  String voiceModelDeleteConfirmMessage(String name, String size) {
    return '「$name」を削除して約 $size の空き容量を確保します。後から再ダウンロードできます。';
  }

  @override
  String voiceModelPhaseDownloading(String received, String total) {
    return 'ダウンロード中 $received / $total';
  }

  @override
  String voiceModelPhaseDownloadingUnknown(String received) {
    return 'ダウンロード中 $received';
  }

  @override
  String get voiceModelPhaseExtracting => 'モデルを展開中…';

  @override
  String get voiceModelPhaseVerifying => 'モデルを検証中…';

  @override
  String voiceModelDownloadComplete(String name) {
    return 'モデル「$name」の準備が完了しました';
  }

  @override
  String get voiceModelDownloadCancelled => 'ダウンロードを中断しました（途中経過を保持）';

  @override
  String voiceModelDownloadFailed(String error) {
    return 'ダウンロードまたは導入に失敗：$error';
  }

  @override
  String get voiceTtsSection => '音声読み上げ設定';

  @override
  String get voiceTtsSpeakerLabel => '話者ボイス';

  @override
  String voiceTtsSpeakerValue(int index) {
    return 'ボイス #$index';
  }

  @override
  String get voiceTtsSpeedLabel => '読み上げ速度';

  @override
  String get voiceTtsQualityLabel => '合成ステップ数（品質）';

  @override
  String get voiceTtsQualityFast => '高速（3）';

  @override
  String get voiceTtsQualityBalanced => '標準（5）';

  @override
  String get voiceTtsQualityHigh => '高品質（10）';

  @override
  String get voiceUseVadLabel => 'Silero VAD 無音トリミング';

  @override
  String get voiceUseVadDesc => 'Silero VAD 導入時に前後の無音区間を自動カットして認識精度を高めます';

  @override
  String get voiceTestSection => '動作テスト';

  @override
  String get voiceTestTtsButton => '音声合成を試聴';

  @override
  String get voiceTestTtsStop => '試聴を停止';

  @override
  String get voiceTestTtsSampleText => 'こんにちは。LumenFlow のローカル音声合成テストです。';

  @override
  String get voiceTestAsrStart => '録音文字起こしテスト';

  @override
  String get voiceTestAsrStop => '停止して認識';

  @override
  String voiceTestAsrResult(String text) {
    return '認識結果：$text';
  }

  @override
  String get voiceTestAsrEmpty => '音声が検出されませんでした';

  @override
  String get voiceInputStartTooltip => '音声入力';

  @override
  String voiceInputRecording(String duration) {
    return '録音中 $duration';
  }

  @override
  String get voiceInputTranscribing => 'ローカルで文字起こし中…';

  @override
  String get voiceInputTapToFinish => '完了';

  @override
  String get voiceInputCancel => 'キャンセル';

  @override
  String get voiceReadAloud => '読み上げ';

  @override
  String get voiceStopReading => '読み上げ停止';

  @override
  String get voiceModelMissingTitle => '音声モデルが未インストールです';

  @override
  String voiceModelMissingMessage(String name) {
    return 'この機能には「$name」が必要です。「ローカル音声」設定からダウンロードまたは導入しますか？';
  }

  @override
  String get voiceGoToSettings => '設定を開く';

  @override
  String get voiceMicPermissionDenied => 'マイクへのアクセス権限がありません。システム設定で許可してください。';

  @override
  String get voiceTestTtsDesc => 'サンプル音声をローカル合成して現在の話者と速度を確認します';

  @override
  String get voiceTestAsrDesc => '短い音声を録音し端末内でオフライン文字起こしします';

  @override
  String get voiceTestTtsSupertonicFallbackHint => 'Supertonic 3 は中国語非対応のため英語で試聴します。中国語読み上げには Matcha ZH/EN をご利用ください。';

  @override
  String get exportNoConversationAvailable => 'エクスポート可能な会話がありません';

  @override
  String get exportBackupDataEmpty => 'バックアップデータが空のためエクスポートできません';

  @override
  String get exportSettingsDataEmpty => '設定データが空のためエクスポートできません';

  @override
  String exportUnsupportedFormat(String format) {
    return '未対応のエクスポート形式です: $format';
  }

  @override
  String get exportAttachmentNotFound => 'ファイルが見つかりません';

  @override
  String get exportImageTooLargeOmitted => '画像が大きすぎるためプレビューを省略しました';

  @override
  String get exportImageLoadFailed => '画像の読み込みに失敗しました';

  @override
  String get exportContentPreviewFailed => 'コンテンツのプレビューに失敗しました';

  @override
  String get exportDocumentFile => 'ドキュメントファイル';

  @override
  String exportTypedFile(String type) {
    return '$typeファイル';
  }

  @override
  String get exportFileReadFailed => 'ファイルの読み込みに失敗しました';

  @override
  String get apiEmptyResponseError => 'API から応答が返されませんでした';

  @override
  String get mcpDiscoveringTools => 'MCP ツールを検出中...';

  @override
  String mcpPartialConnectionFailure(String errors) {
    return '一部の MCP サーバーへの接続に失敗しました: $errors';
  }

  @override
  String get mcpNoAvailableTools => 'MCP サーバーに利用可能なツールがありません';

  @override
  String get aiResponseCompletedNotification => 'AI の応答が完了しました';

  @override
  String get webSearchEngineBaiduName => 'Baidu';

  @override
  String get webSearchEngineSogouName => 'Sogou';

  @override
  String get webSearchEngineBochaName => 'Bocha';

  @override
  String get exportData => 'データをエクスポート';

  @override
  String get exportDataDesc => '完全バックアップまたはアプリ設定をエクスポート';

  @override
  String get importData => 'データをインポート';

  @override
  String get importDataDesc => '完全バックアップから復元または設定をインポート';

  @override
  String get settingsSearchPlaceholder => '設定を検索';

  @override
  String get settingsSearchNoResults => '一致する設定が見つかりません';

  @override
  String get setAsDefaultPlatform => 'デフォルトに設定';

  @override
  String get currentDefaultPlatform => '現在のデフォルト';

  @override
  String moreBuiltinPlatforms(int count) {
    return 'その他の組み込みプロバイダー（$count）';
  }

  @override
  String get testConnection => '接続テスト';

  @override
  String get testingConnection => '接続をテスト中...';

  @override
  String connectionSuccess(int latencyMs, int count) {
    return '接続成功（$latencyMs ms、$count 個のモデルを検出）';
  }

  @override
  String connectionFailed(String error) {
    return '接続失敗: $error';
  }

  @override
  String get globalModelParamsSection => 'グローバルデフォルト設定';

  @override
  String get globalModelParamsFooter => 'これらのパラメータは有効なすべてのプロバイダーとモデルに共通で適用されます';

  @override
  String get resetToDefaults => 'デフォルトに戻す';

  @override
  String get resetToDefaultsSuccess => 'デフォルト設定に復元しました';

  @override
  String get coreCapabilityTools => 'コア機能ツール';

  @override
  String get basicUtilityTools => '基本ユーティリティツール';

  @override
  String toolsEnabledCount(int enabled, int total) {
    return '$enabled/$total 有効';
  }

  @override
  String historyRoundsRangeHint(int min, int max) {
    return '有効範囲: $min–$max ターン';
  }

  @override
  String maxTokensRangeHint(int min, int max) {
    return '有効範囲: $min–$max';
  }

  @override
  String manageAvailableModels(int count) {
    return '利用可能なモデルを管理（$count）';
  }

  @override
  String get searchModelsPlaceholder => 'モデルを検索';

  @override
  String get phoneLinkHostIpLabel => 'ホスト IP アドレス';

  @override
  String get phoneLinkManualFieldsRequired => 'デスクトップの IP アドレスと 6 桁のペアリングコードを入力してください';

  @override
  String get aboutSourceCode => 'ソースコード';

  @override
  String get aboutFeatureMultiModel => 'マルチモデル＆マルチモーダル対話';

  @override
  String get aboutFeatureMultiModelDesc => '13のAIプラットフォームと4プロトコルに対応。深い思考、添付ファイル解析、Mermaid / SVG描画を搭載';

  @override
  String get aboutFeatureOfflineVoice => 'オフラインローカル音声';

  @override
  String get aboutFeatureOfflineVoiceDesc => 'ONNX Runtimeを内蔵し、Whisper音声入力とMatcha / Supertonicによる多言語オフライン読み上げを実現';

  @override
  String get aboutFeatureToolsAndImage => 'Agentツール・画像生成・MCP';

  @override
  String get aboutFeatureToolsAndImageDesc => '13エンジンWeb検索、クラウド＆ComfyUI画像生成、Skills、MCPサーバー、デスクトップ端末と画面操作に対応';

  @override
  String get aboutFeatureMemoryRoleplay => '長期記憶＆ロールプレイ';

  @override
  String get aboutFeatureMemoryRoleplayDesc => '自動ローリング要約、チャット横断グローバル記憶、キャラクターカードスタジオ、ワールド情報、成長ステージを搭載';

  @override
  String get aboutFeaturePhoneLink => 'Phone Link（LAN連携）';

  @override
  String get aboutFeaturePhoneLinkDesc => 'ローカルWi-Fiでのエンドツーエンド暗号化ペアリングにより、リアルタイム継続チャット・完全同期・リモート実行が可能';

  @override
  String get aboutFeatureLocalFirst => 'ローカルファースト＆暗号化保護';

  @override
  String get aboutFeatureLocalFirstDesc => 'バックグラウンドSQLite全文検索、OS暗号化資格情報保存、パスフレーズ保護フルバックアップ、11言語に対応';

  @override
  String get viewAllLicenses => 'すべてのオープンソースライセンスを表示';

  @override
  String get searchLicensesPlaceholder => 'パッケージ名を検索';

  @override
  String licenseEntryCount(int count) {
    return '$count 件のライセンス';
  }

  @override
  String get noMatchingLicenses => '一致するパッケージが見つかりません';

  @override
  String voiceModelIntegrityFailed(String name) {
    return 'モデル「$name」の整合性検証に失敗しました。破損キャッシュを削除しましたので、再試行するかダウンロード元を切り替えてください。';
  }

  @override
  String get dropFilesToAttachTitle => 'ドロップしてファイルを添付';

  @override
  String get builtinLocation => '位置情報・ジオコーディング';

  @override
  String get builtinLocationDesc => 'OSの位置情報権限で現在地を取得（利用不可時はプロキシ経由しない直接IP測位にフォールバック）、地名と緯度経度を相互変換';

  @override
  String get builtinWeather => '天気予報';

  @override
  String get builtinWeatherDesc => 'MET Norway経由で世界各地の現在の天気と最大9日間の予報を取得（都市名・緯度経度・現在地に対応）';

  @override
  String chatSelectionCount(int count) {
    return '$count 件選択中';
  }

  @override
  String get chatSelectionSelectAll => 'すべて選択';

  @override
  String get chatSelectionDeselectAll => '選択解除';

  @override
  String get chatSelectionSelectRange => '範囲選択';

  @override
  String get chatSelectionShareImage => '画像を作成';

  @override
  String get shareImagePreviewTitle => '長画像で共有';

  @override
  String get shareImageSaveButton => '画像を保存';

  @override
  String get shareImageGenerating => '生成中…';

  @override
  String get shareImageThemeFollow => '自動';

  @override
  String get shareImageThemeLight => 'ライト';

  @override
  String get shareImageThemeDark => 'ダーク';

  @override
  String get shareImageShowThinking => '思考とツール';

  @override
  String get shareImageHideProfile => 'プロフィール非表示';

  @override
  String get shareImageShowFooter => 'ヘッダーイラスト';

  @override
  String shareImageMessageCount(int count) {
    return '$count 件のメッセージ';
  }
}
