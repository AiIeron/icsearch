import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/app_user.dart';
import '../../models/found_item.dart';
import '../../services/firestore_service.dart';
import '../theme/app_colors.dart';

// Center confirmation prompts to display confirmation messages.
class AppPrompt {
  AppPrompt._();

  static Future<void> showSuccess(
    BuildContext context, {
    required String title,
    required String message,
    String buttonLabel = 'OK',
  }) {
    return _show(
      context,
      icon: Icons.check_circle_rounded,
      iconColor: const Color(0xFF2E7D32),
      title: title,
      message: message,
      buttonLabel: buttonLabel,
    );
  }

  static Future<void> showError(
    BuildContext context, {
    required String title,
    required String message,
    String buttonLabel = 'OK',
  }) {
    return _show(
      context,
      icon: Icons.error_outline_rounded,
      iconColor: AppColors.mainRed,
      title: title,
      message: message,
      buttonLabel: buttonLabel,
    );
  }

  static Future<void> showInfo(
    BuildContext context, {
    required String title,
    required String message,
    String buttonLabel = 'OK',
  }) {
    return _show(
      context,
      icon: Icons.info_outline_rounded,
      iconColor: AppColors.mainRed,
      title: title,
      message: message,
      buttonLabel: buttonLabel,
    );
  }

  // Opens a centered dialog with a smooth fade and scale ease-in animation.
  static Future<T?> showAnimatedDialog<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (dialogContext, _, _) => builder(dialogContext),
      transitionBuilder: (dialogContext, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  // Shared notifications panel showing only new messages and report claim requests.
  static Future<void> showNotificationsPanel(
    BuildContext context, {
    required bool enabled,
    Listenable? listenable,
    required List<AppNotification> Function() notificationsBuilder,
    VoidCallback? onMarkAllRead,
    ValueChanged<AppNotification>? onNotificationTap,
  }) {
    return showAnimatedDialog<void>(
      context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final maxHeight = MediaQuery.sizeOf(ctx).height * 0.72;
        return Dialog(
          backgroundColor:
              isDark ? AppColors.darkCardSurface : AppColors.cardSurface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          clipBehavior: Clip.antiAlias,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 412, maxHeight: maxHeight),
            child: listenable == null
                ? _NotificationsPanelBody(
                    enabled: enabled,
                    notifications: notificationsBuilder(),
                    onMarkAllRead: onMarkAllRead,
                    onNotificationTap: onNotificationTap,
                  )
                : ListenableBuilder(
                    listenable: listenable,
                    builder: (_, _) => _NotificationsPanelBody(
                      enabled: enabled,
                      notifications: notificationsBuilder(),
                      onMarkAllRead: onMarkAllRead,
                      onNotificationTap: onNotificationTap,
                    ),
                  ),
          ),
        );
      },
    );
  }

  static Future<void> _show(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String buttonLabel,
  }) {
    return showAnimatedDialog<void>(
      context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).brightness == Brightness.dark
            ? AppColors.darkCardSurface
            : AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(icon, color: iconColor, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 13.5, height: 1.4),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

// Centers the phone-sized ICSearch layout on desktop web browsers while fillng mobile screens.
class ResponsiveShell extends StatelessWidget {
  final Widget child;

  const ResponsiveShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= 540) {
      return child;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark ? const Color(0xFF0C0B0E) : const Color(0xFFE7E5E5),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRect(child: child),
        ),
      ),
    );
  }
}

// Renders either a network image URL or a base64 data URI cleanly.
class ProofImageView extends StatelessWidget {
  final String source;
  final BoxFit fit;
  final double? width;
  final double? height;

  const ProofImageView({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  static Uint8List? decodeDataUri(String uri) {
    if (!uri.startsWith('data:')) return null;
    final commaIdx = uri.indexOf(',');
    if (commaIdx == -1) return null;
    return base64Decode(uri.substring(commaIdx + 1));
  }

  // Picks an image from the gallery and returns a compact JPEG.
  static Future<String?> pickCompactJpegDataUri({
    int maxWidth = 900,
    int quality = 75,
  }) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final rawBytes = await picked.readAsBytes();
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      return 'data:image/jpeg;base64,${base64Encode(rawBytes)}';
    }
    final resized = decoded.width > maxWidth
        ? img.copyResize(decoded, width: maxWidth)
        : decoded;
    final jpgBytes = img.encodeJpg(resized, quality: quality);
    return 'data:image/jpeg;base64,${base64Encode(jpgBytes)}';
  }

  @override
  Widget build(BuildContext context) {
    final dataBytes = decodeDataUri(source);
    if (dataBytes != null) {
      return Image.memory(
        dataBytes,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    return Image.network(
      source,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      color: const Color(0xFFE0E0E0),
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image_outlined, size: 32),
    );
  }
}

class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final double size;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    this.photoUrl,
    this.size = 44,
    this.backgroundColor = const Color(0xFFD9D9D9),
    this.iconColor = const Color(0xFF525252),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = photoUrl?.trim() ?? '';
    final hasPhoto = trimmed.isNotEmpty;
    final dataBytes = hasPhoto ? ProofImageView.decodeDataUri(trimmed) : null;

    Widget imageWidget;
    if (!hasPhoto) {
      imageWidget = _fallbackIcon();
    } else if (dataBytes != null) {
      imageWidget = Image.memory(
        dataBytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackIcon(),
      );
    } else {
      imageWidget = Image.network(
        trimmed,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackIcon(),
      );
    }

    final avatar = ClipOval(
      child: Container(
        width: size,
        height: size,
        color: backgroundColor,
        child: imageWidget,
      ),
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }

  Widget _fallbackIcon() {
    return Center(
      child: Icon(
        Icons.person_rounded,
        size: size * 0.56,
        color: iconColor,
      ),
    );
  }
}

// Load current user profile from Firestore and display live updates to the avatar.
class LiveUserAvatar extends StatelessWidget {
  final String userId;
  final String? fallbackPhotoUrl;
  final double size;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const LiveUserAvatar({
    super.key,
    required this.userId,
    this.fallbackPhotoUrl,
    this.size = 44,
    this.backgroundColor = const Color(0xFFD9D9D9),
    this.iconColor = const Color(0xFF525252),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (userId.isEmpty || Firebase.apps.isEmpty) {
      return UserAvatar(
        photoUrl: fallbackPhotoUrl,
        size: size,
        backgroundColor: backgroundColor,
        iconColor: iconColor,
        onTap: onTap,
      );
    }

    return StreamBuilder<AppUser?>(
      stream: FirestoreService().watchUserProfile(userId),
      builder: (context, snapshot) {
        final livePhoto = snapshot.data?.photoUrl?.trim();
        final resolved = (livePhoto != null && livePhoto.isNotEmpty)
            ? livePhoto
            : fallbackPhotoUrl;

        return UserAvatar(
          photoUrl: resolved,
          size: size,
          backgroundColor: backgroundColor,
          iconColor: iconColor,
          onTap: onTap,
        );
      },
    );
  }
}

// Top crimson brand header featuring the white ICSearch logo, notification bell badge, and top-right user profile picture.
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

// Notif bell button widget.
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

// Placeholder layout for tabs that are still in progress.
// Don't remove until everything is implemented, as this is used for the Map and Profile tabs.
class PlaceholderTabView extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const PlaceholderTabView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 110),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.mainRed.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 34, color: AppColors.mainRed),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsPanelBody extends StatelessWidget {
  final bool enabled;
  final List<AppNotification> notifications;
  final VoidCallback? onMarkAllRead;
  final ValueChanged<AppNotification>? onNotificationTap;

  const _NotificationsPanelBody({
    required this.enabled,
    required this.notifications,
    this.onMarkAllRead,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final borderColor =
        isDark ? AppColors.darkBorder : const Color(0x807D7D7D);
    final items = notifications
        .where(
          (n) =>
              n.type == NotificationType.newMessage ||
              n.type == NotificationType.newClaimRequest,
        )
        .toList(growable: false);
    final unreadCount = items.where((n) => !n.isRead).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Notifications',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                    ),
              ),
              const Spacer(),
              if (enabled && unreadCount > 0 && onMarkAllRead != null)
                TextButton(
                  key: const ValueKey('notifications_mark_all_read_btn'),
                  onPressed: onMarkAllRead,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.mainRed,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text(
                    'Mark all read',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              IconButton(
                key: const ValueKey('notifications_close_button'),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          Text(
            'New messages and claim requests on your reports.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                ),
          ),
          const SizedBox(height: 14),
          if (!enabled)
            _NotificationsEmptyBox(
              icon: Icons.notifications_off_outlined,
              title: 'Notifications Disabled',
              subtitle:
                  'Enable notifications in Profile > Settings to see new messages and report requests.',
              borderColor: borderColor,
            )
          else if (items.isEmpty)
            _NotificationsEmptyBox(
              icon: Icons.notifications_none_rounded,
              title: 'No new notifications',
              subtitle:
                  'New messages and requests on your reports will appear here.',
              borderColor: borderColor,
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final notification = items[index];
                  final isMessage =
                      notification.type == NotificationType.newMessage;
                  final timeLabel = notification.createdAt == null
                      ? 'Just now'
                      : DateFormat('MMM d • h:mm a')
                          .format(notification.createdAt!);

                  return InkWell(
                    key: ValueKey('notification_item_${notification.id}'),
                    onTap: () => onNotificationTap?.call(notification),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: notification.isRead
                              ? borderColor
                              : AppColors.mainRed.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.mainRed.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isMessage
                                  ? Icons.chat_bubble_outline_rounded
                                  : Icons.assignment_outlined,
                              size: 18,
                              color: AppColors.mainRed,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notification.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        fontSize: 13.5,
                                        fontWeight: notification.isRead
                                            ? FontWeight.w500
                                            : FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  notification.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  timeLabel,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          if (!notification.isRead) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(top: 6),
                              decoration: const BoxDecoration(
                                color: AppColors.mainRed,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationsEmptyBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color borderColor;

  const _NotificationsEmptyBox({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32, color: AppColors.mainRed),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                ),
          ),
        ],
      ),
    );
  }
}

// Reusable action row for grouped card menus (details, manage report, profile).
class CardActionRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final double iconSize;
  final double iconTextGap;
  final double labelFontSize;
  final FontWeight labelFontWeight;
  final EdgeInsetsGeometry padding;
  final double chevronSize;
  final String label;
  final String? trailingHint;
  final VoidCallback? onTap;

  const CardActionRow({
    super.key,
    required this.icon,
    this.iconColor,
    this.iconSize = 22,
    this.iconTextGap = 14,
    this.labelFontSize = 13.5,
    this.labelFontWeight = FontWeight.w500,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.chevronSize = 20,
    required this.label,
    this.trailingHint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Icon(icon, size: iconSize, color: iconColor ?? textColor),
            SizedBox(width: iconTextGap),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: labelFontSize,
                  fontWeight: labelFontWeight,
                  color: textColor,
                ),
              ),
            ),
            if (trailingHint != null) ...[
              Text(
                trailingHint!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                    ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(
              Icons.chevron_right_rounded,
              size: chevronSize,
              color: textColor,
            ),
          ],
        ),
      ),
    );
  }
}

// Shared moderation flag dialog used by ItemDetailsSheet and ClaimDetailsSheet 
// this is used in reporting posts (open-ended, for students to see if may mali sa post like troll posts, etc.)
Future<void> showReportPostDialog(
  BuildContext context, {
  required String itemId,
  required String itemName,
  String itemCategory = '',
  String itemRoom = '',
  String posterId = '',
  String posterName = '',
  String posterEmail = '',
  required String reporterId,
  String reporterName = '',
  required String reporterEmail,
  FirestoreService? firestoreService,
}) async {
  final reasonController = TextEditingController();
  String? errorText;
  final reason = await AppPrompt.showAnimatedDialog<String>(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        backgroundColor: Theme.of(ctx).brightness == Brightness.dark
            ? AppColors.darkCardSurface
            : AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Report Post'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          onChanged: (_) {
            if (errorText != null) {
              setDialogState(() => errorText = null);
            }
          },
          decoration: InputDecoration(
            hintText: 'Why are you reporting this post?',
            errorText: errorText,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = reasonController.text.trim();
              if (text.isEmpty) {
                setDialogState(
                  () => errorText = 'Please enter a reason before submitting.',
                );
                return;
              }
              Navigator.of(ctx).pop(text);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    ),
  );
  reasonController.dispose();

  if (reason == null || !context.mounted) return;
  try {
    await (firestoreService ?? FirestoreService()).reportPost(
      itemId: itemId,
      itemName: itemName,
      itemCategory: itemCategory,
      itemRoom: itemRoom,
      posterId: posterId,
      posterName: posterName,
      posterEmail: posterEmail,
      reporterId: reporterId,
      reporterName: reporterName,
      reporterEmail: reporterEmail,
      reason: reason,
    );
    if (!context.mounted) return;
    await AppPrompt.showSuccess(
      context,
      title: 'Post Reported',
      message: 'Thank you. Your report has been sent to admins for review.',
    );
  } catch (e) {
    if (!context.mounted) return;
    await AppPrompt.showError(
      context,
      title: 'Report Failed',
      message: 'Could not submit post report. ($e)',
    );
  }
}
