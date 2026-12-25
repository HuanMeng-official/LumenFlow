import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/ai_platform.dart';
import '../../services/settings_service.dart';
import '../conversation_model_picker.dart';

bool _isPlatformSelectable(AIPlatform platform) {
  if (platform.availableModels.isEmpty && platform.defaultModel.isEmpty) {
    return false;
  }
  return SettingsService.isPlatformUsable(platform);
}

/// 收集所有可用平台并弹出当前会话模型选择器，返回用户选择结果或 null。
Future<ConversationModelSelection?> pickConversationModelBinding({
  required BuildContext context,
  required SettingsService settingsService,
  required String boundPlatformId,
  required String boundModel,
  BuildContext? anchorContext,
}) async {
  final globalDefaultConfig = await settingsService.getActivePlatformConfig();
  final effectiveConfig = await settingsService.resolvePlatformConfig(
    platformId: boundPlatformId,
    model: boundModel,
  );
  final allPlatforms = await settingsService.getPlatforms();

  if (!context.mounted) return null;

  final l10n = AppLocalizations.of(context)!;
  final selectable = <AIPlatform>[];
  final seenIds = <String>{};

  void addIfEligible(AIPlatform? platform, {bool force = false}) {
    if (platform == null || seenIds.contains(platform.id)) return;
    final hasModels =
        platform.availableModels.isNotEmpty ||
        platform.defaultModel.isNotEmpty ||
        (platform.id == effectiveConfig.platform.id &&
            effectiveConfig.model.isNotEmpty);
    if (!hasModels) return;
    if (force || _isPlatformSelectable(platform)) {
      seenIds.add(platform.id);
      selectable.add(platform);
    }
  }

  // 排序：当前会话正在使用的平台优先，其次全局默认平台，其余按配置列表顺序排列。
  addIfEligible(effectiveConfig.platform, force: true);
  addIfEligible(globalDefaultConfig.platform);
  for (final platform in allPlatforms) {
    addIfEligible(platform);
  }

  if (selectable.isEmpty) {
    await showSwiftAlertDialog<void>(
      context: context,
      title: l10n.noModelsAvailable,
      message: l10n.configureAPIPrompt,
      actions: [
        SwiftDialogAction(
          label: l10n.ok,
          isDefault: true,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
    return null;
  }

  final hasExplicitBinding = boundPlatformId.isNotEmpty || boundModel.isNotEmpty;
  return showConversationModelPicker(
    context: context,
    anchorContext: anchorContext?.mounted == true ? anchorContext : null,
    platforms: selectable,
    effectiveConfig: effectiveConfig,
    globalDefaultConfig: globalDefaultConfig,
    hasExplicitBinding: hasExplicitBinding,
  );
}
