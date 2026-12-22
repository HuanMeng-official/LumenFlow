import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../models/user_profile.dart';
import '../avatar_widget.dart';

class SidebarFooter extends StatelessWidget {
  const SidebarFooter({
    super.key,
    this.userProfile,
    this.onOpenProfile,
    this.onOpenSettings,
  });

  final UserProfile? userProfile;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: SwiftColors.hairline(context),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SwiftPressable(
              onPressed: onOpenProfile,
              radius: SwiftRadius.xs,
              pressedScale: 0.98,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Row(
                children: [
                  if (userProfile != null)
                    AvatarWidget(
                      userProfile: userProfile!,
                      size: 26,
                      animateFrame: false,
                    )
                  else
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: SwiftColors.fill(context),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        CupertinoIcons.person_fill,
                        size: 13,
                        color: SwiftColors.labelSecondary(context),
                      ),
                    ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      (userProfile?.username.trim().isNotEmpty ?? false)
                          ? userProfile!.username
                          : 'LumenFlow',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SwiftTypography.subheadline(
                        context,
                        weight: FontWeight.w500,
                      ).copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (onOpenSettings != null) ...[
            const SizedBox(width: 4),
            SwiftButton(
              icon: CupertinoIcons.gear_alt,
              iconSize: 16.5,
              compact: true,
              tintColor: SwiftColors.labelSecondary(context),
              onPressed: onOpenSettings,
            ),
          ],
        ],
      ),
    );
  }
}
