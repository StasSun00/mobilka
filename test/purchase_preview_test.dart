import 'package:best_mobile_app_tb/data/models/purchase_preview.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('цена с запятой, точкой и пробелами в разрядах', () {
    expect(PurchasePreview.parsePrice('1 250,30'), 125030);
    expect(PurchasePreview.parsePrice('1\u00a0250.3'), 125030);
    expect(PurchasePreview.parsePrice('0.01'), 1);
    expect(PurchasePreview.parsePrice(' 42 '), 4200);
    for (final text in [
      '',
      '-1',
      '0',
      '0,00',
      '1.234',
      '1 2',
      '1e3',
      'NaN',
      '1,2.3',
      '1000000000000',
    ]) {
      expect(PurchasePreview.parsePrice(text), isNull, reason: text);
    }
  });

  test('учитывает сегодняшний день и округляет дневную сумму вниз', () {
    final result = PurchasePreview(
      budget: 10000,
      available: 15000,
      price: 2000,
      today: DateTime(2028, 2, 27, 23, 59),
    );
    expect(result.days, 3);
    expect(result.dailyBefore, 3333);
    expect(result.dailyAfter, 2666);
    expect(result.budgetAfter, 8000);
    expect(result.availableAfter, 13000);
  });

  test('в последний день месяца учитывает деньги за вычетом накоплений', () {
    final result = PurchasePreview(
      budget: 10000,
      available: 2000,
      price: 2500,
      today: DateTime(2026, 12, 31),
    );
    expect(result.dailyBefore, 2000);
    expect(result.dailyAfter, 0);
    expect(result.availableAfter, -500);
    expect(result.budgetAfter, 7500);
  });

  test('исчерпанный бюджет и превышение не дают отрицательный лимит', () {
    for (final budget in [-500, 0, 100]) {
      final result = PurchasePreview(
        budget: budget,
        available: 200,
        price: 100,
        today: DateTime(2026, 9, 1),
      );
      expect(result.days, 30);
      expect(result.budgetAfter, budget - 100);
      expect(result.dailyAfter, 0);
    }
  });
}
