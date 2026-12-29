import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/file_service.dart';
import '../services/ai_service.dart';
import '../services/voice/voice_input_service.dart';
import '../models/attachment.dart';
import '../models/prompt_preset.dart';
import '../utils/app_theme.dart';
import '../utils/platform_utils.dart';
import 'preset_avatar.dart';
import 'attachment_preview_chip.dart';
import 'preset_unavailable_dialog.dart';
import 'voice_model_prompt.dart';

class ChatInput extends StatefulWidget {
  final void Function(String, List<Attachment>) onSendMessage;
  final void Function()? onStopGenerating;
  final void Function(List<Attachment>)? onAttachmentsSelected;
  final bool enabled;
  final bool thinkingMode;
  final void Function(bool)? onThinkingModeChanged;
  final bool promptPresetEnabled;
  final void Function(bool)? onPromptPresetEnabledChanged;
  final String currentPresetId;
  final void Function(String)? onPresetSelected;
  final List<PromptPreset> presets;
  final bool currentPresetUnavailable;
  final void Function()? onShowModelSelector;
  final String currentModelName;
  final bool isGenerating;
  final Color? backerColor;

  const ChatInput({
    super.key,
    required this.onSendMessage,
    this.onStopGenerating,
    this.onAttachmentsSelected,
    this.enabled = true,
    this.thinkingMode = false,
    this.onThinkingModeChanged,
    this.promptPresetEnabled = false,
    this.onPromptPresetEnabledChanged,
    this.currentPresetId = '',
    this.onPresetSelected,
    this.presets = const [],
    this.currentPresetUnavailable = false,
    this.onShowModelSelector,
    this.currentModelName = '',
    this.isGenerating = false,
    this.backerColor,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final FocusNode _focusNode = FocusNode(
    onKeyEvent: _handleInputKeyEvent,
  );
  final FileService _fileService = FileService();
  final VoiceInputService _voiceInput = VoiceInputService.instance;
  bool _canSend = false;
  bool _isFocused = false;
  bool _ownsVoiceRecording = false;
  List<Attachment> _attachments = [];

  @override
  void initState() {
    super.initState();
    _canSend = widget.isGenerating;
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
    _voiceInput.stateNotifier.addListener(_onVoiceStateChanged);
  }

  void _onVoiceStateChanged() {
    if (!mounted) return;
    setState(() {});
  }

  String _formatVoiceDuration(Duration duration) {
    final mins = duration.inMinutes.toString().padLeft(2, '0');
    final secs = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Future<void> _startVoiceInput() async {
    if (!widget.enabled || _voiceInput.state.isBusy) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      _ownsVoiceRecording = true;
      await _voiceInput.startRecording();
    } on VoiceModelNotInstalledException catch (e) {
      _ownsVoiceRecording = false;
      if (!mounted) return;
      await showVoiceModelMissingDialog(context, missingSpec: e.spec);
    } on VoicePermissionDeniedException {
      _ownsVoiceRecording = false;
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceMicPermissionDenied,
        tone: AppToastTone.error,
        duration: const Duration(milliseconds: 3000),
      );
    } catch (e) {
      _ownsVoiceRecording = false;
      if (!mounted) return;
      showAppToast(
        context,
        message: e.toString(),
        tone: AppToastTone.error,
      );
    }
  }

  Future<void> _finishVoiceInput() async {
    if (!_voiceInput.state.isRecording) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      final text = await _voiceInput.stopAndTranscribe();
      _ownsVoiceRecording = false;
      if (!mounted) return;
      if (text.isEmpty) {
        showAppToast(
          context,
          message: l10n.voiceTestAsrEmpty,
          tone: AppToastTone.info,
        );
        return;
      }
      final existing = _controller.text;
      final needsSpace =
          existing.isNotEmpty &&
          !existing.endsWith(' ') &&
          !existing.endsWith('\n') &&
          RegExp(r'[A-Za-z0-9]$').hasMatch(existing) &&
          RegExp(r'^[A-Za-z0-9]').hasMatch(text);
      final combined = existing.isEmpty
          ? text
          : (needsSpace ? '$existing $text' : '$existing$text');
      _controller.value = TextEditingValue(
        text: combined,
        selection: TextSelection.collapsed(offset: combined.length),
      );
      _focusNode.requestFocus();
    } catch (e) {
      _ownsVoiceRecording = false;
      if (!mounted) return;
      showAppToast(
        context,
        message: e.toString(),
        tone: AppToastTone.error,
      );
    }
  }

  Future<void> _cancelVoiceInput() async {
    _ownsVoiceRecording = false;
    await _voiceInput.cancelRecording();
  }

  void _onFocusChanged() {
    final nextFocused = _focusNode.hasFocus;
    if (mounted && nextFocused != _isFocused) {
      setState(() => _isFocused = nextFocused);
    }
  }

  KeyEventResult _handleInputKeyEvent(FocusNode node, KeyEvent event) {
    if (!isDesktopTargetPlatform) {
      return KeyEventResult.ignored;
    }
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final isEnter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!isEnter) {
      return KeyEventResult.ignored;
    }

    // 输入法组词（CJK IME 候选确认）期间放行回车，避免误发消息。
    final composing = _controller.value.composing;
    if (composing.isValid && !composing.isCollapsed) {
      return KeyEventResult.ignored;
    }

    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed) {
      // Shift+Enter 换行：交给多行 CupertinoTextField 执行默认换行。
      return KeyEventResult.ignored;
    }
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }

    // 长按 Enter 触发的 KeyRepeat 直接吞掉，避免发送清空后又落入多余换行符。
    if (event is KeyRepeatEvent) {
      return KeyEventResult.handled;
    }

    // 桌面端纯 Enter 发送（生成中或空内容时消费事件，不插入空行也不误停生成）。
    if (!widget.isGenerating && _canSend && !_isSending) {
      unawaited(_sendMessage());
    }
    return KeyEventResult.handled;
  }

  void _onTextChanged() {
    // 如果正在生成，按钮应该始终可点击（用于停止）
    final nextCanSend = widget.isGenerating
        ? true
        : (_controller.text.trim().isNotEmpty || _attachments.isNotEmpty) &&
              widget.enabled;
    if (nextCanSend != _canSend && mounted) {
      setState(() {
        _canSend = nextCanSend;
      });
    }
  }

  void _updateAttachments(List<Attachment> newAttachments) {
    setState(() {
      _attachments = newAttachments;
    });
    _onTextChanged();
  }

  void _removeAttachment(Attachment attachment) {
    final newAttachments = List<Attachment>.from(_attachments);
    newAttachments.remove(attachment);
    _updateAttachments(newAttachments);
  }

  @override
  void didUpdateWidget(ChatInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.isGenerating != widget.isGenerating) {
      _onTextChanged();
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  void _handlePresetTap(AppLocalizations l10n, PromptPreset preset) {
    if (preset.isBroken) {
      showAppAlertDialog<void>(
        context: context,
        title: preset.name,
        message: l10n.presetBrokenReason(
          preset.brokenReason ?? l10n.presetBrokenLabel,
        ),
        actions: [
          AppDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      return;
    }
    widget.onPresetSelected?.call(preset.id);
    if (!widget.promptPresetEnabled) {
      widget.onPromptPresetEnabledChanged?.call(true);
    }
  }

  List<AppPopoverItem> _buildPresetPopoverItems(AppLocalizations l10n) {
    return [
      for (final preset in widget.presets)
        AppPopoverItem(
          label: preset.isBroken
              ? '${preset.name} (${l10n.presetBrokenLabel})'
              : preset.name,
          icon: preset.isBroken
              ? CupertinoIcons.exclamationmark_triangle
              : CupertinoIcons.person_fill,
          selected:
              widget.promptPresetEnabled && widget.currentPresetId == preset.id,
          onTap: () => _handlePresetTap(l10n, preset),
        ),
      if (widget.promptPresetEnabled)
        AppPopoverItem(
          label: l10n.closePresetMode,
          icon: CupertinoIcons.xmark_circle,
          isDestructive: true,
          isDividerBefore: true,
          onTap: () => widget.onPromptPresetEnabledChanged?.call(false),
        ),
    ];
  }

  // 显示预设提示词选择菜单
  void _showPresetMenu({BuildContext? anchorContext}) {
    if (!widget.enabled || widget.presets.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;

    if (anchorContext != null && useWideLayout(MediaQuery.sizeOf(context))) {
      showAppPopoverMenu(
        anchorContext: anchorContext,
        preferAbove: true,
        width: 260,
        items: _buildPresetPopoverItems(l10n),
      );
      return;
    }

    final primaryColor = AppColors.accent(context);
    showAppActionSheet<void>(
      context: context,
      title: l10n.selectPresetRole,
      message: l10n.selectPresetRoleMessage,
      actions: [
        for (final preset in widget.presets)
          AppActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _handlePresetTap(l10n, preset);
            },
            child: Row(
              children: [
                PresetAvatar(
                  preset: preset,
                  size: 28,
                  iconColor: preset.isBroken
                      ? CupertinoColors.systemGrey2
                      : primaryColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              preset.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: preset.isBroken
                                    ? CupertinoColors.systemGrey2
                                    : AppColors.label(context),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (preset.author.isNotEmpty) ...[
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                preset.author,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.labelSecondary(context),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        preset.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: preset.isBroken
                              ? CupertinoColors.systemGrey2
                              : AppColors.labelSecondary(context),
                        ),
                      ),
                      if (preset.isBroken)
                        Text(
                          l10n.presetBrokenLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.red(context),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (widget.promptPresetEnabled &&
                    widget.currentPresetId == preset.id)
                  Icon(
                    CupertinoIcons.checkmark_alt,
                    color: primaryColor,
                  ),
              ],
            ),
          ),
        if (widget.promptPresetEnabled)
          AppActionSheetAction(
            label: l10n.closePresetMode,
            isDestructive: true,
            onPressed: () {
              Navigator.pop(context);
              widget.onPromptPresetEnabledChanged?.call(false);
            },
          ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  // 根据预设ID获取预设名称
  String _getPresetName(String presetId) {
    final l10n = AppLocalizations.of(context)!;
    final preset = widget.presets.firstWhere(
      (preset) => preset.id == presetId,
      orElse: () => PromptPreset(
        id: '',
        name: l10n.rolePlay,
        description: '',
        author: '',
        version: '',
        systemPrompt: '',
      ),
    );
    return preset.name;
  }

  void _showErrorDialog(String title, String message) {
    final l10n = AppLocalizations.of(context)!;
    showAppAlertDialog<void>(
      context: context,
      title: title,
      message: message,
      actions: [
        AppDialogAction(
          label: l10n.ok,
          isDefault: true,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Future<bool> _showWarningDialog(String title, String message) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showAppAlertDialog<bool>(
      context: context,
      title: title,
      message: message,
      actions: [
        AppDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        AppDialogAction(
          label: l10n.continueAction,
          isDefault: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    return result ?? false;
  }

  Future<void> _pickFile() async {
    if (!widget.enabled) return;

    try {
      final files = await FilePicker.pickFiles(type: FileType.any);

      if (files.isNotEmpty) {
        int totalSize = _attachments.fold<int>(
          0,
          (sum, att) => sum + (att.fileSize ?? 0),
        );
        final oversizedFiles = <String>[];

        for (final platformFile in files) {
          if (platformFile.path != null) {
            final file = File(platformFile.path!);
            if (await file.exists()) {
              final stat = await file.stat();
              totalSize += stat.size;

              if (stat.size > AIService.maxFileSizeForBase64) {
                oversizedFiles.add(
                  '${platformFile.name} (${_formatFileSize(stat.size)})',
                );
              }
            }
          }
        }

        if (totalSize > AIService.maxTotalAttachmentsSize) {
          if (!mounted) return;
          final l10n = AppLocalizations.of(context);
          if (l10n != null) {
            _showErrorDialog(
              l10n.fileTooLarge,
              l10n.fileTooLargeMessage(
                _formatFileSize(totalSize),
                _formatFileSize(AIService.maxTotalAttachmentsSize),
              ),
            );
          }
          return;
        }

        if (oversizedFiles.isNotEmpty) {
          if (!mounted) return;
          final l10n = AppLocalizations.of(context);
          if (l10n != null) {
            final proceed = await _showWarningDialog(
              l10n.fileTooLargeWarning,
              l10n.fileTooLargeWarningMessage(
                _formatFileSize(AIService.maxFileSizeForBase64),
                oversizedFiles.join('\n'),
              ),
            );
            if (!proceed) {
              return;
            }
          }
        }

        final attachments = <Attachment>[];

        for (final platformFile in files) {
          if (platformFile.path != null) {
            final file = File(platformFile.path!);
            try {
              final attachment = await _fileService.saveFileAndCreateAttachment(
                file,
                displayName: platformFile.name,
              );
              if (attachment != null) {
                attachments.add(attachment);
              }
            } catch (_) {
              // Skip files that cannot be saved.
            }
          }
        }

        if (!mounted) return;
        if (attachments.isNotEmpty) {
          final newAttachments = List<Attachment>.from(_attachments)
            ..addAll(attachments);
          _updateAttachments(newAttachments);

          if (widget.onAttachmentsSelected != null) {
            widget.onAttachmentsSelected!(attachments);
          }
        } else {
          final l10n = AppLocalizations.of(context);
          if (l10n != null) {
            _showErrorDialog(l10n.noValidFiles, l10n.noValidFilesMessage);
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (l10n != null) {
        _showErrorDialog(
          l10n.selectFileFailed,
          l10n.selectFileFailedMessage(
            e.toString().replaceAll('Exception: ', ''),
          ),
        );
      }
    }
  }

  bool _isSending = false;

  Future<void> _sendMessage() async {
    if (!_canSend || _isSending) return;

    if (widget.isGenerating) {
      AppHaptics.medium();
      // 正在生成时，点击按钮停止生成
      if (widget.onStopGenerating != null) {
        widget.onStopGenerating!();
      }
      return;
    }

    _isSending = true;
    try {
      AppHaptics.light();

      // 发送前校验角色预设；不可用时中止并保留输入框草稿。
      if (widget.promptPresetEnabled &&
          widget.currentPresetId.isNotEmpty &&
          widget.currentPresetUnavailable) {
        final l10n = AppLocalizations.of(context)!;
        final disableAndSend = await showPresetUnavailableDialog(context, l10n);
        if (!disableAndSend || !mounted) return;
        widget.onPromptPresetEnabledChanged?.call(false);
      }

      // 正常发送消息
      final attachmentsToSend = List<Attachment>.from(_attachments);
      widget.onSendMessage(_controller.text, attachmentsToSend);
      _controller.clear();
      _updateAttachments([]);
    } finally {
      _isSending = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));
    final accent = AppTokens.accent(context);
    final isWide = useWideLayout(MediaQuery.sizeOf(context));

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isWide ? 20 : 12,
              6,
              isWide ? 20 : 12,
              isWide ? 14 : 10,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSize(
                  duration: AppMotion.reduced(context)
                      ? Duration.zero
                      : AppSpring.smooth.approximateDuration,
                  curve: AppSpring.smooth.approximateCurve,
                  alignment: Alignment.bottomLeft,
                  child: _attachments.isEmpty
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AppGlassLayer(
                            tier: AppSurfaceTier.elevated,
                            showShadow: true,
                            backerColor: widget.backerColor,
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: _attachments
                                  .map(
                                    (attachment) => AttachmentPreviewChip(
                                      attachment: attachment,
                                      sizeLabel: _formatFileSize(
                                        attachment.fileSize ?? 0,
                                      ),
                                      onRemove: () =>
                                          _removeAttachment(attachment),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                ),
                AppSurface(
                  tier: AppSurfaceTier.elevated,
                  radius: 26,
                  showShadow: true,
                  backerColor: widget.backerColor,
                  borderWidth: _isFocused ? 1.2 : 0.75,
                  borderColorOverride: _isFocused
                      ? AppColors.accentBorder(context)
                      : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CupertinoTextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        scrollController: _scrollController,
                        enabled: widget.enabled,
                        minLines: 1,
                        maxLines: 8,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        padding: const EdgeInsets.fromLTRB(16, 13, 16, 8),
                        decoration: const BoxDecoration(
                          color: CupertinoColors.transparent,
                        ),
                        placeholder: widget.enabled
                            ? l10n.messageInputPlaceholder
                            : l10n.configureApiSettingsFirst,
                        placeholderStyle: TextStyle(
                          fontSize: 15.5,
                          height: 1.4,
                          fontFamilyFallback: fontFallback,
                          color: AppColors.labelTertiary(context),
                        ),
                        style: TextStyle(
                          fontSize: 15.5,
                          height: 1.45,
                          fontFamilyFallback: fontFallback,
                          color: AppColors.label(context),
                        ),
                        cursorColor: accent,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 0, 10, 9),
                        child: Row(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppPressable(
                                      onPressed:
                                          widget.enabled ? _pickFile : null,
                                      pressedScale: 0.90,
                                      // 与外层 radius: 26、左右边距 10 严格同心（26 - 10 = 16）
                                      radius: AppRadius.concentric(26, 10),
                                      backgroundColor: AppColors.fill(context),
                                      enableHaptic: true,
                                      child: SizedBox(
                                        width: 30,
                                        height: 30,
                                        child: Icon(
                                          CupertinoIcons.plus,
                                          size: 16,
                                          color: widget.enabled
                                              ? AppColors.labelSecondary(
                                                  context,
                                                )
                                              : AppColors.labelTertiary(
                                                  context,
                                                ),
                                        ),
                                      ),
                                    ),
                                    if (widget.onThinkingModeChanged != null) ...[
                                      const SizedBox(width: 6),
                                      _buildThinkingPill(context, l10n),
                                    ],
                                    if (widget.onPromptPresetEnabledChanged !=
                                            null &&
                                        widget.presets.isNotEmpty) ...[
                                      const SizedBox(width: 6),
                                      _buildPresetPill(context, l10n),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (_voiceInput.state.isBusy)
                              _buildVoiceActiveControls(context, l10n, accent)
                            else if (!widget.isGenerating) ...[
                              _buildVoiceMicButton(context, l10n),
                              const SizedBox(width: 6),
                              _buildSendMorphButton(context, accent),
                            ] else
                              _buildSendMorphButton(context, accent),
                          ],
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

  Widget _buildVoiceMicButton(BuildContext context, AppLocalizations l10n) {
    return Semantics(
      button: true,
      label: l10n.voiceInputStartTooltip,
      child: AppPressable(
        onPressed: widget.enabled ? _startVoiceInput : null,
        pressedScale: 0.90,
        radius: 16,
        backgroundColor: AppColors.fill(context),
        enableHaptic: true,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            CupertinoIcons.mic_fill,
            size: 15.5,
            color: widget.enabled
                ? AppColors.labelSecondary(context)
                : AppColors.labelTertiary(context),
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceActiveControls(
    BuildContext context,
    AppLocalizations l10n,
    Color accent,
  ) {
    final recState = _voiceInput.state;
    if (recState.isTranscribing) {
      return Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: AppShape.decoration(
          radius: 16,
          color: AppColors.accentFill(context),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CupertinoActivityIndicator(radius: 7),
            const SizedBox(width: 7),
            Text(
              l10n.voiceInputTranscribing,
              style: AppTypography.footnote(
                context,
                color: accent,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    final barWidth = (recState.amplitude * 22).clamp(3.0, 22.0);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: AppShape.decoration(
            radius: 16,
            color: AppColors.red(context).withValues(alpha: 0.14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: AppColors.red(context),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.voiceInputRecording(
                  _formatVoiceDuration(recState.duration),
                ),
                style: AppTypography.footnote(
                  context,
                  color: AppColors.red(context),
                  tabularFigures: true,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 6),
              Container(
                width: 22,
                height: 4,
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: AppColors.red(context).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 80),
                  width: barWidth,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.red(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        AppPressable(
          onPressed: _cancelVoiceInput,
          pressedScale: 0.90,
          radius: 16,
          backgroundColor: AppColors.fill(context),
          enableHaptic: true,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(
              CupertinoIcons.xmark,
              size: 14.5,
              color: AppColors.labelSecondary(context),
            ),
          ),
        ),
        const SizedBox(width: 6),
        AppPressable(
          onPressed: _finishVoiceInput,
          pressedScale: 0.90,
          radius: 16,
          backgroundColor: accent,
          enableHaptic: true,
          child: const SizedBox(
            width: 32,
            height: 32,
            child: Icon(
              CupertinoIcons.checkmark_alt,
              size: 17,
              color: CupertinoColors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSendMorphButton(BuildContext context, Color accent) {
    final generating = widget.isGenerating;
    final reduced = AppMotion.reduced(context);
    final bg = _canSend
        ? (generating ? AppColors.red(context) : accent)
        : AppColors.fill(context);
    final fg =
        _canSend ? CupertinoColors.white : AppColors.labelTertiary(context);

    return AppPressable(
      onPressed: _canSend ? _sendMessage : null,
      pressedScale: 0.88,
      radius: generating ? 10 : 16,
      child: AnimatedContainer(
        duration: reduced
            ? Duration.zero
            : AppSpring.bouncy.approximateDuration,
        curve: AppSpring.bouncy.approximateCurve,
        width: 32,
        height: 32,
        decoration: AppShape.decoration(
          radius: generating ? 10 : 16,
          color: bg,
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 200),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              return ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: Icon(
              generating ? CupertinoIcons.stop_fill : CupertinoIcons.arrow_up,
              key: ValueKey(generating),
              size: generating ? 13.5 : 17,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThinkingPill(BuildContext context, AppLocalizations l10n) {
    final active = widget.thinkingMode;
    final fgColor = !widget.enabled
        ? AppColors.labelTertiary(context)
        : (active
            ? AppColors.accent(context)
            : AppColors.labelSecondary(context));

    return AppPressable(
      onPressed: widget.enabled && widget.onThinkingModeChanged != null
          ? () => widget.onThinkingModeChanged!(!widget.thinkingMode)
          : null,
      pressedScale: 0.94,
      radius: AppRadius.concentric(26, 10),
      backgroundColor:
          active ? AppColors.accentFill(context) : AppColors.fillSoft(context),
      enableHaptic: true,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      child: SizedBox(
        height: 30,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? CupertinoIcons.lightbulb_fill : CupertinoIcons.lightbulb,
              size: 14.5,
              color: fgColor,
            ),
            const SizedBox(width: 5),
            Text(
              l10n.deepThinking,
              style: AppTypography.footnote(
                context,
                color: fgColor,
              ).copyWith(
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetPill(BuildContext context, AppLocalizations l10n) {
    final active =
        widget.promptPresetEnabled && widget.currentPresetId.isNotEmpty;
    final unavailable = active && widget.currentPresetUnavailable;
    final fgColor = !widget.enabled
        ? AppColors.labelTertiary(context)
        : unavailable
            ? AppColors.red(context)
            : (active
                ? AppColors.accent(context)
                : AppColors.labelSecondary(context));
    final bgColor = unavailable
        ? AppColors.red(context).withValues(alpha: 0.14)
        : (active
            ? AppColors.accentFill(context)
            : AppColors.fillSoft(context));
    final label = active
        ? (unavailable
            ? l10n.presetUnavailableBadge
            : _getPresetName(widget.currentPresetId))
        : l10n.rolePlay;

    Widget buildPill(VoidCallback? onPressed) {
      return AppPressable(
        onPressed: onPressed,
        pressedScale: 0.95,
        radius: AppRadius.concentric(26, 10),
        backgroundColor: bgColor,
        enableHaptic: true,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 168, minHeight: 30),
          child: SizedBox(
            height: 30,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CupertinoIcons.person_fill, size: 14, color: fgColor),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.footnote(
                      context,
                      color: fgColor,
                    ).copyWith(
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                Icon(CupertinoIcons.chevron_down, size: 11, color: fgColor),
              ],
            ),
          ),
        ),
      );
    }

    if (widget.enabled &&
        widget.presets.isNotEmpty &&
        useWideLayout(MediaQuery.sizeOf(context))) {
      return AppGlassMenu(
        width: 260,
        alignment: GlassMenuAlignment.bottomLeft,
        items: _buildPresetPopoverItems(l10n),
        triggerBuilder: (_, toggle) => buildPill(toggle),
      );
    }

    return Builder(
      builder: (pillContext) => buildPill(
        widget.enabled ? () => _showPresetMenu(anchorContext: pillContext) : null,
      ),
    );
  }

  @override
  void dispose() {
    _voiceInput.stateNotifier.removeListener(_onVoiceStateChanged);
    if (_ownsVoiceRecording && _voiceInput.state.isRecording) {
      _voiceInput.cancelRecording();
    }
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
