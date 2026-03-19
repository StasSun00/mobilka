import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/transaction.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/transaction_detail_sheet.dart';

enum _TypeFilter { all, income, expense }

enum _PeriodFilter { all, today, week, month, custom }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  _TypeFilter _typeFilter = _TypeFilter.all;
  _PeriodFilter _period = _PeriodFilter.month;
  DateTimeRange? _customRange;
  TransactionCategory? _categoryFilter;
  int _touchedPieIndex = -1;
  
  // Фильтр только по дате и категории (без типа) — для карточек
  List<Transaction> _baseFiltered(List<Transaction> all) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return all.where((t) {
      switch (_period) {
        case _PeriodFilter.today:
          final d = DateTime(t.date.year, t.date.month, t.date.day);
          if (d != today) return false;
        case _PeriodFilter.week:
          final d = DateTime(t.date.year, t.date.month, t.date.day);
          if (today.difference(d).inDays > 6) return false;
        case _PeriodFilter.month:
          if (t.date.year != now.year || t.date.month != now.month) return false;
        case _PeriodFilter.custom:
          if (_customRange != null) {
            final d = DateTime(t.date.year, t.date.month, t.date.day);
            if (d.isBefore(_customRange!.start) || d.isAfter(_customRange!.end)) return false;
          }
        case _PeriodFilter.all:
          break;
      }
      if (_categoryFilter != null && t.category != _categoryFilter) return false;
      return true;
    }).toList();
  }

  void _showAddSheet(TransactionType type) {

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(initialType: type),
    );
  }

  void _showDetail(Transaction t) {
    final provider = context.read<FinanceProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionDetailSheet(transaction: t, currencySymbol: provider.currencySymbol),
    );
  }

  Future<void> _pickCustomRange() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      initialDateRange: _customRange,
      locale: Localizations.localeOf(context),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: isDark ? (ColorScheme.dark(
            primary: AppColors.primaryYellow,
            onPrimary: Colors.black,
            onSurface: Colors.white,
            secondaryContainer: const Color.fromARGB(255, 255, 224, 72).withOpacity(0.3),
          )) : (ColorScheme.light(
            primary: AppColors.primaryYellow,
            onPrimary: Colors.black,
            onSurface: Colors.black,
            secondaryContainer: const Color.fromARGB(255, 255, 224, 72).withOpacity(0.3),
          )),
        ),
        child: child!,
      ),
    );
    if (range != null) {
      setState(() {
        _customRange = range;
        _period = _PeriodFilter.custom;
      });
    }
  }

  void _showCategoryPicker(BuildContext ctx) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final bgColor = isDark ? const Color.fromARGB(255, 19, 19, 19) : const Color.fromARGB(255, 255, 255, 255);
    final l10n = AppLocalizations.of(context);

    showModalBottomSheet(
      context: ctx,
      backgroundColor: bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Text(l10n.categoryLabel, style: AppTextStyles.h3.copyWith(color: textColor)),
                  const Spacer(),
                  if (_categoryFilter != null)
                    TextButton(
                      onPressed: () {
                        setState(() => _categoryFilter = null);
                        Navigator.of(ctx).pop();
                      },
                      child: Text(l10n.resetFilter, style: TextStyle(color: textColor)),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: TransactionCategory.values.map((cat) {
                  final sel = _categoryFilter == cat;
                  return ListTile(
                    leading: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: cat.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(child: Text(cat.emoji, style: const TextStyle(fontSize: 20))),
                    ),
                    title: Text(l10n.categoryTitle(cat), style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                    trailing: sel ? const Icon(Icons.check_rounded, color: AppColors.primaryYellow) : null,
                    onTap: () {
                      setState(() => _categoryFilter = sel ? null : cat);
                      Navigator.of(ctx).pop();
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final l10n = AppLocalizations.of(context);

    final provider = context.watch<FinanceProvider>();

    final allSorted = List.of(provider.transactions)
      ..sort((a, b) => b.date.compareTo(a.date));

    final base = _baseFiltered(allSorted);

    final expenseList = base.where((t) => t.isExpense).toList();
    final incomeList = base.where((t) => t.isIncome).toList();
    final totalExpense = expenseList.fold(0.0, (s, t) => s + t.amount);
    final totalIncome = incomeList.fold(0.0, (s, t) => s + t.amount);

    // Список для отображения (с учётом фильтра типа)
    final displayed = switch (_typeFilter) {
      _TypeFilter.expense => expenseList,
      _TypeFilter.income => incomeList,
      _TypeFilter.all => base,
    };

    // Данные для кольца
    final ringList = _typeFilter == _TypeFilter.expense ? expenseList : incomeList;
    final ringTotal = ringList.fold(0.0, (s, t) => s + t.amount);
    final ringMap = <TransactionCategory, double>{};
    for (final t in ringList) {
      ringMap[t.category] = (ringMap[t.category] ?? 0) + t.amount;
    }
    final ringEntries = ringMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    // Группировка по дате
    final grouped = <String, List<Transaction>>{};
    for (final t in displayed) {
      grouped.putIfAbsent(_dateKey(t.date), () => []).add(t);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionsTitle, style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Строка дата + фильтры
            _buildTopRow(context),

            // Карточки расходы/доходы
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _TypeCard(
                      label: l10n.expensesCard,
                      isExpense: true,
                      currencySymbol: provider.currencySymbol,
                      amount: provider.convert(totalExpense),
                      color: AppColors.expense,
                      selected: _typeFilter == _TypeFilter.expense,
                      transactions: expenseList,
                      onTap: () => setState(() {
                        _touchedPieIndex = -1;
                        _typeFilter = _typeFilter == _TypeFilter.expense
                            ? _TypeFilter.all
                            : _TypeFilter.expense;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TypeCard(
                      label: l10n.incomeCard,
                      isExpense: false,
                      currencySymbol: provider.currencySymbol,
                      amount: provider.convert(totalIncome),
                      color: AppColors.income,
                      selected: _typeFilter == _TypeFilter.income,
                      transactions: incomeList,
                      onTap: () => setState(() {
                        _touchedPieIndex = -1;
                        _typeFilter = _typeFilter == _TypeFilter.income
                            ? _TypeFilter.all
                            : _TypeFilter.income;
                      }),
                    ),
                  ),
                ],
              ),
            ),

            // Кольцо-диаграмма (анимированно)
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeInOut,
              child: _typeFilter != _TypeFilter.all && ringEntries.isNotEmpty
                  ? _buildRingChart(ringEntries, ringTotal, provider.currencySymbol, provider)
                  : const SizedBox.shrink(),
            ),

            // Чип активной категории
            if (_categoryFilter != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: GestureDetector(
                  onTap: () => setState(() => _categoryFilter = null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryYellow,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_categoryFilter!.emoji, style: const TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text(
                          l10n.categoryTitle(_categoryFilter!),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textOnYellow),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.close_rounded, size: 14, color: AppColors.textOnYellow),
                      ],
                    ),
                  ),
                ),
              ),

            // Список операций
            Expanded(
              child: displayed.isEmpty
                  ? Center(
                      child: Text(
                        l10n.noTransactions,
                        style: AppTextStyles.bodyMedium.copyWith(color: textColor),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                      itemCount: grouped.length,
                      itemBuilder: (_, i) {
                        final dateKey = grouped.keys.elementAt(i);
                        final items = grouped[dateKey]!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                dateKey,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            ...items.map((t) => _TransactionTile(
                                  transaction: t,
                                  currencySymbol: provider.currencySymbol,
                                  onTap: () => _showDetail(t),
                                )),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(TransactionType.expense),
        backgroundColor: AppColors.primaryYellow,
        foregroundColor: AppColors.textOnYellow,
        elevation: 0,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildTopRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFmt = DateFormat('d MMM', Localizations.localeOf(context).toString());
    final isCustom = _period == _PeriodFilter.custom && _customRange != null;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color.fromARGB(255, 48, 48, 48) : AppColors.surface;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          if (!isCustom) ...[
            _PeriodChip(
              label: l10n.filterAll,
              selected: _period == _PeriodFilter.all,
              onTap: () => setState(() => _period = _PeriodFilter.all),
            ),
            const SizedBox(width: 6),
            _PeriodChip(
              label: l10n.filterToday,
              selected: _period == _PeriodFilter.today,
              onTap: () => setState(() => _period = _PeriodFilter.today),
            ),
            const SizedBox(width: 6),
            _PeriodChip(
              label: l10n.filterWeek,
              selected: _period == _PeriodFilter.week,
              onTap: () => setState(() => _period = _PeriodFilter.week),
            ),
            const SizedBox(width: 6),
            _PeriodChip(
              label: l10n.filterMonth,
              selected: _period == _PeriodFilter.month,
              onTap: () => setState(() => _period = _PeriodFilter.month),
            ),
          ] else ...[
            GestureDetector(
              onTap: _pickCustomRange,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryYellow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${dateFmt.format(_customRange!.start)} – ${dateFmt.format(_customRange!.end)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOnYellow,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => setState(() {
                _period = _PeriodFilter.all;
                _customRange = null;
              }),
              child: Container(
                width: 26, height: 26,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.close_rounded, size: 13, color: AppColors.textSecondary),
              ),
            ),
          ],
          const Spacer(),
          // Календарь
          GestureDetector(
            onTap: _pickCustomRange,
            child: Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: isCustom ? AppColors.primaryYellow : bgColor,
                borderRadius: BorderRadius.circular(10),
                border: isCustom ? null : Border.all(color: AppColors.border),
              ),
              child: Icon(
                Icons.calendar_month_outlined,
                size: 16,
                color: isCustom ? AppColors.textOnYellow : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Категория
          GestureDetector(
            onTap: () => _showCategoryPicker(context),
            child: Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: _categoryFilter != null ? AppColors.primaryYellow : bgColor,
                borderRadius: BorderRadius.circular(10),
                border: _categoryFilter == null ? Border.all(color: AppColors.border) : null,
              ),
              child: Icon(
                Icons.tune_rounded,
                size: 16,
                color: _categoryFilter != null ? AppColors.textOnYellow : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRingChart(
    List<MapEntry<TransactionCategory, double>> entries,
    double total,
    String currencySymbol,
    FinanceProvider provider,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color.fromARGB(255, 48, 48, 48) : AppColors.surface;

    final color = _typeFilter == _TypeFilter.expense ? AppColors.expense : AppColors.income;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              height: 110,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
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
                            _touchedPieIndex =
                                response.touchedSection!.touchedSectionIndex;
                          });
                        },
                      ),
                      centerSpaceRadius: 30,
                      sectionsSpace: 2,
                      sections: entries.asMap().entries.map((entry) {
                        final i = entry.key;
                        final e = entry.value;
                        final isTouched = i == _touchedPieIndex;
                        return PieChartSectionData(
                          value: e.value,
                          color: e.key.color,
                          radius: isTouched ? 36 : 26,
                          title: '',
                          badgeWidget: isTouched
                              ? null
                              : Text(e.key.emoji,
                                  style: const TextStyle(fontSize: 12)),
                          badgePositionPercentageOffset: 1.2,
                        );
                      }).toList(),
                    ),
                  ),
                  // Центр кольца — сумма
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        provider.convert(total).toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                      Text(
                        '${currencySymbol}',
                        style: TextStyle(fontSize: 10, color: color.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: entries.take(6).map((e) {
                  final percent =
                      total > 0 ? (e.value / total * 100).round() : 0;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: e.key.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${AppLocalizations.of(context).categoryTitle(e.key)} $percent%',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dateKey(DateTime date) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return l10n.today;
    if (d == yesterday) return l10n.yesterday;
    return DateFormat('d MMMM', Localizations.localeOf(context).toString()).format(date);
  }
}

// ─── Карточка типа ────────────────────────────────────────────────────────────

class _TypeCard extends StatelessWidget {
  final String label;
  final bool isExpense;
  final double amount;
  final Color color;
  final bool selected;
  final List<Transaction> transactions;
  final VoidCallback onTap;
  final String currencySymbol;

  const _TypeCard({
    required this.label,
    required this.isExpense,
    required this.amount,
    required this.color,
    required this.selected,
    required this.transactions,
    required this.onTap,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final arrowColor = isDark ? Colors.black : Colors.white;

    final total = transactions.fold(0.0, (s, t) => s + t.amount);
    final catMap = <TransactionCategory, double>{};
    for (final t in transactions) {
      catMap[t.category] = (catMap[t.category] ?? 0) + t.amount;
    }
    final catEntries = catMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(selected ? 0.12 : 0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: Icon(
                    isExpense
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    size: 14,
                    color: arrowColor,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${(amount).toStringAsFixed(2)} $currencySymbol',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            // Мини-бар категорий
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: SizedBox(
                height: 5,
                child: total > 0
                    ? Row(
                        children: catEntries.map((e) {
                          return Expanded(
                            flex: (e.value / total * 100).round().clamp(1, 100),
                            child: Container(color: e.key.color),
                          );
                        }).toList(),
                      )
                    : Container(color: color.withOpacity(0.25)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Компактный чип периода ───────────────────────────────────────────────────

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color.fromARGB(255, 66, 66, 66) : const Color.fromARGB(255, 237, 237, 237);
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryYellow : bgColor,
          borderRadius: BorderRadius.circular(20),
          border: selected ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected ? AppColors.textOnYellow : textColor,
          ),
        ),
      ),
    );
  }
}

// ─── Тайл транзакции ─────────────────────────────────────────────────────────

class _TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onTap;
  final String currencySymbol;

  const _TransactionTile({required this.transaction, required this.onTap, required this.currencySymbol});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white70 : AppColors.textSecondary;

    final l10n = AppLocalizations.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: transaction.category.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  transaction.category.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    style: AppTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w500, color: textColor),
                  ),
                  Text(
                    l10n.categoryTitle(transaction.category),
                    style: AppTextStyles.bodySmall
                        .copyWith(color: secondaryColor),
                  ),
                ],
              ),
            ),
            Text(
              '${transaction.isExpense ? '−' : '+'}${((provider.convert(transaction.amount))).toStringAsFixed(2)} ${currencySymbol}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: transaction.isExpense ? AppColors.expense : AppColors.income,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
