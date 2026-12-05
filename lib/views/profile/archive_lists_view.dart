import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/found_item.dart';
import '../../viewmodels/my_reports_viewmodel.dart';
import '../my_reports/claim_details_sheet.dart';
import '../my_reports/manage_report_sheet.dart';

// Archive of completed (Returned) reports, all in Contributions view in Profile tab.
class ContributionsView extends StatelessWidget {
  final MyReportsViewModel viewModel;

  const ContributionsView({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Contributions')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final items = viewModel.archivedCompletedReports;
          if (items.isEmpty) {
            return const _ArchiveEmptyState(
              icon: Icons.description_outlined,
              title: 'No archived contributions yet',
              subtitle:
                  'Completed reports appear here after you archive them or automatically after 1 week.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return _ArchiveCard(
                key: ValueKey('contribution_card_${item.id}'),
                title: item.name,
                subtitle: item.roomNumber,
                category: item.category,
                statusLabel: item.statusLabel,
                statusBg: item.status.backgroundColor,
                statusText: item.status.textColor,
                archivedAt: item.effectiveArchivedAt,
                onTap: () => showManageReportSheet(
                  context,
                  item: item,
                  viewModel: viewModel,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Archive of resolved claim requests, found in Claim History view in profile tab.
class ClaimHistoryView extends StatelessWidget {
  final MyReportsViewModel viewModel;
  final String currentUserName;
  final String currentUserEmail;
  final ValueChanged<ClaimRequest>? onMessagePoster;

  const ClaimHistoryView({
    super.key,
    required this.viewModel,
    required this.currentUserName,
    required this.currentUserEmail,
    this.onMessagePoster,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Claim History')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final claims = viewModel.archivedSubmittedClaims;
          if (claims.isEmpty) {
            return const _ArchiveEmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No claim history yet',
              subtitle:
                  'Resolved claim requests appear here after you archive them or automatically after 1 week.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            itemCount: claims.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final claim = claims[index];
              return _ArchiveCard(
                key: ValueKey('claim_history_card_${claim.id}'),
                title: claim.itemName,
                subtitle: claim.itemRoom,
                category: claim.itemCategory,
                statusLabel: claim.status.label,
                statusBg: claim.status.backgroundColor,
                statusText: claim.status.textColor,
                archivedAt: claim.effectiveArchivedAt,
                onTap: () => showClaimDetailsSheet(
                  context,
                  claim: claim,
                  viewModel: viewModel,
                  currentUserId: viewModel.currentUserId,
                  currentUserName: currentUserName,
                  currentUserEmail: currentUserEmail,
                  onMessagePoster: onMessagePoster == null
                      ? null
                      : () => onMessagePoster!(claim),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ArchiveCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String category;
  final String statusLabel;
  final Color statusBg;
  final Color statusText;
  final DateTime? archivedAt;
  final VoidCallback onTap;

  const _ArchiveCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.statusLabel,
    required this.statusBg,
    required this.statusText,
    this.archivedAt,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.darkCardSurface : AppColors.cardSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.borderLight,
              width: 0.8,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBorder
                      : AppColors.imagePlaceholder,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  FoundItem.iconForCategory(category),
                  size: 36,
                  color:
                      isDark ? AppColors.darkTextSecondary : AppColors.subText,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 17,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: statusText,
                            ),
                          ),
                        ),
                        if (archivedAt != null)
                          Text(
                            'Archived ${DateFormat('MMM d, y').format(archivedAt!)}',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: 11.5,
                                    ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArchiveEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ArchiveEmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: AppColors.mainRed.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AppColors.mainRed),
            ),
            const SizedBox(height: 14),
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
    );
  }
}
