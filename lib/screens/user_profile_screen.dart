import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/avatar_frame.dart';
import '../models/user_profile.dart';
import '../services/user_service.dart';
import '../utils/app_theme.dart';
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
    final accent = AppColors.accent(context);
    final isDark = AppColors.isDark(context);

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
                      style: AppTypography.body(context).copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        height: 1.32,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.avatarFrameSubtitle,
                      style: AppTypography.footnote(context).copyWith(
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _avatarFrameLabel(l10n, selectedFrame),
                style: AppTypography.subheadline(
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
        : AppColors.hairline(context);

    return SizedBox(
      width: width,
      child: AppPressable(
        key: ValueKey('avatar_frame_option_${frame.id}'),
        onPressed: () => _onAvatarFrameChanged(frame),
        pressedScale: 0.95,
        radius: AppRadius.md,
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
              style: AppTypography.caption(
                context,
                color: selected ? accent : AppColors.labelSecondary(context),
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

    showAppActionSheet<void>(
      context: context,
      title: l10n.selectAvatar,
      actions: [
        AppActionSheetAction(
          label: l10n.selectFromGallery,
          onPressed: () {
            Navigator.pop(context);
            _pickImage(ImageSource.gallery);
          },
        ),
        if (cameraAvailable)
          AppActionSheetAction(
            label: l10n.takePhoto,
            onPressed: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
        if ((_userProfile?.avatarPath?.isNotEmpty ?? false) ||
            (_userProfile?.avatarEmoji?.isNotEmpty ?? false))
          AppActionSheetAction(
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
    showAppAlertDialog<void>(
      context: context,
      title: title,
      message: message,
      actions: [
        AppDialogAction(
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
        child: const Center(child: AppLoadingIndicator()),
      );
    }

    final now = DateTime.now();
    final defaultBirthday = DateTime(now.year - 18, now.month, now.day);

    return SettingsPageScaffold(
      title: l10n.userProfile,
      previousPageTitle: widget.previousPageTitle,
      embedded: widget.embedded,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                AppPressable(
                  onPressed: _showAvatarOptions,
                  pressedScale: 0.94,
                  radius: AppRadius.pill,
                  enableHaptic: true,
                  padding: const EdgeInsets.all(14),
                  child: AvatarWidget(userProfile: _userProfile!, size: 88),
                ),
                const SizedBox(height: 4),
                AppButton(
                  label: l10n.tapToChangeAvatar,
                  compact: true,
                  style: AppButtonStyle.tinted,
                  radius: AppRadius.pill,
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
              LayoutBuilder(
                builder: (context, constraints) {
                  final inline = constraints.maxWidth >= 420;
                  final titleColumn = Column(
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
                  );
                  final segmented = AppSegmentedControl<String>(
                    selected: (_gender == 'male' || _gender == 'female')
                        ? _gender
                        : null,
                    height: 34,
                    radius: AppRadius.pill,
                    items: [
                      AppSegmentItem(value: 'male', label: l10n.male),
                      AppSegmentItem(value: 'female', label: l10n.female),
                    ],
                    onChanged: _onGenderChanged,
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
                          SizedBox(width: 152, child: segmented),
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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.birthday,
                            style: AppTypography.body(context).copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              height: 1.32,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.birthdayHint,
                            style: AppTypography.footnote(context)
                                .copyWith(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppDatePicker(
                      initialDateTime: _birthday ?? defaultBirthday,
                      minimumDate: DateTime(1900),
                      maximumDate: now,
                      minimumYear: 1900,
                      maximumYear: now.year,
                      hasSelection: _birthday != null,
                      placeholder: l10n.selectBirthday,
                      onDateTimeChanged: _onBirthdayChanged,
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
