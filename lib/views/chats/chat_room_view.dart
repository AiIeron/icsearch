import 'package:firebase_core/firebase_core.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_widgets.dart';
import '../../models/chat_models.dart';
import '../../models/found_item.dart';
import '../../services/firestore_service.dart';
import '../../viewmodels/activity_viewmodel.dart';
import '../items/item_details_sheet.dart';
import '../activity/manage_report_sheet.dart';

// Expanded report-linked chat room
// Chat frames for both Poster and Seeker views.
class ChatRoomView extends StatefulWidget {
  final ChatThread thread;
  final String currentUserId;
  final String currentUserName;
  final String currentUserEmail;
  final String? currentUserPhotoUrl;
  final ActivityViewModel? activityViewModel;
  final FirestoreService? firestoreService;
  final List<ChatMessage>? initialMessages;
  final ClaimRequest? initialClaim;

  const ChatRoomView({
    super.key,
    required this.thread,
    required this.currentUserId,
    this.currentUserName = 'Thomasian',
    this.currentUserEmail = '',
    this.currentUserPhotoUrl,
    this.activityViewModel,
    this.firestoreService,
    this.initialMessages,
    this.initialClaim,
  });

  @override
  State<ChatRoomView> createState() => _ChatRoomViewState();
}

class _ChatRoomViewState extends State<ChatRoomView> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;
  bool _isReviewingClaim = false;

  FirestoreService? get _service =>
      widget.firestoreService ??
      (Firebase.apps.isNotEmpty ? FirestoreService() : null);

  @override
  void initState() {
    super.initState();
    _markRead();
  }

  void _markRead() {
    if (widget.thread.isUnreadFor(widget.currentUserId)) {
      _service?.markChatRead(widget.thread.id, widget.currentUserId).catchError(
        (_) {},
      );
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendText() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;
    final service = _service;
    if (service == null) return;

    setState(() => _isSending = true);
    _messageController.clear();
    try {
      await service.sendMessage(
        thread: widget.thread,
        senderId: widget.currentUserId,
        text: text,
      );
    } catch (e) {
      if (!mounted) return;
      _messageController.text = text;
      await AppPrompt.showError(
        context,
        title: 'Send Failed',
        message: 'Could not send message. ($e)',
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _pickAndSendPhoto() async {
    if (_isSending) return;
    final service = _service;
    if (service == null) return;
    try {
      final dataUri = await ProofImageView.pickCompactJpegDataUri();
      if (dataUri == null || !mounted) return;
      setState(() => _isSending = true);
      await service.sendMessage(
        thread: widget.thread,
        senderId: widget.currentUserId,
        imageData: dataUri,
      );
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Photo Failed',
        message: 'Could not send photo. ($e)',
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _reviewClaim(ClaimRequest claim, bool approve) async {
    final service = _service;
    if (service == null || _isReviewingClaim) return;

    String? rejectionReason;
    if (!approve) {
      rejectionReason = await _promptRejectReason();
      if (rejectionReason == null || !mounted) return;
    }

    setState(() => _isReviewingClaim = true);
    try {
      await service.reviewClaimRequest(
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
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Update Failed',
        message: 'Could not update claim. ($e)',
      );
    } finally {
      if (mounted) setState(() => _isReviewingClaim = false);
    }
  }

  Future<String?> _promptRejectReason() async {
    final controller = TextEditingController();
    final result = await AppPrompt.showAnimatedDialog<String>(
      context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Reject Claim Request'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter rejection reason...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              Navigator.of(ctx).pop(text);
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  FoundItem _resolvedItem(FoundItem? liveItem) {
    if (liveItem != null) return liveItem;
    return FoundItem(
      id: widget.thread.itemId,
      name: widget.thread.itemName,
      category: widget.thread.itemCategory,
      roomNumber: widget.thread.itemRoom,
      dateFound: DateTime.now(),
      statusLabel: widget.thread.itemStatusLabel,
      status: widget.thread.itemStatus,
      posterId: widget.thread.posterId,
      posterName: widget.thread.posterName,
      posterEmail: '',
      posterPhotoUrl: widget.thread.posterPhotoUrl,
    );
  }

  void _openReportSummary(BuildContext context, FoundItem? liveItem) {
    final resolved = _resolvedItem(liveItem);
    if (widget.thread.isPoster(widget.currentUserId) &&
        widget.activityViewModel != null) {
      showManageReportSheet(
        context,
        item: resolved,
        viewModel: widget.activityViewModel!,
      );
      return;
    }
    showItemDetailsSheet(
      context,
      item: resolved,
      currentUserId: widget.currentUserId,
      currentUserName: widget.currentUserName,
      currentUserEmail: widget.currentUserEmail,
      currentUserPhotoUrl: widget.currentUserPhotoUrl,
      firestoreService: _service,
    );
  }

  @override
  Widget build(BuildContext context) {
    final otherId = widget.thread.otherUserId(widget.currentUserId);
    final otherName = widget.thread.otherUserName(widget.currentUserId);
    final otherPhoto = widget.thread.otherUserPhotoUrl(widget.currentUserId);
    final isPoster = widget.thread.isPoster(widget.currentUserId);
    final service = _service;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        titleSpacing: 0,
        centerTitle: false,
        title: InkWell(
          key: const ValueKey('chat_room_other_profile'),
          onTap: () => showPosterProfileDialog(
            context,
            posterId: otherId,
            posterName: otherName,
            posterPhotoUrl: otherPhoto,
          ),
          borderRadius: BorderRadius.circular(10),
          child: Row(
            children: [
              LiveUserAvatar(
                userId: otherId,
                fallbackPhotoUrl: otherPhoto,
                size: 36,
                backgroundColor: const Color(0xFFEAEAEA),
                iconColor: AppColors.mainRed,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  otherName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: service == null
                ? _PinnedReportCard(
                    thread: widget.thread,
                    isPoster: isPoster,
                    liveItem: null,
                    claim: widget.initialClaim,
                    isBusy: _isReviewingClaim,
                    onTap: () => _openReportSummary(context, null),
                    onApprove: (c) => _reviewClaim(c, true),
                    onReject: (c) => _reviewClaim(c, false),
                  )
                : StreamBuilder<FoundItem?>(
                    stream: service.watchItem(widget.thread.itemId),
                    builder: (context, itemSnap) {
                      return StreamBuilder<ClaimRequest?>(
                        stream: service.watchClaimForSeeker(
                          itemId: widget.thread.itemId,
                          seekerId: widget.thread.seekerId,
                        ),
                        builder: (context, claimSnap) {
                          return _PinnedReportCard(
                            thread: widget.thread,
                            isPoster: isPoster,
                            liveItem: itemSnap.data,
                            claim: claimSnap.data ?? widget.initialClaim,
                            isBusy: _isReviewingClaim,
                            onTap: () =>
                                _openReportSummary(context, itemSnap.data),
                            onApprove: (c) => _reviewClaim(c, true),
                            onReject: (c) => _reviewClaim(c, false),
                          );
                        },
                      );
                    },
                  ),
          ),
          Expanded(
            child: widget.initialMessages != null || service == null
                ? _MessagesList(
                    messages: widget.initialMessages ?? const [],
                    currentUserId: widget.currentUserId,
                    scrollController: _scrollController,
                  )
                : StreamBuilder<List<ChatMessage>>(
                    stream: service.watchMessages(widget.thread.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          !snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final messages = snapshot.data ?? const [];
                      _markRead();
                      return _MessagesList(
                        messages: messages,
                        currentUserId: widget.currentUserId,
                        scrollController: _scrollController,
                      );
                    },
                  ),
          ),
          _ComposerBar(
            controller: _messageController,
            isSending: _isSending,
            onPickPhoto: _pickAndSendPhoto,
            onSend: _sendText,
          ),
        ],
      ),
    );
  }
}

class _PinnedReportCard extends StatelessWidget {
  final ChatThread thread;
  final bool isPoster;
  final FoundItem? liveItem;
  final ClaimRequest? claim;
  final bool isBusy;
  final VoidCallback? onTap;
  final ValueChanged<ClaimRequest> onApprove;
  final ValueChanged<ClaimRequest> onReject;

  const _PinnedReportCard({
    required this.thread,
    required this.isPoster,
    required this.liveItem,
    required this.claim,
    required this.isBusy,
    this.onTap,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final borderColor =
        isDark ? AppColors.darkBorder : const Color(0x807D7D7D);
    final status = liveItem?.status ?? thread.itemStatus;
    final statusLabel = liveItem?.statusLabel ?? thread.itemStatusLabel;
    final itemName = liveItem?.name ?? thread.itemName;
    final itemRoom = liveItem?.roomNumber ?? thread.itemRoom;
    final itemCategory = liveItem?.category ?? thread.itemCategory;
    final showClaimActions =
        isPoster && claim != null && claim!.status == ClaimStatus.pending;

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: const ValueKey('chat_pinned_report_card'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isPoster && status == ItemStatus.techBooth) ...[
                Container(
                  width: 58,
                  height: 58,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.imagePlaceholder,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: (claim?.proofImageData ?? '').isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: ProofImageView(source: claim!.proofImageData!),
                        )
                      : Icon(
                          FoundItem.iconForCategory(itemCategory),
                          size: 26,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.subText,
                        ),
                ),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            itemName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.mainRed,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.mainRed,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: status.backgroundColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: status.textColor,
                            ),
                          ),
                        ),
                        if (onTap != null) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    if (showClaimActions && claim!.createdAt != null)
                      Text(
                        'Claim requested ${DateFormat('MMM d, y').format(claim!.createdAt!)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                            ),
                      )
                    else ...[
                      Text(
                        itemRoom,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                      Text(
                        itemCategory,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (showClaimActions) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if ((claim!.verificationDescription ?? '').trim().isNotEmpty)
                  Expanded(
                    child: Text(
                      '“${claim!.verificationDescription!.trim()}”',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  )
                else
                  const Spacer(),
                const SizedBox(width: 8),
                ElevatedButton(
                  key: const ValueKey('chat_approve_claim_btn'),
                  onPressed: isBusy ? null : () => onApprove(claim!),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    minimumSize: const Size(68, 30),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  child: const Text(
                    'Approve',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  key: const ValueKey('chat_reject_claim_btn'),
                  onPressed: isBusy ? null : () => onReject(claim!),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mainRed,
                    side: const BorderSide(color: AppColors.mainRed),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    minimumSize: const Size(68, 30),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  child: const Text(
                    'Reject',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ],
          ),
        ),
      ),
    );
  }
}

class _MessagesList extends StatelessWidget {
  final List<ChatMessage> messages;
  final String currentUserId;
  final ScrollController scrollController;

  const _MessagesList({
    required this.messages,
    required this.currentUserId,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Send a message to coordinate returning this item.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final otherBubbleBg =
        isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final otherBorder = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: messages.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final msg = messages[index];
        final isMine = msg.senderId == currentUserId;
        final hasImage = (msg.imageData ?? '').isNotEmpty;
        final timeStr = msg.createdAt == null
            ? 'Just now'
            : DateFormat('h:mm a').format(msg.createdAt!);

        return Align(
          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 270),
            child: Column(
              crossAxisAlignment:
                  isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: hasImage && msg.text.isEmpty
                      ? const EdgeInsets.all(4)
                      : const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                  decoration: BoxDecoration(
                    color: isMine ? AppColors.mainRed : otherBubbleBg,
                    borderRadius: BorderRadius.circular(16),
                    border: isMine ? null : Border.all(color: otherBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasImage)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxHeight: 200,
                              maxWidth: 240,
                            ),
                            child: ProofImageView(
                              source: msg.imageData!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      if (hasImage && msg.text.isNotEmpty)
                        const SizedBox(height: 6),
                      if (msg.text.isNotEmpty)
                        Text(
                          msg.text,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: isMine
                                ? Colors.white
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  timeStr,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ComposerBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onPickPhoto;
  final VoidCallback onSend;

  const _ComposerBar({
    required this.controller,
    required this.isSending,
    required this.onPickPhoto,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mainRed,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            InkWell(
              key: const ValueKey('chat_attach_photo_btn'),
              onTap: isSending ? null : onPickPhoto,
              borderRadius: BorderRadius.circular(20),
              child: const CircleAvatar(
                radius: 19,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.add_rounded,
                  color: AppColors.mainRed,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                key: const ValueKey('chat_message_input'),
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.mainTexts,
                ),
                decoration: InputDecoration(
                  hintText: 'Aa',
                  hintStyle: const TextStyle(color: AppColors.subText),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              key: const ValueKey('chat_send_btn'),
              onPressed: isSending ? null : onSend,
              icon: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
