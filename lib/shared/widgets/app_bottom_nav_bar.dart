import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/app_localizations.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int warningCount;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.warningCount = 0,
  });

  static List<_NavItem> _buildItems(AppLocalizations l10n) => [
    _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: l10n.navHome),
    _NavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long_rounded, label: l10n.navTransactions),
    _NavItem(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart_rounded, label: l10n.navAnalytics),
    _NavItem(icon: Icons.flag_outlined, activeIcon: Icons.flag_rounded, label: l10n.navGoals),
    _NavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: l10n.navProfile),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final items = _buildItems(l10n);

    final navBarColor = isDark ? const Color(0xFF1A1A1A) : AppColors.navBarBackground;
    final borderColor = isDark ? Colors.white10 : AppColors.border;

    final activeColor = isDark ? const Color.fromARGB(255, 184, 184, 184): const Color.fromARGB(255, 26, 26, 26); // Желтый обычно хорош везде
    final inactiveColor = isDark ? const Color.fromARGB(255, 184, 184, 184) : AppColors.navBarInactiveIcon;

    return Container(
      decoration: BoxDecoration(
        color: navBarColor,
        border: Border(
          top: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(
              items.length,
              (index) => _NavBarItem(
                item: items[index],
                isActive: index == currentIndex,
                activeColor: activeColor,
                inactiveColor: inactiveColor,
                onTap: () => onTap(index),
                badgeCount: index == 0 && currentIndex != 0 ? warningCount : 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;
  final Color activeColor;
  final int badgeCount;
  final Color inactiveColor;

  const _NavBarItem({
    required this.item,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
    required this.activeColor,   // Добавили
    required this.inactiveColor, // Добавили
  });

  @override
  Widget build(BuildContext context) {
    final currentColor = isActive ? activeColor : inactiveColor;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Жёлтый pill-индикатор над иконкой (T-Bank паттерн)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              width: isActive ? 32 : 0,
              height: 3,
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                color: isActive ? AppColors.navBarIndicator : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isActive ? item.activeIcon : item.icon,
                  color: currentColor,
                  size: 24,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.expense,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          badgeCount > 9 ? '9+' : '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: AppTextStyles.label.copyWith(
                color: currentColor,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
