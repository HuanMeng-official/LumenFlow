import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter/services.dart';
import 'package:markdown/markdown.dart' as md;

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/message.dart';
import '../models/attachment.dart';
import '../models/prompt_preset.dart';
import '../models/token_usage.dart';
import '../models/user_profile.dart';
import '../screens/image_preview_screen.dart';
import '../services/settings_service.dart';
import '../utils/app_theme.dart';
import '../utils/code_download.dart';
import '../utils/code_highlight_theme.dart';
import '../utils/file_save_utils.dart';
import '../utils/markdown_math.dart';
import '../utils/platform_utils.dart';
import '../utils/reasoning_duration.dart';
import '../utils/token_usage_formatter.dart';
import '../utils/tool_call_presenter.dart';
import 'avatar_widget.dart';
import 'computer_use_preview_card.dart';
import 'preset_avatar.dart';

/// 自定义代码块构建器，用于在代码块右上角添加复制按钮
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

    // 创建带有复制按钮的代码块
    return _CodeBlockWithCopyButton(
      codeContent: codeContent,
      language: language,
      brightness: brightness,
    );
  }

  String _getElementTextContent(dynamic element) {
    // 尝试通过反射获取textContent属性
    try {
      // 如果element有textContent属性，直接使用
      if (element is Map<String, dynamic>) {
        return element['textContent']?.toString() ?? '';
      }

      // 尝试通过dynamic调用
      return (element.textContent as String?) ?? '';
    } catch (e) {
      // 如果无法获取textContent，返回空字符串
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
          final match = RegExp(r'(?:language|lang)-([\w+#.-]+)')
              .firstMatch(className);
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
      'txt': 'plaintext',
      'text': 'plaintext',
    };
    final normalized = language.toLowerCase();
    return aliases[normalized] ?? normalized;
  }
}

// 带有复制按钮的代码块组件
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
      __CodeBlockWithCopyButtonState();
}

class __CodeBlockWithCopyButtonState extends State<_CodeBlockWithCopyButton> {
  bool _isCopied = false;
  String? _cachedCode;
  String? _cachedLanguage;
  Brightness? _cachedBrightness;
  Locale? _cachedLocale;
  Widget? _cachedHighlightView;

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

      // 3秒后重置复制状态
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isCopied = false;
          });
        }
      });

      // 显示成功提示
      _showCopySuccessToast(l10n.copySuccess);
    } catch (error) {
      if (!mounted) return;
      // 显示错误提示
      _showCopyErrorToast(l10n.copyError(error.toString()));
    }
  }

  void _showCopySuccessToast(String message) {
    if (!mounted) return;
    showSwiftToast(
      context,
      message: message,
      tone: SwiftToastTone.success,
    );
  }

  void _showCopyErrorToast(String message) {
    if (!mounted) return;
    showSwiftToast(
      context,
      message: message,
      tone: SwiftToastTone.error,
      duration: const Duration(milliseconds: 2600),
    );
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
      _showActionToast(l10n.downloadCodeSuccess, result.filePath);
    } catch (error) {
      if (mounted) {
        _showActionToast(l10n.downloadCodeFailed, error.toString());
      }
    }
  }

  void _showActionToast(String title, String message) {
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
    final foreground =
        color ?? SwiftColors.labelSecondary(context);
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
            // 顶部工具条：左侧语言名，右侧复制/下载，避免遮住单行代码。
            Container(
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

class MessageBubble extends StatefulWidget {
  final Message message;
  final UserProfile? userProfile; // 外部传入的用户信息，避免重复加载
  final PromptPreset? activePreset;
  final String? activeStageId;
  final String? assistantName;
  final bool autoExpandThinking;
  final Function(Message message)? onEdit;
  final Function(Message message)? onRegenerate;
  final Function(Message message)? onResubmit;
  final Function(Message message, int index)? onVariantChanged;
  final Function(Message message)? onDelete;
  final Function(Message message)? onContinue;
  final Function(Message message)? onFork;
  final VoidCallback? onTakeControl;

  const MessageBubble({
    super.key,
    required this.message,
    this.userProfile,
    this.activePreset,
    this.activeStageId,
    this.assistantName,
    this.autoExpandThinking = SettingsService.defaultAutoExpandThinking,
    this.onEdit,
    this.onRegenerate,
    this.onResubmit,
    this.onVariantChanged,
    this.onDelete,
    this.onContinue,
    this.onFork,
    this.onTakeControl,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

/*
 * 消息气泡状态，支持缓存机制
 *
 * 使用 AutomaticKeepAliveClientMixin 确保滚动时 widget 不会被销毁
 * 避免重复渲染 Markdown 和重新加载用户头像
 */
class _MessageBubbleState extends State<MessageBubble>
    with AutomaticKeepAliveClientMixin {
  bool _isReasoningExpanded = false;
  bool _userToggledReasoning = false;
  List<MessageToolCall>? _cachedToolCallsSource;
  List<ComputerUsePreviewFrame> _cachedComputerUseFrames =
      const <ComputerUsePreviewFrame>[];

  List<ComputerUsePreviewFrame> _resolveComputerUseFrames(
    List<MessageToolCall> toolCalls,
  ) {
    if (widget.message.isUser || toolCalls.isEmpty) {
      _cachedToolCallsSource = toolCalls;
      _cachedComputerUseFrames = const <ComputerUsePreviewFrame>[];
      return _cachedComputerUseFrames;
    }
    if (identical(_cachedToolCallsSource, toolCalls)) {
      return _cachedComputerUseFrames;
    }
    _cachedToolCallsSource = toolCalls;
    _cachedComputerUseFrames = ComputerUsePreviewFrame.extractFromToolCalls(
      toolCalls,
    );
    return _cachedComputerUseFrames;
  }

  @override
  void initState() {
    final hasReasoningOrTools =
        (widget.message.reasoningContent?.isNotEmpty ?? false) ||
        widget.message.toolCalls.isNotEmpty;
    _isReasoningExpanded = widget.autoExpandThinking && hasReasoningOrTools;
    super.initState();
  }

  // 使用外部传入的用户配置，避免每个气泡重复加载
  UserProfile? get _userProfile => widget.userProfile;

  // 复制消息到剪贴板
  Future<void> _copyMessageToClipboard() async {
    final l10n = AppLocalizations.of(context)!;

    try {
      // 构建要复制的文本内容
      String textToCopy = widget.message.content;

      // 如果有思考链内容，也一并复制
      if (widget.message.reasoningContent != null &&
          widget.message.reasoningContent!.isNotEmpty) {
        textToCopy = '${widget.message.reasoningContent}\n\n$textToCopy';
      }

      // 复制到剪贴板
      await Clipboard.setData(ClipboardData(text: textToCopy));

      // 显示成功提示
      if (mounted) {
        _showCopySuccessToast(l10n.copySuccess);
      }
    } catch (error) {
      // 显示错误提示
      if (mounted) {
        _showCopyErrorToast(l10n.copyError(error.toString()));
      }
    }
  }

  // 显示消息操作菜单
  void _showMessageMenu() {
    final l10n = AppLocalizations.of(context)!;
    final displayUsage = resolveDisplayTokenUsage(widget.message);

    final primaryColor = SwiftColors.accent(context);
    final destructiveColor = SwiftColors.red(context);
    showSwiftActionSheet<void>(
      context: context,
      title: l10n.messageOptions,
      message: widget.message.isUser ? l10n.editMessageHint : null,
      header: displayUsage != null
          ? _TokenUsageSheetHeader(usage: displayUsage)
          : null,
      actions: [
        SwiftActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
            _copyMessageToClipboard();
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
        if (widget.message.isUser && widget.onEdit != null)
          SwiftActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onEdit!(widget.message);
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
        if (widget.message.isUser && widget.onResubmit != null)
          SwiftActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onResubmit!(widget.message);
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
        if (!widget.message.isUser && widget.onRegenerate != null)
          SwiftActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onRegenerate!(widget.message);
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
        if (!widget.message.isUser && widget.onContinue != null)
          SwiftActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onContinue!(widget.message);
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
        if (widget.onFork != null)
          SwiftActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onFork!(widget.message);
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
        if (widget.onDelete != null)
          SwiftActionSheetAction(
            isDestructive: true,
            onPressed: () {
              Navigator.of(context).pop();
              widget.onDelete!(widget.message);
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

  // 显示复制成功提示
  void _showCopySuccessToast(String message) {
    if (!mounted) return;
    showSwiftToast(
      context,
      message: message,
      tone: SwiftToastTone.success,
    );
  }

  // 显示复制错误提示
  void _showCopyErrorToast(String message) {
    if (!mounted) return;
    showSwiftToast(
      context,
      message: message,
      tone: SwiftToastTone.error,
      duration: const Duration(milliseconds: 2600),
    );
  }

  @override
  bool get wantKeepAlive => _isReasoningExpanded;

  @override
  void didUpdateWidget(covariant MessageBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hadReasoningOrTools =
        (oldWidget.message.reasoningContent?.isNotEmpty ?? false) ||
        oldWidget.message.toolCalls.isNotEmpty;
    final hasReasoningOrTools =
        (widget.message.reasoningContent?.isNotEmpty ?? false) ||
        widget.message.toolCalls.isNotEmpty;

    if (widget.autoExpandThinking && !_userToggledReasoning) {
      if ((!hadReasoningOrTools && hasReasoningOrTools) ||
          (oldWidget.message.toolCalls.isEmpty &&
              widget.message.toolCalls.isNotEmpty)) {
        _isReasoningExpanded = true;
        updateKeepAlive();
      }
    }

    if (oldWidget.autoExpandThinking != widget.autoExpandThinking &&
        !_userToggledReasoning &&
        hasReasoningOrTools) {
      _isReasoningExpanded = widget.autoExpandThinking;
      updateKeepAlive();
    }
  }

  Widget _buildAttachment(Attachment attachment, Brightness brightness) {
    final isImage = attachment.type == AttachmentType.image;
    final hasLocalFile =
        attachment.filePath != null && attachment.filePath!.isNotEmpty;

    final isDark = brightness == Brightness.dark;
    final onUser = widget.message.isUser;

    if (!onUser && isImage && hasLocalFile) {
      return _buildGeneratedImageCard(attachment, isDark);
    }

    final card = Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: SwiftShape.decoration(
        radius: SwiftRadius.md,
        color: onUser
            ? CupertinoColors.white.withValues(alpha: 0.18)
            : (isDark
                ? const Color(0xFFFFFFFF).withValues(alpha: 0.08)
                : const Color(0xFFFFFFFF).withValues(alpha: 0.64)),
        side: BorderSide(
          color: onUser
              ? CupertinoColors.white.withValues(alpha: 0.32)
              : (isDark
                  ? const Color(0xFFFFFFFF).withValues(alpha: 0.14)
                  : const Color(0xFFFFFFFF).withValues(alpha: 0.85)),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          if (isImage && hasLocalFile)
            _buildImageThumbnail(attachment.filePath!, brightness)
          else
            Container(
              width: 36,
              height: 36,
              decoration: SwiftShape.decoration(
                radius: 9,
                color: onUser
                    ? CupertinoColors.white.withValues(alpha: 0.16)
                    : SwiftColors.fillSoft(context),
              ),
              child: Icon(
                _getAttachmentIcon(attachment.type),
                size: 18,
                color: onUser
                    ? CupertinoColors.white
                    : SwiftColors.labelSecondary(context),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.fileName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: onUser
                        ? CupertinoColors.white
                        : SwiftColors.label(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (attachment.fileSize != null)
                  Text(
                    _formatFileSize(attachment.fileSize!),
                    style: TextStyle(
                      fontSize: 12,
                      color: onUser
                          ? CupertinoColors.white.withValues(alpha: 0.78)
                          : SwiftColors.labelSecondary(context),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    if (isImage && hasLocalFile) {
      return SwiftPressable(
        onPressed: () => _showImagePreview(attachment.filePath!),
        radius: SwiftRadius.md,
        pressedScale: 0.98,
        child: card,
      );
    }
    return card;
  }

  Widget _buildVariantControls(Brightness brightness) {
    final variants = widget.message.variants;
    final rawIndex = widget.message.activeVariantIndex;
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
      final canChange = enabled && widget.onVariantChanged != null;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canChange
            ? () => widget.onVariantChanged!(widget.message, target)
            : null,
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

  Widget _buildMessageOptionsButton(Brightness brightness) {
    final color = widget.message.isUser
        ? CupertinoColors.white.withValues(alpha: 0.85)
        : SwiftColors.labelSecondary(context);

    return SwiftPressable(
      onPressed: _showMessageMenu,
      pressedScale: 0.90,
      radius: 6,
      enableHaptic: true,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Icon(CupertinoIcons.ellipsis, size: 15, color: color),
    );
  }

  Widget _buildGeneratedImageCard(Attachment attachment, bool isDark) {
    final filePath = attachment.filePath!;
    final pixelWidth = (380 * MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(512, 1280);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 420),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SwiftRadius.lg),
            border: Border.all(
              color: isDark
                  ? CupertinoColors.white.withValues(alpha: 0.14)
                  : CupertinoColors.black.withValues(alpha: 0.08),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: CupertinoColors.black.withValues(
                  alpha: isDark ? 0.32 : 0.10,
                ),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: SwiftSquircleClip(
            radius: SwiftRadius.lg,
            child: Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showImagePreview(filePath),
                  child: Image.file(
                    File(filePath),
                    fit: BoxFit.contain,
                    cacheWidth: pixelWidth,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 240,
                        height: 160,
                        alignment: Alignment.center,
                        color: SwiftColors.fillSoft(context),
                        child: Icon(
                          CupertinoIcons.photo,
                          size: 28,
                          color: SwiftColors.labelSecondary(context),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: SwiftMaterialSurface(
                    tier: SwiftMaterialTier.elevated,
                    radius: SwiftRadius.pill,
                    showBorder: true,
                    showShadow: true,
                    child: SwiftPressable(
                      onPressed: () => _saveGeneratedImage(attachment),
                      radius: SwiftRadius.pill,
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        CupertinoIcons.arrow_down_to_line,
                        size: 14.5,
                        color: SwiftColors.label(context),
                      ),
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

  Future<void> _saveGeneratedImage(Attachment attachment) async {
    final filePath = attachment.filePath;
    if (filePath == null || filePath.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      final bytes = await File(filePath).readAsBytes();
      final result = await saveExportBytes(
        fileName: attachment.fileName,
        bytes: bytes,
      );
      if (!mounted || result.isCancelled) return;
      showSwiftToast(
        context,
        message: l10n.exportSaved,
        tone: SwiftToastTone.success,
      );
    } catch (_) {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: l10n.saveFailed,
        tone: SwiftToastTone.error,
      );
    }
  }

  Widget _buildImageThumbnail(String filePath, Brightness brightness) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: widget.message.isUser
              ? SwiftColors.accent(context).withValues(alpha: 0.3)
              : (brightness == Brightness.dark
                    ? CupertinoColors.systemGrey4.darkColor
                    : CupertinoColors.systemGrey4.color),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(filePath),
          fit: BoxFit.cover,
          cacheWidth: 96, // 2x for retina displays
          cacheHeight: 96,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              alignment: Alignment.center,
              child: Icon(
                _getAttachmentIcon(AttachmentType.image),
                size: 20,
                color: widget.message.isUser
                    ? SwiftColors.accent(context)
                    : (brightness == Brightness.dark
                          ? CupertinoColors.systemGrey.darkColor
                          : CupertinoColors.systemGrey.color),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showImagePreview(String filePath) {
    if (useWideLayout(MediaQuery.sizeOf(context))) {
      final l10n = AppLocalizations.of(context)!;
      showSwiftModalWindow<void>(
        context: context,
        title: l10n.imagePreview,
        maxWidth: 860,
        maxHeight: 660,
        builder: (_) => ImagePreviewScreen(
          imagePath: filePath,
          embedded: true,
        ),
      );
      return;
    }
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (context) => ImagePreviewScreen(imagePath: filePath),
      ),
    );
  }

  IconData _getAttachmentIcon(AttachmentType type) {
    switch (type) {
      case AttachmentType.image:
        return CupertinoIcons.photo;
      case AttachmentType.document:
        return CupertinoIcons.doc;
      case AttachmentType.audio:
        return CupertinoIcons.music_note;
      case AttachmentType.video:
        return CupertinoIcons.videocam;
      case AttachmentType.other:
        return CupertinoIcons.paperclip;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // 必须调用，支持 AutomaticKeepAliveClientMixin

    final l10n = AppLocalizations.of(context)!;
    final Brightness brightness = CupertinoTheme.of(context).brightness!;
    final cjkFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );
    final materialTheme = Theme.of(context);
    final assistantTableTextColor = brightness == Brightness.dark
        ? CupertinoColors.label.darkColor
        : CupertinoColors.label.color;
    final reasoningTableTextColor = brightness == Brightness.dark
        ? CupertinoColors.systemGrey2.darkColor
        : CupertinoColors.systemGrey.color;
    final markdownTableBorder = TableBorder.all(
      color: brightness == Brightness.dark
          ? CupertinoColors.systemGrey4.darkColor
          : CupertinoColors.systemGrey4.color,
      width: 0.5,
    );
    final hasReasoning =
        widget.message.reasoningContent != null &&
        widget.message.reasoningContent!.isNotEmpty;
    final hasRunningToolCalls = widget.message.toolCalls.any(
      (call) => call.running,
    );
    final isActivelyReasoning =
        widget.message.status == MessageStatus.sending &&
        hasReasoning &&
        widget.message.content.isEmpty &&
        !hasRunningToolCalls;
    final toolCalls = widget.message.toolCalls;
    final hasToolCalls = toolCalls.isNotEmpty;
    final computerUseFrames = _resolveComputerUseFrames(toolCalls);

    TextStyle codeFallback(TextStyle style) {
      return style.copyWith(
        fontFamily: 'JetBrains Mono',
        fontFamilyFallback: ['SF Mono', 'Courier', 'monospace', ...cjkFallback],
      );
    }

    // 根据消息类型和主题确定选择颜色
    final selectionColor = widget.message.isUser
        ? CupertinoColors.white.withValues(alpha: 0.4)
        : SwiftColors.accent(context).withValues(alpha: 0.35);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onLongPress: _showMessageMenu,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: widget.message.isUser
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  crossAxisAlignment: widget.message.isUser
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Theme(
                        data: materialTheme.copyWith(
                          textTheme: materialTheme.textTheme.apply(
                            fontFamilyFallback: cjkFallback,
                          ),
                          textSelectionTheme: TextSelectionThemeData(
                            selectionColor: selectionColor,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!widget.message.isUser)
                              _buildAssistantByline(context, l10n),
                            Container(
                              constraints: widget.message.isUser
                                  ? BoxConstraints(
                                      maxWidth: math.min(
                                        MediaQuery.sizeOf(context).width * 0.75,
                                        560,
                                      ),
                                    )
                                  : null,
                              padding: widget.message.isUser
                                  ? const EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 11,
                                    )
                                  : EdgeInsets.zero,
                              decoration: widget.message.isUser
                                  ? SwiftShape.decoration(
                                      radius: AppTokens.radiusBubble,
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          SwiftColors.accent(context),
                                          Color.lerp(
                                            SwiftColors.accent(context),
                                            const Color(0xFF000000),
                                            0.16,
                                          )!,
                                        ],
                                      ),
                                      shadows: [
                                        BoxShadow(
                                          color: SwiftColors.accent(context)
                                              .withValues(alpha: 0.22),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    )
                                  : null,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!widget.message.isUser &&
                                      (hasReasoning || hasToolCalls))
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: SwiftDisclosureGroup(
                                        isExpanded: _isReasoningExpanded,
                                        onChanged: (expanded) {
                                          setState(() {
                                            _userToggledReasoning = true;
                                            _isReasoningExpanded = expanded;
                                          });
                                          updateKeepAlive();
                                        },
                                        radius: SwiftRadius.md,
                                        header: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              hasReasoning
                                                  ? CupertinoIcons.lightbulb
                                                  : CupertinoIcons.wrench,
                                              size: 14.5,
                                              color: SwiftColors.accent(
                                                context,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                hasReasoning
                                                    ? formatReasoningHeaderLabel(
                                                        l10n,
                                                        durationMs: widget
                                                            .message
                                                            .reasoningDurationMs,
                                                        isThinking:
                                                            isActivelyReasoning,
                                                      )
                                                    : l10n.toolCallsLabel,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    SwiftTypography.subheadline(
                                                      context,
                                                      color: SwiftColors
                                                          .labelSecondary(
                                                            context,
                                                          ),
                                                      weight: FontWeight.w500,
                                                    ),
                                              ),
                                            ),
                                            if (hasRunningToolCalls ||
                                                isActivelyReasoning) ...[
                                              const SizedBox(width: 8),
                                              const SwiftLoadingIndicator(
                                                size: 12,
                                                strokeWidth: 1.8,
                                              ),
                                            ],
                                          ],
                                        ),
                                        contentBuilder: (context) => Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (hasToolCalls)
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  bottom: hasReasoning ? 8 : 0,
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    for (var i = 0;
                                                        i < toolCalls.length;
                                                        i++)
                                                      _ToolCallView(
                                                        key: ValueKey(
                                                          '${toolCalls[i].id}_$i',
                                                        ),
                                                        call: toolCalls[i],
                                                        l10n: l10n,
                                                        fallback: cjkFallback,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            if (hasReasoning)
                                              Container(
                                                padding: const EdgeInsets.only(
                                                  left: 10,
                                                ),
                                                decoration: BoxDecoration(
                                                  border: Border(
                                                    left: BorderSide(
                                                      color:
                                                          SwiftColors.hairline(
                                                            context,
                                                          ),
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                ),
                                                child: SelectableRegion(
                                                  selectionControls:
                                                      cupertinoTextSelectionControls,
                                                  child: MathMarkdownBody(
                                                    data: widget
                                                        .message
                                                        .reasoningContent!,
                                                    builders: {
                                                      'pre': CodeBlockBuilder(
                                                        context,
                                                        brightness,
                                                      ),
                                                    },
                                                    styleSheet:
                                                        MarkdownStyleSheet(
                                                          p: materialTheme
                                                              .textTheme
                                                              .bodyMedium!
                                                              .copyWith(
                                                                fontSize: 13,
                                                                height: 1.6,
                                                                color: SwiftColors
                                                                    .labelSecondary(
                                                                      context,
                                                                    ),
                                                              ),
                                                          code: codeFallback(
                                                            inlineCodeStyle(
                                                              brightness:
                                                                  brightness,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                          codeblockPadding:
                                                              const EdgeInsets.all(
                                                                12,
                                                              ),
                                                          codeblockDecoration:
                                                              BoxDecoration(
                                                                color:
                                                                    brightness ==
                                                                        Brightness
                                                                            .dark
                                                                    ? const Color(
                                                                        0xFF1A1A1F,
                                                                      )
                                                                    : const Color(
                                                                        0xFFF6F7FA,
                                                                      ),
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      10,
                                                                    ),
                                                                border: Border.all(
                                                                  color: SwiftColors
                                                                      .hairline(
                                                                        context,
                                                                      ),
                                                                  width: 0.5,
                                                                ),
                                                              ),
                                                          blockquote:
                                                              materialTheme
                                                                  .textTheme
                                                                  .bodyMedium!
                                                                  .copyWith(
                                                                    fontSize:
                                                                        13,
                                                                    fontStyle:
                                                                        FontStyle
                                                                            .italic,
                                                                    color: SwiftColors
                                                                        .labelSecondary(
                                                                          context,
                                                                        ),
                                                                  ),
                                                          tableHead:
                                                              materialTheme
                                                                  .textTheme
                                                                  .bodyMedium!
                                                                  .copyWith(
                                                                    fontSize:
                                                                        13,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color:
                                                                        reasoningTableTextColor,
                                                                  ),
                                                          tableBody:
                                                              materialTheme
                                                                  .textTheme
                                                                  .bodyMedium!
                                                                  .copyWith(
                                                                    fontSize:
                                                                        13,
                                                                    color:
                                                                        reasoningTableTextColor,
                                                                  ),
                                                          tableBorder:
                                                              markdownTableBorder,
                                                          blockquoteDecoration:
                                                              BoxDecoration(
                                                                color: SwiftColors
                                                                    .fillSoft(
                                                                      context,
                                                                    ),
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      6,
                                                                    ),
                                                                border: Border(
                                                                  left: BorderSide(
                                                                    color: SwiftColors
                                                                        .accent(
                                                                          context,
                                                                        ),
                                                                    width: 2.5,
                                                                  ),
                                                                ),
                                                              ),
                                                          blockquotePadding:
                                                              const EdgeInsets.only(
                                                                left: 12,
                                                                top: 6,
                                                                bottom: 6,
                                                                right: 6,
                                                              ),
                                                        ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                              if (!widget.message.isUser &&
                                  computerUseFrames.isNotEmpty)
                                ComputerUsePreviewCard(
                                  frames: computerUseFrames,
                                  isActive:
                                      widget.message.status ==
                                      MessageStatus.sending,
                                  onTakeControl: widget.onTakeControl,
                                ),
                              if (widget.message.content.isNotEmpty ||
                                  widget.message.attachments.isEmpty)
                                SelectableRegion(
                                  selectionControls:
                                      cupertinoTextSelectionControls,
                                  child: MathMarkdownBody(
                                  data: widget.message.content,
                                  builders: {
                                    'pre': CodeBlockBuilder(
                                      context,
                                      brightness,
                                    ),
                                  },
                                  styleSheet: MarkdownStyleSheet(
                                    p: materialTheme.textTheme.bodyMedium!
                                        .copyWith(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : (widget.message.status ==
                                                        MessageStatus.error
                                                    ? (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .systemRed
                                                                .darkColor
                                                          : CupertinoColors
                                                                .systemRed
                                                                .color)
                                                    : (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .label
                                                                .darkColor
                                                          : CupertinoColors
                                                                .label
                                                                .color)),
                                          fontSize: 16,
                                          height: 1.5,
                                        ),
                                    code: codeFallback(
                                      inlineCodeStyle(
                                        brightness: brightness,
                                        fontSize: 15,
                                        onUserBubble: widget.message.isUser,
                                      ),
                                    ),
                                    codeblockPadding: const EdgeInsets.all(16),
                                    codeblockDecoration: BoxDecoration(
                                      color: brightness == Brightness.dark
                                          ? const Color(0xFF1E1E1E)
                                          : const Color(0xFFF6F8FA),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: brightness == Brightness.dark
                                            ? const Color(0xFF404040)
                                            : const Color(0xFFD0D7DE),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: brightness == Brightness.dark
                                              ? CupertinoColors.black.withAlpha(
                                                  120,
                                                )
                                              : CupertinoColors.systemGrey
                                                    .withAlpha(40),
                                          blurRadius: 12,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    h1: materialTheme.textTheme.bodyMedium!
                                        .copyWith(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : (widget.message.status ==
                                                        MessageStatus.error
                                                    ? (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .systemRed
                                                                .darkColor
                                                          : CupertinoColors
                                                                .systemRed
                                                                .color)
                                                    : (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .label
                                                                .darkColor
                                                          : CupertinoColors
                                                                .label
                                                                .color)),
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          height: 1.5,
                                        ),
                                    h2: materialTheme.textTheme.bodyMedium!
                                        .copyWith(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : (widget.message.status ==
                                                        MessageStatus.error
                                                    ? (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .systemRed
                                                                .darkColor
                                                          : CupertinoColors
                                                                .systemRed
                                                                .color)
                                                    : (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .label
                                                                .darkColor
                                                          : CupertinoColors
                                                                .label
                                                                .color)),
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          height: 1.5,
                                        ),
                                    h3: materialTheme.textTheme.bodyMedium!
                                        .copyWith(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : (widget.message.status ==
                                                        MessageStatus.error
                                                    ? (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .systemRed
                                                                .darkColor
                                                          : CupertinoColors
                                                                .systemRed
                                                                .color)
                                                    : (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .label
                                                                .darkColor
                                                          : CupertinoColors
                                                                .label
                                                                .color)),
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          height: 1.5,
                                        ),
                                    h4: materialTheme.textTheme.bodyMedium!
                                        .copyWith(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : (widget.message.status ==
                                                        MessageStatus.error
                                                    ? (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .systemRed
                                                                .darkColor
                                                          : CupertinoColors
                                                                .systemRed
                                                                .color)
                                                    : (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .label
                                                                .darkColor
                                                          : CupertinoColors
                                                                .label
                                                                .color)),
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          height: 1.5,
                                        ),
                                    h5: materialTheme.textTheme.bodyMedium!
                                        .copyWith(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : (widget.message.status ==
                                                        MessageStatus.error
                                                    ? (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .systemRed
                                                                .darkColor
                                                          : CupertinoColors
                                                                .systemRed
                                                                .color)
                                                    : (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .label
                                                                .darkColor
                                                          : CupertinoColors
                                                                .label
                                                                .color)),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          height: 1.5,
                                        ),
                                    h6: materialTheme.textTheme.bodyMedium!
                                        .copyWith(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : (widget.message.status ==
                                                        MessageStatus.error
                                                    ? (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .systemRed
                                                                .darkColor
                                                          : CupertinoColors
                                                                .systemRed
                                                                .color)
                                                    : (brightness ==
                                                              Brightness.dark
                                                          ? CupertinoColors
                                                                .label
                                                                .darkColor
                                                          : CupertinoColors
                                                                .label
                                                                .color)),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          height: 1.5,
                                        ),
                                    a: materialTheme.textTheme.bodyMedium!
                                        .copyWith(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : SwiftColors.accent(context),
                                          fontSize: 16,
                                          decoration: TextDecoration.underline,
                                          height: 1.5,
                                        ),
                                    blockquote: materialTheme
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : (widget.message.status ==
                                                        MessageStatus.error
                                                    ? CupertinoColors.systemRed
                                                    : CupertinoColors
                                                          .systemGrey),
                                          fontSize: 16,
                                          fontStyle: FontStyle.italic,
                                          height: 1.5,
                                        ),
                                    tableHead: materialTheme
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : assistantTableTextColor,
                                        ),
                                    tableBody: materialTheme
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          fontSize: 16,
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                              : assistantTableTextColor,
                                        ),
                                    tableBorder: markdownTableBorder,
                                    blockquoteDecoration: BoxDecoration(
                                      color: widget.message.isUser
                                          ? (brightness == Brightness.dark
                                                ? CupertinoColors
                                                      .systemGrey6
                                                      .darkColor
                                                : CupertinoColors
                                                      .systemGrey6
                                                      .color)
                                          : (brightness == Brightness.dark
                                                ? CupertinoColors
                                                      .systemGrey5
                                                      .darkColor
                                                : CupertinoColors
                                                      .systemGrey5
                                                      .color),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border(
                                        left: BorderSide(
                                          color: widget.message.isUser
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
                                      color: widget.message.isUser
                                          ? CupertinoColors.white
                                          : (widget.message.status ==
                                                    MessageStatus.error
                                                ? (brightness == Brightness.dark
                                                      ? CupertinoColors
                                                            .systemRed
                                                            .darkColor
                                                      : CupertinoColors
                                                            .systemRed
                                                            .color)
                                                : (brightness == Brightness.dark
                                                      ? CupertinoColors
                                                            .label
                                                            .darkColor
                                                      : CupertinoColors
                                                            .label
                                                            .color)),
                                      fontSize: 16,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                              if (widget.message.attachments.isNotEmpty) ...[
                                if (widget.message.content.isNotEmpty)
                                  const SizedBox(height: 8),
                                ...widget.message.attachments.map(
                                  (attachment) =>
                                      _buildAttachment(attachment, brightness),
                                ),
                              ],
                              if (!widget.message.isUser) ...[
                                const SizedBox(height: 4),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    l10n.aiResponseDisclaimer,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontStyle: FontStyle.italic,
                                      color: brightness == Brightness.dark
                                          ? CupertinoColors.systemGrey.darkColor
                                          : CupertinoColors.systemGrey.color,
                                    ),
                                  ),
                                ),
                              ],
                              if (widget.message.isUser)
                                const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    DateFormat('HH:mm')
                                        .format(widget.message.timestamp),
                                    style: TextStyle(
                                      color: widget.message.isUser
                                          ? CupertinoColors.white.withValues(
                                              alpha: 0.7,
                                            )
                                          : (brightness == Brightness.dark
                                                ? CupertinoColors
                                                      .systemGrey
                                                      .darkColor
                                                : CupertinoColors
                                                      .systemGrey
                                                      .color),
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (!widget.message.isUser &&
                                      widget.message.variants.length > 1 &&
                                      widget.message.status !=
                                          MessageStatus.sending) ...[
                                    const SizedBox(width: 10),
                                    _buildVariantControls(brightness),
                                  ],
                                  const SizedBox(width: 8),
                                  _buildMessageOptionsButton(brightness),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.message.isUser) ...[
                  const SizedBox(width: 8),
                  _userProfile != null
                      ? AvatarWidget(
                          userProfile: _userProfile!,
                          size: 28,
                          animateFrame: false,
                        )
                      : Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppTokens.fill(context),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            CupertinoIcons.person_fill,
                            color: AppTokens.labelSecondary(context),
                            size: 14,
                          ),
                        ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);
  }

  Widget _buildAssistantByline(BuildContext context, AppLocalizations l10n) {
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));
    final isError = widget.message.status == MessageStatus.error;
    final preset = widget.activePreset;
    final modelTitle = widget.assistantName?.trim() ?? '';

    if (preset == null && !isError && modelTitle.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isError) ...[
            Icon(
              CupertinoIcons.exclamationmark_circle_fill,
              size: 14,
              color: AppTokens.red(context),
            ),
            const SizedBox(width: 6),
            Text(
              l10n.error,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFamilyFallback: fontFallback,
                color: AppTokens.red(context),
              ),
            ),
          ] else if (preset != null) ...[
            PresetAvatar(
              preset: preset,
              stageId: widget.activeStageId,
              size: 22,
            ),
            const SizedBox(width: 7),
            Text(
              preset.name,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                fontFamilyFallback: fontFallback,
                color: AppTokens.labelSecondary(context),
              ),
            ),
          ] else ...[
            Text(
              modelTitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFamilyFallback: fontFallback,
                color: AppTokens.labelTertiary(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// 思考区里的一次工具调用，可展开查看参数与结果。
class _ToolCallView extends StatefulWidget {
  const _ToolCallView({
    super.key,
    required this.call,
    required this.l10n,
    required this.fallback,
  });

  final MessageToolCall call;
  final AppLocalizations l10n;
  final List<String> fallback;

  @override
  State<_ToolCallView> createState() => _ToolCallViewState();
}

class _ToolCallViewState extends State<_ToolCallView> {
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
    final brightness = CupertinoTheme.of(context).brightness!;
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
                      final rawResult =
                          result.isEmpty ? l10n.toolResultEmpty : result;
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

// 消息操作表（移动端长按 / 选中消息菜单）顶部的 Token 用量明细卡片。
class _TokenUsageSheetHeader extends StatelessWidget {
  const _TokenUsageSheetHeader({required this.usage});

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
