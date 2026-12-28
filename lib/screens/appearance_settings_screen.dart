import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/settings_service.dart';
import '../utils/app_theme.dart';
import '../utils/path_utils.dart';
import '../utils/platform_utils.dart';
import '../widgets/settings/settings_section.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_switch_tile.dart';
import '../widgets/settings/settings_action_tile.dart';
import '../widgets/settings/settings_slider_tile.dart';

/// 外观设置页面
///
/// 管理外观相关配置：
/// 1. 跟随系统主题
/// 2. 应用主题颜色（浅色 / 深色分段控件）
/// 3. 界面语言
/// 4. 聊天背景图片与透明度
class AppearanceSettingsScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;

  const AppearanceSettingsScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
  });

  @override
  State<AppearanceSettingsScreen> createState() =>
      _AppearanceSettingsScreenState();
}

class _AppearanceSettingsScreenState extends State<AppearanceSettingsScreen>
    with WidgetsBindingObserver {
  final SettingsService _settingsService = SettingsService();
  bool _isLoading = true;
  bool _followSystemTheme = SettingsService.defaultFollowSystemTheme;
  String _appTheme = SettingsService.defaultAppTheme;
  AppAccentColor _accentColor = appAccentColor.value;
  bool _premiumLiquidGlass = SettingsService.defaultPremiumLiquidGlassEnabled;
  String _locale = SettingsService.defaultLocale;
  // 聊天背景设置
  String _backgroundImagePath = SettingsService.defaultBackgroundImagePath;
  final ValueNotifier<double> _backgroundOpacityNotifier =
      ValueNotifier<double>(SettingsService.defaultBackgroundImageOpacity);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _backgroundOpacityNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (_followSystemTheme) {
      setState(() {});
      _updateAppBrightness();
    }
    super.didChangePlatformBrightness();
  }

  Future<void> _loadSettings() async {
    final followSystemTheme = await _settingsService.getFollowSystemTheme();
    final appTheme = await _settingsService.getAppTheme();
    final accentColorId = await _settingsService.getAppAccentColor();
    final premiumLiquidGlass =
        await _settingsService.getPremiumLiquidGlassEnabled();
    final locale = await _settingsService.getLocale();
    final backgroundImagePath = await _settingsService.getBackgroundImagePath();
    final backgroundImageOpacity = await _settingsService.getBackgroundImageOpacity();

    if (!mounted) return;
    setState(() {
      _followSystemTheme = followSystemTheme;
      _appTheme = appTheme;
      _accentColor = AppAccentColor.fromId(accentColorId);
      _premiumLiquidGlass = premiumLiquidGlass;
      _locale = locale;
      _backgroundImagePath = backgroundImagePath;
      _backgroundOpacityNotifier.value = backgroundImageOpacity;
      _isLoading = false;
    });
  }

  // 实时保存跟随系统主题设置
  Future<void> _onFollowSystemThemeChanged(bool value) async {
    setState(() {
      _followSystemTheme = value;
    });
    await _settingsService.setFollowSystemTheme(value);
    if (!mounted) return;
    _updateAppBrightness();
  }

  // 实时保存应用主题设置
  Future<void> _onAppThemeChanged(String? newValue) async {
    if (newValue == null) return;

    setState(() {
      _appTheme = newValue;
    });
    await _settingsService.setAppTheme(newValue);
    if (!mounted) return;
    _updateAppBrightness();
  }

  // 实时保存并应用主题强调色
  Future<void> _onAccentColorChanged(AppAccentColor preset) async {
    if (_accentColor == preset && appAccentColor.value == preset) return;
    setState(() {
      _accentColor = preset;
    });
    appAccentColor.value = preset;
    await _settingsService.setAppAccentColor(preset.id);
  }

  String _accentColorLabel(AppLocalizations l10n, AppAccentColor preset) {
    switch (preset) {
      case AppAccentColor.blue:
        return l10n.accentColorBlue;
      case AppAccentColor.indigo:
        return l10n.accentColorIndigo;
      case AppAccentColor.purple:
        return l10n.accentColorPurple;
      case AppAccentColor.pink:
        return l10n.accentColorPink;
      case AppAccentColor.orange:
        return l10n.accentColorOrange;
      case AppAccentColor.green:
        return l10n.accentColorGreen;
      case AppAccentColor.teal:
        return l10n.accentColorTeal;
      case AppAccentColor.graphite:
        return l10n.accentColorGraphite;
    }
  }

  // 实时保存 Windows / Linux 高级 3D 液态玻璃折射开关
  Future<void> _onPremiumLiquidGlassChanged(bool value) async {
    setState(() {
      _premiumLiquidGlass = value;
    });
    await _settingsService.setPremiumLiquidGlassEnabled(value);
    if (!value) {
      desktopPremiumGlass.value = false;
      return;
    }
    try {
      await LiquidGlassWidgets.initialize(
        warmUpMode: GlassWarmUpMode.always,
        enablePerformanceMonitor: false,
      );
    } catch (e) {
      debugPrint('预热高级 3D 液态玻璃着色器失败: $e');
    }
    if (mounted && _premiumLiquidGlass) {
      desktopPremiumGlass.value = true;
    }
  }

  // 实时保存语言设置
  Future<void> _onLocaleChanged(String? newValue) async {
    if (newValue == null || newValue == _locale) return;

    setState(() {
      _locale = newValue;
    });
    await _settingsService.setLocale(newValue);
    if (!mounted) return;

    // 语言更改需要重启应用才能生效
    _showRestartDialog();
  }

  void _updateAppBrightness() {
    Brightness brightness;
    if (_followSystemTheme) {
      brightness = MediaQuery.platformBrightnessOf(context);
    } else {
      brightness = _appTheme == 'dark' ? Brightness.dark : Brightness.light;
    }
    appBrightness.value = brightness;
  }

  void _showRestartDialog() {
    final l10n = AppLocalizations.of(context)!;
    showAppAlertDialog<void>(
      context: context,
      title: l10n.languageChanged,
      message: l10n.restartAppToApplyLanguage,
      actions: [
        AppDialogAction(
          label: l10n.ok,
          isDefault: true,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  void _handleBackgroundOpacityChanged(double value) {
    _backgroundOpacityNotifier.value = value;
  }

  Future<void> _handleBackgroundOpacityChangeEnd(double value) async {
    _backgroundOpacityNotifier.value = value;
    await _settingsService.setBackgroundImageOpacity(value);
  }

  // 同步包装函数，用于Widget回调

  void _handleSelectBackgroundImage() {
    _selectBackgroundImage();
  }

  void _handleClearBackgroundImage() {
    _clearBackgroundImage();
  }

  Future<void> _selectBackgroundImage() async {
    final l10n = AppLocalizations.of(context)!;
    final ImagePicker picker = ImagePicker();

    try {
      // 从图库选择图片
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        // 生成唯一文件名
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final random = DateTime.now().microsecondsSinceEpoch % 10000;
        final extension = image.path.split('.').last.toLowerCase();
        final filename = 'background_${timestamp}_$random.$extension';

        // 获取背景图片目录
        final backgroundsDirPath = await PathUtils.getBackgroundsDirPath();
        final newFilePath = '$backgroundsDirPath/$filename';

        // 复制文件到应用目录
        final sourceFile = File(image.path);
        final targetFile = File(newFilePath);
        await sourceFile.copy(targetFile.path);

        // 删除旧的背景图片（仅限受管 backgrounds 目录内）
        if (_backgroundImagePath.isNotEmpty && _backgroundImagePath != newFilePath) {
          if (await PathUtils.isPathWithinDirectory(
            _backgroundImagePath,
            backgroundsDirPath,
          )) {
            final oldFile = File(_backgroundImagePath);
            if (await oldFile.exists()) {
              try {
                await oldFile.delete();
              } catch (e) {
                // 忽略删除错误
              }
            }
          }
        }

        // 更新设置
        await _settingsService.setBackgroundImagePath(newFilePath);
        if (!mounted) return;
        setState(() {
          _backgroundImagePath = newFilePath;
        });

      }
    } catch (e) {
      if (mounted) {
        await showAppAlertDialog<void>(
          context: context,
          title: l10n.error,
          message: l10n.selectImageFailed,
          actions: [
            AppDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      }
    }
  }

  Future<void> _clearBackgroundImage() async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showAppAlertDialog<bool>(
      context: context,
      title: l10n.clearBackgroundImage,
      message: l10n.clearBackgroundImageConfirm,
      actions: [
        AppDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        AppDialogAction(
          label: l10n.delete,
          isDestructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );

    if (confirmed == true) {
      // 删除文件（仅限受管 backgrounds 目录内）
      if (_backgroundImagePath.isNotEmpty) {
        final backgroundsDirPath = await PathUtils.getBackgroundsDirPath();
        if (await PathUtils.isPathWithinDirectory(
          _backgroundImagePath,
          backgroundsDirPath,
        )) {
          final file = File(_backgroundImagePath);
          if (await file.exists()) {
            try {
              await file.delete();
            } catch (e) {
              // 忽略删除错误
            }
          }
        }
      }

      // 清除设置
      await _settingsService.setBackgroundImagePath(
        SettingsService.defaultBackgroundImagePath,
      );
      if (!mounted) return;
      setState(() {
        _backgroundImagePath = SettingsService.defaultBackgroundImagePath;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return SettingsPageScaffold(
        title: l10n.appearanceAndLanguage,
        previousPageTitle: widget.previousPageTitle,
        embedded: widget.embedded,
        child: const Center(child: AppLoadingIndicator()),
      );
    }

    final currentMode = _followSystemTheme
        ? (MediaQuery.platformBrightnessOf(context) == Brightness.dark
            ? 'dark'
            : 'light')
        : _appTheme;

    return SettingsPageScaffold(
      title: l10n.appearanceAndLanguage,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          SettingsSection(
            title: l10n.appearance,
            children: [
              SettingsSwitchTile(
                title: l10n.followSystem,
                value: _followSystemTheme,
                subtitle: l10n.followSystemDesc,
                onChanged: _onFollowSystemThemeChanged,
              ),
              Opacity(
                opacity: _followSystemTheme ? 0.48 : 1.0,
                child: AbsorbPointer(
                  absorbing: _followSystemTheme,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final inline = constraints.maxWidth >= 420;
                      final titleColumn = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.appColor,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppTokens.label(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _followSystemTheme
                                ? l10n.followSystemSetting(
                                    currentMode == 'dark'
                                        ? l10n.darkMode
                                        : l10n.lightMode,
                                  )
                                : l10n.selectColorMode,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTokens.labelSecondary(context),
                            ),
                          ),
                        ],
                      );
                      final segmented = AppSegmentedControl<String>(
                        selected: currentMode,
                        height: 34,
                        radius: AppRadius.pill,
                        items: [
                          AppSegmentItem(
                            value: 'light',
                            label: l10n.lightMode,
                          ),
                          AppSegmentItem(
                            value: 'dark',
                            label: l10n.darkMode,
                          ),
                        ],
                        onChanged: (value) {
                          if (!_followSystemTheme) {
                            _onAppThemeChanged(value);
                          }
                        },
                      );

                      if (inline) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(child: titleColumn),
                              const SizedBox(width: 12),
                              SizedBox(width: 156, child: segmented),
                            ],
                          ),
                        );
                      }

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            titleColumn,
                            const SizedBox(height: 10),
                            segmented,
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              _buildAccentColorTile(context, l10n),
              if (isDesktopAngleGlassPlatform)
                SettingsSwitchTile(
                  title: l10n.premiumLiquidGlass,
                  subtitle: l10n.premiumLiquidGlassDesc,
                  value: _premiumLiquidGlass,
                  onChanged: _onPremiumLiquidGlassChanged,
                ),
            ],
          ),
          SettingsSection(
            title: l10n.language,
            children: [
              _LanguageDropdownTile(
                title: l10n.interfaceLanguage,
                value: _locale,
                subtitle: l10n.selectInterfaceLanguage,
                onChanged: _onLocaleChanged,
              ),
            ],
          ),
          SettingsSection(
            title: l10n.chatBackground,
            children: [
              SettingsActionTile(
                title: _backgroundImagePath.isEmpty
                    ? l10n.selectBackgroundImage
                    : l10n.changeBackgroundImage,
                subtitle: _backgroundImagePath.isEmpty
                    ? l10n.selectBackgroundImageDesc
                    : l10n.currentBackgroundImage,
                icon: CupertinoIcons.photo,
                onTap: _handleSelectBackgroundImage,
                trailing: _backgroundImagePath.isNotEmpty
                    ? AppButton(
                        label: l10n.clear,
                        compact: true,
                        style: AppButtonStyle.destructive,
                        onPressed: _handleClearBackgroundImage,
                      )
                    : null,
              ),
              ValueListenableBuilder<double>(
                valueListenable: _backgroundOpacityNotifier,
                builder: (context, opacity, _) => SettingsSliderTile(
                  title: l10n.backgroundOpacity,
                  value: opacity,
                  min: 0.0,
                  max: 1.0,
                  divisions: 20,
                  decimalPlaces: 2,
                  subtitle: l10n.backgroundOpacityDesc,
                  showValueInRow: true,
                  onChanged: _handleBackgroundOpacityChanged,
                  onChangeEnd: _handleBackgroundOpacityChangeEnd,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildAccentColorTile(BuildContext context, AppLocalizations l10n) {
    final brightness = CupertinoTheme.of(context).brightness ?? Brightness.light;
    final selectedLabel = _accentColorLabel(l10n, _accentColor);

    return LayoutBuilder(
      builder: (context, constraints) {
        final inline = constraints.maxWidth >= 440;
        final dotSize = inline ? 22.0 : 28.0;
        final swatchPadding = inline ? 3.0 : 6.0;
        final swatches = [
          for (final preset in AppAccentColor.values)
            _buildAccentSwatch(
              context,
              preset: preset,
              color: preset.resolve(brightness),
              label: _accentColorLabel(l10n, preset),
              selected: preset == _accentColor,
              size: dotSize,
              hitPadding: swatchPadding,
            ),
        ];

        if (inline) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.accentColor,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTokens.label(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        selectedLabel,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTokens.labelSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < swatches.length; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      swatches[i],
                    ],
                  ],
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.accentColor,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppTokens.label(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.accentColorDesc,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTokens.labelSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    selectedLabel,
                    style: AppTypography.subheadline(
                      context,
                      color: AppTokens.labelSecondary(context),
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: swatches,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAccentSwatch(
    BuildContext context, {
    required AppAccentColor preset,
    required Color color,
    required String label,
    required bool selected,
    required double size,
    double hitPadding = 3.0,
  }) {
    final isDark = AppColors.isDark(context);
    final innerDotSize = size * 0.34;
    return AppPressable(
      key: ValueKey('accent_color_${preset.id}'),
      semanticLabel: label,
      pressedScale: 0.88,
      radius: AppRadius.pill,
      enableHaptic: true,
      padding: EdgeInsets.all(hitPadding),
      hoverColor: color.withValues(alpha: isDark ? 0.22 : 0.14),
      pressedColor: color.withValues(alpha: isDark ? 0.30 : 0.20),
      onPressed: () => _onAccentColorChanged(preset),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: isDark
                ? const Color(0xFFFFFFFF).withValues(alpha: 0.18)
                : const Color(0xFF000000).withValues(alpha: 0.10),
            width: 0.75,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 6,
                    offset: const Offset(0, 1.5),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: AnimatedScale(
            scale: selected ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutBack,
            child: AnimatedOpacity(
              opacity: selected ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 120),
              child: Container(
                width: innerDotSize,
                height: innerDotSize,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: CupertinoColors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageDropdownTile extends StatefulWidget {
  final String title;
  final String value;
  final String? subtitle;
  final ValueChanged<String?>? onChanged;

  const _LanguageDropdownTile({
    required this.title,
    required this.value,
    this.subtitle,
    this.onChanged,
  });

  @override
  State<_LanguageDropdownTile> createState() => _LanguageDropdownTileState();
}

class _LanguageDropdownTileState extends State<_LanguageDropdownTile> {
  final GlassMenuController _menuController = GlassMenuController();

  static const Map<String, String> _options = {
    'zh': '简体中文',
    'en': 'English',
    'ja': '日本語',
    'ko': '한국어',
    'de': 'Deutsch',
    'es': 'Español',
    'fr': 'Français',
    'pt': 'Português',
    'ru': 'Русский',
    'ar': 'العربية',
    'lzh': '文言',
  };

  List<AppPopoverItem> _buildLanguageItems() {
    return [
      for (final entry in _options.entries)
        AppPopoverItem(
          label: entry.value,
          selected: widget.value == entry.key,
          isDividerBefore: entry.key == 'lzh',
          onTap: () => widget.onChanged?.call(entry.key),
        ),
    ];
  }

  Future<void> _pickLanguage() async {
    final l10n = AppLocalizations.of(context)!;
    final useWide = useWideLayout(MediaQuery.sizeOf(context));

    if (useWide) {
      if (_menuController.isOpen) {
        _menuController.close();
      } else {
        _menuController.open();
      }
      return;
    }

    await showAppActionSheet<void>(
      context: context,
      title: widget.title,
      message: widget.subtitle,
      actions: [
        for (final entry in _options.entries)
          AppActionSheetAction(
            isDefault: widget.value == entry.key,
            onPressed: () {
              Navigator.pop(context);
              widget.onChanged?.call(entry.key);
            },
            child: Text(
              entry.value,
              style: TextStyle(
                color: widget.value == entry.key
                    ? AppColors.accent(context)
                    : AppColors.label(context),
              ),
            ),
          ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLabel = _options[widget.value] ?? widget.value;
    final useWide = useWideLayout(MediaQuery.sizeOf(context));

    Widget buildValuePill(VoidCallback? onPressed) {
      return AppPressable(
        onPressed: onPressed,
        radius: AppRadius.pill,
        pressedScale: 0.96,
        backgroundColor: AppColors.fillSoft(context),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              currentLabel,
              style: AppTypography.subheadline(
                context,
                color: AppColors.label(context),
                weight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              CupertinoIcons.chevron_up_chevron_down,
              size: 13.5,
              color: AppColors.labelSecondary(context),
            ),
          ],
        ),
      );
    }

    return AppPressable(
      onPressed: widget.onChanged != null ? _pickLanguage : null,
      pressedScale: 0.992,
      radius: 0,
      enableHaptic: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: AppTypography.body(context).copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    height: 1.32,
                  ),
                ),
                if (widget.subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle!,
                    style: AppTypography.footnote(context)
                        .copyWith(fontSize: 12.5),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (useWide && widget.onChanged != null)
            AppGlassMenu(
              controller: _menuController,
              width: 210,
              alignment: GlassMenuAlignment.topRight,
              items: _buildLanguageItems(),
              triggerBuilder: (_, toggle) => buildValuePill(toggle),
            )
          else
            buildValuePill(widget.onChanged != null ? _pickLanguage : null),
        ],
      ),
    );
  }
}
