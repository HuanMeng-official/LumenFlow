/// 跨对话全局记忆分类。
enum GlobalMemoryCategory {
  profile,
  preference,
  project,
  constraint,
  other,
}

GlobalMemoryCategory parseGlobalMemoryCategory(Object? raw) {
  final value = raw?.toString().trim().toLowerCase() ?? '';
  for (final item in GlobalMemoryCategory.values) {
    if (item.name == value) return item;
  }
  return GlobalMemoryCategory.other;
}

/// 跨对话全局记忆来源。
enum GlobalMemorySource {
  tool,
  background,
  manual,
}

GlobalMemorySource parseGlobalMemorySource(Object? raw) {
  final value = raw?.toString().trim().toLowerCase() ?? '';
  for (final item in GlobalMemorySource.values) {
    if (item.name == value) return item;
  }
  return GlobalMemorySource.manual;
}

/// 单条跨对话全局记忆（仅在普通对话模式自动读写与注入）。
class GlobalMemoryEntry {
  const GlobalMemoryEntry({
    required this.id,
    required this.category,
    required this.content,
    required this.source,
    this.sourceConversationId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final GlobalMemoryCategory category;
  final String content;
  final GlobalMemorySource source;
  final String? sourceConversationId;
  final DateTime createdAt;
  final DateTime updatedAt;

  GlobalMemoryEntry copyWith({
    String? id,
    GlobalMemoryCategory? category,
    String? content,
    GlobalMemorySource? source,
    String? sourceConversationId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GlobalMemoryEntry(
      id: id ?? this.id,
      category: category ?? this.category,
      content: content ?? this.content,
      source: source ?? this.source,
      sourceConversationId: sourceConversationId ?? this.sourceConversationId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.name,
      'content': content,
      'source': source.name,
      if (sourceConversationId != null && sourceConversationId!.isNotEmpty)
        'sourceConversationId': sourceConversationId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  static DateTime _parseTimestamp(Object? raw, DateTime fallback) {
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch(raw.round());
    }
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return parsed;
      final asInt = int.tryParse(raw);
      if (asInt != null) return DateTime.fromMillisecondsSinceEpoch(asInt);
    }
    return fallback;
  }

  factory GlobalMemoryEntry.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return GlobalMemoryEntry(
      id: (json['id'] as String? ?? '').trim(),
      category: parseGlobalMemoryCategory(json['category']),
      content: (json['content'] as String? ?? '').trim(),
      source: parseGlobalMemorySource(json['source']),
      sourceConversationId: (json['sourceConversationId'] as String?)?.trim(),
      createdAt: _parseTimestamp(json['createdAt'], now),
      updatedAt: _parseTimestamp(json['updatedAt'], now),
    );
  }
}

/// 跨普通对话历史检索的单条消息命中。
class CrossChatMessageHit {
  const CrossChatMessageHit({
    required this.conversationId,
    required this.conversationTitle,
    required this.messageId,
    required this.role,
    required this.timestampMs,
    required this.snippet,
  });

  final String conversationId;
  final String conversationTitle;
  final String messageId;
  final String role;
  final int timestampMs;
  final String snippet;

  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      'conversationTitle': conversationTitle,
      'messageId': messageId,
      'role': role,
      'timestamp': timestampMs,
      'snippet': snippet,
    };
  }
}

/// 跨普通对话历史检索的单条对话摘要/事实命中。
class CrossChatSummaryHit {
  const CrossChatSummaryHit({
    required this.conversationId,
    required this.conversationTitle,
    required this.updatedAtMs,
    required this.snippet,
  });

  final String conversationId;
  final String conversationTitle;
  final int updatedAtMs;
  final String snippet;

  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      'conversationTitle': conversationTitle,
      'updatedAt': updatedAtMs,
      'snippet': snippet,
    };
  }
}

/// 跨普通对话历史检索聚合结果。
class CrossChatRecallResult {
  const CrossChatRecallResult({
    required this.query,
    required this.messages,
    required this.summaries,
  });

  final String query;
  final List<CrossChatMessageHit> messages;
  final List<CrossChatSummaryHit> summaries;

  Map<String, dynamic> toJson() {
    return {
      'query': query,
      'messages': messages.map((item) => item.toJson()).toList(),
      'summaries': summaries.map((item) => item.toJson()).toList(),
    };
  }
}

/// 后台提炼与去重整理的结果摘要。
class GlobalMemoryConsolidationResult {
  const GlobalMemoryConsolidationResult({
    required this.added,
    required this.updated,
    required this.deleted,
    required this.totalAfter,
  });

  final int added;
  final int updated;
  final int deleted;
  final int totalAfter;

  bool get changed => added > 0 || updated > 0 || deleted > 0;
}
