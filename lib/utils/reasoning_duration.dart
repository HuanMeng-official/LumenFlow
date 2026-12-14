import '../l10n/app_localizations.dart';

/// 将毫秒耗时四舍五入为整秒（半入：小数部分 < 0.5 舍去，>= 0.5 进一位）。
///
/// 例如：
/// - `12400` ms (12.4s) -> `12`
/// - `12499` ms (12.499s) -> `12`
/// - `12500` ms (12.5s) -> `13`
/// - `499` ms (0.499s) -> `0`
/// - `500` ms (0.5s) -> `1`
int roundReasoningDurationSeconds(int durationMs) {
  if (durationMs <= 0) return 0;
  return (durationMs + 500) ~/ 1000;
}

/// 将思考耗时（毫秒）格式化为本地化时长文本。
String formatReasoningDuration(AppLocalizations l10n, int durationMs) {
  final totalSeconds = roundReasoningDurationSeconds(durationMs);
  if (totalSeconds <= 0) {
    return l10n.durationLessThanOneSecond;
  }
  if (totalSeconds < 60) {
    return l10n.durationSeconds(totalSeconds);
  }
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  if (seconds == 0) {
    return l10n.durationMinutes(minutes);
  }
  return l10n.durationMinutesSeconds(minutes, seconds);
}

/// 生成思考折叠栏标题文本。
///
/// - 思考进行中：不足 0.5 秒时显示「正在思考」，达到 0.5 秒后实时显示四舍五入后的耗时。
/// - 思考完成后：历史旧消息（`durationMs == null`）回退显示「已思考」，否则显示「已思考 X 秒」。
String formatReasoningHeaderLabel(
  AppLocalizations l10n, {
  required int? durationMs,
  required bool isThinking,
}) {
  if (isThinking) {
    if (durationMs == null || roundReasoningDurationSeconds(durationMs) <= 0) {
      return l10n.reasoningThinking;
    }
    return l10n.reasoningThinkingWithDuration(
      formatReasoningDuration(l10n, durationMs),
    );
  }
  if (durationMs == null) {
    return l10n.reasoningDone;
  }
  return l10n.reasoningDoneWithDuration(
    formatReasoningDuration(l10n, durationMs),
  );
}
