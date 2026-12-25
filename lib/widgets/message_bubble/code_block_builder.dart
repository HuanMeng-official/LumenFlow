import 'dart:async';
import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../../utils/code_download.dart';
import '../../utils/code_highlight_theme.dart';
import '../../utils/file_save_utils.dart';
import '../../utils/svg_sanitizer.dart';
import 'rich_media_block.dart';

/// 自定义代码块构建器，用于在代码块右上角添加复制与下载按钮。
class CodeBlockBuilder extends MarkdownElementBuilder {
  final BuildContext context;
  final Brightness brightness;

  CodeBlockBuilder(this.context, this.brightness);

  @override
  bool isBlockElement() => true;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    dynamic element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    /*
     * 获取代码块内容，并去掉 Markdown 自带的末尾换行，
     * 否则渲染出来会多一个空行。
     */
    final codeContent = _getElementTextContent(element)
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceFirst(RegExp(r'\n+$'), '');
    final language = _getLanguage(element);

    if (language == 'mermaid') {
      return RichMediaCodeBlock(
        kind: RichMediaKind.mermaid,
        codeContent: codeContent,
        language: language,
        brightness: brightness,
      );
    }
    if (language == 'svg' ||
        (language == 'xml' && SvgSanitizer.looksLikeSvgCode(codeContent))) {
      return RichMediaCodeBlock(
        kind: RichMediaKind.svg,
        codeContent: codeContent,
        language: 'svg',
        brightness: brightness,
      );
    }

    return _CodeBlockWithCopyButton(
      codeContent: codeContent,
      language: language,
      brightness: brightness,
    );
  }

  String _getElementTextContent(dynamic element) {
    try {
      if (element is Map<String, dynamic>) {
        return element['textContent']?.toString() ?? '';
      }
      return (element.textContent as String?) ?? '';
    } catch (_) {
      return '';
    }
  }

  String _getLanguage(dynamic element) {
    try {
      final children = element.children;
      if (children is List) {
        for (final child in children) {
          if (child is! md.Element || child.tag != 'code') continue;
          final className = child.attributes['class'];
          if (className == null) continue;
          final match = RegExp(
            r'(?:language|lang)-([\w+#.-]+)',
          ).firstMatch(className);
          if (match != null) {
            return _normalizeLanguage(match.group(1)!);
          }
        }
      }
    } catch (_) {
      // Fall through to plain text.
    }
    return 'plaintext';
  }

  String _normalizeLanguage(String language) {
    const aliases = {
      'js': 'javascript',
      'ts': 'typescript',
      'py': 'python',
      'sh': 'bash',
      'shell': 'bash',
      'yml': 'yaml',
      'c++': 'cpp',
      'c#': 'cs',
      'objc': 'objectivec',
      'md': 'markdown',
      'mmd': 'mermaid',
      'txt': 'plaintext',
      'text': 'plaintext',
    };
    final normalized = language.toLowerCase();
    return aliases[normalized] ?? normalized;
  }
}

/// 独立 `<svg>...</svg>` 裸块渲染构建器，复用富媒体卡片（支持预览/源码/明暗画布/全屏/下载）。
class SvgBlockBuilder extends MarkdownElementBuilder {
  final BuildContext context;
  final Brightness brightness;

  SvgBlockBuilder(this.context, this.brightness);

  @override
  bool isBlockElement() => true;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    dynamic element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final rawSvg = (element.textContent as String?)?.trim() ?? '';
    if (rawSvg.isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: RichMediaCodeBlock(
        kind: RichMediaKind.svg,
        codeContent: rawSvg,
        language: 'svg',
        brightness: brightness,
      ),
    );
  }
}

class _CodeBlockWithCopyButton extends StatefulWidget {
  final String codeContent;
  final String language;
  final Brightness brightness;

  const _CodeBlockWithCopyButton({
    required this.codeContent,
    required this.language,
    required this.brightness,
  });

  @override
  State<_CodeBlockWithCopyButton> createState() =>
      _CodeBlockWithCopyButtonState();
}

class _CodeBlockWithCopyButtonState extends State<_CodeBlockWithCopyButton> {
  bool _isCopied = false;
  Timer? _copiedResetTimer;
  String? _cachedCode;
  String? _cachedLanguage;
  Brightness? _cachedBrightness;
  Locale? _cachedLocale;
  Widget? _cachedHighlightView;

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  Widget _buildCachedHighlightView(
    Brightness brightness,
    Locale? locale,
    List<String> cjkFallback,
  ) {
    if (_cachedHighlightView != null &&
        _cachedCode == widget.codeContent &&
        _cachedLanguage == widget.language &&
        _cachedBrightness == brightness &&
        _cachedLocale == locale) {
      return _cachedHighlightView!;
    }
    _cachedCode = widget.codeContent;
    _cachedLanguage = widget.language;
    _cachedBrightness = brightness;
    _cachedLocale = locale;
    return _cachedHighlightView = RepaintBoundary(
      child: HighlightView(
        widget.codeContent,
        language: widget.language,
        padding: EdgeInsets.zero,
        theme: codeHighlightTheme(brightness),
        textStyle: TextStyle(
          fontSize: 14.5,
          height: 1.45,
          fontFamily: 'JetBrains Mono',
          fontFamilyFallback: [
            'SF Mono',
            'Courier',
            'monospace',
            ...cjkFallback,
          ],
        ),
      ),
    );
  }

  Future<void> _copyCodeToClipboard() async {
    final l10n = AppLocalizations.of(context)!;

    try {
      await Clipboard.setData(ClipboardData(text: widget.codeContent));
      if (!mounted) return;

      setState(() {
        _isCopied = true;
      });

      _copiedResetTimer?.cancel();
      _copiedResetTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isCopied = false;
          });
        }
      });

      showSwiftToast(
        context,
        message: l10n.copySuccess,
        tone: SwiftToastTone.success,
      );
    } catch (error) {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: l10n.copyError(error.toString()),
        tone: SwiftToastTone.error,
        duration: const Duration(milliseconds: 2600),
      );
    }
  }

  Future<void> _downloadCode() async {
    final l10n = AppLocalizations.of(context)!;
    final extension = codeFileExtension(widget.language);
    final fileName = 'code_${DateTime.now().millisecondsSinceEpoch}.$extension';
    try {
      final result = await saveExportBytes(
        fileName: fileName,
        bytes: utf8.encode(widget.codeContent),
      );
      if (result.isCancelled || !mounted) return;
      _showActionAlert(l10n.downloadCodeSuccess, result.filePath);
    } catch (error) {
      if (mounted) {
        _showActionAlert(l10n.downloadCodeFailed, error.toString());
      }
    }
  }

  void _showActionAlert(String title, String message) {
    if (!mounted) return;
    showSwiftAlertDialog<void>(
      context: context,
      title: title,
      message: message,
      actions: [
        SwiftDialogAction(
          label: AppLocalizations.of(context)!.ok,
          isDefault: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final foreground = color ?? SwiftColors.labelSecondary(context);
    return SwiftPressable(
      onPressed: onTap,
      pressedScale: 0.94,
      radius: SwiftRadius.pill,
      enableHaptic: true,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Icon(
              icon,
              key: ValueKey(icon),
              size: 13.5,
              color: foreground,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: SwiftTypography.caption(
              context,
              color: foreground,
              tabularFigures: false,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = widget.brightness;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.maybeLocaleOf(context);
    final cjkFallback = cjkFontFallbackForLocale(locale);

    final isDark = brightness == Brightness.dark;
    return SwiftSquircleClip(
      radius: SwiftRadius.md,
      child: DecoratedBox(
        decoration: SwiftShape.decoration(
          radius: SwiftRadius.md,
          color: isDark
              ? const Color(0xFF161822).withValues(alpha: 0.76)
              : const Color(0xFFFFFFFF).withValues(alpha: 0.68),
          side: BorderSide(
            color: isDark
                ? const Color(0xFFFFFFFF).withValues(alpha: 0.12)
                : const Color(0xFFFFFFFF).withValues(alpha: 0.85),
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 顶部工具条：左侧语言名，右侧复制/下载，使用 SelectionContainer.disabled 防止被选区拦截。
            SelectionContainer.disabled(
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: SwiftColors.hairline(context),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      widget.language == 'plaintext' ? 'text' : widget.language,
                      style: SwiftTypography.caption(
                        context,
                        color: SwiftColors.labelSecondary(context),
                        tabularFigures: false,
                      ),
                    ),
                    const Spacer(),
                    _buildAction(
                      icon: _isCopied
                          ? CupertinoIcons.checkmark_alt
                          : CupertinoIcons.doc_on_clipboard,
                      label: _isCopied ? l10n.copied : l10n.copyCode,
                      onTap: _copyCodeToClipboard,
                      color: _isCopied ? SwiftColors.green(context) : null,
                    ),
                    const SizedBox(width: 2),
                    _buildAction(
                      icon: CupertinoIcons.arrow_down_to_line,
                      label: l10n.downloadCode,
                      onTap: _downloadCode,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: _buildCachedHighlightView(
                brightness,
                locale,
                cjkFallback,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
