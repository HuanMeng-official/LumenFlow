import 'message.dart';

class Conversation {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Message> messages;

  /// 会话级思考模式，不跟随全局设置。
  final bool thinkingMode;

  /// 会话级角色预设开关与预设 ID。
  final bool promptPresetEnabled;
  final String promptPresetId;

  /// 是否置顶；置顶会话排在列表最前。
  final bool isPinned;

  /// 会话级绑定的平台 ID；为空表示跟随全局默认平台。
  final String platformId;

  /// 会话级绑定的模型名称；为空表示跟随所选平台的默认模型。
  final String model;

  bool get hasModelBinding =>
      platformId.trim().isNotEmpty || model.trim().isNotEmpty;

  Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
    this.thinkingMode = false,
    this.promptPresetEnabled = false,
    this.promptPresetId = '',
    this.isPinned = false,
    this.platformId = '',
    this.model = '',
  });

  Conversation copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Message>? messages,
    bool? thinkingMode,
    bool? promptPresetEnabled,
    String? promptPresetId,
    bool? isPinned,
    String? platformId,
    String? model,
  }) {
    return Conversation(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
      thinkingMode: thinkingMode ?? this.thinkingMode,
      promptPresetEnabled:
          promptPresetEnabled ?? this.promptPresetEnabled,
      promptPresetId: promptPresetId ?? this.promptPresetId,
      isPinned: isPinned ?? this.isPinned,
      platformId: platformId ?? this.platformId,
      model: model ?? this.model,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'messages': messages.map((m) => m.toJson()).toList(),
      'thinkingMode': thinkingMode,
      'promptPresetEnabled': promptPresetEnabled,
      'promptPresetId': promptPresetId,
      'isPinned': isPinned,
      if (platformId.isNotEmpty) 'platformId': platformId,
      if (model.isNotEmpty) 'model': model,
    };
  }

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      messages: (json['messages'] as List)
          .map((m) => Message.fromJson(m as Map<String, dynamic>))
          .toList(),
      thinkingMode: json['thinkingMode'] as bool? ?? false,
      promptPresetEnabled: json['promptPresetEnabled'] as bool? ?? false,
      promptPresetId: json['promptPresetId'] as String? ?? '',
      isPinned: json['isPinned'] as bool? ?? false,
      platformId: json['platformId'] as String? ?? '',
      model: json['model'] as String? ?? '',
    );
  }

  static String generateTitle(String firstMessage) {
    final runes = firstMessage.runes;
    if (runes.length <= 20) {
      return firstMessage;
    }
    return '${String.fromCharCodes(runes.take(20))}...';
  }
}
