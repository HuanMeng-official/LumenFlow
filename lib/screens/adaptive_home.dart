import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../ai/contracts/tool_approval.dart';
import '../services/phone_link/phone_link_manager.dart';
import '../utils/platform_utils.dart';
import '../widgets/shell_approval_dialog.dart';
import 'desktop/desktop_home_screen.dart';
import 'mobile_home_shell.dart';

class AdaptiveHome extends StatefulWidget {
  const AdaptiveHome({super.key});

  @override
  State<AdaptiveHome> createState() => _AdaptiveHomeState();
}

class _AdaptiveHomeState extends State<AdaptiveHome> {
  bool _registeredApprovalHandlers = false;

  @override
  void initState() {
    super.initState();
    unawaited(_registerMobileApprovals());
  }

  Future<void> _registerMobileApprovals() async {
    final manager = PhoneLinkManager.instance;
    await manager.initialize();
    if (!mounted || manager.isDesktop) return;
    _registeredApprovalHandlers = true;
    manager.registerMobileApprovalHandlers(
      onShellApproval: (request) async {
        if (!mounted) return ToolApprovalDecision.deny;
        return showShellApprovalDialog(
          context: Navigator.of(context, rootNavigator: true).context,
          request: request,
        );
      },
      onMcpApproval: (request) async {
        if (!mounted) return ToolApprovalDecision.deny;
        return showMcpToolApprovalDialog(
          context: Navigator.of(context, rootNavigator: true).context,
          request: request,
        );
      },
      onComputerUseApproval: (request) async {
        if (!mounted) return ToolApprovalDecision.deny;
        return showComputerUseApprovalDialog(
          context: Navigator.of(context, rootNavigator: true).context,
          request: request,
        );
      },
    );
  }

  @override
  void dispose() {
    if (_registeredApprovalHandlers) {
      PhoneLinkManager.instance.registerMobileApprovalHandlers();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useDesktop = shouldUseDesktopHome(
      size: MediaQuery.sizeOf(context),
    );
    return useDesktop ? const DesktopHomeScreen() : const MobileHomeShell();
  }
}
