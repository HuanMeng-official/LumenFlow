import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/swift_spring.dart';
import '../tokens/swift_tokens.dart';
import 'swift_material_surface.dart';

/// 移动端 TabBar 单项配置
class SwiftTabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const SwiftTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// iOS 27 Liquid Glass 悬浮毛玻璃底部标签栏（底层委托至 liquid_glass_widgets GlassTabBar.bottom）。
///
/// 具备苹果原生 iOS 27 完整物理与光学特性：
/// 1. 真实 Fragment Shader 边缘折射、定向镜面高光与悬浮玻璃胶囊；
/// 2. 选中项配备可拖拽、带果冻形变与放大透镜效果的物理指示器（IndicatorJelly + IndicatorLens）。
class SwiftTabBar extends StatelessWidget {
  final List<SwiftTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool enableBlur;

  const SwiftTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.enableBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final safeIndex = currentIndex.clamp(0, items.length - 1);

    return GlassTabBar.bottom(
      tabs: [
        for (final item in items)
          GlassTab(
            icon: Icon(item.icon),
            activeIcon: Icon(item.activeIcon),
            label: item.label,
          ),
      ],
      selectedIndex: safeIndex,
      onTabSelected: onTap,
      quality: enableBlur
          ? resolveSwiftGlassQuality(context)
          : GlassQuality.minimal,
      selectedIconColor: SwiftColors.accent(context),
      selectedLabelColor: SwiftColors.accent(context),
      unselectedIconColor: SwiftColors.labelSecondary(context),
      unselectedLabelColor: SwiftColors.labelSecondary(context),
      horizontalPadding: 18,
      verticalPadding: 10,
      barHeight: 62,
      barBorderRadius: GlassDefaults.capsuleRadius,
    );
  }
}

/// 滚动边缘感知的磨砂顶栏（对齐 SwiftUI .scrollEdgeEffect）。
///
/// 当 scrolledUnder == false 时，背景克制通透且隐藏底部分割线；
/// 当列表内容滚入顶栏下方（scrolledUnder == true）时，平滑浮现磨砂材质与 0.5px 发丝线。
class SwiftNavigationBar extends StatelessWidget {
  final Widget? leading;
  final Widget? title;
  final Widget? trailing;
  final bool scrolledUnder;
  final bool enableBlur;
  final double height;
  final EdgeInsetsGeometry padding;

  const SwiftNavigationBar({
    super.key,
    this.leading,
    this.title,
    this.trailing,
    this.scrolledUnder = true,
    this.enableBlur = true,
    this.height = 50,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final reduceTransparency =
        GlassAccessibilityData.of(context).reduceTransparency;
    final effectiveBlur = enableBlur && !reduceTransparency;
    final sigma = SwiftColors.materialBlurSigma(
      context,
      SwiftMaterialTier.regular,
    );
    final bg = scrolledUnder
        ? (effectiveBlur
            ? SwiftColors.materialFill(context, SwiftMaterialTier.regular)
            : SwiftColors.sidebarOpaque(context))
        : CupertinoColors.transparent;

    Widget bar = AnimatedContainer(
      duration: SwiftMotion.reduced(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(top: topInset),
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          bottom: BorderSide(
            color: scrolledUnder
                ? SwiftColors.hairline(context)
                : CupertinoColors.transparent,
            width: 0.5,
          ),
        ),
      ),
      child: SizedBox(
        height: height,
        child: Padding(
          padding: padding,
          child: NavigationToolbar(
            leading: leading,
            middle: title,
            trailing: trailing,
            middleSpacing: 12,
          ),
        ),
      ),
    );

    if (effectiveBlur && scrolledUnder) {
      bar = ClipRect(
        child: BackdropFilter(
          filter: buildSwiftGlassFilter(
            sigma,
            isDark: SwiftColors.isDark(context),
          ),
          child: bar,
        ),
      );
    }

    return bar;
  }
}
