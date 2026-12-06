import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';

/// 设置子页面的统一外壳。
///
/// 移动端采用磨砂半透明导航栏与分组底色；桌面嵌入模式渲染 52px 细分隔顶栏。
class SettingsPageScaffold extends StatelessWidget {
  final String title;
  final String? embeddedTitle;
  final String? previousPageTitle;
  final Widget? trailing;
  final bool embedded;
  final Widget child;

  const SettingsPageScaffold({
    super.key,
    required this.title,
    this.embeddedTitle,
    this.previousPageTitle,
    this.trailing,
    this.embedded = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final groupedBg = SwiftColors.groupedCanvas(context);

    if (!embedded) {
      return CupertinoPageScaffold(
        backgroundColor: groupedBg,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: SwiftColors.materialFill(
            context,
            SwiftMaterialTier.regular,
          ),
          previousPageTitle: previousPageTitle,
          middle: Text(title),
          trailing: trailing,
          border: Border(
            bottom: BorderSide(
              color: SwiftColors.hairline(context),
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(child: child),
      );
    }

    return ColoredBox(
      color: groupedBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: SwiftColors.canvas(context),
              border: Border(
                bottom: BorderSide(
                  color: SwiftColors.hairline(context),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    embeddedTitle ?? title,
                    style: SwiftTypography.headline(context).copyWith(
                      fontSize: 16.5,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
