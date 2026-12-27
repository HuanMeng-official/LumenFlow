import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_theme.dart';

/// 移动端悬浮 Liquid Glass 聊天顶栏胶囊。
class ChatMobileFloatingTopBar extends StatelessWidget {
  const ChatMobileFloatingTopBar({
    super.key,
    required this.title,
    required this.currentModel,
    required this.hasMessages,
    required this.hasConversation,
    required this.onOpenConversationList,
    required this.onShowModelSelector,
    required this.onOpenMessageSearch,
    required this.onOpenMemoryViewer,
    required this.onShowMoreOptions,
    this.backerColor,
  });

  final String title;
  final String currentModel;
  final bool hasMessages;
  final bool hasConversation;
  final VoidCallback onOpenConversationList;
  final VoidCallback onShowModelSelector;
  final VoidCallback onOpenMessageSearch;
  final VoidCallback onOpenMemoryViewer;
  final VoidCallback onShowMoreOptions;
  final Color? backerColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canPop = Navigator.of(context).canPop();
    final topPadding = MediaQuery.paddingOf(context).top;
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    final leadingPill = SwiftMaterialSurface(
      tier: SwiftMaterialTier.elevated,
      radius: SwiftRadius.pill,
      showBorder: true,
      showShadow: true,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: canPop
              ? const SwiftBackButton()
              : SwiftButton(
                  icon: CupertinoIcons.chat_bubble_2_fill,
                  iconSize: 19,
                  compact: true,
                  tintColor: SwiftColors.accent(context),
                  onPressed: onOpenConversationList,
                ),
        ),
      ),
    );

    final middlePill = SwiftMaterialSurface(
      tier: SwiftMaterialTier.elevated,
      radius: SwiftRadius.pill,
      showBorder: true,
      showShadow: true,
      child: SwiftPressable(
        onPressed: onShowModelSelector,
        radius: SwiftRadius.pill,
        pressedScale: 0.96,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title.isEmpty ? l10n.aiAssistant : title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.2,
                fontFamilyFallback: fontFallback,
                color: SwiftColors.label(context),
              ),
            ),
            if (currentModel.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      currentModel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: SwiftColors.labelSecondary(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    CupertinoIcons.chevron_down,
                    size: 9.5,
                    color: SwiftColors.labelTertiary(context),
                  ),
                ],
              ),
          ],
        ),
      ),
    );

    final trailingPill = SwiftMaterialSurface(
      tier: SwiftMaterialTier.elevated,
      radius: SwiftRadius.pill,
      showBorder: true,
      showShadow: true,
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      child: SizedBox(
        height: 36,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwiftButton(
              icon: CupertinoIcons.search,
              iconSize: 16.5,
              compact: true,
              padding: const EdgeInsets.all(5.5),
              tintColor: !hasMessages
                  ? SwiftColors.labelTertiary(context)
                  : SwiftColors.label(context),
              onPressed: !hasMessages ? null : onOpenMessageSearch,
            ),
            if (hasConversation)
              SwiftButton(
                icon: CupertinoIcons.square_stack_3d_up_fill,
                iconSize: 16.5,
                compact: true,
                padding: const EdgeInsets.all(5.5),
                tintColor: SwiftColors.label(context),
                onPressed: onOpenMemoryViewer,
              ),
            SwiftButton(
              icon: CupertinoIcons.ellipsis,
              iconSize: 16.5,
              compact: true,
              padding: const EdgeInsets.all(5.5),
              tintColor: SwiftColors.label(context),
              onPressed: onShowMoreOptions,
            ),
          ],
        ),
      ),
    );

    return SwiftGlassLayer(
      tier: SwiftMaterialTier.elevated,
      showShadow: true,
      backerColor: backerColor,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, topPadding + 6, 12, 6),
        child: SizedBox(
          height: 44,
          child: NavigationToolbar(
            centerMiddle: true,
            middleSpacing: 6,
            leading: leadingPill,
            middle: middlePill,
            trailing: trailingPill,
          ),
        ),
      ),
    );
  }
}

/// 桌面端悬浮 Liquid Glass 聊天顶栏胶囊。
class ChatDesktopTopBar extends StatelessWidget {
  const ChatDesktopTopBar({
    super.key,
    required this.title,
    required this.currentModel,
    required this.hasMessages,
    required this.inspectorOpen,
    this.leadingWidget,
    required this.onShowModelSelector,
    required this.onOpenMessageSearch,
    required this.onToggleInspector,
    required this.onShowMoreOptions,
    this.moreOptionsItems,
    this.backerColor,
  });

  final String title;
  final String currentModel;
  final bool hasMessages;
  final bool inspectorOpen;
  final Widget? leadingWidget;
  final ValueChanged<BuildContext> onShowModelSelector;
  final VoidCallback onOpenMessageSearch;
  final VoidCallback onToggleInspector;
  final ValueChanged<BuildContext> onShowMoreOptions;
  final List<SwiftPopoverItem>? moreOptionsItems;
  final Color? backerColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    return SwiftGlassLayer(
      tier: SwiftMaterialTier.elevated,
      showShadow: true,
      backerColor: backerColor,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 14, 6),
        child: Row(
          children: [
            if (leadingWidget != null) ...[
              SwiftMaterialSurface(
                tier: SwiftMaterialTier.elevated,
                radius: SwiftRadius.pill,
                showBorder: true,
                showShadow: true,
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
                child: leadingWidget!,
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: SwiftMaterialSurface(
                  tier: SwiftMaterialTier.elevated,
                  radius: SwiftRadius.pill,
                  showBorder: true,
                  showShadow: true,
                  child: Builder(
                    builder: (anchorContext) => SwiftPressable(
                      onPressed: () => onShowModelSelector(anchorContext),
                      radius: SwiftRadius.pill,
                      pressedScale: 0.98,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              title.isEmpty ? l10n.aiAssistant : title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                fontFamilyFallback: fontFallback,
                                color: SwiftColors.label(context),
                              ),
                            ),
                          ),
                          if (currentModel.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                              ),
                              child: Text(
                                '·',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: SwiftColors.labelTertiary(context),
                                ),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                currentModel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: SwiftColors.labelSecondary(context),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_down,
                              size: 11,
                              color: SwiftColors.labelTertiary(context),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SwiftMaterialSurface(
              tier: SwiftMaterialTier.elevated,
              radius: SwiftRadius.pill,
              showBorder: true,
              showShadow: true,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwiftButton(
                    icon: CupertinoIcons.search,
                    iconSize: 16,
                    compact: true,
                    tintColor: !hasMessages
                        ? SwiftColors.labelTertiary(context)
                        : SwiftColors.label(context),
                    onPressed: !hasMessages ? null : onOpenMessageSearch,
                  ),
                  const SizedBox(width: 2),
                  SwiftButton(
                    icon: CupertinoIcons.sidebar_right,
                    iconSize: 16,
                    compact: true,
                    radius: SwiftRadius.pill,
                    style: inspectorOpen
                        ? SwiftButtonStyle.tinted
                        : SwiftButtonStyle.plain,
                    tintColor: inspectorOpen
                        ? SwiftColors.accent(context)
                        : SwiftColors.label(context),
                    onPressed: onToggleInspector,
                  ),
                  const SizedBox(width: 2),
                  if (moreOptionsItems != null)
                    SwiftGlassMenu(
                      width: 240,
                      alignment: GlassMenuAlignment.topRight,
                      items: moreOptionsItems!,
                      triggerBuilder: (menuContext, toggle) => SwiftButton(
                        icon: CupertinoIcons.ellipsis,
                        iconSize: 17,
                        compact: true,
                        tintColor: SwiftColors.label(menuContext),
                        onPressed: toggle,
                      ),
                    )
                  else
                    Builder(
                      builder: (anchorContext) => SwiftButton(
                        icon: CupertinoIcons.ellipsis,
                        iconSize: 17,
                        compact: true,
                        tintColor: SwiftColors.label(context),
                        onPressed: () => onShowMoreOptions(anchorContext),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
