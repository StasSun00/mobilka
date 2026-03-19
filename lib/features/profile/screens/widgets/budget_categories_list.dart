// lib/features/profile/widgets/budget_categories_list.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/tbank_card.dart';
import '../../../../data/models/budget_category.dart';
import '../../../../providers/finance_provider.dart';

class BudgetCategoriesList extends StatefulWidget {
  final List<BudgetCategory> categories;

  const BudgetCategoriesList({super.key, required this.categories});

  @override
  State<BudgetCategoriesList> createState() => _BudgetCategoriesListState();
}

class _BudgetCategoriesListState extends State<BudgetCategoriesList> {
  bool _expanded = false;

  static const int _initialCount = 4;

  void _showQuickEditDialog(BuildContext context, BudgetCategory category) {
    final provider = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final baseAmount = provider.convert(category.monthlyLimit.toDouble());
    final controller = TextEditingController(text: baseAmount.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(category.title, style: AppTextStyles.h3.copyWith(color: textColor)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Новый лимит для категории:', style: AppTextStyles.bodySmall.copyWith(color: textColor.withValues(alpha: 0.7))),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                suffixText: provider.currencySymbol,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2)),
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
              final amount = double.tryParse(controller.text);
              final baseAmt = provider.convertToBase(amount ?? 0.0);
              if (amount != null && amount > 0) {
                ctx.read<FinanceProvider>().updateCategoryLimit(category, baseAmt);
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
    final fmt = NumberFormat('#,##0', 'ru_RU');

    final total = widget.categories.length;
    final visibleCount = _expanded ? total : _initialCount.clamp(0, total);
    final visible = widget.categories.take(visibleCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                'Управление бюджетом',
                style: AppTextStyles.h3.copyWith(color: textColor, fontSize: 18),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Редактирование категорий в разработке')),
                );
              },
              child: const Text('Изменить', style: TextStyle(color: AppColors.primaryYellow, fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visible.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.25,
          ),
          itemBuilder: (ctx, index) {
            final cat = visible[index];
            final spent = provider.convert(cat.spent.toDouble());
            final limit = provider.convert(cat.monthlyLimit.toDouble());
            final progress = cat.monthlyLimit > 0
                ? (cat.spent / cat.monthlyLimit).clamp(0.0, 1.0)
                : 0.0;
            final overBudget = cat.isOverBudget;
            final barColor = overBudget ? AppColors.expense : AppColors.primaryYellow;

            return TBankCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark
                              ? const Color(0xFF2C2C2C)
                              : const Color(0xFFF0F0F0),
                        ),
                        child: Center(
                          child: Text(cat.emoji, style: const TextStyle(fontSize: 20)),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _showQuickEditDialog(context, cat),
                        child: Icon(Icons.edit_outlined, size: 16, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat.title,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 4,
                      backgroundColor: isDark ? const Color(0xFF3A3A3A) : AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${fmt.format(spent)} ${provider.currencySymbol}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: overBudget ? AppColors.expense : textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '${fmt.format(limit)} ${provider.currencySymbol}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        if (total > _initialCount) ...[
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE5E5E5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _expanded ? 'Скрыть' : 'Показать все $total категорий',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: Icon(Icons.keyboard_arrow_down_rounded, color: textColor, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
