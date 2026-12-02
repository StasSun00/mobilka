import 'dart:math';

enum GoalStatus { active, completed, paused }

// Один взнос в цель. История взносов нужна для недельного плана и заданий.
class GoalContribution {
  final String goalId;
  final double amount;
  final DateTime date;

  const GoalContribution({required this.goalId, required this.amount, required this.date});

  Map<String, dynamic> toJson() => {
        'goalId': goalId,
        'amount': amount,
        'date': date.toIso8601String(),
      };

  factory GoalContribution.fromJson(Map<String, dynamic> json) => GoalContribution(
        goalId: json['goalId'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
      );
}

class Goal {
  final String id;
  String title;
  String emoji;
  final double targetAmount;
  double currentAmount;
  DateTime targetDate; // можно перенести, если план нереалистичен
  GoalStatus status;

  Goal({
    required this.id,
    required this.title,
    required this.emoji,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    this.status = GoalStatus.active,
  });

  double get progressPercent => (currentAmount / targetAmount).clamp(0.0, 1.0);
  double get remaining => max(0, targetAmount - currentAmount);
  bool get isCompleted => currentAmount >= targetAmount;

  double get monthsLeft {
    final diff = targetDate.difference(DateTime.now()).inDays / 30;
    return max(1, diff);
  }

  double get recommendedMonthlySaving => remaining / monthsLeft;

  // Недельный план: сколько недель до срока и сколько откладывать каждую неделю
  int get weeksLeft {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final deadline = DateTime.utc(targetDate.year, targetDate.month, targetDate.day);
    return max(1, (deadline.difference(today).inDays / 7).ceil());
  }

  double get weeklyAmount => remaining / weeksLeft;

  DateTime? suggestedDeadline(double freeMoneyPerWeek) {
    if (freeMoneyPerWeek <= 0) return null;
    // Оставляем 30% свободных денег на непредвиденные расходы.
    final weeks = (remaining / (freeMoneyPerWeek * 0.7)).ceil();
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 7 * weeks);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'emoji': emoji,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        'targetDate': targetDate.toIso8601String(),
        'status': status.name,
      };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
        id: json['id'] as String,
        title: json['title'] as String,
        emoji: json['emoji'] as String,
        targetAmount: (json['targetAmount'] as num).toDouble(),
        currentAmount: (json['currentAmount'] as num).toDouble(),
        targetDate: DateTime.parse(json['targetDate'] as String),
        status: GoalStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => GoalStatus.active),
      );
}
