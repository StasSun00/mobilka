import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/tbank_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/finance_provider.dart';

class MonthlyHistoryCard extends StatelessWidget {
  final List<Map<String, dynamic>> history;

  const MonthlyHistoryCard({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final provider = context.read<FinanceProvider>();
    final allValues = history
        .expand((m) => [m['income'] as double, m['expense'] as double])
        .toList();
    final maxValue = allValues.reduce((a, b) => a > b ? a : b);

    return TBankCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.monthlyHistoryTitle, style: AppTextStyles.h3.copyWith(color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 4),
          Text(
            l10n.monthlyHistorySub,
            style: AppTextStyles.bodySmall.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
          ),
          const SizedBox(height: 16),
          Column(
            children: history.map((month) {
              final income = month['income'] as double;
              final expense = month['expense'] as double;
              final label = month['month'] as String;
              final incomeRatio = maxValue > 0 ? (income / maxValue).clamp(0.0, 1.0) : 0.0;
              final expenseRatio = maxValue > 0 ? (expense / maxValue).clamp(0.0, 1.0) : 0.0;
              final convertedIncome = provider.convert(income);
              final convertedExpense = provider.convert(expense);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 32,
                      child: Text(
                        label,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '+${convertedIncome.toStringAsFixed(2)} ${provider.currencySymbol}',
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontSize: 10,
                                  color: AppColors.income,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '-${convertedExpense.toStringAsFixed(2)} ${provider.currencySymbol}',
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontSize: 10,
                                  color: AppColors.expense,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: incomeRatio,
                              minHeight: 7,
                              backgroundColor: AppColors.border,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.income),
                            ),
                          ),
                          const SizedBox(height: 3),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: expenseRatio,
                              minHeight: 7,
                              backgroundColor: AppColors.border,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.expense),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _LegendDot(color: AppColors.income),
              const SizedBox(width: 4),
              Text(l10n.income, style: AppTextStyles.bodySmall),
              const SizedBox(width: 16),
              _LegendDot(color: AppColors.expense),
              const SizedBox(width: 4),
              Text(l10n.expenses, style: AppTextStyles.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  const _LegendDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
    );
  }
}
