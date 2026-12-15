import 'package:cupertino_ui/cupertino_ui.dart';

import '../../utils/app_theme.dart';

/// 半透明材质层级（对齐 Apple HIG Material 分级）
enum SwiftMaterialTier {
  /// 极轻通透层：悬浮小胶囊、代码复制浮标
  ultraThin,

  /// 轻磨砂层：次级悬浮条、状态卡片
  thin,

  /// 标准磨砂层：导航顶栏、底部 TabBar、悬浮工具条
  regular,

  /// 侧栏材质：桌面 NavigationSplitView 侧栏
  sidebar,

  /// 抬升浮层：Popover 菜单、Sheet、悬浮输入胶囊、Modal 窗口
  elevated,
}

/// LumenSwift 间距比例尺（4px 基准）
abstract final class SwiftSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// LumenSwift 超椭圆圆角刻度与同心圆角换算
abstract final class SwiftRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;

  /// 同心圆角法则：`innerRadius = max(minRadius, outerRadius - inset)`
  static double concentric(
    double outerRadius,
    double inset, {
    double minRadius = 6,
  }) {
    final computed = outerRadius - inset;
    return computed < minRadius ? minRadius : computed;
  }
}

/// LumenSwift 语义色板与材质参数（Light / Dark）
abstract final class SwiftColors {
  static bool isDark(BuildContext context) =>
      CupertinoTheme.of(context).brightness == Brightness.dark;

  // --- 画布与固体表面 ---

  /// 主对话画布底色
  static Color canvas(BuildContext context) =>
      isDark(context) ? const Color(0xFF0E0E11) : const Color(0xFFFBFBFD);

  /// 设置与分组列表底层画布（systemGroupedBackground）
  static Color groupedCanvas(BuildContext context) =>
      isDark(context) ? const Color(0xFF09090B) : const Color(0xFFF2F2F7);

  /// 全站统一的克制 Apple 呼吸感底纹画布（让悬浮 Liquid Glass 胶囊与面板在任意页面都自然透亮）
  static BoxDecoration atmosphericDecoration(BuildContext context) {
    final dark = isDark(context);
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [
                Color(0xFF0A0B10),
                Color(0xFF0E1017),
                Color(0xFF08090D),
              ]
            : const [
                Color(0xFFEEF1F8),
                Color(0xFFF6F7FB),
                Color(0xFFEBEFF7),
              ],
      ),
    );
  }

  /// 标准实体卡片/分组表面
  static Color surface(BuildContext context) =>
      isDark(context) ? const Color(0xFF17171B) : const Color(0xFFFFFFFF);

  /// 次级抬升表面（无模糊降级时使用）
  static Color elevatedOpaque(BuildContext context) =>
      isDark(context) ? const Color(0xFF202026) : const Color(0xFFFFFFFF);

  /// 桌面侧栏不透明降级色
  static Color sidebarOpaque(BuildContext context) =>
      isDark(context) ? const Color(0xFF16161A) : const Color(0xFFF3F3F6);

  // --- 材质半透明填充与模糊半径 ---

  static Color materialFill(BuildContext context, SwiftMaterialTier tier) {
    final dark = isDark(context);
    switch (tier) {
      case SwiftMaterialTier.ultraThin:
        return dark
            ? const Color(0xFF1E1E24).withValues(alpha: 0.30)
            : const Color(0xFFFFFFFF).withValues(alpha: 0.26);
      case SwiftMaterialTier.thin:
        return dark
            ? const Color(0xFF1D1D23).withValues(alpha: 0.38)
            : const Color(0xFFFFFFFF).withValues(alpha: 0.34);
      case SwiftMaterialTier.regular:
        return dark
            ? const Color(0xFF1C1C22).withValues(alpha: 0.44)
            : const Color(0xFFFFFFFF).withValues(alpha: 0.40);
      case SwiftMaterialTier.sidebar:
        return dark
            ? const Color(0xFF1A1A22).withValues(alpha: 0.54)
            : const Color(0xFFFFFFFF).withValues(alpha: 0.56);
      case SwiftMaterialTier.elevated:
        return dark
            ? const Color(0xFF24242D).withValues(alpha: 0.50)
            : const Color(0xFFFFFFFF).withValues(alpha: 0.44);
    }
  }

  static double materialBlurSigma(
    BuildContext context,
    SwiftMaterialTier tier,
  ) {
    final dark = isDark(context);
    switch (tier) {
      case SwiftMaterialTier.ultraThin:
        return dark ? 10 : 9;
      case SwiftMaterialTier.thin:
        return dark ? 12 : 11;
      case SwiftMaterialTier.regular:
        return dark ? 14 : 12;
      case SwiftMaterialTier.sidebar:
        return dark ? 16 : 14;
      case SwiftMaterialTier.elevated:
        return dark ? 15 : 13;
    }
  }

  // --- 光学边缘与分割线 ---

  /// 悬浮表面顶部/外缘镜面高光内描边（亮色模拟玻璃折射亮边，暗色塑造立体层级）
  static Color specularRim(BuildContext context) => isDark(context)
      ? const Color(0xFFFFFFFF).withValues(alpha: 0.16)
      : const Color(0xFFFFFFFF).withValues(alpha: 0.72);

  /// 极细发丝分割线（0.5px）
  static Color hairline(BuildContext context) => isDark(context)
      ? const Color(0xFFFFFFFF).withValues(alpha: 0.10)
      : const Color(0xFF000000).withValues(alpha: 0.08);

  /// 浮层柔光外阴影色
  static Color ambientShadow(BuildContext context) => isDark(context)
      ? const Color(0xFF000000).withValues(alpha: 0.46)
      : const Color(0xFF000000).withValues(alpha: 0.10);

  // --- 交互填充 ---

  static Color fill(BuildContext context) => isDark(context)
      ? const Color(0xFFFFFFFF).withValues(alpha: 0.11)
      : const Color(0xFF767680).withValues(alpha: 0.12);

  static Color fillSoft(BuildContext context) => isDark(context)
      ? const Color(0xFFFFFFFF).withValues(alpha: 0.06)
      : const Color(0xFF767680).withValues(alpha: 0.07);

  static Color hoverFill(BuildContext context) => isDark(context)
      ? const Color(0xFFFFFFFF).withValues(alpha: 0.065)
      : const Color(0xFF000000).withValues(alpha: 0.045);

  static Color pressFill(BuildContext context) => isDark(context)
      ? const Color(0xFFFFFFFF).withValues(alpha: 0.12)
      : const Color(0xFF000000).withValues(alpha: 0.085);

  // --- 文本层级（暗色模式避免纯白眩光） ---

  static Color label(BuildContext context) =>
      isDark(context) ? const Color(0xFFF2F2F7) : const Color(0xFF111113);

  static Color labelSecondary(BuildContext context) =>
      isDark(context) ? const Color(0xFF9E9EA7) : const Color(0xFF63636A);

  static Color labelTertiary(BuildContext context) =>
      isDark(context) ? const Color(0xFF6C6C74) : const Color(0xFF8E8E95);

  // --- 语义强调色 ---

  static Color accent(BuildContext context) =>
      CupertinoDynamicColor.resolve(
        CupertinoTheme.of(context).primaryColor,
        context,
      );

  static Color accentFill(BuildContext context) =>
      accent(context).withValues(alpha: isDark(context) ? 0.18 : 0.11);

  static Color accentBorder(BuildContext context) =>
      accent(context).withValues(alpha: isDark(context) ? 0.45 : 0.35);

  static Color green(BuildContext context) =>
      isDark(context) ? const Color(0xFF30D158) : const Color(0xFF34C759);

  static Color orange(BuildContext context) =>
      isDark(context) ? const Color(0xFFFF9F0A) : const Color(0xFFFF9500);

  static Color red(BuildContext context) =>
      isDark(context) ? const Color(0xFFFF453A) : const Color(0xFFFF3B30);

  static Color indigo(BuildContext context) =>
      isDark(context) ? const Color(0xFF5E5CE6) : const Color(0xFF5856D6);
}

/// LumenSwift 排版比例尺（内置 NotoSansSC + CJK 回退与等宽数字支持）
abstract final class SwiftTypography {
  static List<String> _fallback(BuildContext context) =>
      cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

  static String? _family(BuildContext context) =>
      appFontFamilyForLocale(Localizations.maybeLocaleOf(context));

  static TextStyle _base(
    BuildContext context, {
    required double size,
    required FontWeight weight,
    required double height,
    double letterSpacing = 0,
    Color? color,
    bool tabularFigures = false,
  }) {
    return TextStyle(
      fontFamily: _family(context),
      fontFamilyFallback: _fallback(context),
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? SwiftColors.label(context),
      fontFeatures: tabularFigures ? const [FontFeature.tabularFigures()] : null,
    );
  }

  static TextStyle largeTitle(BuildContext context, {Color? color}) => _base(
    context,
    size: 28,
    weight: FontWeight.w700,
    height: 1.22,
    letterSpacing: -0.4,
    color: color,
  );

  static TextStyle title2(BuildContext context, {Color? color}) => _base(
    context,
    size: 20,
    weight: FontWeight.w600,
    height: 1.28,
    letterSpacing: -0.3,
    color: color,
  );

  static TextStyle headline(BuildContext context, {Color? color}) => _base(
    context,
    size: 16,
    weight: FontWeight.w600,
    height: 1.32,
    letterSpacing: -0.2,
    color: color,
  );

  static TextStyle body(BuildContext context, {Color? color}) => _base(
    context,
    size: 15,
    weight: FontWeight.w400,
    height: 1.56,
    color: color,
  );

  static TextStyle subheadline(
    BuildContext context, {
    Color? color,
    FontWeight weight = FontWeight.w400,
  }) => _base(
    context,
    size: 13.5,
    weight: weight,
    height: 1.42,
    color: color,
  );

  static TextStyle footnote(
    BuildContext context, {
    Color? color,
    bool tabularFigures = false,
  }) => _base(
    context,
    size: 12.5,
    weight: FontWeight.w400,
    height: 1.36,
    color: color ?? SwiftColors.labelSecondary(context),
    tabularFigures: tabularFigures,
  );

  static TextStyle caption(
    BuildContext context, {
    Color? color,
    bool tabularFigures = true,
  }) => _base(
    context,
    size: 11.5,
    weight: FontWeight.w500,
    height: 1.25,
    letterSpacing: 0.1,
    color: color ?? SwiftColors.labelSecondary(context),
    tabularFigures: tabularFigures,
  );
}
