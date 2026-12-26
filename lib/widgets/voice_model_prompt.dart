import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../screens/desktop/desktop_settings_screen.dart';
import '../screens/voice_settings_screen.dart';
import '../services/voice/voice_model_catalog.dart';
import '../utils/platform_utils.dart';

/// 当用户触发语音输入或朗读但尚未下载对应模型时，弹出引导并支持一键跳转「本地语音」设置页。
Future<void> showVoiceModelMissingDialog(
  BuildContext context, {
  required VoiceModelSpec missingSpec,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final shouldOpen = await showSwiftAlertDialog<bool>(
    context: context,
    title: l10n.voiceModelMissingTitle,
    message: l10n.voiceModelMissingMessage(missingSpec.name),
    actions: [
      SwiftDialogAction(
        label: l10n.cancel,
        onPressed: () => Navigator.pop(context, false),
      ),
      SwiftDialogAction(
        label: l10n.voiceGoToSettings,
        isDefault: true,
        onPressed: () => Navigator.pop(context, true),
      ),
    ],
  );
  if (shouldOpen != true || !context.mounted) return;

  if (useWideLayout(MediaQuery.sizeOf(context))) {
    await showSwiftModalWindow<void>(
      context: context,
      maxWidth: 940,
      maxHeight: 660,
      showCloseButton: true,
      builder: (_) => const DesktopSettingsScreen(
        initialCategory: DesktopSettingsCategory.voice,
        inModal: true,
      ),
    );
  } else {
    await Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => const VoiceSettingsScreen(),
      ),
    );
  }
}
