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
        navigationBar: buildSwiftNavigationBar(
          context,
          middle: Text(title),
          trailing: trailing,
        ),
        child: child,
      );
    }

    final inModal = ModalRoute.of(context) is PopupRoute;
    final mediaQuery = MediaQuery.of(context);
    final embeddedMediaQuery = mediaQuery.copyWith(
      padding: mediaQuery.padding.copyWith(top: 52),
    );

    return ColoredBox(
      color: inModal ? CupertinoColors.transparent : groupedBg,
      child: Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              data: embeddedMediaQuery,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: child,
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SwiftMaterialSurface(
              tier: SwiftMaterialTier.regular,
              radius: 0,
              showBorder: false,
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 20),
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
            ),
          ),
        ],
      ),
    );
  }
}
