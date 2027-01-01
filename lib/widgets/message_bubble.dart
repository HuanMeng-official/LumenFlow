import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart'
    show DragStartBehavior, PointerDeviceKind, kSecondaryMouseButton;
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
import '../utils/platform_utils.dart';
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
  final void Function(Message message)? onEdit;
  final void Function(Message message)? onRegenerate;
  final void Function(Message message)? onResubmit;
  final void Function(Message message, int index)? onVariantChanged;
  final void Function(Message message)? onDelete;
  final void Function(Message message)? onContinue;
  final void Function(Message message)? onFork;
  final VoidCallback? onTakeControl;
  final bool isSelectionMode;
  final bool isSelected;
  final void Function(Message message)? onEnterSelectionMode;
  final void Function(Message message)? onToggleSelection;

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
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onEnterSelectionMode,
    this.onToggleSelection,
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
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  static const double _swipeTriggerDistance = 48.0;
  static const double _swipeMaxVisualOffset = 68.0;
  static const double _secondaryTapSlop = 12.0;

  bool _isReasoningExpanded = false;
  bool _userToggledReasoning = false;
  List<MessageToolCall>? _cachedToolCallsSource;
  List<ComputerUsePreviewFrame> _cachedComputerUseFrames =
      const <ComputerUsePreviewFrame>[];

  late final AnimationController _swipeController;
  double _rawSwipeDelta = 0.0;
  bool _swipeThresholdReached = false;

  bool _hasContentSelection = false;
  bool _hasReasoningSelection = false;
  Offset? _secondaryDownPosition;
  bool _secondaryDownAllowed = false;

  bool get _hasAnyTextSelection =>
      _hasContentSelection || _hasReasoningSelection;

  bool get _canEnterSelectionMode =>
      !widget.isSelectionMode &&
      widget.onEnterSelectionMode != null &&
      widget.message.status != MessageStatus.sending;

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
    _swipeController = AnimationController.unbounded(vsync: this, value: 0.0);
    final hasReasoningOrTools =
        (widget.message.reasoningContent?.isNotEmpty ?? false) ||
        widget.message.toolCalls.isNotEmpty;
    _isReasoningExpanded = widget.autoExpandThinking && hasReasoningOrTools;
    super.initState();
  }

  @override
  void dispose() {
    _swipeController.dispose();
    super.dispose();
  }

  double _applySwipeRubberBand(double raw) {
    final sign = raw < 0 ? -1.0 : 1.0;
    final abs = raw.abs();
    if (abs <= _swipeTriggerDistance) return raw;
    final excess = abs - _swipeTriggerDistance;
    final damped =
        _swipeTriggerDistance +
        (_swipeMaxVisualOffset - _swipeTriggerDistance) *
            (1.0 - math.exp(-excess / 64.0));
    return sign * damped;
  }

  void _handleHorizontalDragStart(DragStartDetails details) {
    if (!_canEnterSelectionMode) return;
    _swipeController.stop();
    _rawSwipeDelta = 0.0;
    _swipeThresholdReached = false;
  }

  void _handleHorizontalDragUpdate(DragUpdateDetails details) {
    if (!_canEnterSelectionMode) return;
    _rawSwipeDelta += details.delta.dx;
    _swipeController.value = _applySwipeRubberBand(_rawSwipeDelta);
    final crossed = _rawSwipeDelta.abs() >= _swipeTriggerDistance;
    if (crossed && !_swipeThresholdReached) {
      _swipeThresholdReached = true;
      AppHaptics.selection();
    } else if (!crossed && _swipeThresholdReached) {
      _swipeThresholdReached = false;
    }
  }

  void _springBackSwipe({double velocity = 0.0}) {
    final current = _swipeController.value;
    if (current.abs() < 0.5) {
      _swipeController.value = 0.0;
      return;
    }
    if (AppMotion.reduced(context)) {
      _swipeController.value = 0.0;
      return;
    }
    _swipeController.animateWith(
      AppSpring.snappy.simulation(from: current, to: 0.0, velocity: velocity),
    );
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    final primaryVelocity = details.primaryVelocity ?? 0.0;
    final triggered =
        _canEnterSelectionMode &&
        (_rawSwipeDelta.abs() >= _swipeTriggerDistance ||
            (primaryVelocity.abs() >= 650.0 && _rawSwipeDelta.abs() >= 22.0));
    final wasThresholdReached = _swipeThresholdReached;
    _rawSwipeDelta = 0.0;
    _swipeThresholdReached = false;
    _springBackSwipe(velocity: primaryVelocity.clamp(-1200.0, 1200.0));
    if (triggered) {
      if (!wasThresholdReached) {
        AppHaptics.selection();
      }
      widget.onEnterSelectionMode?.call(widget.message);
    }
  }

  void _handleHorizontalDragCancel() {
    _rawSwipeDelta = 0.0;
    _swipeThresholdReached = false;
    _springBackSwipe();
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (isDesktopTargetPlatform &&
        _canEnterSelectionMode &&
        event.kind == PointerDeviceKind.mouse &&
        (event.buttons & kSecondaryMouseButton) != 0) {
      _secondaryDownPosition = event.position;
      _secondaryDownAllowed = !_hasAnyTextSelection;
      return;
    }
    _secondaryDownPosition = null;
    _secondaryDownAllowed = false;
  }

  void _handlePointerUp(PointerUpEvent event) {
    final downPos = _secondaryDownPosition;
    final allowed = _secondaryDownAllowed;
    _secondaryDownPosition = null;
    _secondaryDownAllowed = false;
    if (!allowed || downPos == null || !_canEnterSelectionMode) return;
    if (_hasAnyTextSelection) return;
    if ((event.position - downPos).distance <= _secondaryTapSlop) {
      widget.onEnterSelectionMode?.call(widget.message);
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _secondaryDownPosition = null;
    _secondaryDownAllowed = false;
  }

  void _updateContentSelection(bool hasSelection) {
    if (_hasContentSelection == hasSelection) return;
    setState(() => _hasContentSelection = hasSelection);
  }

  void _updateReasoningSelection(bool hasSelection) {
    if (_hasReasoningSelection == hasSelection) return;
    setState(() => _hasReasoningSelection = hasSelection);
  }

  SelectableRegionContextMenuBuilder? get _selectableContextMenuBuilder {
    if (isDesktopTargetPlatform &&
        _canEnterSelectionMode &&
        !_hasAnyTextSelection) {
      return null;
    }
    return (context, selectableRegionState) =>
        AdaptiveTextSelectionToolbar.selectableRegion(
          selectableRegionState: selectableRegionState,
        );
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
        showAppToast(
          context,
          message: l10n.copySuccess,
          tone: AppToastTone.success,
        );
      }
    } catch (error) {
      if (mounted) {
        showAppToast(
          context,
          message: l10n.copyError(error.toString()),
          tone: AppToastTone.error,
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
      showAppToast(
        context,
        message: e.toString(),
        tone: AppToastTone.error,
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
            ? AppColors.accent(context)
            : AppColors.labelSecondary(context);

        return Semantics(
          button: true,
          label: isActive ? l10n.voiceStopReading : l10n.voiceReadAloud,
          child: AppPressable(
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
      _hasContentSelection = false;
      _hasReasoningSelection = false;
      _secondaryDownPosition = null;
      _secondaryDownAllowed = false;
      _swipeController.value = 0.0;
      _cachedToolCallsSource = null;
      _cachedComputerUseFrames = const <ComputerUsePreviewFrame>[];
      _isReasoningExpanded = widget.autoExpandThinking && hasReasoningOrTools;
      updateKeepAlive();
      return;
    }

    if (widget.isSelectionMode && !oldWidget.isSelectionMode) {
      _hasContentSelection = false;
      _hasReasoningSelection = false;
      _secondaryDownPosition = null;
      _secondaryDownAllowed = false;
      if (_swipeController.value.abs() > 0.5) {
        _springBackSwipe();
      }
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
        : AppColors.labelSecondary(context);

    return AppPressable(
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
      child: AppDisclosureGroup(
        isExpanded: _isReasoningExpanded,
        onChanged: (expanded) {
          setState(() {
            _userToggledReasoning = true;
            _isReasoningExpanded = expanded;
          });
          updateKeepAlive();
        },
        radius: AppRadius.md,
        header: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasReasoning ? CupertinoIcons.lightbulb : CupertinoIcons.wrench,
              size: 14.5,
              color: AppColors.accent(context),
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
                style: AppTypography.subheadline(
                  context,
                  color: AppColors.labelSecondary(context),
                  weight: FontWeight.w500,
                ),
              ),
            ),
            if (hasRunningToolCalls || isActivelyReasoning) ...[
              const SizedBox(width: 8),
              const AppLoadingIndicator(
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
                      color: AppColors.hairline(context),
                      width: 1.5,
                    ),
                  ),
                ),
                child: SelectableRegion(
                  selectionControls: cupertinoTextSelectionControls,
                  onSelectionChanged: (content) => _updateReasoningSelection(
                    content?.plainText.isNotEmpty ?? false,
                  ),
                  contextMenuBuilder: _selectableContextMenuBuilder,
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

  Widget _buildSelectionCheckbox(BuildContext context) {
    final accent = AppColors.accent(context);
    final selected = widget.isSelected;
    final reduced = AppMotion.reduced(context);

    return AnimatedSize(
      duration: reduced
          ? AppMotion.reducedDuration
          : AppSpring.snappy.approximateDuration,
      curve: AppSpring.snappy.approximateCurve,
      alignment: Alignment.centerLeft,
      child: widget.isSelectionMode
          ? Padding(
              padding: const EdgeInsets.only(right: 10, top: 4),
              child: AnimatedContainer(
                duration: reduced
                    ? AppMotion.reducedDuration
                    : const Duration(milliseconds: 160),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? accent : CupertinoColors.transparent,
                  border: Border.all(
                    color: selected
                        ? accent
                        : AppColors.labelTertiary(context),
                    width: 1.6,
                  ),
                ),
                child: AnimatedScale(
                  scale: selected ? 1.0 : 0.0,
                  duration: reduced
                      ? AppMotion.reducedDuration
                      : const Duration(milliseconds: 160),
                  curve: AppSpring.snappy.approximateCurve,
                  child: const Icon(
                    CupertinoIcons.checkmark_alt,
                    size: 13.5,
                    color: CupertinoColors.white,
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildSwipeSelectionHint(BuildContext context, double offset) {
    final abs = offset.abs();
    if (abs <= 2.0) return const SizedBox.shrink();
    final progress = (abs / _swipeTriggerDistance).clamp(0.0, 1.0);
    final active = abs >= _swipeTriggerDistance;
    final accent = AppColors.accent(context);

    return Positioned.fill(
      child: IgnorePointer(
        child: Align(
          alignment: offset > 0 ? Alignment.centerLeft : Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Opacity(
              opacity: progress,
              child: Transform.scale(
                scale: 0.72 + 0.28 * progress,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? accent
                        : accent.withValues(alpha: 0.16),
                  ),
                  child: Icon(
                    CupertinoIcons.checkmark_alt,
                    size: 15,
                    color: active ? CupertinoColors.white : accent,
                  ),
                ),
              ),
            ),
          ),
        ),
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

    final isDark = brightness == Brightness.dark;
    final selectionColor = widget.message.isUser
        ? CupertinoColors.white.withValues(alpha: 0.4)
        : AppColors.accent(context).withValues(alpha: 0.35);

    final bubbleRow = AnimatedContainer(
      duration: AppMotion.reduced(context)
          ? AppMotion.reducedDuration
          : const Duration(milliseconds: 160),
      padding: widget.isSelectionMode
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 6)
          : const EdgeInsets.symmetric(vertical: 6),
      decoration: widget.isSelectionMode && widget.isSelected
          ? AppShape.decoration(
              radius: AppRadius.lg,
              color: AppColors.accent(context).withValues(
                alpha: isDark ? 0.16 : 0.09,
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSelectionCheckbox(context),
          Expanded(
            child: IgnorePointer(
              ignoring: widget.isSelectionMode,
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
                                          MediaQuery.sizeOf(context).width *
                                              0.75,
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
                                    ? AppShape.decoration(
                                        radius: AppTokens.radiusBubble,
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            AppColors.accent(context),
                                            Color.lerp(
                                              AppColors.accent(context),
                                              const Color(0xFF000000),
                                              0.16,
                                            )!,
                                          ],
                                        ),
                                        shadows: [
                                          BoxShadow(
                                            color: AppColors.accent(
                                              context,
                                            ).withValues(alpha: 0.22),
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
                                        hasRunningToolCalls:
                                            hasRunningToolCalls,
                                        isActivelyReasoning:
                                            isActivelyReasoning,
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
                                        onSelectionChanged: (content) =>
                                            _updateContentSelection(
                                              content?.plainText.isNotEmpty ??
                                                  false,
                                            ),
                                        contextMenuBuilder:
                                            _selectableContextMenuBuilder,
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
                                        padding: const EdgeInsets.only(
                                          bottom: 4,
                                        ),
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
                                            widget.message.variants.length >
                                                1 &&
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
        ],
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _handlePointerDown,
          onPointerUp: _handlePointerUp,
          onPointerCancel: _handlePointerCancel,
          child: GestureDetector(
            behavior: widget.isSelectionMode
                ? HitTestBehavior.opaque
                : HitTestBehavior.translucent,
            onTap: widget.isSelectionMode
                ? () {
                    AppHaptics.selection();
                    widget.onToggleSelection?.call(widget.message);
                  }
                : null,
            onLongPress: widget.isSelectionMode ? null : _showMessageMenu,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              dragStartBehavior: DragStartBehavior.down,
              supportedDevices: const <PointerDeviceKind>{
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
              },
              onHorizontalDragStart:
                  _canEnterSelectionMode ? _handleHorizontalDragStart : null,
              onHorizontalDragUpdate:
                  _canEnterSelectionMode ? _handleHorizontalDragUpdate : null,
              onHorizontalDragEnd:
                  _canEnterSelectionMode ? _handleHorizontalDragEnd : null,
              onHorizontalDragCancel:
                  _canEnterSelectionMode ? _handleHorizontalDragCancel : null,
              child: AnimatedBuilder(
                animation: _swipeController,
                child: bubbleRow,
                builder: (context, child) {
                  final offset = _swipeController.value;
                  if (offset.abs() <= 0.1) return child!;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _buildSwipeSelectionHint(context, offset),
                      Transform.translate(
                        offset: Offset(offset, 0),
                        child: child,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
