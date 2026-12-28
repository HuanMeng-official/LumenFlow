import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';
import '../../services/user_service.dart';
import '../../widgets/avatar_widget.dart';
import '../../widgets/settings/settings_detail_nav_scope.dart';
import '../../widgets/settings/settings_search_catalog.dart';
import '../advanced_settings_screen.dart';
import '../appearance_settings_screen.dart';
import '../conversation_settings_screen.dart';
import '../phone_link_screen.dart';
import '../providers_models_screen.dart';
import '../tool_management_screen.dart';
import '../user_profile_screen.dart';
import '../voice_settings_screen.dart';

/// 桌面端统一设置分组枚举
enum DesktopSettingsCategory {
  providers,
  conversation,
  appearance,
  profile,
  tools,
  voice,
  phoneLink,
  advanced,
}

class _SettingsNavItem {
  final DesktopSettingsCategory category;
  final IconData icon;
  final Color badgeColor;
  final String label;
  final String? subtitle;

  const _SettingsNavItem({
    required this.category,
    required this.icon,
    required this.badgeColor,
    required this.label,
    this.subtitle,
  });
}

class _SubPageEntry<T> {
  _SubPageEntry(this.page, {this.parentTitle}) : completer = Completer<T?>();

  final Widget page;
  final String? parentTitle;
  final Completer<T?> completer;

  void completeWith(Object? value) {
    if (!completer.isCompleted) {
      completer.complete(value is T ? value : null);
    }
  }
}

/// 桌面端两栏系统设置（macOS 系统设置风格：顶部搜索与个人档案卡 + 3 组语义分区 + 右侧页内返回栈）。
class DesktopSettingsScreen extends StatefulWidget {
  final DesktopSettingsCategory initialCategory;

  /// 是否以内嵌于 showAppModalWindow 模态窗口的方式展示。
  final bool inModal;

  const DesktopSettingsScreen({
    super.key,
    this.initialCategory = DesktopSettingsCategory.providers,
    this.inModal = false,
  });

  @override
  State<DesktopSettingsScreen> createState() => _DesktopSettingsScreenState();
}

class _DesktopSettingsScreenState extends State<DesktopSettingsScreen> {
  final UserService _userService = UserService();
  final TextEditingController _searchController = TextEditingController();
  late DesktopSettingsCategory _selected;
  UserProfile? _userProfile;
  String _searchQuery = '';
  final List<_SubPageEntry<Object?>> _subPages = <_SubPageEntry<Object?>>[];

  @override
  void initState() {
    super.initState();
    _selected = widget.initialCategory;
    UserService.profileNotifier.addListener(_onProfileChanged);
    unawaited(_loadProfile());
  }

  @override
  void dispose() {
    UserService.profileNotifier.removeListener(_onProfileChanged);
    _searchController.dispose();
    _clearSubPages();
    super.dispose();
  }

  void _onProfileChanged() {
    final updated = UserService.profileNotifier.value;
    if (!mounted || updated == null) return;
    setState(() => _userProfile = updated);
  }

  Future<void> _loadProfile() async {
    final profile = await _userService.getUserProfile();
    if (!mounted) return;
    setState(() => _userProfile = profile);
  }

  void _clearSubPages() {
    for (final entry in _subPages) {
      entry.completeWith(null);
    }
    _subPages.clear();
  }

  void _selectCategory(DesktopSettingsCategory category) {
    if (_selected == category && _subPages.isEmpty) return;
    setState(() {
      _clearSubPages();
      _selected = category;
    });
  }

  Future<T?> _pushSubPage<T>(Widget page, {String? parentTitle}) {
    final entry = _SubPageEntry<T>(page, parentTitle: parentTitle);
    setState(() => _subPages.add(entry));
    return entry.completer.future;
  }

  void _popSubPage<T>([T? result]) {
    if (_subPages.isEmpty) return;
    setState(() {
      final popped = _subPages.removeLast();
      popped.completeWith(result);
    });
  }

  String _categoryTitle(DesktopSettingsCategory category, AppLocalizations l10n) {
    switch (category) {
      case DesktopSettingsCategory.providers:
        return l10n.providersAndModels;
      case DesktopSettingsCategory.conversation:
        return l10n.conversationAndMemory;
      case DesktopSettingsCategory.appearance:
        return l10n.appearanceAndLanguage;
      case DesktopSettingsCategory.profile:
        return l10n.userProfile;
      case DesktopSettingsCategory.tools:
        return l10n.toolManagement;
      case DesktopSettingsCategory.voice:
        return l10n.voiceSettingsTitle;
      case DesktopSettingsCategory.phoneLink:
        return l10n.phoneLinkTitle;
      case DesktopSettingsCategory.advanced:
        return l10n.notificationsDataAbout;
    }
  }

  DesktopSettingsCategory _categoryFromId(SettingsCategoryId id) {
    switch (id) {
      case SettingsCategoryId.profile:
        return DesktopSettingsCategory.profile;
      case SettingsCategoryId.providers:
        return DesktopSettingsCategory.providers;
      case SettingsCategoryId.conversation:
        return DesktopSettingsCategory.conversation;
      case SettingsCategoryId.tools:
        return DesktopSettingsCategory.tools;
      case SettingsCategoryId.voice:
        return DesktopSettingsCategory.voice;
      case SettingsCategoryId.appearance:
        return DesktopSettingsCategory.appearance;
      case SettingsCategoryId.phoneLink:
        return DesktopSettingsCategory.phoneLink;
      case SettingsCategoryId.advanced:
        return DesktopSettingsCategory.advanced;
    }
  }

  List<List<_SettingsNavItem>> _buildNavGroups(AppLocalizations l10n) => [
    // 第 1 组：AI 核心能力
    [
      _SettingsNavItem(
        category: DesktopSettingsCategory.providers,
        icon: CupertinoIcons.cube_box,
        badgeColor: const Color(0xFF007AFF),
        label: l10n.providersAndModels,
      ),
      _SettingsNavItem(
        category: DesktopSettingsCategory.conversation,
        icon: CupertinoIcons.chat_bubble_2,
        badgeColor: const Color(0xFF34C759),
        label: l10n.conversationAndMemory,
      ),
      _SettingsNavItem(
        category: DesktopSettingsCategory.tools,
        icon: CupertinoIcons.wrench,
        badgeColor: const Color(0xFFFF9500),
        label: l10n.toolManagement,
      ),
      _SettingsNavItem(
        category: DesktopSettingsCategory.voice,
        icon: CupertinoIcons.waveform,
        badgeColor: const Color(0xFFFF2D55),
        label: l10n.voiceSettingsTitle,
      ),
    ],
    // 第 2 组：体验与互联
    [
      _SettingsNavItem(
        category: DesktopSettingsCategory.appearance,
        icon: CupertinoIcons.paintbrush,
        badgeColor: const Color(0xFF5856D6),
        label: l10n.appearanceAndLanguage,
      ),
      _SettingsNavItem(
        category: DesktopSettingsCategory.phoneLink,
        icon: CupertinoIcons.device_phone_portrait,
        badgeColor: const Color(0xFF30B0C7),
        label: l10n.phoneLinkTitle,
      ),
    ],
    // 第 3 组：系统与数据
    [
      _SettingsNavItem(
        category: DesktopSettingsCategory.advanced,
        icon: CupertinoIcons.info_circle,
        badgeColor: const Color(0xFF8E8E93),
        label: l10n.notificationsDataAbout,
      ),
    ],
  ];

  Widget _buildRootDetailScreen() {
    switch (_selected) {
      case DesktopSettingsCategory.providers:
        return const ProvidersModelsScreen(
          key: ValueKey('providers'),
          embedded: true,
        );
      case DesktopSettingsCategory.conversation:
        return const ConversationSettingsScreen(
          key: ValueKey('conversation'),
          embedded: true,
        );
      case DesktopSettingsCategory.appearance:
        return const AppearanceSettingsScreen(
          key: ValueKey('appearance'),
          embedded: true,
        );
      case DesktopSettingsCategory.profile:
        return const UserProfileScreen(
          key: ValueKey('profile'),
          embedded: true,
        );
      case DesktopSettingsCategory.tools:
        return const ToolManagementScreen(
          key: ValueKey('tools'),
          embedded: true,
        );
      case DesktopSettingsCategory.voice:
        return const VoiceSettingsScreen(
          key: ValueKey('voice'),
          embedded: true,
        );
      case DesktopSettingsCategory.phoneLink:
        return const PhoneLinkScreen(
          key: ValueKey('phone_link'),
          embedded: true,
        );
      case DesktopSettingsCategory.advanced:
        return const AdvancedSettingsScreen(
          key: ValueKey('advanced'),
          embedded: true,
        );
    }
  }

  Widget _buildProfileHeaderCard(
    BuildContext context,
    AppLocalizations l10n, {
    required Color pillColor,
    required Color hoverColor,
  }) {
    final profile = _userProfile;
    final isSelected = _selected == DesktopSettingsCategory.profile;
    final displayName = (profile?.username.isNotEmpty ?? false)
        ? profile!.username
        : l10n.userProfile;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppPressable(
        onPressed: () => _selectCategory(DesktopSettingsCategory.profile),
        radius: 14,
        pressedScale: 0.985,
        backgroundColor: isSelected ? pillColor : CupertinoColors.transparent,
        hoverColor: isSelected ? CupertinoColors.transparent : hoverColor,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            if (profile != null)
              AvatarWidget(userProfile: profile, size: 38)
            else
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.fill(context),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.person_fill,
                  size: 19,
                  color: AppColors.labelSecondary(context),
                ),
              ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.subheadline(
                      context,
                      color: AppColors.label(context),
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    l10n.userProfile,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption(
                      context,
                      color: AppColors.labelSecondary(context),
                    ).copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavRow(
    BuildContext context,
    _SettingsNavItem item, {
    required bool isSelected,
    required Color pillColor,
    required Color hoverColor,
  }) {
    return SizedBox(
      height: item.subtitle != null ? 52.0 : 42.0,
      child: AppPressable(
        onPressed: () => _selectCategory(item.category),
        radius: AppRadius.pill,
        pressedScale: 0.98,
        backgroundColor: isSelected ? pillColor : CupertinoColors.transparent,
        hoverColor: isSelected ? CupertinoColors.transparent : hoverColor,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: AppShape.decoration(
                radius: 7.5,
                color: item.badgeColor,
                shadows: [
                  BoxShadow(
                    color: item.badgeColor.withValues(alpha: 0.24),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                item.icon,
                size: 14,
                color: CupertinoColors.white,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.subheadline(
                      context,
                      color: AppColors.label(context),
                      weight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (item.subtitle != null && item.subtitle!.isNotEmpty)
                    Text(
                      item.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(
                        context,
                        color: AppColors.labelSecondary(context),
                      ).copyWith(fontSize: 11),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarNavContent(
    BuildContext context,
    AppLocalizations l10n, {
    required Color pillColor,
    required Color hoverColor,
  }) {
    final isSearching = _searchQuery.trim().isNotEmpty;
    if (isSearching) {
      final catalog = buildSettingsSearchCatalog(l10n);
      final matches = <_SettingsNavItem>[];
      for (final entry in catalog) {
        final reason = entry.matchReason(_searchQuery);
        if (reason != null) {
          matches.add(
            _SettingsNavItem(
              category: _categoryFromId(entry.category),
              icon: entry.icon,
              badgeColor: entry.badgeColor,
              label: entry.title,
              subtitle: reason.isNotEmpty ? reason : null,
            ),
          );
        }
      }
      if (matches.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          child: Text(
            l10n.settingsSearchNoResults,
            textAlign: TextAlign.center,
            style: AppTypography.footnote(
              context,
              color: AppColors.labelSecondary(context),
            ),
          ),
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < matches.length; i++) ...[
            if (i > 0) const SizedBox(height: 3),
            _buildNavRow(
              context,
              matches[i],
              isSelected: matches[i].category == _selected,
              pillColor: pillColor,
              hoverColor: hoverColor,
            ),
          ],
        ],
      );
    }

    final groups = _buildNavGroups(l10n);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildProfileHeaderCard(
          context,
          l10n,
          pillColor: pillColor,
          hoverColor: hoverColor,
        ),
        for (var g = 0; g < groups.length; g++) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Container(
              height: 0.5,
              color: AppColors.hairline(context),
            ),
          ),
          for (var i = 0; i < groups[g].length; i++) ...[
            if (i > 0) const SizedBox(height: 3),
            _buildNavRow(
              context,
              groups[g][i],
              isSelected: groups[g][i].category == _selected,
              pillColor: pillColor,
              hoverColor: hoverColor,
            ),
          ],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduced = AppMotion.reduced(context);
    final isDark = AppColors.isDark(context);
    final pillColor = isDark
        ? const Color(0x22FFFFFF)
        : const Color(0x16000000);
    final hoverColor = isDark
        ? const Color(0x12FFFFFF)
        : const Color(0x0B000000);

    final sidebarInner = SafeArea(
      right: false,
      top: !widget.inModal,
      bottom: !widget.inModal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              widget.inModal ? 16 : 12,
              widget.inModal ? 16 : 12,
              14,
              8,
            ),
            child: Row(
              children: [
                if (!widget.inModal) ...[
                  AppButton(
                    icon: CupertinoIcons.back,
                    iconSize: 18,
                    compact: true,
                    tintColor: AppColors.accent(context),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    l10n.settings,
                    style: AppTypography.title2(context).copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: AppSearchBar(
              controller: _searchController,
              placeholder: l10n.settingsSearchPlaceholder,
              height: 32,
              fontSize: 13.5,
              elevated: false,
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 14),
              child: _buildSidebarNavContent(
                context,
                l10n,
                pillColor: pillColor,
                hoverColor: hoverColor,
              ),
            ),
          ),
        ],
      ),
    );

    final body = Row(
      children: [
        if (widget.inModal)
          SizedBox(
            width: 236,
            child: ColoredBox(
              color: isDark
                  ? const Color(0xFF14151B).withValues(alpha: 0.28)
                  : const Color(0xFFFFFFFF).withValues(alpha: 0.22),
              child: sidebarInner,
            ),
          )
        else
          Container(
            width: 232,
            color: AppColors.sidebarOpaque(context),
            child: sidebarInner,
          ),
        Container(
          width: 0.5,
          color: AppColors.hairline(context),
        ),
        Expanded(
          child: SettingsDetailNavScope(
            pushSubPage: _pushSubPage,
            popSubPage: _popSubPage,
            canPopSubPage: _subPages.isNotEmpty,
            parentBreadcrumbTitle: _subPages.isEmpty
                ? null
                : (_subPages.last.parentTitle ??
                      _categoryTitle(_selected, l10n)),
            child: AppGlassScope(
              enabled: false,
              child: ColoredBox(
                color: AppColors.groupedCanvas(context),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Offstage(
                      offstage: _subPages.isNotEmpty,
                      child: AnimatedSwitcher(
                        duration: reduced
                            ? AppMotion.reducedDuration
                            : const Duration(milliseconds: 200),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                        child: _buildRootDetailScreen(),
                      ),
                    ),
                    if (_subPages.isNotEmpty)
                      Positioned.fill(
                        child: KeyedSubtree(
                          key: ValueKey(
                            'subpage_${_subPages.length}_${_subPages.last.page.runtimeType}',
                          ),
                          child: _subPages.last.page,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.inModal) {
      return body;
    }

    return CupertinoPageScaffold(
      backgroundColor: AppColors.groupedCanvas(context),
      child: body,
    );
  }
}
