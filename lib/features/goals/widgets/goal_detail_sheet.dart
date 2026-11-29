import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/goal.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';
import 'goal_plan_section.dart';

class GoalDetailSheet extends StatelessWidget {
  final Goal goal;
  final String currencySymbol;
  final FinanceProvider Provider;

  const GoalDetailSheet({super.key, required this.goal, required this.currencySymbol, required this.Provider});

  String _formatDate(DateTime date, AppLocalizations l10n) {
    return '${date.day} ${l10n.monthGenitive(date.month)} ${date.year}';
  }

  void _confirmDelete(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.deleteGoalTitle),
        content: Text(l10n.deleteGoalContent(goal.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel, style: TextStyle(color: textColor)),
          ),
          ElevatedButton(
            onPressed: () {
              ctx.read<FinanceProvider>().deleteGoal(goal.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.expense,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(l10n.deleteGoal),
          ),
        ],
      ),
    );
  }

  void _showContribute(BuildContext context, double balance) {
    final l10n = AppLocalizations.of(context);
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
          title: Text('${l10n.contributeTitle} "${goal.title}"', style: AppTextStyles.h3.copyWith(color: textColor)),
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
                  hintText: l10n.amountHint,
                  suffixText: '${provider.currencySymbol}',
                  errorText: errorText,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${l10n.available} ${(provider.convert(balance).toStringAsFixed(2))} ${provider.currencySymbol}',
                style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.8)),
              ),
              if (goal.remaining > 0)
                Text(
                  '${l10n.untilGoal} ${provider.convert(goal.remaining).toStringAsFixed(2)} ${provider.currencySymbol}',
                  style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.8)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel, style: TextStyle(color: textColor)),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(controller.text.replaceAll(',', '.'));
                if (amount == null || amount <= 0) {
                  setState(() => errorText = l10n.enterValidAmount);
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
                Navigator.pop(context); // закрыть detail sheet
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryYellow,
                foregroundColor: AppColors.textOnYellow,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(l10n.addButton),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final bgColor = isDark ? const Color.fromARGB(255, 19, 19, 19) : Colors.white;
    final bgPolColor = isDark ? const Color.fromARGB(255, 41, 41, 41) : const Color.fromARGB(255, 241, 241, 241);

    final provider = context.watch<FinanceProvider>();
    final currentGoal = provider.goals.firstWhere((g) => g.id == goal.id, orElse: () => goal);
    final balance = provider.totalBalance;
    final percent = (currentGoal.progressPercent * 100).round();
    final isCompleted = currentGoal.isCompleted;
    final motivation = l10n.goalMotivation(currentGoal.emoji);
    final tips = l10n.goalTips(
      provider.convert(currentGoal.recommendedMonthlySaving),
      provider.currencySymbol,
      currentGoal.progressPercent,
      provider.convert(balance),
      provider.convert(currentGoal.remaining),
    );

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle + кнопка закрыть
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
            child: Row(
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
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: textColor),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Шапка
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(currentGoal.emoji, style: const TextStyle(fontSize: 48)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(currentGoal.title, style: AppTextStyles.h2.copyWith(color: textColor)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? AppColors.income.withOpacity(0.2)
                                    : AppColors.primaryYellow.withOpacity(1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isCompleted ? l10n.goalAchieved : l10n.goalInProgress,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isCompleted ? AppColors.income : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Прогресс
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.progress, style: AppTextStyles.bodyMedium.copyWith(color: textColor.withOpacity(0.7))),
                      Text('$percent%', style: AppTextStyles.h3.copyWith(
                        color: isCompleted ? AppColors.income : textColor,
                      )),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: currentGoal.progressPercent),
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeOut,
                      builder: (_, value, __) => LinearProgressIndicator(
                        value: value,
                        minHeight: 10,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isCompleted ? AppColors.income : AppColors.primaryYellow,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Суммы
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bgPolColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _InfoRow(
                          label: l10n.savedAmount,
                          label_color: textColor.withOpacity(0.6),
                          value: '${provider.convert(currentGoal.currentAmount).toStringAsFixed(2)} ${provider.currencySymbol}',
                          valueColor: AppColors.income,
                        ),
                        const Divider(height: 16, color: AppColors.border),
                        _InfoRow(
                          label: l10n.targetLabel,
                          label_color: textColor.withOpacity(0.6),
                          value: '${provider.convert(currentGoal.targetAmount).toStringAsFixed(2)} ${provider.currencySymbol}',
                          valueColor: textColor,
                        ),
                        if (!isCompleted) ...[
                          const Divider(height: 16, color: AppColors.border),
                          _InfoRow(
                            label: l10n.remainingToSave,
                            label_color: textColor.withOpacity(0.6),
                            value: '${provider.convert(currentGoal.remaining).toStringAsFixed(2)} ${provider.currencySymbol}',
                            valueColor: AppColors.expense,
                          ),
                          const Divider(height: 16, color: AppColors.border),
                          _InfoRow(
                            label: l10n.deadlineLabel,
                            label_color: textColor.withOpacity(0.6),
                            value: _formatDate(currentGoal.targetDate, l10n),
                            valueColor: textColor,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // План накопления по неделям
                  if (!isCompleted) ...[
                    GoalPlanSection(goal: currentGoal),
                    const SizedBox(height: 16),
                  ],

                  // Зачем это нужно
                  _Section(
                    icon: '💡',
                    title: l10n.whyNeeded,
                    title_color: textColor,
                    color: bgPolColor,
                    child: Text(
                      motivation,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: textColor,
                        height: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Советы
                  _Section(
                    icon: '🎯',
                    title: l10n.savingTips,
                    title_color: textColor,
                    color: bgPolColor,
                    child: Column(
                      children: tips.asMap().entries.map((e) => Padding(
                        padding: EdgeInsets.only(top: e.key > 0 ? 10 : 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 5),
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryYellow,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                e.value,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: textColor,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Кнопка пополнить
                  if (!isCompleted)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showContribute(context, balance),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryYellow,
                          foregroundColor: AppColors.textOnYellow,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          l10n.contributeGoal,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),

                  // Кнопка удалить цель
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => _confirmDelete(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        l10n.deleteGoal,
                        style: const TextStyle(
                          color: AppColors.expense,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final Color? label_color;
  final String value;
  final Color? valueColor;

  const _InfoRow({required this.label, required this.label_color, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMedium.copyWith(color: label_color ?? AppColors.textSecondary)),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final Color color;
  final String icon;
  final String title;
  final Color? title_color;
  final Widget child;

  const _Section({required this.icon, required this.color, required this.title, required this.title_color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(title, style: AppTextStyles.h3.copyWith(color: title_color)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
