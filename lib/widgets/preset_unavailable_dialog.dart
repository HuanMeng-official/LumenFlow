import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';

/// 统一的「角色不可用」确认框。返回 true 表示关闭角色模式并继续发送。
Future<bool> showPresetUnavailableDialog(
  BuildContext context,
  AppLocalizations l10n,
) async {
  final result = await showSwiftAlertDialog<bool>(
    context: context,
    title: l10n.presetUnavailableTitle,
    message: l10n.presetUnavailableMessage,
    actions: [
      SwiftDialogAction(
        label: l10n.cancel,
        onPressed: () => Navigator.pop(context, false),
      ),
      SwiftDialogAction(
        label: l10n.presetDisableAndSend,
        isDefault: true,
        onPressed: () => Navigator.pop(context, true),
      ),
    ],
  );
  return result == true;
}
