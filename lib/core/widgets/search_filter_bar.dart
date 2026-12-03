import 'package:material_ui/material_ui.dart';

import '../../models/found_item.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

// Commonly used search bar with filters.
class SearchFilterBar extends StatelessWidget {
  final Key? inputKey;
  final Key? filterButtonKey;
  final TextEditingController controller;
  final String hintText;
  final bool hasActiveFilter;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterTap;
  final VoidCallback onClearTap;

  const SearchFilterBar({
    super.key,
    this.inputKey,
    this.filterButtonKey,
    required this.controller,
    required this.hintText,
    required this.hasActiveFilter,
    required this.onChanged,
    required this.onFilterTap,
    required this.onClearTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final borderColor = hasActiveFilter
        ? AppColors.mainRed.withValues(alpha: 0.6)
        : (isDark ? AppColors.darkBorder : AppColors.borderLight);
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.subText;

    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(Icons.search_rounded, color: secondaryText, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: inputKey,
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13.5,
                  ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(color: secondaryText, fontSize: 13),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Clear search',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, size: 18, color: secondaryText),
                onPressed: onClearTap,
              );
            },
          ),
          Container(
            width: 1,
            height: 22,
            color: isDark ? AppColors.darkBorder : AppColors.borderLight,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: InkWell(
              key: filterButtonKey,
              onTap: onFilterTap,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: hasActiveFilter
                      ? AppColors.mainRed.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      size: 19,
                      color: hasActiveFilter
                          ? AppColors.mainRed
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.arrows),
                    ),
                    if (hasActiveFilter) ...[
                      const SizedBox(width: 5),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.mainRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Filter sheet for filtering items based on either item status or category.
Future<void> showItemFilterSheet(
  BuildContext context, {
  required ItemStatus? selectedStatus,
  required String selectedCategory,
  required bool hasActiveFilters,
  required ValueChanged<ItemStatus?> onSelectStatus,
  required ValueChanged<String> onSelectCategory,
  required VoidCallback onResetAll,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) {
      ItemStatus? currentStatus = selectedStatus;
      String currentCategory = selectedCategory;

      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final handleColor =
              isDark ? AppColors.darkBorder : AppColors.borderLight;
          final neutralBg =
              isDark ? AppColors.darkBorder : AppColors.scaffoldBackground;
          final onSurface = Theme.of(ctx).colorScheme.onSurface;
          final anyActive =
              hasActiveFilters || currentStatus != null || currentCategory != 'All';

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: handleColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'Filter Items',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      if (anyActive)
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              currentStatus = null;
                              currentCategory = 'All';
                            });
                            onResetAll();
                          },
                          child: const Text('Reset all'),
                        ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Filter by Status',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterPill(
                        label: 'All Statuses',
                        isSelected: currentStatus == null,
                        bgColor: neutralBg,
                        fgColor: onSurface,
                        onTap: () {
                          setSheetState(() => currentStatus = null);
                          onSelectStatus(null);
                        },
                      ),
                      for (final status in ItemStatus.values)
                        _FilterPill(
                          label: status.defaultLabel,
                          isSelected: currentStatus == status,
                          bgColor: status.backgroundColor,
                          fgColor: status.textColor,
                          onTap: () {
                            final next =
                                currentStatus == status ? null : status;
                            setSheetState(() => currentStatus = next);
                            onSelectStatus(next);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Filter by Category',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  CategoryPillWrap(
                    selectedCategory: currentCategory,
                    includeAll: true,
                    onCategorySelected: (category) {
                      final next = category == 'All'
                          ? 'All'
                          : (currentCategory == category ? 'All' : category);
                      setSheetState(() => currentCategory = next);
                      onSelectCategory(next);
                    },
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

// Reusable pill wrap selector with category icons, shared by Filter and Report forms.
class CategoryPillWrap extends StatelessWidget {
  final String? selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final bool includeAll;
  final String? errorText;

  const CategoryPillWrap({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.includeAll = false,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pillBg = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final subtleBorder = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (includeAll)
              _FilterPill(
                label: 'All',
                icon: Icons.apps_rounded,
                isSelected: selectedCategory == 'All',
                bgColor: pillBg,
                fgColor: onSurface,
                unselectedBorderColor: subtleBorder,
                onTap: () => onCategorySelected('All'),
              ),
            for (final category in kItemCategories)
              _FilterPill(
                key: ValueKey('category_pill_$category'),
                label: category,
                icon: FoundItem.iconForCategory(category),
                isSelected: selectedCategory == category,
                bgColor: pillBg,
                fgColor: onSurface,
                unselectedBorderColor: subtleBorder,
                onTap: () => onCategorySelected(category),
              ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// Reusable singular pill widget used for both status and category filters.
class _FilterPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final Color bgColor;
  final Color fgColor;
  final Color unselectedBorderColor;
  final VoidCallback onTap;

  const _FilterPill({
    super.key,
    required this.label,
    this.icon,
    required this.isSelected,
    required this.bgColor,
    required this.fgColor,
    this.unselectedBorderColor = Colors.transparent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.mainRed : unselectedBorderColor,
            width: isSelected ? 1.5 : 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              const Icon(
                Icons.check_circle_rounded,
                size: 14,
                color: AppColors.mainRed,
              ),
              const SizedBox(width: 5),
            ] else if (icon != null) ...[
              Icon(icon, size: 14, color: fgColor),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
