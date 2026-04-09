import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/transaction.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';

class TransactionDetailSheet extends StatelessWidget {
  final Transaction transaction;
  final String currencySymbol;

  const TransactionDetailSheet({super.key, required this.transaction, required this.currencySymbol});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FinanceProvider>();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color.fromARGB(255, 18, 18, 18) : Colors.white;
    final bgButColor = isDark ? const Color.fromARGB(255, 55, 55, 55) : const Color.fromARGB(255, 238, 238, 238);
    final textColor = isDark ? const Color.fromARGB(255, 215, 215, 215) : AppColors.textPrimary;

    final l10n = AppLocalizations.of(context);
    final fmt = NumberFormat('#,##0.##', Localizations.localeOf(context).toString());
    final dateStr = DateFormat('d MMMM yyyy, HH:mm', Localizations.localeOf(context).toString()).format(transaction.date);
    final isExpense = transaction.isExpense;
    final color = isExpense ? AppColors.expense : AppColors.income;
    final sign = isExpense ? '−' : '+';

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle + кнопка закрыть
          Row(
            children: [
              const Spacer(),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primaryYellow,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: bgButColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Иконка категории
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: transaction.category.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(transaction.category.emoji, style: const TextStyle(fontSize: 36)),
            ),
          ),
          const SizedBox(height: 16),

          // Сумма
          Text(
            '$sign${fmt.format(provider.convert(transaction.amount))} ${currencySymbol}',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),

          // Название
          Text(
            transaction.title,
            style: AppTextStyles.h3.copyWith(color: textColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Детали
          _DetailRow(
            icon: Icons.category_outlined,
            label: l10n.detailCategory,
            value: l10n.categoryTitle(transaction.category),
          ),
          _DetailRow(
            icon: isExpense ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            label: l10n.detailType,
            value: isExpense ? l10n.detailExpense : l10n.detailIncome,
            valueColor: color,
          ),
          _DetailRow(
            icon: Icons.calendar_today_outlined,
            label: l10n.detailDateTime,
            value: dateStr,
          ),

          const SizedBox(height: 16),

          InkWell( // InkWell добавит эффект нажатия
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(provider.locale.languageCode == 'ru' ? 'Удалить?' : 'Delete?'),
                  content: Text(provider.locale.languageCode == 'ru' 
                      ? 'Вы уверены, что хотите удалить эту операцию?' 
                      : 'Are you sure you want to delete this transaction?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(provider.locale.languageCode == 'ru' ? 'Отмена' : 'Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        // ИСПРАВЛЕНО: убрали widget., так как это StatelessWidget
                        provider.deleteTransaction(transaction.id);
                        
                        // Закрываем диалог
                        Navigator.pop(context);
                        // Закрываем шторку (DetailSheet)
                        Navigator.pop(context); 
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(provider.locale.languageCode == 'ru' ? 'Удалено' : 'Deleted')),
                        );
                      },
                      child: const Text('Удалить', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
              child: Row(
                mainAxisSize: MainAxisSize.min, // Чтобы кнопка не растягивалась на весь экран
                children: [
                  const Icon(Icons.delete_forever, color: Colors.red),
                  const SizedBox(width: 8), // Отступ между иконкой и текстом
                  Text(
                    provider.locale.languageCode == 'ru' ? 'Удалить' : 'Delete',
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? const Color.fromARGB(255, 215, 215, 215) : AppColors.textPrimary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: textColor),
          const SizedBox(width: 12),
          Text(label, style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? textColor,
            ),
          ),
        ],
      ),
    );
  }
}
