import 'dart:math';
import '../models/transaction.dart';
import '../models/goal.dart';
import '../models/budget_category.dart';
import '../models/user_profile.dart';
import '../models/persona.dart';

// Набор демо-данных для одного профиля
class MockBundle {
  final UserProfile profile;
  final List<Transaction> transactions;
  final List<Goal> goals;
  final List<BudgetCategory> budgetCategories;

  MockBundle({
    required this.profile,
    required this.transactions,
    required this.goals,
    required this.budgetCategories,
  });
}

// Операция, которая повторяется каждый месяц в один и тот же день (стипендия, аренда)
class _Monthly {
  final int day;
  final TransactionType type;
  final TransactionCategory category;
  final double amount;
  final String title;

  const _Monthly(this.day, this.type, this.category, this.amount, this.title);
}

// Случайная операция: в среднем perWeek раз в неделю, сумма от min до max
class _Frequent {
  final TransactionType type;
  final TransactionCategory category;
  final double perWeek;
  final double min;
  final double max;
  final List<String> titles;

  const _Frequent(this.type, this.category, this.perWeek, this.min, this.max, this.titles);
}

// Описание профиля, из которого генерируются данные
class _PersonaSpec {
  final UserProfile profile;
  final double freeStartBalance; // свободные деньги на карте на начало периода
  final List<_Monthly> monthly;
  final List<_Frequent> frequent;
  final List<Goal> goals;
  final Map<TransactionCategory, double> limits;

  _PersonaSpec({
    required this.profile,
    required this.freeStartBalance,
    required this.monthly,
    required this.frequent,
    required this.goals,
    required this.limits,
  });
}

const _inc = TransactionType.income;
const _exp = TransactionType.expense;

class MockData {
  // Сколько полных месяцев истории генерировать до текущего
  static const _monthsBack = 2;

  // Вымышленная история операций за последние ~3 месяца, считая от сегодняшнего дня.
  // Генератор детерминированный: для одного профиля и одного месяца данные одинаковые.
  static MockBundle forPersona(Persona persona) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(now.year, now.month - _monthsBack, 1);
    final spec = _spec(persona, now);
    final rnd = Random(persona.index * 31 + now.year * 12 + now.month);

    final txs = <Transaction>[];
    var n = 0;
    String nextId() => 'demo_${persona.name}_${n++}';

    // Стартовый остаток: деньги, уже отложенные в цели, плюс свободная сумма
    final saved = spec.goals.fold(0.0, (s, g) => s + g.currentAmount);
    txs.add(Transaction(
      id: nextId(),
      type: _inc,
      category: TransactionCategory.transfer,
      amount: saved + spec.freeStartBalance,
      title: 'Остаток на карте',
      subtitle: 'На начало периода',
      date: start,
    ));

    // Ежемесячные операции
    for (var m = 0; m <= _monthsBack; m++) {
      final monthStart = DateTime(start.year, start.month + m, 1);
      final daysInMonth = DateTime(monthStart.year, monthStart.month + 1, 0).day;
      for (final item in spec.monthly) {
        final date = DateTime(monthStart.year, monthStart.month, min(item.day, daysInMonth), 10);
        if (date.isAfter(now)) continue;
        txs.add(Transaction(
          id: nextId(),
          type: item.type,
          category: item.category,
          amount: item.amount,
          title: item.title,
          date: date,
        ));
      }
    }

    // Случайные операции по дням
    for (var day = start; !day.isAfter(today); day = DateTime(day.year, day.month, day.day + 1)) {
      for (final item in spec.frequent) {
        if (rnd.nextDouble() >= item.perWeek / 7) continue;
        final date = DateTime(day.year, day.month, day.day, 9 + rnd.nextInt(13), rnd.nextInt(60));
        if (date.isAfter(now)) continue;
        txs.add(Transaction(
          id: nextId(),
          type: item.type,
          category: item.category,
          amount: _roundAmount(item, item.min + rnd.nextDouble() * (item.max - item.min)),
          title: item.titles[rnd.nextInt(item.titles.length)],
          date: date,
        ));
      }
    }

    txs.sort((a, b) => b.date.compareTo(a.date));

    return MockBundle(
      profile: spec.profile,
      transactions: txs,
      goals: spec.goals,
      budgetCategories: spec.limits.entries
          .map((e) => BudgetCategory(category: e.key, monthlyLimit: e.value))
          .toList(),
    );
  }

  // Чек в супермаркете с копейками, остальное — круглые суммы
  static double _roundAmount(_Frequent item, double value) {
    if (item.category == TransactionCategory.supermarket) {
      return (value * 100).round() / 100;
    }
    if (value >= 300) return (value / 10).round() * 10.0;
    return value.roundToDouble();
  }

  static DateTime _monthsFromNow(DateTime now, int months) =>
      DateTime(now.year, now.month + months, 1);

  static _PersonaSpec _spec(Persona persona, DateTime now) {
    switch (persona) {
      case Persona.college:
        return _PersonaSpec(
          profile: UserProfile(
            firstName: 'Артём',
            lastName: 'Смирнов',
            avatarInitials: 'АС',
            university: 'Колледж информационных технологий',
            faculty: 'Программирование в компьютерных системах',
            yearOfStudy: 1,
            monthlyBudget: 5000,
            email: 'artem@example.com',
          ),
          freeStartBalance: 1500,
          monthly: const [
            _Monthly(1, _inc, TransactionCategory.transfer, 5500, 'Карманные от родителей'),
            _Monthly(5, _exp, TransactionCategory.subscriptions, 299, 'Подписка на онлайн-кинотеатр'),
          ],
          frequent: const [
            _Frequent(_exp, TransactionCategory.food, 3.5, 80, 180, ['Буфет колледжа', 'Перекус']),
            _Frequent(_exp, TransactionCategory.cafe, 0.9, 250, 450, ['Бургерная', 'Пицца с друзьями']),
            _Frequent(_exp, TransactionCategory.transport, 4, 38, 38, ['Автобус']),
            _Frequent(_exp, TransactionCategory.entertainment, 0.45, 199, 799, ['Игра в магазине приложений', 'Покупка в игре', 'Кино']),
            _Frequent(_exp, TransactionCategory.shopping, 0.12, 400, 1500, ['Маркетплейс', 'Чехол для телефона']),
            _Frequent(_inc, TransactionCategory.gift, 0.1, 500, 1000, ['Подарок от бабушки']),
          ],
          goals: [
            Goal(id: 'demo_g_college_1', title: 'Беспроводные наушники', emoji: '🎧', targetAmount: 6000, currentAmount: 2500, targetDate: _monthsFromNow(now, 5)),
            Goal(id: 'demo_g_college_2', title: 'Подарок маме', emoji: '🎁', targetAmount: 2500, currentAmount: 500, targetDate: _monthsFromNow(now, 2)),
          ],
          limits: const {
            TransactionCategory.food: 2000,
            TransactionCategory.cafe: 1000,
            TransactionCategory.transport: 800,
            TransactionCategory.entertainment: 800,
            TransactionCategory.shopping: 800,
            TransactionCategory.subscriptions: 300,
          },
        );

      case Persona.student:
        return _PersonaSpec(
          profile: UserProfile(
            firstName: 'Иван',
            lastName: 'Петров',
            avatarInitials: 'ИП',
            university: 'ОмГТУ',
            faculty: 'Информационные системы и технологии',
            yearOfStudy: 2,
            monthlyBudget: 15000,
            email: 'ivan@example.com',
          ),
          freeStartBalance: 6000,
          monthly: const [
            _Monthly(1, _inc, TransactionCategory.transfer, 14000, 'Помощь от родителей'),
            _Monthly(25, _inc, TransactionCategory.scholarship, 3200, 'Стипендия'),
            _Monthly(3, _exp, TransactionCategory.housing, 1200, 'Общежитие'),
            _Monthly(12, _exp, TransactionCategory.subscriptions, 399, 'Музыкальная подписка'),
          ],
          frequent: const [
            _Frequent(_exp, TransactionCategory.supermarket, 1.3, 300, 1100, ['Пятёрочка', 'Магнит', 'Лента']),
            _Frequent(_exp, TransactionCategory.food, 3, 150, 260, ['Столовая университета']),
            _Frequent(_exp, TransactionCategory.transport, 5, 38, 38, ['Автобус']),
            _Frequent(_exp, TransactionCategory.delivery, 1, 350, 650, ['Доставка еды', 'Доставка продуктов']),
            _Frequent(_exp, TransactionCategory.cafe, 0.7, 180, 420, ['Кофе', 'Шаурма']),
            _Frequent(_exp, TransactionCategory.entertainment, 0.4, 300, 700, ['Кино', 'Игра в магазине приложений']),
            _Frequent(_exp, TransactionCategory.education, 0.25, 150, 900, ['Распечатка конспектов', 'Учебник']),
            _Frequent(_exp, TransactionCategory.shopping, 0.1, 600, 2500, ['Маркетплейс', 'Одежда']),
            _Frequent(_exp, TransactionCategory.health, 0.15, 200, 800, ['Аптека']),
          ],
          goals: [
            Goal(id: 'demo_g_student_1', title: 'Ноутбук для учёбы', emoji: '💻', targetAmount: 60000, currentAmount: 35000, targetDate: _monthsFromNow(now, 12)),
            Goal(id: 'demo_g_student_2', title: 'Поездка в Питер', emoji: '✈️', targetAmount: 25000, currentAmount: 6000, targetDate: _monthsFromNow(now, 5)),
          ],
          limits: const {
            TransactionCategory.supermarket: 4500,
            TransactionCategory.food: 2500,
            TransactionCategory.delivery: 1500,
            TransactionCategory.cafe: 1000,
            TransactionCategory.transport: 1000,
            TransactionCategory.housing: 1200,
            TransactionCategory.entertainment: 800,
            TransactionCategory.education: 800,
            TransactionCategory.shopping: 1000,
            TransactionCategory.subscriptions: 500,
            TransactionCategory.health: 500,
          },
        );

      case Persona.workingStudent:
        return _PersonaSpec(
          profile: UserProfile(
            firstName: 'Алина',
            lastName: 'Соколова',
            avatarInitials: 'АС',
            university: 'ОмГТУ',
            faculty: 'Прикладная информатика',
            yearOfStudy: 3,
            monthlyBudget: 30000,
            email: 'alina@example.com',
          ),
          freeStartBalance: 15000,
          monthly: const [
            _Monthly(10, _inc, TransactionCategory.salary, 15000, 'Зарплата бариста'),
            _Monthly(25, _inc, TransactionCategory.salary, 15000, 'Зарплата бариста'),
            _Monthly(25, _inc, TransactionCategory.scholarship, 3200, 'Стипендия'),
            _Monthly(2, _exp, TransactionCategory.housing, 13000, 'Аренда комнаты'),
            _Monthly(5, _exp, TransactionCategory.sport, 1800, 'Абонемент в спортзал'),
            _Monthly(12, _exp, TransactionCategory.subscriptions, 399, 'Музыкальная подписка'),
            _Monthly(15, _exp, TransactionCategory.subscriptions, 450, 'Мобильная связь'),
          ],
          frequent: const [
            _Frequent(_exp, TransactionCategory.supermarket, 1.3, 400, 1500, ['Пятёрочка', 'Магнит', 'Лента']),
            _Frequent(_exp, TransactionCategory.delivery, 1.5, 400, 800, ['Доставка еды', 'Доставка роллов', 'Доставка продуктов']),
            _Frequent(_exp, TransactionCategory.transport, 0.8, 250, 500, ['Такси']),
            _Frequent(_exp, TransactionCategory.transport, 3, 38, 38, ['Автобус']),
            _Frequent(_exp, TransactionCategory.cafe, 1, 200, 500, ['Кофе', 'Обед в кафе']),
            _Frequent(_exp, TransactionCategory.entertainment, 0.25, 500, 1200, ['Кино', 'Боулинг', 'Концерт']),
            _Frequent(_exp, TransactionCategory.shopping, 0.18, 800, 3000, ['Маркетплейс', 'Одежда', 'Косметика']),
            _Frequent(_exp, TransactionCategory.health, 0.15, 200, 900, ['Аптека']),
            _Frequent(_inc, TransactionCategory.freelance, 0.2, 2000, 6000, ['Фриланс: вёрстка', 'Фриланс: дизайн']),
          ],
          goals: [
            Goal(id: 'demo_g_working_1', title: 'Подушка безопасности', emoji: '🛟', targetAmount: 40000, currentAmount: 20000, targetDate: _monthsFromNow(now, 9)),
            Goal(id: 'demo_g_working_2', title: 'MacBook Air', emoji: '💻', targetAmount: 110000, currentAmount: 30000, targetDate: _monthsFromNow(now, 12)),
          ],
          limits: const {
            TransactionCategory.housing: 13000,
            TransactionCategory.supermarket: 6000,
            TransactionCategory.delivery: 3000,
            TransactionCategory.transport: 2000,
            TransactionCategory.cafe: 1500,
            TransactionCategory.entertainment: 1500,
            TransactionCategory.shopping: 2500,
            TransactionCategory.subscriptions: 1000,
            TransactionCategory.sport: 1800,
            TransactionCategory.health: 1000,
          },
        );
    }
  }
}
