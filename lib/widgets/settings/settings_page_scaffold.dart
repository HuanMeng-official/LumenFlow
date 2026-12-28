import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import 'settings_detail_nav_scope.dart';

/// 设置子页面的统一外壳。
///
/// 移动端采用磨砂半透明导航栏与分组底色；桌面嵌入模式渲染 52px 细分隔顶栏。
class SettingsPageScaffold extends StatelessWidget {
  final String title;
  final String? embeddedTitle;
  final String? previousPageTitle;
  final Widget? trailing;
  final bool? wrapTrailingInGlass;
  final bool embedded;
  final Widget child;

  const SettingsPageScaffold({
    super.key,
    required this.title,
    this.embeddedTitle,
    this.previousPageTitle,
    this.trailing,
    this.wrapTrailingInGlass,
    this.embedded = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final groupedBg = AppColors.groupedCanvas(context);

    if (!embedded) {
      return CupertinoPageScaffold(
        backgroundColor: groupedBg,
        navigationBar: buildAppNavigationBar(
          context,
          middle: Text(title),
          trailing: trailing,
          wrapTrailingInGlass: wrapTrailingInGlass,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: DecoratedBox(
            decoration: AppColors.atmosphericDecoration(context),
            child: child,
          ),
        ),
      );
    }

    final inModal = ModalRoute.of(context) is PopupRoute;
    final inGlass = AppGlassScope.of(context);
    final detailNav = SettingsDetailNavScope.maybeOf(context);
    final showSubPageBack = detailNav?.canPopSubPage ?? false;
    final parentTitle = detailNav?.parentBreadcrumbTitle?.trim() ?? '';
    final headerHeight = inGlass ? 54.0 : 52.0;
    final mediaQuery = MediaQuery.of(context);
    final embeddedMediaQuery = mediaQuery.copyWith(
      padding: mediaQuery.padding.copyWith(top: headerHeight),
    );

    final headerBar = Container(
      height: headerHeight,
      padding: EdgeInsets.fromLTRB(
        showSubPageBack ? 10 : 20,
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
            color: AppColors.hairline(context),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          if (showSubPageBack) ...[
            AppPressable(
              onPressed: () => detailNav!.popSubPage<void>(),
              radius: AppRadius.pill,
              pressedScale: 0.96,
              enableHaptic: true,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.back,
                    size: 16.5,
                    color: AppColors.accent(context),
                  ),
                  if (parentTitle.isNotEmpty) ...[
                    const SizedBox(width: 2),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(
                        parentTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subheadline(
                          context,
                          color: AppColors.accent(context),
                          weight: FontWeight.w500,
                        ).copyWith(fontSize: 14.5),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (parentTitle.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  CupertinoIcons.chevron_right,
                  size: 12,
                  color: AppColors.labelTertiary(context),
                ),
              ),
            ] else
              const SizedBox(width: 4),
          ],
          Expanded(
            child: Text(
              embeddedTitle ?? title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title2(context).copyWith(
                fontSize: inModal ? 17.5 : 16.5,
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
          Expanded(child: child),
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
              child: child,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AppSurface(
              tier: AppSurfaceTier.regular,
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
