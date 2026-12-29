import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/conversation.dart';
import '../services/conversation_service.dart';
import '../services/preset_repository.dart';
import '../utils/app_theme.dart';
import '../utils/file_save_utils.dart';
import '../utils/import_file_picker.dart';
import '../utils/lumenflow_error_messages.dart';
import '../utils/platform_utils.dart';

/// 桌面侧栏统一顶栏向会话列表分派操作（导入、刷新）的控制器。
class ConversationListController {
  Object? _owner;
  Future<void> Function()? _importConversation;
  Future<void> Function()? _createNewConversation;

  void attach({
    required Object owner,
    required Future<void> Function() importConversation,
    required Future<void> Function() createNewConversation,
  }) {
    _owner = owner;
    _importConversation = importConversation;
    _createNewConversation = createNewConversation;
  }

  void detach(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _importConversation = null;
    _createNewConversation = null;
  }

  Future<void> importConversation() =>
      _importConversation?.call() ?? Future.value();

  Future<void> createNewConversation() =>
      _createNewConversation?.call() ?? Future.value();
}

class ConversationListScreen extends StatefulWidget {
  final void Function(String? conversationId) onConversationSelected;
  final Future<void> Function(String conversationId)? onBeforeDeleteConversation;
  final bool embedded;
  final bool compact;
  final bool isRootTab;
  final bool showEmbeddedHeader;
  final int refreshToken;
  final String? selectedConversationId;
  final ConversationService? service;
  final ConversationListController? controller;

  const ConversationListScreen({
    super.key,
    required this.onConversationSelected,
    this.onBeforeDeleteConversation,
    this.embedded = false,
    this.compact = false,
    this.isRootTab = false,
    this.showEmbeddedHeader = true,
    this.refreshToken = 0,
    this.selectedConversationId,
    this.service,
    this.controller,
  });

  @override
  State<ConversationListScreen> createState() => _ConversationListScreenState();
}

class _ConversationListScreenState extends State<ConversationListScreen> {
  late final ConversationService _conversationService;
  List<Conversation> _conversations = [];
  String? _currentConversationId;
  bool _isLoading = true;
  bool _isSelecting = false; // 防止重复选择对话
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Timer? _searchTimer;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _conversationService = widget.service ?? ConversationService();
    widget.controller?.attach(
      owner: this,
      importConversation: _importConversation,
      createNewConversation: _createNewConversation,
    );
    _loadConversations();
  }

  @override
  void didUpdateWidget(covariant ConversationListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(this);
      widget.controller?.attach(
        owner: this,
        importConversation: _importConversation,
        createNewConversation: _createNewConversation,
      );
    }
    if (oldWidget.refreshToken != widget.refreshToken) {
      _loadConversations();
    }
  }

  @override
  void dispose() {
    widget.controller?.detach(this);
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadConversations({bool forceReload = false}) async {
    final generation = ++_loadGeneration;
    final query = _searchQuery.trim();
    final conversations = query.isEmpty
        ? await _conversationService.loadConversations(forceReload: forceReload)
        : await _conversationService.searchConversations(query);
    final currentId = await _conversationService.getCurrentConversationId();

    if (!mounted || generation != _loadGeneration) return;
    setState(() {
      _conversations = conversations;
      _currentConversationId = currentId;
      _isLoading = false;
    });
  }

  void _onSearchChanged(String value) {
    final query = value.trim();
    if (query == _searchQuery) return;
    _searchTimer?.cancel();

    setState(() {
      _searchQuery = query;
    });

    if (query.isEmpty) {
      _loadConversations();
      return;
    }

    _searchTimer = Timer(const Duration(milliseconds: 250), _loadConversations);
  }

  Future<void> _createNewConversation() async {
    if (_isSelecting) return;
    _isSelecting = true;
    try {
      final l10n = AppLocalizations.of(context)!;
      final conversation = await _conversationService.createNewConversation(
        title: l10n.newConversation,
      );
      if (!mounted) return;
      setState(() {
        _conversations.insert(0, conversation);
        _currentConversationId = conversation.id;
      });
      // 只传递对话 ID，由 ChatScreen 负责加载完整对话
      widget.onConversationSelected(conversation.id);
      if (!widget.embedded &&
          !widget.isRootTab &&
          mounted &&
          (ModalRoute.of(context)?.isCurrent ?? false) &&
          Navigator.of(context).canPop()) {
        Navigator.pop(context);
      }
    } finally {
      _isSelecting = false;
    }
  }

  Future<void> _importConversation() async {
    final l10n = AppLocalizations.of(context)!;

    try {
      const importExtensions = ['lumenflow', 'json'];
      final picked = await pickImportFile(
        allowedExtensions: importExtensions,
        dialogTitle: l10n.importConversation,
      );
      final path = picked?.path;
      if (picked == null || path == null) return;
      if (!hasAllowedImportExtension(picked.name, importExtensions)) {
        throw FormatException(l10n.conversationImportInvalid);
      }

      Future<bool> confirmPresetImport(String name) async {
        if (!mounted) return false;
        final rootNav = Navigator.of(context, rootNavigator: true);
        final confirmed = await showAppAlertDialog<bool>(
          context: context,
          title: l10n.importPresetSnapshotTitle,
          message: l10n.importPresetSnapshotMessage(name),
          actions: [
            AppDialogAction(
              label: l10n.cancel,
              onPressed: () => rootNav.pop(false),
            ),
            AppDialogAction(
              label: l10n.importButton,
              isDefault: true,
              onPressed: () => rootNav.pop(true),
            ),
          ],
        );
        return confirmed == true;
      }

      final bytes = await File(path).readAsBytes();
      final lowerName = picked.name.toLowerCase();
      if (lowerName.endsWith('.lumenflow')) {
        await _conversationService.importConversationArchive(
          bytes: bytes,
          l10n: l10n,
          confirmPresetImport: confirmPresetImport,
        );
      } else if (lowerName.endsWith('.json')) {
        await _conversationService.importConversationFromJson(
          bytes: bytes,
          l10n: l10n,
          confirmPresetImport: confirmPresetImport,
        );
      } else {
        throw FormatException(l10n.conversationImportInvalid);
      }
      /*
       * 会话快照可能在导入时创建/重映射了角色预设，刷新共享仓库，
       * 否则聊天页会继续显示“角色不可用”。
       */
      await PresetRepository.instance.ensureLoaded(force: true);
      await _loadConversations();

      if (!mounted) return;
      final rootNav = Navigator.of(context, rootNavigator: true);
      await showAppAlertDialog<void>(
        context: context,
        title: l10n.importSuccess,
        message: l10n.conversationImportSuccess,
        actions: [
          AppDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => rootNav.pop(),
          ),
        ],
      );
    } catch (e) {
      if (!mounted) return;
      final rootNav = Navigator.of(context, rootNavigator: true);
      await showAppAlertDialog<void>(
        context: context,
        title: l10n.conversationImportFailed,
        message: lumenflowErrorMessage(e, l10n),
        actions: [
          AppDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => rootNav.pop(),
          ),
        ],
      );
    }
  }

  Future<void> _selectConversation(Conversation conversation) async {
    // 防止重复选择
    if (_isSelecting) {
      return;
    }

    _isSelecting = true;

    try {
      await _conversationService.setCurrentConversationId(conversation.id);
      if (mounted) {
        setState(() {
          _currentConversationId = conversation.id;
        });
      }
      // 只传递对话 ID，由 ChatScreen 负责加载完整对话
      widget.onConversationSelected(conversation.id);
      if (!widget.embedded &&
          !widget.isRootTab &&
          mounted &&
          Navigator.of(context).canPop()) {
        Navigator.pop(context);
      }
    } finally {
      _isSelecting = false;
    }
  }

  Future<void> _deleteConversation(Conversation conversation) async {
    final l10n = AppLocalizations.of(context)!;
    final rootNav = Navigator.of(context, rootNavigator: true);
    final confirmed = await showAppAlertDialog<bool>(
      context: context,
      title: l10n.deleteConversation,
      message: l10n.deleteConversationConfirm(conversation.title),
      actions: [
        AppDialogAction(
          label: l10n.cancel,
          onPressed: () => rootNav.pop(false),
        ),
        AppDialogAction(
          label: l10n.delete,
          isDestructive: true,
          onPressed: () => rootNav.pop(true),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    final activeId = widget.selectedConversationId ?? _currentConversationId;
    final wasCurrent =
        conversation.id == activeId || conversation.id == _currentConversationId;
    try {
      // 删库前先通知宿主：若聊天区正在展示该会话，立即中止流式生成并清空界面，避免旧流向已删会话回写。
      await widget.onBeforeDeleteConversation?.call(conversation.id);
      await _conversationService.deleteConversation(conversation.id);
    } catch (e) {
      debugPrint('删除对话失败 (${conversation.id}): $e');
      if (mounted) {
        showAppToast(
          context,
          message: e.toString(),
          tone: AppToastTone.error,
        );
      }
      return;
    }
    if (!mounted) return;
    await _loadConversations(forceReload: true);
    if (!mounted) return;
    if (wasCurrent) {
      // 删库完成后再通知宿主切换到剩余最近对话，或保持右侧空白态。
      widget.onConversationSelected(null);
    }
  }

  Future<void> _togglePinned(Conversation conversation) async {
    await _conversationService.setConversationPinned(
      conversation.id,
      !conversation.isPinned,
    );
    await _loadConversations();
  }

  Future<void> _editConversationTitle(Conversation conversation) async {
    final l10n = AppLocalizations.of(context)!;
    final TextEditingController controller = TextEditingController(
      text: conversation.title,
    );

    try {
      final rootNav = Navigator.of(context, rootNavigator: true);
      final saved = await showAppAlertDialog<bool>(
        context: context,
        title: l10n.editConversationTitle,
        content: AppDialogTextField(
          controller: controller,
          autofocus: true,
          placeholder: l10n.enterConversationTitle,
          onSubmitted: (_) => rootNav.pop(true),
        ),
        actions: [
          AppDialogAction(
            label: l10n.cancel,
            onPressed: () => rootNav.pop(false),
          ),
          AppDialogAction(
            label: l10n.save,
            isDefault: true,
            onPressed: () => rootNav.pop(true),
          ),
        ],
      );
      if (saved == true && controller.text.trim().isNotEmpty) {
        await _conversationService.updateConversationTitle(
          conversation.id,
          controller.text.trim(),
        );
        await _loadConversations();
      }
    } finally {
      // 等待弹窗退场淡出动画结束后再释放控制器，避免退场帧读取已释放的 controller
      Future<void>.delayed(
        const Duration(milliseconds: 300),
        controller.dispose,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      final listBody = _buildListBody(context);
      return ColoredBox(
        color: CupertinoColors.transparent,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (widget.showEmbeddedHeader) _buildEmbeddedHeader(context),
              Expanded(child: SafeArea(top: false, child: listBody)),
            ],
          ),
        ),
      );
    }

    return CupertinoPageScaffold(
      backgroundColor: AppColors.groupedCanvas(context),
      child: DecoratedBox(
        decoration: AppColors.atmosphericDecoration(context),
        child: Builder(
          builder: (innerContext) {
            final topPadding = MediaQuery.paddingOf(innerContext).top;
            return Stack(
              children: [
                Positioned.fill(
                  child: _buildListBody(innerContext),
                ),
                Positioned(
                  top: topPadding + 8,
                  right: 16,
                  child: AppSurface(
                    tier: AppSurfaceTier.elevated,
                    radius: AppRadius.pill,
                    showBorder: true,
                    showShadow: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 3,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppButton(
                          icon: CupertinoIcons.folder_open,
                          iconSize: 18,
                          compact: true,
                          tintColor: AppColors.label(innerContext),
                          onPressed: _importConversation,
                        ),
                        const SizedBox(width: 2),
                        AppButton(
                          icon: CupertinoIcons.square_pencil,
                          iconSize: 18.5,
                          compact: true,
                          tintColor: AppColors.accent(innerContext),
                          onPressed: _createNewConversation,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmbeddedHeader(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppTokens.separator(context),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'LumenFlow',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          AppButton(
            icon: CupertinoIcons.folder_open,
            iconSize: 17,
            compact: true,
            tintColor: AppColors.labelSecondary(context),
            onPressed: _importConversation,
          ),
          const SizedBox(width: 4),
          AppButton(
            icon: CupertinoIcons.square_pencil,
            iconSize: 18,
            compact: true,
            tintColor: AppColors.accent(context),
            onPressed: _createNewConversation,
          ),
        ],
      ),
    );
  }

  Widget _buildListBody(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final highlightId = widget.embedded
        ? (widget.selectedConversationId ?? _currentConversationId)
        : (widget.isRootTab ? null : _currentConversationId);

    final pinned = _conversations
        .where((c) => c.isPinned)
        .toList(growable: false);
    final recent = _conversations
        .where((c) => !c.isPinned)
        .toList(growable: false);

    if (!widget.compact) {
      final mediaPadding = MediaQuery.paddingOf(context);
      final mobileHeader = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 108, 4),
            child: Text(
              l10n.conversations,
              style: AppTypography.largeTitle(context).copyWith(
                fontSize: 32,
                letterSpacing: -0.6,
              ),
            ),
          ),
          if (!_isLoading)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: AppSearchBar(
                controller: _searchController,
                onChanged: _onSearchChanged,
                placeholder: l10n.searchConversations,
                height: 42,
                fontSize: 15,
                elevated: true,
              ),
            ),
        ],
      );

      if (_isLoading) {
        return const Center(child: AppLoadingIndicator());
      }
      if (_conversations.isEmpty) {
        return Padding(
          padding: mediaPadding,
          child: Column(
            children: [
              mobileHeader,
              Expanded(child: _buildEmptyState()),
            ],
          ),
        );
      }
      return _buildMobileGroupedList(
        context,
        l10n,
        pinned: pinned,
        recent: recent,
        highlightId: highlightId,
        header: mobileHeader,
      );
    }

    return Column(
      children: [
        if (!_isLoading)
          Padding(
            padding: widget.embedded
                ? const EdgeInsets.fromLTRB(10, 10, 10, 6)
                : const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: AppSearchBar(
              controller: _searchController,
              onChanged: _onSearchChanged,
              placeholder: l10n.searchConversations,
              height: widget.compact ? 36 : 42,
              fontSize: widget.compact ? 13 : 15,
              elevated: !widget.embedded,
            ),
          ),
        Expanded(
          child: _isLoading
              ? const Center(child: AppLoadingIndicator())
              : _conversations.isEmpty
              ? _buildEmptyState()
              : widget.compact
              ? _buildCompactSidebarList(
                  context,
                  l10n,
                  pinned: pinned,
                  recent: recent,
                  highlightId: highlightId,
                )
              : _buildMobileGroupedList(
                  context,
                  l10n,
                  pinned: pinned,
                  recent: recent,
                  highlightId: highlightId,
                ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, bool compact) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 24,
        compact ? 10 : 14,
        12,
        compact ? 4 : 6,
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: compact ? 11.5 : 12.5,
          fontWeight: FontWeight.w600,
          color: AppTokens.labelTertiary(context),
        ),
      ),
    );
  }

  Widget _buildCompactSidebarList(
    BuildContext context,
    AppLocalizations l10n, {
    required List<Conversation> pinned,
    required List<Conversation> recent,
    required String? highlightId,
  }) {
    final items = <Object>[
      if (pinned.isNotEmpty) ...[
        l10n.pinnedConversations,
        ...pinned,
      ],
      if (recent.isNotEmpty) ...[
        if (pinned.isNotEmpty) l10n.recentConversations,
        ...recent,
      ],
    ];
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        if (item is String) {
          return _buildSectionTitle(context, item, true);
        }
        final conversation = item as Conversation;
        return _buildCompactRow(
          context,
          conversation,
          conversation.id == highlightId,
        );
      },
    );
  }

  Widget _buildCompactRow(
    BuildContext context,
    Conversation conversation,
    bool isSelected,
  ) {
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: AppPressable(
        onPressed: () => _selectConversation(conversation),
        radius: AppRadius.xs,
        pressedScale: 0.985,
        backgroundColor: isSelected
            ? AppColors.accentFill(context)
            : CupertinoColors.transparent,
        hoverColor: isSelected
            ? AppColors.accentFill(context)
            : AppColors.hoverFill(context),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontFamilyFallback: fontFallback,
                      color: isSelected
                          ? AppColors.accent(context)
                          : AppColors.label(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    conversation.messages.isNotEmpty
                        ? '${_formatDate(conversation.updatedAt)} · ${conversation.messages.length}'
                        : _formatDate(conversation.updatedAt),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption(
                      context,
                      color: AppColors.labelTertiary(context),
                    ),
                  ),
                ],
              ),
            ),
            if (conversation.isPinned)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  CupertinoIcons.pin_fill,
                  size: 12,
                  color: AppColors.accent(context),
                ),
              ),
            AppGlassMenu(
              width: 236,
              alignment: GlassMenuAlignment.none,
              items: _buildConversationPopoverItems(
                AppLocalizations.of(context)!,
                conversation,
              ),
              triggerBuilder: (menuContext, toggle) => AppButton(
                icon: CupertinoIcons.ellipsis,
                iconSize: 14.5,
                compact: true,
                padding: const EdgeInsets.all(4),
                tintColor: AppColors.labelSecondary(menuContext),
                onPressed: toggle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileGroupedList(
    BuildContext context,
    AppLocalizations l10n, {
    required List<Conversation> pinned,
    required List<Conversation> recent,
    required String? highlightId,
    Widget? header,
  }) {
    final mediaPadding = MediaQuery.paddingOf(context);
    final surfaceColor = AppColors.surface(context);
    final hairlineColor = AppColors.hairline(context);
    final separatorColor = AppTokens.separator(context);

    Widget buildGroupedSliver(List<Conversation> items) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(
          16 + mediaPadding.left,
          0,
          16 + mediaPadding.right,
          0,
        ),
        sliver: SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final isFirst = index == 0;
            final isLast = index == items.length - 1;
            final radius = BorderRadius.vertical(
              top: isFirst ? const Radius.circular(AppRadius.sm) : Radius.zero,
              bottom: isLast
                  ? const Radius.circular(AppRadius.sm)
                  : Radius.zero,
            );
            final row = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildMobileRow(
                  context,
                  items[index],
                  items[index].id == highlightId,
                ),
                if (!isLast)
                  Container(
                    height: 0.5,
                    margin: const EdgeInsets.only(left: 70),
                    color: separatorColor,
                  ),
              ],
            );
            return DecoratedBox(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: radius,
                border: Border(
                  left: BorderSide(color: hairlineColor, width: 0.5),
                  right: BorderSide(color: hairlineColor, width: 0.5),
                  top: isFirst
                      ? BorderSide(color: hairlineColor, width: 0.5)
                      : BorderSide.none,
                  bottom: isLast
                      ? BorderSide(color: hairlineColor, width: 0.5)
                      : BorderSide.none,
                ),
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: row,
              ),
            );
          },
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        if (mediaPadding.top > 0)
          SliverToBoxAdapter(child: SizedBox(height: mediaPadding.top)),
        if (header != null)
          SliverPadding(
            padding: EdgeInsets.only(
              left: mediaPadding.left,
              right: mediaPadding.right,
            ),
            sliver: SliverToBoxAdapter(child: header),
          ),
        if (pinned.isNotEmpty) ...[
          SliverPadding(
            padding: EdgeInsets.only(
              left: mediaPadding.left,
              right: mediaPadding.right,
            ),
            sliver: SliverToBoxAdapter(
              child: _buildSectionTitle(
                context,
                l10n.pinnedConversations,
                false,
              ),
            ),
          ),
          buildGroupedSliver(pinned),
        ],
        if (recent.isNotEmpty) ...[
          SliverPadding(
            padding: EdgeInsets.only(
              left: mediaPadding.left,
              right: mediaPadding.right,
            ),
            sliver: SliverToBoxAdapter(
              child: _buildSectionTitle(
                context,
                l10n.recentConversations,
                false,
              ),
            ),
          ),
          buildGroupedSliver(recent),
        ],
        SliverToBoxAdapter(child: SizedBox(height: 24 + mediaPadding.bottom)),
      ],
    );
  }

  Widget _buildMobileRow(
    BuildContext context,
    Conversation conversation,
    bool isSelected,
  ) {
    final fontFallback =
        cjkFontFallbackForLocale(Localizations.maybeLocaleOf(context));
    final hasPreset =
        conversation.promptPresetEnabled &&
        conversation.promptPresetId.isNotEmpty;

    return AppPressable(
      onPressed: () => _selectConversation(conversation),
      onLongPress: () => _showConversationOptions(conversation),
      pressedScale: 0.992,
      radius: 0,
      enableHaptic: true,
      backgroundColor: isSelected
          ? AppColors.accentFill(context)
          : CupertinoColors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: hasPreset
                    ? AppTokens.accentSoft(context)
                    : AppTokens.fill(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasPreset
                    ? CupertinoIcons.person_fill
                    : CupertinoIcons.chat_bubble_2_fill,
                size: 19,
                color: hasPreset
                    ? AppTokens.accent(context)
                    : AppTokens.labelSecondary(context),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            fontFamilyFallback: fontFallback,
                            color: AppTokens.label(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDate(conversation.updatedAt),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppTokens.labelTertiary(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.messages.isNotEmpty
                              ? '${conversation.messages.length} msgs'
                              : _formatDate(conversation.updatedAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTokens.labelSecondary(context),
                          ),
                        ),
                      ),
                      if (conversation.isPinned)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            CupertinoIcons.pin_fill,
                            size: 13,
                            color: AppTokens.accent(context),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            AppButton(
              icon: CupertinoIcons.ellipsis,
              iconSize: 17,
              compact: true,
              radius: AppRadius.pill,
              tintColor: AppColors.labelSecondary(context),
              onPressed: () => _showConversationOptions(conversation),
            ),
            if (widget.isRootTab)
              Icon(
                CupertinoIcons.chevron_right,
                size: 15,
                color: AppColors.labelTertiary(context),
              ),
          ],
        ),
      );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.chat_bubble_2,
              size: 52,
              color: AppTokens.labelTertiary(context),
            ),
            const SizedBox(height: 14),
            Text(
              _searchQuery.isEmpty ? l10n.noConversations : l10n.searchNoResults,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTokens.labelSecondary(context),
              ),
            ),
            if (_searchQuery.isEmpty) ...[
              const SizedBox(height: 6),
              Text(
                l10n.createNewConversation,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppTokens.labelTertiary(context),
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: l10n.newConversation,
                style: AppButtonStyle.filled,
                radius: AppRadius.pill,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 11,
                ),
                onPressed: _createNewConversation,
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<AppPopoverItem> _buildConversationPopoverItems(
    AppLocalizations l10n,
    Conversation conversation,
  ) {
    return [
      AppPopoverItem(
        label: l10n.editTitle,
        icon: CupertinoIcons.pencil,
        onTap: () => _editConversationTitle(conversation),
      ),
      AppPopoverItem(
        label: conversation.isPinned
            ? l10n.unpinConversation
            : l10n.pinConversation,
        icon: conversation.isPinned
            ? CupertinoIcons.pin_slash
            : CupertinoIcons.pin,
        onTap: () => _togglePinned(conversation),
      ),
      AppPopoverItem(
        label: l10n.exportConversation,
        icon: CupertinoIcons.arrow_down_doc,
        onTap: () => _showExportFormatDialog(conversation),
      ),
      AppPopoverItem(
        label: l10n.deleteConversation2,
        icon: CupertinoIcons.delete,
        isDestructive: true,
        isDividerBefore: true,
        onTap: () => _deleteConversation(conversation),
      ),
    ];
  }

  void _showConversationOptions(
    Conversation conversation, {
    BuildContext? anchorContext,
  }) {
    final l10n = AppLocalizations.of(context)!;
    if (anchorContext != null && useWideLayout(MediaQuery.sizeOf(context))) {
      showAppPopoverMenu(
        anchorContext: anchorContext,
        items: _buildConversationPopoverItems(l10n, conversation),
      );
      return;
    }

    final primaryColor = AppColors.accent(context);
    final destructiveColor = AppColors.red(context);
    final rootNav = Navigator.of(context, rootNavigator: true);
    showAppActionSheet<void>(
      context: context,
      title: conversation.title,
      actions: [
        AppActionSheetAction(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.pencil, size: 19, color: primaryColor),
              const SizedBox(width: 8),
              Text(l10n.editTitle),
            ],
          ),
          onPressed: () {
            rootNav.pop();
            _editConversationTitle(conversation);
          },
        ),
        AppActionSheetAction(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                conversation.isPinned
                    ? CupertinoIcons.pin_slash
                    : CupertinoIcons.pin,
                size: 19,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                conversation.isPinned
                    ? l10n.unpinConversation
                    : l10n.pinConversation,
              ),
            ],
          ),
          onPressed: () {
            rootNav.pop();
            _togglePinned(conversation);
          },
        ),
        AppActionSheetAction(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.arrow_down_doc,
                size: 19,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(l10n.exportConversation),
            ],
          ),
          onPressed: () {
            rootNav.pop();
            _showExportFormatDialog(conversation);
          },
        ),
        AppActionSheetAction(
          isDestructive: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.delete,
                size: 19,
                color: destructiveColor,
              ),
              const SizedBox(width: 8),
              Text(l10n.deleteConversation2),
            ],
          ),
          onPressed: () {
            rootNav.pop();
            _deleteConversation(conversation);
          },
        ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  void _showExportFormatDialog(Conversation conversation) {
    final l10n = AppLocalizations.of(context)!;
    final rootNav = Navigator.of(context, rootNavigator: true);
    var includePresetCard = false;
    void export(String format) {
      rootNav.pop();
      _exportConversation(
        conversation,
        format,
        includePresetSnapshot:
            includePresetCard && (format == 'json' || format == 'lumenflow'),
      );
    }

    showAppActionSheet<void>(
      context: context,
      title: l10n.exportFormat,
      message: l10n.includePresetCardHint,
      header: StatefulBuilder(
        builder: (headerContext, setSheetState) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.includePresetCard,
                  style: AppTypography.subheadline(headerContext),
                ),
              ),
              AppToggle(
                value: includePresetCard,
                onChanged: (value) =>
                    setSheetState(() => includePresetCard = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        AppActionSheetAction(
          label: l10n.exportFormatTxt,
          onPressed: () => export('txt'),
        ),
        AppActionSheetAction(
          label: l10n.exportFormatJson,
          onPressed: () => export('json'),
        ),
        AppActionSheetAction(
          label: l10n.exportFormatLumenflow,
          onPressed: () => export('lumenflow'),
        ),
        AppActionSheetAction(
          label: l10n.exportFormatPdf,
          onPressed: () => export('pdf'),
        ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  Future<void> _exportConversation(
    Conversation conversation,
    String format, {
    bool includePresetSnapshot = false,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      List<int> bytes;
      String fileName;
      String extension;

      switch (format) {
        case 'txt':
          final text = await _conversationService.exportConversationToText(
            conversation.id,
            l10n,
          );
          bytes = utf8.encode(text);
          extension = 'txt';
          break;
        case 'json':
          final jsonData = await _conversationService.exportConversationToJson(
            conversation.id,
            l10n,
            includePresetSnapshot: includePresetSnapshot,
          );
          final jsonString = jsonEncode(jsonData);
          bytes = utf8.encode(jsonString);
          extension = 'json';
          break;
        case 'lumenflow':
          bytes = await _conversationService.exportConversationArchive(
            conversation.id,
            l10n,
            includeCharacter: includePresetSnapshot,
          );
          extension = 'lumenflow';
          break;
        case 'pdf':
          bytes = await _conversationService.exportConversationToPdf(
            conversation.id,
            l10n,
          );
          extension = 'pdf';
          break;
        default:
          throw Exception(l10n.exportUnsupportedFormat(format));
      }

      // 生成文件名
      final safeTitle = conversation.title
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(' ', '_');
      fileName =
          '${safeTitle}_${DateTime.now().toIso8601String().substring(0, 10)}.$extension';

      // 保存文件
      final result = await _conversationService.saveExportFile(fileName, bytes);
      final filePath = result['filePath']!;
      final locationType = result['locationType']!;

      // 用户取消了保存
      if (locationType == 'cancelled') {
        return;
      }

      // 显示成功消息
      if (mounted) {
        final String content;
        if (locationType == 'saved') {
          content = SaveExportResult(
            filePath: filePath,
            locationType: locationType,
          ).formatSavedMessage(l10n);
        } else {
          // 根据位置类型获取本地化的目录名称
          String locationName;
          switch (locationType) {
            case 'external':
              locationName = l10n.externalStorageDirectory;
              break;
            case 'app':
              locationName = l10n.appDocumentsDirectory;
              break;
            default:
              locationName = l10n.downloadDirectory;
          }
          content = l10n.exportLocation(locationName, filePath);
        }

        final rootNav = Navigator.of(context, rootNavigator: true);
        await showAppAlertDialog<void>(
          context: context,
          title: l10n.exportConversationSuccess,
          message: content,
          actions: [
            AppDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => rootNav.pop(),
            ),
          ],
        );
      }
    } catch (e) {
      if (mounted) {
        final rootNav = Navigator.of(context, rootNavigator: true);
        await showAppAlertDialog<void>(
          context: context,
          title: l10n.exportConversationFailed,
          message: l10n.exportConversationError(e.toString()),
          actions: [
            AppDialogAction(
              label: l10n.ok,
              isDefault: true,
              onPressed: () => rootNav.pop(),
            ),
          ],
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return DateFormat('HH:mm').format(date);
    } else if (difference.inDays == 1) {
      return l10n.yesterday;
    } else if (difference.inDays < 7) {
      return l10n.daysAgo(difference.inDays);
    } else {
      return DateFormat('MM/dd').format(date);
    }
  }
}
