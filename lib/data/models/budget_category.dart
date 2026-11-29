import 'transaction.dart';

// Лимит расходов по категории на месяц.
// Сколько потрачено, не хранится здесь: это считает FinanceProvider по транзакциям текущего месяца.
class BudgetCategory {
  final TransactionCategory category;
  double monthlyLimit;
  final String? customTitle;
  final String? customEmoji;

  BudgetCategory({
    required this.category,
    required this.monthlyLimit,
    this.customTitle,
    this.customEmoji,
  });

  // Пользовательская категория: транзакции к ней пока не привязываются
  bool get isCustom => customTitle != null;

  double getProgressWithActual(double actualSpent){
    return monthlyLimit > 0 ? (actualSpent / monthlyLimit).clamp(0.0, 1.0) : 0.0;
  }

  bool checkOverBudget(double actualSpent){
    return actualSpent > monthlyLimit;
  }

  String get title => customTitle ?? category.title;
  String get emoji => customEmoji ?? category.emoji;

  Map<String, dynamic> toJson() => {
        'category': category.name,
        'monthlyLimit': monthlyLimit,
        'customTitle': customTitle,
        'customEmoji': customEmoji,
      };

  factory BudgetCategory.fromJson(Map<String, dynamic> json) => BudgetCategory(
        category: TransactionCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => TransactionCategory.other,
        ),
        monthlyLimit: (json['monthlyLimit'] as num?)?.toDouble() ?? 0,
        customTitle: json['customTitle'] as String?,
        customEmoji: json['customEmoji'] as String?,
      );
}
