import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_theme.dart';

/// 未配置 API 时的悬浮提示胶囊。
class ChatUnconfiguredBanner extends StatelessWidget {
  const ChatUnconfiguredBanner({
    super.key,
    required this.onOpenSettings,
    this.backerColor,
  });

  final VoidCallback onOpenSettings;
  final Color? backerColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cjkFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
        child: SwiftMaterialSurface(
          tier: SwiftMaterialTier.elevated,
          radius: SwiftRadius.pill,
          showBorder: true,
          showShadow: true,
          backerColor: backerColor,
          padding: const EdgeInsets.fromLTRB(14, 7, 8, 7),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: CupertinoColors.systemOrange.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.exclamationmark_triangle_fill,
                  size: 14,
                  color: CupertinoColors.systemOrange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.pleaseConfigureAPI,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    fontFamilyFallback: cjkFallback,
                    color: SwiftColors.label(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SwiftButton(
                label: l10n.settingsButton,
                compact: true,
                radius: SwiftRadius.pill,
                style: SwiftButtonStyle.filled,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                onPressed: onOpenSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 成长阶段跃迁轻量提示横幅。
class ChatStageTransitionBanner extends StatelessWidget {
  const ChatStageTransitionBanner({
    super.key,
    required this.message,
    required this.isWide,
    required this.onTap,
    required this.onDismiss,
  });

  final String message;
  final bool isWide;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final cjkFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(isWide ? 20 : 12, 0, isWide ? 20 : 12, 6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
          child: SwiftMaterialSurface(
            tier: SwiftMaterialTier.elevated,
            radius: SwiftRadius.pill,
            showBorder: true,
            showShadow: true,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.flag_fill,
                  size: 14,
                  color: SwiftColors.accent(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            message,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: SwiftColors.accent(context),
                              fontFamilyFallback: cjkFallback,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          CupertinoIcons.chevron_right,
                          size: 13,
                          color: SwiftColors.accent(context),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SwiftButton(
                  icon: CupertinoIcons.xmark,
                  iconSize: 12.5,
                  compact: true,
                  padding: const EdgeInsets.all(3),
                  tintColor: SwiftColors.labelSecondary(context),
                  onPressed: onDismiss,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 记忆整理状态胶囊。
class ChatMemoryStatusBanner extends StatelessWidget {
  const ChatMemoryStatusBanner({
    super.key,
    required this.status,
    required this.isWide,
  });

  final String status;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final cjkFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(isWide ? 20 : 12, 0, isWide ? 20 : 12, 6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
          child: SwiftMaterialSurface(
            tier: SwiftMaterialTier.elevated,
            radius: SwiftRadius.pill,
            showBorder: true,
            showShadow: true,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Row(
              children: [
                const SwiftLoadingIndicator(size: 14, strokeWidth: 2),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: SwiftColors.labelSecondary(context),
                      fontFamilyFallback: cjkFallback,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 回到底部悬浮胶囊按钮（由 [showNotifier] 独立驱动显隐）。
class ChatScrollToBottomButton extends StatelessWidget {
  const ChatScrollToBottomButton({
    super.key,
    required this.showNotifier,
    required this.hasMessages,
    required this.onPressed,
    this.backerColor,
  });

  final ValueListenable<bool> showNotifier;
  final bool hasMessages;
  final VoidCallback onPressed;
  final Color? backerColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ValueListenableBuilder<bool>(
      valueListenable: showNotifier,
      builder: (context, visible, child) {
        final show = visible && hasMessages;
        final reduced = SwiftMotion.reduced(context);
        return IgnorePointer(
          ignoring: !show,
          child: AnimatedSlide(
            offset: show ? Offset.zero : const Offset(0, 0.35),
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: GlassMaterialize(
              visible: show,
              alignment: Alignment.bottomCenter,
              scaleFrom: 1.08,
              contentSigma: 3.5,
              child: child!,
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SwiftMaterialSurface(
          tier: SwiftMaterialTier.elevated,
          radius: SwiftRadius.pill,
          showBorder: true,
          showShadow: true,
          backerColor: backerColor,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Center(
              child: SwiftButton(
                key: const ValueKey('chat_scroll_to_bottom_btn'),
                icon: CupertinoIcons.arrow_down,
                iconSize: 16,
                compact: true,
                radius: SwiftRadius.pill,
                enableHaptic: true,
                semanticLabel: l10n.scrollToBottom,
                tintColor: SwiftColors.label(context),
                onPressed: onPressed,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
