import 'transaction.dart';

class BudgetCategory {
  final TransactionCategory category;
  final double monthlyLimit;
  double spent;

  BudgetCategory({
    required this.category,
    required this.monthlyLimit,
    this.spent = 0,
  });

  String get title => category.title;
  String get emoji => category.emoji;

  double get remaining => monthlyLimit - spent;
  double get progressPercent => (spent / monthlyLimit).clamp(0.0, 1.0);
  bool get isOverBudget => spent > monthlyLimit;
}
