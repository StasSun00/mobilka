import 'dart:math';

/// All amounts are in hundredths of the selected display currency.
/// The preview is independent of the transaction ledger.
class PurchasePreview {
  final int budget;
  final int available;
  final int price;
  final int days;

  PurchasePreview({
    required this.budget,
    required this.available,
    required this.price,
    required DateTime today,
  }) : days = DateTime.utc(today.year, today.month + 1, 0).day - today.day + 1,
       assert(price >= 0);

  int get budgetAfter => budget - price;
  int get availableAfter => available - price;
  int get limit => max(0, min(budget, available));
  int get dailyBefore => limit ~/ days;
  int get dailyAfter => max(0, limit - price) ~/ days;

  static int? parsePrice(String input) {
    final value = input.trim();
    if (!RegExp(
      r'^(?:[0-9]+|[0-9]{1,3}(?:[ \u00a0\u202f][0-9]{3})+)(?:[.,][0-9]{0,2})?$',
    ).hasMatch(value)) {
      return null;
    }
    final parts = value.replaceAll(RegExp(r'\s'), '').split(RegExp('[.,]'));
    final fraction = parts.length == 2 ? parts.last : '';
    final cents = int.tryParse(parts.first + fraction.padRight(2, '0'));
    // Keep the input within the precision of the ledger's double amounts.
    if (cents == null || cents <= 0 || cents > 99999999999999) return null;
    return cents;
  }
}
