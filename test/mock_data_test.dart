import 'package:flutter_test/flutter_test.dart';
import 'package:best_mobile_app_tb/data/mock/mock_data.dart';
import 'package:best_mobile_app_tb/data/models/persona.dart';

// Проверяет, что демо-данные каждого профиля пригодны для показа
void main() {
  for (final persona in Persona.values) {
    test('демо-данные: ${persona.name}', () {
      final bundle = MockData.forPersona(persona);
      final now = DateTime.now();

      // Нет операций из будущего
      expect(bundle.transactions.every((t) => !t.date.isAfter(now)), isTrue);

      // Баланс покрывает деньги, отложенные в цели
      final balance = bundle.transactions.fold(0.0, (s, t) => s + t.signedAmount);
      final saved = bundle.goals.fold(0.0, (s, g) => s + g.currentAmount);
      expect(balance, greaterThanOrEqualTo(saved));

      // Сроки целей в будущем
      expect(bundle.goals.every((g) => g.targetDate.isAfter(now)), isTrue);

      // Прошлый полный месяц: траты сопоставимы с бюджетом (не в разы больше или меньше)
      final prev = DateTime(now.year, now.month - 1);
      final prevExpense = bundle.transactions
          .where((t) => t.isExpense && t.date.year == prev.year && t.date.month == prev.month)
          .fold(0.0, (s, t) => s + t.amount);
      final budget = bundle.profile.monthlyBudget;
      expect(prevExpense, inInclusiveRange(budget * 0.6, budget * 1.5));

      // ignore: avoid_print
      print('${persona.name}: операций ${bundle.transactions.length}, баланс ${balance.round()}, '
          'в целях ${saved.round()}, траты прошлого месяца ${prevExpense.round()} из $budget');
    });
  }
}
