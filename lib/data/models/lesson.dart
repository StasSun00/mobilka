// Вопрос квиза: варианты ответа, номер правильного и объяснение,
// которое показывается после ответа (подсказки должны быть учебными)
class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

// Короткий урок: несколько карточек текста и квиз для закрепления
class Lesson {
  final String id;
  final String emoji;
  final String title;
  final String subtitle;
  final int minutes;
  final List<String> cards;
  final List<QuizQuestion> quiz;

  const Lesson({
    required this.id,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.minutes,
    required this.cards,
    required this.quiz,
  });

  // Очки опыта за один правильный ответ
  static const xpPerCorrect = 10;

  // Урок считается пройденным, если правильных ответов не меньше 2 из 3
  int get passScore => (quiz.length * 2 / 3).ceil();
}
