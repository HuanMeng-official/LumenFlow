import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/platform_utils.dart';
import '../desktop/desktop_popover.dart';

/// 显示聊天更多选项菜单（宽屏就地 Popover，移动端底部 ActionSheet）。
void showChatMoreOptionsMenu({
  required BuildContext context,
  BuildContext? anchorContext,
  required bool hasConversation,
  required bool hasWorldInfo,
  required bool inspectorOpen,
  required bool canSendHandoff,
  required VoidCallback onToggleInspector,
  required VoidCallback onOpenMemoryViewer,
  required VoidCallback onOpenBackgroundAppearance,
  required VoidCallback onShowExportFormat,
  required VoidCallback onSendHandoff,
  required VoidCallback onOpenSettings,
  required VoidCallback onClearConversation,
}) {
  final l10n = AppLocalizations.of(context)!;

  if (anchorContext != null &&
      anchorContext.mounted &&
      useWideLayout(MediaQuery.sizeOf(context))) {
    showDesktopPopoverMenu(
      anchorContext: anchorContext,
      alignRight: true,
      width: 240,
      items: [
        DesktopPopoverItem(
          label: hasWorldInfo ? l10n.inspectorMemoryAndLore : l10n.viewMemory,
          icon: CupertinoIcons.sidebar_right,
          selected: inspectorOpen,
          onTap: onToggleInspector,
        ),
        DesktopPopoverItem(
          label: l10n.chatBackground,
          icon: CupertinoIcons.photo,
          onTap: onOpenBackgroundAppearance,
        ),
        DesktopPopoverItem(
          label: l10n.exportConversation,
          icon: CupertinoIcons.arrow_down_doc,
          onTap: onShowExportFormat,
        ),
        if (hasConversation && canSendHandoff)
          DesktopPopoverItem(
            label: l10n.phoneLinkSendHandoff,
            icon: CupertinoIcons.device_phone_portrait,
            onTap: onSendHandoff,
          ),
        DesktopPopoverItem(
          label: l10n.settings,
          icon: CupertinoIcons.settings,
          onTap: onOpenSettings,
        ),
        DesktopPopoverItem(
          label: l10n.clearConversation,
          icon: CupertinoIcons.clear,
          isDestructive: true,
          isDividerBefore: true,
          onTap: onClearConversation,
        ),
      ],
    );
    return;
  }

  final primaryColor = SwiftColors.accent(context);
  final destructiveColor = SwiftColors.red(context);
  showSwiftActionSheet<void>(
    context: context,
    actions: [
      SwiftActionSheetAction(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CupertinoIcons.settings, size: 19, color: primaryColor),
            const SizedBox(width: 8),
            Text(l10n.settings),
          ],
        ),
        onPressed: () {
          Navigator.pop(context);
          onOpenSettings();
        },
      ),
      if (hasConversation)
        SwiftActionSheetAction(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.square_list,
                size: 19,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(l10n.viewMemory),
            ],
          ),
          onPressed: () {
            Navigator.pop(context);
            onOpenMemoryViewer();
          },
        ),
      SwiftActionSheetAction(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CupertinoIcons.photo, size: 19, color: primaryColor),
            const SizedBox(width: 8),
            Text(l10n.chatBackground),
          ],
        ),
        onPressed: () {
          Navigator.pop(context);
          onOpenBackgroundAppearance();
        },
      ),
      SwiftActionSheetAction(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.arrow_down_doc,
              size: 19,
              color: primaryColor,
            ),
            const SizedBox(width: 8),
            Text(l10n.exportConversation),
          ],
        ),
        onPressed: () {
          Navigator.pop(context);
          onShowExportFormat();
        },
      ),
      if (hasConversation && canSendHandoff)
        SwiftActionSheetAction(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.device_phone_portrait,
                size: 19,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(l10n.phoneLinkSendHandoff),
            ],
          ),
          onPressed: () {
            Navigator.pop(context);
            onSendHandoff();
          },
        ),
      SwiftActionSheetAction(
        isDestructive: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CupertinoIcons.clear, size: 19, color: destructiveColor),
            const SizedBox(width: 8),
            Text(l10n.clearConversation),
          ],
        ),
        onPressed: () {
          Navigator.pop(context);
          onClearConversation();
        },
      ),
    ],
    cancelLabel: l10n.cancel,
  );
}
