import 'transaction.dart';

// Как проверяется выполнение задания
enum ChallengeType {
  noCategory, // N дней без трат в категории
  logDays, // записывать траты N разных дней
  saveToGoal, // отложить в цели сумму
  passLesson, // пройти урок
}

// Игровое задание. Прогресс считает FinanceProvider по операциям, взносам в цели и урокам.
class Challenge {
  final String id;
  final String emoji;
  final String title;
  final String description;
  final ChallengeType type;
  final int xp;
  final int days; // для noCategory и logDays
  final TransactionCategory? category; // для noCategory
  final double amount; // для saveToGoal, в рублях
  final String? lessonId; // для passLesson

  const Challenge({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    required this.type,
    required this.xp,
    this.days = 0,
    this.category,
    this.amount = 0,
    this.lessonId,
  });
}

// Текущее состояние задания для отображения
class ChallengeProgress {
  final double current;
  final double target;
  final bool failed;

  const ChallengeProgress(this.current, this.target, {this.failed = false});

  bool get done => !failed && current >= target;
  double get fraction => target <= 0 ? 0 : (current / target).clamp(0.0, 1.0);
}
