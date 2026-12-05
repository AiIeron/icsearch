import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_widgets.dart';
import '../../models/found_item.dart';
import '../../viewmodels/my_reports_viewmodel.dart';

// Opens the View Claim Request popup dialog (Pending, Approved, or Rejected)
Future<void> showClaimDetailsSheet(
  BuildContext context, {
  required ClaimRequest claim,
  required MyReportsViewModel viewModel,
  required String currentUserId,
  required String currentUserName,
  required String currentUserEmail,
  VoidCallback? onMessagePoster,
}) {
  return AppPrompt.showAnimatedDialog<void>(
    context,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final maxHeight = MediaQuery.sizeOf(ctx).height * 0.84;
      return Dialog(
        backgroundColor:
            isDark ? AppColors.darkCardSurface : AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 412, maxHeight: maxHeight),
          child: _ClaimDetailsSheet(
            claim: claim,
            viewModel: viewModel,
            currentUserId: currentUserId,
            currentUserName: currentUserName,
            currentUserEmail: currentUserEmail,
            onMessagePoster: onMessagePoster,
          ),
        ),
      );
    },
  );
}

class _ClaimDetailsSheet extends StatefulWidget {
  final ClaimRequest claim;
  final MyReportsViewModel viewModel;
  final String currentUserId;
  final String currentUserName;
  final String currentUserEmail;
  final VoidCallback? onMessagePoster;

  const _ClaimDetailsSheet({
    required this.claim,
    required this.viewModel,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserEmail,
    this.onMessagePoster,
  });

  @override
  State<_ClaimDetailsSheet> createState() => _ClaimDetailsSheetState();
}

class _ClaimDetailsSheetState extends State<_ClaimDetailsSheet> {
  bool _isArchiving = false;

  Future<void> _handleArchiveToggle() async {
    if (_isArchiving) return;
    final archive = !widget.claim.isArchived;
    setState(() => _isArchiving = true);
    try {
      await widget.viewModel.archiveClaim(widget.claim.id, archived: archive);
      if (!mounted) return;
      await AppPrompt.showSuccess(
        context,
        title: archive ? 'Request Archived' : 'Request Restored',
        message: archive
            ? 'Moved to Claim History in your profile.'
            : 'Restored to My Claim Requests.',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Update Failed',
        message: 'Could not update claim archive status. ($e)',
      );
    } finally {
      if (mounted) setState(() => _isArchiving = false);
    }
  }

  void _showProofDialog(BuildContext context, String source) {
    AppPrompt.showAnimatedDialog<void>(
      context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ProofImageView(source: source, fit: BoxFit.contain),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final claim = widget.claim;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final cardBorder =
        isDark ? AppColors.darkBorder : const Color(0x807D7D7D);
    final boxColor = isDark ? AppColors.darkBorder : AppColors.imagePlaceholder;
    final infoBg =
        isDark ? AppColors.darkScaffoldBackground : AppColors.scaffoldBackground;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final formattedDate = claim.createdAt == null
        ? 'Just now'
        : DateFormat('MMM d, y').format(claim.createdAt!);

    final reason = (claim.rejectionReason ?? '').trim();
    final description = (claim.verificationDescription ?? '').trim();
    final proof = (claim.proofImageData ?? '').trim();
    final canToggleArchive = claim.status != ClaimStatus.pending &&
        (!claim.isAutoArchived || claim.isArchived);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Claim Details',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                    ),
              ),
              const Spacer(),
              IconButton(
                key: const ValueKey('claim_details_close_btn'),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: boxColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  FoundItem.iconForCategory(claim.itemCategory),
                  size: 40,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.subText.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      claim.itemName,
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
                          child: _InlineMeta(
                            icon: Icons.location_on_outlined,
                            label: claim.itemRoom,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _InlineMeta(
                            icon: Icons.view_column_outlined,
                            label: claim.itemCategory,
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
                        _InlineMeta(
                          icon: Icons.today_outlined,
                          label: formattedDate,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: claim.status.backgroundColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            claim.status.label,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: claim.status.textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => showPosterProfileDialog(
                        context,
                        posterId: claim.posterId,
                        posterName: claim.posterName,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LiveUserAvatar(
                              userId: claim.posterId,
                              size: 18,
                              backgroundColor: const Color(0xFFEAEAEA),
                              iconColor: AppColors.mainRed,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                claim.posterName,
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
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (claim.status == ClaimStatus.rejected) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: BoxDecoration(
                color: infoBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reason',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 16,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.subText,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    reason.isNotEmpty ? reason : 'No rejection reason provided.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
          ] else if (claim.status == ClaimStatus.pending) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: BoxDecoration(
                color: infoBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pending Review',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 16,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.subText,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description.isNotEmpty
                        ? description
                        : 'Waiting for ${claim.posterName} to review your claim.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: textColor,
                    ),
                  ),
                  if (proof.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _showProofDialog(context, proof),
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: const Text('View Submitted Proof'),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Actions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorder),
            ),
            child: Column(
              children: [
                CardActionRow(
                  key: const ValueKey('claim_details_message_poster_btn'),
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'Message the poster',
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onMessagePoster?.call();
                  },
                ),
                const Divider(height: 1, thickness: 0.8),
                CardActionRow(
                  key: const ValueKey('claim_details_report_post_btn'),
                  icon: Icons.flag_outlined,
                  label: 'Report Post',
                  onTap: () => showReportPostDialog(
                    context,
                    itemId: claim.itemId,
                    itemName: claim.itemName,
                    itemCategory: claim.itemCategory,
                    itemRoom: claim.itemRoom,
                    posterId: claim.posterId,
                    posterName: claim.posterName,
                    reporterId: widget.currentUserId,
                    reporterName: widget.currentUserName,
                    reporterEmail: widget.currentUserEmail,
                  ),
                ),
                if (canToggleArchive) ...[
                  const Divider(height: 1, thickness: 0.8),
                  CardActionRow(
                    key: const ValueKey('claim_details_archive_btn'),
                    icon: claim.isArchived
                        ? Icons.unarchive_outlined
                        : Icons.archive_outlined,
                    iconColor: AppColors.mainRed,
                    label: claim.isArchived
                        ? 'Unarchive Request'
                        : 'Archive Request',
                    onTap: _isArchiving ? null : _handleArchiveToggle,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InlineMeta({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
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
