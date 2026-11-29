import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:best_mobile_app_tb/data/learning/challenges_data.dart';
import 'package:best_mobile_app_tb/data/learning/lessons_data.dart';
import 'package:best_mobile_app_tb/data/models/persona.dart';
import 'package:best_mobile_app_tb/data/models/transaction.dart';
import 'package:best_mobile_app_tb/providers/finance_provider.dart';

// Проверяет ленту подсказок: разные профили получают разные подсказки,
// у каждой есть шаг и объяснение, ссылки на уроки и задания существуют
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<FinanceProvider> providerFor(Persona persona) async {
    final p = FinanceProvider();
    await p.setPersona(persona);
    return p;
  }

  for (final persona in Persona.values) {
    test('подсказки: ${persona.name}', () async {
      final p = await providerFor(persona);
      final tips = p.financialTips;

      // ignore: avoid_print
      print('--- ${persona.name}: свободно в неделю ${p.freeMoneyPerWeek.round()}');
      for (final t in tips) {
        // ignore: avoid_print
        print('${t.icon} ${t.title} | ${t.action}');
      }

      expect(tips.length, greaterThanOrEqualTo(3));
      for (final t in tips) {
        expect(t.action, isNotNull, reason: t.title);
        expect(t.why, isNotNull, reason: t.title);
        if (t.lessonId != null) expect(LessonsData.byId(t.lessonId!), isNotNull);
        if (t.challengeId != null) expect(ChallengesData.byId(t.challengeId!), isNotNull);
        // Подсказки не советуют финансовые продукты
        final text = '${t.title} ${t.detail} ${t.action} ${t.why}'.toLowerCase();
        for (final word in ['кредит', 'займ', 'акци', 'облигац', 'крипт', 'брокер']) {
          expect(text.contains(word), isFalse, reason: '«$word» в подсказке «${t.title}»');
        }
      }
    });
  }

  test('у разных профилей разные подсказки', () async {
    final titles = <Persona, Set<String>>{};
    for (final persona in Persona.values) {
      titles[persona] = (await providerFor(persona)).financialTips.map((t) => t.title).toSet();
    }
    expect(titles[Persona.college], isNot(equals(titles[Persona.student])));
    expect(titles[Persona.student], isNot(equals(titles[Persona.workingStudent])));
  });

  test('задание из подсказки принимается и считается', () async {
    final p = await providerFor(Persona.student);
    p.acceptChallenge(ChallengeIds.save500);
    expect(p.isChallengeActive(ChallengeIds.save500), isTrue);

    final goal = p.goals.first;
    expect(p.contributeToGoal(goal.id, 500), isNull);
    expect(p.isChallengeCompleted(ChallengeIds.save500), isTrue);
    expect(p.totalXp, ChallengesData.byId(ChallengeIds.save500)!.xp);
  });

  test('перенос срока делает план выполнимым', () async {
    final p = await providerFor(Persona.student);
    final goal = p.goals.firstWhere((g) => g.weeklyAmount > p.freeMoneyPerWeek);
    // Та же формула, что в карточке цели: не больше 70% свободных денег в неделю
    final weeks = (goal.remaining / (p.freeMoneyPerWeek * 0.7)).ceil();
    p.updateGoalDeadline(goal.id, DateTime.now().add(Duration(days: 7 * weeks)));
    final updated = p.goals.firstWhere((g) => g.id == goal.id);
    expect(updated.weeklyAmount, lessThanOrEqualTo(p.freeMoneyPerWeek));
  });

  test('прогноз не растягивает аренду на каждый день', () async {
    final p = await providerFor(Persona.workingStudent);
    // Аренда 13 000 ₽ — обязательный платёж; повседневные траты в день заметно меньше
    expect(p.dailyAverageExpense, lessThan(2000));
  });

  test('неделя без доставки срывается от своей траты', () async {
    final p = await providerFor(Persona.student);
    p.toggleLimitNotifications(false); // в тестах нет системных уведомлений
    p.acceptChallenge(ChallengeIds.noDelivery);
    final c = ChallengesData.byId(ChallengeIds.noDelivery)!;
    expect(p.challengeProgress(c).failed, isFalse);

    p.addTransaction(Transaction(
      id: p.generateId(),
      type: TransactionType.expense,
      category: TransactionCategory.delivery,
      amount: 450,
      title: 'Доставка еды',
      date: DateTime.now(),
    ));
    expect(p.challengeProgress(c).failed, isTrue);
  });
}
