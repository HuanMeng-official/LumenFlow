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
        child: DecoratedBox(
          decoration: SwiftColors.atmosphericDecoration(context),
          child: child,
        ),
      );
    }

    final inModal = ModalRoute.of(context) is PopupRoute;
    final inGlass = SwiftGlassScope.of(context);
    final headerHeight = inGlass ? 54.0 : 52.0;
    final mediaQuery = MediaQuery.of(context);
    final embeddedMediaQuery = mediaQuery.copyWith(
      padding: mediaQuery.padding.copyWith(top: headerHeight),
    );

    final headerBar = Container(
      height: headerHeight,
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        inModal ? 58 : 20,
        0,
      ),
      decoration: BoxDecoration(
        color: inGlass
            ? CupertinoColors.transparent
            : groupedBg.withValues(alpha: 0.86),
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
              style: SwiftTypography.title2(context).copyWith(
                fontSize: inModal ? 18 : 16.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );

    if (inGlass) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headerBar,
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: child,
              ),
            ),
          ),
        ],
      );
    }

    return ColoredBox(
      color: groupedBg,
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
              colorOverride: groupedBg.withValues(alpha: 0.78),
              child: headerBar,
            ),
          ),
        ],
      ),
    );
  }
}
