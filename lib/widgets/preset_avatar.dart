import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/tokens/swift_tokens.dart';
import '../models/prompt_preset.dart';
import '../utils/preset_icons.dart';

/// 预设头像：有可读的 avatar.png 时显示图片，否则回退到预设图标。
class PresetAvatar extends StatelessWidget {
  const PresetAvatar({
    super.key,
    required this.preset,
    this.stageId,
    this.size = 32,
    this.iconColor,
    this.backgroundColor,
    this.showBorder = false,
  });

  final PromptPreset preset;
  final String? stageId;
  final double size;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final stageKey = stageId?.trim();
    final stageUserPath = (stageKey != null && stageKey.isNotEmpty)
        ? preset.stageAvatarPaths[stageKey]?.trim()
        : null;
    final hasStageUserPath =
        stageUserPath != null && stageUserPath.isNotEmpty;
    final stageBuiltInFile =
        (!preset.isUserPreset && stageKey != null && stageKey.isNotEmpty)
        ? preset.growthConfig?.stageById(stageKey)?.avatarFile?.trim()
        : null;
    final stageAssetPath =
        (stageBuiltInFile != null && stageBuiltInFile.isNotEmpty)
        ? 'assets/prompt/$stageBuiltInFile'
        : null;

    final baseUserPath = preset.avatarPath?.trim();
    final hasBaseUserPath = baseUserPath != null && baseUserPath.isNotEmpty;
    final assetPath =
        stageAssetPath ??
        (!preset.isUserPreset && preset.hasAvatarFile
            ? 'assets/prompt/${preset.avatarFile}'
            : null);
    final hasImage = hasStageUserPath || hasBaseUserPath || assetPath != null;
    final cacheSize = (size * MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(32, 512);

    Widget buildAssetOrIcon(BuildContext ctx) {
      if (assetPath != null) {
        return Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: cacheSize,
          cacheHeight: cacheSize,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) =>
              _fallbackIcon(context, withBackground: true),
        );
      }
      return _fallbackIcon(ctx, withBackground: true);
    }

    Widget buildBaseFileOrFallback(BuildContext ctx) {
      if (hasBaseUserPath) {
        return Image.file(
          File(baseUserPath),
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: cacheSize,
          cacheHeight: cacheSize,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) =>
              buildAssetOrIcon(context),
        );
      }
      return buildAssetOrIcon(ctx);
    }

    Widget avatar;
    if (hasStageUserPath) {
      avatar = Image.file(
        File(stageUserPath),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: cacheSize,
        cacheHeight: cacheSize,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) =>
            buildBaseFileOrFallback(context),
      );
    } else if (hasBaseUserPath) {
      avatar = buildBaseFileOrFallback(context);
    } else if (assetPath != null) {
      avatar = buildAssetOrIcon(context);
    } else {
      avatar = _fallbackIcon(context);
    }

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Keep transparent PNGs transparent; the color is only a fallback.
        color: hasImage ? null : backgroundColor,
        border: showBorder
            ? Border.all(
                color: CupertinoColors.systemGrey.withValues(alpha: 0.15),
                width: 1,
              )
            : null,
      ),
      child: avatar,
    );
  }

  Widget _fallbackIcon(BuildContext context, {bool withBackground = false}) {
    final icon = Icon(
      presetIconForName(preset.icon),
      size: size * 0.56,
      color: iconColor ?? SwiftColors.accent(context),
    );
    if (withBackground && backgroundColor != null) {
      return Container(
        width: size,
        height: size,
        color: backgroundColor,
        alignment: Alignment.center,
        child: icon,
      );
    }
    return Center(child: icon);
  }
}
