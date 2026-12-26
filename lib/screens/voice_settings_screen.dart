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

/// 本地离线语音与模型管理页面（管理内嵌 sherpa-onnx 运行时、Qwen3-ASR / Supertonic 3 / Silero VAD 模型、参数与快速测试）。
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
      showSwiftToast(
        context,
        message: l10n.voiceModelDownloadComplete(spec.name),
        tone: SwiftToastTone.success,
      );
    } on VoiceModelCancelledException {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: l10n.voiceModelDownloadCancelled,
        tone: SwiftToastTone.info,
      );
    } catch (e) {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: l10n.voiceModelDownloadFailed(e.toString()),
        tone: SwiftToastTone.error,
        duration: const Duration(milliseconds: 3600),
      );
    }
  }

  Future<void> _importArchive(VoiceModelSpec spec) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final picked = await pickImportFile(
        allowedExtensions: spec.archiveFormat == VoiceArchiveFormat.rawFile
            ? const <String>['onnx']
            : const <String>['bz2', 'tar'],
      );
      final filePath = picked?.path;
      if (filePath == null || filePath.isEmpty) return;

      await _modelManager.importLocalArchive(spec, File(filePath));
      await _refreshModels();
      if (!mounted) return;
      showSwiftToast(
        context,
        message: l10n.voiceModelDownloadComplete(spec.name),
        tone: SwiftToastTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: l10n.voiceModelDownloadFailed(e.toString()),
        tone: SwiftToastTone.error,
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
      showSwiftToast(
        context,
        message: l10n.voiceModelDownloadComplete(spec.name),
        tone: SwiftToastTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: l10n.voiceModelDownloadFailed(e.toString()),
        tone: SwiftToastTone.error,
        duration: const Duration(milliseconds: 3600),
      );
    }
  }

  Future<void> _confirmDeleteModel(VoiceModelInstallStatus status) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.voiceModelDeleteConfirmTitle,
      message: l10n.voiceModelDeleteConfirmMessage(
        status.spec.name,
        _formatBytes(
          status.diskBytes > 0 ? status.diskBytes : status.spec.estimatedBytes,
        ),
      ),
      actions: [
        SwiftDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        SwiftDialogAction(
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

  static bool get _isArm64Architecture {
    final abi = Abi.current();
    return abi == Abi.androidArm64 ||
        abi == Abi.iosArm64 ||
        abi == Abi.macosArm64 ||
        abi == Abi.linuxArm64 ||
        abi == Abi.windowsArm64;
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
            showSwiftToast(
              context,
              message: l10n.voiceTestTtsSupertonicFallbackHint,
              tone: SwiftToastTone.info,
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
      showSwiftToast(
        context,
        message: l10n.voiceModelMissingMessage(e.spec.name),
        tone: SwiftToastTone.info,
      );
    } catch (e) {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: e.toString(),
        tone: SwiftToastTone.error,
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
        showSwiftToast(
          context,
          message: e.toString(),
          tone: SwiftToastTone.error,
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
      showSwiftToast(
        context,
        message: l10n.voiceModelMissingMessage(e.spec.name),
        tone: SwiftToastTone.info,
      );
    } on VoicePermissionDeniedException {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: l10n.voiceMicPermissionDenied,
        tone: SwiftToastTone.error,
      );
    } catch (e) {
      if (!mounted) return;
      showSwiftToast(
        context,
        message: e.toString(),
        tone: SwiftToastTone.error,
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

  String _roleLabel(AppLocalizations l10n, VoiceModelRole role) {
    switch (role) {
      case VoiceModelRole.asr:
        return l10n.voiceRoleAsr;
      case VoiceModelRole.tts:
        return l10n.voiceRoleTts;
      case VoiceModelRole.vad:
        return l10n.voiceRoleVad;
    }
  }

  Color _roleColor(BuildContext context, VoiceModelRole role) {
    switch (role) {
      case VoiceModelRole.asr:
        return SwiftColors.accent(context);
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
        return l10n.voiceModelPhaseVerifying;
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
      child: Builder(
        builder: (innerContext) => ListView(
          padding:
              MediaQuery.paddingOf(innerContext) +
              const EdgeInsets.only(top: 6, bottom: 36),
          children: [
            _buildRuntimeSection(context, l10n),
            _buildModelsSection(context, l10n),
            _buildSynthesisSection(context, l10n),
            _buildQuickTestSection(context, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildRuntimeSection(BuildContext context, AppLocalizations l10n) {
    final info = _runtimeInfo;
    return SettingsSection(
      title: l10n.voiceRuntimeSection,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: _probingRuntime
                    ? const CupertinoActivityIndicator(radius: 9)
                    : Icon(
                        info != null
                            ? CupertinoIcons.checkmark_seal_fill
                            : CupertinoIcons.exclamationmark_triangle_fill,
                        size: 20,
                        color: info != null
                            ? const Color(0xFF34C759)
                            : SwiftColors.red(context),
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
                      style: SwiftTypography.body(context).copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (info != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.voiceRuntimeVersion(
                          info.version.isEmpty ? '2.0.4' : info.version,
                          info.onnxruntimeVersion.isEmpty
                              ? '1.28.2'
                              : info.onnxruntimeVersion,
                        ),
                        style: SwiftTypography.footnote(
                          context,
                          tabularFigures: true,
                        ),
                      ),
                      if (_isArm64Architecture &&
                          info.cpuConfigPath != null &&
                          info.cpuConfigPath!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: SwiftShape.decoration(
                            radius: 6,
                            color: const Color(
                              0xFF34C759,
                            ).withValues(alpha: 0.14),
                          ),
                          child: Text(
                            l10n.voiceRuntimeOrtConfigEnabled,
                            style: SwiftTypography.caption(
                              context,
                              color: const Color(0xFF248A3D),
                            ).copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.voiceDownloadSourceTitle,
                style: SwiftTypography.body(context).copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              SwiftSegmentedControl<VoiceDownloadSource>(
                selected: _downloadSource,
                height: 36,
                items: <SwiftSegmentItem<VoiceDownloadSource>>[
                  SwiftSegmentItem<VoiceDownloadSource>(
                    value: VoiceDownloadSource.modelScope,
                    label: l10n.voiceDownloadSourceModelScope,
                  ),
                  SwiftSegmentItem<VoiceDownloadSource>(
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
    final accent = SwiftColors.accent(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: SwiftShape.decoration(
                  radius: 6,
                  color: roleColor.withValues(alpha: 0.14),
                ),
                child: Text(
                  _roleLabel(l10n, spec.role),
                  style: SwiftTypography.caption(
                    context,
                    color: roleColor,
                  ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              if (spec.isRecommended) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: SwiftShape.decoration(
                    radius: 6,
                    color: SwiftColors.fill(context),
                  ),
                  child: Text(
                    l10n.voiceModelRecommended,
                    style: SwiftTypography.caption(
                      context,
                      color: SwiftColors.labelSecondary(context),
                    ).copyWith(fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
              const Spacer(),
              Icon(
                status.isInstalled
                    ? CupertinoIcons.checkmark_circle_fill
                    : CupertinoIcons.cloud_download,
                size: 16,
                color: status.isInstalled
                    ? const Color(0xFF34C759)
                    : SwiftColors.labelTertiary(context),
              ),
              const SizedBox(width: 4),
              Text(
                status.isInstalled
                    ? l10n.voiceModelInstalled(_formatBytes(status.diskBytes))
                    : l10n.voiceModelNotInstalled(
                        _formatBytes(spec.estimatedBytes),
                      ),
                style: SwiftTypography.caption(
                  context,
                  color: status.isInstalled
                      ? const Color(0xFF248A3D)
                      : SwiftColors.labelSecondary(context),
                  tabularFigures: true,
                ).copyWith(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            spec.name,
            style: SwiftTypography.body(context).copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (spec.supportedLanguages.isNotEmpty &&
              spec.supportedLanguages.first != 'all') ...[
            const SizedBox(height: 4),
            Text(
              spec.supportedLanguages.map((c) => c.toUpperCase()).join(' · '),
              style: SwiftTypography.caption(
                context,
                color: SwiftColors.labelTertiary(context),
              ).copyWith(fontSize: 11.5, letterSpacing: 0.3),
            ),
          ],
          if (isTransferring) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _phaseLabel(l10n, transfer),
                    style: SwiftTypography.footnote(
                      context,
                      color: accent,
                      tabularFigures: true,
                    ),
                  ),
                ),
                if (transfer.fraction != null)
                  Text(
                    '${(transfer.fraction! * 100).round()}%',
                    style: SwiftTypography.caption(
                      context,
                      color: accent,
                      tabularFigures: true,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: Container(
                height: 5,
                color: SwiftColors.fill(context),
                child: transfer.fraction != null
                    ? FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: transfer.fraction!.clamp(0.02, 1.0),
                        child: ColoredBox(color: accent),
                      )
                    : const Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: 0.35,
                          child: ColoredBox(color: CupertinoColors.activeBlue),
                        ),
                      ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (isTransferring)
                _buildSmallPillButton(
                  context: context,
                  icon: CupertinoIcons.xmark,
                  label: l10n.voiceModelCancelDownload,
                  tint: SwiftColors.red(context),
                  onPressed: () => _modelManager.cancelDownload(spec.id),
                )
              else if (!status.isInstalled)
                _buildSmallPillButton(
                  context: context,
                  icon: CupertinoIcons.cloud_download,
                  label: l10n.voiceModelDownload,
                  filled: true,
                  tint: accent,
                  onPressed: () => _startDownload(spec),
                ),
              if (!isTransferring)
                _buildSmallPillButton(
                  context: context,
                  icon: CupertinoIcons.doc_on_doc,
                  label: l10n.voiceModelImportFile,
                  tint: SwiftColors.labelSecondary(context),
                  onPressed: () => _importArchive(spec),
                ),
              if (!isTransferring &&
                  spec.archiveFormat == VoiceArchiveFormat.tarBz2)
                _buildSmallPillButton(
                  context: context,
                  icon: CupertinoIcons.folder_badge_plus,
                  label: l10n.voiceModelImportFolder,
                  tint: SwiftColors.labelSecondary(context),
                  onPressed: () => _importDirectory(spec),
                ),
              if (!isTransferring && status.isInstalled)
                _buildSmallPillButton(
                  context: context,
                  icon: CupertinoIcons.trash,
                  label: l10n.voiceModelDelete,
                  tint: SwiftColors.red(context),
                  onPressed: () => _confirmDeleteModel(status),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallPillButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color tint,
    required VoidCallback onPressed,
    bool filled = false,
  }) {
    final bg = filled ? tint : tint.withValues(alpha: 0.12);
    final fg = filled ? CupertinoColors.white : tint;

    return SwiftPressable(
      onPressed: onPressed,
      pressedScale: 0.95,
      radius: 9,
      backgroundColor: bg,
      enableHaptic: true,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: SwiftTypography.footnote(
              context,
              color: fg,
            ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildSynthesisSection(BuildContext context, AppLocalizations l10n) {
    final accent = SwiftColors.accent(context);
    final selectedStepTier = _ttsNumSteps <= 3
        ? 3
        : (_ttsNumSteps <= 7 ? 5 : 10);

    return SettingsSection(
      title: l10n.voiceTtsSection,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l10n.voiceTtsSpeakerLabel,
                    style: SwiftTypography.body(context).copyWith(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l10n.voiceTtsSpeakerValue(_ttsSpeakerId),
                    style: SwiftTypography.footnote(
                      context,
                      color: accent,
                      tabularFigures: true,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List<Widget>.generate(10, (idx) {
                  final selected = _ttsSpeakerId == idx;
                  return SwiftPressable(
                    onPressed: () {
                      setState(() => _ttsSpeakerId = idx);
                      _settingsService.setVoiceTtsSpeakerId(idx);
                    },
                    pressedScale: 0.93,
                    radius: 8,
                    backgroundColor: selected
                        ? accent
                        : SwiftColors.fill(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    child: Text(
                      '#$idx',
                      style: SwiftTypography.footnote(
                        context,
                        color: selected
                            ? CupertinoColors.white
                            : SwiftColors.label(context),
                        tabularFigures: true,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  );
                }),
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.voiceTtsQualityLabel,
                style: SwiftTypography.body(context).copyWith(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              SwiftSegmentedControl<int>(
                selected: selectedStepTier,
                height: 36,
                items: <SwiftSegmentItem<int>>[
                  SwiftSegmentItem<int>(
                    value: 3,
                    label: l10n.voiceTtsQualityFast,
                  ),
                  SwiftSegmentItem<int>(
                    value: 5,
                    label: l10n.voiceTtsQualityBalanced,
                  ),
                  SwiftSegmentItem<int>(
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
    final accent = SwiftColors.accent(context);
    final green = const Color(0xFF34C759);
    final red = SwiftColors.red(context);

    return SettingsSection(
      title: l10n.voiceTestSection,
      children: [
        SwiftPressable(
          onPressed: _toggleTestTts,
          pressedScale: 0.994,
          radius: 0,
          enableHaptic: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: SwiftShape.decoration(
                  radius: 9,
                  color: (ttsActive ? red : accent).withValues(alpha: 0.14),
                ),
                child: Center(
                  child: ttsSynthesizing
                      ? const CupertinoActivityIndicator(radius: 8)
                      : Icon(
                          ttsActive
                              ? CupertinoIcons.stop_fill
                              : CupertinoIcons.speaker_2_fill,
                          size: 16.5,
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
                      style: SwiftTypography.body(context).copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.voiceTestTtsDesc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: SwiftTypography.footnote(context).copyWith(
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: SwiftShape.decoration(
                  radius: 16,
                  color: ttsActive ? red : SwiftColors.accentFill(context),
                ),
                child: Text(
                  ttsActive ? l10n.voiceTestTtsStop : l10n.voiceReadAloud,
                  style: SwiftTypography.footnote(
                    context,
                    color: ttsActive ? CupertinoColors.white : accent,
                  ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        SwiftPressable(
          onPressed: _toggleTestAsr,
          pressedScale: 0.994,
          radius: 0,
          enableHaptic: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: SwiftShape.decoration(
                      radius: 9,
                      color: (recState.isRecording ? red : green).withValues(
                        alpha: 0.14,
                      ),
                    ),
                    child: Center(
                      child: recState.isTranscribing
                          ? const CupertinoActivityIndicator(radius: 8)
                          : Icon(
                              recState.isRecording
                                  ? CupertinoIcons.stop_fill
                                  : CupertinoIcons.mic_fill,
                              size: 16.5,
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
                          style: SwiftTypography.body(context).copyWith(
                            fontSize: 15.5,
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
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: SwiftTypography.footnote(
                            context,
                            color: recState.isRecording
                                ? red
                                : (_lastAsrTestResult != null
                                      ? SwiftColors.label(context)
                                      : SwiftColors.labelSecondary(context)),
                            tabularFigures: recState.isRecording,
                          ).copyWith(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: SwiftShape.decoration(
                      radius: 16,
                      color: recState.isRecording
                          ? red
                          : green.withValues(alpha: 0.14),
                    ),
                    child: Text(
                      recState.isRecording
                          ? l10n.voiceInputTapToFinish
                          : l10n.voiceInputStartTooltip,
                      style: SwiftTypography.footnote(
                        context,
                        color: recState.isRecording
                            ? CupertinoColors.white
                            : green,
                      ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              if (recState.isRecording) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 46),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Container(
                      height: 4,
                      color: SwiftColors.fill(context),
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
