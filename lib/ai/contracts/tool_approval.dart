/// 工具执行前的用户授权决策。
enum ToolApprovalDecision {
  /// 拒绝本次执行。
  deny,

  /// 仅允许本次执行。
  allowOnce,

  /// 允许本次及当前对话内后续相同工具的调用（高危破坏性工具不可使用）。
  allowForConversation,
}

/// 按对话维度维护的内存级工具放行白名单。
///
/// 仅在应用当前运行期且限定在对应 `conversationId` 内生效；
/// 切换新对话、清空或删除对话时不会跨会话泄漏权限。
class ConversationToolApprovalMemory {
  final Map<String, Set<String>> _allowedByConversation =
      <String, Set<String>>{};

  bool isAllowed(String? conversationId, String toolKey) {
    if (conversationId == null || conversationId.isEmpty) return false;
    return _allowedByConversation[conversationId]?.contains(toolKey) ?? false;
  }

  void allow(String? conversationId, String toolKey) {
    if (conversationId == null || conversationId.isEmpty) return;
    _allowedByConversation
        .putIfAbsent(conversationId, () => <String>{})
        .add(toolKey);
  }

  void clearConversation(String conversationId) {
    _allowedByConversation.remove(conversationId);
  }

  void clearAll() {
    _allowedByConversation.clear();
  }
}
