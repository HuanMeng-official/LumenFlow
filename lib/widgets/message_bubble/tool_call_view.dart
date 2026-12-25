import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/message.dart';
import '../../utils/tool_call_presenter.dart';

/// 思考区里的一次工具调用，可展开查看参数与结果。
class MessageToolCallView extends StatefulWidget {
  const MessageToolCallView({
    super.key,
    required this.call,
    required this.l10n,
    required this.fallback,
  });

  final MessageToolCall call;
  final AppLocalizations l10n;
  final List<String> fallback;

  @override
  State<MessageToolCallView> createState() => _MessageToolCallViewState();
}

class _MessageToolCallViewState extends State<MessageToolCallView> {
  static const int _resultPreviewMaxLines = 12;
  static const int _resultPreviewMaxChars = 600;

  bool _expanded = false;
  bool _showFullResult = false;

  // 为过长的工具结果生成预览片段，避免在消息列表内嵌套纵向滚动容器抢占桌面滚轮。
  ({String text, bool truncated}) _formatResultPreview(String text) {
    final lines = text.split('\n');
    var truncated = false;
    var preview = text;
    if (lines.length > _resultPreviewMaxLines) {
      preview = lines.take(_resultPreviewMaxLines).join('\n');
      truncated = true;
    }
    if (preview.characters.length > _resultPreviewMaxChars) {
      preview = preview.characters
          .take(_resultPreviewMaxChars)
          .toString()
          .trimRight();
      truncated = true;
    }
    if (truncated) {
      preview = '$preview…';
    }
    return (text: preview, truncated: truncated);
  }

  @override
  Widget build(BuildContext context) {
    final call = widget.call;
    final l10n = widget.l10n;
    final brightness = CupertinoTheme.brightnessOf(context);
    final labelColor = brightness == Brightness.dark
        ? CupertinoColors.label.darkColor
        : CupertinoColors.label.color;
    final secondaryColor = CupertinoColors.systemGrey.resolveFrom(context);
    final result = call.result;
    final arguments = call.formattedArguments;
    final hasDetails = arguments.trim().isNotEmpty || result != null;
    final errorColor = CupertinoColors.systemRed.resolveFrom(context);
    final successColor = CupertinoColors.activeGreen.resolveFrom(context);
    final statusColor = call.isError ? errorColor : successColor;
    final monospaceFallback = [
      'SF Mono',
      'Courier',
      'monospace',
      ...widget.fallback,
    ];

    final presentation = describeToolCall(call, l10n);

    final headerRow = Row(
      children: [
        Icon(presentation.icon, size: 13.5, color: secondaryColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: presentation.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: labelColor,
                    fontFamilyFallback: widget.fallback,
                  ),
                ),
                if (presentation.summary != null &&
                    presentation.summary!.isNotEmpty)
                  TextSpan(
                    text: ' · ${presentation.summary!}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                      color: secondaryColor,
                      fontFamilyFallback: widget.fallback,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (call.running)
          const SwiftLoadingIndicator(size: 12, strokeWidth: 1.8)
        else
          Icon(
            call.isError
                ? CupertinoIcons.xmark_circle_fill
                : CupertinoIcons.checkmark_circle_fill,
            size: 14,
            color: statusColor,
          ),
      ],
    );

    if (!hasDetails) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: SwiftShape.decoration(
            radius: 10,
            color: SwiftGlassScope.cardFill(context),
            side: BorderSide(
              color: SwiftGlassScope.cardBorder(context),
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headerRow,
              if (call.running)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 2),
                  child: Text(
                    l10n.toolCallRunning,
                    style: TextStyle(fontSize: 12, color: secondaryColor),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: SwiftDisclosureGroup(
        isExpanded: _expanded,
        onChanged: (v) => setState(() => _expanded = v),
        radius: 10,
        backgroundColor: SwiftColors.surface(context),
        headerPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        contentPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        header: headerRow,
        content: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: SwiftShape.decoration(
            radius: 8,
            color: SwiftColors.fillSoft(context),
          ),
          child: SelectableRegion(
            selectionControls: cupertinoTextSelectionControls,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (presentation.showsRawNameInDetails) ...[
                  Text(
                    call.name,
                    style: TextStyle(
                      fontSize: 11,
                      color: secondaryColor,
                      fontFamily: 'JetBrains Mono',
                      fontFamilyFallback: monospaceFallback,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                if (arguments.trim().isNotEmpty) ...[
                  Text(
                    l10n.toolArguments,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    arguments,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: labelColor,
                      fontFamily: 'JetBrains Mono',
                      fontFamilyFallback: monospaceFallback,
                    ),
                  ),
                ],
                if (result != null) ...[
                  if (arguments.trim().isNotEmpty) const SizedBox(height: 8),
                  Text(
                    l10n.toolResult,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: call.isError ? errorColor : secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Builder(
                    builder: (context) {
                      final rawResult = result.isEmpty
                          ? l10n.toolResultEmpty
                          : result;
                      final preview = _formatResultPreview(rawResult);
                      final displayText =
                          _showFullResult || !preview.truncated
                          ? rawResult
                          : preview.text;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayText,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: call.isError ? errorColor : labelColor,
                              fontFamily: 'JetBrains Mono',
                              fontFamilyFallback: monospaceFallback,
                            ),
                          ),
                          if (preview.truncated) ...[
                            const SizedBox(height: 6),
                            SwiftPressable(
                              onPressed: () {
                                setState(() {
                                  _showFullResult = !_showFullResult;
                                });
                              },
                              radius: 6,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _showFullResult
                                        ? l10n.toolResultShowLess
                                        : l10n.toolResultShowMore,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: SwiftColors.accent(context),
                                      fontFamilyFallback: widget.fallback,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    _showFullResult
                                        ? CupertinoIcons.chevron_up
                                        : CupertinoIcons.chevron_down,
                                    size: 11,
                                    color: SwiftColors.accent(context),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
