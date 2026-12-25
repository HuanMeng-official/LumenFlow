import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';

/// 设置分组容器组件（SwiftUI InsetGrouped 风格：连续曲率超椭圆卡片 + 0.5px 内分割线）。
class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final String? footer;

  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
    this.padding,
    this.margin,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final horizontalMargin =
        margin ?? const EdgeInsets.symmetric(horizontal: 16);
    final isDark = SwiftColors.isDark(context);
    final inGlass = SwiftGlassScope.of(context);
    final cardColor =
        inGlass ? SwiftGlassScope.cardFill(context) : SwiftColors.surface(context);
    final cardBorderColor = inGlass
        ? SwiftGlassScope.cardBorder(context)
        : (isDark
            ? SwiftColors.specularRim(context)
            : SwiftColors.hairline(context));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 18, 20, 6),
                child: Text(
                  title,
                  style: SwiftTypography.footnote(
                    context,
                    color: SwiftColors.labelSecondary(context),
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
              )
            else
              const SizedBox(height: 16),
            Padding(
              padding: horizontalMargin,
              child: RepaintBoundary(
                child: DecoratedBox(
                  decoration: SwiftShape.decoration(
                    radius: SwiftRadius.md,
                    color: cardColor,
                    side: BorderSide(
                      color: cardBorderColor,
                      width: 0.5,
                    ),
                    shadows: [
                      if (!isDark && !inGlass)
                        BoxShadow(
                          color: const Color(0xFF000000).withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                  child: SwiftSquircleClip(
                    radius: SwiftRadius.md,
                    child: Padding(
                      padding: padding ?? EdgeInsets.zero,
                      child: Column(
                        children: _addDividers(context, children),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (footer != null && footer!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 6, 20, 2),
                child: Text(
                  footer!,
                  style: SwiftTypography.footnote(
                    context,
                    color: SwiftColors.labelSecondary(context),
                  ).copyWith(fontSize: 12, height: 1.4),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _addDividers(BuildContext context, List<Widget> children) {
    final List<Widget> dividedChildren = [];
    for (int i = 0; i < children.length; i++) {
      dividedChildren.add(children[i]);
      if (i < children.length - 1) {
        dividedChildren.add(
          Container(
            margin: const EdgeInsets.only(left: 16),
            height: 0.5,
            color: SwiftColors.hairline(context),
          ),
        );
      }
    }
    return dividedChildren;
  }
}
