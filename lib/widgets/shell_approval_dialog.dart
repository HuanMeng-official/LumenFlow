import 'package:cupertino_ui/cupertino_ui.dart';

import '../ai/contracts/cancellation_token.dart';
import '../ai/tools/builtin_shell_tool.dart';
import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';

/// 终端命令执行前的用户确认弹窗。
///
/// 明确展示目标 Shell、工作目录与完整命令内容，仅在用户点击「运行」后返回 `true`；
/// 点击「拒绝」或流式请求被取消时返回 `false`。
Future<bool> showShellApprovalDialog({
  required BuildContext context,
  required ShellCommandRequest request,
  CancellationToken? cancellationToken,
}) async {
  if (!context.mounted) return false;
  if (cancellationToken?.isCancelled ?? false) return false;

  final l10n = AppLocalizations.of(context)!;
  final navigator = Navigator.of(context, rootNavigator: false);
  var dialogOpen = true;
  void Function()? removeCancelListener;

  if (cancellationToken != null) {
    removeCancelListener = cancellationToken.addListener(() {
      if (dialogOpen && navigator.mounted && navigator.canPop()) {
        dialogOpen = false;
        navigator.pop(false);
      }
    });
  }

  try {
    final approved = await showSwiftAlertDialog<bool>(
      context: context,
      title: l10n.shellApprovalTitle,
      barrierDismissible: false,
      content: _ShellApprovalContent(request: request, l10n: l10n),
      actions: [
        SwiftDialogAction(
          label: l10n.shellApprovalDeny,
          onPressed: () {
            dialogOpen = false;
            Navigator.pop(context, false);
          },
        ),
        SwiftDialogAction(
          label: l10n.shellApprovalRun,
          isDefault: true,
          onPressed: () {
            dialogOpen = false;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    return approved == true && !(cancellationToken?.isCancelled ?? false);
  } finally {
    dialogOpen = false;
    removeCancelListener?.call();
  }
}

class _ShellApprovalContent extends StatelessWidget {
  const _ShellApprovalContent({
    required this.request,
    required this.l10n,
  });

  final ShellCommandRequest request;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final muted = SwiftColors.labelSecondary(context);
    final label = SwiftColors.label(context);
    final accent = SwiftColors.accent(context);
    final fillSoft = SwiftColors.fillSoft(context);
    final hairline = SwiftColors.hairline(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              CupertinoIcons.chevron_right_square,
              size: 15,
              color: accent,
            ),
            const SizedBox(width: 6),
            Text(
              l10n.shellApprovalShellLabel,
              style: SwiftTypography.footnote(context, color: muted),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                request.shell.displayName,
                style: SwiftTypography.footnote(
                  context,
                  color: label,
                ).copyWith(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              CupertinoIcons.folder,
              size: 14,
              color: muted,
            ),
            const SizedBox(width: 6),
            Text(
              l10n.shellApprovalCwdLabel,
              style: SwiftTypography.footnote(context, color: muted),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                request.workingDirectory,
                style: SwiftTypography.caption(
                  context,
                  color: muted,
                  tabularFigures: false,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          l10n.shellApprovalCommandLabel,
          style: SwiftTypography.caption(context, color: muted).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxHeight: 180),
          decoration: BoxDecoration(
            color: fillSoft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: hairline, width: 0.5),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(10),
            child: Text(
              request.command,
              style: TextStyle(
                fontFamily: 'monospace',
                fontFamilyFallback: const [
                  'Cascadia Mono',
                  'Consolas',
                  'SF Mono',
                  'Menlo',
                ],
                fontSize: 12.5,
                height: 1.45,
                color: label,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.shellApprovalWarning,
          style: SwiftTypography.caption(
            context,
            color: muted,
            tabularFigures: false,
          ),
        ),
      ],
    );
  }
}
