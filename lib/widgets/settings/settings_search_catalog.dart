import 'package:cupertino_ui/cupertino_ui.dart';

import '../../l10n/app_localizations.dart';

/// 顶层设置分类标识（移动端与桌面端共享）。
enum SettingsCategoryId {
  profile,
  providers,
  conversation,
  tools,
  voice,
  appearance,
  phoneLink,
  advanced,
}

/// 单个可检索设置入口的元数据（用于移动端与桌面端设置搜索）。
class SettingsSearchEntry {
  const SettingsSearchEntry({
    required this.category,
    required this.title,
    required this.icon,
    required this.badgeColor,
    required this.keywords,
  });

  final SettingsCategoryId category;
  final String title;
  final IconData icon;
  final Color badgeColor;
  final List<String> keywords;

  /// 若匹配，返回命中的具体关键词（非主标题本身时可作为副标题提示），不匹配返回 null。
  String? matchReason(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return '';
    if (title.toLowerCase().contains(query)) {
      return '';
    }
    for (final kw in keywords) {
      if (kw.toLowerCase().contains(query)) {
        return kw;
      }
    }
    return null;
  }
}

/// 构建当前语言环境下的全量设置搜索索引。
///
/// [includeDesktopOnly] 为 false 时过滤桌面专属能力关键词（如 Shell / Computer Use），
/// 避免移动端搜出不存在的开关。
List<SettingsSearchEntry> buildSettingsSearchCatalog(
  AppLocalizations l10n, {
  bool includeDesktopOnly = true,
}) {
  return [
    SettingsSearchEntry(
      category: SettingsCategoryId.profile,
      title: l10n.userProfile,
      icon: CupertinoIcons.person_fill,
      badgeColor: const Color(0xFF5AC8FA),
      keywords: [
        l10n.username,
        l10n.userInfo,
        l10n.selectAvatar,
        'avatar',
        'profile',
      ],
    ),
    SettingsSearchEntry(
      category: SettingsCategoryId.providers,
      title: l10n.providersAndModels,
      icon: CupertinoIcons.cube_box,
      badgeColor: const Color(0xFF007AFF),
      keywords: [
        l10n.platformAndModel,
        l10n.apiEndpoint,
        l10n.apiKey,
        l10n.availableModels,
        l10n.defaultModelLabel,
        l10n.maxTokens,
        l10n.temperature,
        l10n.systemPrompt,
        l10n.globalModelParamsSection,
        l10n.testConnection,
        'OpenAI',
        'Claude',
        'Gemini',
        'DeepSeek',
        'API',
        'Model',
      ],
    ),
    SettingsSearchEntry(
      category: SettingsCategoryId.conversation,
      title: l10n.conversationAndMemory,
      icon: CupertinoIcons.chat_bubble_2,
      badgeColor: const Color(0xFF34C759),
      keywords: [
        l10n.historyConversation,
        l10n.historyRounds,
        l10n.memoryCompression,
        l10n.globalMemorySection,
        l10n.manageGlobalMemory,
        l10n.conversationTitle,
        l10n.autoGenerateTitle,
        l10n.thinkingDisplaySection,
        'memory',
        'thinking',
      ],
    ),
    SettingsSearchEntry(
      category: SettingsCategoryId.tools,
      title: l10n.toolManagement,
      icon: CupertinoIcons.wrench,
      badgeColor: const Color(0xFFFF9500),
      keywords: [
        l10n.coreCapabilityTools,
        l10n.basicUtilityTools,
        l10n.builtinWebSearch,
        l10n.builtinImageGeneration,
        l10n.builtinLocation,
        l10n.builtinWeather,
        if (includeDesktopOnly) l10n.builtinShell,
        if (includeDesktopOnly) l10n.builtinComputerUse,
        l10n.skillsSectionTitle,
        l10n.mcpServers,
        l10n.memoryTools,
        'ComfyUI',
        'MCP',
        'Skills',
        'Location',
        'GPS',
        'Weather',
        'MET Norway',
        if (includeDesktopOnly) 'Shell',
        if (includeDesktopOnly) 'Computer Use',
        'Search',
      ],
    ),
    SettingsSearchEntry(
      category: SettingsCategoryId.voice,
      title: l10n.voiceSettingsTitle,
      icon: CupertinoIcons.waveform,
      badgeColor: const Color(0xFFFF2D55),
      keywords: [
        l10n.voiceRuntimeSection,
        l10n.voiceModelsSection,
        l10n.voiceTtsSection,
        l10n.voiceTestSection,
        'ASR',
        'TTS',
        'VAD',
        'Whisper',
        'Matcha',
        'Supertonic',
        'ONNX',
      ],
    ),
    SettingsSearchEntry(
      category: SettingsCategoryId.appearance,
      title: l10n.appearanceAndLanguage,
      icon: CupertinoIcons.paintbrush,
      badgeColor: const Color(0xFF5856D6),
      keywords: [
        l10n.appearance,
        l10n.followSystem,
        l10n.language,
        l10n.interfaceLanguage,
        l10n.chatBackground,
        l10n.backgroundOpacity,
        'theme',
        'dark',
        'language',
        'wallpaper',
      ],
    ),
    SettingsSearchEntry(
      category: SettingsCategoryId.phoneLink,
      title: l10n.phoneLinkTitle,
      icon: CupertinoIcons.device_phone_portrait,
      badgeColor: const Color(0xFF30B0C7),
      keywords: [
        l10n.phoneLinkHostSection,
        l10n.phoneLinkPairingSection,
        l10n.phoneLinkPairedDevices,
        l10n.phoneLinkRemoteSection,
        l10n.phoneLinkSyncSection,
        'LAN',
        'Wi-Fi',
        'QR',
      ],
    ),
    SettingsSearchEntry(
      category: SettingsCategoryId.advanced,
      title: l10n.notificationsDataAbout,
      icon: CupertinoIcons.info_circle,
      badgeColor: const Color(0xFF8E8E93),
      keywords: [
        l10n.notificationSettings,
        l10n.enableNotification,
        l10n.dataManagement,
        l10n.exportData,
        l10n.importData,
        l10n.exportFullBackup,
        l10n.importFullBackup,
        l10n.exportSettings,
        l10n.importSettings,
        l10n.credits,
        l10n.about,
        l10n.licenses,
        'backup',
        'export',
        'import',
        'version',
        'license',
      ],
    ),
  ];
}
