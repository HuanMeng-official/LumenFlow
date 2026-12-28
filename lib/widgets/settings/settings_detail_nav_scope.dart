import 'package:cupertino_ui/cupertino_ui.dart';

typedef SettingsSubPagePusher = Future<T?> Function<T>(
  Widget page, {
  String? parentTitle,
});

typedef SettingsSubPagePopper = void Function<T>([T? result]);

/// 桌面端双栏设置右侧详情面板的页内返回栈作用域（支持 Breadcrumb 与返回值回传）。
///
/// 用于将「网页搜索设置」「图像生成」「Skill 详情」「全局记忆」「关于」「致谢」等二级子页
/// 压入右侧详情栈内，彻底消除模态窗之上再叠一层模态窗的问题，并保持父级设置页存活以接收保存结果。
class SettingsDetailNavScope extends InheritedWidget {
  const SettingsDetailNavScope({
    super.key,
    required this.pushSubPage,
    required this.popSubPage,
    required this.canPopSubPage,
    this.parentBreadcrumbTitle,
    required super.child,
  });

  final SettingsSubPagePusher pushSubPage;
  final SettingsSubPagePopper popSubPage;
  final bool canPopSubPage;
  final String? parentBreadcrumbTitle;

  static SettingsDetailNavScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SettingsDetailNavScope>();
  }

  @override
  bool updateShouldNotify(covariant SettingsDetailNavScope oldWidget) {
    return canPopSubPage != oldWidget.canPopSubPage ||
        parentBreadcrumbTitle != oldWidget.parentBreadcrumbTitle;
  }
}
