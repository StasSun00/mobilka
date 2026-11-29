import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../l10n/app_localizations.dart';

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
    // Все кнопки — обычные карточки; цвет несёт только иконка
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          icon: Icons.remove_rounded,
          label: l10n.quickExpense,
          onTap: onAddExpense,
          color: palette.surface,
          iconColor: palette.expense,
        ),
        _ActionButton(
          icon: Icons.add_rounded,
          label: l10n.quickIncome,
          onTap: onAddIncome,
          color: palette.surface,
          iconColor: palette.income,
        ),
        _ActionButton(
          icon: Icons.flag_rounded,
          label: l10n.quickGoals,
          onTap: onGoToGoals,
          color: palette.surface,
          iconColor: palette.textPrimary,
        ),
        _ActionButton(
          icon: Icons.bar_chart_rounded,
          label: l10n.quickAnalytics,
          onTap: onGoToAnalytics,
          color: palette.surface,
          iconColor: palette.textPrimary,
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
    final secondaryColor = context.palette.textSecondary;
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
