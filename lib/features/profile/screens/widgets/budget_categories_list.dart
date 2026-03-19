// lib/features/profile/widgets/budget_categories_list.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/tbank_card.dart';
import '../../../../data/models/budget_category.dart'; // Предполагаю, что модель есть
import '../../../../providers/finance_provider.dart'; // Обязательно импортируем провайдер

class BudgetCategoriesList extends StatelessWidget {
  final List<BudgetCategory> categories;

  const BudgetCategoriesList({super.key, required this.categories});

  // Внутренняя функция для показа диалога быстрого редактирования
  void _showQuickEditDialog(BuildContext context, BudgetCategory category) {
    final provider = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    // Текстовый контрол1ер, который сразу содержит текущий лимит
    final baseAmount = provider.convert(category.monthlyLimit.toDouble());
    final controller = TextEditingController(text: baseAmount.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(category.title, style: AppTextStyles.h3.copyWith(color: textColor)),
        content: Column(
          mainAxisSize: MainAxisSize.min, // Чтобы диалог не растягивался на весь экран
          children: [
            Text('Новый лимит для категории:', style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.7))),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                suffixText: '${provider.currencySymbol}',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.primaryYellow, width: 2)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              // Пытаемся распарсить введенную сумму
              final amount = double.tryParse(controller.text);

              final baseAmount = provider.convertToBase(amount ?? 0.0);
              if (amount != null && amount > 0) {
                // Если сумма валидна, вызываем метод провайдера
                // ctx.read, а не watch, потому что мы внутри onPressed
                ctx.read<FinanceProvider>().updateCategoryLimit(category, baseAmount);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Лимит категории обновлен')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryYellow,
              foregroundColor: AppColors.textOnYellow,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final bgPoleColor = isDark ? Color.fromARGB(255, 50, 50, 50).withOpacity(0.7) : const Color.fromARGB(255, 227, 227, 227);

    final fmt = NumberFormat('#,##0', 'ru_RU');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Управление бюджетом', style: AppTextStyles.h3.copyWith(color: textColor, fontSize: 18)),
            // Это общая кнопка, её можно оставить как мок или убрать
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Редактирование категорий в разработке')),
                );
              },
              child: const Text('Изменить лимиты',
                  style: TextStyle(color: AppColors.primaryYellow, fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Используем ListView.separated для автоматических разделителей
        ListView.separated(
          shrinkWrap: true, // Чтобы GridView работал внутри ListView профиля
          physics: const NeverScrollableScrollPhysics(), // Отключаем скролл
          itemCount: categories.length,
          separatorBuilder: (ctx, index) => const SizedBox(height: 8),
          itemBuilder: (ctx, index) {
            final cat = categories[index];
            return TBankCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                        color: bgPoleColor,
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                        child: Text(cat.emoji, style: const TextStyle(fontSize: 18))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cat.title, style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                        const SizedBox(height: 2),
                        Text('Лимит: ${provider.convert(cat.monthlyLimit).toStringAsFixed(2)} ${provider.currencySymbol}',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: textColor.withOpacity(0.6))),
                      ],
                    ),
                  ),
                  // Иконка карандаша для редактирования
                  IconButton(
                    icon: const Icon(Icons.edit,
                        size: 18, color: AppColors.textSecondary),
                    onPressed: () {
                      // Вызываем диалог быстрого редактирования для этой категории
                      _showQuickEditDialog(context, cat);
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}