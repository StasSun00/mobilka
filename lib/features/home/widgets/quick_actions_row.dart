import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class QuickActionsRow extends StatelessWidget {
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;
  final VoidCallback onGoToGoals;
  final VoidCallback onGoToAnalytics;

  const QuickActionsRow({
    super.key,
    required this.onAddExpense,
    required this.onAddIncome,
    required this.onGoToGoals,
    required this.onGoToAnalytics,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final analyticsBg = isDark ? const Color.fromARGB(255, 255, 255, 255).withOpacity(0.2) : AppColors.surface;
    final analyticsIcon = isDark ? Colors.white70 : AppColors.textPrimary;
    final goalsIcon = isDark ? AppColors.primaryYellow : AppColors.accentDark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          icon: Icons.remove_rounded,
          label: 'Расход',
          onTap: onAddExpense,
          color: AppColors.expense.withOpacity(isDark ? 0.3 : 0.2),
          iconColor: AppColors.expense,
        ),
        _ActionButton(
          icon: Icons.add_rounded,
          label: 'Доход',
          onTap: onAddIncome,
          color: AppColors.income.withOpacity(isDark ? 0.3 : 0.2),
          iconColor: AppColors.income,
        ),
        _ActionButton(
          icon: Icons.flag_rounded,
          label: 'Цели',
          onTap: onGoToGoals,
          color: AppColors.primaryYellow.withOpacity(isDark ? 0.7 : 0.2),
          iconColor: AppColors.accentDark,
        ),
        _ActionButton(
          icon: Icons.bar_chart_rounded,
          label: 'Аналитика',
          onTap: onGoToAnalytics,
          color: analyticsBg,
          iconColor: analyticsIcon,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white70 : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: secondaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
