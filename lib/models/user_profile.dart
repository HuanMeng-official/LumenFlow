import 'avatar_frame.dart';

class UserProfile {
  final String id;
  final String username;
  final String? avatarPath;
  final String? avatarEmoji;
  final String avatarFrameId;
  final String? gender;
  final DateTime? birthday;
  final DateTime createdAt;
  final DateTime updatedAt;

  AvatarFrame get avatarFrame => AvatarFrame.fromId(avatarFrameId);

  UserProfile({
    required this.id,
    required this.username,
    this.avatarPath,
    this.avatarEmoji,
    this.avatarFrameId = 'none',
    this.gender,
    this.birthday,
    required this.createdAt,
    required this.updatedAt,
  });

  UserProfile copyWith({
    String? id,
    String? username,
    String? avatarPath,
    bool clearAvatarPath = false,
    String? avatarEmoji,
    bool clearAvatarEmoji = false,
    String? avatarFrameId,
    String? gender,
    bool clearGender = false,
    DateTime? birthday,
    bool clearBirthday = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      avatarPath: clearAvatarPath ? null : (avatarPath ?? this.avatarPath),
      avatarEmoji: clearAvatarEmoji ? null : (avatarEmoji ?? this.avatarEmoji),
      avatarFrameId: avatarFrameId ?? this.avatarFrameId,
      gender: clearGender ? null : (gender ?? this.gender),
      birthday: clearBirthday ? null : (birthday ?? this.birthday),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'avatarPath': avatarPath,
      'avatarEmoji': avatarEmoji,
      'avatarFrameId': avatarFrameId,
      'gender': gender,
      'birthday': birthday?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      username: json['username'] as String,
      avatarPath: json['avatarPath'] as String?,
      avatarEmoji: json['avatarEmoji'] as String?,
      avatarFrameId: AvatarFrame.fromId(json['avatarFrameId'] as String?).id,
      gender: json['gender'] as String?,
      birthday: json['birthday'] != null ? DateTime.parse(json['birthday'] as String) : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  static UserProfile getDefault() {
    return UserProfile(
      id: 'default_user',
      username: '用户',
      avatarEmoji: '😊',
      gender: null,
      birthday: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}
