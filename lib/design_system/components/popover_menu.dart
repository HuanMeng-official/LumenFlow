import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/haptics.dart';
import '../tokens/tokens.dart';
import 'surface.dart';

export 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassMenuAlignment, GlassMenuController;

/// SwiftUI Popover 菜单项定义。
class AppPopoverItem {
  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final bool isDestructive;
  final bool isDividerBefore;
  final VoidCallback onTap;

  const AppPopoverItem({
    required this.label,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.selected = false,
    this.isDestructive = false,
    this.isDividerBefore = false,
  });
}

/// 瞬态液态菜单/弹出层质量解析：
/// 全平台统一使用轻盈流畅的 [GlassQuality.standard]（保留弹性形变展开与收起动效，
/// 避免触发多通道 3D SDF 着色器预热开销；开启系统减弱透明度时降为 minimal）。
GlassQuality resolveAppMenuMorphQuality(BuildContext context) {
  if (GlassAccessibilityData.of(context).reduceTransparency) {
    return GlassQuality.minimal;
  }
  return GlassQuality.standard;
}

/// 将 [AppPopoverItem] 列表转换为原生 [GlassMenuItem] / [GlassMenuDivider]。
List<Widget> _buildAppGlassMenuItems(
  BuildContext context,
  List<AppPopoverItem> items,
) {
  final accent = AppColors.accent(context);
  final labelColor = AppColors.label(context);
  final secondaryColor = AppColors.labelSecondary(context);

  final menuWidgets = <Widget>[];
  for (final item in items) {
    if (item.isDividerBefore) {
      menuWidgets.add(const GlassMenuDivider(height: 9));
    }
    final fg = item.isDestructive
        ? AppColors.red(context)
        : (item.selected ? accent : labelColor);
    menuWidgets.add(
      GlassMenuItem(
        title: item.label,
        subtitle: item.subtitle,
        icon: item.icon != null
            ? Icon(item.icon, size: 17, color: fg)
            : null,
        iconColor: fg,
        iconSize: 17,
        isDestructive: item.isDestructive,
        isSelected: item.selected,
        height: (item.subtitle != null && item.subtitle!.isNotEmpty)
            ? 48.0
            : 40.0,
        titleStyle: AppTypography.subheadline(
          context,
          color: fg,
          weight: item.selected ? FontWeight.w600 : FontWeight.w500,
        ),
        subtitleStyle: AppTypography.caption(
          context,
          color: secondaryColor,
        ),
        trailing: item.selected
            ? Icon(CupertinoIcons.checkmark, size: 14.5, color: accent)
            : null,
        onTap: () {
          AppHaptics.selection();
          item.onTap();
        },
      ),
    );
  }
  return menuWidgets;
}

/// 声明式原生 macOS / iOS 26 液态玻璃双水滴 Metaball 剥离菜单触发器。
///
/// 直接包裹真实触发按钮（如「角色扮演」胶囊、顶栏与侧栏 `···` 按钮），相比命令式弹窗
/// 额外提供完整的原生触发器协同物理动效：
/// 1. 打开首帧自动隐藏原按钮，由 Blob A 真实胶囊收缩成水滴并通过 SDF Metaball 液桥
///    剥离出菜单本体（零重影）；
/// 2. 关闭时菜单回缩成水滴与 Blob A 二次融合，再无缝交接回原按钮并附带物理反冲与水平回弹。
class AppGlassMenu extends StatelessWidget {
  final List<AppPopoverItem> items;
  final Widget Function(BuildContext context, VoidCallback toggleMenu)
      triggerBuilder;
  final double width;
  final GlassMenuAlignment alignment;
  final bool useRootOverlay;
  final GlassMenuController? controller;

  const AppGlassMenu({
    super.key,
    required this.items,
    required this.triggerBuilder,
    this.width = 240,
    this.alignment = GlassMenuAlignment.none,
    this.useRootOverlay = true,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final reduceTransparency =
        GlassAccessibilityData.of(context).reduceTransparency;
    final quality = resolveAppMenuMorphQuality(context);
    final menuSettings = buildAppSurfaceGlassSettings(
      isDark: isDark,
      tier: AppSurfaceTier.elevated,
      quality: quality,
      showShadow: true,
    );

    return GlassMenu(
      controller: controller,
      settings: menuSettings,
      quality: quality,
      morphSpeed: MorphSpeed.normal,
      menuWidth: width,
      menuBorderRadius: 28.0,
      itemBorderRadius: 20.0,
      menuAlignment: alignment,
      menuPadding: const EdgeInsets.all(12),
      autoAdjustToScreen: true,
      useRootOverlay: useRootOverlay,
      opaqueColor:
          reduceTransparency ? AppColors.elevatedOpaque(context) : null,
      selectionColor: isDark
          ? const Color(0x28FFFFFF)
          : const Color(0x16000000),
      items: _buildAppGlassMenuItems(context, items),
      triggerBuilder: triggerBuilder,
    );
  }
}

/// 原生 macOS / iOS 26 液态玻璃双水滴 Metaball 剥离菜单（命令式入口，底层委托至 [GlassMenu]）。
///
/// 1. 触发时由 [GlassMenu] 在锚点胶囊真实位置拉出 SDF Metaball 液态水桥并剥离展开，
///    关闭时水滴原路回融进锚点并带物理反冲；
/// 2. 自带 iOS 27 滑动高亮胶囊、触碰镜面光晕、果冻拉扯与 Esc 快捷关闭；
/// 3. 通过独立 [OverlayEntry] 承载，点击菜单项弹出新弹窗时绝不发生路由栈冲突。
Future<void> showAppPopoverMenu({
  required BuildContext anchorContext,
  required List<AppPopoverItem> items,
  double width = 240,
  bool alignRight = false,
  bool preferAbove = false,
}) async {
  final renderBox = anchorContext.findRenderObject() as RenderBox?;
  final overlay = Overlay.maybeOf(anchorContext);
  final overlayBox = overlay?.context.findRenderObject() as RenderBox?;
  if (renderBox == null || overlay == null || overlayBox == null) return;

  final offset = renderBox.localToGlobal(Offset.zero, ancestor: overlayBox);
  final anchorSize = renderBox.size;
  final screenSize = overlayBox.size;

  final spaceBelow = screenSize.height - (offset.dy + anchorSize.height + 12);
  final openAbove = preferAbove || (spaceBelow < 200 && offset.dy > spaceBelow);

  final GlassMenuAlignment alignment;
  if (openAbove) {
    alignment = alignRight
        ? GlassMenuAlignment.bottomRight
        : GlassMenuAlignment.bottomLeft;
  } else {
    alignment = alignRight
        ? GlassMenuAlignment.topRight
        : GlassMenuAlignment.topLeft;
  }

  final completer = Completer<void>();
  late final OverlayEntry entry;
  var removed = false;

  void removeEntry() {
    if (removed) return;
    removed = true;
    entry.remove();
    if (!completer.isCompleted) {
      completer.complete();
    }
  }

  entry = OverlayEntry(
    builder: (overlayContext) => _AppGlassMenuHost(
      anchorRect: offset & anchorSize,
      width: width,
      alignment: alignment,
      items: items,
      onFinished: removeEntry,
    ),
  );

  overlay.insert(entry);
  return completer.future;
}

class _AppGlassMenuHost extends StatefulWidget {
  final Rect anchorRect;
  final double width;
  final GlassMenuAlignment alignment;
  final List<AppPopoverItem> items;
  final VoidCallback onFinished;

  const _AppGlassMenuHost({
    required this.anchorRect,
    required this.width,
    required this.alignment,
    required this.items,
    required this.onFinished,
  });

  @override
  State<_AppGlassMenuHost> createState() => _AppGlassMenuHostState();
}

class _AppGlassMenuHostState extends State<_AppGlassMenuHost>
    with SingleTickerProviderStateMixin {
  final GlassMenuController _controller = GlassMenuController();
  late final Ticker _closeWatcher;
  bool _closing = false;
  bool _finished = false;
  Duration _closeElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _closeWatcher = createTicker(_onCloseTick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _finished) return;
      _controller.open();
    });
  }

  void _onCloseTick(Duration elapsed) {
    if (_finished) return;
    _closeElapsed = elapsed;
    if (!_controller.isOpen || _closeElapsed >= const Duration(milliseconds: 900)) {
      _finish();
    }
  }

  void _handleMenuClosing() {
    if (_closing || _finished) return;
    _closing = true;
    if (!_controller.isOpen) {
      _finish();
      return;
    }
    if (!_closeWatcher.isActive) {
      _closeWatcher.start();
    }
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    if (_closeWatcher.isActive) {
      _closeWatcher.stop();
    }
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => widget.onFinished());
    } else {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _closeWatcher.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final reduceTransparency =
        GlassAccessibilityData.of(context).reduceTransparency;
    final quality = resolveAppMenuMorphQuality(context);
    final menuSettings = buildAppSurfaceGlassSettings(
      isDark: isDark,
      tier: AppSurfaceTier.elevated,
      quality: quality,
      showShadow: true,
    );
    final menuWidgets = _buildAppGlassMenuItems(context, widget.items);

    final anchorWidth = widget.anchorRect.width.clamp(32.0, widget.width);
    final anchorHeight = widget.anchorRect.height.clamp(32.0, 56.0);
    final double anchorLeft;
    if (widget.anchorRect.width > widget.width) {
      if (widget.alignment == GlassMenuAlignment.topRight ||
          widget.alignment == GlassMenuAlignment.bottomRight ||
          widget.alignment == GlassMenuAlignment.centerRight) {
        anchorLeft = widget.anchorRect.right - anchorWidth;
      } else if (widget.alignment == GlassMenuAlignment.topLeft ||
          widget.alignment == GlassMenuAlignment.bottomLeft ||
          widget.alignment == GlassMenuAlignment.centerLeft) {
        anchorLeft = widget.anchorRect.left;
      } else {
        anchorLeft = widget.anchorRect.center.dx - anchorWidth * 0.5;
      }
    } else {
      anchorLeft = widget.anchorRect.center.dx - anchorWidth * 0.5;
    }
    final anchorTop =
        widget.anchorRect.center.dy - anchorHeight * 0.5;

    return Stack(
      children: [
        Positioned(
          left: anchorLeft,
          top: anchorTop,
          width: anchorWidth,
          height: anchorHeight,
          child: GlassMenu(
            controller: _controller,
            settings: menuSettings,
            quality: quality,
            morphSpeed: MorphSpeed.normal,
            menuWidth: widget.width,
            menuBorderRadius: 28.0,
            itemBorderRadius: 20.0,
            menuAlignment: widget.alignment,
            menuPadding: const EdgeInsets.all(12),
            autoAdjustToScreen: true,
            opaqueColor:
                reduceTransparency ? AppColors.elevatedOpaque(context) : null,
            selectionColor: isDark
                ? const Color(0x28FFFFFF)
                : const Color(0x16000000),
            onClose: _handleMenuClosing,
            items: menuWidgets,
            trigger: SizedBox(
              width: anchorWidth,
              height: anchorHeight,
            ),
          ),
        ),
      ],
    );
  }
}
