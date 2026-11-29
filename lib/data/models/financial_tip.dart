enum TipCategory { warning, success, info, goal }

// Подсказка навигатора в формате «наблюдение → маленький шаг → почему».
// actionRoute: 'goals' | 'profile' | 'transactions' | 'analytics' | 'learning' | null
class FinancialTip {
  final String icon;
  final String title;
  final String detail; // наблюдение по данным
  final String? action; // маленький конкретный шаг
  final String? why; // объяснение с цифрами
  final String? lessonId; // урок по теме
  final String? challengeId; // задание, которое можно принять из подсказки
  final TipCategory category;
  final String? actionLabel;
  final String? actionRoute;

  const FinancialTip({
    required this.icon,
    required this.title,
    required this.detail,
    this.action,
    this.why,
    this.lessonId,
    this.challengeId,
    this.category = TipCategory.info,
    this.actionLabel,
    this.actionRoute,
  });
}
