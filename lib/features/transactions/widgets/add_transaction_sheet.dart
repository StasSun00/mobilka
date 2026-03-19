import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/transaction.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';

class AddTransactionSheet extends StatefulWidget {
  final TransactionType initialType;

  const AddTransactionSheet({
    super.key,
    this.initialType = TransactionType.expense,
  });

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  late TransactionType _type;
  TransactionCategory _category = TransactionCategory.food;
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();

  static const _expenseCategories = [
    TransactionCategory.food,
    TransactionCategory.supermarket,
    TransactionCategory.cafe,
    TransactionCategory.delivery,
    TransactionCategory.transport,
    TransactionCategory.gasStation,
    TransactionCategory.shopping,
    TransactionCategory.housing,
    TransactionCategory.education,
    TransactionCategory.health,
    TransactionCategory.sport,
    TransactionCategory.beauty,
    TransactionCategory.subscriptions,
    TransactionCategory.pets,
    TransactionCategory.entertainment,
    TransactionCategory.other,
  ];

  static const _incomeCategories = [
    TransactionCategory.scholarship,
    TransactionCategory.salary,
    TransactionCategory.transfer,
    TransactionCategory.freelance,
    TransactionCategory.gift,
    TransactionCategory.cashback,
  ];

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _category = _type == TransactionType.expense
        ? TransactionCategory.food
        : TransactionCategory.scholarship;
  }

  List<TransactionCategory> get _categories =>
      _type == TransactionType.expense ? _expenseCategories : _incomeCategories;

  void _submit() {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    if (amount == null || amount <= 0) return;

    final provider = context.read<FinanceProvider>();
    final amountInBaseCurrency = provider.convertToBase(amount);

    final l10n = AppLocalizations.of(context);
    final title = _titleController.text.trim().isEmpty
        ? l10n.categoryTitle(_category)
        : _titleController.text.trim();

    final t = Transaction(
      id: context.read<FinanceProvider>().generateId(),
      type: _type,
      category: _category,
      amount: amountInBaseCurrency,
      title: title,
      date: DateTime.now(),
    );
    HapticFeedback.lightImpact();
    context.read<FinanceProvider>().addTransaction(t);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color.fromARGB(255, 18, 18, 18) : Colors.white;
    final bgButColor = isDark ? const Color.fromARGB(255, 42, 42, 42) : const Color.fromARGB(255, 238, 238, 238);
    final textColor = isDark ? const Color.fromARGB(255, 206, 206, 206) : Colors.black;
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primaryYellow,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.newTransaction, style: AppTextStyles.h3.copyWith(color: textColor)),
            const SizedBox(height: 16),

            // Тип
            Container(
              decoration: BoxDecoration(
                color: bgButColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _TypeTab(
                    label: l10n.expenseTab,
                    selected: _type == TransactionType.expense,
                    onTap: () => setState(() {
                      _type = TransactionType.expense;
                      _category = TransactionCategory.food;
                    }),
                  ),
                  _TypeTab(
                    label: l10n.incomeTab,
                    selected: _type == TransactionType.income,
                    onTap: () => setState(() {
                      _type = TransactionType.income;
                      _category = TransactionCategory.scholarship;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Сумма
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: AppTextStyles.h2.copyWith(color: textColor),
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: AppTextStyles.h2.copyWith(color: AppColors.textSecondary),
                suffixText: '${context.read<FinanceProvider>().currencySymbol}',
                suffixStyle: AppTextStyles.h2.copyWith(color: AppColors.textSecondary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),

            // Название
            TextField(
              controller: _titleController,
              style: AppTextStyles.bodyLarge.copyWith(color: textColor),
              decoration: InputDecoration(
                hintText: l10n.descriptionHint,
                hintStyle: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            const SizedBox(height: 16),

            // Категория
            Text(l10n.categoryLabel, style: AppTextStyles.bodySmall.copyWith(color: textColor)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final selected = _category == cat;
                return GestureDetector(
                  onTap: () => setState(() => _category = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primaryYellow : bgButColor,
                      borderRadius: BorderRadius.circular(10),
                      border: selected
                          ? null
                          : Border.all(color: const Color.fromARGB(255, 58, 58, 58)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(cat.emoji, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 4),
                        Text(
                          l10n.categoryTitle(cat),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                            color: selected ? AppColors.textOnYellow : textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryYellow,
                  foregroundColor: AppColors.textOnYellow,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(l10n.addButton, style: AppTextStyles.buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeTab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryYellow : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? AppColors.textOnYellow : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
