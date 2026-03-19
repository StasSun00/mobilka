import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/goal.dart';
import '../../../providers/finance_provider.dart';
import '../../../shared/widgets/tbank_card.dart';
import '../widgets/add_goal_sheet.dart';
import '../widgets/goal_detail_sheet.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  void _showAddGoalSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddGoalSheet(),
    );
  }

  String _getGoalString(int count) {
  if (count % 10 == 1 && count % 100 != 11) {
    return 'цели'; // По 1 цели, по 21 цели
  } else {
    return 'целям'; // По 2 целям, по 5 целям, по 11 целям
  }
}

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    final provider = context.watch<FinanceProvider>();
    final fmt = NumberFormat('#,##0', 'ru_RU');

    return Scaffold(
      appBar: AppBar(
        title: Text('Мои цели', style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Итоговая карточка накоплений
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryYellow,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Всего накоплено',
                    style: TextStyle(fontSize: 13, color: AppColors.textOnYellow, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(provider.convert(provider.totalGoalsSaved)).toStringAsFixed(2)} ${provider.currencySymbol}',
                    style: AppTextStyles.balanceAmount,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'По ${provider.goals.length} ${_getGoalString(provider.goals.length)}',
                    style: TextStyle(fontSize: 16, color: AppColors.textOnYellow.withOpacity(0.8)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            ...provider.goals.map((goal) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _GoalCard(goal: goal),
            )),

            const SizedBox(height: 8),
            // Добавить цель
            GestureDetector(
              onTap: () => _showAddGoalSheet(context),
              child: TBankCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, color: textColor),
                    const SizedBox(width: 8),
                    Text('Добавить цель', style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "fab_goals",
        onPressed: () => _showAddGoalSheet(context),
        backgroundColor: AppColors.primaryYellow,
        foregroundColor: AppColors.textOnYellow,
        elevation: 0,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final Goal goal;

  const _GoalCard({required this.goal});

  void _showContribute(BuildContext context, double balance) {
    final provider = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    final controller = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Пополнить "${goal.title}"', style: AppTextStyles.h3.copyWith(color: textColor)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                onChanged: (_) {
                  if (errorText != null) setState(() => errorText = null);
                },
                decoration: InputDecoration(
                  hintText: 'Сумма',
                  suffixText: '${provider.currencySymbol}',
                  errorText: errorText,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Доступно: ${provider.convert(balance).toStringAsFixed(2)} ${provider.currencySymbol}',
                style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.8)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Отмена', style: TextStyle(color: textColor)),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(controller.text.replaceAll(',', '.'));
                if (amount == null || amount <= 0) {
                  setState(() => errorText = 'Введите корректную сумму');
                  return;
                }

                final baseAmount = provider.convertToBase(amount);

                final error = ctx.read<FinanceProvider>().contributeToGoal(goal.id, baseAmount);
                if (error != null) {
                  setState(() => errorText = error);
                  return;
                }
                HapticFeedback.lightImpact();
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryYellow,
                foregroundColor: AppColors.textOnYellow,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Добавить'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    final provider = context.read<FinanceProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => GoalDetailSheet(goal: goal, currencySymbol: provider.currencySymbol, Provider: provider),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    final provider = context.watch<FinanceProvider>();
    final balance = provider.totalBalance;
    final fmt = NumberFormat('#,##0', 'ru_RU');
    final percent = (goal.progressPercent * 100).round();
    final isCompleted = goal.isCompleted;

    return GestureDetector(
      onTap: () => _showDetail(context),
      child: TBankCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(goal.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal.title, style: AppTextStyles.h3.copyWith(color: textColor)),
                      Text(
                        isCompleted ? 'Цель достигнута! 🎉' : 'До срока: ${_formatDate(goal.targetDate)}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: isCompleted ? AppColors.income : textColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.income.withOpacity(0.1)
                        : AppColors.primaryYellow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$percent%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isCompleted ? AppColors.income : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Прогресс бар
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: goal.progressPercent),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                builder: (_, value, __) => LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isCompleted ? AppColors.income : AppColors.primaryYellow,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${provider.convert(goal.currentAmount).toStringAsFixed(2)} ${provider.currencySymbol}',
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600, color: textColor),
                ),
                Text(
                  'из ${provider.convert(goal.targetAmount).toStringAsFixed(2)} ${provider.currencySymbol}',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),

            if (!isCompleted) ...[
              const SizedBox(height: 6),
              Text(
                'Рекомендую откладывать ~${provider.convert(goal.recommendedMonthlySaving).toStringAsFixed(2)} ${provider.currencySymbol}/мес',
                style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.6)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _showContribute(context, balance),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primaryYellow, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Text(
                    '+ Пополнить',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = ['янв', 'фев', 'мар', 'апр', 'май', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
