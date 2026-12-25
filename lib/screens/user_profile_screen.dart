import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/avatar_frame.dart';
import '../models/user_profile.dart';
import '../services/user_service.dart';
import '../utils/app_theme.dart';
import '../utils/platform_utils.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/settings/settings_input_tile.dart';
import '../widgets/settings/settings_page_scaffold.dart';
import '../widgets/settings/settings_section.dart';

/// 个人档案设置页，支持头像、用户名、性别与生日配置。
class UserProfileScreen extends StatefulWidget {
  final bool embedded;
  final String? previousPageTitle;

  const UserProfileScreen({
    super.key,
    this.embedded = false,
    this.previousPageTitle,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final UserService _userService = UserService();
  final TextEditingController _usernameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  UserProfile? _userProfile;
  String? _gender;
  DateTime? _birthday;
  bool _isLoading = true;
  Timer? _usernameSaveDebounce;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    if (_usernameSaveDebounce?.isActive ?? false) {
      _usernameSaveDebounce?.cancel();
      final latest = _userProfile;
      if (latest != null) {
        unawaited(_userService.saveUserProfile(latest));
      }
    } else {
      _usernameSaveDebounce?.cancel();
    }
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    final profile = await _userService.getUserProfile();
    if (!mounted) return;
    setState(() {
      _userProfile = profile;
      _usernameController.text = profile.username;
      _gender = profile.gender;
      _birthday = profile.birthday;
      _isLoading = false;
    });
  }

  void _onUsernameChanged() {
    final current = _userProfile;
    final newUsername = _usernameController.text.trim();
    if (current == null || newUsername.isEmpty || newUsername == current.username) {
      return;
    }

    // 同步更新内存快照，避免紧随其后的性别/生日/头像框保存覆盖刚输入的昵称。
    final updated = current.copyWith(username: newUsername);
    _userProfile = updated;
    _usernameSaveDebounce?.cancel();
    _usernameSaveDebounce = Timer(const Duration(milliseconds: 250), () {
      _usernameSaveDebounce = null;
      final latest = _userProfile;
      if (latest == null) return;
      unawaited(_userService.saveUserProfile(latest));
    });
  }

  Future<void> _onGenderChanged(String? newValue) async {
    if (newValue == null || newValue == _gender) return;
    _usernameSaveDebounce?.cancel();
    _usernameSaveDebounce = null;
    final current = _userProfile;
    final updated = current?.copyWith(gender: newValue);
    setState(() {
      _gender = newValue;
      if (updated != null) _userProfile = updated;
    });
    if (updated == null) return;
    await _userService.saveUserProfile(updated);
  }

  Future<void> _onBirthdayChanged(DateTime? newDate) async {
    if (newDate == _birthday) return;
    _usernameSaveDebounce?.cancel();
    _usernameSaveDebounce = null;
    final current = _userProfile;
    final updated = current?.copyWith(
      birthday: newDate,
      clearBirthday: newDate == null,
    );
    setState(() {
      _birthday = newDate;
      if (updated != null) _userProfile = updated;
    });
    if (updated == null) return;
    await _userService.saveUserProfile(updated);
  }

  Future<void> _showBirthdayPicker() async {
    final l10n = AppLocalizations.of(context)!;
    final initialDate =
        _birthday ?? DateTime.now().subtract(const Duration(days: 18 * 365));
    var selectedDate = initialDate;

    Widget buildPickerBody(BuildContext popupContext) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: SwiftColors.hairline(popupContext),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SwiftButton(
                  label: l10n.cancel,
                  compact: true,
                  radius: SwiftRadius.pill,
                  tintColor: SwiftColors.labelSecondary(popupContext),
                  onPressed: () => Navigator.pop(popupContext),
                ),
                Text(
                  l10n.selectBirthday,
                  style: SwiftTypography.headline(popupContext),
                ),
                SwiftButton(
                  label: l10n.confirm,
                  compact: true,
                  radius: SwiftRadius.pill,
                  style: SwiftButtonStyle.filled,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  onPressed: () {
                    Navigator.pop(popupContext);
                    _onBirthdayChanged(selectedDate);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SwiftDatePicker(
                initialDateTime: initialDate,
                minimumDate: DateTime(1900),
                maximumDate: DateTime.now(),
                onDateTimeChanged: (date) => selectedDate = date,
              ),
            ),
          ),
        ],
      );
    }

    if (useWideLayout(MediaQuery.sizeOf(context))) {
      await showSwiftModalWindow<void>(
        context: context,
        maxWidth: 420,
        maxHeight: 330,
        showCloseButton: false,
        builder: buildPickerBody,
      );
      return;
    }

    await showSwiftSheet<void>(
      context: context,
      detents: const [SwiftSheetDetent.medium],
      builder: buildPickerBody,
    );
  }

  Future<void> _onAvatarFrameChanged(AvatarFrame frame) async {
    if (_userProfile == null || _userProfile!.avatarFrame == frame) return;
    final updated = _userProfile!.copyWith(avatarFrameId: frame.id);
    setState(() => _userProfile = updated);
    await _userService.saveUserProfile(updated);
  }

  String _avatarFrameLabel(AppLocalizations l10n, AvatarFrame frame) {
    switch (frame) {
      case AvatarFrame.none:
        return l10n.avatarFrameNone;
      case AvatarFrame.liquidGlass:
        return l10n.avatarFrameLiquidGlass;
      case AvatarFrame.sakura:
        return l10n.avatarFrameSakura;
      case AvatarFrame.catEars:
        return l10n.avatarFrameCatEars;
      case AvatarFrame.butterfly:
        return l10n.avatarFrameButterfly;
    }
  }

  Widget _buildAvatarFramePicker(BuildContext context, AppLocalizations l10n) {
    final profile = _userProfile!;
    final selectedFrame = profile.avatarFrame;
    final accent = SwiftColors.accent(context);
    final isDark = SwiftColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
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
                      l10n.avatarFrame,
                      style: SwiftTypography.body(context).copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        height: 1.32,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.avatarFrameSubtitle,
                      style: SwiftTypography.footnote(context).copyWith(
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _avatarFrameLabel(l10n, selectedFrame),
                style: SwiftTypography.subheadline(
                  context,
                  color: accent,
                  weight: FontWeight.w500,
                ).copyWith(fontSize: 13.5),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;
              final columns = constraints.maxWidth >= 420 ? 5 : 3;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final frame in AvatarFrame.values)
                    _buildFrameOptionTile(
                      context,
                      l10n: l10n,
                      profile: profile,
                      frame: frame,
                      selected: frame == selectedFrame,
                      width: itemWidth,
                      accent: accent,
                      isDark: isDark,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFrameOptionTile(
    BuildContext context, {
    required AppLocalizations l10n,
    required UserProfile profile,
    required AvatarFrame frame,
    required bool selected,
    required double width,
    required Color accent,
    required bool isDark,
  }) {
    final label = _avatarFrameLabel(l10n, frame);
    final bgColor = selected
        ? accent.withValues(alpha: isDark ? 0.20 : 0.11)
        : (isDark
            ? const Color(0xFFFFFFFF).withValues(alpha: 0.045)
            : const Color(0xFF000000).withValues(alpha: 0.028));
    final borderColor = selected
        ? accent.withValues(alpha: isDark ? 0.78 : 0.65)
        : SwiftColors.hairline(context);

    return SizedBox(
      width: width,
      child: SwiftPressable(
        key: ValueKey('avatar_frame_option_${frame.id}'),
        onPressed: () => _onAvatarFrameChanged(frame),
        pressedScale: 0.95,
        radius: SwiftRadius.md,
        enableHaptic: true,
        backgroundColor: bgColor,
        borderSide: BorderSide(
          color: borderColor,
          width: selected ? 1.4 : 0.5,
        ),
        padding: const EdgeInsets.fromLTRB(6, 13, 6, 8),
        semanticLabel: label,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AvatarWidget(
              userProfile: profile,
              size: 42,
              frameOverride: frame,
              animateFrame: selected,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: SwiftTypography.caption(
                context,
                color: selected ? accent : SwiftColors.labelSecondary(context),
                tabularFigures: false,
              ).copyWith(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateAvatarWithImage(String path) async {
    if (_userProfile == null) return;
    await _userService.deleteAvatarImage(_userProfile?.avatarPath);
    final savedPath = await _userService.saveAvatarImage(File(path));
    final updated = UserProfile(
      id: _userProfile!.id,
      username: _userProfile!.username,
      avatarPath: savedPath,
      avatarEmoji: null,
      avatarFrameId: _userProfile!.avatarFrameId,
      gender: _userProfile!.gender,
      birthday: _userProfile!.birthday,
      createdAt: _userProfile!.createdAt,
      updatedAt: DateTime.now(),
    );
    await _userService.saveUserProfile(updated);
    if (!mounted) return;
    setState(() => _userProfile = updated);
  }

  Future<void> _resetAvatar() async {
    if (_userProfile == null) return;
    await _userService.deleteAvatarImage(_userProfile?.avatarPath);
    final updated = UserProfile(
      id: _userProfile!.id,
      username: _userProfile!.username,
      avatarPath: null,
      avatarEmoji: null,
      avatarFrameId: _userProfile!.avatarFrameId,
      gender: _userProfile!.gender,
      birthday: _userProfile!.birthday,
      createdAt: _userProfile!.createdAt,
      updatedAt: DateTime.now(),
    );
    await _userService.saveUserProfile(updated);
    if (!mounted) return;
    setState(() => _userProfile = updated);
  }

  Future<void> _pickImage(ImageSource source) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 320,
        maxHeight: 320,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        await _updateAvatarWithImage(image.path);
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(
        source == ImageSource.camera ? l10n.takePhotoFailed : l10n.pickAvatarFailed,
        e.toString(),
      );
    }
  }

  void _showAvatarOptions() {
    final l10n = AppLocalizations.of(context)!;
    final isIosSimulator = Platform.isIOS &&
        Platform.environment.containsKey('SIMULATOR_DEVICE_NAME');
    final cameraAvailable =
        !isIosSimulator && _imagePicker.supportsImageSource(ImageSource.camera);

    showSwiftActionSheet<void>(
      context: context,
      title: l10n.selectAvatar,
      actions: [
        SwiftActionSheetAction(
          label: l10n.selectFromGallery,
          onPressed: () {
            Navigator.pop(context);
            _pickImage(ImageSource.gallery);
          },
        ),
        if (cameraAvailable)
          SwiftActionSheetAction(
            label: l10n.takePhoto,
            onPressed: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
        if ((_userProfile?.avatarPath?.isNotEmpty ?? false) ||
            (_userProfile?.avatarEmoji?.isNotEmpty ?? false))
          SwiftActionSheetAction(
            label: l10n.clear,
            isDestructive: true,
            onPressed: () {
              Navigator.pop(context);
              _resetAvatar();
            },
          ),
      ],
      cancelLabel: l10n.cancel,
    );
  }

  void _showErrorDialog(String title, String message) {
    final l10n = AppLocalizations.of(context)!;
    showSwiftAlertDialog<void>(
      context: context,
      title: title,
      message: message,
      actions: [
        SwiftDialogAction(
          label: l10n.ok,
          isDefault: true,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading || _userProfile == null) {
      return SettingsPageScaffold(
        title: l10n.userProfile,
        previousPageTitle: widget.previousPageTitle,
        embedded: widget.embedded,
        child: const Center(child: SwiftLoadingIndicator()),
      );
    }

    final formattedBirthday = _birthday != null
        ? DateFormat.yMMMd().format(_birthday!)
        : l10n.selectBirthday;

    return SettingsPageScaffold(
      title: l10n.userProfile,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: ListView(
        children: [
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                SwiftPressable(
                  onPressed: _showAvatarOptions,
                  pressedScale: 0.94,
                  radius: SwiftRadius.pill,
                  enableHaptic: true,
                  padding: const EdgeInsets.all(14),
                  child: AvatarWidget(userProfile: _userProfile!, size: 88),
                ),
                const SizedBox(height: 4),
                SwiftButton(
                  label: l10n.tapToChangeAvatar,
                  compact: true,
                  style: SwiftButtonStyle.tinted,
                  radius: SwiftRadius.pill,
                  onPressed: _showAvatarOptions,
                ),
              ],
            ),
          ),
          SettingsSection(
            title: '',
            children: [_buildAvatarFramePicker(context, l10n)],
          ),
          SettingsSection(
            title: l10n.userInfo,
            footer: l10n.aboutUserProfileContent,
            children: [
              SettingsInputTile(
                title: l10n.username,
                controller: _usernameController,
                placeholder: l10n.enterYourUsername,
                subtitle: l10n.usernameHint,
                onChanged: (_) => _onUsernameChanged(),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.gender,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppTokens.label(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.genderHint,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTokens.labelSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 152,
                      child: SwiftSegmentedControl<String>(
                        selected: (_gender == 'male' || _gender == 'female')
                            ? _gender
                            : null,
                        height: 34,
                        radius: SwiftRadius.pill,
                        items: [
                          SwiftSegmentItem(value: 'male', label: l10n.male),
                          SwiftSegmentItem(value: 'female', label: l10n.female),
                        ],
                        onChanged: _onGenderChanged,
                      ),
                    ),
                  ],
                ),
              ),
              SwiftPressable(
                onPressed: _showBirthdayPicker,
                pressedScale: 0.992,
                radius: 0,
                enableHaptic: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.birthday,
                            style: SwiftTypography.body(context).copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              height: 1.32,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.birthdayHint,
                            style: SwiftTypography.footnote(context)
                                .copyWith(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formattedBirthday,
                      style: SwiftTypography.subheadline(
                        context,
                        color: _birthday != null
                            ? SwiftColors.label(context)
                            : SwiftColors.labelSecondary(context),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      CupertinoIcons.chevron_right,
                      size: 15,
                      color: SwiftColors.labelTertiary(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
