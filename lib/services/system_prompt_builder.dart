/// 组合系统提示词。
///
/// 顺序固定为：基础提示 → 自定义提示 → 角色卡前世界书 → 角色预设 →
/// 角色卡后世界书 → 主动记忆提示 → 按需检索提示 → 跨对话全局记忆提示 →
/// 跨对话历史检索提示 → 世界书 → 全局记忆 → 本会话记忆。
/// 记忆放最后，既更靠近对话、又能让演变后的状态压过静态人设。
String composeSystemPrompt({
  required String basePrompt,
  required String customPrompt,
  required String presetPrompt,
  String beforePresetPrompt = '',
  String afterPresetPrompt = '',
  String skillsCatalogBlock = '',
  String noteInstruction = '',
  String recallInstruction = '',
  String globalMemoryInstruction = '',
  String crossChatRecallInstruction = '',
  String worldInfoBlock = '',
  String globalMemoryBlock = '',
  String memoryBlock = '',
}) {
  final sections = <String>[
    basePrompt,
    customPrompt,
    beforePresetPrompt,
    presetPrompt,
    afterPresetPrompt,
    skillsCatalogBlock,
    noteInstruction,
    recallInstruction,
    globalMemoryInstruction,
    crossChatRecallInstruction,
    worldInfoBlock,
    globalMemoryBlock,
    memoryBlock,
  ].map((section) => section.trim()).where((section) => section.isNotEmpty);

  return sections.join('\n\n');
}
