import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/message.dart';
import '../utils/app_theme.dart';

/// 在当前会话内搜索消息正文和思考内容。
class MessageSearchScreen extends StatefulWidget {
  final List<Message> messages;

  const MessageSearchScreen({super.key, required this.messages});

  @override
  State<MessageSearchScreen> createState() => _MessageSearchScreenState();
}

class _MessageSearchScreenState extends State<MessageSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Message> get _results {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return const [];
    return widget.messages.where((message) {
      final content = message.content.toLowerCase();
      final reasoning = (message.reasoningContent ?? '').toLowerCase();
      return content.contains(query) || reasoning.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    return CupertinoPageScaffold(
      backgroundColor: SwiftColors.canvas(context),
      navigationBar: buildSwiftNavigationBar(
        context,
        middle: Text(l10n.searchMessages),
      ),
      child: Builder(
        builder: (innerContext) {
          final topInset = MediaQuery.paddingOf(innerContext).top;
          final bottomInset = MediaQuery.paddingOf(innerContext).bottom;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTokens.chatMaxWidth,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, topInset + 12, 16, 6),
                    child: CupertinoSearchTextField(
                      controller: _controller,
                      autofocus: true,
                      placeholder: l10n.searchMessages,
                      backgroundColor: AppTokens.fill(context),
                      borderRadius: BorderRadius.circular(10),
                      style: TextStyle(
                        fontSize: 15,
                        fontFamilyFallback: fontFallback,
                        color: AppTokens.label(context),
                      ),
                      placeholderStyle: TextStyle(
                        fontSize: 15,
                        fontFamilyFallback: fontFallback,
                        color: AppTokens.labelTertiary(context),
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                  Expanded(
                    child: _buildResults(
                      context,
                      l10n,
                      fontFallback,
                      bottomInset: bottomInset,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    AppLocalizations l10n,
    List<String> fontFallback, {
    double bottomInset = 0,
  }) {
    if (_query.trim().isEmpty) {
      return Center(
        child: Text(
          l10n.messageSearchHint,
          style: TextStyle(
            fontSize: 14.5,
            fontFamilyFallback: fontFallback,
            color: AppTokens.labelSecondary(context),
          ),
        ),
      );
    }

    final results = _results;
    if (results.isEmpty) {
      return Center(
        child: Text(
          l10n.messageSearchNoResults,
          style: TextStyle(
            fontSize: 14.5,
            fontFamilyFallback: fontFallback,
            color: AppTokens.labelSecondary(context),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset),
      itemCount: results.length,
      separatorBuilder: (_, _) => Container(
        height: 0.5,
        margin: const EdgeInsets.only(left: 44),
        color: AppTokens.separator(context),
      ),
      itemBuilder: (context, index) {
        final message = results[index];
        final snippet = message.content.trim().isNotEmpty
            ? message.content.trim()
            : (message.reasoningContent ?? '').trim();

        return SwiftPressable(
          onPressed: () => Navigator.pop(context, message.id),
          radius: SwiftRadius.sm,
          pressedScale: 0.985,
          enableHaptic: true,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: message.isUser
                      ? SwiftColors.accentFill(context)
                      : SwiftColors.fill(context),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  message.isUser
                      ? CupertinoIcons.person_fill
                      : CupertinoIcons.chat_bubble_text,
                  size: 15,
                  color: message.isUser
                      ? SwiftColors.accent(context)
                      : SwiftColors.labelSecondary(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      snippet,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.4,
                        fontFamilyFallback: fontFallback,
                        color: SwiftColors.label(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${message.isUser ? l10n.user : l10n.aiAssistant} · '
                      '${DateFormat('MM-dd HH:mm').format(message.timestamp)}',
                      style: SwiftTypography.caption(
                        context,
                        color: SwiftColors.labelTertiary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
