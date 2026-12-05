import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_widgets.dart';
import '../../models/found_item.dart';
import '../../services/firestore_service.dart';

// Opens the View Details popup dialog in the center for a [FoundItem].
Future<void> showItemDetailsSheet(
  BuildContext context, {
  required FoundItem item,
  required String currentUserId,
  required String currentUserName,
  required String currentUserEmail,
  String? currentUserPhotoUrl,
  FirestoreService? firestoreService,
  VoidCallback? onOpenMyReports,
}) {
  return AppPrompt.showAnimatedDialog<void>(
    context,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return Dialog(
        backgroundColor:
            isDark ? AppColors.darkCardSurface : AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 412),
          child: _ItemDetailsSheet(
            item: item,
            currentUserId: currentUserId,
            currentUserName: currentUserName,
            currentUserEmail: currentUserEmail,
            currentUserPhotoUrl: currentUserPhotoUrl,
            firestoreService: firestoreService,
            onOpenMyReports: onOpenMyReports,
          ),
        ),
      );
    },
  );
}

// Opens either the Ownership Verification form (On hand) or the Proof of Claim
// photo upload form (Tech Booth), returning `true` when submitted.
Future<bool?> showClaimFormSheet(
  BuildContext context, {
  required FoundItem item,
  required String currentUserId,
  required String currentUserName,
  required String currentUserEmail,
  String? currentUserPhotoUrl,
  FirestoreService? firestoreService,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (_) => ClaimFormSheet(
      item: item,
      currentUserId: currentUserId,
      currentUserName: currentUserName,
      currentUserEmail: currentUserEmail,
      currentUserPhotoUrl: currentUserPhotoUrl,
      firestoreService: firestoreService,
    ),
  );
}

class _ItemDetailsSheet extends StatelessWidget {
  final FoundItem item;
  final String currentUserId;
  final String currentUserName;
  final String currentUserEmail;
  final String? currentUserPhotoUrl;
  final FirestoreService? firestoreService;
  final VoidCallback? onOpenMyReports;

  const _ItemDetailsSheet({
    required this.item,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserEmail,
    this.currentUserPhotoUrl,
    this.firestoreService,
    this.onOpenMyReports,
  });

  Future<void> _handleClaimTap(BuildContext context) async {
    if (item.status == ItemStatus.returned) {
      await AppPrompt.showInfo(
        context,
        title: 'Item Already Returned',
        message: 'This found item has already been returned to its owner.',
      );
      return;
    }

    if (item.posterId == currentUserId) {
      Navigator.of(context).pop();
      onOpenMyReports?.call();
      return;
    }

    final submitted = await showClaimFormSheet(
      context,
      item: item,
      currentUserId: currentUserId,
      currentUserName: currentUserName,
      currentUserEmail: currentUserEmail,
      currentUserPhotoUrl: currentUserPhotoUrl,
      firestoreService: firestoreService,
    );
    if (submitted == true && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleReportPost(BuildContext context) async {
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
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Report Post'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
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
            ],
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
        itemId: item.id,
        itemName: item.name,
        itemCategory: item.category,
        itemRoom: item.roomNumber,
        posterId: item.posterId,
        posterName: item.posterName,
        posterEmail: item.posterEmail,
        reporterId: currentUserId,
        reporterName: currentUserName,
        reporterEmail: currentUserEmail,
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

  @override
  Widget build(BuildContext context) {
    final isOwnPost = item.posterId == currentUserId;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final cardBorder =
        isDark ? AppColors.darkBorder : const Color(0x807D7D7D);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'View Details',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                    ),
              ),
              const Spacer(),
              IconButton(
                key: const ValueKey('details_close_button'),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          Text(
            isOwnPost
                ? 'This is your posted report. Open My Reports to manage claims or update its status.'
                : 'Check out what it is, where it’s found, who found it, and see if you want to claim or message the poster!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                ),
          ),
          const SizedBox(height: 16),
          ItemSummaryHeader(item: item),
          const SizedBox(height: 20),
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
                if (!isOwnPost) ...[
                  CardActionRow(
                    key: const ValueKey('details_message_poster_action'),
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Message the poster',
                    trailingHint: '',
                    onTap: () => AppPrompt.showInfo(
                      context,
                      title: '',
                      message: '',
                    ),
                  ),
                  const Divider(height: 1, thickness: 0.8),
                ],
                CardActionRow(
                  key: const ValueKey('details_claim_action'),
                  icon: Icons.assignment_outlined,
                  label: isOwnPost
                      ? 'Manage in My Reports'
                      : 'Claim this item',
                  onTap: () => _handleClaimTap(context),
                ),
                if (!isOwnPost) ...[
                  const Divider(height: 1, thickness: 0.8),
                  CardActionRow(
                    key: const ValueKey('details_report_post_action'),
                    icon: Icons.flag_outlined,
                    label: 'Report Post',
                    onTap: () => _handleReportPost(context),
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

class ClaimFormSheet extends StatefulWidget {
  final FoundItem item;
  final String currentUserId;
  final String currentUserName;
  final String currentUserEmail;
  final String? currentUserPhotoUrl;
  final FirestoreService? firestoreService;

  const ClaimFormSheet({
    super.key,
    required this.item,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserEmail,
    this.currentUserPhotoUrl,
    this.firestoreService,
  });

  @override
  State<ClaimFormSheet> createState() => _ClaimFormSheetState();
}

class _ClaimFormSheetState extends State<ClaimFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _contactController;
  final _descriptionController = TextEditingController();

  String? _proofImageData;
  String? _photoError;
  bool _isSubmitting = false;

  bool get _isTechBooth => widget.item.status == ItemStatus.techBooth;
  FirestoreService get _firestoreService =>
      widget.firestoreService ?? FirestoreService();

  @override
  void initState() {
    super.initState();
    _contactController = TextEditingController(text: widget.currentUserEmail);
  }

  @override
  void dispose() {
    _contactController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickProofPhoto() async {
    try {
      final dataUri = await ProofImageView.pickCompactJpegDataUri();
      if (dataUri == null || !mounted) return;
      setState(() {
        _proofImageData = dataUri;
        _photoError = null;
      });
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Image Selection Failed',
        message: 'Could not load the selected photo. ($e)',
      );
    }
  }

  Future<void> _submitClaim() async {
    FocusScope.of(context).unfocus();
    final validFields = _formKey.currentState?.validate() ?? false;
    if (_isTechBooth && _proofImageData == null) {
      setState(() => _photoError = 'Please upload proof of claiming the item.');
      return;
    }
    if (!validFields || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    try {
      await _firestoreService.submitClaimRequest(
        item: widget.item,
        claimantId: widget.currentUserId,
        claimantName: widget.currentUserName,
        claimantEmail: widget.currentUserEmail,
        claimantPhotoUrl: widget.currentUserPhotoUrl,
        contactInfo: _contactController.text,
        verificationDescription:
            _isTechBooth ? null : _descriptionController.text,
        proofImageData: _isTechBooth ? _proofImageData : null,
      );
      if (!mounted) return;
      await AppPrompt.showSuccess(
        context,
        title: 'Claim Request Submitted',
        message:
            'Your ${_isTechBooth ? 'proof of claim' : 'claim request'} was sent to ${widget.item.posterName}.',
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Claim Failed',
        message: e.toString().replaceFirst('Bad state: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final fieldFill = Theme.of(context).scaffoldBackgroundColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, 16, 18, bottomInset + 20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isTechBooth
                            ? 'Submit Proof of Claim'
                            : 'Submit a Claim',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 20,
                            ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
                Text(
                  _isTechBooth
                      ? 'Got your item from the tech booth? You are submitting a proof of claim for this found item.'
                      : 'Is this item yours? You are submitting a claim for this found item.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                      ),
                ),
                const SizedBox(height: 16),
                ItemSummaryHeader(item: widget.item),
                const SizedBox(height: 20),
                Text(
                  'Your Information',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Full Name',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  initialValue: widget.currentUserName,
                  readOnly: true,
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: InputDecoration(fillColor: fieldFill),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your name is taken from your signed-in account.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 11.5,
                      ),
                ),
                const SizedBox(height: 14),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                    children: const [
                      TextSpan(text: 'Contact Information '),
                      TextSpan(
                        text: '*',
                        style: TextStyle(color: AppColors.mainRed),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  key: const ValueKey('claim_contact_input'),
                  controller: _contactController,
                  decoration: InputDecoration(
                    hintText: 'e.g. name@ust.edu.ph or phone number',
                    fillColor: fieldFill,
                  ),
                  validator: (val) => (val ?? '').trim().isEmpty
                      ? 'Please enter contact information.'
                      : null,
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  _isTechBooth
                      ? 'Claim Verification'
                      : 'Ownership Verification',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                      ),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                    children: [
                      TextSpan(
                        text: _isTechBooth
                            ? 'Upload Photo '
                            : 'Describe the Item ',
                      ),
                      const TextSpan(
                        text: '*',
                        style: TextStyle(color: AppColors.mainRed),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (_isTechBooth) ...[
                  InkWell(
                    key: const ValueKey('claim_proof_upload_box'),
                    onTap: _pickProofPhoto,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 137,
                      height: 137,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: fieldFill,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _photoError != null
                              ? Theme.of(context).colorScheme.error
                              : borderColor,
                        ),
                      ),
                      child: _proofImageData == null
                          ? Center(
                              child: Icon(
                                Icons.add_rounded,
                                size: 32,
                                color: textColor,
                              ),
                            )
                          : ProofImageView(source: _proofImageData!),
                    ),
                  ),
                  if (_photoError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _photoError!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ] else
                  TextFormField(
                    key: const ValueKey('claim_description_input'),
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText:
                          'Describe its appearance, unique features, contents, or other details that can help verify that it belongs to you...',
                      fillColor: fieldFill,
                    ),
                    validator: (val) => (val ?? '').trim().isEmpty
                        ? 'Please describe the item to verify ownership.'
                        : null,
                  ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    key: const ValueKey('claim_submit_button'),
                    onPressed: _isSubmitting ? null : _submitClaim,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Submit',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
