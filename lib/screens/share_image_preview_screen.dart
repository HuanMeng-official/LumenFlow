import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' show Theme;

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/attachment.dart';
import '../models/message.dart';
import '../models/prompt_preset.dart';
import '../models/user_profile.dart';
import '../services/chat_share_image_renderer.dart';
import '../utils/app_theme.dart';
import '../utils/file_save_utils.dart';
import '../utils/markdown_math.dart';
import '../utils/platform_utils.dart';
import '../utils/reasoning_duration.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/message_bubble/code_block_builder.dart';
import '../widgets/message_bubble/message_markdown_styles.dart';
import '../widgets/message_bubble/tool_call_view.dart';
import '../widgets/preset_avatar.dart';

enum _ShareImageThemeMode { follow, light, dark }

/// 选中消息分享长图的预览与导出页面。
///
/// 直接在 LumenFlow 对话画布上按单条消息切片独立 `RepaintBoundary` 渲染，
/// 并在后台 Isolate 无损拼接为单张 PNG，避开移动端 GPU 单张纹理高度上限。
class ShareImagePreviewScreen extends StatefulWidget {
  const ShareImagePreviewScreen({
    super.key,
    required this.title,
    required this.messages,
    this.userProfile,
    this.activePreset,
    this.activeStageId,
    this.assistantName,
  });

  final String title;
  final List<Message> messages;
  final UserProfile? userProfile;
  final PromptPreset? activePreset;
  final String? activeStageId;
  final String? assistantName;

  @override
  State<ShareImagePreviewScreen> createState() =>
      _ShareImagePreviewScreenState();
}

class _ShareImagePreviewScreenState extends State<ShareImagePreviewScreen> {
  static const double _cardLogicalWidth = 440.0;

  late final GlobalKey _headerSliceKey = GlobalKey();
  late final List<GlobalKey> _messageSliceKeys = List<GlobalKey>.generate(
    widget.messages.length,
    (_) => GlobalKey(),
  );

  _ShareImageThemeMode _themeMode = _ShareImageThemeMode.follow;
  bool _showThinking = false;
  bool _hideProfile = false;
  bool _showHeader = true;
  bool _isExporting = false;

  bool get _hasAnyThinkingOrTools => widget.messages.any(
    (m) =>
        !m.isUser &&
        ((m.reasoningContent?.trim().isNotEmpty ?? false) ||
            m.toolCalls.isNotEmpty),
  );

  Brightness _resolveCardBrightness(BuildContext context) {
    return switch (_themeMode) {
      _ShareImageThemeMode.follow => CupertinoTheme.brightnessOf(context),
      _ShareImageThemeMode.light => Brightness.light,
      _ShareImageThemeMode.dark => Brightness.dark,
    };
  }

  Color _canvasColor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF0E1017)
      : const Color(0xFFF6F7FB);

  Future<void> _exportLongImage() async {
    if (_isExporting) return;
    final l10n = AppLocalizations.of(context)!;
    final cardBrightness = _resolveCardBrightness(context);

    setState(() => _isExporting = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;

      final sliceKeys = <GlobalKey>[
        if (_showHeader) _headerSliceKey,
        ..._messageSliceKeys,
      ];

      final pngBytes = await ChatShareImageRenderer.captureAndStitchSlices(
        sliceKeys: sliceKeys,
        backgroundColor: _canvasColor(cardBrightness),
      );
      if (!mounted) return;

      final sanitizedTitle = widget.title
          .replaceAll(RegExp(r'[^\p{L}\p{N}\s_-]', unicode: true), '')
          .trim()
          .replaceAll(RegExp(r'\s+'), '_');
      final baseName = sanitizedTitle.isEmpty
          ? 'lumenflow_share'
          : (sanitizedTitle.characters.length > 48
                ? sanitizedTitle.characters.take(48).toString()
                : sanitizedTitle);
      final fileName =
          '${baseName}_${DateTime.now().millisecondsSinceEpoch}.png';

      final result = await saveExportBytes(
        fileName: fileName,
        bytes: pngBytes,
      );
      if (!mounted || result.isCancelled) return;
      showAppToast(
        context,
        message: result.formatSavedMessage(l10n),
        tone: AppToastTone.success,
        duration: const Duration(milliseconds: 2400),
      );
    } catch (error) {
      debugPrint('Failed to export share image: $error');
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.saveFailed,
        tone: AppToastTone.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Widget _buildMessageSlice(
    BuildContext context,
    AppLocalizations l10n,
    Brightness brightness,
    List<String> cjkFallback,
    int index,
  ) {
    final message = widget.messages[index];
    final isFirst = index == 0;
    final isLast = index == widget.messages.length - 1;
    final canvasBg = _canvasColor(brightness);

    return RepaintBoundary(
      key: _messageSliceKeys[index],
      child: ColoredBox(
        color: canvasBg,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            isFirst ? (_showHeader ? 6 : 20) : 8,
            18,
            isLast ? 20 : 8,
          ),
          child: message.isUser
              ? _buildStaticUserMessage(
                  context,
                  brightness,
                  cjkFallback,
                  message,
                )
              : _buildStaticAssistantMessage(
                  context,
                  l10n,
                  brightness,
                  cjkFallback,
                  message,
                ),
        ),
      ),
    );
  }

  Widget _buildStaticUserMessage(
    BuildContext context,
    Brightness brightness,
    List<String> cjkFallback,
    Message message,
  ) {
    final accent = AppColors.accent(context);
    final materialTheme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            decoration: AppShape.decoration(
              radius: AppTokens.radiusBubble,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  accent,
                  Color.lerp(accent, const Color(0xFF000000), 0.16)!,
                ],
              ),
              shadows: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.20),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (message.content.isNotEmpty || message.attachments.isEmpty)
                  MathMarkdownBody(
                    data: message.content,
                    builders: {
                      'pre': CodeBlockBuilder(
                        context,
                        brightness,
                        staticExport: true,
                      ),
                      'svgblock': SvgBlockBuilder(
                        context,
                        brightness,
                        staticExport: true,
                      ),
                    },
                    styleSheet: buildMessageMarkdownStyleSheet(
                      context: context,
                      message: message,
                      brightness: brightness,
                      materialTheme: materialTheme,
                      cjkFallback: cjkFallback,
                    ),
                  ),
                if (message.attachments.isNotEmpty) ...[
                  if (message.content.isNotEmpty) const SizedBox(height: 8),
                  for (final attachment in message.attachments)
                    _buildStaticAttachment(
                      context,
                      attachment,
                      isUser: true,
                      brightness: brightness,
                    ),
                ],
              ],
            ),
          ),
        ),
        if (!_hideProfile) ...[
          const SizedBox(width: 8),
          if (widget.userProfile != null)
            AvatarWidget(
              userProfile: widget.userProfile!,
              size: 28,
              animateFrame: false,
            )
          else
            Container(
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
    );
  }

  Widget _buildStaticAssistantMessage(
    BuildContext context,
    AppLocalizations l10n,
    Brightness brightness,
    List<String> cjkFallback,
    Message message,
  ) {
    final materialTheme = Theme.of(context);
    final preset = widget.activePreset;
    final isDark = brightness == Brightness.dark;
    final hasReasoning = message.reasoningContent?.trim().isNotEmpty ?? false;
    final hasTools = message.toolCalls.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (preset != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                    fontFamilyFallback: cjkFallback,
                    color: AppTokens.labelSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        if (_showThinking && (hasReasoning || hasTools))
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(11),
            decoration: AppShape.decoration(
              radius: AppRadius.md,
              color: isDark
                  ? const Color(0xFFFFFFFF).withValues(alpha: 0.05)
                  : const Color(0xFF0F172A).withValues(alpha: 0.04),
              side: BorderSide(
                color: AppColors.hairline(context),
                width: 0.6,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasReasoning
                          ? CupertinoIcons.lightbulb
                          : CupertinoIcons.wrench,
                      size: 13.5,
                      color: AppColors.accent(context),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        hasReasoning
                            ? formatReasoningHeaderLabel(
                                l10n,
                                durationMs: message.reasoningDurationMs,
                                isThinking: false,
                              )
                            : l10n.toolCallsLabel,
                        style: AppTypography.caption(
                          context,
                          color: AppColors.labelSecondary(context),
                          tabularFigures: false,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (hasTools)
                  Padding(
                    padding: EdgeInsets.only(bottom: hasReasoning ? 8 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < message.toolCalls.length; i++)
                          MessageToolCallView(
                            key: ValueKey('share_${message.toolCalls[i].id}_$i'),
                            call: message.toolCalls[i],
                            l10n: l10n,
                            fallback: cjkFallback,
                          ),
                      ],
                    ),
                  ),
                if (hasReasoning)
                  Container(
                    padding: const EdgeInsets.only(left: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: AppColors.hairline(context),
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: MathMarkdownBody(
                      data: message.reasoningContent!,
                      builders: {
                        'pre': CodeBlockBuilder(
                          context,
                          brightness,
                          staticExport: true,
                        ),
                        'svgblock': SvgBlockBuilder(
                          context,
                          brightness,
                          staticExport: true,
                        ),
                      },
                      styleSheet: buildReasoningMarkdownStyleSheet(
                        context: context,
                        brightness: brightness,
                        materialTheme: materialTheme,
                        cjkFallback: cjkFallback,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (message.content.isNotEmpty || message.attachments.isEmpty)
          MathMarkdownBody(
            data: message.content,
            builders: {
              'pre': CodeBlockBuilder(
                context,
                brightness,
                staticExport: true,
              ),
              'svgblock': SvgBlockBuilder(
                context,
                brightness,
                staticExport: true,
              ),
            },
            styleSheet: buildMessageMarkdownStyleSheet(
              context: context,
              message: message,
              brightness: brightness,
              materialTheme: materialTheme,
              cjkFallback: cjkFallback,
            ),
          ),
        if (message.attachments.isNotEmpty) ...[
          if (message.content.isNotEmpty) const SizedBox(height: 8),
          for (final attachment in message.attachments)
            _buildStaticAttachment(
              context,
              attachment,
              isUser: false,
              brightness: brightness,
            ),
        ],
      ],
    );
  }

  Widget _buildStaticAttachment(
    BuildContext context,
    Attachment attachment, {
    required bool isUser,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    final hasFile =
        attachment.filePath != null && attachment.filePath!.isNotEmpty;

    if (attachment.type == AttachmentType.image && hasFile) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isUser ? 280 : 396,
              maxHeight: 360,
            ),
            child: Image.file(
              File(attachment.filePath!),
              fit: BoxFit.contain,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: AppShape.decoration(
        radius: AppRadius.sm,
        color: isUser
            ? CupertinoColors.white.withValues(alpha: 0.18)
            : (isDark
                  ? const Color(0xFFFFFFFF).withValues(alpha: 0.06)
                  : const Color(0xFF0F172A).withValues(alpha: 0.04)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.doc,
            size: 15,
            color: isUser
                ? CupertinoColors.white
                : AppColors.labelSecondary(context),
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              attachment.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: isUser
                    ? CupertinoColors.white
                    : AppColors.label(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMascotHeaderSlice(Brightness brightness) {
    final canvasBg = _canvasColor(brightness);

    return RepaintBoundary(
      key: _headerSliceKey,
      child: ColoredBox(
        color: canvasBg,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 12, 12, 0),
          child: Image.asset(
            'assets/image/share_mascot.png',
            width: _cardLogicalWidth - 18,
            fit: BoxFit.fitWidth,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }

  Widget _buildToggleChip({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final accent = AppColors.accent(context);
    return AppPressable(
      onPressed: () {
        AppHaptics.selection();
        onTap();
      },
      pressedScale: 0.95,
      radius: AppRadius.pill,
      backgroundColor: selected
          ? AppColors.accentFill(context)
          : AppColors.fillSoft(context),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13.5,
            color: selected ? accent : AppColors.labelSecondary(context),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.footnote(
              context,
              color: selected ? accent : AppColors.label(context),
            ).copyWith(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsPanel(BuildContext context, AppLocalizations l10n) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final accent = AppColors.accent(context);
    final isWide = useWideLayout(MediaQuery.sizeOf(context));

    return AppSurface(
      tier: AppSurfaceTier.elevated,
      radius: 0,
      showBorder: false,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.hairline(context), width: 0.6),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          isWide ? 24 : 16,
          12,
          isWide ? 24 : 16,
          (bottomPadding > 0 ? bottomPadding : 14) + 2,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSegmentedControl<_ShareImageThemeMode>(
                  selected: _themeMode,
                  onChanged: (mode) => setState(() => _themeMode = mode),
                  items: [
                    AppSegmentItem(
                      value: _ShareImageThemeMode.follow,
                      label: l10n.shareImageThemeFollow,
                    ),
                    AppSegmentItem(
                      value: _ShareImageThemeMode.light,
                      label: l10n.shareImageThemeLight,
                    ),
                    AppSegmentItem(
                      value: _ShareImageThemeMode.dark,
                      label: l10n.shareImageThemeDark,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_hasAnyThinkingOrTools)
                      _buildToggleChip(
                        context: context,
                        icon: CupertinoIcons.lightbulb,
                        label: l10n.shareImageShowThinking,
                        selected: _showThinking,
                        onTap: () =>
                            setState(() => _showThinking = !_showThinking),
                      ),
                    _buildToggleChip(
                      context: context,
                      icon: CupertinoIcons.eye_slash,
                      label: l10n.shareImageHideProfile,
                      selected: _hideProfile,
                      onTap: () =>
                          setState(() => _hideProfile = !_hideProfile),
                    ),
                    _buildToggleChip(
                      context: context,
                      icon: CupertinoIcons.sparkles,
                      label: l10n.shareImageShowFooter,
                      selected: _showHeader,
                      onTap: () => setState(() => _showHeader = !_showHeader),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppPressable(
                  onPressed: _isExporting ? null : _exportLongImage,
                  pressedScale: 0.98,
                  radius: AppRadius.pill,
                  backgroundColor: _isExporting
                      ? accent.withValues(alpha: 0.6)
                      : accent,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isExporting) ...[
                        const CupertinoActivityIndicator(
                          radius: 8,
                          color: CupertinoColors.white,
                        ),
                        const SizedBox(width: 8),
                      ] else ...[
                        const Icon(
                          CupertinoIcons.arrow_down_to_line,
                          size: 16,
                          color: CupertinoColors.white,
                        ),
                        const SizedBox(width: 7),
                      ],
                      Text(
                        _isExporting
                            ? l10n.shareImageGenerating
                            : l10n.shareImageSaveButton,
                        style: AppTypography.subheadline(
                          context,
                          color: CupertinoColors.white,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final cjkFallback = cjkFontFallbackForLocale(locale);
    final cardBrightness = _resolveCardBrightness(context);
    final cardCupertinoTheme = buildAppTheme(cardBrightness, locale);
    final cardMaterialTheme = buildMaterialAppTheme(cardBrightness, locale);
    final canvasBg = _canvasColor(cardBrightness);

    return CupertinoPageScaffold(
      backgroundColor: AppColors.canvas(context),
      navigationBar: buildAppNavigationBar(
        context,
        middle: Text(l10n.shareImagePreviewTitle),
        leading: AppButton(
          icon: CupertinoIcons.xmark,
          iconSize: 16,
          compact: true,
          tintColor: AppColors.label(context),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final topInset = MediaQuery.paddingOf(context).top + 60.0;
                const bottomInset = 24.0;
                // 保持切片真实逻辑宽度恒为 440px，窄屏下等比缩放预览而不影响导出清晰度
                final availableWidth = (constraints.maxWidth - 32).clamp(
                  240.0,
                  _cardLogicalWidth,
                );
                final scale = availableWidth / _cardLogicalWidth;
                final minContentHeight =
                    (constraints.maxHeight - topInset - bottomInset).clamp(
                      0.0,
                      double.infinity,
                    );

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minContentHeight),
                    child: Center(
                      child: SizedBox(
                        width: availableWidth,
                        child: FittedBox(
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: _cardLogicalWidth,
                            child: CupertinoTheme(
                              data: cardCupertinoTheme,
                              child: Theme(
                                data: cardMaterialTheme,
                                child: Builder(
                                  builder: (cardContext) {
                                    return DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: canvasBg,
                                        border: Border.all(
                                          color: cardBrightness ==
                                                  Brightness.dark
                                              ? const Color(0xFF232736)
                                              : const Color(0xFFE3E7F2),
                                          width: 0.8,
                                        ),
                                        boxShadow: scale > 0.5
                                            ? [
                                                BoxShadow(
                                                  color: CupertinoColors.black
                                                      .withValues(
                                                        alpha:
                                                            cardBrightness ==
                                                                Brightness.dark
                                                            ? 0.36
                                                            : 0.08,
                                                      ),
                                                  blurRadius: 24,
                                                  offset: const Offset(0, 8),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          if (_showHeader)
                                            _buildMascotHeaderSlice(
                                              cardBrightness,
                                            ),
                                          for (
                                            var i = 0;
                                            i < widget.messages.length;
                                            i++
                                          )
                                            _buildMessageSlice(
                                              cardContext,
                                              l10n,
                                              cardBrightness,
                                              cjkFallback,
                                              i,
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildControlsPanel(context, l10n),
        ],
      ),
    );
  }
}
