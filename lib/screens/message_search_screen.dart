import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/message.dart';
import '../utils/app_theme.dart';

/// 在当前会话内搜索消息正文和思考内容（桌面端以居中 Spotlight 液态玻璃窗弹出，移动端为液态玻璃全屏页）。
class MessageSearchScreen extends StatefulWidget {
  final List<Message> messages;
  final bool embedded;

  const MessageSearchScreen({
    super.key,
    required this.messages,
    this.embedded = false,
  });

  @override
  State<MessageSearchScreen> createState() => _MessageSearchScreenState();
}

class _MessageSearchScreenState extends State<MessageSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  List<Message> _filteredResults = const [];
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MessageSearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.messages, widget.messages) &&
        _query.trim().isNotEmpty) {
      _filteredResults = _computeResults(_query);
    }
  }

  List<Message> _computeResults(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];
    return widget.messages.where((message) {
      final content = message.content.toLowerCase();
      if (content.contains(query)) return true;
      final reasoning = message.reasoningContent;
      if (reasoning != null && reasoning.isNotEmpty) {
        return reasoning.toLowerCase().contains(query);
      }
      return false;
    }).toList();
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();
    if (value.trim().isEmpty) {
      if (_query.isNotEmpty || _filteredResults.isNotEmpty) {
        setState(() {
          _query = '';
          _filteredResults = const [];
        });
      }
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      final nextResults = _computeResults(value);
      setState(() {
        _query = value;
        _filteredResults = nextResults;
      });
    });
  }

  Widget _buildSearchField(
    BuildContext context,
    AppLocalizations l10n,
    List<String> fontFallback,
  ) {
    return SwiftSearchBar(
      controller: _controller,
      autofocus: true,
      placeholder: l10n.searchMessages,
      height: 44,
      fontSize: 15,
      fontFamilyFallback: fontFallback,
      elevated: !widget.embedded,
      onChanged: _onQueryChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    if (widget.embedded) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _buildSearchField(context, l10n, fontFallback),
          ),
          Expanded(child: _buildResults(context, l10n, fontFallback)),
        ],
      );
    }

    return CupertinoPageScaffold(
      backgroundColor: SwiftColors.groupedCanvas(context),
      navigationBar: buildSwiftNavigationBar(
        context,
        middle: Text(l10n.searchMessages),
      ),
      child: DecoratedBox(
        decoration: SwiftColors.atmosphericDecoration(context),
        child: Builder(
          builder: (innerContext) {
            final topInset = MediaQuery.paddingOf(innerContext).top;
            final bottomInset = MediaQuery.paddingOf(innerContext).bottom;
            return Column(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTokens.chatMaxWidth,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, topInset + 14, 16, 8),
                      child: _buildSearchField(context, l10n, fontFallback),
                    ),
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
            );
          },
        ),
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

    final results = _filteredResults;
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
      separatorBuilder: (_, _) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
          child: Container(
            height: 0.5,
            margin: const EdgeInsets.only(left: 44),
            color: AppTokens.separator(context),
          ),
        ),
      ),
      itemBuilder: (context, index) {
        final message = results[index];
        final snippet = message.content.trim().isNotEmpty
            ? message.content.trim()
            : (message.reasoningContent ?? '').trim();

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
            child: SwiftPressable(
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
            ),
          ),
        );
      },
    );
  }
}
