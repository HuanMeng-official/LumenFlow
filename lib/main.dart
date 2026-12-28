import 'dart:async';
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_l10n;
import 'package:lumen_flow/design_system/design_system.dart';
import 'package:lumen_flow/l10n/fallback_localizations.dart';
import 'package:window_manager/window_manager.dart';
import 'l10n/app_localizations.dart';
import 'services/settings_service.dart';
import 'services/system_proxy_service.dart';
import 'services/notification_service.dart';
import 'services/live_update_service.dart';
import 'screens/adaptive_home.dart';
import 'utils/app_theme.dart';

void _initDesktopWindow() {
  if (!(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) return;
  try {
    final window = WindowManager.instance.getCurrent();
    if (window == null) return;
    window.minimumSize = const Size(900, 600).toNative();
    if (!Platform.isWindows) {
      window.setSize(const Size(1120, 760).toNative(), false);
      window.center();
    }
    if (!window.isVisible) {
      window.show();
    }
    window.focus();
  } catch (e) {
    debugPrint('桌面窗口初始化失败: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemProxyService.install();

  /*
   * 启动首帧前仅读取主题偏好，避免首帧闪白或主题跳变；
   * 通知（WinRT COM）、Live Update、窗口管理与着色器预热均延后至首帧后异步执行，
   * 彻底消除冷启动阻塞。
   */
  final settingsService = SettingsService();
  GlassQuality? cachedAdaptiveGlassQuality;
  try {
    final bool followSystemTheme = await settingsService.getFollowSystemTheme();
    if (followSystemTheme) {
      final systemBrightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      appBrightness.value = systemBrightness;
    } else {
      final String appTheme = await settingsService.getAppTheme();
      appBrightness.value =
          appTheme == 'dark' ? Brightness.dark : Brightness.light;
    }
    final String accentId = await settingsService.getAppAccentColor();
    appAccentColor.value = AppAccentColor.fromId(accentId);
    if (!isDesktopAngleGlassPlatform) {
      final savedQuality =
          await settingsService.getCachedAdaptiveGlassQuality();
      if (savedQuality != null) {
        cachedAdaptiveGlassQuality = GlassQuality.values.asNameMap()[savedQuality];
      }
    }
  } catch (e) {
    // 使用默认亮色与默认主题色
  }

  runApp(
    AppGlassQualityScope(
      child: LiquidGlassWidgets.wrap(
        theme: const GlassThemeData.ios27(),
        /*
         * Windows / Linux 的质量分级由 AppGlassQualityScope 与外观设置中的
         * 「高级 3D 液态玻璃折射」开关控制，避免 GlassAdaptiveScope 静态锁死 standard。
         */
        adaptiveQuality: !isDesktopAngleGlassPlatform,
        /*
         * 面向移动端高刷屏（60/90/120/144 Hz）的渐进自适应策略：
         * 1. adaptToDisplayRefreshRate 按实际屏幕刷新率自动推导帧预算与预热阈值；
         * 2. GPU 吃紧时优先卸掉滚边模糊与最昂贵的 frost 通道，同时保留 3D 折射与高光；
         * 3. 持久化 7 天本机性能档位缓存，避免每次冷启动重跑约 3 秒预热测速。
         */
        adaptiveConfig: GlassAdaptiveScopeConfig(
          minQuality: GlassQuality.standard,
          maxQuality: GlassQuality.premium,
          initialQuality: cachedAdaptiveGlassQuality,
          adaptToDisplayRefreshRate: true,
          frostStep: true,
          allowStepUp: true,
          minimalOpacity: 0.72,
          onDiagnostic: (diagnostic) {
            if (diagnostic.reason ==
                GlassQualityChangeReason.restoredFromCache) {
              return;
            }
            unawaited(
              settingsService
                  .saveCachedAdaptiveGlassQuality(diagnostic.to.name)
                  .catchError((Object _) {}),
            );
          },
        ),
        brightnessResolver: (context) =>
            CupertinoTheme.maybeBrightnessOf(context),
        child: const MyApp(),
      ),
    ),
  );

  // 首帧上屏后再异步执行非关键初始化与着色器预热，彻底消除启动白屏等待。
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _initDesktopWindow();
    unawaited(_warmUpLiquidGlass(settingsService));
    unawaited(
      settingsService.migrateCredentialsIfNeeded().catchError((Object e) {
        debugPrint('凭据加密存储迁移失败: $e');
      }),
    );
    unawaited(
      NotificationService().initialize().catchError((Object e) {
        debugPrint('通知服务初始化失败: $e');
      }),
    );
    unawaited(
      LiveUpdateService().initialize().catchError((Object e) {
        debugPrint('Live Update 初始化失败: $e');
      }),
    );
  });
}

Future<void> _warmUpLiquidGlass(SettingsService settingsService) async {
  bool enableDesktopPremium = false;
  if (isDesktopAngleGlassPlatform) {
    try {
      enableDesktopPremium =
          await settingsService.getPremiumLiquidGlassEnabled();
    } catch (_) {
      enableDesktopPremium = false;
    }
  }
  try {
    // 桌面端（Windows / Linux）已在首帧上屏后异步预热，显式启用 always 同步预热
    // blendedGeometry / liquidGlassRender，确保瞬态 GlassMenu 首次点击即可呈现
    // 完整的双水滴 SDF Metaball 剥离动画而无首帧编译卡顿。
    await LiquidGlassWidgets.initialize(
      warmUpMode: (isDesktopAngleGlassPlatform || enableDesktopPremium)
          ? GlassWarmUpMode.always
          : GlassWarmUpMode.auto,
      enablePerformanceMonitor: false,
    );
  } catch (e) {
    debugPrint('Liquid Glass 着色器后台预热失败，继续使用磨砂兜底: $e');
  }
  if (enableDesktopPremium) {
    desktopPremiumGlass.value = true;
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final SettingsService _settingsService = SettingsService();
  Locale _locale = const Locale('zh');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateAppThemeFromSystem();
    _loadLocale();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    _updateAppThemeFromSystem();
    super.didChangePlatformBrightness();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(SystemProxyService.instance.refresh(force: true));
    }
    super.didChangeAppLifecycleState(state);
  }

  Future<void> _updateAppThemeFromSystem() async {
    try {
      final bool followSystemTheme =
          await _settingsService.getFollowSystemTheme();
      if (followSystemTheme) {
        final systemBrightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        appBrightness.value = systemBrightness;
      }
    } catch (e) {
      // 忽略错误
    }
  }

  Future<void> _loadLocale() async {
    final localeCode = await _settingsService.getLocale();
    if (!mounted) return;
    setState(() {
      _locale = Locale(localeCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appBrightness, appAccentColor]),
      builder: (context, child) {
        final brightness = appBrightness.value;
        final accent = appAccentColor.value;
        return CupertinoApp(
          onGenerateTitle: (context) =>
              AppLocalizations.of(context)?.appTitle ?? 'LumenFlow',
          localizationsDelegates: const [
            AppLocalizations.delegate,

            FallbackMaterialLocalizationsDelegate(),
            FallbackCupertinoLocalizationsDelegate(),
            FallbackFlutterCupertinoLocalizationsDelegate(),

            GlobalMaterialLocalizations.delegate,
            flutter_l10n.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            /*
             * liquid_glass_widgets 1.34.x 内部仍依赖 package:flutter/cupertino.dart，
             * 需保留其对应的 CupertinoLocalizations delegate。
             */
            // ignore: deprecated_member_use
            flutter_l10n.GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: _locale,
          theme: buildAppTheme(brightness, _locale, accentColor: accent),
          builder: (context, child) => Theme(
            data: buildMaterialAppTheme(
              brightness,
              _locale,
              accentColor: accent,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const AdaptiveHome(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
