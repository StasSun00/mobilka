import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';

class BalanceCard extends StatelessWidget {
  final double balance;
  final double monthlyIncome;
  final double monthlyExpense;
  final String currency;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FinanceProvider>();
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryYellow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.balance,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textOnYellow.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(provider.convert(balance)).toStringAsFixed(2)} ${currency}',
            style: AppTextStyles.balanceAmount,
          ),
          // Показываем свободную сумму, только если часть денег лежит в целях
          if (provider.totalGoalsSaved > 0) ...[
            const SizedBox(height: 4),
            Text(
              '${l10n.available} ${provider.convert(provider.availableBalance).toStringAsFixed(2)} $currency',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textOnYellow.withOpacity(0.7),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              _StatChip(
                icon: Icons.arrow_downward_rounded,
                label: l10n.income,
                amount: '${(provider.convert(monthlyIncome)).toStringAsFixed(2)} $currency',
                color: const Color(0xFF1A7A1A),
              ),
              const SizedBox(width: 12),
              _StatChip(
                icon: Icons.arrow_upward_rounded,
                label: l10n.expenses,
                amount: '${(provider.convert(monthlyExpense)).toStringAsFixed(2)} $currency',
                color: const Color(0xFFB22222),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String amount;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.35),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textOnYellow,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOnYellow,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
