import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../models/message.dart';
import '../../utils/code_highlight_theme.dart';

TextStyle _codeFallback(TextStyle style, List<String> cjkFallback) {
  return style.copyWith(
    fontFamily: 'JetBrains Mono',
    fontFamilyFallback: ['SF Mono', 'Courier', 'monospace', ...cjkFallback],
  );
}

TableBorder _markdownTableBorder(Brightness brightness) {
  return TableBorder.all(
    color: brightness == Brightness.dark
        ? CupertinoColors.systemGrey4.darkColor
        : CupertinoColors.systemGrey4.color,
    width: 0.5,
  );
}

/// Builds the [MarkdownStyleSheet] for the collapsible reasoning section.
MarkdownStyleSheet buildReasoningMarkdownStyleSheet({
  required BuildContext context,
  required Brightness brightness,
  required ThemeData materialTheme,
  required List<String> cjkFallback,
}) {
  final reasoningTableTextColor = brightness == Brightness.dark
      ? CupertinoColors.systemGrey2.darkColor
      : CupertinoColors.systemGrey.color;
  final bodyStyle = materialTheme.textTheme.bodyMedium!;

  return MarkdownStyleSheet(
    p: bodyStyle.copyWith(
      fontSize: 13,
      height: 1.6,
      color: SwiftColors.labelSecondary(context),
    ),
    code: _codeFallback(
      inlineCodeStyle(brightness: brightness, fontSize: 12),
      cjkFallback,
    ),
    codeblockPadding: const EdgeInsets.all(12),
    codeblockDecoration: BoxDecoration(
      color: brightness == Brightness.dark
          ? const Color(0xFF1A1A1F)
          : const Color(0xFFF6F7FA),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: SwiftColors.hairline(context),
        width: 0.5,
      ),
    ),
    blockquote: bodyStyle.copyWith(
      fontSize: 13,
      fontStyle: FontStyle.italic,
      color: SwiftColors.labelSecondary(context),
    ),
    tableHead: bodyStyle.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: reasoningTableTextColor,
    ),
    tableBody: bodyStyle.copyWith(
      fontSize: 13,
      color: reasoningTableTextColor,
    ),
    tableBorder: _markdownTableBorder(brightness),
    blockquoteDecoration: BoxDecoration(
      color: SwiftColors.fillSoft(context),
      borderRadius: BorderRadius.circular(6),
      border: Border(
        left: BorderSide(
          color: SwiftColors.accent(context),
          width: 2.5,
        ),
      ),
    ),
    blockquotePadding: const EdgeInsets.only(
      left: 12,
      top: 6,
      bottom: 6,
      right: 6,
    ),
  );
}

/// Builds the [MarkdownStyleSheet] for primary user/assistant message bodies.
MarkdownStyleSheet buildMessageMarkdownStyleSheet({
  required BuildContext context,
  required Message message,
  required Brightness brightness,
  required ThemeData materialTheme,
  required List<String> cjkFallback,
}) {
  final isDark = brightness == Brightness.dark;
  final isUser = message.isUser;
  final isError = message.status == MessageStatus.error;

  final assistantTableTextColor = isDark
      ? CupertinoColors.label.darkColor
      : CupertinoColors.label.color;
  final primaryTextColor = isUser
      ? CupertinoColors.white
      : (isError
            ? (isDark
                  ? CupertinoColors.systemRed.darkColor
                  : CupertinoColors.systemRed.color)
            : assistantTableTextColor);

  final bodyStyle = materialTheme.textTheme.bodyMedium!;
  TextStyle headingStyle(double fontSize) => bodyStyle.copyWith(
    color: primaryTextColor,
    fontSize: fontSize,
    fontWeight: FontWeight.bold,
    height: 1.5,
  );

  return MarkdownStyleSheet(
    p: bodyStyle.copyWith(
      color: primaryTextColor,
      fontSize: 16,
      height: 1.5,
    ),
    code: _codeFallback(
      inlineCodeStyle(
        brightness: brightness,
        fontSize: 15,
        onUserBubble: isUser,
      ),
      cjkFallback,
    ),
    codeblockPadding: const EdgeInsets.all(16),
    codeblockDecoration: BoxDecoration(
      color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF6F8FA),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: isDark ? const Color(0xFF404040) : const Color(0xFFD0D7DE),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: isDark
              ? CupertinoColors.black.withAlpha(120)
              : CupertinoColors.systemGrey.withAlpha(40),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    h1: headingStyle(24),
    h2: headingStyle(22),
    h3: headingStyle(20),
    h4: headingStyle(18),
    h5: headingStyle(16),
    h6: headingStyle(16),
    a: bodyStyle.copyWith(
      color: isUser ? CupertinoColors.white : SwiftColors.accent(context),
      fontSize: 16,
      decoration: TextDecoration.underline,
      height: 1.5,
    ),
    blockquote: bodyStyle.copyWith(
      color: isUser
          ? CupertinoColors.white
          : (isError ? CupertinoColors.systemRed : CupertinoColors.systemGrey),
      fontSize: 16,
      fontStyle: FontStyle.italic,
      height: 1.5,
    ),
    tableHead: bodyStyle.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: isUser ? CupertinoColors.white : assistantTableTextColor,
    ),
    tableBody: bodyStyle.copyWith(
      fontSize: 16,
      color: isUser ? CupertinoColors.white : assistantTableTextColor,
    ),
    tableBorder: _markdownTableBorder(brightness),
    blockquoteDecoration: BoxDecoration(
      color: isUser
          ? (isDark
                ? CupertinoColors.systemGrey6.darkColor
                : CupertinoColors.systemGrey6.color)
          : (isDark
                ? CupertinoColors.systemGrey5.darkColor
                : CupertinoColors.systemGrey5.color),
      borderRadius: BorderRadius.circular(4),
      border: Border(
        left: BorderSide(
          color: isUser
              ? SwiftColors.accent(context)
              : CupertinoColors.systemGrey,
          width: 4,
        ),
      ),
    ),
    blockquotePadding: const EdgeInsets.only(
      left: 16,
      top: 8,
      bottom: 8,
      right: 8,
    ),
    listBullet: TextStyle(
      color: primaryTextColor,
      fontSize: 16,
      height: 1.5,
    ),
  );
}
