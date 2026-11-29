import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/learning/lessons_data.dart';
import '../../../data/models/lesson.dart';
import 'quiz_screen.dart';

// Открывает урок по id. Используется из списка уроков, помощника и подсказок.
void openLesson(BuildContext context, String lessonId) {
  final lesson = LessonsData.byId(lessonId);
  if (lesson == null) return;
  Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)));
}

// Урок: листаемые карточки текста, в конце — переход к тесту
class LessonScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonScreen({super.key, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _page == widget.lesson.cards.length - 1;

  void _next() {
    if (_isLast) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => QuizScreen(lesson: widget.lesson)),
      );
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : AppColors.surface;
    final dotInactive = isDark ? Colors.white24 : AppColors.border;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title, style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: lesson.cards.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) => Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(lesson.emoji, style: const TextStyle(fontSize: 56)),
                        const SizedBox(height: 24),
                        Text(
                          lesson.cards[i],
                          style: AppTextStyles.bodyMedium.copyWith(color: textColor, fontSize: 17, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Точки-индикатор текущей карточки
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(lesson.cards.length, (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _page ? AppColors.primaryYellow : dotInactive,
                    borderRadius: BorderRadius.circular(4),
                  ),
                )),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryYellow,
                    foregroundColor: AppColors.textOnYellow,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    _isLast ? 'Пройти тест' : 'Далее',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
