import 'dart:convert';

import './attachment.dart';
import './token_usage.dart';

/// 消息数据模型，表示聊天中的一条消息
///
/// 属性说明:
/// 1. id: 消息唯一标识符
/// 2. content: 消息文本内容
/// 3. reasoningContent: AI思考过程内容（可选）
/// 4. reasoningDurationMs: AI思考过程耗时（毫秒，可选）
/// 5. tokenUsage: AI单轮回复的 Token 用量（可选）
/// 6. isUser: 是否为用户发送的消息（true为用户，false为AI）
/// 7. timestamp: 消息时间戳
/// 8. status: 消息状态（发送中、已发送、错误）
/// 9. attachments: 附件列表，支持文件、图片等
///
/// 功能:
/// 1. toJson/fromJson: 支持JSON序列化和反序列化
/// 2. copyWith: 创建消息的副本并修改指定字段
class Message {
  static const Object _unset = Object();

  final String id;
  final String content;
  final String? reasoningContent;
  final int? reasoningDurationMs;
  final TokenUsage? tokenUsage;
  final bool isUser;
  final DateTime timestamp;
  final MessageStatus status;
  final List<Attachment> attachments;

  /// AI 回复的多个版本；用户消息通常为空。
  final List<MessageVariant> variants;
  final int activeVariantIndex;

  /// AI 生成本轮回复时调用过的工具及其结果。
  final List<MessageToolCall> toolCalls;

  Message({
    required this.id,
    required this.content,
    this.reasoningContent,
    this.reasoningDurationMs,
    this.tokenUsage,
    required this.isUser,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.attachments = const [],
    this.variants = const [],
    this.activeVariantIndex = 0,
    this.toolCalls = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'reasoningContent': reasoningContent,
      if (reasoningDurationMs != null)
        'reasoningDurationMs': reasoningDurationMs,
      if (tokenUsage != null && tokenUsage!.hasData)
        'tokenUsage': tokenUsage!.toJson(),
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'status': status.index,
      'attachments': attachments.map((a) => a.toJson()).toList(),
      'variants': variants.map((v) => v.toJson()).toList(),
      'activeVariantIndex': activeVariantIndex,
      'toolCalls': toolCalls.map((c) => c.toJson()).toList(),
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    final attachmentsJson = json['attachments'] as List? ?? [];
    final variantsJson = json['variants'] as List? ?? [];
    final variants = variantsJson
        .map((v) => MessageVariant.fromJson((v as Map).cast<String, dynamic>()))
        .toList();
    final rawIndex = (json['activeVariantIndex'] as num?)?.toInt() ?? 0;
    final activeIndex = variants.isEmpty
        ? 0
        : rawIndex.clamp(0, variants.length - 1);
    final toolCallsJson = json['toolCalls'] as List? ?? [];

    return Message(
      id: json['id'] as String,
      content: json['content'] as String,
      reasoningContent: json['reasoningContent'] as String?,
      reasoningDurationMs: _parseReasoningDurationMs(
        json['reasoningDurationMs'],
      ),
      tokenUsage: TokenUsage.fromJson(json['tokenUsage']),
      isUser: json['isUser'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: _parseMessageStatus(json['status']),
      attachments: attachmentsJson
          .map((a) => Attachment.fromJson((a as Map).cast<String, dynamic>()))
          .toList(),
      variants: variants,
      activeVariantIndex: activeIndex,
      toolCalls: toolCallsJson
          .map(
            (value) => MessageToolCall.fromJson(
              (value as Map).cast<String, dynamic>(),
            ),
          )
          .toList(),
    );
  }

  Message copyWith({
    String? id,
    String? content,
    Object? reasoningContent = _unset,
    Object? reasoningDurationMs = _unset,
    Object? tokenUsage = _unset,
    bool? isUser,
    DateTime? timestamp,
    MessageStatus? status,
    List<Attachment>? attachments,
    List<MessageVariant>? variants,
    int? activeVariantIndex,
    List<MessageToolCall>? toolCalls,
  }) {
    return Message(
      id: id ?? this.id,
      content: content ?? this.content,
      reasoningContent: identical(reasoningContent, _unset)
          ? this.reasoningContent
          : reasoningContent as String?,
      reasoningDurationMs: identical(reasoningDurationMs, _unset)
          ? this.reasoningDurationMs
          : reasoningDurationMs as int?,
      tokenUsage: identical(tokenUsage, _unset)
          ? this.tokenUsage
          : tokenUsage as TokenUsage?,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      attachments: attachments ?? this.attachments,
      variants: variants ?? this.variants,
      activeVariantIndex: activeVariantIndex ?? this.activeVariantIndex,
      toolCalls: toolCalls ?? this.toolCalls,
    );
  }
}

/// AI 回复的一个版本。
class MessageVariant {
  final String content;
  final String? reasoningContent;
  final int? reasoningDurationMs;
  final TokenUsage? tokenUsage;
  final DateTime timestamp;
  final MessageStatus status;
  final List<Attachment> attachments;
  final List<MessageToolCall> toolCalls;

  const MessageVariant({
    required this.content,
    this.reasoningContent,
    this.reasoningDurationMs,
    this.tokenUsage,
    required this.timestamp,
    required this.status,
    this.attachments = const [],
    this.toolCalls = const [],
  });

  MessageVariant copyWith({
    String? content,
    MessageStatus? status,
    List<Attachment>? attachments,
    List<MessageToolCall>? toolCalls,
  }) {
    return MessageVariant(
      content: content ?? this.content,
      reasoningContent: reasoningContent,
      reasoningDurationMs: reasoningDurationMs,
      tokenUsage: tokenUsage,
      timestamp: timestamp,
      status: status ?? this.status,
      attachments: attachments ?? this.attachments,
      toolCalls: toolCalls ?? this.toolCalls,
    );
  }

  factory MessageVariant.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'] as List? ?? const [];
    final rawToolCalls = json['toolCalls'] as List? ?? const [];
    return MessageVariant(
      content: json['content'] as String? ?? '',
      reasoningContent: json['reasoningContent'] as String?,
      reasoningDurationMs: _parseReasoningDurationMs(
        json['reasoningDurationMs'],
      ),
      tokenUsage: TokenUsage.fromJson(json['tokenUsage']),
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: _parseMessageStatus(json['status']),
      attachments: rawAttachments
          .map(
            (value) => Attachment.fromJson(
              (value as Map).cast<String, dynamic>(),
            ),
          )
          .toList(),
      toolCalls: rawToolCalls
          .map(
            (value) => MessageToolCall.fromJson(
              (value as Map).cast<String, dynamic>(),
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'reasoningContent': reasoningContent,
      if (reasoningDurationMs != null)
        'reasoningDurationMs': reasoningDurationMs,
      if (tokenUsage != null && tokenUsage!.hasData)
        'tokenUsage': tokenUsage!.toJson(),
      'timestamp': timestamp.toIso8601String(),
      'status': status.index,
      if (attachments.isNotEmpty)
        'attachments': attachments.map((a) => a.toJson()).toList(),
      'toolCalls': toolCalls.map((call) => call.toJson()).toList(),
    };
  }
}

int? _parseReasoningDurationMs(Object? value) {
  if (value is int) return value >= 0 ? value : null;
  if (value is num) {
    final rounded = value.round();
    return rounded >= 0 ? rounded : null;
  }
  return null;
}

/// AI 在一次回复中执行的一次工具调用。
class MessageToolCall {
  const MessageToolCall({
    required this.id,
    required this.name,
    this.argumentsJson = '',
    this.result,
    this.isError = false,
    this.running = false,
    this.previewImageBase64,
    this.previewImagePath,
    this.previewMimeType,
  });

  final String id;
  final String name;
  final String argumentsJson;

  /// 工具返回的原始内容；仍在执行时为 null。
  final String? result;
  final bool isError;
  final bool running;

  /// 可选的工具可视化截图帧：
  /// 1. 优先落盘到 computer_use_previews/ 并保存轻量本地路径 [previewImagePath]；
  /// 2. [previewImageBase64] 用于流式瞬态显示、跨设备同步传输与历史数据向后兼容。
  final String? previewImageBase64;
  final String? previewImagePath;
  final String? previewMimeType;

  bool get hasPreviewImage =>
      (previewImagePath != null && previewImagePath!.isNotEmpty) ||
      (previewImageBase64 != null && previewImageBase64!.isNotEmpty);

  String get formattedArguments {
    final trimmed = argumentsJson.trim();
    if (trimmed.isEmpty) return '';
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map || decoded is List) {
        return const JsonEncoder.withIndent('  ').convert(decoded);
      }
    } catch (_) {
      // Keep the raw payload so malformed or streaming JSON stays visible.
    }
    return argumentsJson;
  }

  MessageToolCall copyWith({
    String? id,
    String? name,
    String? argumentsJson,
    String? result,
    bool? isError,
    bool? running,
    String? previewImageBase64,
    String? previewImagePath,
    String? previewMimeType,
    bool clearPreviewImage = false,
    bool clearPreviewBase64 = false,
    bool clearPreviewPath = false,
  }) {
    return MessageToolCall(
      id: id ?? this.id,
      name: name ?? this.name,
      argumentsJson: argumentsJson ?? this.argumentsJson,
      result: result ?? this.result,
      isError: isError ?? this.isError,
      running: running ?? this.running,
      previewImageBase64: (clearPreviewImage || clearPreviewBase64)
          ? null
          : (previewImageBase64 ?? this.previewImageBase64),
      previewImagePath: (clearPreviewImage || clearPreviewPath)
          ? null
          : (previewImagePath ?? this.previewImagePath),
      previewMimeType: clearPreviewImage
          ? null
          : (previewMimeType ?? this.previewMimeType),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'argumentsJson': argumentsJson,
      'result': result,
      'isError': isError,
      'running': running,
      if (previewImageBase64 != null && previewImageBase64!.isNotEmpty)
        'previewImageBase64': previewImageBase64,
      if (previewImagePath != null && previewImagePath!.isNotEmpty)
        'previewImagePath': previewImagePath,
      if (previewMimeType != null && previewMimeType!.isNotEmpty)
        'previewMimeType': previewMimeType,
    };
  }

  factory MessageToolCall.fromJson(Map<String, dynamic> json) {
    return MessageToolCall(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      argumentsJson: json['argumentsJson'] as String? ?? '',
      result: json['result'] as String?,
      isError: json['isError'] as bool? ?? false,
      running: json['running'] as bool? ?? false,
      previewImageBase64: json['previewImageBase64'] as String?,
      previewImagePath: json['previewImagePath'] as String?,
      previewMimeType: json['previewMimeType'] as String?,
    );
  }
}

/// 消息状态枚举，表示消息的发送状态
///
/// 状态说明:
/// 1. sending: 消息正在发送中（适用于AI响应流式输出）
/// 2. sent: 消息已成功发送/接收
/// 3. error: 消息发送/接收失败
/// 4. stopped: 消息生成被用户手动停止
enum MessageStatus { sending, sent, error, stopped }

MessageStatus _parseMessageStatus(dynamic raw) {
  if (raw is int && raw >= 0 && raw < MessageStatus.values.length) {
    return MessageStatus.values[raw];
  }
  return MessageStatus.sent;
}
