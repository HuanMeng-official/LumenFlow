import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/active_platform_config.dart';
import '../models/ai_platform.dart';
import '../utils/platform_utils.dart';
import 'desktop/desktop_popover.dart';

/// 会话级模型选择结果。
class ConversationModelSelection {
  const ConversationModelSelection._({
    required this.followGlobal,
    this.platformId = '',
    this.model = '',
  });

  const ConversationModelSelection.bound({
    required String platformId,
    required String model,
  }) : this._(followGlobal: false, platformId: platformId, model: model);

  const ConversationModelSelection.followGlobal() : this._(followGlobal: true);

  final bool followGlobal;
  final String platformId;
  final String model;
}

/// 展示会话级平台/模型选择器。
///
/// 1. 只有一个可用平台时，桌面端用就地 Popover，移动端用底部 ActionSheet，保持最简；
/// 2. 有多个已配置平台时，展示带平台切换胶囊条的紧凑面板，支持跨平台为当前会话绑定模型；
/// 3. 若当前会话已有独立绑定，提供「跟随全局默认」一键重置项。
Future<ConversationModelSelection?> showConversationModelPicker({
  required BuildContext context,
  BuildContext? anchorContext,
  required List<AIPlatform> platforms,
  required ActivePlatformConfig effectiveConfig,
  required ActivePlatformConfig globalDefaultConfig,
  required bool hasExplicitBinding,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final wide = useWideLayout(MediaQuery.sizeOf(context));

  if (platforms.length <= 1) {
    final platform = platforms.isNotEmpty
        ? platforms.first
        : effectiveConfig.platform;
    final models = _modelsForPlatform(platform, effectiveConfig);

    if (anchorContext != null && anchorContext.mounted && wide) {
      ConversationModelSelection? result;
      await showDesktopPopoverMenu(
        anchorContext: anchorContext,
        width: 280,
        items: [
          for (final model in models)
            DesktopPopoverItem(
              label: model,
              subtitle: platform.name,
              icon: CupertinoIcons.cube_box,
              selected:
                  platform.id == effectiveConfig.platform.id &&
                  model == effectiveConfig.model,
              onTap: () {
                result = ConversationModelSelection.bound(
                  platformId: platform.id,
                  model: model,
                );
              },
            ),
          if (hasExplicitBinding)
            DesktopPopoverItem(
              label: l10n.conversationModelFollowGlobal(
                globalDefaultConfig.platform.name,
                globalDefaultConfig.model,
              ),
              icon: CupertinoIcons.arrow_uturn_left,
              isDividerBefore: true,
              onTap: () {
                result = const ConversationModelSelection.followGlobal();
              },
            ),
        ],
      );
      return result;
    }

    return showSwiftActionSheet<ConversationModelSelection>(
      context: context,
      title: l10n.conversationModelSelectorTitle,
      message: '${platform.name} · ${l10n.conversationModelBindingHint}',
      actions: [
        for (final model in models)
          SwiftActionSheetAction(
            isDefault:
                platform.id == effectiveConfig.platform.id &&
                model == effectiveConfig.model,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(CupertinoIcons.cube_box, size: 19),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    model,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (platform.id == effectiveConfig.platform.id &&
                    model == effectiveConfig.model) ...[
                  const SizedBox(width: 8),
                  Icon(
                    CupertinoIcons.checkmark_alt,
                    color: SwiftColors.accent(context),
                    size: 19,
                  ),
                ],
              ],
            ),
            onPressed: () {
              Navigator.pop(
                context,
                ConversationModelSelection.bound(
                  platformId: platform.id,
                  model: model,
                ),
              );
            },
          ),
        if (hasExplicitBinding)
          SwiftActionSheetAction(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.arrow_uturn_left,
                  size: 18,
                  color: SwiftColors.labelSecondary(context),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l10n.conversationModelFollowGlobal(
                      globalDefaultConfig.platform.name,
                      globalDefaultConfig.model,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            onPressed: () {
              Navigator.pop(
                context,
                const ConversationModelSelection.followGlobal(),
              );
            },
          ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  Widget buildPickerBody(BuildContext sheetContext) =>
      _MultiPlatformModelPickerBody(
        platforms: platforms,
        effectiveConfig: effectiveConfig,
        globalDefaultConfig: globalDefaultConfig,
        hasExplicitBinding: hasExplicitBinding,
        showTitleHeader: !wide,
        onSelected: (selection) => Navigator.of(sheetContext).pop(selection),
      );

  if (wide) {
    return showSwiftModalWindow<ConversationModelSelection>(
      context: context,
      title: l10n.conversationModelSelectorTitle,
      maxWidth: 460,
      maxHeight: 540,
      builder: buildPickerBody,
    );
  }

  return showSwiftSheet<ConversationModelSelection>(
    context: context,
    detents: const [SwiftSheetDetent.medium, SwiftSheetDetent.large],
    builder: buildPickerBody,
  );
}

List<String> _modelsForPlatform(
  AIPlatform platform,
  ActivePlatformConfig effectiveConfig,
) {
  final models = List<String>.from(platform.availableModels);
  if (platform.id == effectiveConfig.platform.id &&
      effectiveConfig.model.isNotEmpty &&
      !models.contains(effectiveConfig.model)) {
    models.insert(0, effectiveConfig.model);
  } else if (models.isEmpty && platform.defaultModel.isNotEmpty) {
    models.add(platform.defaultModel);
  }
  return models;
}

class _MultiPlatformModelPickerBody extends StatefulWidget {
  const _MultiPlatformModelPickerBody({
    required this.platforms,
    required this.effectiveConfig,
    required this.globalDefaultConfig,
    required this.hasExplicitBinding,
    required this.showTitleHeader,
    required this.onSelected,
  });

  final List<AIPlatform> platforms;
  final ActivePlatformConfig effectiveConfig;
  final ActivePlatformConfig globalDefaultConfig;
  final bool hasExplicitBinding;
  final bool showTitleHeader;
  final ValueChanged<ConversationModelSelection> onSelected;

  @override
  State<_MultiPlatformModelPickerBody> createState() =>
      _MultiPlatformModelPickerBodyState();
}

class _MultiPlatformModelPickerBodyState
    extends State<_MultiPlatformModelPickerBody> {
  late String _selectedPlatformId;

  @override
  void initState() {
    super.initState();
    final effectiveId = widget.effectiveConfig.platform.id;
    final hasEffective = widget.platforms.any((p) => p.id == effectiveId);
    _selectedPlatformId = hasEffective
        ? effectiveId
        : widget.platforms.first.id;
  }

  AIPlatform get _activePlatform => widget.platforms.firstWhere(
    (p) => p.id == _selectedPlatformId,
    orElse: () => widget.platforms.first,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final platform = _activePlatform;
    final models = _modelsForPlatform(platform, widget.effectiveConfig);
    final isDark = SwiftColors.isDark(context);
    final accent = SwiftColors.accent(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            widget.showTitleHeader ? 4 : 12,
            18,
            10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.showTitleHeader) ...[
                Text(
                  l10n.conversationModelSelectorTitle,
                  style: SwiftTypography.headline(context),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                l10n.conversationModelBindingHint,
                style: SwiftTypography.footnote(
                  context,
                  color: SwiftColors.labelSecondary(context),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: widget.platforms.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = widget.platforms[index];
              final isSelectedTab = item.id == platform.id;
              final isEffectivePlatform =
                  item.id == widget.effectiveConfig.platform.id;
              final bg = isSelectedTab
                  ? accent
                  : (isDark
                        ? const Color(0xFFFFFFFF).withValues(alpha: 0.09)
                        : const Color(0xFF000000).withValues(alpha: 0.055));
              final fg = isSelectedTab
                  ? CupertinoColors.white
                  : SwiftColors.label(context);

              return SwiftPressable(
                key: ValueKey('model_picker_platform_${item.id}'),
                onPressed: () {
                  if (_selectedPlatformId != item.id) {
                    setState(() => _selectedPlatformId = item.id);
                  }
                },
                radius: SwiftRadius.pill,
                pressedScale: 0.96,
                backgroundColor: bg,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.name,
                      style: SwiftTypography.footnote(
                        context,
                        color: fg,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (isEffectivePlatform && !isSelectedTab) ...[
                      const SizedBox(width: 5),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Container(height: 0.5, color: SwiftColors.hairline(context)),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            itemCount: models.length,
            separatorBuilder: (_, _) => const SizedBox(height: 2),
            itemBuilder: (context, index) {
              final model = models[index];
              final isSelected =
                  platform.id == widget.effectiveConfig.platform.id &&
                  model == widget.effectiveConfig.model;
              return SwiftListRow(
                key: ValueKey('model_picker_item_${platform.id}_$model'),
                radius: SwiftRadius.md,
                selected: isSelected,
                leading: Icon(
                  CupertinoIcons.cube_box,
                  size: 18,
                  color: isSelected
                      ? accent
                      : SwiftColors.labelSecondary(context),
                ),
                title: Text(
                  model,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwiftTypography.body(
                    context,
                    color: isSelected ? accent : SwiftColors.label(context),
                  ).copyWith(
                    fontSize: 14.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                trailing: isSelected
                    ? Icon(
                        CupertinoIcons.checkmark_alt,
                        size: 18,
                        color: accent,
                      )
                    : null,
                onPressed: () => widget.onSelected(
                  ConversationModelSelection.bound(
                    platformId: platform.id,
                    model: model,
                  ),
                ),
              );
            },
          ),
        ),
        if (widget.hasExplicitBinding) ...[
          Container(height: 0.5, color: SwiftColors.hairline(context)),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: SwiftListRow(
                key: const ValueKey('model_picker_follow_global'),
                radius: SwiftRadius.md,
                leading: Icon(
                  CupertinoIcons.arrow_uturn_left,
                  size: 17,
                  color: SwiftColors.labelSecondary(context),
                ),
                title: Text(
                  l10n.conversationModelFollowGlobal(
                    widget.globalDefaultConfig.platform.name,
                    widget.globalDefaultConfig.model,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwiftTypography.footnote(
                    context,
                    color: SwiftColors.labelSecondary(context),
                  ).copyWith(fontSize: 13.5, fontWeight: FontWeight.w500),
                ),
                onPressed: () => widget.onSelected(
                  const ConversationModelSelection.followGlobal(),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
