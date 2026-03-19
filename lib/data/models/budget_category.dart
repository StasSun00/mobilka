import 'transaction.dart';

class BudgetCategory {
  final TransactionCategory category;
  double monthlyLimit;
  double spent;
  final String? customTitle;
  final String? customEmoji;

  BudgetCategory({
    required this.category,
    required this.monthlyLimit,
    this.spent = 0,
    this.customTitle,
    this.customEmoji,
  });

  String get title => customTitle ?? category.title;
  String get emoji => customEmoji ?? category.emoji;

  double get remaining => monthlyLimit - spent;
  double get progressPercent => monthlyLimit > 0 ? (spent / monthlyLimit).clamp(0.0, 1.0) : 0.0;
  bool get isOverBudget => spent > monthlyLimit;
}
