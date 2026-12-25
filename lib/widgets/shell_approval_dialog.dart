import 'package:cupertino_ui/cupertino_ui.dart';

import '../ai/contracts/cancellation_token.dart';
import '../ai/contracts/tool_approval.dart';
import '../ai/mcp/guarded_mcp_tool_executor.dart';
import '../ai/tools/builtin_computer_use_tool.dart';
import '../ai/tools/builtin_shell_tool.dart';
import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';

/// 终端命令执行前的用户确认弹窗。
///
/// 明确展示目标 Shell、工作目录与完整命令内容，支持：
/// 1. 「运行」：仅允许本次执行；
/// 2. 「本对话允许此工具」：本次及当前对话内放行该工具；
/// 3. 「拒绝」：拦截执行。
Future<ToolApprovalDecision> showShellApprovalDialog({
  required BuildContext context,
  required ShellCommandRequest request,
  CancellationToken? cancellationToken,
  bool allowRememberForConversation = true,
}) {
  final l10n = AppLocalizations.of(context)!;
  final canRemember = allowRememberForConversation && !request.isDestructive;
  return _showToolApprovalDialog(
    context: context,
    title: l10n.shellApprovalTitle,
    content: _ShellApprovalContent(request: request, l10n: l10n),
    allowOnceLabel: l10n.shellApprovalRun,
    allowForConversationLabel: canRemember
        ? l10n.toolApprovalAllowConversation
        : null,
    denyLabel: l10n.shellApprovalDeny,
    isDestructive: request.isDestructive,
    cancellationToken: cancellationToken,
  );
}

/// 外部 MCP 工具调用前的用户确认弹窗。
///
/// 明确展示来源 MCP 服务器、工具名称、风险标注与格式化参数；
/// 非破坏性工具支持「本对话允许此工具」，destructiveHint == true 的高危工具强制每次确认。
Future<ToolApprovalDecision> showMcpToolApprovalDialog({
  required BuildContext context,
  required McpToolApprovalRequest request,
  CancellationToken? cancellationToken,
  bool allowRememberForConversation = true,
}) {
  final l10n = AppLocalizations.of(context)!;
  final canRemember = allowRememberForConversation && !request.isDestructive;
  return _showToolApprovalDialog(
    context: context,
    title: l10n.mcpApprovalTitle,
    content: _McpApprovalContent(request: request, l10n: l10n),
    allowOnceLabel: l10n.toolApprovalAllowOnce,
    allowForConversationLabel: canRemember
        ? l10n.toolApprovalAllowConversation
        : null,
    denyLabel: l10n.shellApprovalDeny,
    isDestructive: request.isDestructive,
    cancellationToken: cancellationToken,
  );
}

/// 桌面端 Computer Use（屏幕观察与键鼠控制）执行前的用户确认弹窗。
///
/// 明确展示目标平台、操作类型与参数详情，支持：
/// 1. 「仅本次允许」：允许本次操作；
/// 2. 「本对话允许此工具」：允许当前对话内连续执行桌面控制，可随时点「停止」中止；
/// 3. 「拒绝」：拦截本次操作。
Future<ToolApprovalDecision> showComputerUseApprovalDialog({
  required BuildContext context,
  required ComputerUseApprovalRequest request,
  CancellationToken? cancellationToken,
  bool allowRememberForConversation = true,
}) {
  final l10n = AppLocalizations.of(context)!;
  final isMutating = !request.action.isReadOnly;
  final canRemember = allowRememberForConversation && !request.isHighRisk;
  return _showToolApprovalDialog(
    context: context,
    title: l10n.computerUseApprovalTitle,
    content: _ComputerUseApprovalContent(request: request, l10n: l10n),
    allowOnceLabel: l10n.toolApprovalAllowOnce,
    allowForConversationLabel: canRemember
        ? l10n.toolApprovalAllowConversation
        : null,
    denyLabel: l10n.shellApprovalDeny,
    isDestructive: isMutating || request.isHighRisk,
    cancellationToken: cancellationToken,
  );
}

Future<ToolApprovalDecision> _showToolApprovalDialog({
  required BuildContext context,
  required String title,
  required Widget content,
  required String allowOnceLabel,
  required String? allowForConversationLabel,
  required String denyLabel,
  required bool isDestructive,
  CancellationToken? cancellationToken,
}) async {
  if (!context.mounted) return ToolApprovalDecision.deny;
  if (cancellationToken?.isCancelled ?? false) {
    return ToolApprovalDecision.deny;
  }

  final navigator = Navigator.of(context, rootNavigator: false);
  var dialogOpen = true;
  void Function()? removeCancelListener;

  if (cancellationToken != null) {
    removeCancelListener = cancellationToken.addListener(() {
      if (dialogOpen && navigator.mounted && navigator.canPop()) {
        dialogOpen = false;
        navigator.pop(ToolApprovalDecision.deny);
      }
    });
  }

  try {
    final decision = await showSwiftAlertDialog<ToolApprovalDecision>(
      context: context,
      title: title,
      barrierDismissible: false,
      content: content,
      actions: [
        SwiftDialogAction(
          label: allowOnceLabel,
          isDefault: !isDestructive,
          isDestructive: isDestructive,
          onPressed: () {
            dialogOpen = false;
            Navigator.pop(context, ToolApprovalDecision.allowOnce);
          },
        ),
        if (allowForConversationLabel != null)
          SwiftDialogAction(
            label: allowForConversationLabel,
            onPressed: () {
              dialogOpen = false;
              Navigator.pop(context, ToolApprovalDecision.allowForConversation);
            },
          ),
        SwiftDialogAction(
          label: denyLabel,
          onPressed: () {
            dialogOpen = false;
            Navigator.pop(context, ToolApprovalDecision.deny);
          },
        ),
      ],
    );
    if (cancellationToken?.isCancelled ?? false) {
      return ToolApprovalDecision.deny;
    }
    return decision ?? ToolApprovalDecision.deny;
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
    final danger = SwiftColors.red(context);
    final isDestructive = request.isDestructive;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _ApprovalMetaRow(
                icon: CupertinoIcons.chevron_right_square,
                iconColor: isDestructive ? danger : accent,
                label: l10n.shellApprovalShellLabel,
                value: _sanitizeVisibleApprovalText(request.shell.displayName),
                valueColor: label,
                boldValue: true,
              ),
            ),
            if (isDestructive) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: danger.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.mcpApprovalRiskDestructive,
                  style: SwiftTypography.caption(
                    context,
                    color: danger,
                    tabularFigures: false,
                  ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        _ApprovalMetaRow(
          icon: CupertinoIcons.folder,
          iconColor: muted,
          label: l10n.shellApprovalCwdLabel,
          value: _sanitizeVisibleApprovalText(request.workingDirectory),
          valueColor: muted,
          maxLines: 6,
        ),
        const SizedBox(height: 10),
        _ApprovalCodeBox(
          header: l10n.shellApprovalCommandLabel,
          code: request.command,
        ),
        const SizedBox(height: 10),
        Text(
          isDestructive
              ? l10n.mcpApprovalDestructiveWarning
              : l10n.shellApprovalWarning,
          style: SwiftTypography.caption(
            context,
            color: isDestructive ? danger : muted,
            tabularFigures: false,
          ),
        ),
      ],
    );
  }
}

class _McpApprovalContent extends StatelessWidget {
  const _McpApprovalContent({
    required this.request,
    required this.l10n,
  });

  final McpToolApprovalRequest request;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final muted = SwiftColors.labelSecondary(context);
    final label = SwiftColors.label(context);
    final accent = SwiftColors.accent(context);
    final danger = SwiftColors.red(context);

    final badgeColor = request.isDestructive
        ? danger
        : (request.isReadOnly ? SwiftColors.green(context) : accent);
    final badgeLabel = request.isDestructive
        ? l10n.mcpApprovalRiskDestructive
        : (request.isReadOnly
              ? l10n.mcpApprovalRiskReadOnly
              : l10n.mcpApprovalRiskExternal);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ApprovalMetaRow(
          icon: CupertinoIcons.cube,
          iconColor: accent,
          label: l10n.mcpApprovalServerLabel,
          value: _sanitizeVisibleApprovalText(request.serverName),
          valueColor: label,
          boldValue: true,
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.wrench,
              size: 14,
              color: muted,
            ),
            const SizedBox(width: 6),
            Text(
              l10n.mcpApprovalToolLabel,
              style: SwiftTypography.footnote(context, color: muted),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _sanitizeVisibleApprovalText(request.toolName),
                style: SwiftTypography.footnote(
                  context,
                  color: label,
                ).copyWith(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badgeLabel,
                style: SwiftTypography.caption(
                  context,
                  color: badgeColor,
                  tabularFigures: false,
                ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _ApprovalCodeBox(
          header: l10n.toolArguments,
          code: request.formattedArguments,
        ),
        const SizedBox(height: 10),
        Text(
          request.isDestructive
              ? l10n.mcpApprovalDestructiveWarning
              : l10n.mcpApprovalWarning,
          style: SwiftTypography.caption(
            context,
            color: request.isDestructive ? danger : muted,
            tabularFigures: false,
          ),
        ),
      ],
    );
  }
}

class _ComputerUseApprovalContent extends StatelessWidget {
  const _ComputerUseApprovalContent({
    required this.request,
    required this.l10n,
  });

  final ComputerUseApprovalRequest request;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final muted = SwiftColors.labelSecondary(context);
    final label = SwiftColors.label(context);
    final accent = SwiftColors.accent(context);
    final danger = SwiftColors.red(context);
    final badgeColor = request.isHighRisk
        ? danger
        : (request.isReadOnly ? SwiftColors.green(context) : accent);
    final badgeLabel = request.isHighRisk
        ? l10n.mcpApprovalRiskDestructive
        : (request.isReadOnly
              ? l10n.mcpApprovalRiskReadOnly
              : l10n.computerUseApprovalControlBadge);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ApprovalMetaRow(
          icon: CupertinoIcons.desktopcomputer,
          iconColor: request.isHighRisk ? danger : accent,
          label: l10n.computerUseApprovalTargetLabel,
          value: _sanitizeVisibleApprovalText(request.platformDisplayName),
          valueColor: label,
          boldValue: true,
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.hand_point_left,
              size: 14,
              color: muted,
            ),
            const SizedBox(width: 6),
            Text(
              l10n.computerUseApprovalActionLabel,
              style: SwiftTypography.footnote(context, color: muted),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _sanitizeVisibleApprovalText(request.summary),
                style: SwiftTypography.footnote(
                  context,
                  color: label,
                ).copyWith(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badgeLabel,
                style: SwiftTypography.caption(
                  context,
                  color: badgeColor,
                  tabularFigures: false,
                ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _ApprovalCodeBox(
          header: l10n.toolArguments,
          code: request.detailsJson,
        ),
        const SizedBox(height: 10),
        Text(
          request.isHighRisk
              ? l10n.mcpApprovalDestructiveWarning
              : l10n.computerUseApprovalWarning,
          style: SwiftTypography.caption(
            context,
            color: request.isHighRisk ? danger : muted,
            tabularFigures: false,
          ),
        ),
      ],
    );
  }
}

class _ApprovalMetaRow extends StatelessWidget {
  const _ApprovalMetaRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
    this.boldValue = false,
    this.maxLines = 1,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;
  final bool boldValue;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final muted = SwiftColors.labelSecondary(context);
    return Row(
      crossAxisAlignment: maxLines > 1
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 6),
        Text(
          label,
          style: SwiftTypography.footnote(context, color: muted),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: (boldValue
                    ? SwiftTypography.footnote(context, color: valueColor)
                          .copyWith(fontWeight: FontWeight.w600)
                    : SwiftTypography.caption(
                        context,
                        color: valueColor,
                        tabularFigures: false,
                      )),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ApprovalCodeBox extends StatelessWidget {
  const _ApprovalCodeBox({
    required this.header,
    required this.code,
  });

  final String header;
  final String code;

  @override
  Widget build(BuildContext context) {
    final muted = SwiftColors.labelSecondary(context);
    final label = SwiftColors.label(context);
    final fillSoft = SwiftColors.fillSoft(context);
    final hairline = SwiftColors.hairline(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          header,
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
              _sanitizeVisibleApprovalText(code),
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
      ],
    );
  }
}

/// 将隐藏控制字符、零宽字符与 Unicode 双向覆盖符（BiDi）显式转义，
/// 防止攻击者通过视觉欺骗使展示内容与实际执行命令不一致。
String _sanitizeVisibleApprovalText(String input) {
  if (input.isEmpty) return input;
  final out = StringBuffer();
  for (final rune in input.runes) {
    final isBidi =
        (rune >= 0x202A && rune <= 0x202E) ||
        (rune >= 0x2066 && rune <= 0x2069) ||
        rune == 0x200E ||
        rune == 0x200F ||
        rune == 0x061C;
    final isZeroWidth =
        (rune >= 0x200B && rune <= 0x200D) ||
        rune == 0xFEFF ||
        rune == 0x2028 ||
        rune == 0x2029;
    final isControl =
        (rune < 0x20 && rune != 0x0A && rune != 0x09) || rune == 0x7F;
    if (isBidi || isZeroWidth || isControl) {
      final hex = rune.toRadixString(16).toUpperCase().padLeft(4, '0');
      out.write('\\u$hex');
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}
