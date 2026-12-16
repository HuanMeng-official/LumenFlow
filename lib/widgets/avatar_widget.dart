import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import '../models/avatar_frame.dart';
import '../models/user_profile.dart';
import 'avatar_frame_painter.dart';

class AvatarWidget extends StatelessWidget {
  final UserProfile userProfile;
  final double size;
  final EdgeInsetsGeometry? margin;
  final AvatarFrame? frameOverride;
  final bool animateFrame;

  const AvatarWidget({
    super.key,
    required this.userProfile,
    this.size = 32,
    this.margin,
    this.frameOverride,
    this.animateFrame = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveFrame = frameOverride ?? userProfile.avatarFrame;

    Widget buildInner(double innerSize) {
      if (userProfile.avatarPath != null &&
          userProfile.avatarPath!.isNotEmpty &&
          File(userProfile.avatarPath!).existsSync()) {
        return ClipOval(
          child: Image.file(
            File(userProfile.avatarPath!),
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
          ),
        );
      }
      if (userProfile.avatarEmoji != null &&
          userProfile.avatarEmoji!.isNotEmpty) {
        return Container(
          width: innerSize,
          height: innerSize,
          decoration: const BoxDecoration(
            color: CupertinoColors.systemGrey5,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              userProfile.avatarEmoji!,
              style: TextStyle(fontSize: innerSize * 0.5),
            ),
          ),
        );
      }
      return Container(
        width: innerSize,
        height: innerSize,
        decoration: const BoxDecoration(
          color: CupertinoColors.systemGrey4,
          shape: BoxShape.circle,
        ),
        child: Icon(
          CupertinoIcons.person_fill,
          color: CupertinoColors.white,
          size: innerSize * 0.5,
        ),
      );
    }

    final framedAvatar = AvatarFrameDecoration(
      frame: effectiveFrame,
      size: size,
      animate: animateFrame,
      child: LayoutBuilder(
        builder: (context, constraints) => buildInner(constraints.maxWidth),
      ),
    );

    if (margin == null) return framedAvatar;
    return Padding(padding: margin!, child: framedAvatar);
  }
}
