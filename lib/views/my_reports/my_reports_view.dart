import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_widgets.dart';
import '../../core/widgets/search_filter_bar.dart';
import '../../models/found_item.dart';
import '../../viewmodels/my_reports_viewmodel.dart';
import 'claim_details_sheet.dart';
import 'manage_report_sheet.dart';

// My Reports tab which shows Active Reports, Completed Reports, and submitted Claim Requests tracking.
class MyReportsView extends StatefulWidget {
  final MyReportsViewModel viewModel;
  final String currentUserName;
  final String currentUserEmail;
  final String? photoUrl;
  final bool notificationsEnabled;
  final int? unreadNotifications;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final ValueChanged<ClaimRequest>? onMessagePoster;
  final ValueChanged<ClaimRequest>? onMessageClaimant;

  const MyReportsView({
    super.key,
    required this.viewModel,
    this.currentUserName = 'Thomasian',
    this.currentUserEmail = '',
    this.photoUrl,
    this.notificationsEnabled = true,
    this.unreadNotifications,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onMessagePoster,
    this.onMessageClaimant,
  });

  @override
  State<MyReportsView> createState() => _MyReportsViewState();
}

class _MyReportsViewState extends State<MyReportsView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.viewModel.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet(BuildContext context) {
    final vm = widget.viewModel;
    showItemFilterSheet(
      context,
      selectedStatus: vm.selectedStatus,
      selectedCategory: vm.selectedCategory,
      hasActiveFilters: vm.hasActiveFilters,
      onSelectStatus: vm.selectStatus,
      onSelectCategory: vm.selectCategory,
      onResetAll: () {
        _searchController.clear();
        vm.clearFilters();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          final active = vm.activeReports;
          final completed = vm.completedReports;
          final myClaims = vm.submittedClaims;
          final pendingAlerts = vm.totalPendingIncomingClaims;
          final badgeCount = widget.notificationsEnabled
              ? (widget.unreadNotifications ?? pendingAlerts)
              : 0;

          return Column(
            children: [
              ICSearchHeader(
                photoUrl: widget.photoUrl,
                unreadNotifications: badgeCount,
                onNotificationsTap: widget.onNotificationsTap ??
                    () => AppPrompt.showNotificationsPanel(
                          context,
                          enabled: widget.notificationsEnabled,
                          listenable: vm,
                          notificationsBuilder: () => const [],
                        ),
                onProfileTap: widget.onProfileTap,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Reports',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Thanks for being a good Thomasian!',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      SearchFilterBar(
                        inputKey: const ValueKey('my_reports_search_input'),
                        filterButtonKey:
                            const ValueKey('my_reports_filter_button'),
                        controller: _searchController,
                        hintText: 'Search your posts',
                        hasActiveFilter: vm.selectedStatus != null ||
                            vm.selectedCategory != 'All',
                        onChanged: vm.setSearchQuery,
                        onFilterTap: () => _showFilterSheet(context),
                        onClearTap: () {
                          _searchController.clear();
                          vm.setSearchQuery('');
                        },
                      ),
                      const SizedBox(height: 18),
                      if (vm.isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (vm.errorMessage != null)
                        _EmptyReportsBox(message: vm.errorMessage!)
                      else ...[
                        _SectionToggleHeader(
                          title: 'Active Reports',
                          expanded: vm.activeExpanded,
                          onTap: vm.toggleActiveExpanded,
                        ),
                        if (vm.activeExpanded) ...[
                          const SizedBox(height: 10),
                          if (active.isEmpty)
                            const _EmptyReportsBox(
                              message: 'You have no active found item reports.',
                            )
                          else
                            _ReportsGrid(
                              items: active,
                              pendingCountFor: vm.pendingClaimCountForItem,
                              onItemTap: (item) => showManageReportSheet(
                                context,
                                item: item,
                                viewModel: vm,
                                onMessageClaimant: widget.onMessageClaimant,
                              ),
                            ),
                        ],
                        const SizedBox(height: 20),
                        _SectionToggleHeader(
                          title: 'Completed Reports',
                          expanded: vm.completedExpanded,
                          onTap: vm.toggleCompletedExpanded,
                        ),
                        if (vm.completedExpanded) ...[
                          const SizedBox(height: 10),
                          if (completed.isEmpty)
                            const _EmptyReportsBox(
                              message: 'No completed or returned reports yet.',
                            )
                          else
                            _ReportsGrid(
                              items: completed,
                              pendingCountFor: (_) => 0,
                              onItemTap: (item) => showManageReportSheet(
                                context,
                                item: item,
                                viewModel: vm,
                                onMessageClaimant: widget.onMessageClaimant,
                              ),
                            ),
                        ],
                        if (myClaims.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _SectionToggleHeader(
                            title: 'My Claim Requests (${myClaims.length})',
                            expanded: vm.submittedClaimsExpanded,
                            onTap: vm.toggleSubmittedClaimsExpanded,
                          ),
                          if (vm.submittedClaimsExpanded) ...[
                            const SizedBox(height: 10),
                            for (final claim in myClaims) ...[
                              _SubmittedClaimTile(
                                claim: claim,
                                onTap: () => showClaimDetailsSheet(
                                  context,
                                  claim: claim,
                                  viewModel: vm,
                                  currentUserId: vm.currentUserId,
                                  currentUserName: widget.currentUserName,
                                  currentUserEmail: widget.currentUserEmail,
                                  onMessagePoster: widget.onMessagePoster == null
                                      ? null
                                      : () => widget.onMessagePoster!(claim),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionToggleHeader extends StatelessWidget {
  final String title;
  final bool expanded;
  final VoidCallback onTap;

  const _SectionToggleHeader({
    required this.title,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(width: 6),
            Icon(
              expanded
                  ? Icons.keyboard_arrow_down_rounded
                  : Icons.keyboard_arrow_right_rounded,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsGrid extends StatelessWidget {
  final List<FoundItem> items;
  final int Function(String itemId) pendingCountFor;
  final ValueChanged<FoundItem> onItemTap;

  const _ReportsGrid({
    required this.items,
    required this.pendingCountFor,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return FoundItemCard(
          item: item,
          pendingClaimCount: pendingCountFor(item.id),
          onTap: () => onItemTap(item),
        );
      },
    );
  }
}

class _EmptyReportsBox extends StatelessWidget {
  final String message;

  const _EmptyReportsBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight, width: 0.8),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

class _SubmittedClaimTile extends StatelessWidget {
  final ClaimRequest claim;
  final VoidCallback onTap;

  const _SubmittedClaimTile({
    required this.claim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.darkCardSurface : AppColors.cardSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('submitted_claim_tile_${claim.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.borderLight,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBorder
                      : AppColors.imagePlaceholder,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  FoundItem.iconForCategory(claim.itemCategory),
                  size: 24,
                  color:
                      isDark ? AppColors.darkTextSecondary : AppColors.subText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      claim.itemName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: 13.5,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${claim.itemRoom}  •  ${claim.itemCategory}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 11.5,
                          ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'POSTER: ${claim.posterName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 11,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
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
        ),
      ),
    );
  }
}

