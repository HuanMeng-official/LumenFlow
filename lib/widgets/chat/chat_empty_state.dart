import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/prompt_preset.dart';
import '../../utils/app_theme.dart';

/// 聊天空状态占位组件：未选角色时展示引导语，启用角色卡时展示角色名与简介。
class ChatEmptyState extends StatelessWidget {
  const ChatEmptyState({
    super.key,
    this.activePreset,
  });

  final PromptPreset? activePreset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cjkFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );
    final preset = activePreset;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              preset != null
                  ? CupertinoIcons.person_crop_circle
                  : CupertinoIcons.chat_bubble_2,
              size: 46,
              color: AppTokens.labelTertiary(context),
            ),
            const SizedBox(height: 14),
            Text(
              preset != null ? preset.name : l10n.startChatting,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                fontFamilyFallback: cjkFallback,
                color: AppTokens.labelSecondary(context),
              ),
            ),
            if (preset != null && preset.description.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Text(
                  preset.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontFamilyFallback: cjkFallback,
                    color: AppTokens.labelTertiary(context),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 打字指示器组件，显示 AI 正在输入的状态。
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTokens.chatMaxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SwiftMaterialSurface(
                tier: SwiftMaterialTier.thin,
                radius: SwiftRadius.pill,
                showBorder: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: const SwiftLoadingIndicator(size: 16, strokeWidth: 2.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
