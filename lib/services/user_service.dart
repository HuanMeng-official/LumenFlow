import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;
import '../utils/path_utils.dart';
import '../models/user_profile.dart';

class UserService {
  static const String _userProfileKey = 'user_profile';

  /// 全局用户资料变更通知，确保在设置页修改头像或头像框后侧栏与聊天气泡实时同步。
  static final ValueNotifier<UserProfile?> profileNotifier =
      ValueNotifier<UserProfile?>(null);

  Future<UserProfile> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileString = prefs.getString(_userProfileKey);

    if (profileString == null) {
      final defaultProfile = UserProfile.getDefault();
      await saveUserProfile(defaultProfile);
      return defaultProfile;
    }

    try {
      final decoded = jsonDecode(profileString);
      if (decoded is Map<String, dynamic>) {
        final profile = UserProfile.fromJson(decoded);
        profileNotifier.value = profile;
        return profile;
      }
      if (decoded is Map) {
        final profile = UserProfile.fromJson(decoded.cast<String, dynamic>());
        profileNotifier.value = profile;
        return profile;
      }
    } catch (_) {
      // 损坏的本地资料 JSON 安全回退到默认资料，避免启动崩溃。
    }
    final fallback = UserProfile.getDefault();
    profileNotifier.value = fallback;
    return fallback;
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final updatedProfile = profile.copyWith(updatedAt: DateTime.now());
    await prefs.setString(_userProfileKey, jsonEncode(updatedProfile.toJson()));
    profileNotifier.value = updatedProfile;
  }

  Future<String> saveAvatarImage(File imageFile) async {
    final avatarsDirPath = await PathUtils.getAvatarsDirPath();
    final avatarDir = Directory(avatarsDirPath);

    final fileName =
        'avatar_${DateTime.now().millisecondsSinceEpoch}${path.extension(imageFile.path)}';
    final savedFile = File('${avatarDir.path}/$fileName');

    await imageFile.copy(savedFile.path);

    return savedFile.path;
  }

  Future<void> deleteAvatarImage(String? avatarPath) async {
    if (avatarPath == null || avatarPath.trim().isEmpty) return;

    final avatarsDirPath = await PathUtils.getAvatarsDirPath();
    if (!await PathUtils.isPathWithinDirectory(avatarPath, avatarsDirPath)) {
      return;
    }

    final file = File(avatarPath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
