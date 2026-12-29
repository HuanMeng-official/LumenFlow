import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show SelectableText;

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_theme.dart';
import '../widgets/settings/settings_detail_nav_scope.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';

class _PackageLicenseGroup {
  const _PackageLicenseGroup({
    required this.packageName,
    required this.licenseTexts,
  });

  final String packageName;
  final List<String> licenseTexts;
}

/// 完整开源许可浏览页（动态读取 Flutter LicenseRegistry 及内置字体 OFL 许可）。
class OpenSourceLicensesScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;

  const OpenSourceLicensesScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
  });

  @override
  State<OpenSourceLicensesScreen> createState() =>
      _OpenSourceLicensesScreenState();
}

class _OpenSourceLicensesScreenState extends State<OpenSourceLicensesScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final Future<List<_PackageLicenseGroup>> _licensesFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _licensesFuture = _loadLicenseGroups();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<_PackageLicenseGroup>> _loadLicenseGroups() async {
    final grouped = <String, Set<String>>{};

    await for (final entry in LicenseRegistry.licenses) {
      final text = _formatLicenseEntry(entry);
      if (text.isEmpty) continue;
      for (final pkg in entry.packages) {
        final name = pkg.trim();
        if (name.isEmpty) continue;
        grouped.putIfAbsent(name, () => <String>{}).add(text);
      }
    }

    try {
      final oflText = (await rootBundle.loadString('assets/fonts/OFL.txt'))
          .trim();
      if (oflText.isNotEmpty) {
        grouped.putIfAbsent('Noto Sans SC', () => <String>{}).add(oflText);
      }
    } catch (_) {
      // 字体许可文本在极简测试环境中可能未打包，静默忽略。
    }

    final result =
        grouped.entries
            .map(
              (entry) => _PackageLicenseGroup(
                packageName: entry.key,
                licenseTexts: entry.value.toList(growable: false),
              ),
            )
            .toList()
          ..sort(
            (a, b) => a.packageName.toLowerCase().compareTo(
              b.packageName.toLowerCase(),
            ),
          );
    return result;
  }

  String _formatLicenseEntry(LicenseEntry entry) {
    final buffer = StringBuffer();
    var first = true;
    for (final paragraph in entry.paragraphs) {
      final text = paragraph.text.trim();
      if (text.isEmpty) continue;
      if (!first) {
        buffer.write('\n\n');
      }
      first = false;
      if (paragraph.indent > 0) {
        buffer.write('  ' * paragraph.indent);
      }
      buffer.write(text);
    }
    return buffer.toString();
  }

  void _openPackageDetail(
    BuildContext context,
    _PackageLicenseGroup group,
    AppLocalizations l10n,
  ) {
    FocusManager.instance.primaryFocus?.unfocus();
    final detailNav = SettingsDetailNavScope.maybeOf(context);
    if (widget.embedded && detailNav != null) {
      unawaited(
        detailNav.pushSubPage<void>(
          _PackageLicenseDetailScreen(
            packageName: group.packageName,
            licenseTexts: group.licenseTexts,
            embedded: true,
            previousPageTitle: l10n.licenses,
          ),
          parentTitle: l10n.licenses,
        ),
      );
      return;
    }

    unawaited(
      Navigator.of(context).push<void>(
        CupertinoPageRoute<void>(
          builder: (_) => _PackageLicenseDetailScreen(
            packageName: group.packageName,
            licenseTexts: group.licenseTexts,
            previousPageTitle: l10n.licenses,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fontFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );

    return SettingsPageScaffold(
      title: l10n.licenses,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: FutureBuilder<List<_PackageLicenseGroup>>(
        future: _licensesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: AppLoadingIndicator(size: 24));
          }

          final allGroups = snapshot.data ?? const <_PackageLicenseGroup>[];
          final normalizedQuery = _query.trim().toLowerCase();
          final filteredGroups = normalizedQuery.isEmpty
              ? allGroups
              : allGroups
                    .where(
                      (g) => g.packageName.toLowerCase().contains(
                        normalizedQuery,
                      ),
                    )
                    .toList(growable: false);

          return ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: AppSearchBar(
                  controller: _searchController,
                  placeholder: l10n.searchLicensesPlaceholder,
                  fontFamilyFallback: fontFallback,
                  onChanged: (value) {
                    if (value != _query) {
                      setState(() => _query = value);
                    }
                  },
                ),
              ),
              if (filteredGroups.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 48,
                  ),
                  child: Center(
                    child: Text(
                      l10n.noMatchingLicenses,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontFamilyFallback: fontFallback,
                        color: AppTokens.labelSecondary(context),
                      ),
                    ),
                  ),
                )
              else
                SettingsSection(
                  title: '',
                  children: [
                    for (final group in filteredGroups)
                      AppPressable(
                        onPressed: () =>
                            _openPackageDetail(context, group, l10n),
                        pressedScale: 0.992,
                        radius: 0,
                        enableHaptic: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                group.packageName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  fontFamilyFallback: fontFallback,
                                  color: AppTokens.label(context),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              l10n.licenseEntryCount(group.licenseTexts.length),
                              style: TextStyle(
                                fontSize: 13,
                                fontFamilyFallback: fontFallback,
                                color: AppTokens.labelSecondary(context),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              CupertinoIcons.chevron_right,
                              size: 14,
                              color: AppColors.labelTertiary(context),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 36),
            ],
          );
        },
      ),
    );
  }
}

class _PackageLicenseDetailScreen extends StatelessWidget {
  const _PackageLicenseDetailScreen({
    required this.packageName,
    required this.licenseTexts,
    this.embedded = false,
    this.previousPageTitle,
  });

  final String packageName;
  final List<String> licenseTexts;
  final bool embedded;
  final String? previousPageTitle;

  @override
  Widget build(BuildContext context) {
    final fontFallback = cjkFontFallbackForLocale(
      Localizations.maybeLocaleOf(context),
    );

    return SettingsPageScaffold(
      title: packageName,
      previousPageTitle: previousPageTitle,
      embedded: embedded,
      child: ListView(
        children: [
          for (var i = 0; i < licenseTexts.length; i++)
            SettingsSection(
              title: licenseTexts.length > 1 ? '#${i + 1}' : '',
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(
                    licenseTexts[i],
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      fontFamilyFallback: fontFallback,
                      color: AppTokens.label(context),
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 36),
        ],
      ),
    );
  }
}
