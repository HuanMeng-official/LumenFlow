import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/version_service.dart';
import '../utils/app_theme.dart';
import '../widgets/settings/settings_detail_nav_scope.dart';
import '../widgets/settings/settings_navigation_tile.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';
import 'open_source_licenses_screen.dart';

/// 关于页面（原生 Apple 分组列表样式，适配桌面与移动端）。
class AboutScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;

  const AboutScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
  });

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final VersionService _versionService = VersionService();
  late final Future<Map<String, String>> _versionInfo;

  @override
  void initState() {
    super.initState();
    _versionInfo = _versionService.getVersionInfo();
  }

  static const String _developerUrl = 'https://github.com/HuanMeng-official';
  static const String _repositoryUrl =
      'https://github.com/HuanMeng-official/LumenFlow';

  Future<void> _openExternalLink(String rawUrl) async {
    final url = Uri.parse(rawUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _openAllLicenses(BuildContext context, AppLocalizations l10n) {
    final detailNav = SettingsDetailNavScope.maybeOf(context);
    if (widget.embedded && detailNav != null) {
      unawaited(
        detailNav.pushSubPage<void>(
          OpenSourceLicensesScreen(
            embedded: true,
            previousPageTitle: l10n.about,
          ),
          parentTitle: l10n.about,
        ),
      );
      return;
    }

    unawaited(
      Navigator.of(context).push<void>(
        CupertinoPageRoute<void>(
          builder: (_) => OpenSourceLicensesScreen(
            previousPageTitle: l10n.about,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SettingsPageScaffold(
      title: l10n.about,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: FutureBuilder<Map<String, String>>(
        future: _versionInfo,
        builder: (context, snapshot) {
          final version =
              snapshot.data?['version'] ?? VersionService.currentAppVersion;
          final buildDate = snapshot.data?['buildDate'] ?? '';

          return ListView(
            children: [
              _buildAppHeader(context, l10n, version),
              SettingsSection(
                title: l10n.appInfo,
                children: [
                  _buildInfoRow(context, l10n.version, version),
                  if (buildDate.isNotEmpty)
                    _buildInfoRow(context, l10n.buildDate, buildDate),
                  _buildExternalLinkRow(
                    context,
                    l10n.aboutSourceCode,
                    'GitHub',
                    onTap: () => _openExternalLink(_repositoryUrl),
                  ),
                  _buildExternalLinkRow(
                    context,
                    l10n.developer,
                    '幻梦official',
                    onTap: () => _openExternalLink(_developerUrl),
                  ),
                ],
              ),
              SettingsSection(
                title: l10n.features,
                children: [
                  _buildFeatureRow(
                    context,
                    title: l10n.aboutFeatureMultiModel,
                    description: l10n.aboutFeatureMultiModelDesc,
                    icon: CupertinoIcons.chat_bubble_2_fill,
                  ),
                  _buildFeatureRow(
                    context,
                    title: l10n.aboutFeatureOfflineVoice,
                    description: l10n.aboutFeatureOfflineVoiceDesc,
                    icon: CupertinoIcons.waveform,
                  ),
                  _buildFeatureRow(
                    context,
                    title: l10n.aboutFeatureToolsAndImage,
                    description: l10n.aboutFeatureToolsAndImageDesc,
                    icon: CupertinoIcons.wrench_fill,
                  ),
                  _buildFeatureRow(
                    context,
                    title: l10n.aboutFeatureMemoryRoleplay,
                    description: l10n.aboutFeatureMemoryRoleplayDesc,
                    icon: CupertinoIcons.sparkles,
                  ),
                  _buildFeatureRow(
                    context,
                    title: l10n.aboutFeaturePhoneLink,
                    description: l10n.aboutFeaturePhoneLinkDesc,
                    icon: CupertinoIcons.device_phone_portrait,
                  ),
                  _buildFeatureRow(
                    context,
                    title: l10n.aboutFeatureLocalFirst,
                    description: l10n.aboutFeatureLocalFirstDesc,
                    icon: CupertinoIcons.lock_shield_fill,
                  ),
                ],
              ),
              SettingsSection(
                title: l10n.licenses,
                children: [
                  _buildLicenseRow(context, 'Flutter', 'BSD 3-Clause License'),
                  _buildLicenseRow(
                    context,
                    'liquid_glass_widgets',
                    'MIT License',
                  ),
                  _buildLicenseRow(
                    context,
                    'sherpa_onnx',
                    'Apache License 2.0',
                  ),
                  _buildLicenseRow(context, 'sqlite3', 'MIT License'),
                  _buildLicenseRow(
                    context,
                    'flutter_secure_storage',
                    'BSD 3-Clause License',
                  ),
                  _buildLicenseRow(
                    context,
                    'cryptography',
                    'Apache License 2.0',
                  ),
                  _buildLicenseRow(context, 'flutter_svg', 'MIT License'),
                  _buildLicenseRow(context, 'Noto Sans SC', 'SIL OFL 1.1'),
                  SettingsNavigationTile(
                    title: l10n.viewAllLicenses,
                    icon: CupertinoIcons.doc_text,
                    onTap: () => _openAllLicenses(context, l10n),
                  ),
                ],
              ),
              SettingsSection(
                title: l10n.sponsor,
                children: [
                  _buildSponsorRow(context, l10n),
                ],
              ),
              _buildCopyrightFooter(context, l10n),
              const SizedBox(height: 36),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppHeader(
    BuildContext context,
    AppLocalizations l10n,
    String version,
  ) {
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 10),
      child: Column(
        children: [
          DecoratedBox(
            decoration: AppShape.decoration(
              radius: 18,
              side: BorderSide(
                color: AppColors.hairline(context),
                width: 0.5,
              ),
              shadows: [
                BoxShadow(
                  color: AppColors.ambientShadow(context),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: AppSquircleClip(
              radius: 18,
              child: Image.asset(
                'assets/logo.png',
                fit: BoxFit.cover,
                width: 76,
                height: 76,
                errorBuilder: (_, _, _) => Container(
                  width: 76,
                  height: 76,
                  color: AppColors.accentFill(context),
                  child: Icon(
                    CupertinoIcons.chat_bubble_2_fill,
                    size: 36,
                    color: AppColors.accent(context),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.appTitle,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              fontFamilyFallback: fontFallback,
              color: AppColors.label(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.appSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontFamilyFallback: fontFallback,
              color: AppColors.labelSecondary(context),
            ),
          ),
          const SizedBox(height: 10),
          AppBadge(
            label: 'v$version',
            color: AppColors.labelSecondary(context),
            backgroundColor: AppColors.fill(context),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String title, String value) {
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w500,
              fontFamilyFallback: fontFallback,
              color: AppTokens.label(context),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 15,
                fontFamilyFallback: fontFallback,
                color: AppTokens.labelSecondary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExternalLinkRow(
    BuildContext context,
    String title,
    String value, {
    required VoidCallback onTap,
  }) {
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));
    final accent = AppTokens.accent(context);

    return AppPressable(
      onPressed: onTap,
      pressedScale: 0.992,
      radius: 0,
      enableHaptic: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w500,
              fontFamilyFallback: fontFallback,
              color: AppColors.label(context),
            ),
          ),
          const SizedBox(width: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  fontFamilyFallback: fontFallback,
                  color: accent,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                CupertinoIcons.arrow_up_right_square,
                size: 15,
                color: accent,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
  }) {
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: AppShape.decoration(
              radius: 7.5,
              color: AppColors.accentFill(context),
            ),
            child: Icon(icon, size: 15, color: AppColors.accent(context)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    fontFamilyFallback: fontFallback,
                    color: AppTokens.label(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    fontFamilyFallback: fontFallback,
                    color: AppTokens.labelSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLicenseRow(
    BuildContext context,
    String library,
    String license,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              library,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppTokens.label(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              license,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                color: AppTokens.labelSecondary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSponsorRow(BuildContext context, AppLocalizations l10n) {
    final qrSize = math.min(MediaQuery.sizeOf(context).width * 0.45, 200.0);
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Center(
            child: AppCard(
              radius: AppRadius.sm,
              color: CupertinoColors.white,
              padding: const EdgeInsets.all(10),
              child: Image.asset(
                'assets/collection_code.png',
                width: qrSize,
                height: qrSize,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => SizedBox(
                  width: qrSize,
                  height: qrSize,
                  child: const Icon(
                    CupertinoIcons.qrcode,
                    size: 48,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.sponsorDesc,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              fontFamilyFallback: fontFallback,
              color: AppTokens.labelSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyrightFooter(BuildContext context, AppLocalizations l10n) {
    final secondary = AppTokens.labelTertiary(context);
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Column(
        children: [
          Text(
            l10n.copyright,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontFamilyFallback: fontFallback,
              color: secondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.copyrightNotice,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontFamilyFallback: fontFallback,
              color: secondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.copyrightTerms,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontFamilyFallback: fontFallback,
              color: secondary,
            ),
          ),
        ],
      ),
    );
  }
}
