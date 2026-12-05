import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_widgets.dart';
import '../../models/found_item.dart';
import '../../viewmodels/activity_viewmodel.dart';

// Opens the poster's report management & claim request review popup dialog.
Future<void> showManageReportSheet(
  BuildContext context, {
  required FoundItem item,
  required ActivityViewModel viewModel,
  ValueChanged<ClaimRequest>? onMessageClaimant,
}) {
  return AppPrompt.showAnimatedDialog<void>(
    context,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final maxHeight = MediaQuery.sizeOf(ctx).height * 0.85;
      return Dialog(
        backgroundColor:
            isDark ? AppColors.darkCardSurface : AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 412, maxHeight: maxHeight),
          child: _ManageReportSheet(
            item: item,
            viewModel: viewModel,
            onMessageClaimant: onMessageClaimant,
          ),
        ),
      );
    },
  );
}

class _ManageReportSheet extends StatefulWidget {
  final FoundItem item;
  final ActivityViewModel viewModel;
  final ValueChanged<ClaimRequest>? onMessageClaimant;

  const _ManageReportSheet({
    required this.item,
    required this.viewModel,
    this.onMessageClaimant,
  });

  @override
  State<_ManageReportSheet> createState() => _ManageReportSheetState();
}

class _ManageReportSheetState extends State<_ManageReportSheet> {
  String? _busyKey;

  Future<void> _handleReview(
    FoundItem liveItem,
    ClaimRequest claim,
    bool approve,
  ) async {
    String? rejectionReason;
    if (approve) {
      final confirmed = await _showApproveConfirmationDialog(liveItem, claim);
      if (confirmed != true || !mounted) return;
    } else {
      rejectionReason = await _showRejectReasonDialog();
      if (rejectionReason == null || !mounted) return;
    }

    setState(() => _busyKey = claim.id);
    try {
      await widget.viewModel.reviewClaim(
        claim: claim,
        approve: approve,
        rejectionReason: rejectionReason,
      );
      if (!mounted) return;
      await AppPrompt.showSuccess(
        context,
        title: approve ? 'Claim Approved' : 'Claim Rejected',
        message: approve
            ? '${claim.claimantName} was approved and the item is now marked Returned.'
            : '${claim.claimantName}\'s claim request has been rejected.',
      );
      if (approve && mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Update Failed',
        message: 'Could not update claim: $e',
      );
    } finally {
      if (mounted) setState(() => _busyKey = null);
    }
  }

  Future<String?> _showRejectReasonDialog() async {
    final reasonController = TextEditingController();
    String? errorText;
    final result = await AppPrompt.showAnimatedDialog<String>(
      context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final borderColor =
            isDark ? AppColors.darkBorder : const Color(0xFFADA8AD);
        final inputBg =
            isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
        return StatefulBuilder(
          builder: (ctx, setDialogState) => _ClaimDecisionDialogShell(
            title: 'Reject claim request',
            subtitle: 'Let the requester know why you’re rejecting their claim.',
            fieldLabel: 'Rejection reason',
            confirmLabel: 'Reject Claim',
            confirmKey: const ValueKey('confirm_reject_claim_btn'),
            onConfirm: () {
              final text = reasonController.text.trim();
              if (text.isEmpty) {
                setDialogState(
                  () => errorText = 'Please enter a rejection reason.',
                );
                return;
              }
              Navigator.of(ctx).pop(text);
            },
            body: TextField(
              key: const ValueKey('reject_claim_reason_input'),
              controller: reasonController,
              maxLines: 3,
              minLines: 3,
              style: const TextStyle(fontSize: 12),
              onChanged: (_) {
                if (errorText != null) {
                  setDialogState(() => errorText = null);
                }
              },
              decoration: InputDecoration(
                hintText: 'Enter a reason...',
                hintStyle: Theme.of(ctx)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 12),
                errorText: errorText,
                filled: true,
                fillColor: inputBg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.mainRed,
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    reasonController.dispose();
    return result;
  }

  Future<bool?> _showApproveConfirmationDialog(
    FoundItem liveItem,
    ClaimRequest claim,
  ) {
    final proof = (claim.proofImageData ?? '').trim();
    final description = (claim.verificationDescription ?? '').trim();
    final isTechBooth = proof.isNotEmpty ||
        (description.isEmpty &&
            (liveItem.status == ItemStatus.techBooth ||
                claim.itemStatus == ItemStatus.techBooth));

    return AppPrompt.showAnimatedDialog<bool>(
      context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final boxBg =
            isDark ? AppColors.darkBorder : AppColors.imagePlaceholder;
        final boxBorder =
            isDark ? AppColors.darkBorder : const Color(0xFFADA8AD);

        return _ClaimDecisionDialogShell(
          title: 'Approve Claim Confirmation',
          subtitle: 'Are you sure you want to approve this claim?',
          fieldLabel: isTechBooth
              ? 'See the image of their item again...'
              : 'Re-read their description of the item...',
          confirmLabel: 'Approve Claim',
          confirmKey: const ValueKey('confirm_approve_claim_btn'),
          onConfirm: () => Navigator.of(ctx).pop(true),
          body: Container(
            width: double.infinity,
            height: isTechBooth ? 280 : null,
            constraints: isTechBooth
                ? null
                : const BoxConstraints(minHeight: 84),
            clipBehavior: Clip.antiAlias,
            padding: isTechBooth
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: boxBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: boxBorder),
            ),
            child: isTechBooth
                ? (proof.isNotEmpty
                    ? ProofImageView(source: proof, fit: BoxFit.contain)
                    : Center(
                        child: Text(
                          'No proof image uploaded.',
                          style: Theme.of(ctx)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontSize: 12),
                        ),
                      ))
                : Text(
                    description.isNotEmpty
                        ? description
                        : 'No verification description provided.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.mainTexts,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Future<void> _handleSurrenderToTechBooth(FoundItem item) async {
    final chosenBooth = await AppPrompt.showAnimatedDialog<String>(
      context,
      builder: (ctx) => SimpleDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Select Tech Booth'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop('18th Floor Tech Booth'),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text('18th Floor Tech Booth'),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop('19th Floor Tech Booth'),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text('19th Floor Tech Booth'),
            ),
          ),
        ],
      ),
    );
    if (chosenBooth == null || !mounted) return;

    setState(() => _busyKey = 'status_update');
    try {
      await widget.viewModel.updateItemStatus(
        itemId: item.id,
        status: ItemStatus.techBooth,
        statusLabel: chosenBooth,
      );
      if (!mounted) return;
      await AppPrompt.showSuccess(
        context,
        title: 'Status Updated',
        message: '${item.name} is now marked as $chosenBooth.',
      );
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Update Failed',
        message: 'Could not update status. ($e)',
      );
    } finally {
      if (mounted) setState(() => _busyKey = null);
    }
  }

  Future<void> _handleMarkOnHand(FoundItem item) async {
    setState(() => _busyKey = 'status_update');
    try {
      await widget.viewModel.updateItemStatus(
        itemId: item.id,
        status: ItemStatus.onHand,
        statusLabel: ItemStatus.onHand.defaultLabel,
      );
      if (!mounted) return;
      await AppPrompt.showSuccess(
        context,
        title: 'Status Updated',
        message: '${item.name} is now marked as On hand.',
      );
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Update Failed',
        message: 'Could not update status. ($e)',
      );
    } finally {
      if (mounted) setState(() => _busyKey = null);
    }
  }

  Future<void> _handleMarkReturned(FoundItem item) async {
    setState(() => _busyKey = 'mark_returned');
    try {
      await widget.viewModel.markAsReturned(item.id);
      if (!mounted) return;
      await AppPrompt.showSuccess(
        context,
        title: 'Marked as Returned',
        message: '${item.name} moved to Completed Reports.',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Update Failed',
        message: 'Could not mark item as returned. ($e)',
      );
    } finally {
      if (mounted) setState(() => _busyKey = null);
    }
  }

  Future<void> _handleArchiveToggle(FoundItem item, bool archive) async {
    setState(() => _busyKey = 'archive');
    try {
      await widget.viewModel.archiveReport(item.id, archived: archive);
      if (!mounted) return;
      await AppPrompt.showSuccess(
        context,
        title: archive ? 'Report Archived' : 'Report Restored',
        message: archive
            ? '${item.name} moved to Your Contributions.'
            : '${item.name} restored to Completed Reports.',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Update Failed',
        message: 'Could not update archive status. ($e)',
      );
    } finally {
      if (mounted) setState(() => _busyKey = null);
    }
  }

  Future<void> _handleDelete(FoundItem item) async {
    final confirm = await AppPrompt.showAnimatedDialog<bool>(
      context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete Report?'),
        content: Text(
          'Remove "${item.name}" from ICSearch? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _busyKey = 'delete');
    try {
      await widget.viewModel.deleteReport(item.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Delete Failed',
        message: 'Could not delete report. ($e)',
      );
    } finally {
      if (mounted) setState(() => _busyKey = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final borderColor =
        isDark ? AppColors.darkBorder : const Color(0x807D7D7D);
    final emptyBg =
        isDark ? AppColors.darkCardSurface : AppColors.scaffoldBackground;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final liveItem =
            widget.viewModel.findItemById(widget.item.id) ?? widget.item;
        final claims = widget.viewModel.claimsForItem(liveItem.id);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 36, top: 4),
                          child: ItemSummaryHeader(
                            item: liveItem,
                            showPoster: false,
                          ),
                        ),
                        Positioned(
                          top: -6,
                          right: -6,
                          child: IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Divider(height: 1),
                    const SizedBox(height: 16),
                    Text(
                      'Claim Requests (${claims.length})',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 19),
                    ),
                    const SizedBox(height: 10),
                    if (claims.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: emptyBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: Text(
                          'No claim requests have been submitted for this item yet.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (final claim in claims) ...[
                            _ClaimRequestCard(
                              claim: claim,
                              isBusy: _busyKey == claim.id,
                              onApprove: () =>
                                  _handleReview(liveItem, claim, true),
                              onReject: () =>
                                  _handleReview(liveItem, claim, false),
                              onMessage: widget.onMessageClaimant == null
                                  ? null
                                  : () {
                                      Navigator.of(context).pop();
                                      widget.onMessageClaimant!(claim);
                                    },
                            ),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 16),
                    Text(
                      'Actions',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 19),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          if (liveItem.status == ItemStatus.onHand)
                            CardActionRow(
                              key: const ValueKey(
                                'manage_surrender_tech_booth_btn',
                              ),
                              icon: Icons.language_rounded,
                              iconColor: AppColors.mainRed,
                              iconSize: 24,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                              label: 'Mark as Surrendered to Tech Booth',
                              onTap: _busyKey != null
                                  ? null
                                  : () => _handleSurrenderToTechBooth(
                                        liveItem,
                                      ),
                            )
                          else
                            CardActionRow(
                              key: const ValueKey('manage_mark_on_hand_btn'),
                              icon: Icons.front_hand_rounded,
                              iconColor: const Color(0xFF299BF4),
                              iconSize: 24,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                              label: 'Mark as On Hand',
                              onTap: _busyKey != null
                                  ? null
                                  : () => _handleMarkOnHand(liveItem),
                            ),
                          if (liveItem.status != ItemStatus.returned) ...[
                            const Divider(height: 1, thickness: 0.8),
                            CardActionRow(
                              key: const ValueKey(
                                'manage_mark_returned_btn',
                              ),
                              icon: Icons.check_box_rounded,
                              iconColor: const Color(0xFF7BE47B),
                              iconSize: 24,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                              label: 'Mark as Returned',
                              onTap: _busyKey != null
                                  ? null
                                  : () => _handleMarkReturned(liveItem),
                            ),
                          ] else if (!liveItem.isArchived ||
                              !liveItem.isAutoArchived) ...[
                            const Divider(height: 1, thickness: 0.8),
                            CardActionRow(
                              key: const ValueKey('manage_archive_report_btn'),
                              icon: liveItem.isArchived
                                  ? Icons.unarchive_outlined
                                  : Icons.archive_outlined,
                              iconColor: AppColors.mainRed,
                              iconSize: 24,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                              label: liveItem.isArchived
                                  ? 'Unarchive Report'
                                  : 'Archive Report',
                              onTap: _busyKey != null
                                  ? null
                                  : () => _handleArchiveToggle(
                                        liveItem,
                                        !liveItem.isArchived,
                                      ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: 46,
                  height: 46,
                  child: Material(
                    color: AppColors.mainRed,
                    borderRadius: BorderRadius.circular(11),
                    elevation: 2,
                    child: InkWell(
                      key: const ValueKey('manage_delete_report_btn'),
                      borderRadius: BorderRadius.circular(11),
                      onTap: _busyKey != null
                          ? null
                          : () => _handleDelete(liveItem),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ClaimRequestCard extends StatelessWidget {
  final ClaimRequest claim;
  final bool isBusy;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback? onMessage;

  const _ClaimRequestCard({
    required this.claim,
    required this.isBusy,
    required this.onApprove,
    required this.onReject,
    this.onMessage,
  });

  void _showProofFull(BuildContext context, String source) {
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
    final requestDate = claim.createdAt == null
        ? 'Just now'
        : DateFormat('MMM d, y • h:mm a').format(claim.createdAt!);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final cardColor =
        isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final borderColor =
        isDark ? AppColors.darkBorder : const Color(0x807D7D7D);
    final hasDescription = claim.verificationDescription != null &&
        claim.verificationDescription!.trim().isNotEmpty;
    final hasProof =
        claim.proofImageData != null && claim.proofImageData!.isNotEmpty;

    void openClaimantProfile() {
      showPosterProfileDialog(
        context,
        posterId: claim.claimantId,
        posterName: claim.claimantName,
        posterEmail: claim.claimantEmail,
        posterPhotoUrl: claim.claimantPhotoUrl,
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LiveUserAvatar(
            userId: claim.claimantId,
            fallbackPhotoUrl: claim.claimantPhotoUrl,
            size: 40,
            backgroundColor: isDark
                ? AppColors.darkBorder
                : const Color(0xFFD9D9D9),
            iconColor: isDark
                ? AppColors.darkTextSecondary
                : const Color(0xFF525252),
            onTap: openClaimantProfile,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        key: ValueKey('claimant_profile_${claim.id}'),
                        onTap: openClaimantProfile,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            claim.claimantName,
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
                      ),
                    ),
                    if (onMessage != null) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        key: ValueKey('message_claimant_${claim.id}'),
                        tooltip: 'Message claimant',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18,
                          color: AppColors.mainRed,
                        ),
                        onPressed: onMessage,
                      ),
                    ],
                    if (claim.status != ClaimStatus.pending) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: claim.status.backgroundColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          claim.status.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: claim.status.textColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  requestDate,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  claim.contactInfo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 11,
                      ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (hasProof)
                      InkWell(
                        key: ValueKey('see_proof_${claim.id}'),
                        onTap: () => _showProofFull(
                          context,
                          claim.proofImageData!,
                        ),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'See Proof of Claim',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    else if (hasDescription)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 165),
                        child: Text(
                          '“${claim.verificationDescription}”',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                      ),
                    if (claim.status == ClaimStatus.pending)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton(
                            key: ValueKey('approve_claim_${claim.id}'),
                            onPressed: isBusy ? null : onApprove,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              minimumSize: const Size(68, 28),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            child: const Text(
                              'Approve',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          OutlinedButton(
                            key: ValueKey('reject_claim_${claim.id}'),
                            onPressed: isBusy ? null : onReject,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.mainRed,
                              side: const BorderSide(color: AppColors.mainRed),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              minimumSize: const Size(68, 28),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            child: const Text(
                              'Reject',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                if (claim.status == ClaimStatus.rejected &&
                    (claim.rejectionReason ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Rejection reason: ${claim.rejectionReason!.trim()}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.mainRed.withValues(alpha: 0.9),
                    ),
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

// Shared centered white dialog shell for Reject claim and Approve claim prompts.
class _ClaimDecisionDialogShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final String fieldLabel;
  final String confirmLabel;
  final Key confirmKey;
  final VoidCallback onConfirm;
  final Widget body;

  const _ClaimDecisionDialogShell({
    required this.title,
    required this.subtitle,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.confirmKey,
    required this.onConfirm,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final borderColor =
        isDark ? AppColors.darkBorder : const Color(0xFFADA8AD);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Dialog(
      backgroundColor: cardBg,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                fieldLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: onSurface,
                ),
              ),
              const SizedBox(height: 6),
              body,
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: cardBg,
                      foregroundColor: onSurface,
                      side: BorderSide(color: borderColor),
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    key: confirmKey,
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mainRed,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    child: Text(
                      confirmLabel,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
