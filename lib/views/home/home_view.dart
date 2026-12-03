import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_prompt.dart';
import '../../core/widgets/icsearch_header.dart';
import '../../core/widgets/responsive_shell.dart';
import '../../models/found_item.dart';
import '../../viewmodels/home_viewmodel.dart';

// Home screen displaying the crimson header, greeting, search bar,
// category filter strip, and 2-column recent finds grid.
class HomeView extends StatefulWidget {
  final HomeViewModel viewModel;
  final String firstName;
  final String? photoUrl;
  final VoidCallback? onProfileTap;

  const HomeView({
    super.key,
    required this.viewModel,
    required this.firstName,
    this.photoUrl,
    this.onProfileTap,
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

  void _showStatusFilterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return ListenableBuilder(
          listenable: widget.viewModel,
          builder: (ctx, _) {
            final selected = widget.viewModel.selectedStatus;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Filter by Status',
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                        const Spacer(),
                        if (widget.viewModel.hasActiveFilters)
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              widget.viewModel.clearFilters();
                              Navigator.of(ctx).pop();
                            },
                            child: const Text('Reset all'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('All Statuses'),
                          selected: selected == null,
                          onSelected: (_) {
                            widget.viewModel.selectStatus(null);
                            Navigator.of(ctx).pop();
                          },
                        ),
                        for (final status in ItemStatus.values)
                          ChoiceChip(
                            label: Text(status.defaultLabel),
                            selected: selected == status,
                            onSelected: (_) {
                              widget.viewModel.selectStatus(status);
                              Navigator.of(ctx).pop();
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _onNotificationsTap(BuildContext context) {
    widget.viewModel.markNotificationsRead();
    AppPrompt.showInfo(
      context,
      title: 'Notifications',
      message: 'No new lost & found alerts right now.',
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

          return Column(
            children: [
              ICSearchHeader(
                photoUrl: widget.photoUrl,
                unreadNotifications: widget.viewModel.unreadNotifications,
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
                      _HomeSearchBar(
                        controller: _searchController,
                        hasStatusFilter: widget.viewModel.selectedStatus != null,
                        onChanged: widget.viewModel.setSearchQuery,
                        onFilterTap: () => _showStatusFilterSheet(context),
                        onClearTap: () {
                          _searchController.clear();
                          widget.viewModel.setSearchQuery('');
                        },
                      ),
                      const SizedBox(height: 18),
                      Text(
                        "Here's the most recent finds",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      _CategoryFilterStrip(
                        selectedCategory: widget.viewModel.selectedCategory,
                        onCategoryTap: widget.viewModel.selectCategory,
                      ),
                      const SizedBox(height: 14),
                      if (items.isEmpty)
                        _EmptyFindsPlaceholder(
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
                            return _FoundItemCard(
                              item: item,
                              onTap: () => AppPrompt.showInfo(
                                context,
                                title: item.name,
                                message:
                                    'Category: ${item.category}\nLocation: ${item.roomNumber}\nStatus: ${item.statusLabel}',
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

class _HomeSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final bool hasStatusFilter;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterTap;
  final VoidCallback onClearTap;

  const _HomeSearchBar({
    required this.controller,
    required this.hasStatusFilter,
    required this.onChanged,
    required this.onFilterTap,
    required this.onClearTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const ValueKey('home_search_input'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Lost something? Search it up',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.subText,
          size: 22,
        ),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.text.isNotEmpty)
              IconButton(
                tooltip: 'Clear search',
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.subText,
                ),
                onPressed: onClearTap,
              ),
            IconButton(
              key: const ValueKey('home_filter_button'),
              tooltip: 'Filter items',
              icon: Icon(
                Icons.tune_rounded,
                size: 21,
                color: hasStatusFilter ? AppColors.mainRed : AppColors.arrows,
              ),
              onPressed: onFilterTap,
            ),
          ],
        ),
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
    return SizedBox(
      height: 30,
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
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? chip.color
                    : chip.color.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(8),
                border: isSelected
                    ? Border.all(color: AppColors.mainTexts, width: 1.5)
                    : null,
              ),
              child: Text(
                chip.label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: AppColors.mainTexts,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FoundItemCard extends StatelessWidget {
  final FoundItem item;
  final VoidCallback onTap;

  const _FoundItemCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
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
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  color: AppColors.imagePlaceholder,
                  child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                      ? ProofImageView(source: item.imageUrl!)
                      : Center(
                          child: Icon(
                            item.placeholderIcon,
                            size: 36,
                            color: AppColors.subText.withValues(alpha: 0.75),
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
          ],
        ),
      ),
    );
  }
}

class _EmptyFindsPlaceholder extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyFindsPlaceholder({required this.onReset});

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
            'No matching items found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Try clearing your search or category filter.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: onReset,
            child: const Text('Reset Filters'),
          ),
        ],
      ),
    );
  }
}
