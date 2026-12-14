/// 单条消息（或单轮模型回复）的 Token 用量记录。
///
/// - 对于支持返回 `usage` 的服务端，保存精确的输入/输出/总计 Token，以及可选的
///   缓存命中与思考 Token 细分（[isEstimated] 为 `false`）。
/// - 对于用户消息或未返回 `usage` 的兼容接口，可通过 [TokenUsage.estimated]
///   表示本地估算值（[isEstimated] 为 `true`）。
class TokenUsage {
  final int promptTokens;
  final int completionTokens;
  final int totalTokens;
  final int? cachedTokens;
  final int? reasoningTokens;
  final bool isEstimated;

  const TokenUsage({
    required this.promptTokens,
    required this.completionTokens,
    int? totalTokens,
    this.cachedTokens,
    this.reasoningTokens,
    this.isEstimated = false,
  }) : totalTokens = totalTokens ?? (promptTokens + completionTokens);

  const TokenUsage.estimated(int totalTokens)
    : promptTokens = 0,
      completionTokens = 0,
      totalTokens = totalTokens < 0 ? 0 : totalTokens,
      cachedTokens = null,
      reasoningTokens = null,
      isEstimated = true;

  bool get hasData =>
      promptTokens > 0 || completionTokens > 0 || totalTokens > 0;

  TokenUsage operator +(TokenUsage other) {
    final prompt = promptTokens + other.promptTokens;
    final completion = completionTokens + other.completionTokens;
    final total = totalTokens + other.totalTokens;
    final cached = _sumOptional(cachedTokens, other.cachedTokens);
    final reasoning = _sumOptional(reasoningTokens, other.reasoningTokens);
    return TokenUsage(
      promptTokens: prompt,
      completionTokens: completion,
      totalTokens: total,
      cachedTokens: cached,
      reasoningTokens: reasoning,
      isEstimated: isEstimated && other.isEstimated,
    );
  }

  static TokenUsage? combine(TokenUsage? a, TokenUsage? b) {
    if (a == null || !a.hasData) return b != null && b.hasData ? b : null;
    if (b == null || !b.hasData) return a;
    return a + b;
  }

  Map<String, dynamic> toJson() {
    return {
      'promptTokens': promptTokens,
      'completionTokens': completionTokens,
      'totalTokens': totalTokens,
      if (cachedTokens != null && cachedTokens! > 0)
        'cachedTokens': cachedTokens,
      if (reasoningTokens != null && reasoningTokens! > 0)
        'reasoningTokens': reasoningTokens,
      if (isEstimated) 'isEstimated': true,
    };
  }

  static TokenUsage? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = raw.cast<String, dynamic>();
    final prompt = _parseNonNegativeInt(map['promptTokens']) ?? 0;
    final completion = _parseNonNegativeInt(map['completionTokens']) ?? 0;
    final total =
        _parseNonNegativeInt(map['totalTokens']) ?? (prompt + completion);
    if (prompt <= 0 && completion <= 0 && total <= 0) {
      return null;
    }
    final cached = _parsePositiveInt(map['cachedTokens']);
    final reasoning = _parsePositiveInt(map['reasoningTokens']);
    final isEstimated = map['isEstimated'] == true;
    return TokenUsage(
      promptTokens: prompt,
      completionTokens: completion,
      totalTokens: total,
      cachedTokens: cached,
      reasoningTokens: reasoning,
      isEstimated: isEstimated,
    );
  }

  /// 解析 OpenAI Chat Completions / Responses / Gemini 等常见协议的 `usage` 对象。
  static TokenUsage? fromProviderMap(Object? raw) {
    if (raw is! Map) return null;
    final map = raw.cast<String, dynamic>();

    final prompt =
        _parseNonNegativeInt(map['prompt_tokens']) ??
        _parseNonNegativeInt(map['input_tokens']) ??
        _parseNonNegativeInt(map['total_input_tokens']) ??
        _parseNonNegativeInt(map['promptTokenCount']) ??
        0;

    final completion =
        _parseNonNegativeInt(map['completion_tokens']) ??
        _parseNonNegativeInt(map['output_tokens']) ??
        _parseNonNegativeInt(map['total_output_tokens']) ??
        _parseNonNegativeInt(map['candidatesTokenCount']) ??
        0;

    final rawTotal =
        _parseNonNegativeInt(map['total_tokens']) ??
        _parseNonNegativeInt(map['totalTokenCount']);
    final total =
        rawTotal != null && rawTotal > 0 ? rawTotal : (prompt + completion);

    final promptDetails = map['prompt_tokens_details'];
    final inputDetails = map['input_tokens_details'];
    final cached =
        _parsePositiveInt(
          promptDetails is Map ? promptDetails['cached_tokens'] : null,
        ) ??
        _parsePositiveInt(
          inputDetails is Map ? inputDetails['cached_tokens'] : null,
        ) ??
        _parsePositiveInt(map['prompt_cache_hit_tokens']) ??
        _parsePositiveInt(map['total_cached_tokens']) ??
        _parsePositiveInt(map['cached_tokens']) ??
        _parsePositiveInt(map['cachedContentTokenCount']);

    final completionDetails = map['completion_tokens_details'];
    final outputDetails = map['output_tokens_details'];
    final reasoning =
        _parsePositiveInt(
          completionDetails is Map
              ? completionDetails['reasoning_tokens']
              : null,
        ) ??
        _parsePositiveInt(
          outputDetails is Map ? outputDetails['reasoning_tokens'] : null,
        ) ??
        _parsePositiveInt(map['total_thought_tokens']) ??
        _parsePositiveInt(map['total_reasoning_tokens']) ??
        _parsePositiveInt(map['thought_tokens']) ??
        _parsePositiveInt(map['thoughtsTokenCount']) ??
        _parsePositiveInt(map['reasoning_tokens']);

    if (prompt <= 0 && completion <= 0 && total <= 0) {
      return null;
    }

    return TokenUsage(
      promptTokens: prompt,
      completionTokens: completion,
      totalTokens: total,
      cachedTokens: cached,
      reasoningTokens: reasoning,
    );
  }

  static int? _sumOptional(int? a, int? b) {
    if (a == null && b == null) return null;
    final sum = (a ?? 0) + (b ?? 0);
    return sum > 0 ? sum : null;
  }

  static int? _parseNonNegativeInt(Object? value) {
    if (value is int) return value >= 0 ? value : null;
    if (value is num) {
      final rounded = value.round();
      return rounded >= 0 ? rounded : null;
    }
    return null;
  }

  static int? _parsePositiveInt(Object? value) {
    final parsed = _parseNonNegativeInt(value);
    return parsed != null && parsed > 0 ? parsed : null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TokenUsage &&
        other.promptTokens == promptTokens &&
        other.completionTokens == completionTokens &&
        other.totalTokens == totalTokens &&
        other.cachedTokens == cachedTokens &&
        other.reasoningTokens == reasoningTokens &&
        other.isEstimated == isEstimated;
  }

  @override
  int get hashCode => Object.hash(
    promptTokens,
    completionTokens,
    totalTokens,
    cachedTokens,
    reasoningTokens,
    isEstimated,
  );

  @override
  String toString() =>
      'TokenUsage(prompt: $promptTokens, completion: $completionTokens, '
      'total: $totalTokens, cached: $cachedTokens, '
      'reasoning: $reasoningTokens, estimated: $isEstimated)';
}
