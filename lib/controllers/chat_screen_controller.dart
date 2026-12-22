import 'package:flutter/foundation.dart';

/// 桌面壳控制嵌入聊天区的窄接口。
class ChatScreenController {
  Object? _owner;
  Future<void> Function(String conversationId, {bool forceReload})?
  _openConversation;
  Future<void> Function()? _createNewConversation;
  Future<void> Function({String? onlyIfId})? _clearCurrentConversation;
  VoidCallback? _refreshConfiguration;

  void attach({
    required Object owner,
    required Future<void> Function(String conversationId, {bool forceReload})
    openConversation,
    required Future<void> Function() createNewConversation,
    required Future<void> Function({String? onlyIfId}) clearCurrentConversation,
    required VoidCallback refreshConfiguration,
  }) {
    _owner = owner;
    _openConversation = openConversation;
    _createNewConversation = createNewConversation;
    _clearCurrentConversation = clearCurrentConversation;
    _refreshConfiguration = refreshConfiguration;
  }

  void detach(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _openConversation = null;
    _createNewConversation = null;
    _clearCurrentConversation = null;
    _refreshConfiguration = null;
  }

  Future<void> openConversation(
    String conversationId, {
    bool forceReload = false,
  }) async {
    await _openConversation?.call(conversationId, forceReload: forceReload);
  }

  Future<void> createNewConversation() async {
    await _createNewConversation?.call();
  }

  Future<void> clearCurrentConversation({String? onlyIfId}) async {
    await _clearCurrentConversation?.call(onlyIfId: onlyIfId);
  }

  void refreshConfiguration() {
    _refreshConfiguration?.call();
  }
}
