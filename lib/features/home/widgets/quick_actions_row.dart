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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          icon: Icons.remove_rounded,
          label: 'Расход',
          onTap: onAddExpense,
          color: AppColors.expense.withOpacity(0.1),
          iconColor: AppColors.expense,
        ),
        _ActionButton(
          icon: Icons.add_rounded,
          label: 'Доход',
          onTap: onAddIncome,
          color: AppColors.income.withOpacity(0.1),
          iconColor: AppColors.income,
        ),
        _ActionButton(
          icon: Icons.flag_rounded,
          label: 'Цели',
          onTap: onGoToGoals,
          color: AppColors.primaryYellow.withOpacity(0.2),
          iconColor: AppColors.accentDark,
        ),
        _ActionButton(
          icon: Icons.bar_chart_rounded,
          label: 'Аналитика',
          onTap: onGoToAnalytics,
          color: AppColors.surface,
          iconColor: AppColors.textPrimary,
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
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
