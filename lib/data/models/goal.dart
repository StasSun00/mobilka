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
