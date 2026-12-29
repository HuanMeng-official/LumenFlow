import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/settings_service.dart';
import '../services/voice/sherpa_voice_runtime.dart';
import '../services/voice/voice_input_service.dart';
import '../services/voice/voice_model_catalog.dart';
import '../services/voice/voice_model_manager.dart';
import '../services/voice/voice_output_service.dart';
import '../services/voice/voice_runtime_models.dart';
import '../utils/import_file_picker.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';
import '../widgets/settings/settings_slider_tile.dart';
import '../widgets/settings/settings_switch_tile.dart';

/// 本地离线语音与模型管理页面（Apple 原生紧凑设置行布局）。
class VoiceSettingsScreen extends StatefulWidget {
  const VoiceSettingsScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
  });

  final bool embedded;
  final String? previousPageTitle;

  @override
  State<VoiceSettingsScreen> createState() => _VoiceSettingsScreenState();
}

class _VoiceSettingsScreenState extends State<VoiceSettingsScreen> {
  final SettingsService _settingsService = SettingsService();
  final VoiceModelManager _modelManager = VoiceModelManager.instance;
  final SherpaVoiceRuntime _runtime = SherpaVoiceRuntime.instance;
  final VoiceInputService _voiceInput = VoiceInputService.instance;
  final VoiceOutputService _voiceOutput = VoiceOutputService.instance;

  SherpaRuntimeInfo? _runtimeInfo;
  bool _probingRuntime = true;
  String? _runtimeError;

  List<VoiceModelInstallStatus> _modelStatuses =
      const <VoiceModelInstallStatus>[];

  VoiceDownloadSource _downloadSource = VoiceDownloadSource.modelScope;
  double _ttsSpeed = SettingsService.defaultVoiceTtsSpeed;
  int _ttsSpeakerId = SettingsService.defaultVoiceTtsSpeakerId;
  int _ttsNumSteps = SettingsService.defaultVoiceTtsNumSteps;
  bool _useVad = SettingsService.defaultVoiceUseVad;

  String? _lastAsrTestResult;

  static bool get _isArm64Architecture {
    final abi = Abi.current();
    return abi == Abi.androidArm64 ||
        abi == Abi.iosArm64 ||
        abi == Abi.macosArm64 ||
        abi == Abi.linuxArm64 ||
        abi == Abi.windowsArm64;
  }

  @override
  void initState() {
    super.initState();
    _modelManager.activeTransfersNotifier.addListener(_onTransferUpdated);
    _voiceInput.stateNotifier.addListener(_onVoiceStateUpdated);
    _voiceOutput.stateNotifier.addListener(_onVoiceStateUpdated);
    _loadAll();
  }

  @override
  void dispose() {
    _modelManager.activeTransfersNotifier.removeListener(_onTransferUpdated);
    _voiceInput.stateNotifier.removeListener(_onVoiceStateUpdated);
    _voiceOutput.stateNotifier.removeListener(_onVoiceStateUpdated);
    super.dispose();
  }

  void _onTransferUpdated() {
    if (!mounted) return;
    setState(() {});
  }

  void _onVoiceStateUpdated() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _loadAll() async {
    await Future.wait<void>([
      _loadPreferences(),
      _refreshModels(),
      _probeRuntime(),
    ]);
  }

  Future<void> _loadPreferences() async {
    final sourceStr = await _settingsService.getVoiceDownloadSource();
    final speed = await _settingsService.getVoiceTtsSpeed();
    final speakerId = await _settingsService.getVoiceTtsSpeakerId();
    final numSteps = await _settingsService.getVoiceTtsNumSteps();
    final useVad = await _settingsService.getVoiceUseVad();
    if (!mounted) return;
    setState(() {
      _downloadSource = sourceStr == VoiceDownloadSource.github.name
          ? VoiceDownloadSource.github
          : VoiceDownloadSource.modelScope;
      _ttsSpeed = speed;
      _ttsSpeakerId = speakerId;
      _ttsNumSteps = numSteps;
      _useVad = useVad;
    });
  }

  Future<void> _refreshModels() async {
    final statuses = await _modelManager.inspectAllModels();
    if (!mounted) return;
    setState(() => _modelStatuses = statuses);
  }

  Future<void> _probeRuntime() async {
    if (mounted) {
      setState(() {
        _probingRuntime = true;
        _runtimeError = null;
      });
    }
    try {
      final info = await _runtime.probeRuntime();
      if (!mounted) return;
      setState(() {
        _runtimeInfo = info;
        _probingRuntime = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _runtimeError = e.toString();
        _probingRuntime = false;
      });
    }
  }

  Future<void> _setDownloadSource(VoiceDownloadSource source) async {
    setState(() => _downloadSource = source);
    await _settingsService.setVoiceDownloadSource(source.name);
  }

  Future<void> _startDownload(VoiceModelSpec spec) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await _modelManager.downloadModel(spec, source: _downloadSource);
      await _refreshModels();
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelDownloadComplete(spec.name),
        tone: AppToastTone.success,
      );
    } on VoiceModelCancelledException {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelDownloadCancelled,
        tone: AppToastTone.info,
      );
    } on VoiceModelIntegrityException {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelIntegrityFailed(spec.name),
        tone: AppToastTone.error,
        duration: const Duration(milliseconds: 4200),
      );
    } catch (e) {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelDownloadFailed(e.toString()),
        tone: AppToastTone.error,
        duration: const Duration(milliseconds: 3600),
      );
    }
  }

  Future<void> _importArchive(VoiceModelSpec spec) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final isSingleRawFile =
          spec.archiveFormat == VoiceArchiveFormat.rawFile &&
          spec.extraFiles.isEmpty;
      final picked = await pickImportFile(
        allowedExtensions: isSingleRawFile
            ? const <String>['onnx']
            : const <String>['bz2', 'tar'],
      );
      final filePath = picked?.path;
      if (filePath == null || filePath.isEmpty) return;

      await _modelManager.importLocalArchive(spec, File(filePath));
      await _refreshModels();
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelDownloadComplete(spec.name),
        tone: AppToastTone.success,
      );
    } on VoiceModelIntegrityException {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelIntegrityFailed(spec.name),
        tone: AppToastTone.error,
        duration: const Duration(milliseconds: 4200),
      );
    } catch (e) {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelDownloadFailed(e.toString()),
        tone: AppToastTone.error,
        duration: const Duration(milliseconds: 3600),
      );
    }
  }

  Future<void> _importDirectory(VoiceModelSpec spec) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final dirUri = await FilePicker.pickDirectory();
      if (dirUri == null) return;
      final dirPath = dirUri.scheme == 'file' ? dirUri.toFilePath() : dirUri.path;
      if (dirPath.isEmpty) return;

      await _modelManager.importLocalDirectory(spec, Directory(dirPath));
      await _refreshModels();
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelDownloadComplete(spec.name),
        tone: AppToastTone.success,
      );
    } on VoiceModelIntegrityException {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelIntegrityFailed(spec.name),
        tone: AppToastTone.error,
        duration: const Duration(milliseconds: 4200),
      );
    } catch (e) {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelDownloadFailed(e.toString()),
        tone: AppToastTone.error,
        duration: const Duration(milliseconds: 3600),
      );
    }
  }

  Future<void> _confirmDeleteModel(VoiceModelInstallStatus status) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppAlertDialog<bool>(
      context: context,
      title: l10n.voiceModelDeleteConfirmTitle,
      message: l10n.voiceModelDeleteConfirmMessage(
        status.spec.name,
        _formatBytes(
          status.diskBytes > 0 ? status.diskBytes : status.spec.estimatedBytes,
        ),
      ),
      actions: [
        AppDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        AppDialogAction(
          label: l10n.voiceModelDelete,
          isDestructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (confirmed != true) return;

    await _voiceOutput.stop();
    await _modelManager.deleteModel(status.spec);
    await _refreshModels();
  }

  void _showModelActions(VoiceModelInstallStatus status) {
    final l10n = AppLocalizations.of(context)!;
    final spec = status.spec;
    final primaryColor = AppColors.accent(context);
    final destructiveColor = AppColors.red(context);
    final langsText = spec.supportedLanguages.isNotEmpty &&
            spec.supportedLanguages.first != 'all'
        ? spec.supportedLanguages.map((c) => c.toUpperCase()).join(' · ')
        : null;

    showAppActionSheet<void>(
      context: context,
      title: spec.name,
      message: langsText,
      actions: [
        if (!status.isInstalled)
          AppActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              _startDownload(spec);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.cloud_download,
                  size: 18,
                  color: primaryColor,
                ),
                const SizedBox(width: 8),
                Text(l10n.voiceModelDownload),
              ],
            ),
          ),
        AppActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
            _importArchive(spec);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.doc_on_doc, size: 18, color: primaryColor),
              const SizedBox(width: 8),
              Text(l10n.voiceModelImportFile),
            ],
          ),
        ),
        if (spec.archiveFormat == VoiceArchiveFormat.tarBz2 ||
            spec.extraFiles.isNotEmpty)
          AppActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              _importDirectory(spec);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.folder_badge_plus,
                  size: 18,
                  color: primaryColor,
                ),
                const SizedBox(width: 8),
                Text(l10n.voiceModelImportFolder),
              ],
            ),
          ),
        if (status.isInstalled)
          AppActionSheetAction(
            isDestructive: true,
            onPressed: () {
              Navigator.of(context).pop();
              _confirmDeleteModel(status);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.trash,
                  size: 18,
                  color: destructiveColor,
                ),
                const SizedBox(width: 8),
                Text(l10n.voiceModelDelete),
              ],
            ),
          ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  void _showSpeakerPicker() {
    final l10n = AppLocalizations.of(context)!;
    final accent = AppColors.accent(context);
    showAppActionSheet<void>(
      context: context,
      title: l10n.voiceTtsSpeakerLabel,
      actions: List<AppActionSheetAction>.generate(10, (idx) {
        final selected = _ttsSpeakerId == idx;
        return AppActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
            setState(() => _ttsSpeakerId = idx);
            _settingsService.setVoiceTtsSpeakerId(idx);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.voiceTtsSpeakerValue(idx),
                style: selected
                    ? TextStyle(color: accent, fontWeight: FontWeight.w600)
                    : null,
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Icon(CupertinoIcons.checkmark_alt, size: 16, color: accent),
              ],
            ],
          ),
        );
      }),
      cancelLabel: l10n.cancel,
    );
  }

  Future<void> _toggleTestTts() async {
    final l10n = AppLocalizations.of(context)!;
    if (_voiceOutput.state.isActive) {
      await _voiceOutput.stop();
      return;
    }
    try {
      final localeCode = Localizations.localeOf(context).languageCode;
      final normalizedLocale = VoiceModelCatalog.normalizeSpeechLocale(
        localeCode,
      );
      var sampleText = l10n.voiceTestTtsSampleText;
      var effectiveLocale = localeCode;

      if (normalizedLocale == 'zh') {
        final matchaInstalled =
            (await _modelManager.inspectModel(
              VoiceModelCatalog.matchaZhEnTts,
            )).isInstalled;
        final supertonicInstalled =
            (await _modelManager.inspectModel(
              VoiceModelCatalog.supertonic3Tts,
            )).isInstalled;
        if (!matchaInstalled && supertonicInstalled) {
          sampleText =
              'Hello! This is a local offline speech synthesis test in LumenFlow.';
          effectiveLocale = 'en';
          if (mounted) {
            showAppToast(
              context,
              message: l10n.voiceTestTtsSupertonicFallbackHint,
              tone: AppToastTone.info,
              duration: const Duration(milliseconds: 3400),
            );
          }
        }
      }

      await _voiceOutput.speakSample(
        sampleText,
        fallbackLocale: effectiveLocale,
      );
    } on VoiceModelNotInstalledException catch (e) {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelMissingMessage(e.spec.name),
        tone: AppToastTone.info,
      );
    } catch (e) {
      if (!mounted) return;
      showAppToast(
        context,
        message: e.toString(),
        tone: AppToastTone.error,
      );
    }
  }

  Future<void> _toggleTestAsr() async {
    final l10n = AppLocalizations.of(context)!;
    if (_voiceInput.state.isRecording) {
      try {
        final transcript = await _voiceInput.stopAndTranscribe();
        if (!mounted) return;
        setState(() {
          _lastAsrTestResult = transcript.isNotEmpty
              ? l10n.voiceTestAsrResult(transcript)
              : l10n.voiceTestAsrEmpty;
        });
      } catch (e) {
        if (!mounted) return;
        showAppToast(
          context,
          message: e.toString(),
          tone: AppToastTone.error,
        );
      }
      return;
    }

    if (_voiceInput.state.isTranscribing) return;

    try {
      setState(() => _lastAsrTestResult = null);
      await _voiceInput.startRecording();
    } on VoiceModelNotInstalledException catch (e) {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceModelMissingMessage(e.spec.name),
        tone: AppToastTone.info,
      );
    } on VoicePermissionDeniedException {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.voiceMicPermissionDenied,
        tone: AppToastTone.error,
      );
    } catch (e) {
      if (!mounted) return;
      showAppToast(
        context,
        message: e.toString(),
        tone: AppToastTone.error,
      );
    }
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  static String _formatDuration(Duration duration) {
    final mins = duration.inMinutes.toString().padLeft(2, '0');
    final secs = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  IconData _roleIcon(VoiceModelRole role) {
    switch (role) {
      case VoiceModelRole.asr:
        return CupertinoIcons.mic_fill;
      case VoiceModelRole.tts:
        return CupertinoIcons.speaker_2_fill;
      case VoiceModelRole.vad:
        return CupertinoIcons.waveform;
    }
  }

  Color _roleColor(BuildContext context, VoiceModelRole role) {
    switch (role) {
      case VoiceModelRole.asr:
        return AppColors.accent(context);
      case VoiceModelRole.tts:
        return const Color(0xFF34C759);
      case VoiceModelRole.vad:
        return const Color(0xFFFF9500);
    }
  }

  String _phaseLabel(
    AppLocalizations l10n,
    VoiceModelDownloadProgress progress,
  ) {
    switch (progress.phase) {
      case VoiceModelTransferPhase.downloading:
        final total = progress.totalBytes;
        if (total != null && total > 0) {
          return l10n.voiceModelPhaseDownloading(
            _formatBytes(progress.receivedBytes),
            _formatBytes(total),
          );
        }
        return l10n.voiceModelPhaseDownloadingUnknown(
          _formatBytes(progress.receivedBytes),
        );
      case VoiceModelTransferPhase.extracting:
        return l10n.voiceModelPhaseExtracting;
      case VoiceModelTransferPhase.verifying:
      case VoiceModelTransferPhase.completed:
        return l10n.voiceModelPhaseVerifying;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SettingsPageScaffold(
      title: l10n.voiceSettingsTitle,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          _buildRuntimeSection(context, l10n),
          _buildModelsSection(context, l10n),
          _buildSynthesisSection(context, l10n),
          _buildQuickTestSection(context, l10n),
          const SizedBox(height: 36),
        ],
      ),
    );
  }

  Widget _buildRuntimeSection(BuildContext context, AppLocalizations l10n) {
    final info = _runtimeInfo;
    final showArm64Badge =
        _isArm64Architecture &&
        info != null &&
        info.cpuConfigPath != null &&
        info.cpuConfigPath!.isNotEmpty;

    return SettingsSection(
      title: l10n.voiceRuntimeSection,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: AppShape.decoration(
                  radius: 8,
                  color: (info != null
                          ? const Color(0xFF34C759)
                          : AppColors.red(context))
                      .withValues(alpha: 0.14),
                ),
                child: Center(
                  child: _probingRuntime
                      ? const CupertinoActivityIndicator(radius: 8)
                      : Icon(
                          info != null
                              ? CupertinoIcons.checkmark_seal_fill
                              : CupertinoIcons.exclamationmark_triangle_fill,
                          size: 17,
                          color: info != null
                              ? const Color(0xFF34C759)
                              : AppColors.red(context),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _probingRuntime
                          ? l10n.voiceRuntimeProbing
                          : info != null
                          ? l10n.voiceRuntimeReady
                          : l10n.voiceRuntimeUnavailable(_runtimeError ?? ''),
                      style: AppTypography.body(context).copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (info != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        showArm64Badge
                            ? '${l10n.voiceRuntimeVersion(info.version.isEmpty ? '2.0.4' : info.version, info.onnxruntimeVersion.isEmpty ? '1.28.2' : info.onnxruntimeVersion)} · ${l10n.voiceRuntimeOrtConfigEnabled}'
                            : l10n.voiceRuntimeVersion(
                                info.version.isEmpty ? '2.0.4' : info.version,
                                info.onnxruntimeVersion.isEmpty
                                    ? '1.28.2'
                                    : info.onnxruntimeVersion,
                              ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.footnote(
                          context,
                          tabularFigures: true,
                        ).copyWith(fontSize: 12.5),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.voiceDownloadSourceTitle,
                style: AppTypography.footnote(
                  context,
                  color: AppColors.labelSecondary(context),
                ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              AppSegmentedControl<VoiceDownloadSource>(
                selected: _downloadSource,
                height: 34,
                items: <AppSegmentItem<VoiceDownloadSource>>[
                  AppSegmentItem<VoiceDownloadSource>(
                    value: VoiceDownloadSource.modelScope,
                    label: l10n.voiceDownloadSourceModelScope,
                  ),
                  AppSegmentItem<VoiceDownloadSource>(
                    value: VoiceDownloadSource.github,
                    label: l10n.voiceDownloadSourceGithub,
                  ),
                ],
                onChanged: _setDownloadSource,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModelsSection(BuildContext context, AppLocalizations l10n) {
    final statuses = _modelStatuses.isEmpty
        ? VoiceModelCatalog.all
              .map(
                (spec) => VoiceModelInstallStatus(
                  spec: spec,
                  isInstalled: false,
                  directoryPath: '',
                ),
              )
              .toList(growable: false)
        : _modelStatuses;

    return SettingsSection(
      title: l10n.voiceModelsSection,
      footer: l10n.voiceModelsNote,
      children: [
        for (final status in statuses) _buildModelTile(context, l10n, status),
      ],
    );
  }

  Widget _buildModelTile(
    BuildContext context,
    AppLocalizations l10n,
    VoiceModelInstallStatus status,
  ) {
    final spec = status.spec;
    final transfer = _modelManager.activeTransferFor(spec.id);
    final isTransferring = transfer != null;
    final roleColor = _roleColor(context, spec.role);
    final accent = AppColors.accent(context);
    final green = const Color(0xFF248A3D);

    final statusSummary = isTransferring
        ? _phaseLabel(l10n, transfer)
        : status.isInstalled
        ? l10n.voiceModelInstalled(_formatBytes(status.diskBytes))
        : l10n.voiceModelNotInstalled(_formatBytes(spec.estimatedBytes));

    return AppPressable(
      onPressed: isTransferring ? null : () => _showModelActions(status),
      pressedScale: 0.995,
      radius: 0,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: AppShape.decoration(
                  radius: 8,
                  color: roleColor.withValues(alpha: 0.14),
                ),
                child: Center(
                  child: Icon(
                    _roleIcon(spec.role),
                    size: 16,
                    color: roleColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spec.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(context).copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.footnote(
                        context,
                        color: isTransferring
                            ? accent
                            : (status.isInstalled
                                  ? green
                                  : AppColors.labelSecondary(context)),
                        tabularFigures: true,
                      ).copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isTransferring)
                AppPressable(
                  onPressed: () => _modelManager.cancelDownload(spec.id),
                  pressedScale: 0.94,
                  radius: 14,
                  backgroundColor: AppColors.red(
                    context,
                  ).withValues(alpha: 0.12),
                  enableHaptic: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Text(
                    l10n.voiceModelCancelDownload,
                    style: AppTypography.footnote(
                      context,
                      color: AppColors.red(context),
                    ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                )
              else ...[
                if (!status.isInstalled)
                  AppPressable(
                    onPressed: () => _startDownload(spec),
                    pressedScale: 0.94,
                    radius: 14,
                    backgroundColor: accent,
                    enableHaptic: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: Text(
                      l10n.voiceModelDownload,
                      style: AppTypography.footnote(
                        context,
                        color: CupertinoColors.white,
                      ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  )
                else
                  const Icon(
                    CupertinoIcons.checkmark_circle_fill,
                    size: 18,
                    color: Color(0xFF34C759),
                  ),
                const SizedBox(width: 4),
                AppPressable(
                  onPressed: () => _showModelActions(status),
                  pressedScale: 0.90,
                  radius: 14,
                  enableHaptic: true,
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    CupertinoIcons.ellipsis,
                    size: 17,
                    color: AppColors.labelSecondary(context),
                  ),
                ),
              ],
            ],
          ),
          if (isTransferring) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 44),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: Container(
                        height: 3.5,
                        color: AppColors.fill(context),
                        child: transfer.fraction != null
                            ? FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: transfer.fraction!.clamp(
                                  0.02,
                                  1.0,
                                ),
                                child: ColoredBox(color: accent),
                              )
                            : const Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: 0.35,
                                  child: ColoredBox(
                                    color: CupertinoColors.activeBlue,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                  if (transfer.fraction != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${(transfer.fraction! * 100).round()}%',
                      style: AppTypography.caption(
                        context,
                        color: accent,
                        tabularFigures: true,
                      ).copyWith(fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSynthesisSection(BuildContext context, AppLocalizations l10n) {
    final selectedStepTier = _ttsNumSteps <= 3
        ? 3
        : (_ttsNumSteps <= 7 ? 5 : 10);

    return SettingsSection(
      title: l10n.voiceTtsSection,
      children: [
        AppPressable(
          onPressed: _showSpeakerPicker,
          pressedScale: 0.995,
          radius: 0,
          enableHaptic: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.voiceTtsSpeakerLabel,
                  style: AppTypography.body(context).copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                l10n.voiceTtsSpeakerValue(_ttsSpeakerId),
                style: AppTypography.body(
                  context,
                  color: AppColors.labelSecondary(context),
                ).copyWith(fontSize: 14.5),
              ),
              const SizedBox(width: 6),
              Icon(
                CupertinoIcons.chevron_right,
                size: 14,
                color: AppColors.labelTertiary(context),
              ),
            ],
          ),
        ),
        SettingsSliderTile(
          title: l10n.voiceTtsSpeedLabel,
          value: _ttsSpeed,
          min: 0.5,
          max: 2.0,
          divisions: 15,
          valueSuffix: 'x',
          decimalPlaces: 1,
          onChanged: (v) => setState(() => _ttsSpeed = v),
          onChangeEnd: (v) => _settingsService.setVoiceTtsSpeed(v),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.voiceTtsQualityLabel,
                style: AppTypography.footnote(
                  context,
                  color: AppColors.labelSecondary(context),
                ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              AppSegmentedControl<int>(
                selected: selectedStepTier,
                height: 34,
                items: <AppSegmentItem<int>>[
                  AppSegmentItem<int>(
                    value: 3,
                    label: l10n.voiceTtsQualityFast,
                  ),
                  AppSegmentItem<int>(
                    value: 5,
                    label: l10n.voiceTtsQualityBalanced,
                  ),
                  AppSegmentItem<int>(
                    value: 10,
                    label: l10n.voiceTtsQualityHigh,
                  ),
                ],
                onChanged: (value) {
                  setState(() => _ttsNumSteps = value);
                  _settingsService.setVoiceTtsNumSteps(value);
                },
              ),
            ],
          ),
        ),
        SettingsSwitchTile(
          title: l10n.voiceUseVadLabel,
          subtitle: l10n.voiceUseVadDesc,
          value: _useVad,
          onChanged: (value) {
            setState(() => _useVad = value);
            _settingsService.setVoiceUseVad(value);
          },
        ),
      ],
    );
  }

  Widget _buildQuickTestSection(BuildContext context, AppLocalizations l10n) {
    final ttsState = _voiceOutput.state;
    final ttsActive = ttsState.isActive;
    final ttsSynthesizing = ttsState.phase == VoicePlaybackPhase.synthesizing;
    final recState = _voiceInput.state;
    final accent = AppColors.accent(context);
    final green = const Color(0xFF34C759);
    final red = AppColors.red(context);

    return SettingsSection(
      title: l10n.voiceTestSection,
      children: [
        AppPressable(
          onPressed: _toggleTestTts,
          pressedScale: 0.995,
          radius: 0,
          enableHaptic: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: AppShape.decoration(
                  radius: 8,
                  color: (ttsActive ? red : accent).withValues(alpha: 0.14),
                ),
                child: Center(
                  child: ttsSynthesizing
                      ? const CupertinoActivityIndicator(radius: 7.5)
                      : Icon(
                          ttsActive
                              ? CupertinoIcons.stop_fill
                              : CupertinoIcons.speaker_2_fill,
                          size: 16,
                          color: ttsActive ? red : accent,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ttsActive
                          ? l10n.voiceTestTtsStop
                          : l10n.voiceTestTtsButton,
                      style: AppTypography.body(context).copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.voiceTestTtsDesc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.footnote(context).copyWith(
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: AppShape.decoration(
                  radius: 14,
                  color: ttsActive ? red : AppColors.accentFill(context),
                ),
                child: Text(
                  ttsActive ? l10n.voiceTestTtsStop : l10n.voiceReadAloud,
                  style: AppTypography.footnote(
                    context,
                    color: ttsActive ? CupertinoColors.white : accent,
                  ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        AppPressable(
          onPressed: _toggleTestAsr,
          pressedScale: 0.995,
          radius: 0,
          enableHaptic: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: AppShape.decoration(
                      radius: 8,
                      color: (recState.isRecording ? red : green).withValues(
                        alpha: 0.14,
                      ),
                    ),
                    child: Center(
                      child: recState.isTranscribing
                          ? const CupertinoActivityIndicator(radius: 7.5)
                          : Icon(
                              recState.isRecording
                                  ? CupertinoIcons.stop_fill
                                  : CupertinoIcons.mic_fill,
                              size: 16,
                              color: recState.isRecording ? red : green,
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recState.isRecording
                              ? l10n.voiceTestAsrStop
                              : recState.isTranscribing
                              ? l10n.voiceInputTranscribing
                              : l10n.voiceTestAsrStart,
                          style: AppTypography.body(context).copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          recState.isRecording
                              ? l10n.voiceInputRecording(
                                  _formatDuration(recState.duration),
                                )
                              : (_lastAsrTestResult ?? l10n.voiceTestAsrDesc),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.footnote(
                            context,
                            color: recState.isRecording
                                ? red
                                : (_lastAsrTestResult != null
                                      ? AppColors.label(context)
                                      : AppColors.labelSecondary(context)),
                            tabularFigures: recState.isRecording,
                          ).copyWith(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: AppShape.decoration(
                      radius: 14,
                      color: recState.isRecording
                          ? red
                          : green.withValues(alpha: 0.14),
                    ),
                    child: Text(
                      recState.isRecording
                          ? l10n.voiceInputTapToFinish
                          : l10n.voiceInputStartTooltip,
                      style: AppTypography.footnote(
                        context,
                        color: recState.isRecording
                            ? CupertinoColors.white
                            : green,
                      ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              if (recState.isRecording) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 44),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Container(
                      height: 3.5,
                      color: AppColors.fill(context),
                      child: AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 80),
                        alignment: Alignment.centerLeft,
                        widthFactor: recState.amplitude.clamp(0.05, 1.0),
                        child: ColoredBox(color: red),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
