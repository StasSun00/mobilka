import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/tbank_card.dart';

class MonthlyHistoryCard extends StatelessWidget {
  final List<Map<String, dynamic>> history;

  const MonthlyHistoryCard({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();

    final fmt = NumberFormat('#,##0', 'ru_RU');
    final allValues = history
        .expand((m) => [m['income'] as double, m['expense'] as double])
        .toList();
    final maxValue = allValues.reduce((a, b) => a > b ? a : b);

    return TBankCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('История по месяцам', style: AppTextStyles.h3),
          const SizedBox(height: 4),
          Text(
            'Доходы и расходы за последние 6 месяцев',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final availableWidth = constraints.maxWidth;
            return Column(
              children: history.map((month) {
                final income = month['income'] as double;
                final expense = month['expense'] as double;
                final label = month['month'] as String;
                final incomeRatio = maxValue > 0 ? income / maxValue : 0.0;
                final expenseRatio = maxValue > 0 ? expense / maxValue : 0.0;
                final barAreaWidth = availableWidth - 48;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 36,
                        child: Text(
                          label,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Доходы
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: Container(
                                    width: barAreaWidth * incomeRatio,
                                    height: 10,
                                    color: AppColors.income,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${fmt.format(income)} ₽',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    fontSize: 10,
                                    color: AppColors.income,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            // Расходы
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: Container(
                                    width: barAreaWidth * expenseRatio,
                                    height: 10,
                                    color: AppColors.expense.withOpacity(0.8),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${fmt.format(expense)} ₽',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    fontSize: 10,
                                    color: AppColors.expense,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 4),
          Row(
            children: [
              _LegendDot(color: AppColors.income),
              const SizedBox(width: 4),
              Text('Доходы', style: AppTextStyles.bodySmall),
              const SizedBox(width: 16),
              _LegendDot(color: AppColors.expense),
              const SizedBox(width: 4),
              Text('Расходы', style: AppTextStyles.bodySmall),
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
