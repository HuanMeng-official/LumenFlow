import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/swift_haptics.dart';
import '../motion/swift_spring.dart';
import '../tokens/swift_tokens.dart';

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

/// 原生 SwiftUI 风格磨砂底部标签栏。
///
/// 相比静态不透明的 `CupertinoTabBar`：
/// - 半透明实时磨砂材质 + 顶部 `0.5px` 镜面发丝边；
/// - 选中 Tab 时图标触发 `SwiftSpring.bouncy` 弹性轻弹并伴随 `selectionClick` 触觉反馈。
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
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isDark = SwiftColors.isDark(context);
    final bg = enableBlur
        ? SwiftColors.materialFill(context, SwiftMaterialTier.regular)
        : SwiftColors.sidebarOpaque(context);
    final sigma = SwiftColors.materialBlurSigma(
      context,
      SwiftMaterialTier.regular,
    );

    Widget bar = Container(
      padding: EdgeInsets.only(bottom: bottomPadding),
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
            color: isDark
                ? SwiftColors.specularRim(context)
                : SwiftColors.hairline(context),
            width: 0.5,
          ),
        ),
      ),
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++)
              Expanded(
                child: _SwiftTabBarButton(
                  item: items[i],
                  active: i == currentIndex,
                  onTap: () {
                    SwiftHaptics.selection();
                    onTap(i);
                  },
                ),
              ),
          ],
        ),
      ),
    );

    if (enableBlur) {
      bar = ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: bar,
        ),
      );
    }

    return bar;
  }
}

class _SwiftTabBarButton extends StatefulWidget {
  final SwiftTabItem item;
  final bool active;
  final VoidCallback onTap;

  const _SwiftTabBarButton({
    required this.item,
    required this.active,
    required this.onTap,
  });

  @override
  State<_SwiftTabBarButton> createState() => _SwiftTabBarButtonState();
}

class _SwiftTabBarButtonState extends State<_SwiftTabBarButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController.unbounded(
      vsync: this,
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant _SwiftTabBarButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active) {
      _playBounce();
    }
  }

  void _playBounce() {
    if (SwiftMotion.reduced(context)) return;
    _bounceController.value = 0.84;
    _bounceController.animateSpringTo(
      1.0,
      spring: SwiftSpring.bouncy,
      velocity: 3.2,
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.active
        ? SwiftColors.accent(context)
        : SwiftColors.labelSecondary(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (widget.active) {
          _playBounce();
        }
        widget.onTap();
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _bounceController,
            builder: (context, child) {
              return Transform.scale(
                scale: _bounceController.value.clamp(0.75, 1.25),
                child: child,
              );
            },
            child: Icon(
              widget.active ? widget.item.activeIcon : widget.item.icon,
              size: 23,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 140),
            style: SwiftTypography.caption(
              context,
              color: color,
              tabularFigures: false,
            ).copyWith(
              fontSize: 10.5,
              fontWeight: widget.active ? FontWeight.w600 : FontWeight.w500,
            ),
            child: Text(
              widget.item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// 滚动边缘感知的磨砂顶栏（对齐 SwiftUI `.scrollEdgeEffect`）。
///
/// 当 `scrolledUnder == false` 时，背景克制通透且隐藏底部分割线；
/// 当列表内容滚入顶栏下方（`scrolledUnder == true`）时，平滑浮现磨砂材质与 `0.5px` 发丝线。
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
    final sigma = SwiftColors.materialBlurSigma(
      context,
      SwiftMaterialTier.regular,
    );
    final bg = scrolledUnder
        ? (enableBlur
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

    if (enableBlur && scrolledUnder) {
      bar = ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: bar,
        ),
      );
    }

    return bar;
  }
}
