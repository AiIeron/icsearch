import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'user_avatar.dart';

// This is the header that we'll put in most of the 
/// Top crimson brand header featuring the white ICSearch logo, notification bell badge, and top-right user profile picture.
class ICSearchHeader extends StatelessWidget {
  final String? photoUrl;
  final int unreadNotifications;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  const ICSearchHeader({
    super.key,
    this.photoUrl,
    this.unreadNotifications = 0,
    this.onNotificationsTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.mainRed,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          child: Row(
            children: [
              Image.asset(
                'assets/images/ICSearch White Outline_nobg.png',
                height: 48,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Text(
                  'ICSearch',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              _NotificationBellButton(
                unreadCount: unreadNotifications,
                onTap: onNotificationsTap,
              ),
              const SizedBox(width: 14),
              UserAvatar(
                key: const ValueKey('header_profile_avatar'),
                photoUrl: photoUrl,
                size: 42,
                backgroundColor: const Color(0xFFEAEAEA),
                iconColor: AppColors.mainRed,
                onTap: onProfileTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// notif bell button widget
class _NotificationBellButton extends StatelessWidget {
  final int unreadCount;
  final VoidCallback? onTap;

  const _NotificationBellButton({
    required this.unreadCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const ValueKey('header_notifications_button'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
              size: 28,
            ),
            if (unreadCount > 0)
              Positioned(
                top: -2,
                right: -3,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF5A36),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
