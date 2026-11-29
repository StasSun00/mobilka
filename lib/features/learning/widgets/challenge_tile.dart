import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/challenge.dart';
import '../../../providers/finance_provider.dart';
import '../screens/lesson_screen.dart';

// Карточка игрового задания: описание, прогресс и кнопки «Взять» / «Начать заново»
class ChallengeTile extends StatelessWidget {
  final Challenge challenge;
  final bool compact; // компактный вид для главной: без описания и кнопок

  const ChallengeTile({super.key, required this.challenge, this.compact = false});

  static String progressLabel(Challenge c, ChallengeProgress p, FinanceProvider provider) {
    switch (c.type) {
      case ChallengeType.noCategory:
        return 'День ${p.current.toInt()} из ${c.days}';
      case ChallengeType.logDays:
        return 'Записано дней: ${p.current.toInt()} из ${c.days}';
      case ChallengeType.saveToGoal:
        return 'Отложено ${provider.convert(p.current).toStringAsFixed(0)} из '
            '${provider.convert(c.amount).toStringAsFixed(0)} ${provider.currencySymbol}';
      case ChallengeType.passLesson:
        return p.done ? 'Урок пройден' : 'Урок ещё не пройден';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : AppColors.surface;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white54 : AppColors.textSecondary;

    final completed = provider.isChallengeCompleted(challenge.id);
    final active = provider.isChallengeActive(challenge.id);
    final progress = provider.challengeProgress(challenge);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: progress.failed ? Border.all(color: AppColors.expense.withValues(alpha: 0.5)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(challenge.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  challenge.title,
                  style: AppTextStyles.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                completed ? '✅ +${challenge.xp} XP' : '+${challenge.xp} XP',
                style: AppTextStyles.bodySmall.copyWith(
                  color: completed ? AppColors.income : secondaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 6),
            Text(challenge.description, style: AppTextStyles.bodySmall.copyWith(color: secondaryColor)),
          ],
          if (active) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.fraction,
                minHeight: 6,
                backgroundColor: isDark ? const Color(0xFF2C2C2C) : AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress.failed ? AppColors.expense : AppColors.primaryYellow,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              progress.failed
                  ? 'Сорвалось: была трата в этой категории. Ничего страшного — начни заново.'
                  : progressLabel(challenge, progress, provider),
              style: AppTextStyles.bodySmall.copyWith(
                color: progress.failed ? AppColors.expense : secondaryColor,
              ),
            ),
          ],
          if (!compact && !completed) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (!active || progress.failed)
                  ElevatedButton(
                    onPressed: () => provider.acceptChallenge(challenge.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryYellow,
                      foregroundColor: AppColors.textOnYellow,
                      elevation: 0,
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(progress.failed ? 'Начать заново' : 'Взять задание'),
                  ),
                if (active && challenge.type == ChallengeType.passLesson && challenge.lessonId != null)
                  ElevatedButton(
                    onPressed: () => openLesson(context, challenge.lessonId!),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryYellow,
                      foregroundColor: AppColors.textOnYellow,
                      elevation: 0,
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Открыть урок'),
                  ),
                const Spacer(),
                if (active)
                  TextButton(
                    onPressed: () => provider.abandonChallenge(challenge.id),
                    child: Text('Отказаться', style: TextStyle(color: secondaryColor)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
