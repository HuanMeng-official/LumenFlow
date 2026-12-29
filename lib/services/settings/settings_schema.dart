/// 所有 `SharedPreferences` 设置键名集中定义。
abstract final class SettingsKeys {
  static const String apiEndpoint = 'api_endpoint';
  static const String apiKey = 'api_key';
  static const String model = 'model';
  static const String temperature = 'temperature';
  static const String maxTokens = 'max_tokens';
  static const String enableHistory = 'enable_history';
  static const String historyContextLength = 'history_context_length';
  static const String memoryCompressionEnabled = 'memory_compression_enabled';
  static const String globalMemoryEnabled = 'global_memory_enabled';
  static const String customSystemPrompt = 'custom_system_prompt';
  static const String apiType = 'api_type';
  static const String darkMode = 'dark_mode';
  static const String followSystemTheme = 'follow_system_theme';
  static const String appTheme = 'app_theme';
  static const String appAccentColor = 'app_accent_color';
  static const String thinkingMode = 'thinking_mode';
  static const String autoExpandThinking = 'auto_expand_thinking';
  static const String imageModeration = 'image_moderation';
  static const String builtinImageGeneration =
      'builtin_image_generation_enabled';
  static const String imageGenerationPlatformId =
      'image_generation_platform_id';
  static const String imageGenerationModel = 'image_generation_model';
  static const String comfyUiConfig = 'comfyui_image_config';
  static const String autoTitleEnabled = 'auto_title_enabled';
  static const String autoTitleRounds = 'auto_title_rounds';
  static const String locale = 'locale';
  static const String notificationEnabled = 'notification_enabled';
  static const String liveUpdateEnabled = 'live_update_enabled';

  // 聊天背景设置
  static const String backgroundImagePath = 'background_image_path';
  static const String backgroundImageOpacity = 'background_image_opacity';
  static const String backgroundImageEnabled = 'background_image_enabled';

  // 内置工具与搜索开关
  static const String addTimeToPrompt = 'add_time_to_prompt';
  static const String builtinCalculator = 'builtin_calculator_enabled';
  static const String builtinTextTools = 'builtin_text_tools_enabled';
  static const String builtinDateMath = 'builtin_date_math_enabled';
  static const String builtinUnitConvert = 'builtin_unit_convert_enabled';
  static const String builtinCurrencyConvert =
      'builtin_currency_convert_enabled';
  static const String builtinLocation = 'builtin_location_enabled';
  static const String builtinWeather = 'builtin_weather_enabled';
  static const String builtinLunarCalendar = 'builtin_lunar_calendar_enabled';
  static const String builtinUserProfile = 'builtin_user_profile_enabled';
  static const String builtinWebSearch = 'builtin_web_search_enabled';
  static const String builtinWebSearchApiKey = 'builtin_web_search_api_key';
  static const String webSearchConfig = 'web_search_config';
  static const String builtinShell = 'builtin_shell_enabled';
  static const String builtinComputerUse = 'builtin_computer_use_enabled';

  // 多平台与 MCP 配置
  static const String platforms = 'ai_platforms';
  static const String currentPlatformId = 'current_platform_id';
  static const String mcpServers = 'mcp_servers';

  // 本地语音（ASR / TTS / VAD）配置
  static const String voiceDownloadSource = 'voice_download_source';
  static const String voiceTtsSpeed = 'voice_tts_speed';
  static const String voiceTtsSpeakerId = 'voice_tts_speaker_id';
  static const String voiceTtsNumSteps = 'voice_tts_num_steps';
  static const String voiceUseVad = 'voice_use_vad';
}

/// 所有设置默认值集中定义。
abstract final class SettingsDefaults {
  static const String endpoint = 'https://api.openai.com/v1';
  static const String model = 'gpt-6.1-sol';
  static const double temperature = 0.7;
  static const int maxTokens = 8192;
  static const bool enableHistory = true;
  static const int historyContextLength = 30;
  static const bool memoryCompressionEnabled = true;
  static const bool globalMemoryEnabled = true;
  static const String customSystemPrompt = '';
  static const String apiType = 'openai';
  static const String currentPlatformId = 'openai';

  static const bool darkMode = false;
  static const bool followSystemTheme = true;
  static const String appTheme = 'light';
  static const String appAccentColor = 'blue';
  static const bool thinkingMode = false;
  static const bool autoExpandThinking = false;
  static const String imageModeration = 'auto';
  static const bool builtinImageGenerationEnabled = true;
  static const String imageGenerationPlatformId = '';
  static const String imageGenerationModel = '';
  static const bool autoTitleEnabled = true;
  static const int autoTitleRounds = 3;
  static const String locale = 'zh';
  static const bool notificationEnabled = true;
  static const bool liveUpdateEnabled = true;

  // 聊天背景默认值
  static const String backgroundImagePath = '';
  static const double backgroundImageOpacity = 0.15;
  static const bool backgroundImageEnabled = false;

  // 工具开关默认值
  static const bool addTimeToPrompt = true;
  static const bool builtinCalculatorEnabled = true;
  static const bool builtinTextToolsEnabled = true;
  static const bool builtinDateMathEnabled = true;
  static const bool builtinUnitConvertEnabled = true;
  static const bool builtinCurrencyConvertEnabled = true;
  static const bool builtinLocationEnabled = true;
  static const bool builtinWeatherEnabled = true;
  static const bool builtinLunarCalendarEnabled = true;
  static const bool builtinUserProfileEnabled = true;
  static const bool builtinWebSearchEnabled = true;
  static const String builtinWebSearchApiKey = '';
  static const bool builtinShellEnabled = true;
  static const bool builtinComputerUseEnabled = true;

  // 本地语音默认值
  static const String voiceDownloadSource = 'modelScope';
  static const double voiceTtsSpeed = 1.0;
  static const int voiceTtsSpeakerId = 0;
  static const int voiceTtsNumSteps = 5;
  static const bool voiceUseVad = true;
}

enum ScalarSettingType { boolType, intType, doubleType, stringType }

/// 标量设置项描述符，驱动通用 JSON 导入/导出循环，避免新增设置项漏同步。
class ScalarSettingSpec {
  const ScalarSettingSpec.bool(this.key, this.defaultValue)
    : type = ScalarSettingType.boolType;
  const ScalarSettingSpec.int(this.key, this.defaultValue)
    : type = ScalarSettingType.intType;
  const ScalarSettingSpec.double(this.key, this.defaultValue)
    : type = ScalarSettingType.doubleType;
  const ScalarSettingSpec.string(this.key, this.defaultValue)
    : type = ScalarSettingType.stringType;

  final String key;
  final ScalarSettingType type;
  final Object defaultValue;
}

/// 所有无特殊副作用/非敏感的标量设置项注册表。
///
/// 含敏感凭据、自定义归一化、Notifier 同步或路径安全校验的字段由
/// `SettingsTransferService` 显式处理，不放入本表。
abstract final class SettingsSchema {
  static const List<ScalarSettingSpec> plainScalarSpecs = [
    ScalarSettingSpec.string(
      SettingsKeys.apiEndpoint,
      SettingsDefaults.endpoint,
    ),
    ScalarSettingSpec.string(SettingsKeys.model, SettingsDefaults.model),
    ScalarSettingSpec.double(
      SettingsKeys.temperature,
      SettingsDefaults.temperature,
    ),
    ScalarSettingSpec.int(SettingsKeys.maxTokens, SettingsDefaults.maxTokens),
    ScalarSettingSpec.bool(
      SettingsKeys.enableHistory,
      SettingsDefaults.enableHistory,
    ),
    ScalarSettingSpec.int(
      SettingsKeys.historyContextLength,
      SettingsDefaults.historyContextLength,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.memoryCompressionEnabled,
      SettingsDefaults.memoryCompressionEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.globalMemoryEnabled,
      SettingsDefaults.globalMemoryEnabled,
    ),
    ScalarSettingSpec.string(
      SettingsKeys.customSystemPrompt,
      SettingsDefaults.customSystemPrompt,
    ),
    ScalarSettingSpec.string(SettingsKeys.apiType, SettingsDefaults.apiType),
    ScalarSettingSpec.bool(SettingsKeys.darkMode, SettingsDefaults.darkMode),
    ScalarSettingSpec.bool(
      SettingsKeys.followSystemTheme,
      SettingsDefaults.followSystemTheme,
    ),
    ScalarSettingSpec.string(SettingsKeys.appTheme, SettingsDefaults.appTheme),
    ScalarSettingSpec.bool(
      SettingsKeys.thinkingMode,
      SettingsDefaults.thinkingMode,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinImageGeneration,
      SettingsDefaults.builtinImageGenerationEnabled,
    ),
    ScalarSettingSpec.string(
      SettingsKeys.imageGenerationPlatformId,
      SettingsDefaults.imageGenerationPlatformId,
    ),
    ScalarSettingSpec.string(
      SettingsKeys.imageGenerationModel,
      SettingsDefaults.imageGenerationModel,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.autoTitleEnabled,
      SettingsDefaults.autoTitleEnabled,
    ),
    ScalarSettingSpec.int(
      SettingsKeys.autoTitleRounds,
      SettingsDefaults.autoTitleRounds,
    ),
    ScalarSettingSpec.string(SettingsKeys.locale, SettingsDefaults.locale),
    ScalarSettingSpec.bool(
      SettingsKeys.notificationEnabled,
      SettingsDefaults.notificationEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.liveUpdateEnabled,
      SettingsDefaults.liveUpdateEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.addTimeToPrompt,
      SettingsDefaults.addTimeToPrompt,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinCalculator,
      SettingsDefaults.builtinCalculatorEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinTextTools,
      SettingsDefaults.builtinTextToolsEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinDateMath,
      SettingsDefaults.builtinDateMathEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinUnitConvert,
      SettingsDefaults.builtinUnitConvertEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinCurrencyConvert,
      SettingsDefaults.builtinCurrencyConvertEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinLocation,
      SettingsDefaults.builtinLocationEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinWeather,
      SettingsDefaults.builtinWeatherEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinLunarCalendar,
      SettingsDefaults.builtinLunarCalendarEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinUserProfile,
      SettingsDefaults.builtinUserProfileEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinWebSearch,
      SettingsDefaults.builtinWebSearchEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinShell,
      SettingsDefaults.builtinShellEnabled,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.builtinComputerUse,
      SettingsDefaults.builtinComputerUseEnabled,
    ),
    ScalarSettingSpec.double(
      SettingsKeys.backgroundImageOpacity,
      SettingsDefaults.backgroundImageOpacity,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.backgroundImageEnabled,
      SettingsDefaults.backgroundImageEnabled,
    ),
    ScalarSettingSpec.string(
      SettingsKeys.currentPlatformId,
      SettingsDefaults.currentPlatformId,
    ),
    ScalarSettingSpec.string(
      SettingsKeys.voiceDownloadSource,
      SettingsDefaults.voiceDownloadSource,
    ),
    ScalarSettingSpec.double(
      SettingsKeys.voiceTtsSpeed,
      SettingsDefaults.voiceTtsSpeed,
    ),
    ScalarSettingSpec.int(
      SettingsKeys.voiceTtsSpeakerId,
      SettingsDefaults.voiceTtsSpeakerId,
    ),
    ScalarSettingSpec.int(
      SettingsKeys.voiceTtsNumSteps,
      SettingsDefaults.voiceTtsNumSteps,
    ),
    ScalarSettingSpec.bool(
      SettingsKeys.voiceUseVad,
      SettingsDefaults.voiceUseVad,
    ),
  ];
}
