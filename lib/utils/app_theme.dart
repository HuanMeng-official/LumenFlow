import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../design_system/tokens/swift_tokens.dart';

/// 预设应用主题色（同时针对浅色/深色画布与白色前景对比度调校）。
enum AppAccentColor {
  blue(
    id: 'blue',
    lightColor: Color(0xFF007AFF),
    darkColor: Color(0xFF0A84FF),
  ),
  indigo(
    id: 'indigo',
    lightColor: Color(0xFF5856D6),
    darkColor: Color(0xFF6E6CF0),
  ),
  purple(
    id: 'purple',
    lightColor: Color(0xFF9A42C8),
    darkColor: Color(0xFFB25CE6),
  ),
  pink(
    id: 'pink',
    lightColor: Color(0xFFE62E5C),
    darkColor: Color(0xFFF2446E),
  ),
  orange(
    id: 'orange',
    lightColor: Color(0xFFE06800),
    darkColor: Color(0xFFEC7D1C),
  ),
  green(
    id: 'green',
    lightColor: Color(0xFF249A48),
    darkColor: Color(0xFF2EB85C),
  ),
  teal(
    id: 'teal',
    lightColor: Color(0xFF008C9E),
    darkColor: Color(0xFF1CA5B8),
  ),
  graphite(
    id: 'graphite',
    lightColor: Color(0xFF585C66),
    darkColor: Color(0xFF7E8391),
  );

  const AppAccentColor({
    required this.id,
    required this.lightColor,
    required this.darkColor,
  });

  final String id;
  final Color lightColor;
  final Color darkColor;

  Color resolve(Brightness brightness) =>
      brightness == Brightness.dark ? darkColor : lightColor;

  static AppAccentColor fromId(String? id) {
    if (id == null || id.isEmpty) return AppAccentColor.blue;
    for (final preset in AppAccentColor.values) {
      if (preset.id == id) return preset;
    }
    return AppAccentColor.blue;
  }
}

/// 全局主题亮度通知器
final ValueNotifier<Brightness> appBrightness = ValueNotifier(Brightness.light);

/// 全局主题强调色通知器
final ValueNotifier<AppAccentColor> appAccentColor = ValueNotifier(
  AppAccentColor.blue,
);

/// 随包携带的默认字体，保证各平台中文都使用一致的字形。
const String appFontFamily = 'NotoSansSC';

/// 日文、韩文与阿拉伯文优先使用系统本地字体，避免中文字形或字距影响显示效果。
String? appFontFamilyForLocale(Locale? locale) {
  switch (locale?.languageCode) {
    case 'ja':
    case 'ko':
    case 'ar':
      return null;
    default:
      return appFontFamily;
  }
}

/// 按当前语言选择 CJK 字体回退。
///
/// Windows 的默认字体不包含中文时，系统可能按字形选择日文字体，
/// 导致部分中文标题看起来更粗或字形不同。显式指定语言对应的字体，
/// 可以让同一组文本使用一致的字体。

List<String> cjkFontFallbackForLocale(Locale? locale) {
  switch (locale?.languageCode) {
    case 'ja':
      return const [
        'Yu Gothic UI',
        'Yu Gothic',
        'Hiragino Sans',
        'Noto Sans CJK JP',
        'Noto Sans JP',
      ];
    case 'ko':
      return const [
        'Malgun Gothic',
        'Apple SD Gothic Neo',
        'Noto Sans CJK KR',
        'Noto Sans KR',
      ];
    case 'zh':
    case 'lzh':
      return const [
        'Microsoft YaHei UI',
        'Microsoft YaHei',
        'PingFang SC',
        'Noto Sans CJK SC',
        'Noto Sans SC',
      ];
    case 'ar':
      return const [
        'Segoe UI',
        'Geeza Pro',
        'Noto Sans Arabic',
        'Tahoma',
      ];
    default:
      return const [];
  }
}

/// 构建全局 Cupertino 主题，为所有文本样式加上按语言选择的 CJK 回退。
///
/// 只设置 `DefaultTextStyle` 不够：`CupertinoListTile`、`CupertinoTextField`
/// 等组件会直接用主题里的 `textTheme` 样式覆盖环境样式，因此这里把
/// `CupertinoTextThemeData` 的每个命名样式都补上回退。
/// 全局 Design Tokens（对齐原生 Apple Cupertino HIG 规范）
abstract final class AppTokens {
  static bool isDark(BuildContext context) =>
      CupertinoTheme.of(context).brightness == Brightness.dark;

  /// 主阅读/对话画布背景
  static Color bg(BuildContext context) => SwiftColors.canvas(context);

  /// 设置与检视分组底层背景（iOS/macOS systemGroupedBackground）
  static Color groupedBg(BuildContext context) =>
      SwiftColors.groupedCanvas(context);

  /// 桌面端侧栏与输入框底色
  static Color sidebarBg(BuildContext context) =>
      SwiftColors.sidebarOpaque(context);

  /// 分组卡片 / 弹出浮层表面
  static Color elevatedSurface(BuildContext context) =>
      SwiftColors.surface(context);

  /// 次级填充（搜索框、分段底层）
  static Color fill(BuildContext context) => SwiftColors.fill(context);

  /// 极轻悬浮 / 内嵌输入框底色
  static Color fillSoft(BuildContext context) => SwiftColors.fillSoft(context);

  /// 侧栏列表选中态高亮
  static Color rowActive(BuildContext context) =>
      SwiftColors.accentFill(context);

  /// 0.5px 细分隔线
  static Color separator(BuildContext context) => SwiftColors.hairline(context);

  /// 主文本 / 次文本 / 弱文本
  static Color label(BuildContext context) => SwiftColors.label(context);

  static Color labelSecondary(BuildContext context) =>
      SwiftColors.labelSecondary(context);

  static Color labelTertiary(BuildContext context) =>
      SwiftColors.labelTertiary(context);

  /// 主强调色与功能色
  static Color accent(BuildContext context) => SwiftColors.accent(context);

  static Color accentSoft(BuildContext context) =>
      SwiftColors.accentFill(context);

  static Color green(BuildContext context) => SwiftColors.green(context);

  static Color red(BuildContext context) => SwiftColors.red(context);

  // 4px 间距比例尺
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;

  // 圆角体系
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusBubble = 20;
  static const double radiusComposer = 22;

  // 对话阅读最大行宽
  static const double chatMaxWidth = 760;
}

CupertinoThemeData buildAppTheme(
  Brightness brightness,
  Locale locale, {
  AppAccentColor? accentColor,
}) {
  final fontFamily = appFontFamilyForLocale(locale);
  final fontFallback = cjkFontFallbackForLocale(locale);
  final baseTextTheme = CupertinoThemeData(brightness: brightness).textTheme;
  final isDark = brightness == Brightness.dark;
  final primary = (accentColor ?? appAccentColor.value).resolve(brightness);

  TextStyle withFallback(TextStyle style) {
    return style.copyWith(
      fontFamily: fontFamily ?? style.fontFamily,
      fontFamilyFallback: fontFallback,
    );
  }

  return CupertinoThemeData(
    primaryColor: primary,
    brightness: brightness,
    scaffoldBackgroundColor:
        isDark ? const Color(0xFF0E0E11) : const Color(0xFFFBFBFD),
    barBackgroundColor:
        isDark ? const Color(0xFF16161A) : const Color(0xFFF3F3F6),
    textTheme: CupertinoTextThemeData(
      primaryColor: primary,
      textStyle: withFallback(baseTextTheme.textStyle),
      actionTextStyle: withFallback(baseTextTheme.actionTextStyle),
      actionSmallTextStyle: withFallback(baseTextTheme.actionSmallTextStyle),
      tabLabelTextStyle: withFallback(baseTextTheme.tabLabelTextStyle),
      navTitleTextStyle: withFallback(baseTextTheme.navTitleTextStyle),
      navLargeTitleTextStyle:
          withFallback(baseTextTheme.navLargeTitleTextStyle),
      navActionTextStyle: withFallback(baseTextTheme.navActionTextStyle),
      pickerTextStyle: withFallback(baseTextTheme.pickerTextStyle),
      dateTimePickerTextStyle:
          withFallback(baseTextTheme.dateTimePickerTextStyle),
    ),
  );
}

/// Material 组件（如 TextField、Tooltip）默认不读 Cupertino 主题，
/// 这里给它们注入同一套字体，避免混用系统默认字体。
material.ThemeData buildMaterialAppTheme(
  Brightness brightness,
  Locale locale, {
  AppAccentColor? accentColor,
}) {
  final primary = (accentColor ?? appAccentColor.value).resolve(brightness);
  return material.ThemeData(
    brightness: brightness,
    primaryColor: primary,
    fontFamily: appFontFamilyForLocale(locale),
    fontFamilyFallback: cjkFontFallbackForLocale(locale),
  );
}
