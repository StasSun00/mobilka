enum TipCategory { warning, success, info, goal }

class FinancialTip {
  final String icon;
  final String title;
  final String detail;
  final TipCategory category;

  const FinancialTip({
    required this.icon,
    required this.title,
    required this.detail,
    this.category = TipCategory.info,
  });
}
