import 'package:cupertino_ui/cupertino_ui.dart';

import '../../ai/tools/web_search_config.dart';
import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/platform_utils.dart';
import 'settings_detail_nav_scope.dart';
import 'settings_page_scaffold.dart';

/// 弹出网页搜索多引擎配置窗口（桌面双栏设置内压入页内返回栈，独立桌面端弹窗，移动端全屏路由页）。
Future<WebSearchConfig?> showWebSearchConfigPicker(
  BuildContext context, {
  required WebSearchConfig initialConfig,
}) {
  final l10n = AppLocalizations.of(context)!;
  final detailNav = SettingsDetailNavScope.maybeOf(context);
  if (detailNav != null) {
    return detailNav.pushSubPage<WebSearchConfig>(
      SettingsPageScaffold(
        title: l10n.webSearchSettingsTitle,
        embedded: true,
        child: _WebSearchConfigContent(
          initialConfig: initialConfig,
          showHeader: false,
          embeddedInPage: true,
          onSaved: (config) => detailNav.popSubPage<WebSearchConfig>(config),
          onCancelled: () => detailNav.popSubPage<WebSearchConfig>(),
        ),
      ),
      parentTitle: l10n.toolManagement,
    );
  }

  final isWide = useWideLayout(MediaQuery.sizeOf(context));
  if (isWide) {
    return showAppModalWindow<WebSearchConfig>(
      context: context,
      title: l10n.webSearchSettingsTitle,
      maxWidth: 520,
      maxHeight: 600,
      builder: (modalContext) => _WebSearchConfigContent(
        initialConfig: initialConfig,
        showHeader: false,
      ),
    );
  }
  return Navigator.of(context, rootNavigator: true).push<WebSearchConfig>(
    CupertinoPageRoute<WebSearchConfig>(
      builder: (_) => SettingsPageScaffold(
        title: l10n.webSearchSettingsTitle,
        child: _WebSearchConfigContent(
          initialConfig: initialConfig,
          showHeader: false,
          embeddedInPage: true,
          fullScreenPage: true,
        ),
      ),
    ),
  );
}

class _WebSearchConfigContent extends StatefulWidget {
  const _WebSearchConfigContent({
    required this.initialConfig,
    required this.showHeader,
    this.embeddedInPage = false,
    this.fullScreenPage = false,
    this.onSaved,
    this.onCancelled,
  });

  final WebSearchConfig initialConfig;
  final bool showHeader;
  final bool embeddedInPage;
  final bool fullScreenPage;
  final ValueChanged<WebSearchConfig>? onSaved;
  final VoidCallback? onCancelled;

  @override
  State<_WebSearchConfigContent> createState() =>
      _WebSearchConfigContentState();
}

class _WebSearchConfigContentState extends State<_WebSearchConfigContent> {
  late Set<WebSearchEngineType> _enabledEngines;
  late Map<WebSearchEngineType, TextEditingController> _apiKeyControllers;
  late TextEditingController _googleCxController;
  late TextEditingController _searxngUrlController;
  final Set<WebSearchEngineType> _expandedApiEngines = {};
  final Set<WebSearchEngineType> _revealedApiKeys = {};
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _enabledEngines = Set<WebSearchEngineType>.from(
      widget.initialConfig.enabledEngines,
    );
    _apiKeyControllers = {
      for (final engine in WebSearchEngineType.apiEngines)
        if (engine.requiresApiKey)
          engine: TextEditingController(
            text: widget.initialConfig.apiKeyFor(engine),
          ),
    };
    _googleCxController = TextEditingController(
      text: widget.initialConfig.googleCseCx,
    );
    _searxngUrlController = TextEditingController(
      text: widget.initialConfig.searxngBaseUrl,
    );

    // 默认展开当前已启用但尚未配置完备的 API 引擎，便于用户立即补全。
    for (final engine in WebSearchEngineType.apiEngines) {
      if (_enabledEngines.contains(engine) &&
          !widget.initialConfig.isEngineConfigured(engine)) {
        _expandedApiEngines.add(engine);
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _apiKeyControllers.values) {
      controller.dispose();
    }
    _googleCxController.dispose();
    _searxngUrlController.dispose();
    super.dispose();
  }

  WebSearchConfig _buildDraftConfig() {
    final keys = <String, String>{};
    for (final entry in _apiKeyControllers.entries) {
      final trimmed = entry.value.text.trim();
      if (trimmed.isNotEmpty) {
        keys[entry.key.id] = trimmed;
      }
    }
    return WebSearchConfig(
      enabledEngines: Set<WebSearchEngineType>.unmodifiable(_enabledEngines),
      apiKeys: Map<String, String>.unmodifiable(keys),
      googleCseCx: _googleCxController.text.trim(),
      searxngBaseUrl: _searxngUrlController.text.trim(),
    );
  }

  String _engineTitle(AppLocalizations l10n, WebSearchEngineType engine) {
    switch (engine) {
      case WebSearchEngineType.baidu:
        return l10n.webSearchEngineBaiduName;
      case WebSearchEngineType.sogou:
        return l10n.webSearchEngineSogouName;
      case WebSearchEngineType.bocha:
        return l10n.webSearchEngineBochaName;
      default:
        return engine.displayName;
    }
  }

  String _engineDesc(AppLocalizations l10n, WebSearchEngineType engine) {
    switch (engine) {
      case WebSearchEngineType.bing:
        return l10n.webSearchEngineBingDesc;
      case WebSearchEngineType.baidu:
        return l10n.webSearchEngineBaiduDesc;
      case WebSearchEngineType.duckduckgo:
        return l10n.webSearchEngineDuckDuckGoDesc;
      case WebSearchEngineType.yahoo:
        return l10n.webSearchEngineYahooDesc;
      case WebSearchEngineType.sogou:
        return l10n.webSearchEngineSogouDesc;
      case WebSearchEngineType.wikipedia:
        return l10n.webSearchEngineWikipediaDesc;
      case WebSearchEngineType.googleCse:
        return l10n.webSearchEngineGoogleCseDesc;
      case WebSearchEngineType.serper:
        return l10n.webSearchEngineSerperDesc;
      case WebSearchEngineType.tavily:
        return l10n.webSearchEngineTavilyDesc;
      case WebSearchEngineType.brave:
        return l10n.webSearchEngineBraveDesc;
      case WebSearchEngineType.exa:
        return l10n.webSearchEngineExaDesc;
      case WebSearchEngineType.bocha:
        return l10n.webSearchEngineBochaDesc;
      case WebSearchEngineType.keenable:
        return l10n.webSearchEngineKeenableDesc;
      case WebSearchEngineType.searxng:
        return l10n.webSearchEngineSearxngDesc;
    }
  }

  void _onSave() {
    final l10n = AppLocalizations.of(context)!;
    final draft = _buildDraftConfig();
    if (draft.effectiveEnabledEngines.isEmpty) {
      setState(() {
        _validationError = l10n.webSearchAtLeastOneEngine;
      });
      return;
    }
    final onSaved = widget.onSaved;
    if (onSaved != null) {
      onSaved(draft);
    } else {
      Navigator.of(context).pop(draft);
    }
  }

  void _onCancel() {
    final onCancelled = widget.onCancelled;
    if (onCancelled != null) {
      onCancelled();
    } else {
      Navigator.of(context).pop();
    }
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 8),
      child: Text(
        label,
        style: AppTypography.footnote(
          context,
          color: AppColors.labelSecondary(context),
        ).copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildCardGroup(BuildContext context, List<Widget> rows) {
    return Container(
      decoration: AppShape.decoration(
        radius: AppRadius.md,
        color: AppColors.surface(context),
        side: BorderSide(color: AppColors.hairline(context), width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              rows[i],
              if (i < rows.length - 1)
                Container(
                  height: 0.5,
                  margin: const EdgeInsets.only(left: 14),
                  color: AppColors.hairline(context),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDirectEngineRow(
    BuildContext context,
    AppLocalizations l10n,
    WebSearchEngineType engine,
  ) {
    final enabled = _enabledEngines.contains(engine);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _engineTitle(l10n, engine),
                  style: AppTypography.body(context).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _engineDesc(l10n, engine),
                  style: AppTypography.footnote(
                    context,
                    color: AppColors.labelSecondary(context),
                  ).copyWith(fontSize: 12.5, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AppToggle(
            value: enabled,
            onChanged: (value) {
              setState(() {
                _validationError = null;
                if (value) {
                  _enabledEngines.add(engine);
                } else {
                  _enabledEngines.remove(engine);
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildApiEngineRow(
    BuildContext context,
    AppLocalizations l10n,
    WebSearchEngineType engine,
    WebSearchConfig draft,
  ) {
    final enabled = _enabledEngines.contains(engine);
    final configured = draft.isEngineConfigured(engine);
    final expanded = _expandedApiEngines.contains(engine);
    final accent = AppColors.accent(context);

    final badgeColor = configured
        ? AppColors.green(context)
        : AppColors.labelTertiary(context);
    final badgeText = configured
        ? l10n.webSearchEngineConfigured
        : l10n.webSearchEngineNeedsConfig;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      if (expanded) {
                        _expandedApiEngines.remove(engine);
                      } else {
                        _expandedApiEngines.add(engine);
                      }
                    });
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              _engineTitle(l10n, engine),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body(context).copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                height: 1.25,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              color: badgeColor.withValues(alpha: 0.12),
                            ),
                            child: Text(
                              badgeText,
                              style: AppTypography.caption(
                                context,
                                color: badgeColor,
                              ).copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            expanded
                                ? CupertinoIcons.chevron_up
                                : CupertinoIcons.chevron_down,
                            size: 13,
                            color: AppColors.labelTertiary(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _engineDesc(l10n, engine),
                        style: AppTypography.footnote(
                          context,
                          color: AppColors.labelSecondary(context),
                        ).copyWith(fontSize: 12.5, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AppToggle(
                value: enabled,
                onChanged: (value) {
                  setState(() {
                    _validationError = null;
                    if (value) {
                      _enabledEngines.add(engine);
                      if (!configured) {
                        _expandedApiEngines.add(engine);
                      }
                    } else {
                      _enabledEngines.remove(engine);
                    }
                  });
                },
              ),
            ],
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (engine.requiresApiKey) ...[
                  _buildFieldLabel(context, l10n.webSearchApiKeyLabel),
                  const SizedBox(height: 6),
                  _buildInputField(
                    context,
                    controller: _apiKeyControllers[engine]!,
                    placeholder: l10n.webSearchApiKeyPlaceholder,
                    obscureText: !_revealedApiKeys.contains(engine),
                    suffix: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() {
                          if (_revealedApiKeys.contains(engine)) {
                            _revealedApiKeys.remove(engine);
                          } else {
                            _revealedApiKeys.add(engine);
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(
                          _revealedApiKeys.contains(engine)
                              ? CupertinoIcons.eye_slash
                              : CupertinoIcons.eye,
                          size: 16,
                          color: accent.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                  ),
                ],
                if (engine == WebSearchEngineType.googleCse) ...[
                  const SizedBox(height: 10),
                  _buildFieldLabel(context, l10n.webSearchGoogleCxLabel),
                  const SizedBox(height: 6),
                  _buildInputField(
                    context,
                    controller: _googleCxController,
                    placeholder: l10n.webSearchGoogleCxPlaceholder,
                  ),
                ],
                if (engine == WebSearchEngineType.searxng) ...[
                  _buildFieldLabel(context, l10n.webSearchSearxngUrlLabel),
                  const SizedBox(height: 6),
                  _buildInputField(
                    context,
                    controller: _searxngUrlController,
                    placeholder: l10n.webSearchSearxngUrlPlaceholder,
                    keyboardType: TextInputType.url,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildFieldLabel(BuildContext context, String text) {
    return Text(
      text,
      style: AppTypography.caption(
        context,
        color: AppColors.labelSecondary(context),
      ).copyWith(fontSize: 12, fontWeight: FontWeight.w500),
    );
  }

  Widget _buildInputField(
    BuildContext context, {
    required TextEditingController controller,
    required String placeholder,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffix,
  }) {
    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      obscureText: obscureText,
      keyboardType: keyboardType,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: (_) => setState(() => _validationError = null),
      style: AppTypography.body(context).copyWith(fontSize: 14),
      placeholderStyle: AppTypography.body(
        context,
        color: AppColors.labelTertiary(context),
      ).copyWith(fontSize: 13.5),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      suffix: suffix,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        color: AppColors.fillSoft(context),
        border: Border.all(
          color: AppColors.hairline(context),
          width: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = _buildDraftConfig();
    final keyboardInset = widget.fullScreenPage
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0.0;
    final safeBottom = (widget.showHeader || widget.fullScreenPage)
        ? MediaQuery.paddingOf(context).bottom
        : 0.0;
    final effectiveBottomInset =
        keyboardInset > safeBottom ? keyboardInset : safeBottom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeader)
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.hairline(context),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.webSearchSettingsTitle,
                    style: AppTypography.headline(context),
                  ),
                ),
                AppButton(
                  icon: CupertinoIcons.xmark,
                  iconSize: 15,
                  compact: true,
                  style: AppButtonStyle.glass,
                  radius: AppRadius.pill,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              20,
              (widget.embeddedInPage ? MediaQuery.paddingOf(context).top : 0) +
                  16,
              20,
              16,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSectionLabel(
                      context,
                      l10n.webSearchDirectEnginesSection,
                    ),
                    _buildCardGroup(context, [
                      for (final engine in WebSearchEngineType.directEngines)
                        _buildDirectEngineRow(context, l10n, engine),
                    ]),
                    const SizedBox(height: 18),
                    _buildSectionLabel(
                      context,
                      l10n.webSearchApiEnginesSection,
                    ),
                    _buildCardGroup(context, [
                      for (final engine in WebSearchEngineType.apiEngines)
                        _buildApiEngineRow(context, l10n, engine, draft),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.fromLTRB(20, 10, 20, 14 + effectiveBottomInset),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: AppColors.hairline(context),
                width: 0.5,
              ),
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_validationError != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _validationError!,
                        style: AppTypography.footnote(
                          context,
                          color: AppColors.red(context),
                        ),
                      ),
                    ),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppButton(
                        label: l10n.cancel,
                        style: AppButtonStyle.glass,
                        onPressed: _onCancel,
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: l10n.save,
                        style: AppButtonStyle.tinted,
                        onPressed: _onSave,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
