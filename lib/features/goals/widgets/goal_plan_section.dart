import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/goal.dart';
import '../../../providers/finance_provider.dart';

// Цель как выполнимый план: недельный взнос, шаги на ближайшие недели
// и проверка, хватает ли на это свободных денег
class GoalPlanSection extends StatelessWidget {
  final Goal goal;

  const GoalPlanSection({super.key, required this.goal});

  // Сколько шагов плана показывать
  static const _visibleWeeks = 4;

  // Доля свободных денег, которую разумно откладывать, — чтобы оставался запас
  static const _safeShare = 0.7;

  static DateTime _mondayOf(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final boxColor = isDark ? const Color.fromARGB(255, 41, 41, 41) : const Color.fromARGB(255, 241, 241, 241);

    String money(double rub) =>
        '${NumberFormat.decimalPattern('ru').format(provider.convert(rub).round())} ${provider.currencySymbol}';
    final dateFormat = DateFormat('d MMM', 'ru_RU');

    final weekly = goal.weeklyAmount;
    final freeWeekly = provider.freeMoneyPerWeek;
    final realistic = weekly <= freeWeekly;

    // Сколько уже отложено в эту цель на текущей неделе
    final weekStart = _mondayOf(DateTime.now());
    final savedThisWeek = provider.contributions
        .where((c) => c.goalId == goal.id && !c.date.isBefore(weekStart))
        .fold(0.0, (s, c) => s + c.amount);
    final thisWeekDone = savedThisWeek >= weekly;

    // Реальный срок: откладывать не больше 70% свободных денег в неделю
    final safeWeekly = freeWeekly * _safeShare;
    final realisticDate = safeWeekly > 0
        ? DateTime.now().add(Duration(days: 7 * (goal.remaining / safeWeekly).ceil()))
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: boxColor, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🗓️', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text('План накопления', style: AppTextStyles.h3.copyWith(color: textColor)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Откладывай ${money(weekly)} в неделю — до срока ${goal.weeksLeft} нед.',
            style: AppTextStyles.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          // Шаги на ближайшие недели: первая — текущая
          ...List.generate(min(_visibleWeeks, goal.weeksLeft), (i) {
            final monday = weekStart.add(Duration(days: 7 * i));
            final isCurrent = i == 0;
            final done = isCurrent && thisWeekDone;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    size: 20,
                    color: done ? AppColors.income : (isCurrent ? AppColors.primaryYellow : secondaryColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isCurrent ? 'Эта неделя (с ${dateFormat.format(monday)})' : 'Неделя с ${dateFormat.format(monday)}',
                      style: AppTextStyles.bodyMedium.copyWith(color: textColor),
                    ),
                  ),
                  Text(
                    isCurrent ? '${money(savedThisWeek)} / ${money(weekly)}' : money(weekly),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: done ? AppColors.income : secondaryColor,
                      fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          }),
          if (goal.weeksLeft > _visibleWeeks)
            Text(
              '…и ещё ${goal.weeksLeft - _visibleWeeks} нед. по ${money(weekly)}',
              style: AppTextStyles.bodySmall.copyWith(color: secondaryColor),
            ),

          const SizedBox(height: 12),

          // Проверка реалистичности
          if (realistic)
            Text(
              '✅ План по силам: свободных денег у тебя около ${money(freeWeekly)} в неделю.',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.income, fontWeight: FontWeight.w600),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.expense.withValues(alpha: isDark ? 0.18 : 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.expense.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⚠️ План не по силам',
                    style: AppTextStyles.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Нужно ${money(weekly)} в неделю, а свободных денег — около ${money(freeWeekly)}. '
                    'Свободные деньги — это доход минус расходы прошлого месяца.',
                    style: AppTextStyles.bodySmall.copyWith(color: textColor),
                  ),
                  const SizedBox(height: 8),
                  if (realisticDate != null)
                    ElevatedButton(
                      onPressed: () {
                        provider.updateGoalDeadline(goal.id, realisticDate);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Срок перенесён на ${DateFormat('d MMMM yyyy', 'ru_RU').format(realisticDate)}'),
                        ));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryYellow,
                        foregroundColor: AppColors.textOnYellow,
                        elevation: 0,
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Перенести срок на ${DateFormat('MMMM yyyy', 'ru_RU').format(realisticDate)}'),
                    )
                  else
                    Text(
                      'Сейчас расходы не меньше доходов. Сначала освободи деньги — спроси помощника «как сэкономить».',
                      style: AppTextStyles.bodySmall.copyWith(color: textColor),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
