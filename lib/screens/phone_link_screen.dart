import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/phone_link/phone_link_manager.dart';
import '../services/phone_link/phone_link_models.dart';
import '../widgets/settings/settings_action_tile.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';
import '../widgets/settings/settings_switch_tile.dart';
import 'qr_scanner_screen.dart';

/// 局域网手机连接页面（桌面端展示二维码/配对码与设备管理；手机端扫码/配对、同步与远程代理开关）。
class PhoneLinkScreen extends StatefulWidget {
  const PhoneLinkScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
    this.manager,
  });

  final bool embedded;
  final String? previousPageTitle;
  final PhoneLinkManager? manager;

  @override
  State<PhoneLinkScreen> createState() => _PhoneLinkScreenState();
}

class _PhoneLinkScreenState extends State<PhoneLinkScreen> {
  late final PhoneLinkManager _manager;
  final TextEditingController _hostController = TextEditingController();
  final TextEditingController _portController = TextEditingController(
    text: '${PhoneLinkProtocol.defaultPort}',
  );
  final TextEditingController _codeController = TextEditingController();

  bool _isBusy = false;
  String? _statusError;

  @override
  void initState() {
    super.initState();
    _manager = widget.manager ?? PhoneLinkManager.instance;
    _manager.addListener(_onManagerChanged);
    _initManager();
  }

  @override
  void dispose() {
    _manager.removeListener(_onManagerChanged);
    _hostController.dispose();
    _portController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _initManager() async {
    await _manager.initialize();
    if (!mounted) return;
    setState(() {});
  }

  void _onManagerChanged() {
    if (!mounted) return;
    setState(() {});
  }

  String _formatCode(String code) {
    if (code.length != 6) return code;
    return '${code.substring(0, 3)} ${code.substring(3)}';
  }

  Future<void> _showNotice(String title, String message) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showAppAlertDialog<void>(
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

  Future<bool> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
    bool isDestructive = false,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppAlertDialog<bool>(
      context: context,
      title: title,
      message: message,
      actions: [
        AppDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        AppDialogAction(
          label: confirmLabel,
          isDefault: !isDestructive,
          isDestructive: isDestructive,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    return confirmed == true;
  }

  Future<void> _toggleDesktopHost(bool enabled) async {
    setState(() {
      _isBusy = true;
      _statusError = null;
    });
    try {
      if (enabled) {
        await _manager.startHost();
      } else {
        await _manager.stopHost();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _scanQrAndPair() async {
    final raw = await Navigator.of(context, rootNavigator: true).push<String>(
      CupertinoPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (!mounted || raw == null || raw.trim().isEmpty) return;

    setState(() {
      _isBusy = true;
      _statusError = null;
    });
    try {
      await _manager.pairWithQrString(raw);
    } catch (e) {
      if (mounted) {
        setState(() => _statusError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _pairManually() async {
    final l10n = AppLocalizations.of(context)!;
    final host = _hostController.text.trim();
    final port =
        int.tryParse(_portController.text.trim()) ??
        PhoneLinkProtocol.defaultPort;
    final code = _codeController.text.replaceAll(RegExp(r'\s+'), '');

    if (host.isEmpty || code.length != 6) {
      setState(() => _statusError = l10n.phoneLinkManualFieldsRequired);
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _isBusy = true;
      _statusError = null;
    });
    try {
      await _manager.pairManually(host: host, port: port, code: code);
      if (mounted) {
        _codeController.clear();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _syncPullFromHost() async {
    if (_isBusy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isBusy = true;
      _statusError = null;
    });
    try {
      final confirmed = await _confirmAction(
        title: l10n.phoneLinkSyncPullTitle,
        message: l10n.phoneLinkSyncPullConfirm,
        confirmLabel: l10n.confirm,
        isDestructive: true,
      );
      if (!confirmed || !mounted) return;

      final restored = await _manager.syncPullFromHost();
      if (!mounted) return;
      await _showNotice(
        l10n.phoneLinkSyncSuccess,
        l10n.fullBackupRestored(
          restored.conversationCount,
          restored.globalMemoryCount,
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _statusError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _syncPushToHost() async {
    if (_isBusy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isBusy = true;
      _statusError = null;
    });
    try {
      final confirmed = await _confirmAction(
        title: l10n.phoneLinkSyncPushTitle,
        message: l10n.phoneLinkSyncPushConfirm,
        confirmLabel: l10n.confirm,
        isDestructive: true,
      );
      if (!confirmed || !mounted) return;

      final exported = await _manager.syncPushToHost();
      if (!mounted) return;
      await _showNotice(
        l10n.phoneLinkSyncSuccess,
        l10n.phoneLinkSyncPushDone(
          exported.conversationCount,
          exported.globalMemoryCount,
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _statusError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SettingsPageScaffold(
      title: l10n.phoneLinkTitle,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: Builder(
        builder: (innerContext) => ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding:
              MediaQuery.paddingOf(innerContext) +
              const EdgeInsets.only(top: 6, bottom: 28),
          children: [
            if (_statusError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.red(context).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusError!,
                    style: AppTypography.footnote(
                      context,
                      color: AppColors.red(context),
                    ),
                  ),
                ),
              ),
            if (_manager.isDesktop)
              ..._buildDesktopView(context, l10n)
            else
              ..._buildMobileView(context, l10n),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDesktopView(BuildContext context, AppLocalizations l10n) {
    final payload = _manager.pairingPayload;
    final muted = AppColors.labelSecondary(context);
    final accent = AppColors.accent(context);

    return [
      SettingsSection(
        title: l10n.phoneLinkHostSection,
        footer: l10n.phoneLinkLanOnlyNote,
        children: [
          SettingsSwitchTile(
            title: l10n.phoneLinkEnableHost,
            subtitle: _manager.isHostRunning
                ? l10n.phoneLinkHostRunning(
                    '${_manager.selectedAddress}:${_manager.hostPort}',
                  )
                : l10n.phoneLinkEnableHostDesc,
            value: _manager.isHostRunning,
            onChanged: _isBusy ? (_) {} : _toggleDesktopHost,
          ),
          SettingsSwitchTile(
            title: l10n.phoneLinkAutoSync,
            subtitle: l10n.phoneLinkAutoSyncDesc,
            value: _manager.autoSyncEnabled,
            onChanged: (v) => _manager.setAutoSyncEnabled(v),
          ),
        ],
      ),
      if (_manager.isHostRunning && payload == null)
        SettingsSection(
          title: l10n.phoneLinkPairingSection,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: l10n.phoneLinkRefreshCode,
                  icon: CupertinoIcons.qrcode,
                  compact: true,
                  onPressed: _manager.regeneratePairingCode,
                ),
              ),
            ),
          ],
        ),
      if (_manager.isHostRunning && payload != null)
        SettingsSection(
          title: l10n.phoneLinkPairingSection,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 440;
                final qrBox = Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: CupertinoColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.hairline(context),
                      width: 0.5,
                    ),
                  ),
                  child: QrImageView(
                    data: payload.toUriString(),
                    version: QrVersions.auto,
                    size: isWide ? 148 : 180,
                    backgroundColor: CupertinoColors.white,
                  ),
                );

                final infoColumn = Column(
                  crossAxisAlignment: isWide
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Text(
                      l10n.phoneLinkPairingCodeLabel,
                      style: AppTypography.footnote(context, color: muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatCode(payload.code),
                      style: AppTypography.title2(context).copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${payload.host}:${payload.port}',
                      style: AppTypography.footnote(context, color: muted),
                    ),
                    if (_manager.localAddresses.length > 1) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: isWide
                            ? WrapAlignment.start
                            : WrapAlignment.center,
                        children: [
                          for (final ip in _manager.localAddresses)
                            AppPressable(
                              onPressed: () => _manager.selectAddress(ip),
                              radius: AppRadius.pill,
                              backgroundColor: ip == _manager.selectedAddress
                                  ? accent.withValues(alpha: 0.14)
                                  : AppColors.fillSoft(context),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Text(
                                ip,
                                style: AppTypography.caption(
                                  context,
                                  color: ip == _manager.selectedAddress
                                      ? accent
                                      : muted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    AppButton(
                      label: l10n.phoneLinkRefreshCode,
                      icon: CupertinoIcons.refresh,
                      compact: true,
                      onPressed: _manager.regeneratePairingCode,
                    ),
                  ],
                );

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            qrBox,
                            const SizedBox(width: 20),
                            Expanded(child: infoColumn),
                          ],
                        )
                      : Column(
                          children: [
                            qrBox,
                            const SizedBox(height: 14),
                            infoColumn,
                          ],
                        ),
                );
              },
            ),
          ],
        ),
      SettingsSection(
        title: l10n.phoneLinkPairedDevices,
        children: [
          if (_manager.pairedDevices.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text(
                l10n.phoneLinkNoPairedDevices,
                style: AppTypography.footnote(context, color: muted),
              ),
            )
          else
            for (final device in _manager.pairedDevices)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _manager.connectedDeviceIds.contains(
                          device.deviceId,
                        )
                            ? AppColors.green(context)
                            : muted.withValues(alpha: 0.45),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            device.deviceName,
                            style: AppTypography.body(context).copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            _manager.connectedDeviceIds.contains(
                              device.deviceId,
                            )
                                ? l10n.phoneLinkConnected
                                : l10n.phoneLinkDisconnected,
                            style: AppTypography.caption(
                              context,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppButton(
                      label: l10n.phoneLinkUnpair,
                      compact: true,
                      style: AppButtonStyle.destructive,
                      onPressed: () => _manager.revokeDevice(device.deviceId),
                    ),
                  ],
                ),
              ),
        ],
      ),
    ];
  }

  List<Widget> _buildMobileView(BuildContext context, AppLocalizations l10n) {
    final host = _manager.pairedHost;
    final muted = AppColors.labelSecondary(context);

    if (host == null) {
      return [
        SettingsSection(
          title: l10n.phoneLinkScanSection,
          footer: l10n.phoneLinkLanOnlyNote,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: l10n.phoneLinkScanQr,
                  icon: CupertinoIcons.qrcode_viewfinder,
                  style: AppButtonStyle.filled,
                  onPressed: _isBusy ? null : _scanQrAndPair,
                ),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: l10n.phoneLinkManualSection,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.phoneLinkHostIpLabel,
                    style: AppTypography.footnote(
                      context,
                      color: muted,
                    ).copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  AppTextField(
                    controller: _hostController,
                    placeholder: l10n.phoneLinkHostIpPlaceholder,
                    keyboardType: TextInputType.url,
                    onChanged: (_) {
                      if (_statusError != null) {
                        setState(() => _statusError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.phoneLinkPortPlaceholder,
                              style: AppTypography.footnote(
                                context,
                                color: muted,
                              ).copyWith(fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 6),
                            AppTextField(
                              controller: _portController,
                              placeholder: l10n.phoneLinkPortPlaceholder,
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.phoneLinkCodePlaceholder,
                              style: AppTypography.footnote(
                                context,
                                color: muted,
                              ).copyWith(fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 6),
                            AppTextField(
                              controller: _codeController,
                              placeholder: l10n.phoneLinkCodePlaceholder,
                              keyboardType: TextInputType.number,
                              onChanged: (_) {
                                if (_statusError != null) {
                                  setState(() => _statusError = null);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppButton(
                    label: l10n.phoneLinkPairConnect,
                    style: AppButtonStyle.filled,
                    onPressed: _isBusy ? null : _pairManually,
                  ),
                ],
              ),
            ),
          ],
        ),
      ];
    }

    final caps = _manager.hostCapabilities;
    final isConnected = _manager.isMobileConnected;
    final isConnecting =
        _manager.connectionState == PhoneLinkConnectionState.connecting;

    return [
      SettingsSection(
        title: l10n.phoneLinkConnectedHostSection,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isConnected
                            ? AppColors.green(context)
                            : muted.withValues(alpha: 0.45),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        host.hostName,
                        style: AppTypography.headline(context),
                      ),
                    ),
                    Text(
                      isConnected
                          ? l10n.phoneLinkConnected
                          : (isConnecting
                                ? l10n.phoneLinkConnecting
                                : l10n.phoneLinkDisconnected),
                      style: AppTypography.footnote(
                        context,
                        color: isConnected ? AppColors.green(context) : muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${host.host}:${host.port}',
                  style: AppTypography.footnote(context, color: muted),
                ),
                if (caps != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${caps.platform}'
                    '${caps.activeModel.isNotEmpty ? ' · ${caps.activeModel}' : ''}'
                    '${caps.availableShells.isNotEmpty ? ' · ${caps.availableShells.join(' / ')}' : ''}',
                    style: AppTypography.caption(context, color: muted),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: isConnected
                            ? l10n.phoneLinkDisconnect
                            : l10n.phoneLinkConnect,
                        compact: true,
                        style: isConnected
                            ? AppButtonStyle.plain
                            : AppButtonStyle.filled,
                        onPressed: _isBusy
                            ? null
                            : () async {
                                setState(() {
                                  _isBusy = true;
                                  _statusError = null;
                                });
                                try {
                                  if (isConnected) {
                                    await _manager.disconnectFromHost();
                                  } else {
                                    await _manager.connectToHost();
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    setState(() => _statusError = e.toString());
                                  }
                                } finally {
                                  if (mounted) setState(() => _isBusy = false);
                                }
                              },
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      label: l10n.phoneLinkUnpair,
                      compact: true,
                      style: AppButtonStyle.destructive,
                      onPressed: _isBusy ? null : _manager.unpairHost,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      SettingsSection(
        title: l10n.phoneLinkRemoteSection,
        children: [
          SettingsSwitchTile(
            title: l10n.phoneLinkAutoSync,
            subtitle: l10n.phoneLinkAutoSyncDesc,
            value: _manager.autoSyncEnabled,
            onChanged: (v) => _manager.setAutoSyncEnabled(v),
          ),
          SettingsSwitchTile(
            title: l10n.phoneLinkRemoteExecution,
            subtitle: l10n.phoneLinkRemoteExecutionDesc,
            value: _manager.remoteExecutionEnabled,
            onChanged: (v) => _manager.setRemoteExecutionEnabled(v),
          ),
        ],
      ),
      SettingsSection(
        title: l10n.phoneLinkSyncSection,
        children: [
          SettingsActionTile(
            icon: CupertinoIcons.arrow_down_circle,
            title: l10n.phoneLinkSyncPullTitle,
            subtitle: l10n.phoneLinkSyncPullDesc,
            trailing: _isBusy ? const AppLoadingIndicator(size: 16) : null,
            onTap: _isBusy ? null : _syncPullFromHost,
          ),
          SettingsActionTile(
            icon: CupertinoIcons.arrow_up_circle,
            title: l10n.phoneLinkSyncPushTitle,
            subtitle: l10n.phoneLinkSyncPushDesc,
            trailing: _isBusy ? const AppLoadingIndicator(size: 16) : null,
            onTap: _isBusy ? null : _syncPushToHost,
          ),
        ],
      ),
    ];
  }
}
