import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/transaction.dart';
import '../../../providers/finance_provider.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/transaction_detail_sheet.dart';

enum _Filter { all, income, expense }

enum _PeriodFilter { all, today, week, month }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  _Filter _filter = _Filter.all;
  _PeriodFilter _period = _PeriodFilter.all;
  TransactionCategory? _categoryFilter;

  List<Transaction> _applyFilters(List<Transaction> all) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return all.where((t) {
      // Фильтр по типу
      if (_filter == _Filter.income && t.isExpense) return false;
      if (_filter == _Filter.expense && t.isIncome) return false;

      // Фильтр по периоду
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      switch (_period) {
        case _PeriodFilter.today:
          if (d != today) return false;
        case _PeriodFilter.week:
          if (today.difference(d).inDays > 6) return false;
        case _PeriodFilter.month:
          if (t.date.year != now.year || t.date.month != now.month) return false;
        case _PeriodFilter.all:
          break;
      }

      // Фильтр по категории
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionDetailSheet(transaction: t),
    );
  }

  void _showCategoryPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        final categories = TransactionCategory.values;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Text('Категория', style: AppTextStyles.h3),
                    const Spacer(),
                    if (_categoryFilter != null)
                      TextButton(
                        onPressed: () {
                          setState(() => _categoryFilter = null);
                          Navigator.of(context).pop();
                        },
                        child: const Text('Сбросить', style: TextStyle(color: AppColors.textSecondary)),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: categories.map((cat) {
                    final selected = _categoryFilter == cat;
                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: cat.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(child: Text(cat.emoji, style: const TextStyle(fontSize: 20))),
                      ),
                      title: Text(cat.title, style: AppTextStyles.bodyMedium),
                      trailing: selected ? const Icon(Icons.check_rounded, color: AppColors.primaryYellow) : null,
                      onTap: () {
                        setState(() => _categoryFilter = selected ? null : cat);
                        Navigator.of(context).pop();
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final fmt = NumberFormat('#,##0', 'ru_RU');

    final allSorted = List.of(provider.transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    final filtered = _applyFilters(allSorted);

    // Группировка по дате
    final grouped = <String, List<Transaction>>{};
    for (final t in filtered) {
      final key = _dateKey(t.date);
      grouped.putIfAbsent(key, () => []).add(t);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Операции', style: AppTextStyles.appBarTitle),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Фильтр по типу + кнопка категории
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  _FilterChip(label: 'Все', selected: _filter == _Filter.all, onTap: () => setState(() => _filter = _Filter.all)),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Доходы', selected: _filter == _Filter.income, onTap: () => setState(() => _filter = _Filter.income)),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Расходы', selected: _filter == _Filter.expense, onTap: () => setState(() => _filter = _Filter.expense)),
                  const Spacer(),
                  // Кнопка фильтра по категории
                  GestureDetector(
                    onTap: () => _showCategoryPicker(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _categoryFilter != null ? AppColors.primaryYellow : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: _categoryFilter == null ? Border.all(color: AppColors.border) : null,
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: _categoryFilter != null ? AppColors.textOnYellow : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Фильтр по периоду
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  _FilterChip(label: 'Всё время', selected: _period == _PeriodFilter.all, onTap: () => setState(() => _period = _PeriodFilter.all)),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Сегодня', selected: _period == _PeriodFilter.today, onTap: () => setState(() => _period = _PeriodFilter.today)),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Неделя', selected: _period == _PeriodFilter.week, onTap: () => setState(() => _period = _PeriodFilter.week)),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Месяц', selected: _period == _PeriodFilter.month, onTap: () => setState(() => _period = _PeriodFilter.month)),
                ],
              ),
            ),

            // Активный фильтр категории — чип со сбросом
            if (_categoryFilter != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Row(
                  children: [
                    Container(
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
                            _categoryFilter!.title,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textOnYellow),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => setState(() => _categoryFilter = null),
                            child: const Icon(Icons.close_rounded, size: 14, color: AppColors.textOnYellow),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Итоги
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                children: [
                  _SummaryChip(
                    label: 'Доходы',
                    value: '+${fmt.format(filtered.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount))} ₽',
                    color: AppColors.income,
                  ),
                  const SizedBox(width: 10),
                  _SummaryChip(
                    label: 'Расходы',
                    value: '−${fmt.format(filtered.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount))} ₽',
                    color: AppColors.expense,
                  ),
                ],
              ),
            ),

            Expanded(
              child: filtered.isEmpty
                  ? Center(child: Text('Нет операций', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: grouped.length,
                      itemBuilder: (_, i) {
                        final dateKey = grouped.keys.elementAt(i);
                        final items = grouped[dateKey]!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(dateKey, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                            ),
                            ...items.map((t) => _TransactionTile(
                              transaction: t,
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

  String _dateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return 'Сегодня';
    if (d == yesterday) return 'Вчера';
    return DateFormat('d MMMM', 'ru_RU').format(date);
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryYellow : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: selected ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected ? AppColors.textOnYellow : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
            Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onTap;

  const _TransactionTile({required this.transaction, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0', 'ru_RU');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: transaction.category.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(transaction.category.emoji, style: const TextStyle(fontSize: 20))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(transaction.title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500)),
                  Text(transaction.category.title, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            Text(
              '${transaction.isExpense ? '−' : '+'}${fmt.format(transaction.amount)} ₽',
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
