import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../../utils/platform_utils.dart';

/// 聊天消息多选模式底部悬浮 Liquid Glass 操作栏。
class ChatSelectionBar extends StatelessWidget {
  const ChatSelectionBar({
    super.key,
    required this.selectedCount,
    required this.allSelected,
    required this.canSelectRange,
    required this.onCancel,
    required this.onToggleSelectAll,
    required this.onSelectRange,
    required this.onShareImage,
    this.backerColor,
  });

  final int selectedCount;
  final bool allSelected;
  final bool canSelectRange;
  final VoidCallback onCancel;
  final VoidCallback onToggleSelectAll;
  final VoidCallback onSelectRange;
  final VoidCallback onShareImage;
  final Color? backerColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isWide = useWideLayout(MediaQuery.sizeOf(context));
    final accent = AppColors.accent(context);
    final hasSelection = selectedCount > 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isWide ? 24 : 12,
        4,
        isWide ? 24 : 12,
        (bottomPadding > 0 ? bottomPadding : 10) + 6,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
          child: AppGlassLayer(
            tier: AppSurfaceTier.elevated,
            showShadow: true,
            backerColor: backerColor,
            child: AppSurface(
              tier: AppSurfaceTier.elevated,
              radius: AppRadius.pill,
              showBorder: true,
              showShadow: true,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Row(
                children: [
                  AppPressable(
                    onPressed: () {
                      AppHaptics.light();
                      onCancel();
                    },
                    pressedScale: 0.94,
                    radius: AppRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    child: Text(
                      l10n.cancel,
                      style: AppTypography.subheadline(
                        context,
                        color: AppColors.labelSecondary(context),
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  AppPressable(
                    onPressed: () {
                      AppHaptics.selection();
                      onToggleSelectAll();
                    },
                    pressedScale: 0.94,
                    radius: AppRadius.pill,
                    backgroundColor: AppColors.fillSoft(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Text(
                      allSelected
                          ? l10n.chatSelectionDeselectAll
                          : l10n.chatSelectionSelectAll,
                      style: AppTypography.footnote(
                        context,
                        color: AppColors.label(context),
                      ).copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                  if (canSelectRange) ...[
                    const SizedBox(width: 6),
                    AppPressable(
                      onPressed: () {
                        AppHaptics.selection();
                        onSelectRange();
                      },
                      pressedScale: 0.94,
                      radius: AppRadius.pill,
                      backgroundColor: AppColors.accentFill(context),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        l10n.chatSelectionSelectRange,
                        style: AppTypography.footnote(
                          context,
                          color: accent,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (isWide) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Text(
                        l10n.chatSelectionCount(selectedCount),
                        style: AppTypography.footnote(
                          context,
                          color: AppColors.labelSecondary(context),
                        ),
                      ),
                    ),
                  ],
                  AppPressable(
                    onPressed: hasSelection
                        ? () {
                            AppHaptics.light();
                            onShareImage();
                          }
                        : null,
                    pressedScale: 0.95,
                    radius: AppRadius.pill,
                    backgroundColor: hasSelection
                        ? accent
                        : AppColors.fillSoft(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.photo_on_rectangle,
                          size: 15,
                          color: hasSelection
                              ? CupertinoColors.white
                              : AppColors.labelTertiary(context),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          hasSelection && !isWide
                              ? '${l10n.chatSelectionShareImage} ($selectedCount)'
                              : l10n.chatSelectionShareImage,
                          style: AppTypography.subheadline(
                            context,
                            color: hasSelection
                                ? CupertinoColors.white
                                : AppColors.labelTertiary(context),
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
