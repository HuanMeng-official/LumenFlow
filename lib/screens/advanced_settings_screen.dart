import 'dart:async';
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/full_backup_service.dart';
import '../services/live_update_service.dart';
import '../services/lumenflow_archive.dart';
import '../services/settings_service.dart';
import '../utils/file_save_utils.dart';
import '../utils/import_file_picker.dart';
import '../utils/lumenflow_error_messages.dart';
import 'about_screen.dart';
import 'credits_screen.dart';
import '../widgets/settings/settings_detail_nav_scope.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';
import '../widgets/settings/settings_action_tile.dart';
import '../widgets/settings/settings_switch_tile.dart';

class AdvancedSettingsScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;

  const AdvancedSettingsScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
  });

  @override
  State<AdvancedSettingsScreen> createState() => _AdvancedSettingsScreenState();
}

class _AdvancedSettingsScreenState extends State<AdvancedSettingsScreen>
    with WidgetsBindingObserver {
  final SettingsService _settingsService = SettingsService();
  final FullBackupService _fullBackupService = FullBackupService();
  final LiveUpdateService _liveUpdateService = LiveUpdateService();
  bool _notificationEnabled = true;
  bool _liveUpdateEnabled = true;
  bool _liveUpdateAvailable = false;
  bool _canPostPromotedNotifications = true;
  bool _isExportingFullBackup = false;
  bool _isRestoringFullBackup = false;
  bool _isSettingsArchiveBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _liveUpdateAvailable) {
      _refreshLiveUpdatePermission();
    }
  }

  Future<void> _refreshLiveUpdatePermission() async {
    final canPost = await _liveUpdateService.canPostPromotedNotifications();
    if (!mounted) return;
    setState(() {
      _canPostPromotedNotifications = canPost;
    });
  }

  Future<void> _loadSettings() async {
    final notificationEnabled = await _settingsService.getNotificationEnabled();
    final liveUpdateEnabled = await _settingsService.getLiveUpdateEnabled();
    var liveUpdateAvailable = false;
    var canPostPromoted = true;
    if (Platform.isAndroid) {
      await _liveUpdateService.initialize();
      liveUpdateAvailable = _liveUpdateService.isAvailable;
      if (liveUpdateAvailable) {
        canPostPromoted =
            await _liveUpdateService.canPostPromotedNotifications();
      }
    }
    if (mounted) {
      setState(() {
        _notificationEnabled = notificationEnabled;
        _liveUpdateEnabled = liveUpdateEnabled;
        _liveUpdateAvailable = liveUpdateAvailable;
        _canPostPromotedNotifications = canPostPromoted;
      });
    }
  }

  void _handleNotificationChanged(bool value) async {
    await _settingsService.setNotificationEnabled(value);
    if (!mounted) return;
    setState(() {
      _notificationEnabled = value;
    });
  }

  void _handleLiveUpdateChanged(bool value) async {
    await _settingsService.setLiveUpdateEnabled(value);
    if (!value) {
      await _liveUpdateService.stopLiveUpdate();
    }
    var canPostPromoted = _canPostPromotedNotifications;
    if (value && _liveUpdateAvailable) {
      canPostPromoted =
          await _liveUpdateService.canPostPromotedNotifications();
    }
    if (!mounted) return;
    setState(() {
      _liveUpdateEnabled = value;
      _canPostPromotedNotifications = canPostPromoted;
    });
  }

  Future<void> _openLiveUpdatePermissionSettings() async {
    await _liveUpdateService.openPromotionSettings();
  }

  void _openAbout() {
    final l10n = AppLocalizations.of(context)!;
    final detailNav = SettingsDetailNavScope.maybeOf(context);
    if (widget.embedded && detailNav != null) {
      unawaited(
        detailNav.pushSubPage<void>(
          const AboutScreen(embedded: true),
          parentTitle: l10n.notificationsDataAbout,
        ),
      );
      return;
    }
    if (widget.embedded) {
      showAppModalWindow<void>(
        context: context,
        maxWidth: 680,
        maxHeight: 600,
        showCloseButton: true,
        builder: (_) => const AboutScreen(embedded: true),
      );
      return;
    }
    Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (context) => AboutScreen(
          previousPageTitle: l10n.notificationsDataAbout,
        ),
      ),
    );
  }

  void _openCredits() {
    final l10n = AppLocalizations.of(context)!;
    final detailNav = SettingsDetailNavScope.maybeOf(context);
    if (widget.embedded && detailNav != null) {
      unawaited(
        detailNav.pushSubPage<void>(
          const CreditsScreen(embedded: true),
          parentTitle: l10n.notificationsDataAbout,
        ),
      );
      return;
    }
    if (widget.embedded) {
      showAppModalWindow<void>(
        context: context,
        maxWidth: 600,
        maxHeight: 460,
        showCloseButton: true,
        builder: (_) => const CreditsScreen(embedded: true),
      );
      return;
    }
    Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (context) => CreditsScreen(
          previousPageTitle: l10n.notificationsDataAbout,
        ),
      ),
    );
  }

  static const int _minBackupPassphraseLength = 6;

  Future<String?> _promptSetBackupPassphrase(AppLocalizations l10n) async {
    final passController = TextEditingController();
    final confirmController = TextEditingController();
    final errorNotifier = ValueNotifier<String?>(null);

    void submit() {
      final pass = passController.text;
      final confirm = confirmController.text;
      if (pass.length < _minBackupPassphraseLength) {
        errorNotifier.value = l10n.backupPassphraseTooShort;
        return;
      }
      if (pass != confirm) {
        errorNotifier.value = l10n.backupPassphraseMismatch;
        return;
      }
      Navigator.pop(context, pass);
    }

    try {
      return await showAppAlertDialog<String>(
        context: context,
        title: l10n.backupPassphraseSetTitle,
        message: l10n.backupPassphraseSetMessage,
        content: _SetPassphraseDialogBody(
          passController: passController,
          confirmController: confirmController,
          errorNotifier: errorNotifier,
          passPlaceholder: l10n.backupPassphrasePlaceholder,
          confirmPlaceholder: l10n.backupPassphraseConfirmPlaceholder,
          onSubmit: submit,
        ),
        actions: [
          AppDialogAction(
            label: l10n.cancel,
            onPressed: () => Navigator.pop(context),
          ),
          AppDialogAction(
            label: l10n.backupPassphraseEncryptAndExport,
            isDefault: true,
            onPressed: submit,
          ),
        ],
      );
    } finally {
      passController.clear();
      confirmController.clear();
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        passController.dispose();
        confirmController.dispose();
        errorNotifier.dispose();
      });
    }
  }

  Future<String?> _promptEnterBackupPassphrase(
    AppLocalizations l10n, {
    String? initialError,
  }) async {
    final passController = TextEditingController();
    final errorNotifier = ValueNotifier<String?>(initialError);

    void submit() {
      final pass = passController.text;
      if (pass.isEmpty) {
        errorNotifier.value = l10n.backupPassphraseEmpty;
        return;
      }
      Navigator.pop(context, pass);
    }

    try {
      return await showAppAlertDialog<String>(
        context: context,
        title: l10n.backupPassphraseEnterTitle,
        message: l10n.backupPassphraseEnterMessage,
        content: _EnterPassphraseDialogBody(
          passController: passController,
          errorNotifier: errorNotifier,
          placeholder: l10n.backupPassphraseEnterPlaceholder,
          onSubmit: submit,
        ),
        actions: [
          AppDialogAction(
            label: l10n.cancel,
            onPressed: () => Navigator.pop(context),
          ),
          AppDialogAction(
            label: l10n.backupPassphraseUnlock,
            isDefault: true,
            onPressed: submit,
          ),
        ],
      );
    } finally {
      passController.clear();
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        passController.dispose();
        errorNotifier.dispose();
      });
    }
  }

  Future<void> _exportFullBackup() async {
    if (_isExportingFullBackup || _isRestoringFullBackup) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isExportingFullBackup = true;
    });
    try {
      final passphrase = await _promptSetBackupPassphrase(l10n);
      if (passphrase == null || !mounted) return;
      final backup = await _fullBackupService.exportFullBackup(
        passphrase: passphrase,
      );
      if (backup.bytes.isEmpty) {
        throw Exception(l10n.exportBackupDataEmpty);
      }

      final fileName =
          'lumenflow_backup_${DateTime.now().toIso8601String().substring(0, 10)}.lumenflow';

      final result = await saveExportBytes(
        fileName: fileName,
        bytes: backup.bytes,
      );
      if (result.isCancelled) {
        return;
      }

      if (mounted) {
        final String content;
        if (result.locationType == 'saved') {
          content = result.formatSavedMessage(l10n);
        } else {
          final String locationName;
          switch (result.locationType) {
            case 'external':
              locationName = l10n.externalStorageDirectory;
              break;
            case 'app':
              locationName = l10n.appDocumentsDirectory;
              break;
            default:
              locationName = l10n.downloadDirectory;
          }
          content = l10n.exportLocation(locationName, result.filePath);
        }

        await showAppAlertDialog<void>(
          context: context,
          title: l10n.exportSuccess,
          message: content,
          actions: [
            AppDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      }
    } catch (e) {
      if (mounted) {
        await showAppAlertDialog<void>(
          context: context,
          title: l10n.exportFailed,
          message: l10n.exportError(e.toString()),
          actions: [
            AppDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExportingFullBackup = false;
        });
      }
    }
  }

  Future<void> _importFullBackup() async {
    if (_isExportingFullBackup || _isRestoringFullBackup) return;
    setState(() {
      _isRestoringFullBackup = true;
    });
    try {
      final result = await pickImportFile(
        allowedExtensions: const ['lumenflow'],
        dialogTitle: AppLocalizations.of(context)!.importFullBackup,
      );

      if (result == null || result.path == null) return;
      final file = File(result.path!);
      const maxBackupBytes = 512 * 1024 * 1024;
      if (await file.length() > maxBackupBytes) {
        throw const FormatException('Lumenflow archive is too large');
      }
      final bytes = await file.readAsBytes();
      final manifest = LumenflowArchive.inspectManifest(bytes);
      if (manifest.type != LumenflowArchiveType.fullBackup) {
        throw const FormatException('Not a lumenflow full backup archive');
      }

      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final bool? confirmed = await showAppAlertDialog<bool>(
        context: context,
        title: l10n.importFullBackup,
        message: l10n.importFullBackupConfirm,
        actions: [
          AppDialogAction(
            label: l10n.cancel,
            onPressed: () => Navigator.pop(context, false),
          ),
          AppDialogAction(
            label: l10n.importFullBackup,
            isDestructive: true,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      );

      if (confirmed != true || !mounted) return;

      String? passphraseError;
      while (mounted) {
        String? passphrase;
        if (manifest.isEncrypted) {
          passphrase = await _promptEnterBackupPassphrase(
            l10n,
            initialError: passphraseError,
          );
          if (passphrase == null || !mounted) return;
        }

        try {
          final summary = await _fullBackupService.importFullBackup(
            bytes,
            passphrase: passphrase,
          );
          await _loadSettings();

          if (mounted) {
            await showAppAlertDialog<void>(
              context: context,
              title: l10n.importSuccess,
              message: l10n.fullBackupRestored(
                summary.conversationCount,
                summary.globalMemoryCount,
              ),
              actions: [
                AppDialogAction(
                  label: l10n.ok,
                  isDefault: true,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            );
          }
          return;
        } on LumenflowInvalidPassphraseException {
          if (!manifest.isEncrypted) rethrow;
          passphraseError = l10n.lumenflowInvalidPassphrase;
        }
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        await showAppAlertDialog<void>(
          context: context,
          title: l10n.importFailed,
          message: l10n.importError(lumenflowErrorMessage(e, l10n)),
          actions: [
            AppDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRestoringFullBackup = false;
        });
      }
    }
  }

  Future<void> _exportSettings() async {
    if (_isSettingsArchiveBusy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isSettingsArchiveBusy = true;
    });
    try {
      final passphrase = await _promptSetBackupPassphrase(l10n);
      if (passphrase == null || !mounted) return;
      final bytes = await _settingsService.exportSettingsArchive(
        passphrase: passphrase,
      );
      if (bytes.isEmpty) {
        throw Exception(l10n.exportSettingsDataEmpty);
      }

      final fileName =
          'lumenflow_settings_${DateTime.now().toIso8601String().substring(0, 10)}.lumenflow';

      final result = await saveExportBytes(fileName: fileName, bytes: bytes);
      if (result.isCancelled) {
        return;
      }

      if (mounted) {
        final String content;
        if (result.locationType == 'saved') {
          content = result.formatSavedMessage(l10n);
        } else {
          final String locationName;
          switch (result.locationType) {
            case 'external':
              locationName = l10n.externalStorageDirectory;
              break;
            case 'app':
              locationName = l10n.appDocumentsDirectory;
              break;
            default:
              locationName = l10n.downloadDirectory;
          }
          content = l10n.exportLocation(locationName, result.filePath);
        }

        await showAppAlertDialog<void>(
          context: context,
          title: l10n.exportSuccess,
          message: content,
          actions: [
            AppDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      }
    } catch (e) {
      if (mounted) {
        await showAppAlertDialog<void>(
          context: context,
          title: l10n.exportFailed,
          message: l10n.exportError(e.toString()),
          actions: [
            AppDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSettingsArchiveBusy = false;
        });
      }
    }
  }

  Future<void> _importSettings() async {
    if (_isSettingsArchiveBusy) return;
    setState(() {
      _isSettingsArchiveBusy = true;
    });
    try {
      final result = await pickImportFile(
        allowedExtensions: const ['lumenflow'],
        dialogTitle: AppLocalizations.of(context)!.importSettings,
      );

      if (result != null && result.path != null) {
        final file = File(result.path!);
        const maxSettingsArchiveBytes = 16 * 1024 * 1024;
        if (await file.length() > maxSettingsArchiveBytes) {
          throw const FormatException('Lumenflow archive is too large');
        }
        final bytes = await file.readAsBytes();
        final manifest = LumenflowArchive.inspectManifest(bytes);
        if (manifest.type != LumenflowArchiveType.settings) {
          throw const FormatException('Not a lumenflow settings archive');
        }

        if (!mounted) return;
        final l10n = AppLocalizations.of(context)!;
        final bool? confirmed = await showAppAlertDialog<bool>(
          context: context,
          title: l10n.importSettings,
          message: l10n.importSettingsConfirm,
          actions: [
            AppDialogAction(
              label: l10n.cancel,
              onPressed: () => Navigator.pop(context, false),
            ),
            AppDialogAction(
              label: l10n.importSettings,
              isDestructive: true,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );

        if (confirmed != true || !mounted) return;

        String? passphraseError;
        while (mounted) {
          String? passphrase;
          if (manifest.isEncrypted) {
            passphrase = await _promptEnterBackupPassphrase(
              l10n,
              initialError: passphraseError,
            );
            if (passphrase == null || !mounted) return;
          }

          try {
            await _settingsService.importSettingsArchive(
              bytes,
              passphrase: passphrase,
            );
            await _loadSettings();

            if (mounted) {
              await showAppAlertDialog<void>(
                context: context,
                title: l10n.importSuccess,
                message: l10n.settingsImported,
                actions: [
                  AppDialogAction(
                    label: l10n.ok,
                    isDefault: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              );
            }
            return;
          } on LumenflowInvalidPassphraseException {
            if (!manifest.isEncrypted) rethrow;
            passphraseError = l10n.lumenflowInvalidPassphrase;
          }
        }
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        await showAppAlertDialog<void>(
          context: context,
          title: l10n.importFailed,
          message: l10n.importError(lumenflowErrorMessage(e, l10n)),
          actions: [
            AppDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSettingsArchiveBusy = false;
        });
      }
    }
  }

  Future<void> _showExportDataSheet() async {
    if (_isExportingFullBackup ||
        _isRestoringFullBackup ||
        _isSettingsArchiveBusy) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final choice = await showAppActionSheet<_DataTransferScope>(
      context: context,
      title: l10n.exportData,
      message: l10n.exportFullBackupDesc,
      actions: [
        AppActionSheetAction(
          label: l10n.exportFullBackup,
          onPressed: () =>
              Navigator.pop(context, _DataTransferScope.fullBackup),
        ),
        AppActionSheetAction(
          label: l10n.exportSettings,
          onPressed: () => Navigator.pop(context, _DataTransferScope.settings),
        ),
      ],
      cancelLabel: l10n.cancel,
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _DataTransferScope.fullBackup:
        await _exportFullBackup();
      case _DataTransferScope.settings:
        await _exportSettings();
    }
  }

  Future<void> _showImportDataSheet() async {
    if (_isExportingFullBackup ||
        _isRestoringFullBackup ||
        _isSettingsArchiveBusy) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final choice = await showAppActionSheet<_DataTransferScope>(
      context: context,
      title: l10n.importData,
      message: l10n.importFullBackupDesc,
      actions: [
        AppActionSheetAction(
          label: l10n.importFullBackup,
          onPressed: () =>
              Navigator.pop(context, _DataTransferScope.fullBackup),
        ),
        AppActionSheetAction(
          label: l10n.importSettings,
          onPressed: () => Navigator.pop(context, _DataTransferScope.settings),
        ),
      ],
      cancelLabel: l10n.cancel,
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _DataTransferScope.fullBackup:
        await _importFullBackup();
      case _DataTransferScope.settings:
        await _importSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SettingsPageScaffold(
      title: l10n.notificationsDataAbout,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: ListView(
        children: [
          SettingsSection(
            title: l10n.notificationSettings,
            children: [
              SettingsSwitchTile(
                title: l10n.enableNotification,
                subtitle: l10n.enableNotificationDesc,
                value: _notificationEnabled,
                onChanged: _handleNotificationChanged,
              ),
              if (Platform.isAndroid && _liveUpdateAvailable) ...[
                SettingsSwitchTile(
                  title: l10n.enableLiveUpdate,
                  subtitle: l10n.enableLiveUpdateDesc,
                  value: _liveUpdateEnabled,
                  onChanged: _handleLiveUpdateChanged,
                ),
                if (_liveUpdateEnabled && !_canPostPromotedNotifications)
                  SettingsActionTile(
                    icon: CupertinoIcons.bell_circle,
                    title: l10n.liveUpdatePermissionTitle,
                    subtitle: l10n.liveUpdatePermissionDesc,
                    onTap: _openLiveUpdatePermissionSettings,
                  ),
              ],
            ],
          ),
          SettingsSection(
            title: l10n.dataManagement,
            children: [
              SettingsActionTile(
                icon: CupertinoIcons.arrow_down_doc,
                title: l10n.exportData,
                subtitle: _isExportingFullBackup
                    ? l10n.fullBackupInProgress
                    : l10n.exportDataDesc,
                onTap: _showExportDataSheet,
              ),
              SettingsActionTile(
                icon: CupertinoIcons.arrow_up_doc,
                title: l10n.importData,
                subtitle: _isRestoringFullBackup
                    ? l10n.fullBackupRestoring
                    : l10n.importDataDesc,
                onTap: _showImportDataSheet,
              ),
            ],
          ),
          SettingsSection(
            title: l10n.about,
            children: [
              SettingsActionTile(
                title: l10n.credits,
                icon: CupertinoIcons.heart,
                onTap: _openCredits,
              ),
              SettingsActionTile(
                icon: CupertinoIcons.info_circle,
                title: l10n.about,
                onTap: _openAbout,
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

enum _DataTransferScope { fullBackup, settings }

class _SetPassphraseDialogBody extends StatefulWidget {
  const _SetPassphraseDialogBody({
    required this.passController,
    required this.confirmController,
    required this.errorNotifier,
    required this.passPlaceholder,
    required this.confirmPlaceholder,
    required this.onSubmit,
  });

  final TextEditingController passController;
  final TextEditingController confirmController;
  final ValueNotifier<String?> errorNotifier;
  final String passPlaceholder;
  final String confirmPlaceholder;
  final VoidCallback onSubmit;

  @override
  State<_SetPassphraseDialogBody> createState() =>
      _SetPassphraseDialogBodyState();
}

class _SetPassphraseDialogBodyState extends State<_SetPassphraseDialogBody> {
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  void _clearError() {
    if (widget.errorNotifier.value != null) {
      widget.errorNotifier.value = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final secondaryColor = AppColors.labelSecondary(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDialogTextField(
          controller: widget.passController,
          placeholder: widget.passPlaceholder,
          autofocus: true,
          obscureText: _obscurePass,
          textInputAction: TextInputAction.next,
          onChanged: (_) => _clearError(),
          suffixIcon: Icon(
            _obscurePass ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
            size: 18,
            color: secondaryColor,
          ),
          onSuffixTap: () => setState(() => _obscurePass = !_obscurePass),
        ),
        const SizedBox(height: 10),
        AppDialogTextField(
          controller: widget.confirmController,
          placeholder: widget.confirmPlaceholder,
          obscureText: _obscureConfirm,
          textInputAction: TextInputAction.done,
          onChanged: (_) => _clearError(),
          onSubmitted: (_) => widget.onSubmit(),
          suffixIcon: Icon(
            _obscureConfirm ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
            size: 18,
            color: secondaryColor,
          ),
          onSuffixTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
        ),
        ValueListenableBuilder<String?>(
          valueListenable: widget.errorNotifier,
          builder: (context, error, _) {
            if (error == null || error.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                style: AppTypography.caption(
                  context,
                  color: AppColors.red(context),
                ).copyWith(fontSize: 12.5),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _EnterPassphraseDialogBody extends StatefulWidget {
  const _EnterPassphraseDialogBody({
    required this.passController,
    required this.errorNotifier,
    required this.placeholder,
    required this.onSubmit,
  });

  final TextEditingController passController;
  final ValueNotifier<String?> errorNotifier;
  final String placeholder;
  final VoidCallback onSubmit;

  @override
  State<_EnterPassphraseDialogBody> createState() =>
      _EnterPassphraseDialogBodyState();
}

class _EnterPassphraseDialogBodyState
    extends State<_EnterPassphraseDialogBody> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDialogTextField(
          controller: widget.passController,
          placeholder: widget.placeholder,
          autofocus: true,
          obscureText: _obscure,
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (widget.errorNotifier.value != null) {
              widget.errorNotifier.value = null;
            }
          },
          onSubmitted: (_) => widget.onSubmit(),
          suffixIcon: Icon(
            _obscure ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
            size: 18,
            color: AppColors.labelSecondary(context),
          ),
          onSuffixTap: () => setState(() => _obscure = !_obscure),
        ),
        ValueListenableBuilder<String?>(
          valueListenable: widget.errorNotifier,
          builder: (context, error, _) {
            if (error == null || error.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                style: AppTypography.caption(
                  context,
                  color: AppColors.red(context),
                ).copyWith(fontSize: 12.5),
              ),
            );
          },
        ),
      ],
    );
  }
}
