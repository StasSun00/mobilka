import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/goal.dart';
import '../../../providers/finance_provider.dart';

class GoalDetailSheet extends StatelessWidget {
  final Goal goal;
  final String currencySymbol;
  final FinanceProvider Provider;

  const GoalDetailSheet({super.key, required this.goal, required this.currencySymbol, required this.Provider});

  String _formatDate(DateTime date) {
    final months = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _getMotivation(String emoji) {
    switch (emoji) {
      case '💻':
        return 'Хороший ноутбук — это инвестиция в продуктивность на годы вперёд. Правильный инструмент ускоряет работу и учёбу, экономя часы каждую неделю.';
      case '📱':
        return 'Современный смартфон — это не просто гаджет, а центр вашей цифровой жизни. Плановая покупка лучше импульсивного кредита.';
      case '✈️':
        return 'Путешествия расширяют кругозор и дают опыт, который невозможно купить в магазине. Каждая поездка — это истории на всю жизнь.';
      case '🎮':
        return 'Осознанный отдых — часть здорового баланса. Откладывая на любимое хобби заранее, вы наслаждаетесь без чувства вины.';
      case '🏠':
        return 'Собственное жильё или уютный быт — одна из самых важных составляющих комфортной жизни. Каждый рубль здесь работает на ваш покой.';
      case '🎓':
        return 'Образование — лучшее вложение в себя. Новые знания и навыки открывают двери, которые иначе остались бы закрытыми.';
      case '🚗':
        return 'Личный транспорт — это свобода передвижения и экономия времени. Накопить самостоятельно выгоднее автокредита.';
      case '🏋️':
        return 'Инвестиции в здоровье окупаются многократно. Хорошее оборудование или абонемент — это забота о себе на долгосрочную перспективу.';
      case '🎸':
        return 'Творчество и музыка развивают мозг и дают выход эмоциям. Качественный инструмент вдохновляет играть больше.';
      case '📷':
        return 'Фотография позволяет сохранять моменты навсегда. Хорошая камера — это не трата, а способ создавать ценность.';
      case '💍':
        return 'Особые моменты заслуживают особых подарков. Планирование такой покупки — признак зрелости и заботы.';
      default:
        return 'Финансовая цель — это про дисциплину и уверенность в будущем. Каждое пополнение приближает вас к мечте и укрепляет полезную привычку откладывать.';
    }
  }

  List<String> _getTips(Goal goal, double balance) {
    final fmt = NumberFormat('#,##0', 'ru_RU');
    final tips = <String>[];

    tips.add('Откладывайте ~${Provider.convert(goal.recommendedMonthlySaving).toStringAsFixed(2)} ${currencySymbol} в месяц, чтобы достичь цели к сроку.');

    if (goal.progressPercent < 0.3) {
      tips.add('Попробуйте метод «1% от дохода»: каждый раз при получении денег сразу откладывайте 1–5% на цели.');
    } else if (goal.progressPercent < 0.7) {
      tips.add('Вы уже на полпути! Попробуйте челлендж «52 недели»: каждую неделю откладывайте чуть больше прошлой.');
    } else {
      tips.add('Финишная прямая! Небольшие дополнительные пополнения от кэшбэка или подработок быстро закроют остаток.');
    }

    if (balance > goal.remaining * 2) {
      tips.add('На вашем балансе есть запас — можно пополнить цель сразу на бо́льшую сумму и сократить срок.');
    }

    return tips;
  }

  void _confirmDelete(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Удалить цель?'),
        content: Text('Цель "${goal.title}" будет удалена. Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Отмена', style: TextStyle(color: textColor)),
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
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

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
                'Доступно: ${(provider.convert(balance).toStringAsFixed(2))} ${provider.currencySymbol}',
                style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.8)),
              ),
              if (goal.remaining > 0)
                Text(
                  'До цели: ${provider.convert(goal.remaining).toStringAsFixed(2)} ${provider.currencySymbol}',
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
                Navigator.pop(context); // закрыть detail sheet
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final bgColor = isDark ? const Color.fromARGB(255, 19, 19, 19) : Colors.white;
    final bgPolColor = isDark ? const Color.fromARGB(255, 41, 41, 41) : const Color.fromARGB(255, 241, 241, 241);

    final provider = context.watch<FinanceProvider>();
    // Найдём актуальное состояние цели из провайдера
    final currentGoal = provider.goals.firstWhere((g) => g.id == goal.id, orElse: () => goal);
    final balance = provider.totalBalance;
    final fmt = NumberFormat('#,##0', 'ru_RU');
    final percent = (currentGoal.progressPercent * 100).round();
    final isCompleted = currentGoal.isCompleted;
    final motivation = _getMotivation(currentGoal.emoji);
    final tips = _getTips(currentGoal, balance);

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
                                isCompleted ? 'Цель достигнута! 🎉' : 'В процессе',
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
                      Text('Прогресс', style: AppTextStyles.bodyMedium.copyWith(color: textColor.withOpacity(0.7))),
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
                          label: 'Накоплено',
                          label_color: textColor.withOpacity(0.6),
                          value: '${provider.convert(currentGoal.currentAmount).toStringAsFixed(2)} ${provider.currencySymbol}',
                          valueColor: AppColors.income,
                        ),
                        const Divider(height: 16, color: AppColors.border),
                        _InfoRow(
                          label: 'Цель',
                          label_color: textColor.withOpacity(0.6),
                          value: '${provider.convert(currentGoal.targetAmount).toStringAsFixed(2)} ${provider.currencySymbol}',
                          valueColor: textColor,
                        ),
                        if (!isCompleted) ...[
                          const Divider(height: 16, color: AppColors.border),
                          _InfoRow(
                            label: 'Осталось накопить',
                            label_color: textColor.withOpacity(0.6),
                            value: '${provider.convert(currentGoal.remaining).toStringAsFixed(2)} ${provider.currencySymbol}',
                            valueColor: AppColors.expense,
                          ),
                          const Divider(height: 16, color: AppColors.border),
                          _InfoRow(
                            label: 'Срок',
                            label_color: textColor.withOpacity(0.6),
                            value: _formatDate(currentGoal.targetDate),
                            valueColor: textColor,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Зачем это нужно
                  _Section(
                    icon: '💡',
                    title: 'Зачем это нужно',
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
                    title: 'Советы по накоплению',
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
                        child: const Text(
                          'Пополнить цель',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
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
                      child: const Text(
                        'Удалить цель',
                        style: TextStyle(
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
