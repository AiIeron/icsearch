import 'package:firebase_core/firebase_core.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/app_user.dart';
import '../../models/found_item.dart';
import '../../services/firestore_service.dart';
import '../theme/app_colors.dart';
import 'common_widgets.dart';

// Compact found item card shared by the Home directory and My Reports grids.
class FoundItemCard extends StatelessWidget {
  final FoundItem item;
  final VoidCallback onTap;
  final int pendingClaimCount;

  const FoundItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.pendingClaimCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return InkWell(
      key: ValueKey('item_card_${item.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 0.9),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: double.infinity,
                  color: AppColors.imagePlaceholder,
                  child: Center(
                    child: Icon(
                      item.placeholderIcon,
                      size: 36,
                      color: AppColors.subText.withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 13.5,
                        ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  item.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 11,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              item.roomNumber,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 11.5,
                  ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: item.status.backgroundColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                item.statusLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: item.status.textColor,
                ),
              ),
            ),
            if (pendingClaimCount > 0) ...[
              const SizedBox(height: 8),
              const Divider(height: 1, thickness: 0.8),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.groups_outlined,
                    size: 16,
                    color: AppColors.mainRed,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '$pendingClaimCount Claim Request${pendingClaimCount == 1 ? '' : 's'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.mainRed,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Reusable found item summary block used in View Details, Claim, and Manage overlays.
class ItemSummaryHeader extends StatelessWidget {
  final FoundItem item;
  final bool showPoster;

  const ItemSummaryHeader({
    super.key,
    required this.item,
    this.showPoster = true,
  });

  void _showPosterProfile(BuildContext context) {
    showPosterProfileDialog(
      context,
      posterId: item.posterId,
      posterName: item.posterName,
      posterEmail: item.posterEmail,
      posterPhotoUrl: item.posterPhotoUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('MMM d, y').format(item.dateFound);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxColor =
        isDark ? AppColors.darkBorder : AppColors.imagePlaceholder;
    final iconColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.subText.withValues(alpha: 0.85);
    final canWatchUser =
        item.posterId.isNotEmpty && Firebase.apps.isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: boxColor,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Center(
            child: Icon(
              item.placeholderIcon,
              size: 40,
              color: iconColor,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _MetaLabel(
                      icon: Icons.location_on_outlined,
                      label: item.roomNumber,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MetaLabel(
                      icon: Icons.view_column_outlined,
                      label: item.category,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _MetaLabel(
                    icon: Icons.today_outlined,
                    label: formattedDate,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: item.status.backgroundColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.statusLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: item.status.textColor,
                      ),
                    ),
                  ),
                ],
              ),
              if (showPoster) ...[
                const SizedBox(height: 6),
                InkWell(
                  key: const ValueKey('summary_poster_button'),
                  onTap: () => _showPosterProfile(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: canWatchUser
                        ? StreamBuilder<AppUser?>(
                            stream: FirestoreService()
                                .watchUserProfile(item.posterId),
                            builder: (context, snapshot) {
                              final remote = snapshot.data;
                              final resolvedPhoto =
                                  (remote?.photoUrl ?? '').trim().isNotEmpty
                                      ? remote!.photoUrl
                                      : item.posterPhotoUrl;
                              final resolvedName =
                                  (remote?.displayName ?? '').trim().isNotEmpty
                                      ? remote!.displayName
                                      : item.posterName;
                              return _PosterLinkRow(
                                photoUrl: resolvedPhoto,
                                posterName: resolvedName,
                              );
                            },
                          )
                        : _PosterLinkRow(
                            photoUrl: item.posterPhotoUrl,
                            posterName: item.posterName,
                          ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// Groups poster avatar and name into a clickable row.
class _PosterLinkRow extends StatelessWidget {
  final String? photoUrl;
  final String posterName;

  const _PosterLinkRow({
    required this.photoUrl,
    required this.posterName,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        UserAvatar(
          photoUrl: photoUrl,
          size: 18,
          backgroundColor: const Color(0xFFEAEAEA),
          iconColor: AppColors.mainRed,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            posterName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.mainRed,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.mainRed,
            ),
          ),
        ),
      ],
    );
  }
}

// Opens the poster's full profile, contact details, and contributions count.
Future<void> showPosterProfileDialog(
  BuildContext context, {
  required String posterId,
  required String posterName,
  String posterEmail = '',
  String? posterPhotoUrl,
}) {
  return AppPrompt.showAnimatedDialog<void>(
    context,
    builder: (_) => _SeeProfileDialog(
      posterId: posterId,
      posterName: posterName,
      posterEmail: posterEmail,
      posterPhotoUrl: posterPhotoUrl,
    ),
  );
}

// Overlay showing the poster's full profile, contact details, and number of contributions.
class _SeeProfileDialog extends StatelessWidget {
  final String posterId;
  final String posterName;
  final String posterEmail;
  final String? posterPhotoUrl;

  const _SeeProfileDialog({
    required this.posterId,
    required this.posterName,
    this.posterEmail = '',
    this.posterPhotoUrl,
  });

  String _formatPhoneForDisplay(String rawPhone) {
    final trimmed = rawPhone.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('+63 ')) {
      return '+63 | ${trimmed.substring(4)}';
    }
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final canWatch = posterId.isNotEmpty && Firebase.apps.isNotEmpty;
    final firestore = canWatch ? FirestoreService() : null;

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: StreamBuilder<AppUser?>(
          stream: firestore?.watchUserProfile(posterId),
          builder: (context, userSnap) {
            final user = userSnap.data;
            final displayName = (user?.displayName ?? '').trim().isNotEmpty
                ? user!.displayName
                : posterName;
            final email = (user?.email ?? '').trim().isNotEmpty
                ? user!.email
                : posterEmail;
            final photoUrl = (user?.photoUrl ?? '').trim().isNotEmpty
                ? user!.photoUrl
                : posterPhotoUrl;
            final phone = _formatPhoneForDisplay(user?.phoneNumber ?? '');
            final facebook = (user?.facebookLink ?? '').trim();

            return StreamBuilder<int>(
              stream: firestore?.watchReturnedCountForUser(posterId),
              builder: (context, countSnap) {
                final returnedCount =
                    countSnap.data ?? (user?.itemsHelpedCount ?? 0);

                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 88,
                          width: double.infinity,
                          color: AppColors.mainTexts,
                          alignment: Alignment.topRight,
                          padding: const EdgeInsets.only(top: 10, right: 10),
                          child: IconButton(
                            key: const ValueKey('see_profile_close_button'),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(height: 64),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            displayName,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          child: Divider(height: 1),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Column(
                            children: [
                              _ProfileDetailRow(
                                icon: Icons.mail_outline_rounded,
                                text: email.isEmpty
                                    ? 'No UST email listed'
                                    : email,
                                isMuted: email.isEmpty,
                              ),
                              const SizedBox(height: 12),
                              _ProfileDetailRow(
                                icon: Icons.phone_outlined,
                                text: phone.isEmpty
                                    ? 'No phone number added'
                                    : phone,
                                isMuted: phone.isEmpty,
                              ),
                              const SizedBox(height: 12),
                              _ProfileDetailRow(
                                icon: Icons.facebook,
                                text: facebook.isEmpty
                                    ? 'No Facebook link added'
                                    : facebook,
                                isMuted: facebook.isEmpty,
                              ),
                            ],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          child: Divider(height: 1),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 22),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.description_outlined,
                                size: 20,
                                color: AppColors.mainRed,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      color: onSurface,
                                    ),
                                    children: [
                                      const TextSpan(text: 'has helped find '),
                                      TextSpan(
                                        text: '$returnedCount',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      TextSpan(
                                        text: returnedCount == 1
                                            ? ' item'
                                            : ' items',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      top: 38,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: cardBg,
                          shape: BoxShape.circle,
                        ),
                        child: UserAvatar(
                          photoUrl: photoUrl,
                          size: 100,
                          backgroundColor: const Color(0xFFEAEAEA),
                          iconColor: AppColors.mainRed,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// Row displaying a detail about the profile, such as a bio or contact information.
// Helper method.
class _ProfileDetailRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isMuted;

  const _ProfileDetailRow({
    required this.icon,
    required this.text,
    this.isMuted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? AppColors.darkTextSecondary : AppColors.subText;
    final textColor =
        isMuted ? mutedColor : Theme.of(context).colorScheme.onSurface;

    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.mainRed),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

// Displays metadata for item summary.
class _MetaLabel extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaLabel({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.headlineMedium?.color ??
        Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: textColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
          ),
        ),
      ],
    );
  }
}
