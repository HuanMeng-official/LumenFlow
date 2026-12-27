import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/platform_utils.dart';

/// 构建桌面端聊天更多选项的液态玻璃菜单项列表。
List<SwiftPopoverItem> buildChatMoreOptionsPopoverItems({
  required BuildContext context,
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
  return [
    SwiftPopoverItem(
      label: hasWorldInfo ? l10n.inspectorMemoryAndLore : l10n.viewMemory,
      icon: CupertinoIcons.sidebar_right,
      selected: inspectorOpen,
      onTap: onToggleInspector,
    ),
    SwiftPopoverItem(
      label: l10n.chatBackground,
      icon: CupertinoIcons.photo,
      onTap: onOpenBackgroundAppearance,
    ),
    SwiftPopoverItem(
      label: l10n.exportConversation,
      icon: CupertinoIcons.arrow_down_doc,
      onTap: onShowExportFormat,
    ),
    if (hasConversation && canSendHandoff)
      SwiftPopoverItem(
        label: l10n.phoneLinkSendHandoff,
        icon: CupertinoIcons.device_phone_portrait,
        onTap: onSendHandoff,
      ),
    SwiftPopoverItem(
      label: l10n.settings,
      icon: CupertinoIcons.settings,
      onTap: onOpenSettings,
    ),
    SwiftPopoverItem(
      label: l10n.clearConversation,
      icon: CupertinoIcons.clear,
      isDestructive: true,
      isDividerBefore: true,
      onTap: onClearConversation,
    ),
  ];
}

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
    showSwiftPopoverMenu(
      anchorContext: anchorContext,
      alignRight: true,
      width: 240,
      items: buildChatMoreOptionsPopoverItems(
        context: context,
        hasConversation: hasConversation,
        hasWorldInfo: hasWorldInfo,
        inspectorOpen: inspectorOpen,
        canSendHandoff: canSendHandoff,
        onToggleInspector: onToggleInspector,
        onOpenMemoryViewer: onOpenMemoryViewer,
        onOpenBackgroundAppearance: onOpenBackgroundAppearance,
        onShowExportFormat: onShowExportFormat,
        onSendHandoff: onSendHandoff,
        onOpenSettings: onOpenSettings,
        onClearConversation: onClearConversation,
      ),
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
