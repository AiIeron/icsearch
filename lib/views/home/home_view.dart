import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_widgets.dart';
import '../../core/widgets/search_filter_bar.dart';
import '../../models/found_item.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../items/item_details_sheet.dart';

// Home screen displaying the crimson header, greeting, search bar,
// category filter strip, and 2-column recent finds grid.
class HomeView extends StatefulWidget {
  final HomeViewModel viewModel;
  final String currentUserId;
  final String currentUserName;
  final String currentUserEmail;
  final String firstName;
  final String? photoUrl;
  final bool notificationsEnabled;
  final VoidCallback? onProfileTap;
  final VoidCallback? onOpenMyReports;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onOpenChats;
  final ValueChanged<FoundItem>? onMessagePoster;

  const HomeView({
    super.key,
    required this.viewModel,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserEmail,
    required this.firstName,
    this.photoUrl,
    this.notificationsEnabled = true,
    this.onProfileTap,
    this.onOpenMyReports,
    this.onNotificationsTap,
    this.onOpenChats,
    this.onMessagePoster,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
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
    showItemFilterSheet(
      context,
      selectedStatus: widget.viewModel.selectedStatus,
      selectedCategory: widget.viewModel.selectedCategory,
      hasActiveFilters: widget.viewModel.hasActiveFilters,
      onSelectStatus: widget.viewModel.selectStatus,
      onSelectCategory: widget.viewModel.selectCategory,
      onResetAll: () {
        _searchController.clear();
        widget.viewModel.clearFilters();
      },
    );
  }

  void _onNotificationsTap(BuildContext context) {
    if (widget.onNotificationsTap != null) {
      widget.onNotificationsTap!();
      return;
    }
    AppPrompt.showNotificationsPanel(
      context,
      enabled: widget.notificationsEnabled,
      listenable: widget.viewModel,
      notificationsBuilder: () => widget.viewModel.notifications,
      onMarkAllRead: widget.viewModel.markNotificationsRead,
      onNotificationTap: (notification) {
        widget.viewModel.markNotificationRead(notification.id);
        Navigator.of(context).pop();
        if (notification.type == NotificationType.newClaimRequest) {
          widget.onOpenMyReports?.call();
        } else if (notification.type == NotificationType.newMessage) {
          widget.onOpenChats?.call();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayGreetingName = widget.firstName.trim().isEmpty
        ? 'THOMASIAN'
        : widget.firstName.trim().toUpperCase();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final items = widget.viewModel.filteredItems;
          final badgeCount = widget.notificationsEnabled
              ? widget.viewModel.unreadNotifications
              : 0;

          return Column(
            children: [
              ICSearchHeader(
                photoUrl: widget.photoUrl,
                unreadNotifications: badgeCount,
                onNotificationsTap: () => _onNotificationsTap(context),
                onProfileTap: widget.onProfileTap,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 114),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "What's up, $displayGreetingName!",
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Let's find what you're looking for.",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      SearchFilterBar(
                        inputKey: const ValueKey('home_search_input'),
                        filterButtonKey: const ValueKey('home_filter_button'),
                        controller: _searchController,
                        hintText: 'Lost something? Search it up',
                        hasActiveFilter: widget.viewModel.selectedStatus != null ||
                            widget.viewModel.selectedCategory != 'All',
                        onChanged: widget.viewModel.setSearchQuery,
                        onFilterTap: () => _showFilterSheet(context),
                        onClearTap: () {
                          _searchController.clear();
                          widget.viewModel.setSearchQuery('');
                        },
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Text(
                            "Here's the most recent finds",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Spacer(),
                          if (widget.viewModel.selectedStatus != null)
                            GestureDetector(
                              onTap: () => widget.viewModel.selectStatus(null),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: widget.viewModel.selectedStatus!
                                      .backgroundColor,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.viewModel.selectedStatus!
                                          .defaultLabel,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: widget.viewModel.selectedStatus!
                                            .textColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.close_rounded,
                                      size: 13,
                                      color: widget
                                          .viewModel.selectedStatus!.textColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _CategoryFilterStrip(
                        selectedCategory: widget.viewModel.selectedCategory,
                        onCategoryTap: widget.viewModel.selectCategory,
                      ),
                      const SizedBox(height: 14),
                      if (widget.viewModel.isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (widget.viewModel.errorMessage != null)
                        _EmptyFindsPlaceholder(
                          title: 'Could not load items',
                          subtitle: widget.viewModel.errorMessage!,
                          showReset: false,
                          onReset: () {},
                        )
                      else if (items.isEmpty)
                        _EmptyFindsPlaceholder(
                          title: widget.viewModel.hasAnyItems
                              ? 'No matching items found'
                              : 'No reported items yet',
                          subtitle: widget.viewModel.hasAnyItems
                              ? 'Try clearing your search or category filter.'
                              : 'Found items posted by Thomasians will appear here.',
                          showReset: widget.viewModel.hasActiveFilters,
                          onReset: () {
                            _searchController.clear();
                            widget.viewModel.clearFilters();
                          },
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return FoundItemCard(
                              item: item,
                              onTap: () => showItemDetailsSheet(
                                context,
                                item: item,
                                currentUserId: widget.currentUserId,
                                currentUserName: widget.currentUserName,
                                currentUserEmail: widget.currentUserEmail,
                                currentUserPhotoUrl: widget.photoUrl,
                                onOpenMyReports: widget.onOpenMyReports,
                                onMessagePoster: widget.onMessagePoster == null
                                    ? null
                                    : () => widget.onMessagePoster!(item),
                              ),
                            );
                          },
                        ),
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

class _CategoryFilterStrip extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategoryTap;

  const _CategoryFilterStrip({
    required this.selectedCategory,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBorder =
        isDark ? AppColors.darkTextPrimary : AppColors.mainTexts;

    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: HomeViewModel.categoryChips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final chip = HomeViewModel.categoryChips[index];
          final isSelected = selectedCategory == chip.label;

          return GestureDetector(
            onTap: () => onCategoryTap(chip.label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? chip.color
                    : chip.color.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(10),
                border: isSelected
                    ? Border.all(color: selectedBorder, width: 1.5)
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    chip.label == 'All'
                        ? Icons.apps_rounded
                        : FoundItem.iconForCategory(chip.label),
                    size: 14,
                    color: AppColors.mainTexts,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    chip.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: AppColors.mainTexts,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyFindsPlaceholder extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showReset;
  final VoidCallback onReset;

  const _EmptyFindsPlaceholder({
    required this.title,
    required this.subtitle,
    required this.showReset,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight, width: 0.8),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 40,
            color: AppColors.subText,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (showReset) ...[
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: onReset,
              child: const Text('Reset Filters'),
            ),
          ],
        ],
      ),
    );
  }
}
