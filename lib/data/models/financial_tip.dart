enum TipCategory { warning, success, info, goal }

/// actionRoute: 'goals' | 'profile' | 'transactions' | null
class FinancialTip {
  final String icon;
  final String title;
  final String detail;
  final TipCategory category;
  final String? actionLabel;
  final String? actionRoute;

  const FinancialTip({
    required this.icon,
    required this.title,
    required this.detail,
    this.category = TipCategory.info,
    this.actionLabel,
    this.actionRoute,
  });
}
