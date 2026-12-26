import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/message.dart';
import '../models/prompt_preset.dart';
import '../models/user_profile.dart';
import '../services/settings_service.dart';
import '../services/voice/voice_input_service.dart'
    show VoiceModelNotInstalledException;
import '../services/voice/voice_output_service.dart';
import '../utils/app_theme.dart';
import '../utils/markdown_math.dart';
import '../utils/reasoning_duration.dart';
import 'avatar_widget.dart';
import 'computer_use_preview_card.dart';
import 'message_bubble/code_block_builder.dart';
import 'message_bubble/message_action_sheet.dart';
import 'message_bubble/message_attachments_view.dart';
import 'message_bubble/message_markdown_styles.dart';
import 'message_bubble/tool_call_view.dart';
import 'preset_avatar.dart';
import 'voice_model_prompt.dart';

export 'message_bubble/code_block_builder.dart'
    show CodeBlockBuilder, SvgBlockBuilder;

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

  UserProfile? get _userProfile => widget.userProfile;

  Future<void> _copyMessageToClipboard() async {
    final l10n = AppLocalizations.of(context)!;

    try {
      var textToCopy = widget.message.content;
      if (widget.message.reasoningContent != null &&
          widget.message.reasoningContent!.isNotEmpty) {
        textToCopy = '${widget.message.reasoningContent}\n\n$textToCopy';
      }

      await Clipboard.setData(ClipboardData(text: textToCopy));

      if (mounted) {
        showSwiftToast(
          context,
          message: l10n.copySuccess,
          tone: SwiftToastTone.success,
        );
      }
    } catch (error) {
      if (mounted) {
        showSwiftToast(
          context,
          message: l10n.copyError(error.toString()),
          tone: SwiftToastTone.error,
          duration: const Duration(milliseconds: 2600),
        );
      }
    }
  }

  bool get _canReadAloud =>
      !widget.message.isUser &&
      widget.message.status != MessageStatus.sending &&
      widget.message.content.trim().isNotEmpty;

  Future<void> _toggleReadAloud() async {
    if (!_canReadAloud) return;
    final output = VoiceOutputService.instance;
    try {
      final localeCode = Localizations.localeOf(context).languageCode;
      await output.speakMessage(
        messageId: widget.message.id,
        markdownText: widget.message.content,
        fallbackLocale: localeCode,
      );
    } on VoiceModelNotInstalledException catch (e) {
      if (!mounted) return;
      await showVoiceModelMissingDialog(context, missingSpec: e.spec);
    } catch (e) {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: e.toString(),
        tone: SwiftToastTone.error,
      );
    }
  }

  void _showMessageMenu() {
    final isReading = VoiceOutputService.instance.state.isActiveFor(
      widget.message.id,
    );
    showMessageActionSheet(
      context: context,
      message: widget.message,
      onCopy: _copyMessageToClipboard,
      onToggleReadAloud: _canReadAloud ? _toggleReadAloud : null,
      isReadingAloud: isReading,
      onEdit: widget.onEdit != null ? (m) => widget.onEdit!(m) : null,
      onResubmit: widget.onResubmit != null
          ? (m) => widget.onResubmit!(m)
          : null,
      onRegenerate: widget.onRegenerate != null
          ? (m) => widget.onRegenerate!(m)
          : null,
      onContinue: widget.onContinue != null
          ? (m) => widget.onContinue!(m)
          : null,
      onFork: widget.onFork != null ? (m) => widget.onFork!(m) : null,
      onDelete: widget.onDelete != null ? (m) => widget.onDelete!(m) : null,
    );
  }

  Widget _buildReadAloudButton() {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<VoicePlaybackState>(
      valueListenable: VoiceOutputService.instance.stateNotifier,
      builder: (context, state, _) {
        final isActive = state.isActiveFor(widget.message.id);
        final isSynthesizing =
            isActive && state.phase == VoicePlaybackPhase.synthesizing;
        final color = isActive
            ? SwiftColors.accent(context)
            : SwiftColors.labelSecondary(context);

        return Semantics(
          button: true,
          label: isActive ? l10n.voiceStopReading : l10n.voiceReadAloud,
          child: SwiftPressable(
            onPressed: _toggleReadAloud,
            pressedScale: 0.90,
            radius: 6,
            enableHaptic: true,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: isSynthesizing
                ? const CupertinoActivityIndicator(radius: 6.5)
                : Icon(
                    isActive
                        ? CupertinoIcons.stop_circle_fill
                        : CupertinoIcons.speaker_2,
                    size: 14.5,
                    color: color,
                  ),
          ),
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => _isReasoningExpanded;

  @override
  void didUpdateWidget(covariant MessageBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hasReasoningOrTools =
        (widget.message.reasoningContent?.isNotEmpty ?? false) ||
        widget.message.toolCalls.isNotEmpty;

    if (oldWidget.message.id != widget.message.id) {
      _userToggledReasoning = false;
      _cachedToolCallsSource = null;
      _cachedComputerUseFrames = const <ComputerUsePreviewFrame>[];
      _isReasoningExpanded = widget.autoExpandThinking && hasReasoningOrTools;
      updateKeepAlive();
      return;
    }

    final hadReasoningOrTools =
        (oldWidget.message.reasoningContent?.isNotEmpty ?? false) ||
        oldWidget.message.toolCalls.isNotEmpty;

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

  Widget _buildMessageOptionsButton() {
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

  Widget _buildReasoningAndToolsDisclosure({
    required BuildContext context,
    required AppLocalizations l10n,
    required Brightness brightness,
    required ThemeData materialTheme,
    required List<String> cjkFallback,
    required bool hasReasoning,
    required bool hasToolCalls,
    required bool hasRunningToolCalls,
    required bool isActivelyReasoning,
    required List<MessageToolCall> toolCalls,
  }) {
    return Padding(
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
              hasReasoning ? CupertinoIcons.lightbulb : CupertinoIcons.wrench,
              size: 14.5,
              color: SwiftColors.accent(context),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                hasReasoning
                    ? formatReasoningHeaderLabel(
                        l10n,
                        durationMs: widget.message.reasoningDurationMs,
                        isThinking: isActivelyReasoning,
                      )
                    : l10n.toolCallsLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SwiftTypography.subheadline(
                  context,
                  color: SwiftColors.labelSecondary(context),
                  weight: FontWeight.w500,
                ),
              ),
            ),
            if (hasRunningToolCalls || isActivelyReasoning) ...[
              const SizedBox(width: 8),
              const SwiftLoadingIndicator(
                size: 12,
                strokeWidth: 1.8,
              ),
            ],
          ],
        ),
        contentBuilder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasToolCalls)
              Padding(
                padding: EdgeInsets.only(bottom: hasReasoning ? 8 : 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < toolCalls.length; i++)
                      MessageToolCallView(
                        key: ValueKey('${toolCalls[i].id}_$i'),
                        call: toolCalls[i],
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
                      color: SwiftColors.hairline(context),
                      width: 1.5,
                    ),
                  ),
                ),
                child: SelectableRegion(
                  selectionControls: cupertinoTextSelectionControls,
                  child: MathMarkdownBody(
                    data: widget.message.reasoningContent!,
                    builders: {
                      'pre': CodeBlockBuilder(context, brightness),
                      'svgblock': SvgBlockBuilder(context, brightness),
                    },
                    styleSheet: buildReasoningMarkdownStyleSheet(
                      context: context,
                      brightness: brightness,
                      materialTheme: materialTheme,
                      cjkFallback: cjkFallback,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssistantByline(BuildContext context, AppLocalizations l10n) {
    final fontFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );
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

  Widget _buildUserAvatar(BuildContext context) {
    if (_userProfile != null) {
      return AvatarWidget(
        userProfile: _userProfile!,
        size: 28,
        animateFrame: false,
      );
    }
    return Container(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // 必须调用，支持 AutomaticKeepAliveClientMixin

    final l10n = AppLocalizations.of(context)!;
    final brightness = CupertinoTheme.brightnessOf(context);
    final cjkFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );
    final materialTheme = Theme.of(context);

    final hasReasoning =
        widget.message.reasoningContent != null &&
        widget.message.reasoningContent!.isNotEmpty;
    final toolCalls = widget.message.toolCalls;
    final hasToolCalls = toolCalls.isNotEmpty;
    final hasRunningToolCalls = toolCalls.any((call) => call.running);
    final isActivelyReasoning =
        widget.message.status == MessageStatus.sending &&
        hasReasoning &&
        widget.message.content.isEmpty &&
        !hasRunningToolCalls;
    final computerUseFrames = _resolveComputerUseFrames(toolCalls);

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
                                    _buildReasoningAndToolsDisclosure(
                                      context: context,
                                      l10n: l10n,
                                      brightness: brightness,
                                      materialTheme: materialTheme,
                                      cjkFallback: cjkFallback,
                                      hasReasoning: hasReasoning,
                                      hasToolCalls: hasToolCalls,
                                      hasRunningToolCalls: hasRunningToolCalls,
                                      isActivelyReasoning: isActivelyReasoning,
                                      toolCalls: toolCalls,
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
                                          'svgblock': SvgBlockBuilder(
                                            context,
                                            brightness,
                                          ),
                                        },
                                        styleSheet:
                                            buildMessageMarkdownStyleSheet(
                                              context: context,
                                              message: widget.message,
                                              brightness: brightness,
                                              materialTheme: materialTheme,
                                              cjkFallback: cjkFallback,
                                            ),
                                      ),
                                    ),
                                  if (widget.message.attachments.isNotEmpty) ...[
                                    if (widget.message.content.isNotEmpty)
                                      const SizedBox(height: 8),
                                    for (final attachment
                                        in widget.message.attachments)
                                      MessageAttachmentCard(
                                        attachment: attachment,
                                        isUser: widget.message.isUser,
                                        brightness: brightness,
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
                                              ? CupertinoColors
                                                    .systemGrey
                                                    .darkColor
                                              : CupertinoColors
                                                    .systemGrey
                                                    .color,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (widget.message.isUser)
                                    const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        DateFormat(
                                          'HH:mm',
                                        ).format(widget.message.timestamp),
                                        style: TextStyle(
                                          color: widget.message.isUser
                                              ? CupertinoColors.white
                                                    .withValues(alpha: 0.7)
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
                                        MessageVariantControls(
                                          message: widget.message,
                                          brightness: brightness,
                                          onVariantChanged:
                                              widget.onVariantChanged != null
                                              ? (m, i) =>
                                                    widget.onVariantChanged!(
                                                      m,
                                                      i,
                                                    )
                                              : null,
                                        ),
                                      ],
                                      if (_canReadAloud) ...[
                                        const SizedBox(width: 6),
                                        _buildReadAloudButton(),
                                      ],
                                      const SizedBox(width: 6),
                                      _buildMessageOptionsButton(),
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
                      _buildUserAvatar(context),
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
}
