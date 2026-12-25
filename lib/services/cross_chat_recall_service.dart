import 'dart:convert';

import '../models/global_memory.dart';
import 'conversation_database.dart';

/// 跨普通对话历史检索服务。
///
/// 严格仅检索「其他普通对话」（prompt_preset_enabled = 0 且排除当前会话），
/// 彻底与角色扮演对话隔离，绝不串戏。
class CrossChatRecallService {
  CrossChatRecallService([ConversationDatabase? database])
    : _database = database ?? ConversationDatabase();

  final ConversationDatabase _database;

  Future<CrossChatRecallResult> search({
    required String excludeConversationId,
    required String query,
    int maxMessages = 6,
    int maxSummaries = 4,
  }) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      return CrossChatRecallResult(
        query: normalizedQuery,
        messages: const [],
        summaries: const [],
      );
    }

    final terms = _searchTerms(normalizedQuery);
    final rawMessages = await _database.queryOtherNormalConversationMessages(
      excludeConversationId: excludeConversationId,
      terms: terms,
    );
    final rawMemories = await _database.queryOtherNormalConversationMemories(
      excludeConversationId: excludeConversationId,
    );

    final scoredMessages = <_ScoredCrossMessage>[];
    for (final row in rawMessages) {
      final content = (row['content'] as String? ?? '').trim();
      if (content.isEmpty) continue;
      final title = (row['conversationTitle'] as String? ?? '').trim();
      final score = _score(content, terms) + (_score(title, terms) > 0 ? 1 : 0);
      if (score <= 0) continue;
      scoredMessages.add(
        _ScoredCrossMessage(
          score: score,
          timestampMs: row['timestamp'] as int? ?? 0,
          hit: CrossChatMessageHit(
            conversationId: row['conversationId'] as String,
            conversationTitle: title,
            messageId: row['messageId'] as String,
            role: (row['isUser'] as bool? ?? false) ? 'user' : 'assistant',
            timestampMs: row['timestamp'] as int? ?? 0,
            snippet: _snippet(content, terms, 220),
          ),
        ),
      );
    }

    scoredMessages.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.timestampMs.compareTo(a.timestampMs);
    });

    final scoredSummaries = <_ScoredCrossSummary>[];
    for (final row in rawMemories) {
      final title = (row['conversationTitle'] as String? ?? '').trim();
      final summary = (row['summary'] as String? ?? '').trim();
      final factsText = _extractActiveFactsText(row['facts'] as String? ?? '');
      final combined = [
        if (summary.isNotEmpty) summary,
        if (factsText.isNotEmpty) factsText,
      ].join('\n');
      if (combined.isEmpty) continue;

      final score =
          _score(combined, terms) + (_score(title, terms) > 0 ? 1 : 0);
      if (score <= 0) continue;

      scoredSummaries.add(
        _ScoredCrossSummary(
          score: score,
          updatedAtMs: row['updatedAt'] as int? ?? 0,
          hit: CrossChatSummaryHit(
            conversationId: row['conversationId'] as String,
            conversationTitle: title,
            updatedAtMs: row['updatedAt'] as int? ?? 0,
            snippet: _snippet(combined, terms, 240),
          ),
        ),
      );
    }

    scoredSummaries.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.updatedAtMs.compareTo(a.updatedAtMs);
    });

    return CrossChatRecallResult(
      query: normalizedQuery,
      messages: scoredMessages
          .take(maxMessages)
          .map((item) => item.hit)
          .toList(growable: false),
      summaries: scoredSummaries
          .take(maxSummaries)
          .map((item) => item.hit)
          .toList(growable: false),
    );
  }

  static String _extractActiveFactsText(String rawFactsJson) {
    if (rawFactsJson.trim().isEmpty || rawFactsJson.trim() == '[]') return '';
    try {
      final decoded = jsonDecode(rawFactsJson);
      if (decoded is! List) return '';
      final lines = <String>[];
      for (final item in decoded) {
        if (item is Map) {
          final status = (item['status'] ?? 'active').toString();
          if (status != 'active') continue;
          final text = (item['text'] ?? '').toString().trim();
          if (text.isNotEmpty) lines.add(text);
        }
      }
      return lines.join('；');
    } catch (_) {
      return '';
    }
  }

  static List<String> _searchTerms(String query) {
    final terms = <String>{query.toLowerCase()};
    for (final part in query.toLowerCase().split(
      RegExp(r'[\s,，。;；、!?！？:：]+'),
    )) {
      final trimmed = part.trim();
      if (trimmed.isNotEmpty) terms.add(trimmed);
    }
    return terms.toList(growable: false);
  }

  static int _score(String haystack, List<String> terms) {
    final lower = haystack.toLowerCase();
    var score = 0;
    for (final term in terms) {
      if (term.isNotEmpty && lower.contains(term)) {
        score += term.length >= 2 ? 2 : 1;
      }
    }
    return score;
  }

  static String _snippet(String text, List<String> terms, int maxChars) {
    final lower = text.toLowerCase();
    var index = -1;
    for (final term in terms) {
      final found = lower.indexOf(term);
      if (found != -1 && (index == -1 || found < index)) {
        index = found;
      }
    }
    if (index == -1) index = 0;

    final total = text.length;
    var start = (index > 60 ? index - 60 : 0).clamp(0, total);
    if (start > 0 &&
        start < total &&
        text.codeUnitAt(start) >= 0xDC00 &&
        text.codeUnitAt(start) <= 0xDFFF) {
      start++;
    }
    var end = (start + maxChars).clamp(start, total);
    if (end > start &&
        end < total &&
        text.codeUnitAt(end - 1) >= 0xD800 &&
        text.codeUnitAt(end - 1) <= 0xDBFF &&
        text.codeUnitAt(end) >= 0xDC00 &&
        text.codeUnitAt(end) <= 0xDFFF) {
      end--;
    }
    final snippet = text
        .substring(start, end)
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return '${start > 0 ? '…' : ''}$snippet${end < total ? '…' : ''}';
  }
}

class _ScoredCrossMessage {
  const _ScoredCrossMessage({
    required this.score,
    required this.timestampMs,
    required this.hit,
  });

  final int score;
  final int timestampMs;
  final CrossChatMessageHit hit;
}

class _ScoredCrossSummary {
  const _ScoredCrossSummary({
    required this.score,
    required this.updatedAtMs,
    required this.hit,
  });

  final int score;
  final int updatedAtMs;
  final CrossChatSummaryHit hit;
}
