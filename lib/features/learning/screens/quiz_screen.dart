import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/lesson.dart';
import '../../../providers/finance_provider.dart';
import 'lesson_screen.dart';

// Тест после урока: после каждого ответа показываем, верно ли, и объясняем почему
class QuizScreen extends StatefulWidget {
  final Lesson lesson;

  const QuizScreen({super.key, required this.lesson});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int? _selected;
  int _correct = 0;
  bool _finished = false;

  QuizQuestion get _question => widget.lesson.quiz[_index];

  void _select(int option) {
    if (_selected != null) return;
    final isCorrect = option == _question.correctIndex;
    HapticFeedback.selectionClick();
    setState(() {
      _selected = option;
      if (isCorrect) _correct++;
    });
  }

  void _next() {
    if (_index < widget.lesson.quiz.length - 1) {
      setState(() {
        _index++;
        _selected = null;
      });
    } else {
      context.read<FinanceProvider>().saveQuizResult(widget.lesson.id, _correct);
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = context.palette.textPrimary;

    return Scaffold(
      appBar: AppBar(
        title: Text('Тест: ${widget.lesson.title}', style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _finished ? _buildResult(textColor) : _buildQuestion(textColor),
        ),
      ),
    );
  }

  Widget _buildQuestion(Color textColor) {
    final q = _question;
    final secondaryColor = context.palette.textSecondary;
    final cardColor = context.palette.surface;
    final answered = _selected != null;
    final answeredCorrectly = _selected == q.correctIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            key: ValueKey(_index),
            children: [
              Text(
                'Вопрос ${_index + 1} из ${widget.lesson.quiz.length}',
                style: AppTextStyles.bodySmall.copyWith(color: secondaryColor),
              ),
              const SizedBox(height: 8),
              Text(q.question, style: AppTextStyles.h3.copyWith(color: textColor)),
              const SizedBox(height: 20),
              ...List.generate(q.options.length, (i) {
                // После ответа подсвечиваем правильный вариант зелёным, ошибочный выбор — красным
                Color bg = cardColor;
                Color border = Colors.transparent;
                if (answered && i == q.correctIndex) {
                  bg = AppColors.income.withValues(alpha: 0.15);
                  border = AppColors.income;
                } else if (answered && i == _selected) {
                  bg = AppColors.expense.withValues(alpha: 0.12);
                  border = AppColors.expense;
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _select(i),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border, width: 1.5),
                        ),
                        child: Text(q.options[i], style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                      ),
                    ),
                  ),
                );
              }),
              if (answered) ...[
                const SizedBox(height: 6),
                Text(
                  answeredCorrectly ? '✅ Верно!' : '❌ Не совсем',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: answeredCorrectly ? AppColors.income : AppColors.expense,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(q.explanation, style: AppTextStyles.bodyMedium.copyWith(color: textColor, height: 1.35)),
              ],
            ],
          ),
        ),
        if (answered) ...[
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: ElevatedButton(
              onPressed: _next,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryYellow,
                foregroundColor: AppColors.textOnYellow,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                _index < widget.lesson.quiz.length - 1 ? 'Следующий вопрос' : 'Завершить',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResult(Color textColor) {
    final total = widget.lesson.quiz.length;
    final passed = _correct >= widget.lesson.passScore;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(passed ? '🎉' : '📚', textAlign: TextAlign.center, style: const TextStyle(fontSize: 72)),
        const SizedBox(height: 16),
        Text(
          'Правильно $_correct из $total',
          textAlign: TextAlign.center,
          style: AppTextStyles.h2.copyWith(color: textColor),
        ),
        const SizedBox(height: 8),
        Text(
          passed
              ? 'Урок пройден! +${_correct * Lesson.xpPerCorrect} XP'
              : 'Чтобы пройти урок, нужно ${widget.lesson.passScore} правильных ответа. Перечитай карточки и попробуй ещё раз.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: textColor),
        ),
        const SizedBox(height: 32),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryYellow,
              foregroundColor: AppColors.textOnYellow,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Готово', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => LessonScreen(lesson: widget.lesson)),
          ),
          child: Text('Перечитать урок', style: TextStyle(color: textColor)),
        ),
      ],
    );
  }
}
