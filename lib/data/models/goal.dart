import 'dart:math';

enum GoalStatus { active, completed, paused }

class Goal {
  final String id;
  String title;
  String emoji;
  final double targetAmount;
  double currentAmount;
  final DateTime targetDate;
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
}
