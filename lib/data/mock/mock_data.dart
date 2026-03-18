import '../models/transaction.dart';
import '../models/goal.dart';
import '../models/budget_category.dart';
import '../models/user_profile.dart';

class MockData {
  static UserProfile get userProfile => UserProfile(
        name: 'Алексей Смирнов',
        avatarInitials: 'АС',
        university: 'НИУ ВШЭ',
        faculty: 'Компьютерные науки',
        yearOfStudy: 2,
        monthlyBudget: 30000,
      );

  static List<Transaction> get transactions => [
        Transaction(
          id: '1',
          type: TransactionType.income,
          category: TransactionCategory.scholarship,
          amount: 8500,
          title: 'Стипендия',
          subtitle: 'НИУ ВШЭ',
          date: DateTime(2026, 3, 1),
        ),
        Transaction(
          id: '2',
          type: TransactionType.income,
          category: TransactionCategory.transfer,
          amount: 15000,
          title: 'Помощь от родителей',
          date: DateTime(2026, 3, 1),
        ),
        Transaction(
          id: '3',
          type: TransactionType.expense,
          category: TransactionCategory.housing,
          amount: 12000,
          title: 'Аренда комнаты',
          subtitle: 'Март 2026',
          date: DateTime(2026, 3, 2),
        ),
        Transaction(
          id: '4',
          type: TransactionType.expense,
          category: TransactionCategory.food,
          amount: 450,
          title: 'Столовая ВШЭ',
          date: DateTime(2026, 3, 3),
        ),
        Transaction(
          id: '5',
          type: TransactionType.expense,
          category: TransactionCategory.transport,
          amount: 300,
          title: 'Метро',
          subtitle: 'Пополнение карты',
          date: DateTime(2026, 3, 4),
        ),
        Transaction(
          id: '6',
          type: TransactionType.expense,
          category: TransactionCategory.food,
          amount: 680,
          title: 'Пятёрочка',
          date: DateTime(2026, 3, 5),
        ),
        Transaction(
          id: '7',
          type: TransactionType.expense,
          category: TransactionCategory.entertainment,
          amount: 650,
          title: 'Кино',
          subtitle: 'Синема Парк',
          date: DateTime(2026, 3, 6),
        ),
        Transaction(
          id: '8',
          type: TransactionType.expense,
          category: TransactionCategory.food,
          amount: 890,
          title: 'Кафе с друзьями',
          date: DateTime(2026, 3, 7),
        ),
        Transaction(
          id: '9',
          type: TransactionType.expense,
          category: TransactionCategory.shopping,
          amount: 2400,
          title: 'Новая толстовка',
          subtitle: 'H&M',
          date: DateTime(2026, 3, 8),
        ),
        Transaction(
          id: '10',
          type: TransactionType.income,
          category: TransactionCategory.freelance,
          amount: 5000,
          title: 'Фриланс — вёрстка',
          subtitle: 'Заказ с FL.ru',
          date: DateTime(2026, 3, 10),
        ),
        Transaction(
          id: '11',
          type: TransactionType.expense,
          category: TransactionCategory.education,
          amount: 1200,
          title: 'Учебник по алгоритмам',
          subtitle: 'Кормен и др.',
          date: DateTime(2026, 3, 11),
        ),
        Transaction(
          id: '12',
          type: TransactionType.expense,
          category: TransactionCategory.food,
          amount: 520,
          title: 'Яндекс Еда',
          date: DateTime(2026, 3, 12),
        ),
        Transaction(
          id: '13',
          type: TransactionType.expense,
          category: TransactionCategory.health,
          amount: 800,
          title: 'Аптека',
          subtitle: 'Горздрав',
          date: DateTime(2026, 3, 13),
        ),
        Transaction(
          id: '14',
          type: TransactionType.expense,
          category: TransactionCategory.transport,
          amount: 600,
          title: 'Такси',
          subtitle: 'Яндекс Go',
          date: DateTime(2026, 3, 14),
        ),
        Transaction(
          id: '15',
          type: TransactionType.expense,
          category: TransactionCategory.food,
          amount: 430,
          title: 'Столовая ВШЭ',
          date: DateTime(2026, 3, 15),
        ),
        Transaction(
          id: '16',
          type: TransactionType.expense,
          category: TransactionCategory.entertainment,
          amount: 299,
          title: 'Spotify Premium',
          date: DateTime(2026, 3, 16),
        ),
        Transaction(
          id: '17',
          type: TransactionType.expense,
          category: TransactionCategory.food,
          amount: 1100,
          title: 'Шаурма + кофе',
          date: DateTime(2026, 3, 17),
        ),
        Transaction(
          id: '18',
          type: TransactionType.expense,
          category: TransactionCategory.shopping,
          amount: 3200,
          title: 'Наушники',
          subtitle: 'AliExpress',
          date: DateTime(2026, 3, 17),
        ),
        Transaction(
          id: '19',
          type: TransactionType.expense,
          category: TransactionCategory.other,
          amount: 150,
          title: 'Распечатка конспектов',
          date: DateTime(2026, 3, 18),
        ),
        Transaction(
          id: '20',
          type: TransactionType.income,
          category: TransactionCategory.salary,
          amount: 4500,
          title: 'Подработка бариста',
          date: DateTime(2026, 3, 18),
        ),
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
        BudgetCategory(
          category: TransactionCategory.food,
          monthlyLimit: 8000,
          spent: 4070,
        ),
        BudgetCategory(
          category: TransactionCategory.housing,
          monthlyLimit: 12000,
          spent: 12000,
        ),
        BudgetCategory(
          category: TransactionCategory.transport,
          monthlyLimit: 2000,
          spent: 900,
        ),
        BudgetCategory(
          category: TransactionCategory.entertainment,
          monthlyLimit: 3000,
          spent: 949,
        ),
        BudgetCategory(
          category: TransactionCategory.shopping,
          monthlyLimit: 4000,
          spent: 5600,
        ),
        BudgetCategory(
          category: TransactionCategory.education,
          monthlyLimit: 2000,
          spent: 1200,
        ),
        BudgetCategory(
          category: TransactionCategory.health,
          monthlyLimit: 1500,
          spent: 800,
        ),
        BudgetCategory(
          category: TransactionCategory.other,
          monthlyLimit: 500,
          spent: 150,
        ),
      ];

  // Данные для bar chart (6 последних месяцев)
  static List<Map<String, dynamic>> get monthlyHistory => [
        {'month': 'Окт', 'income': 23500.0, 'expense': 21200.0},
        {'month': 'Ноя', 'income': 24000.0, 'expense': 26800.0},
        {'month': 'Дек', 'income': 29000.0, 'expense': 31500.0},
        {'month': 'Янв', 'income': 23500.0, 'expense': 20100.0},
        {'month': 'Фев', 'income': 27000.0, 'expense': 24600.0},
        {'month': 'Мар', 'income': 33000.0, 'expense': 25669.0},
      ];
}
