import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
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
    _NavItem(icon: Icons.flag_outlined, activeIcon: Icons.flag_rounded, label: l10n.navGoals),
    _NavItem(icon: Icons.school_outlined, activeIcon: Icons.school_rounded, label: l10n.navLearning),
    _NavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: l10n.navProfile),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = _buildItems(AppLocalizations.of(context));

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(
              items.length,
              (index) => _NavBarItem(
                item: items[index],
                isActive: index == currentIndex,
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
  final int badgeCount;

  const _NavBarItem({
    required this.item,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Активная вкладка: иконка на мягкой жёлтой «таблетке». В тёмной теме иконка жёлтая,
    // в светлой — тёмная, чтобы контраст был в обеих.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? palette.accent : palette.textPrimary;
    final color = isActive ? activeColor : palette.textSecondary;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: isActive ? palette.accentSoft : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(isActive ? item.activeIcon : item.icon, color: color, size: 24),
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -2,
                    right: 6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(color: palette.expense, shape: BoxShape.circle),
                      child: Center(
                        child: Text(
                          badgeCount > 9 ? '9+' : '$badgeCount',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: AppTextStyles.label.copyWith(
                color: color,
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
