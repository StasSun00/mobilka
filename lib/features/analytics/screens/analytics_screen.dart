import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/transaction.dart';
import '../../../providers/finance_provider.dart';
import '../../../shared/widgets/tbank_card.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final fmt = NumberFormat('#,##0', 'ru_RU');
    final expenseMap = provider.expenseByCategory;
    final totalExpense = provider.monthlyExpense;
    final categories = provider.budgetCategories;
    final history = provider.monthlyHistory;

    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    // Данные для pie chart (только категории с расходами)
    final pieEntries = expenseMap.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: Text('Аналитика', style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Шапка месяца
            TBankCard(
              color: AppColors.primaryYellow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Март 2026', style: TextStyle(fontSize: 13, color: textColor, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text('${(provider.convert(totalExpense)).toStringAsFixed(2)} ${provider.currencySymbol}', style: AppTextStyles.balanceAmount.copyWith(color: textColor)),
                  const SizedBox(height: 4),
                  Text('потрачено из ${(provider.convert(provider.monthlyBudget)).toStringAsFixed(2)} ${provider.currencySymbol}', style: TextStyle(fontSize: 13, color: textColor.withOpacity(0.75))),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: provider.budgetUsedPercent,
                      minHeight: 6,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Pie Chart
            if (pieEntries.isNotEmpty) ...[
              Text('Структура расходов', style: AppTextStyles.h3.copyWith(color: textColor)),
              const SizedBox(height: 12),
              TBankCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    response == null ||
                                    response.touchedSection == null) {
                                  _touchedPieIndex = -1;
                                  return;
                                }
                                _touchedPieIndex = response.touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          centerSpaceRadius: 50,
                          sections: pieEntries.asMap().entries.map((entry) {
                            final i = entry.key;
                            final e = entry.value;
                            final isTouched = i == _touchedPieIndex;
                            final percent = totalExpense > 0 ? (e.value / totalExpense * 100) : 0;
                            return PieChartSectionData(
                              value: e.value,
                              color: e.key.color,
                              radius: isTouched ? 75 : 60,
                              title: isTouched ? '${percent.round()}%' : e.key.emoji,
                              titleStyle: TextStyle(
                                fontSize: isTouched ? 14 : 16,
                                fontWeight: FontWeight.w600,
                                color: isTouched ? Colors.white : Colors.transparent,
                              ),
                              badgeWidget: isTouched
                                  ? null
                                  : Text(e.key.emoji, style: const TextStyle(fontSize: 18)),
                              badgePositionPercentageOffset: 0.9,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Легенда
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: pieEntries.map((e) {
                        final percent = totalExpense > 0 ? (e.value / totalExpense * 100).round() : 0;
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(width: 10, height: 10, decoration: BoxDecoration(color: e.key.color, shape: BoxShape.circle)),
                            const SizedBox(width: 4),
                            Text('${e.key.title} $percent%', style: AppTextStyles.bodySmall.copyWith(color: textColor)),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Категории с прогресс-барами
            Text('Бюджет по категориям', style: AppTextStyles.h3.copyWith(color: textColor)),
            const SizedBox(height: 12),
            TBankCard(
              child: Column(
                children: categories.map((cat) {
                  final isOver = cat.isOverBudget;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(cat.emoji, style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(cat.title, style: AppTextStyles.bodyMedium.copyWith(color: textColor))),
                            Text(
                              '${(provider.convert(cat.spent)).toStringAsFixed(2)} / ${(provider.convert(cat.monthlyLimit)).toStringAsFixed(2)} ${provider.currencySymbol}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: isOver ? AppColors.expense : textColor,
                                fontWeight: isOver ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: cat.progressPercent,
                            minHeight: 5,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isOver ? AppColors.expense : cat.category.color,
                            ),
                          ),
                        ),
                        if (isOver)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Превышен на ${(provider.convert(cat.spent - cat.monthlyLimit)).toStringAsFixed(2)} ${provider.currencySymbol}',
                              style: AppTextStyles.bodySmall.copyWith(color: AppColors.expense),
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Bar Chart — 6 месяцев
            Text('Доходы и расходы', style: AppTextStyles.h3.copyWith(color: textColor)),
            const SizedBox(height: 4),
            Text('Последние 6 месяцев', style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.6))),
            const SizedBox(height: 12),
            TBankCard(
              child: SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: history.map((e) => e['income'] as double).reduce((a, b) => a > b ? a : b) * 1.2,
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final label = rodIndex == 0 ? 'Доход' : 'Расход';
                          final fmt2 = NumberFormat('#,##0', 'ru_RU');
                          return BarTooltipItem('$label\n${(provider.convert(rod.toY)).toStringAsFixed(2)} ${provider.currencySymbol}', const TextStyle(color: Colors.white, fontSize: 12));
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final month = history[value.toInt()]['month'] as String;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(month, style: AppTextStyles.label.copyWith(color: textColor)),
                            );
                          },
                          reservedSize: 28,
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.border, strokeWidth: 1),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: history.asMap().entries.map((entry) {
                      final i = entry.key;
                      final data = entry.value;
                      return BarChartGroupData(
                        x: i,
                        barsSpace: 4,
                        barRods: [
                          BarChartRodData(
                            toY: data['income'] as double,
                            color: AppColors.income,
                            width: 12,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                          BarChartRodData(
                            toY: data['expense'] as double,
                            color: AppColors.expense.withOpacity(0.7),
                            width: 12,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Легенда bar chart
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Legend(color: AppColors.income, label: 'Доходы'),
                const SizedBox(width: 20),
                _Legend(color: AppColors.expense.withOpacity(0.7), label: 'Расходы'),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: textColor)),
      ],
    );
  }
}
