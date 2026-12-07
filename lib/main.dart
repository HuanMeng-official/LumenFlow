import 'dart:async';
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_l10n;
import 'package:lumen_flow/l10n/fallback_localizations.dart';
import 'package:window_manager/window_manager.dart';
import 'l10n/app_localizations.dart';
import 'services/settings_service.dart';
import 'services/notification_service.dart';
import 'services/live_update_service.dart';
import 'screens/adaptive_home.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化通知服务
  // 通知初始化失败不应阻止应用启动（否则窗口会一直黑屏）
  final notificationService = NotificationService();
  try {
    await notificationService.initialize();
  } catch (e) {
    debugPrint('通知服务初始化失败: $e');
  }

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = WindowOptions(
      size: Size(1120, 760),
      minimumSize: Size(900, 600),
      center: true,
      skipTaskbar: false,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  // 初始化Live Update服务
  final liveUpdateService = LiveUpdateService();
  await liveUpdateService.initialize();

  final settingsService = SettingsService();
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
  } catch (e) {
    // 使用默认亮色模式
  }

  runApp(
    LiquidGlassWidgets.wrap(
      theme: const GlassThemeData.ios27(),
      brightnessResolver: (context) => CupertinoTheme.maybeBrightnessOf(context),
      child: const MyApp(),
    ),
  );

  // 首帧上屏后再异步预热着色器，彻底消除启动白屏等待；
  // 预热完成前 AdaptiveGlass 会自动以实时磨砂兜底并无缝切换至完整折射着色器。
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(
      LiquidGlassWidgets.initialize(
        warmUpMode: GlassWarmUpMode.auto,
        enablePerformanceMonitor: false,
      ).catchError((Object e) {
        debugPrint('Liquid Glass 着色器后台预热失败，继续使用磨砂兜底: $e');
      }),
    );
  });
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
    return ValueListenableBuilder<Brightness>(
      valueListenable: appBrightness,
      builder: (context, brightness, child) {
        return CupertinoApp(
          title: '流光',
          localizationsDelegates: const [
            AppLocalizations.delegate,

            FallbackMaterialLocalizationsDelegate(),
            FallbackCupertinoLocalizationsDelegate(),
            FallbackFlutterCupertinoLocalizationsDelegate(),

            GlobalMaterialLocalizations.delegate,
            flutter_l10n.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            flutter_l10n.GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('ja'),
            Locale('ko'),
            Locale('zh'),
            Locale('lzh'),
            Locale('es'),
          ],
          locale: _locale,
          theme: buildAppTheme(brightness, _locale),
          builder: (context, child) => Theme(
            data: buildMaterialAppTheme(brightness, _locale),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const AdaptiveHome(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
