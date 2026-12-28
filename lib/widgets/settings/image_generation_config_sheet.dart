import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../ai/providers/image_generation_client.dart';
import '../../ai/tools/builtin_image_generation_tool.dart';
import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/ai_platform.dart';
import '../../utils/import_file_picker.dart';
import '../../utils/platform_utils.dart';
import 'settings_detail_nav_scope.dart';
import 'settings_page_scaffold.dart';
import 'settings_switch_tile.dart';

/// 图像生成设置弹窗保存结果。
class ImageGenerationSettingsResult {
  const ImageGenerationSettingsResult({
    required this.platformId,
    required this.model,
    required this.lowModeration,
    required this.comfyUiConfig,
  });

  final String platformId;
  final String model;
  final bool lowModeration;
  final ComfyUiConfig comfyUiConfig;
}

/// 弹出统一的图像生成设置窗口（桌面双栏设置内压入页内返回栈，独立桌面端弹窗，移动端全屏路由页）。
Future<ImageGenerationSettingsResult?> showImageGenerationConfigPicker(
  BuildContext context, {
  required String initialPlatformId,
  required String initialModel,
  required bool initialLowModeration,
  required ComfyUiConfig initialComfyUiConfig,
  required List<AIPlatform> configuredPlatforms,
}) {
  final l10n = AppLocalizations.of(context)!;
  final detailNav = SettingsDetailNavScope.maybeOf(context);
  if (detailNav != null) {
    return detailNav.pushSubPage<ImageGenerationSettingsResult>(
      SettingsPageScaffold(
        title: l10n.imageGenerationSection,
        embedded: true,
        child: _ImageGenerationConfigContent(
          initialPlatformId: initialPlatformId,
          initialModel: initialModel,
          initialLowModeration: initialLowModeration,
          initialComfyUiConfig: initialComfyUiConfig,
          configuredPlatforms: configuredPlatforms,
          showHeader: false,
          embeddedInPage: true,
          onSaved: (result) =>
              detailNav.popSubPage<ImageGenerationSettingsResult>(result),
          onCancelled: () =>
              detailNav.popSubPage<ImageGenerationSettingsResult>(),
        ),
      ),
      parentTitle: l10n.toolManagement,
    );
  }

  final isWide = useWideLayout(MediaQuery.sizeOf(context));

  if (isWide) {
    return showAppModalWindow<ImageGenerationSettingsResult>(
      context: context,
      title: l10n.imageGenerationSection,
      maxWidth: 520,
      maxHeight: 580,
      builder: (_) => _ImageGenerationConfigContent(
        initialPlatformId: initialPlatformId,
        initialModel: initialModel,
        initialLowModeration: initialLowModeration,
        initialComfyUiConfig: initialComfyUiConfig,
        configuredPlatforms: configuredPlatforms,
        showHeader: false,
      ),
    );
  }

  return Navigator.of(
    context,
    rootNavigator: true,
  ).push<ImageGenerationSettingsResult>(
    CupertinoPageRoute<ImageGenerationSettingsResult>(
      builder: (_) => SettingsPageScaffold(
        title: l10n.imageGenerationSection,
        child: _ImageGenerationConfigContent(
          initialPlatformId: initialPlatformId,
          initialModel: initialModel,
          initialLowModeration: initialLowModeration,
          initialComfyUiConfig: initialComfyUiConfig,
          configuredPlatforms: configuredPlatforms,
          showHeader: false,
          embeddedInPage: true,
          fullScreenPage: true,
        ),
      ),
    ),
  );
}

class _ImageGenerationConfigContent extends StatefulWidget {
  const _ImageGenerationConfigContent({
    required this.initialPlatformId,
    required this.initialModel,
    required this.initialLowModeration,
    required this.initialComfyUiConfig,
    required this.configuredPlatforms,
    required this.showHeader,
    this.embeddedInPage = false,
    this.fullScreenPage = false,
    this.onSaved,
    this.onCancelled,
  });

  final String initialPlatformId;
  final String initialModel;
  final bool initialLowModeration;
  final ComfyUiConfig initialComfyUiConfig;
  final List<AIPlatform> configuredPlatforms;
  final bool showHeader;
  final bool embeddedInPage;
  final bool fullScreenPage;
  final ValueChanged<ImageGenerationSettingsResult>? onSaved;
  final VoidCallback? onCancelled;

  @override
  State<_ImageGenerationConfigContent> createState() =>
      _ImageGenerationConfigContentState();
}

class _ImageGenerationConfigContentState
    extends State<_ImageGenerationConfigContent> {
  static const String _placeholderSpec =
      '{{prompt}}, {{negative_prompt}}, {{seed}}, {{width}}, {{height}}, {{image}}';

  late String _selectedPlatformId;
  late bool _lowModeration;
  late ComfyUiWorkflowMode _comfyMode;

  late final TextEditingController _modelController;
  late final TextEditingController _comfyUrlController;
  late final TextEditingController _comfyCheckpointController;
  late final TextEditingController _comfyNegativeController;
  late final TextEditingController _comfyWidthController;
  late final TextEditingController _comfyHeightController;
  late final TextEditingController _comfyStepsController;
  late final TextEditingController _comfyCfgController;
  late final TextEditingController _comfyWorkflowController;

  List<String> _fetchedCheckpoints = const [];
  bool _isFetchingCheckpoints = false;
  String? _comfyStatusMessage;
  bool _comfyStatusIsError = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _selectedPlatformId = widget.initialPlatformId;
    _lowModeration = widget.initialLowModeration;
    final comfy = widget.initialComfyUiConfig;
    _comfyMode = comfy.mode;

    _modelController = TextEditingController(text: widget.initialModel);
    _comfyUrlController = TextEditingController(text: comfy.baseUrl);
    _comfyCheckpointController = TextEditingController(text: comfy.checkpoint);
    _comfyNegativeController = TextEditingController(
      text: comfy.negativePrompt,
    );
    _comfyWidthController = TextEditingController(text: '${comfy.width}');
    _comfyHeightController = TextEditingController(text: '${comfy.height}');
    _comfyStepsController = TextEditingController(text: '${comfy.steps}');
    _comfyCfgController = TextEditingController(text: '${comfy.cfg}');
    _comfyWorkflowController = TextEditingController(
      text: comfy.customWorkflowJson,
    );
  }

  @override
  void dispose() {
    _modelController.dispose();
    _comfyUrlController.dispose();
    _comfyCheckpointController.dispose();
    _comfyNegativeController.dispose();
    _comfyWidthController.dispose();
    _comfyHeightController.dispose();
    _comfyStepsController.dispose();
    _comfyCfgController.dispose();
    _comfyWorkflowController.dispose();
    super.dispose();
  }

  bool get _isComfyUiSelected =>
      _selectedPlatformId == ImageGenerationTarget.comfyUiPlatformId;

  ComfyUiConfig _buildComfyUiConfig() {
    final width =
        int.tryParse(_comfyWidthController.text.trim()) ??
        ComfyUiConfig.defaultWidth;
    final height =
        int.tryParse(_comfyHeightController.text.trim()) ??
        ComfyUiConfig.defaultHeight;
    final steps =
        int.tryParse(_comfyStepsController.text.trim()) ??
        ComfyUiConfig.defaultSteps;
    final cfg =
        double.tryParse(_comfyCfgController.text.trim()) ??
        ComfyUiConfig.defaultCfg;

    return widget.initialComfyUiConfig.copyWith(
      baseUrl: _comfyUrlController.text.trim().isEmpty
          ? ComfyUiConfig.defaultBaseUrl
          : _comfyUrlController.text.trim(),
      mode: _comfyMode,
      checkpoint: _comfyCheckpointController.text.trim(),
      negativePrompt: _comfyNegativeController.text.trim(),
      width: width.clamp(256, 4096),
      height: height.clamp(256, 4096),
      steps: steps.clamp(1, 150),
      cfg: cfg.clamp(0.5, 30.0),
      customWorkflowJson: _comfyWorkflowController.text.trim(),
    );
  }

  Future<void> _fetchComfyCheckpoints() async {
    final l10n = AppLocalizations.of(context)!;
    final url = _comfyUrlController.text.trim();
    if (!ComfyUiConfig.isValidBaseUrl(url)) {
      setState(() {
        _comfyStatusMessage = l10n.comfyUiInvalidServerUrl;
        _comfyStatusIsError = true;
      });
      return;
    }

    setState(() {
      _isFetchingCheckpoints = true;
      _comfyStatusMessage = null;
      _comfyStatusIsError = false;
      _validationError = null;
    });

    final client = ComfyUiImageClient();
    try {
      final models = await client.fetchCheckpoints(url);
      if (!mounted) return;
      setState(() {
        _fetchedCheckpoints = models;
        _isFetchingCheckpoints = false;
        if (models.isEmpty) {
          _comfyStatusMessage = l10n.comfyUiNoModelsFound;
          _comfyStatusIsError = false;
        } else {
          _comfyStatusMessage = l10n.comfyUiModelsLoaded(models.length);
          _comfyStatusIsError = false;
          if (_comfyCheckpointController.text.trim().isEmpty) {
            _comfyCheckpointController.text = models.first;
          }
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isFetchingCheckpoints = false;
        _comfyStatusMessage = l10n.comfyUiConnectionFailed;
        _comfyStatusIsError = true;
      });
    } finally {
      client.close();
    }
  }

  Future<void> _importWorkflowJson() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final picked = await pickImportFile(
        allowedExtensions: const ['json'],
        dialogTitle: l10n.comfyUiImportWorkflowButton,
      );
      if (picked == null) return;
      if (!hasAllowedImportExtension(picked.name, const ['json'])) {
        if (!mounted) return;
        setState(() => _validationError = l10n.comfyUiWorkflowInvalidJson);
        return;
      }

      if (picked.path == null || picked.path!.isEmpty) return;
      final content = await File(picked.path!).readAsString();

      final err = ComfyUiConfig.validateApiWorkflowJson(content);
      if (!mounted) return;
      if (err == 'ui_format') {
        setState(() {
          _validationError = l10n.comfyUiWorkflowUiFormatError;
        });
        return;
      }
      if (err != null) {
        setState(() {
          _validationError = l10n.comfyUiWorkflowInvalidJson;
        });
        return;
      }

      final formatted = const JsonEncoder.withIndent(
        '  ',
      ).convert(jsonDecode(content));
      setState(() {
        _comfyWorkflowController.text = formatted;
        _validationError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _validationError = l10n.comfyUiWorkflowInvalidJson);
    }
  }

  void _onSave() {
    final l10n = AppLocalizations.of(context)!;
    final comfyConfig = _buildComfyUiConfig();

    if (_isComfyUiSelected) {
      if (!ComfyUiConfig.isValidBaseUrl(_comfyUrlController.text.trim())) {
        setState(() => _validationError = l10n.comfyUiInvalidServerUrl);
        return;
      }
      if (_comfyMode == ComfyUiWorkflowMode.standard) {
        if (comfyConfig.checkpoint.isEmpty) {
          setState(() => _validationError = l10n.comfyUiCheckpointRequired);
          return;
        }
      } else {
        final workflowErr = ComfyUiConfig.validateApiWorkflowJson(
          comfyConfig.customWorkflowJson,
        );
        if (workflowErr == 'ui_format') {
          setState(
            () => _validationError = l10n.comfyUiWorkflowUiFormatError,
          );
          return;
        }
        if (workflowErr != null) {
          setState(() => _validationError = l10n.comfyUiWorkflowInvalidJson);
          return;
        }
      }
    }

    final result = ImageGenerationSettingsResult(
      platformId: _selectedPlatformId,
      model: _modelController.text.trim(),
      lowModeration: _lowModeration,
      comfyUiConfig: comfyConfig,
    );
    final onSaved = widget.onSaved;
    if (onSaved != null) {
      onSaved(result);
    } else {
      Navigator.of(context).pop(result);
    }
  }

  void _onCancel() {
    final onCancelled = widget.onCancelled;
    if (onCancelled != null) {
      onCancelled();
    } else {
      Navigator.of(context).pop();
    }
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final accent = AppColors.accent(context);
    return AppPressable(
      onPressed: onTap,
      radius: AppRadius.pill,
      pressedScale: 0.96,
      padding: EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: AppShape.decoration(
          radius: AppRadius.pill,
          color: selected
              ? accent.withValues(alpha: 0.16)
              : AppColors.fillSoft(context),
          side: BorderSide(
            color: selected
                ? accent.withValues(alpha: 0.45)
                : AppColors.hairline(context),
            width: 0.5,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.footnote(
            context,
            color: selected ? accent : AppColors.label(context),
          ).copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            height: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String placeholder,
    TextInputType? keyboardType,
    int minLines = 1,
    int maxLines = 1,
  }) {
    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: (_) {
        setState(() {
          if (_validationError != null) {
            _validationError = null;
          }
        });
      },
      style: AppTypography.body(context).copyWith(fontSize: 14),
      placeholderStyle: AppTypography.body(
        context,
        color: AppColors.labelTertiary(context),
      ).copyWith(fontSize: 13.5),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        color: AppColors.fillSoft(context),
        border: Border.all(
          color: AppColors.hairline(context),
          width: 0.5,
        ),
      ),
    );
  }

  Widget _buildFieldTitle(String label) {
    return Text(
      label,
      style: AppTypography.footnote(
        context,
        color: AppColors.labelSecondary(context),
      ).copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _buildPlatformSection(AppLocalizations l10n) {
    AIPlatform? selectedPlatform;
    for (final p in widget.configuredPlatforms) {
      if (p.id == _selectedPlatformId) {
        selectedPlatform = p;
        break;
      }
    }
    final suggestedModels = selectedPlatform == null
        ? const <String>[]
        : [
            ...selectedPlatform.availableModels.where(
              isKnownImageGenerationModel,
            ),
            ...selectedPlatform.availableModels.where(
              (m) => !isKnownImageGenerationModel(m),
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTextField(
          controller: _modelController,
          placeholder: l10n.imageGenerationModelPlaceholder,
        ),
        if (suggestedModels.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildSelectableList(
            items: suggestedModels,
            currentValue: _modelController.text.trim(),
            onSelect: (modelId) {
              setState(() => _modelController.text = modelId);
            },
          ),
        ],
        const SizedBox(height: 18),
        Container(
          decoration: AppShape.decoration(
            radius: AppRadius.md,
            color: AppColors.surface(context),
            side: BorderSide(color: AppColors.hairline(context), width: 0.5),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SettingsSwitchTile(
              title: l10n.gptImageLowModeration,
              subtitle: l10n.gptImageLowModerationDesc,
              value: _lowModeration,
              onChanged: (v) => setState(() => _lowModeration = v),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComfyUiSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFieldTitle(l10n.comfyUiServerUrlLabel),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _comfyUrlController,
                placeholder: l10n.comfyUiServerUrlPlaceholder,
                keyboardType: TextInputType.url,
              ),
            ),
            const SizedBox(width: 8),
            AppButton(
              label: _isFetchingCheckpoints
                  ? l10n.comfyUiFetchingModels
                  : l10n.comfyUiFetchModelsButton,
              compact: true,
              style: AppButtonStyle.tinted,
              fontSize: 13,
              onPressed: _isFetchingCheckpoints ? null : _fetchComfyCheckpoints,
            ),
          ],
        ),
        if (_comfyStatusMessage != null) ...[
          const SizedBox(height: 6),
          Text(
            _comfyStatusMessage!,
            style: AppTypography.caption(
              context,
              color: _comfyStatusIsError
                  ? AppColors.red(context)
                  : AppColors.green(context),
            ).copyWith(fontSize: 12),
          ),
        ],
        const SizedBox(height: 14),
        _buildFieldTitle(l10n.comfyUiWorkflowModeLabel),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildChip(
              label: l10n.comfyUiModeStandard,
              selected: _comfyMode == ComfyUiWorkflowMode.standard,
              onTap: () {
                setState(() {
                  _comfyMode = ComfyUiWorkflowMode.standard;
                  _validationError = null;
                });
              },
            ),
            _buildChip(
              label: l10n.comfyUiModeCustom,
              selected: _comfyMode == ComfyUiWorkflowMode.custom,
              onTap: () {
                setState(() {
                  _comfyMode = ComfyUiWorkflowMode.custom;
                  _validationError = null;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_comfyMode == ComfyUiWorkflowMode.standard) ...[
          _buildFieldTitle(l10n.comfyUiCheckpointLabel),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _comfyCheckpointController,
            placeholder: l10n.comfyUiCheckpointPlaceholder,
          ),
          if (_fetchedCheckpoints.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildSelectableList(
              items: _fetchedCheckpoints,
              currentValue: _comfyCheckpointController.text.trim(),
              onSelect: (ckpt) {
                setState(() {
                  _comfyCheckpointController.text = ckpt;
                  _validationError = null;
                });
              },
            ),
          ],
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              Widget buildParamField({
                required String label,
                required TextEditingController controller,
                required String placeholder,
                required TextInputType keyboardType,
              }) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildFieldTitle(label),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: controller,
                      placeholder: placeholder,
                      keyboardType: keyboardType,
                    ),
                  ],
                );
              }

              final widthField = buildParamField(
                label: l10n.comfyUiWidthLabel,
                controller: _comfyWidthController,
                placeholder: '1024',
                keyboardType: TextInputType.number,
              );
              final heightField = buildParamField(
                label: l10n.comfyUiHeightLabel,
                controller: _comfyHeightController,
                placeholder: '1024',
                keyboardType: TextInputType.number,
              );
              final stepsField = buildParamField(
                label: l10n.comfyUiStepsLabel,
                controller: _comfyStepsController,
                placeholder: '20',
                keyboardType: TextInputType.number,
              );
              final cfgField = buildParamField(
                label: l10n.comfyUiCfgLabel,
                controller: _comfyCfgController,
                placeholder: '7.0',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              );

              if (constraints.maxWidth < 460) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: widthField),
                        const SizedBox(width: 10),
                        Expanded(child: heightField),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: stepsField),
                        const SizedBox(width: 10),
                        Expanded(child: cfgField),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: widthField),
                  const SizedBox(width: 8),
                  Expanded(child: heightField),
                  const SizedBox(width: 8),
                  Expanded(child: stepsField),
                  const SizedBox(width: 8),
                  Expanded(child: cfgField),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          _buildFieldTitle(l10n.comfyUiNegativePromptLabel),
          const SizedBox(height: 6),
          _buildTextField(
            controller: _comfyNegativeController,
            placeholder: l10n.comfyUiNegativePromptPlaceholder,
            minLines: 2,
            maxLines: 3,
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: _buildFieldTitle(l10n.comfyUiCustomWorkflowLabel),
              ),
              AppButton(
                label: l10n.comfyUiImportWorkflowButton,
                compact: true,
                style: AppButtonStyle.tinted,
                fontSize: 12.5,
                onPressed: _importWorkflowJson,
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _comfyWorkflowController,
            placeholder: l10n.comfyUiCustomWorkflowPlaceholder,
            minLines: 6,
            maxLines: 10,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.comfyUiCustomWorkflowHint(_placeholderSpec),
            style: AppTypography.caption(
              context,
              color: AppColors.labelSecondary(context),
            ).copyWith(fontSize: 12, height: 1.4),
          ),
        ],
      ],
    );
  }

  Widget _buildSelectableList({
    required List<String> items,
    required String currentValue,
    required ValueChanged<String> onSelect,
  }) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 156),
      decoration: AppShape.decoration(
        radius: AppRadius.md,
        color: AppColors.surface(context),
        side: BorderSide(color: AppColors.hairline(context), width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: items.length,
          separatorBuilder: (_, _) => Container(
            height: 0.5,
            margin: const EdgeInsets.only(left: 12),
            color: AppColors.hairline(context),
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            final isSelected = currentValue == item;
            return AppPressable(
              onPressed: () => onSelect(item),
              radius: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.body(context).copyWith(
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      CupertinoIcons.check_mark,
                      size: 15,
                      color: AppColors.accent(context),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final keyboardInset = widget.fullScreenPage
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0.0;
    final safeBottom = (widget.showHeader || widget.fullScreenPage)
        ? MediaQuery.paddingOf(context).bottom
        : 0.0;
    final effectiveBottomInset =
        keyboardInset > safeBottom ? keyboardInset : safeBottom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeader)
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.hairline(context),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.imageGenerationSection,
                    style: AppTypography.headline(context),
                  ),
                ),
                AppButton(
                  icon: CupertinoIcons.xmark,
                  iconSize: 15,
                  compact: true,
                  style: AppButtonStyle.glass,
                  radius: AppRadius.pill,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              20,
              (widget.embeddedInPage ? MediaQuery.paddingOf(context).top : 0) +
                  16,
              20,
              16,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildFieldTitle(l10n.imageGenerationTargetTitle),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _buildChip(
                          label: l10n.imageGenerationTargetAuto,
                          selected: _selectedPlatformId.isEmpty,
                          onTap: () {
                            setState(() {
                              _selectedPlatformId = '';
                              _modelController.clear();
                              _validationError = null;
                            });
                          },
                        ),
                        _buildChip(
                          label: 'ComfyUI',
                          selected: _isComfyUiSelected,
                          onTap: () {
                            setState(() {
                              _selectedPlatformId =
                                  ImageGenerationTarget.comfyUiPlatformId;
                              _validationError = null;
                            });
                          },
                        ),
                        for (final platform in widget.configuredPlatforms)
                          _buildChip(
                            label: platform.name,
                            selected: _selectedPlatformId == platform.id,
                            onTap: () {
                              setState(() {
                                _selectedPlatformId = platform.id;
                                _validationError = null;
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_isComfyUiSelected)
                      _buildComfyUiSection(l10n)
                    else
                      _buildPlatformSection(l10n),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.fromLTRB(20, 10, 20, 14 + effectiveBottomInset),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: AppColors.hairline(context),
                width: 0.5,
              ),
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_validationError != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _validationError!,
                        style: AppTypography.footnote(
                          context,
                          color: AppColors.red(context),
                        ),
                      ),
                    ),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppButton(
                        label: l10n.cancel,
                        style: AppButtonStyle.glass,
                        onPressed: _onCancel,
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: l10n.save,
                        style: AppButtonStyle.tinted,
                        onPressed: _onSave,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
