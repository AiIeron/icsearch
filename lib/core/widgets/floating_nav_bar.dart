import 'package:material_ui/material_ui.dart';

import '../../viewmodels/main_shell_viewmodel.dart';
import '../theme/app_colors.dart';

// Floating bottom navigation (based on Figma prototype)
class FloatingNavBar extends StatelessWidget {
  final NavTab currentTab;
  final ValueChanged<NavTab> onTabSelected;

  const FloatingNavBar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: borderColor, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: _NavBarItem(
              tab: NavTab.home,
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              isSelected: currentTab == NavTab.home,
              onTap: () => onTabSelected(NavTab.home),
            ),
          ),
          Expanded(
            child: _NavBarItem(
              tab: NavTab.chats,
              icon: Icons.chat_bubble_outline_rounded,
              activeIcon: Icons.chat_bubble_rounded,
              isSelected: currentTab == NavTab.chats,
              onTap: () => onTabSelected(NavTab.chats),
            ),
          ),
          Expanded(
            child: _CenterReportButton(
              isSelected: currentTab == NavTab.report,
              onTap: () => onTabSelected(NavTab.report),
            ),
          ),
          Expanded(
            child: _NavBarItem(
              tab: NavTab.myReports,
              icon: Icons.format_list_bulleted_rounded,
              activeIcon: Icons.format_list_bulleted_rounded,
              isSelected: currentTab == NavTab.myReports,
              onTap: () => onTabSelected(NavTab.myReports),
            ),
          ),
          Expanded(
            child: _NavBarItem(
              tab: NavTab.cicsMap,
              icon: Icons.map_outlined,
              activeIcon: Icons.map_rounded,
              isSelected: currentTab == NavTab.cicsMap,
              onTap: () => onTabSelected(NavTab.cicsMap),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final NavTab tab;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.tab,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveIconColor =
        isDark ? AppColors.darkTextSecondary : AppColors.arrows;
    final inactiveLabelColor =
        isDark ? AppColors.darkTextSecondary : AppColors.subText;

    final color = isSelected ? AppColors.mainRed : inactiveIconColor;
    final labelColor = isSelected ? AppColors.mainRed : inactiveLabelColor;

    return InkWell(
      key: ValueKey('nav_${tab.name}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 24,
              color: color,
            ),
            const SizedBox(height: 3),
            Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: labelColor,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 4,
              child: isSelected
                  ? Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.mainRed,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterReportButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _CenterReportButton({
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveLabelColor =
        isDark ? AppColors.darkTextSecondary : AppColors.subText;

    return InkWell(
      key: ValueKey('nav_${NavTab.report.name}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.mainRed,
                borderRadius: BorderRadius.circular(13),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.mainRed.withValues(
                      alpha: isSelected ? 0.36 : 0.22,
                    ),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              NavTab.report.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.mainRed : inactiveLabelColor,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 4,
              child: isSelected
                  ? Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.mainRed,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
