import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/character_growth.dart';
import '../../models/conversation.dart';
import '../../models/conversation_memory.dart';
import '../../models/prompt_preset.dart';
import '../../models/world_info.dart';
import '../../screens/memory_viewer_screen.dart';
import '../../services/character_growth_engine.dart';
import '../../services/conversation_service.dart';
import '../../services/world_info_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/preset_sections.dart';
import '../preset_sections_view.dart';
import '../world_info_activation_panel.dart';

/// 桌面端右侧检查器抽屉：包含记忆档案视图与角色世界书解锁列表。
class ChatInspectorDrawer extends StatelessWidget {
  const ChatInspectorDrawer({
    super.key,
    required this.conversation,
    required this.conversationService,
    required this.roleplayActive,
    required this.activePreset,
    required this.currentMemory,
    required this.memoryCompressionEnabled,
    required this.memoryRevision,
    required this.inspectorTab,
    required this.onTabChanged,
    required this.onClose,
    required this.onMemoryChanged,
  });

  final Conversation? conversation;
  final ConversationService conversationService;
  final bool roleplayActive;
  final PromptPreset? activePreset;
  final ConversationMemory? currentMemory;
  final bool memoryCompressionEnabled;
  final int memoryRevision;
  final int inspectorTab;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onClose;
  final VoidCallback onMemoryChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final worldInfo = roleplayActive ? activePreset?.worldInfo : null;
    final hasWorldInfo = worldInfo != null;
    final effectiveTab = hasWorldInfo ? inspectorTab : 0;

    return SwiftGlassScope(
      child: ColoredBox(
        color: CupertinoColors.transparent,
        child: Column(
          children: [
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: SwiftColors.hairline(context),
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  if (hasWorldInfo)
                    Expanded(
                      child: SwiftSegmentedControl<int>(
                        selected: effectiveTab,
                        height: 32,
                        radius: SwiftRadius.pill,
                        items: [
                          SwiftSegmentItem(
                            value: 0,
                            label: l10n.memoryViewerTitle,
                          ),
                          SwiftSegmentItem(
                            value: 1,
                            label: l10n.worldInfo,
                          ),
                        ],
                        onChanged: onTabChanged,
                      ),
                    )
                  else
                    Expanded(
                      child: Text(
                        roleplayActive
                            ? l10n.memoryViewerRoleplayTitle
                            : l10n.memoryViewerTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SwiftTypography.headline(context).copyWith(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  SwiftButton(
                    icon: CupertinoIcons.xmark,
                    iconSize: 13.5,
                    compact: true,
                    style: SwiftButtonStyle.glass,
                    radius: SwiftRadius.pill,
                    tintColor: SwiftColors.labelSecondary(context),
                    onPressed: onClose,
                  ),
                ],
              ),
            ),
            Expanded(
              child: (effectiveTab == 0 || worldInfo == null)
                  ? (conversation == null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                l10n.memoryViewerEmptyTitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTokens.labelSecondary(context),
                                ),
                              ),
                            ),
                          )
                        : MemoryViewerScreen(
                            key: ValueKey(conversation!.id),
                            conversationId: conversation!.id,
                            conversationService: conversationService,
                            roleplayMode: roleplayActive,
                            preset: activePreset,
                            embedded: true,
                            memoryCompressionEnabled: memoryCompressionEnabled,
                            revision: memoryRevision,
                            onMemoryChanged: onMemoryChanged,
                          ))
                  : _InspectorWorldInfoList(
                      worldInfo: worldInfo,
                      growthConfig: activePreset?.growthConfig,
                      currentMemory: currentMemory,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InspectorWorldInfoList extends StatelessWidget {
  const _InspectorWorldInfoList({
    required this.worldInfo,
    required this.growthConfig,
    required this.currentMemory,
  });

  final WorldInfo worldInfo;
  final CharacterGrowthConfig? growthConfig;
  final ConversationMemory? currentMemory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final growthContext = growthConfig == null
        ? null
        : CharacterGrowthEngine.buildWorldInfoContext(
            growthConfig!,
            currentMemory?.roleplay,
          );
    final unlockedEntries = <WorldInfoEntry>[];
    final lockedVisibleEntries =
        <({WorldInfoEntry entry, WorldInfoSkipReason reason})>[];
    var hiddenLockedCount = 0;

    for (final entry in worldInfo.entries) {
      final lockReason = WorldInfoService.checkUnlock(entry, growthContext);
      if (lockReason == null) {
        unlockedEntries.add(entry);
      } else if (entry.unlock?.hiddenUntilUnlocked == true) {
        hiddenLockedCount++;
      } else {
        lockedVisibleEntries.add((entry: entry, reason: lockReason));
      }
    }

    final hasGatedEntries = worldInfo.entries.any(
      (entry) => entry.unlock?.hasConditions == true,
    );

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        if (worldInfo.background.trim().isNotEmpty) ...[
          Text(
            l10n.worldInfoBackground,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTokens.labelSecondary(context),
            ),
          ),
          const SizedBox(height: 6),
          PresetSectionsView(
            sections: [PresetSection(text: worldInfo.background)],
            showLabels: false,
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.presetDetailWorldInfoStats(
                  worldInfo.entries.length,
                  worldInfo.scanDepth,
                  worldInfo.budgetTokens,
                ),
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppTokens.labelTertiary(context),
                ),
              ),
            ),
            if (hasGatedEntries)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTokens.accentSoft(context),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n.growthUnlockedProgress(
                    unlockedEntries.length,
                    worldInfo.entries.length,
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.accent(context),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        for (final entry in unlockedEntries) ...[
          WorldInfoEntryPreviewCard(entry: entry, compact: true),
          const SizedBox(height: 8),
        ],
        for (final locked in lockedVisibleEntries) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppTokens.fillSoft(context),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              border: Border.all(
                color: AppTokens.separator(context),
                width: 0.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.lock_fill,
                  size: 13,
                  color: AppTokens.labelTertiary(context),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    locked.entry.title.trim().isEmpty
                        ? locked.entry.id
                        : locked.entry.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTokens.labelSecondary(context),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  worldInfoSkipReasonLabel(locked.reason, l10n),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTokens.labelTertiary(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (hiddenLockedCount > 0)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTokens.fillSoft(context),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.lock_fill,
                  size: 13,
                  color: AppTokens.labelTertiary(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.growthHiddenLoreCount(hiddenLockedCount),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTokens.labelSecondary(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
