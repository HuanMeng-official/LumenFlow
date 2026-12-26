import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/message.dart';
import '../../models/token_usage.dart';
import '../../utils/token_usage_formatter.dart';

/// Displays the message action sheet (copy, edit, resubmit, regenerate, continue, fork, delete)
/// along with an optional token-usage header card.
void showMessageActionSheet({
  required BuildContext context,
  required Message message,
  required VoidCallback onCopy,
  VoidCallback? onToggleReadAloud,
  bool isReadingAloud = false,
  void Function(Message message)? onEdit,
  void Function(Message message)? onResubmit,
  void Function(Message message)? onRegenerate,
  void Function(Message message)? onContinue,
  void Function(Message message)? onFork,
  void Function(Message message)? onDelete,
}) {
  final l10n = AppLocalizations.of(context)!;
  final displayUsage = resolveDisplayTokenUsage(message);

  final primaryColor = SwiftColors.accent(context);
  final destructiveColor = SwiftColors.red(context);
  showSwiftActionSheet<void>(
    context: context,
    title: l10n.messageOptions,
    message: message.isUser ? l10n.editMessageHint : null,
    header: displayUsage != null
        ? MessageTokenUsageSheetHeader(usage: displayUsage)
        : null,
    actions: [
      SwiftActionSheetAction(
        onPressed: () {
          Navigator.of(context).pop();
          onCopy();
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.doc_on_clipboard,
              size: 18,
              color: primaryColor,
            ),
            const SizedBox(width: 8),
            Text(l10n.copyMessage),
          ],
        ),
      ),
      if (!message.isUser && onToggleReadAloud != null)
        SwiftActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
            onToggleReadAloud();
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isReadingAloud
                    ? CupertinoIcons.stop_circle
                    : CupertinoIcons.speaker_2,
                size: 18,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                isReadingAloud ? l10n.voiceStopReading : l10n.voiceReadAloud,
              ),
            ],
          ),
        ),
      if (message.isUser && onEdit != null)
        SwiftActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
            onEdit(message);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.pencil, size: 18, color: primaryColor),
              const SizedBox(width: 8),
              Text(l10n.editMessage),
            ],
          ),
        ),
      if (message.isUser && onResubmit != null)
        SwiftActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
            onResubmit(message);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.refresh, size: 18, color: primaryColor),
              const SizedBox(width: 8),
              Text(l10n.resubmit),
            ],
          ),
        ),
      if (!message.isUser && onRegenerate != null)
        SwiftActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
            onRegenerate(message);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.arrow_clockwise,
                size: 18,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(l10n.regenerateResponse),
            ],
          ),
        ),
      if (!message.isUser && onContinue != null)
        SwiftActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
            onContinue(message);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.arrow_right_square,
                size: 18,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(l10n.continueGeneration),
            ],
          ),
        ),
      if (onFork != null)
        SwiftActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
            onFork(message);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.arrow_branch,
                size: 18,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(l10n.forkConversation),
            ],
          ),
        ),
      if (onDelete != null)
        SwiftActionSheetAction(
          isDestructive: true,
          onPressed: () {
            Navigator.of(context).pop();
            onDelete(message);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.delete,
                size: 18,
                color: destructiveColor,
              ),
              const SizedBox(width: 8),
              Text(l10n.deleteMessage),
            ],
          ),
        ),
    ],
    cancelLabel: l10n.cancel,
  );
}

/// Inline previous/next variant switcher shown on regenerated assistant replies.
class MessageVariantControls extends StatelessWidget {
  const MessageVariantControls({
    super.key,
    required this.message,
    required this.brightness,
    this.onVariantChanged,
  });

  final Message message;
  final Brightness brightness;
  final void Function(Message message, int index)? onVariantChanged;

  @override
  Widget build(BuildContext context) {
    final variants = message.variants;
    if (variants.isEmpty) return const SizedBox.shrink();
    final rawIndex = message.activeVariantIndex;
    final current = rawIndex < 0
        ? 0
        : (rawIndex >= variants.length ? variants.length - 1 : rawIndex);
    final color = brightness == Brightness.dark
        ? CupertinoColors.systemGrey.darkColor
        : CupertinoColors.systemGrey;
    final disabledColor = brightness == Brightness.dark
        ? CupertinoColors.systemGrey4.darkColor
        : CupertinoColors.systemGrey4;

    Widget arrow(IconData icon, int target, bool enabled) {
      final canChange = enabled && onVariantChanged != null;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canChange ? () => onVariantChanged!(message, target) : null,
        child: SizedBox(
          width: 20,
          height: 20,
          child: Icon(icon, size: 14, color: canChange ? color : disabledColor),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        arrow(CupertinoIcons.chevron_left, current - 1, current > 0),
        Text(
          '${current + 1}/${variants.length}',
          style: TextStyle(fontSize: 12, height: 1.0, color: color),
        ),
        arrow(
          CupertinoIcons.chevron_right,
          current + 1,
          current < variants.length - 1,
        ),
      ],
    );
  }
}

/// 消息操作表顶部的 Token 用量明细卡片。
class MessageTokenUsageSheetHeader extends StatelessWidget {
  const MessageTokenUsageSheetHeader({super.key, required this.usage});

  final TokenUsage usage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = SwiftColors.isDark(context);
    final fill = isDark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.08)
        : const Color(0xFF000000).withValues(alpha: 0.045);
    final border = isDark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.14)
        : const Color(0xFF000000).withValues(alpha: 0.06);

    if (usage.isEstimated) {
      return Container(
        key: const ValueKey('message_sheet_token_usage'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: SwiftShape.decoration(
          radius: SwiftRadius.md,
          color: fill,
          side: BorderSide(color: border, width: 0.5),
        ),
        child: Row(
          children: [
            Icon(
              CupertinoIcons.chart_bar,
              size: 14,
              color: SwiftColors.labelSecondary(context),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.tokenUsageEstimatedTitle,
                style: SwiftTypography.footnote(
                  context,
                  color: SwiftColors.labelSecondary(context),
                ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              l10n.tokenUsageEstimatedCompact(
                formatTokenCount(usage.totalTokens),
              ),
              style: SwiftTypography.footnote(
                context,
                color: SwiftColors.label(context),
                tabularFigures: true,
              ).copyWith(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    final subdetails = formatTokenUsageSubdetails(l10n, usage);

    return Container(
      key: const ValueKey('message_sheet_token_usage'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: SwiftShape.decoration(
        radius: SwiftRadius.md,
        color: fill,
        side: BorderSide(color: border, width: 0.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.chart_bar,
                size: 13.5,
                color: SwiftColors.labelSecondary(context),
              ),
              const SizedBox(width: 5),
              Text(
                l10n.tokenUsageTitle,
                style: SwiftTypography.caption(
                  context,
                  color: SwiftColors.labelSecondary(context),
                ).copyWith(fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _TokenMetricColumn(
                  label: l10n.tokenUsageInputLabel,
                  value: formatTokenCount(usage.promptTokens),
                ),
              ),
              Container(
                width: 0.5,
                height: 24,
                color: SwiftColors.hairline(context),
              ),
              Expanded(
                child: _TokenMetricColumn(
                  label: l10n.tokenUsageOutputLabel,
                  value: formatTokenCount(usage.completionTokens),
                ),
              ),
              Container(
                width: 0.5,
                height: 24,
                color: SwiftColors.hairline(context),
              ),
              Expanded(
                child: _TokenMetricColumn(
                  label: l10n.tokenUsageTotalLabel,
                  value: formatTokenCount(usage.totalTokens),
                  highlight: true,
                ),
              ),
            ],
          ),
          if (subdetails != null) ...[
            const SizedBox(height: 6),
            Text(
              subdetails,
              textAlign: TextAlign.center,
              style: SwiftTypography.caption(
                context,
                color: SwiftColors.labelSecondary(context),
                tabularFigures: true,
              ).copyWith(fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class _TokenMetricColumn extends StatelessWidget {
  const _TokenMetricColumn({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SwiftTypography.subheadline(
            context,
            color: highlight
                ? SwiftColors.accent(context)
                : SwiftColors.label(context),
            weight: FontWeight.w600,
          ).copyWith(
            fontSize: 14,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SwiftTypography.caption(
            context,
            color: SwiftColors.labelSecondary(context),
          ).copyWith(fontSize: 11),
        ),
      ],
    );
  }
}
