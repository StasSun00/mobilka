import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/learning/lessons_data.dart';
import '../../../data/models/lesson.dart';
import '../../../providers/finance_provider.dart';
import '../../../data/learning/challenges_data.dart';
import '../../../data/models/challenge.dart';
import '../widgets/challenge_tile.dart';
import 'lesson_screen.dart';

// Вкладка «Учёба»: прогресс обучения и список уроков
class LearningScreen extends StatelessWidget {
  const LearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final total = LessonsData.all.length;
    final passed = provider.passedLessonsCount;

    // Задания: сначала активные, потом доступные, в конце выполненные
    int rank(Challenge c) => provider.isChallengeActive(c.id)
        ? 0
        : provider.isChallengeCompleted(c.id)
            ? 2
            : 1;
    final challenges = [...ChallengesData.all]..sort((a, b) => rank(a).compareTo(rank(b)));

    return Scaffold(
      appBar: AppBar(
        title: Text('Учёба', style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ProgressHeader(
              xp: provider.totalXp,
              passed: passed,
              total: total,
              challengesDone: provider.completedChallengesCount,
            ),
            const SizedBox(height: 20),
            Text('Уроки', style: AppTextStyles.h3.copyWith(color: textColor)),
            const SizedBox(height: 12),
            ...LessonsData.all.map((lesson) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LessonTile(
                    lesson: lesson,
                    score: provider.lessonScore(lesson.id),
                    passed: provider.isLessonPassed(lesson),
                  ),
                )),
            const SizedBox(height: 20),
            Text('Задания', style: AppTextStyles.h3.copyWith(color: textColor)),
            const SizedBox(height: 4),
            Text(
              'Маленькие шаги, которые закрепляют привычки. Прогресс считается по операциям, '
              'которые ты добавляешь сам.',
              style: AppTextStyles.bodySmall.copyWith(color: isDark ? Colors.white54 : AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            ...challenges.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ChallengeTile(challenge: c),
                )),
          ],
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  final int xp;
  final int passed;
  final int total;
  final int challengesDone;

  const _ProgressHeader({
    required this.xp,
    required this.passed,
    required this.total,
    required this.challengesDone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryYellow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('⭐', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Text(
                '$xp XP',
                style: AppTextStyles.balanceAmount.copyWith(fontSize: 28),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Пройдено уроков: $passed из $total · выполнено заданий: $challengesDone',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textOnYellow),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : passed / total,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.5),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentDark),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'XP дают правильные ответы в тестах (${Lesson.xpPerCorrect} за каждый) и выполненные задания',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textOnYellow.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final Lesson lesson;
  final int score;
  final bool passed;

  const _LessonTile({required this.lesson, required this.score, required this.passed});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : AppColors.surface;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white54 : AppColors.textSecondary;

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => openLesson(context, lesson.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primaryYellow.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(lesson.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lesson.title, style: AppTextStyles.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(lesson.subtitle, style: AppTextStyles.bodySmall.copyWith(color: secondaryColor)),
                    const SizedBox(height: 4),
                    Text(
                      score > 0
                          ? '${lesson.minutes} мин · тест: $score из ${lesson.quiz.length}'
                          : '${lesson.minutes} мин',
                      style: AppTextStyles.bodySmall.copyWith(color: secondaryColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                passed ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                color: passed ? AppColors.income : secondaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
