import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/transaction.dart';
import '../../../providers/finance_provider.dart';
import '../widgets/add_transaction_sheet.dart';

enum _Filter { all, income, expense }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  _Filter _filter = _Filter.all;

  List<Transaction> _filtered(List<Transaction> all) {
    switch (_filter) {
      case _Filter.income:
        return all.where((t) => t.isIncome).toList();
      case _Filter.expense:
        return all.where((t) => t.isExpense).toList();
      case _Filter.all:
        return all;
    }
  }

  void _showAddSheet(TransactionType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(initialType: type),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final fmt = NumberFormat('#,##0', 'ru_RU');

    final allSorted = List.of(provider.transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    final filtered = _filtered(allSorted);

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
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddSheet(TransactionType.expense),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Фильтр
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  _FilterChip(label: 'Все', selected: _filter == _Filter.all, onTap: () => setState(() => _filter = _Filter.all)),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Доходы', selected: _filter == _Filter.income, onTap: () => setState(() => _filter = _Filter.income)),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Расходы', selected: _filter == _Filter.expense, onTap: () => setState(() => _filter = _Filter.expense)),
                ],
              ),
            ),

            // Итоги
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
                            ...items.map((t) => _TransactionTile(transaction: t)),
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

  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0', 'ru_RU');
    return Padding(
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
    );
  }
}
