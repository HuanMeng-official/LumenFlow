import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/message.dart';
import '../models/token_usage.dart';
import 'token_estimator.dart';

final NumberFormat _tokenCountFormat = NumberFormat('#,##0');

/// 格式化 Token 数量（千分位分组）。
String formatTokenCount(int count) {
  final safe = count < 0 ? 0 : count;
  return _tokenCountFormat.format(safe);
}

/// 解析某条消息用于 UI 展示的 Token 用量。
///
/// - 流式生成中的消息（[MessageStatus.sending]）返回 `null`，避免中途跳动或显示 0。
/// - AI 消息优先返回服务端报告的精确 [Message.tokenUsage]。
/// - 用户消息或未返回 `usage` 的历史/兼容 AI 消息，回退为本地估算并标记 `isEstimated: true`。
TokenUsage? resolveDisplayTokenUsage(Message message) {
  if (message.status == MessageStatus.sending) return null;

  if (!message.isUser &&
      message.tokenUsage != null &&
      message.tokenUsage!.hasData) {
    return message.tokenUsage;
  }

  var estimated = TokenEstimator.estimate(message.content);
  final reasoning = message.reasoningContent;
  if (!message.isUser && reasoning != null && reasoning.isNotEmpty) {
    estimated += TokenEstimator.estimate(reasoning);
  }
  if (estimated <= 0) return null;
  return TokenUsage.estimated(estimated);
}

/// 桌面端鼠标悬浮时的紧凑单行 Token 文案。
String formatCompactTokenUsage(AppLocalizations l10n, TokenUsage usage) {
  if (usage.isEstimated) {
    return l10n.tokenUsageEstimatedCompact(formatTokenCount(usage.totalTokens));
  }

  final buffer = StringBuffer(
    l10n.tokenUsageCompact(
      formatTokenCount(usage.promptTokens),
      formatTokenCount(usage.completionTokens),
      formatTokenCount(usage.totalTokens),
    ),
  );
  final subdetails = formatTokenUsageSubdetails(l10n, usage);
  if (subdetails != null) {
    buffer.write(' · $subdetails');
  }
  return buffer.toString();
}

/// 返回可选细分项（缓存命中 / 思考 Token），均不存在时返回 `null`。
String? formatTokenUsageSubdetails(AppLocalizations l10n, TokenUsage usage) {
  if (usage.isEstimated) return null;
  final parts = <String>[];
  if (usage.cachedTokens != null && usage.cachedTokens! > 0) {
    parts.add(l10n.tokenUsageCachedPart(formatTokenCount(usage.cachedTokens!)));
  }
  if (usage.reasoningTokens != null && usage.reasoningTokens! > 0) {
    parts.add(
      l10n.tokenUsageReasoningPart(formatTokenCount(usage.reasoningTokens!)),
    );
  }
  if (parts.isEmpty) return null;
  return parts.join(' · ');
}
