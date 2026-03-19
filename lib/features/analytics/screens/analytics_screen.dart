import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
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
  bool _categoriesExpanded = false;
  static const int _categoriesInitialCount = 5;

  String _currentMonthLabel() {
    const months = ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
      'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final expenseMap = provider.expenseByCategory;
    final totalExpense = provider.monthlyExpense;
    final categories = provider.budgetCategories;
    final history = provider.monthlyHistory;
    final period = provider.historyPeriod;

    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = textColor.withOpacity(0.6);

    // Данные для pie chart (только категории с расходами)
    final pieEntries = expenseMap.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Для категорий — collapse
    final totalCats = categories.length;
    final visibleCats = _categoriesExpanded
        ? categories
        : categories.take(_categoriesInitialCount).toList();

    // Доходы/расходы за прошлый месяц (для тренда)
    final prevMonthIncome = history.length >= 2 ? history[history.length - 2]['income'] as double : 0.0;
    final prevMonthExpense = history.length >= 2 ? history[history.length - 2]['expense'] as double : 0.0;
    final savingsThisMonth = provider.monthlyIncome - totalExpense;
    final savingsRate = provider.monthlyIncome > 0 ? (savingsThisMonth / provider.monthlyIncome * 100) : 0.0;
    final prevSavings = prevMonthIncome - prevMonthExpense;
    final savingsTrend = savingsThisMonth - prevSavings;

    // maxY для bar chart (учёт обоих столбцов)
    double maxBarY = 1.0;
    if (history.isNotEmpty) {
      for (final m in history) {
        final inc = m['income'] as double;
        final exp = m['expense'] as double;
        if (inc > maxBarY) maxBarY = inc;
        if (exp > maxBarY) maxBarY = exp;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Аналитика', style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Шапка месяца ────────────────────────────────────────────────
            TBankCard(
              color: AppColors.primaryYellow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_currentMonthLabel(), style: TextStyle(fontSize: 13, color: textColor, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(
                    '${provider.convert(totalExpense).toStringAsFixed(2)} ${provider.currencySymbol}',
                    style: AppTextStyles.balanceAmount.copyWith(color: textColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'потрачено из ${provider.convert(provider.monthlyBudget).toStringAsFixed(2)} ${provider.currencySymbol}',
                    style: TextStyle(fontSize: 13, color: textColor.withOpacity(0.75)),
                  ),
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
            const SizedBox(height: 12),

            // ── Карточки-инсайты ─────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _InsightCard(
                    isDark: isDark,
                    icon: Icons.savings_outlined,
                    iconColor: AppColors.income,
                    label: 'Сбережения',
                    value: '${provider.convert(savingsThisMonth).toStringAsFixed(0)} ${provider.currencySymbol}',
                    sub: savingsTrend >= 0
                        ? '↑ на ${provider.convert(savingsTrend).toStringAsFixed(0)}'
                        : '↓ на ${provider.convert(-savingsTrend).toStringAsFixed(0)}',
                    subColor: savingsTrend >= 0 ? AppColors.income : AppColors.expense,
                    textColor: textColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InsightCard(
                    isDark: isDark,
                    icon: Icons.percent_rounded,
                    iconColor: AppColors.primaryYellow,
                    label: 'Норма сбереж.',
                    value: '${savingsRate.toStringAsFixed(1)}%',
                    sub: savingsRate >= 20 ? '✓ Хороший уровень' : 'Рекомендовано 20%',
                    subColor: savingsRate >= 20 ? AppColors.income : AppColors.textSecondary,
                    textColor: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _InsightCard(
                    isDark: isDark,
                    icon: Icons.today_outlined,
                    iconColor: const Color(0xFF7B61FF),
                    label: 'В день',
                    value: '${provider.convert(provider.dailyAverageExpense).toStringAsFixed(0)} ${provider.currencySymbol}',
                    sub: 'ср. расход',
                    subColor: AppColors.textSecondary,
                    textColor: textColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InsightCard(
                    isDark: isDark,
                    icon: Icons.arrow_upward_rounded,
                    iconColor: const Color(0xFFE67E22),
                    label: 'Доходы',
                    value: '${provider.convert(provider.monthlyIncome).toStringAsFixed(0)} ${provider.currencySymbol}',
                    sub: prevMonthIncome > 0
                        ? (provider.monthlyIncome >= prevMonthIncome ? '↑ vs прошлый мес.' : '↓ vs прошлый мес.')
                        : 'за этот месяц',
                    subColor: provider.monthlyIncome >= prevMonthIncome ? AppColors.income : AppColors.expense,
                    textColor: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Pie Chart ────────────────────────────────────────────────────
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

            // ── Топ категории расходов ───────────────────────────────────────
            if (pieEntries.isNotEmpty) ...[
              Text('Топ расходов', style: AppTextStyles.h3.copyWith(color: textColor)),
              const SizedBox(height: 12),
              TBankCard(
                child: Column(
                  children: pieEntries.take(3).map((e) {
                    final percent = totalExpense > 0 ? e.value / totalExpense : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Text(e.key.emoji, style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(child: Text(e.key.title, style: AppTextStyles.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${provider.convert(e.value).toStringAsFixed(0)} ${provider.currencySymbol}',
                                      style: AppTextStyles.bodySmall.copyWith(color: textColor, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: percent,
                                    minHeight: 5,
                                    backgroundColor: isDark ? const Color(0xFF2C2C2C) : AppColors.border,
                                    valueColor: AlwaysStoppedAnimation<Color>(e.key.color),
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
              ),
              const SizedBox(height: 16),
            ],

            // ── Бюджет по категориям ─────────────────────────────────────────
            Text('Бюджет по категориям', style: AppTextStyles.h3.copyWith(color: textColor)),
            const SizedBox(height: 12),
            TBankCard(
              child: Column(
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                    child: Column(
                      children: visibleCats.map((cat) {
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
                                    '${provider.convert(cat.spent).toStringAsFixed(0)} / ${provider.convert(cat.monthlyLimit).toStringAsFixed(0)} ${provider.currencySymbol}',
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
                                  backgroundColor: isDark ? const Color(0xFF2C2C2C) : AppColors.border,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isOver ? AppColors.expense : cat.category.color,
                                  ),
                                ),
                              ),
                              if (isOver)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Превышен на ${provider.convert(cat.spent - cat.monthlyLimit).toStringAsFixed(0)} ${provider.currencySymbol}',
                                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.expense),
                                  ),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  if (totalCats > _categoriesInitialCount)
                    GestureDetector(
                      onTap: () => setState(() => _categoriesExpanded = !_categoriesExpanded),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                _categoriesExpanded
                                    ? 'Скрыть'
                                    : 'Ещё ${totalCats - _categoriesInitialCount} категорий',
                                key: ValueKey(_categoriesExpanded),
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.primaryYellow,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            AnimatedRotation(
                              turns: _categoriesExpanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primaryYellow, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Bar Chart — доходы и расходы ─────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text('Доходы и расходы', style: AppTextStyles.h3.copyWith(color: textColor))),
                const SizedBox(width: 8),
                _PeriodSelector(
                  selected: period,
                  textColor: textColor,
                  isDark: isDark,
                  onChanged: (p) => provider.setHistoryPeriod(p),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TBankCard(
              child: SizedBox(
                height: 230,
                child: history.isEmpty
                    ? Center(child: Text('Нет данных', style: AppTextStyles.bodyMedium.copyWith(color: subColor)))
                    : BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: maxBarY * 1.2,
                          barTouchData: BarTouchData(
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                final label = rodIndex == 0 ? 'Доход' : 'Расход';
                                return BarTooltipItem(
                                  '$label\n${provider.convert(rod.toY).toStringAsFixed(0)} ${provider.currencySymbol}',
                                  const TextStyle(color: Colors.white, fontSize: 12),
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final idx = value.toInt();
                                  if (idx < 0 || idx >= history.length) return const SizedBox.shrink();
                                  final month = history[idx]['month'] as String;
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
                            getDrawingHorizontalLine: (_) => FlLine(
                              color: isDark ? Colors.white12 : AppColors.border,
                              strokeWidth: 1,
                            ),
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
                                  width: period <= 6 ? 12 : 7,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                ),
                                BarChartRodData(
                                  toY: data['expense'] as double,
                                  color: AppColors.expense,
                                  width: period <= 6 ? 12 : 7,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Legend(color: AppColors.income, label: 'Доходы'),
                const SizedBox(width: 20),
                _Legend(color: AppColors.expense, label: 'Расходы'),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Виджет выбора периода ───────────────────────────────────────────────────

class _PeriodSelector extends StatelessWidget {
  final int selected;
  final Color textColor;
  final bool isDark;
  final ValueChanged<int> onChanged;

  const _PeriodSelector({
    required this.selected,
    required this.textColor,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final options = [
      (3, '3 мес'),
      (6, '6 мес'),
      (12, '12 мес'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF0F2F5),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((opt) {
          final isSelected = opt.$1 == selected;
          return GestureDetector(
            onTap: () => onChanged(opt.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryYellow : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                opt.$2,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.textOnYellow : textColor.withOpacity(0.6),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Карточка-инсайт ─────────────────────────────────────────────────────────

class _InsightCard extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String sub;
  final Color subColor;
  final Color textColor;

  const _InsightCard({
    required this.isDark,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.sub,
    required this.subColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return TBankCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(label, style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.7)), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(sub, style: AppTextStyles.bodySmall.copyWith(color: subColor, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

// ─── Легенда ─────────────────────────────────────────────────────────────────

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
