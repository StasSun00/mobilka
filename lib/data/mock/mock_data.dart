import '../models/transaction.dart';
import '../models/goal.dart';
import '../models/budget_category.dart';
import '../models/user_profile.dart';

class MockData {
  static UserProfile get userProfile => UserProfile(
        firstName: 'Владислав',
        lastName: 'Рогоза',
        avatarInitials: 'ВР',
        university: 'ОмГТУ',
        faculty: 'Информационные системы и технологии',
        yearOfStudy: 2,
        monthlyBudget: 30000,
      );

  static List<Transaction> get transactions => [
        // ── ЯНВАРЬ 2026 ─────────────────────────────────────────────────────
        Transaction(id: 'j1', type: TransactionType.income, category: TransactionCategory.scholarship, amount: 8500, title: 'Стипендия', date: DateTime(2026, 1, 5)),
        Transaction(id: 'j2', type: TransactionType.income, category: TransactionCategory.transfer, amount: 15000, title: 'Помощь от родителей', date: DateTime(2026, 1, 5)),
        Transaction(id: 'j3', type: TransactionType.expense, category: TransactionCategory.housing, amount: 12000, title: 'Аренда комнаты', date: DateTime(2026, 1, 6)),
        Transaction(id: 'j4', type: TransactionType.expense, category: TransactionCategory.supermarket, amount: 1850, title: 'Магнит', date: DateTime(2026, 1, 7)),
        Transaction(id: 'j5', type: TransactionType.expense, category: TransactionCategory.transport, amount: 300, title: 'Метро', date: DateTime(2026, 1, 7)),
        Transaction(id: 'j6', type: TransactionType.expense, category: TransactionCategory.cafe, amount: 620, title: 'Кофе и сэндвич', subtitle: 'Skuratov Coffee', date: DateTime(2026, 1, 8)),
        Transaction(id: 'j7', type: TransactionType.expense, category: TransactionCategory.education, amount: 990, title: 'Книга по Python', date: DateTime(2026, 1, 9)),
        Transaction(id: 'j8', type: TransactionType.expense, category: TransactionCategory.supermarket, amount: 2200, title: 'Перекрёсток', date: DateTime(2026, 1, 10)),
        Transaction(id: 'j9', type: TransactionType.expense, category: TransactionCategory.delivery, amount: 680, title: 'Яндекс Еда', date: DateTime(2026, 1, 11)),
        Transaction(id: 'j10', type: TransactionType.expense, category: TransactionCategory.subscriptions, amount: 299, title: 'Spotify Premium', date: DateTime(2026, 1, 12)),
        Transaction(id: 'j11', type: TransactionType.expense, category: TransactionCategory.subscriptions, amount: 399, title: 'Яндекс Плюс', date: DateTime(2026, 1, 12)),
        Transaction(id: 'j12', type: TransactionType.expense, category: TransactionCategory.health, amount: 450, title: 'Аптека — витамины', date: DateTime(2026, 1, 13)),
        Transaction(id: 'j13', type: TransactionType.income, category: TransactionCategory.freelance, amount: 6000, title: 'Фриланс — сайт', subtitle: 'Кик ВКонтакте', date: DateTime(2026, 1, 14)),
        Transaction(id: 'j14', type: TransactionType.expense, category: TransactionCategory.transport, amount: 540, title: 'Такси домой', subtitle: 'Яндекс Go', date: DateTime(2026, 1, 15)),
        Transaction(id: 'j15', type: TransactionType.expense, category: TransactionCategory.food, amount: 380, title: 'Столовая ВШЭ', date: DateTime(2026, 1, 15)),
        Transaction(id: 'j16', type: TransactionType.expense, category: TransactionCategory.shopping, amount: 1800, title: 'Зимние перчатки', subtitle: 'Спортмастер', date: DateTime(2026, 1, 16)),
        Transaction(id: 'j17', type: TransactionType.expense, category: TransactionCategory.entertainment, amount: 700, title: 'Боулинг', date: DateTime(2026, 1, 17)),
        Transaction(id: 'j18', type: TransactionType.expense, category: TransactionCategory.supermarket, amount: 1650, title: 'Пятёрочка', date: DateTime(2026, 1, 18)),
        Transaction(id: 'j19', type: TransactionType.expense, category: TransactionCategory.cafe, amount: 1450, title: 'Ужин с друзьями', subtitle: 'Столовая №1', date: DateTime(2026, 1, 20)),
        Transaction(id: 'j20', type: TransactionType.income, category: TransactionCategory.salary, amount: 4500, title: 'Подработка бариста', date: DateTime(2026, 1, 22)),
        Transaction(id: 'j21', type: TransactionType.expense, category: TransactionCategory.sport, amount: 2000, title: 'Абонемент в зал', subtitle: 'World Class', date: DateTime(2026, 1, 23)),
        Transaction(id: 'j22', type: TransactionType.expense, category: TransactionCategory.delivery, amount: 520, title: 'СберМаркет', date: DateTime(2026, 1, 24)),
        Transaction(id: 'j23', type: TransactionType.expense, category: TransactionCategory.other, amount: 200, title: 'Распечатка', date: DateTime(2026, 1, 25)),
        Transaction(id: 'j24', type: TransactionType.expense, category: TransactionCategory.supermarket, amount: 2100, title: 'ВкусВилл', date: DateTime(2026, 1, 27)),
        Transaction(id: 'j25', type: TransactionType.expense, category: TransactionCategory.transport, amount: 300, title: 'Метро', date: DateTime(2026, 1, 28)),
        Transaction(id: 'j26', type: TransactionType.expense, category: TransactionCategory.food, amount: 420, title: 'Столовая ВШЭ', date: DateTime(2026, 1, 29)),
        Transaction(id: 'j27', type: TransactionType.income, category: TransactionCategory.cashback, amount: 380, title: 'Кэшбэк Т-Банк', date: DateTime(2026, 1, 31)),

        // ── ФЕВРАЛЬ 2026 ─────────────────────────────────────────────────────
        Transaction(id: 'f1', type: TransactionType.income, category: TransactionCategory.scholarship, amount: 8500, title: 'Стипендия', date: DateTime(2026, 2, 3)),
        Transaction(id: 'f2', type: TransactionType.income, category: TransactionCategory.transfer, amount: 15000, title: 'Помощь от родителей', date: DateTime(2026, 2, 3)),
        Transaction(id: 'f3', type: TransactionType.expense, category: TransactionCategory.housing, amount: 12000, title: 'Аренда комнаты', date: DateTime(2026, 2, 4)),
        Transaction(id: 'f4', type: TransactionType.expense, category: TransactionCategory.supermarket, amount: 1950, title: 'Перекрёсток', date: DateTime(2026, 2, 5)),
        Transaction(id: 'f5', type: TransactionType.expense, category: TransactionCategory.cafe, amount: 740, title: 'Завтрак', subtitle: 'Шоколадница', date: DateTime(2026, 2, 6)),
        Transaction(id: 'f6', type: TransactionType.expense, category: TransactionCategory.transport, amount: 300, title: 'Метро', date: DateTime(2026, 2, 7)),
        Transaction(id: 'f7', type: TransactionType.expense, category: TransactionCategory.subscriptions, amount: 299, title: 'Spotify Premium', date: DateTime(2026, 2, 8)),
        Transaction(id: 'f8', type: TransactionType.expense, category: TransactionCategory.health, amount: 1200, title: 'Приём врача', subtitle: 'Медси', date: DateTime(2026, 2, 9)),
        Transaction(id: 'f9', type: TransactionType.expense, category: TransactionCategory.delivery, amount: 780, title: 'Delivery Club', date: DateTime(2026, 2, 10)),
        Transaction(id: 'f10', type: TransactionType.expense, category: TransactionCategory.supermarket, amount: 2400, title: 'Магнит', date: DateTime(2026, 2, 11)),
        Transaction(id: 'f11', type: TransactionType.income, category: TransactionCategory.freelance, amount: 7500, title: 'Фриланс — мобильное приложение', date: DateTime(2026, 2, 12)),
        Transaction(id: 'f12', type: TransactionType.expense, category: TransactionCategory.shopping, amount: 3500, title: 'Джинсы', subtitle: 'Zara', date: DateTime(2026, 2, 13)),
        Transaction(id: 'f13', type: TransactionType.expense, category: TransactionCategory.entertainment, amount: 650, title: 'Кино', subtitle: 'IMAX', date: DateTime(2026, 2, 14)),
        Transaction(id: 'f14', type: TransactionType.income, category: TransactionCategory.gift, amount: 5000, title: 'Подарок на ДР', date: DateTime(2026, 2, 14)),
        Transaction(id: 'f15', type: TransactionType.expense, category: TransactionCategory.cafe, amount: 1800, title: 'Ужин в ресторане', subtitle: 'На День Валентина', date: DateTime(2026, 2, 14)),
        Transaction(id: 'f16', type: TransactionType.expense, category: TransactionCategory.food, amount: 400, title: 'Столовая ВШЭ', date: DateTime(2026, 2, 17)),
        Transaction(id: 'f17', type: TransactionType.expense, category: TransactionCategory.sport, amount: 2000, title: 'Абонемент в зал', date: DateTime(2026, 2, 18)),
        Transaction(id: 'f18', type: TransactionType.expense, category: TransactionCategory.supermarket, amount: 1780, title: 'ВкусВилл', date: DateTime(2026, 2, 19)),
        Transaction(id: 'f19', type: TransactionType.expense, category: TransactionCategory.transport, amount: 480, title: 'Такси', subtitle: 'Яндекс Go', date: DateTime(2026, 2, 20)),
        Transaction(id: 'f20', type: TransactionType.income, category: TransactionCategory.salary, amount: 4500, title: 'Подработка бариста', date: DateTime(2026, 2, 22)),
        Transaction(id: 'f21', type: TransactionType.expense, category: TransactionCategory.education, amount: 1500, title: 'Курс на Stepik', date: DateTime(2026, 2, 23)),
        Transaction(id: 'f22', type: TransactionType.expense, category: TransactionCategory.beauty, amount: 900, title: 'Стрижка', subtitle: 'Barber Shop', date: DateTime(2026, 2, 24)),
        Transaction(id: 'f23', type: TransactionType.expense, category: TransactionCategory.delivery, amount: 640, title: 'Яндекс Еда', date: DateTime(2026, 2, 25)),
        Transaction(id: 'f24', type: TransactionType.expense, category: TransactionCategory.subscriptions, amount: 399, title: 'Яндекс Плюс', date: DateTime(2026, 2, 26)),
        Transaction(id: 'f25', type: TransactionType.expense, category: TransactionCategory.other, amount: 350, title: 'Канцтовары', date: DateTime(2026, 2, 27)),
        Transaction(id: 'f26', type: TransactionType.income, category: TransactionCategory.cashback, amount: 420, title: 'Кэшбэк Т-Банк', date: DateTime(2026, 2, 28)),

        // ── МАРТ 2026 ────────────────────────────────────────────────────────
        Transaction(id: 'm1', type: TransactionType.income, category: TransactionCategory.scholarship, amount: 8500, title: 'Стипендия', date: DateTime(2026, 3, 1)),
        Transaction(id: 'm2', type: TransactionType.income, category: TransactionCategory.transfer, amount: 15000, title: 'Помощь от родителей', date: DateTime(2026, 3, 1)),
        Transaction(id: 'm3', type: TransactionType.expense, category: TransactionCategory.housing, amount: 12000, title: 'Аренда комнаты', date: DateTime(2026, 3, 2)),
        Transaction(id: 'm4', type: TransactionType.expense, category: TransactionCategory.supermarket, amount: 1640, title: 'Пятёрочка', date: DateTime(2026, 3, 3)),
        Transaction(id: 'm5', type: TransactionType.expense, category: TransactionCategory.transport, amount: 300, title: 'Метро', date: DateTime(2026, 3, 3)),
        Transaction(id: 'm6', type: TransactionType.expense, category: TransactionCategory.cafe, amount: 580, title: 'Кофе с коллегами', subtitle: 'Cofix', date: DateTime(2026, 3, 4)),
        Transaction(id: 'm7', type: TransactionType.expense, category: TransactionCategory.entertainment, amount: 650, title: 'Кино', subtitle: 'Синема Парк', date: DateTime(2026, 3, 6)),
        Transaction(id: 'm8', type: TransactionType.expense, category: TransactionCategory.supermarket, amount: 2050, title: 'Магнит', date: DateTime(2026, 3, 7)),
        Transaction(id: 'm9', type: TransactionType.expense, category: TransactionCategory.shopping, amount: 2400, title: 'Новая толстовка', subtitle: 'H&M', date: DateTime(2026, 3, 8)),
        Transaction(id: 'm10', type: TransactionType.income, category: TransactionCategory.freelance, amount: 5000, title: 'Фриланс — вёрстка', subtitle: 'Заказ с FL.ru', date: DateTime(2026, 3, 10)),
        Transaction(id: 'm11', type: TransactionType.expense, category: TransactionCategory.education, amount: 1200, title: 'Учебник по алгоритмам', subtitle: 'Кормен и др.', date: DateTime(2026, 3, 11)),
        Transaction(id: 'm12', type: TransactionType.expense, category: TransactionCategory.delivery, amount: 520, title: 'Яндекс Еда', date: DateTime(2026, 3, 12)),
        Transaction(id: 'm13', type: TransactionType.expense, category: TransactionCategory.health, amount: 800, title: 'Аптека', subtitle: 'Горздрав', date: DateTime(2026, 3, 13)),
        Transaction(id: 'm14', type: TransactionType.expense, category: TransactionCategory.transport, amount: 600, title: 'Такси', subtitle: 'Яндекс Go', date: DateTime(2026, 3, 14)),
        Transaction(id: 'm15', type: TransactionType.expense, category: TransactionCategory.food, amount: 430, title: 'Столовая ВШЭ', date: DateTime(2026, 3, 15)),
        Transaction(id: 'm16', type: TransactionType.expense, category: TransactionCategory.subscriptions, amount: 299, title: 'Spotify Premium', date: DateTime(2026, 3, 16)),
        Transaction(id: 'm17', type: TransactionType.expense, category: TransactionCategory.cafe, amount: 1100, title: 'Шаурма + кофе', date: DateTime(2026, 3, 17)),
        Transaction(id: 'm18', type: TransactionType.expense, category: TransactionCategory.shopping, amount: 3200, title: 'Наушники', subtitle: 'AliExpress', date: DateTime(2026, 3, 17)),
        Transaction(id: 'm19', type: TransactionType.expense, category: TransactionCategory.other, amount: 150, title: 'Распечатка конспектов', date: DateTime(2026, 3, 18)),
        Transaction(id: 'm20', type: TransactionType.income, category: TransactionCategory.salary, amount: 4500, title: 'Подработка бариста', date: DateTime(2026, 3, 18)),
      ];

  static List<Goal> get goals => [
        Goal(
          id: 'g1',
          title: 'MacBook Air M3',
          emoji: '💻',
          targetAmount: 120000,
          currentAmount: 45000,
          targetDate: DateTime(2026, 12, 1),
        ),
        Goal(
          id: 'g2',
          title: 'Поездка в Питер',
          emoji: '✈️',
          targetAmount: 25000,
          currentAmount: 18500,
          targetDate: DateTime(2026, 5, 20),
        ),
        Goal(
          id: 'g3',
          title: 'PlayStation 5',
          emoji: '🎮',
          targetAmount: 65000,
          currentAmount: 12000,
          targetDate: DateTime(2026, 9, 1),
        ),
      ];

  static List<BudgetCategory> get budgetCategories => [
        BudgetCategory(category: TransactionCategory.supermarket, monthlyLimit: 6000, spent: 3690),
        BudgetCategory(category: TransactionCategory.cafe, monthlyLimit: 3000, spent: 1680),
        BudgetCategory(category: TransactionCategory.delivery, monthlyLimit: 2000, spent: 520),
        BudgetCategory(category: TransactionCategory.food, monthlyLimit: 3000, spent: 430),
        BudgetCategory(category: TransactionCategory.housing, monthlyLimit: 12000, spent: 12000),
        BudgetCategory(category: TransactionCategory.transport, monthlyLimit: 2000, spent: 900),
        BudgetCategory(category: TransactionCategory.entertainment, monthlyLimit: 2000, spent: 650),
        BudgetCategory(category: TransactionCategory.shopping, monthlyLimit: 5000, spent: 5600),
        BudgetCategory(category: TransactionCategory.education, monthlyLimit: 2000, spent: 1200),
        BudgetCategory(category: TransactionCategory.health, monthlyLimit: 1500, spent: 800),
        BudgetCategory(category: TransactionCategory.subscriptions, monthlyLimit: 1000, spent: 299),
        BudgetCategory(category: TransactionCategory.sport, monthlyLimit: 2500, spent: 0),
        BudgetCategory(category: TransactionCategory.other, monthlyLimit: 500, spent: 150),
      ];

  // Данные для bar chart (6 последних месяцев)
  static List<Map<String, dynamic>> get monthlyHistory => [
        {'month': 'Окт', 'income': 23500.0, 'expense': 21200.0},
        {'month': 'Ноя', 'income': 24000.0, 'expense': 26800.0},
        {'month': 'Дек', 'income': 29000.0, 'expense': 31500.0},
        {'month': 'Янв', 'income': 33380.0, 'expense': 27507.0},
        {'month': 'Фев', 'income': 40920.0, 'expense': 31886.0},
        {'month': 'Мар', 'income': 33000.0, 'expense': 26099.0},
      ];
}
