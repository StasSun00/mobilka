import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/transaction.dart';
import '../data/models/goal.dart';
import '../data/models/budget_category.dart';
import '../data/models/user_profile.dart';
import '../data/models/financial_tip.dart';
import '../data/mock/mock_data.dart';

class FinanceProvider extends ChangeNotifier {
  late List<Transaction> _transactions;
  late List<Goal> _goals;
  late List<BudgetCategory> _budgetCategories;
  late UserProfile _userProfile;
  bool _initialized = false;

  bool get initialized => _initialized;

  FinanceProvider() {
    _transactions = List.from(MockData.transactions);
    _goals = List.from(MockData.goals);
    _budgetCategories = List.from(MockData.budgetCategories);
    _userProfile = MockData.userProfile;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    final txJson = prefs.getString('transactions');
    if (txJson != null) {
      final list = jsonDecode(txJson) as List;
      _transactions = list.map((e) => Transaction.fromJson(e as Map<String, dynamic>)).toList();
    }

    final goalsJson = prefs.getString('goals');
    if (goalsJson != null) {
      final list = jsonDecode(goalsJson) as List;
      _goals = list.map((e) => Goal.fromJson(e as Map<String, dynamic>)).toList();
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('transactions', jsonEncode(_transactions.map((t) => t.toJson()).toList()));
    await prefs.setString('goals', jsonEncode(_goals.map((g) => g.toJson()).toList()));
  }

  // --- Геттеры ---
  List<Transaction> get transactions => List.unmodifiable(_transactions);
  List<Goal> get goals => List.unmodifiable(_goals);
  List<BudgetCategory> get budgetCategories => List.unmodifiable(_budgetCategories);
  UserProfile get userProfile => _userProfile;

  double get monthlyBudget => _userProfile.monthlyBudget;

  List<Transaction> get currentMonthTransactions {
    final now = DateTime.now();
    return _transactions
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double get monthlyIncome {
    return currentMonthTransactions
        .where((t) => t.isIncome)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get monthlyExpense {
    return currentMonthTransactions
        .where((t) => t.isExpense)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get totalBalance {
    return _transactions.fold(0, (sum, t) => sum + t.signedAmount);
  }

  double get budgetRemaining => monthlyBudget - monthlyExpense;
  double get budgetUsedPercent => (monthlyExpense / monthlyBudget).clamp(0.0, 1.0);

  double get forecastRemainingAtEndOfMonth {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysPassed = max(1, now.day);
    final daysLeft = daysInMonth - daysPassed;
    final dailyAvgSpend = monthlyExpense / daysPassed;
    return budgetRemaining - (dailyAvgSpend * daysLeft);
  }

  double get dailyAverageExpense {
    final daysPassed = max(1, DateTime.now().day);
    return monthlyExpense / daysPassed;
  }

  List<Transaction> get recentTransactions {
    final sorted = List.of(_transactions)..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  Map<TransactionCategory, double> get expenseByCategory {
    final map = <TransactionCategory, double>{};
    for (final t in currentMonthTransactions.where((t) => t.isExpense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  double get totalGoalsSaved =>
      _goals.fold(0, (sum, g) => sum + g.currentAmount);

  List<Map<String, dynamic>> get monthlyHistory => MockData.monthlyHistory;

  double get weeklyExpense {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    return _transactions
        .where((t) => t.isExpense && t.date.isAfter(weekAgo))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  final Set<String> _readWarningTitles = {};

  void markWarningRead(String title) {
    if (_readWarningTitles.add(title)) notifyListeners();
  }

  int get warningTipsCount => recommendations
      .where((t) => t.category == TipCategory.warning && !_readWarningTitles.contains(t.title))
      .length;

  List<FinancialTip> get recommendations {
    final warnings = <FinancialTip>[];
    final others = <FinancialTip>[];

    if (budgetUsedPercent > 0.9) {
      warnings.add(FinancialTip(
        icon: '⚠️',
        title: 'Бюджет на исходе',
        detail: 'Вы потратили ${(budgetUsedPercent * 100).round()}% месячного бюджета. '
            'Осталось всего ${budgetRemaining.round()} ₽ — будьте осторожны с расходами до конца месяца.',
        category: TipCategory.warning,
        actionLabel: 'Изменить лимиты',
        actionRoute: 'profile',
      ));
    } else if (budgetUsedPercent > 0.7) {
      others.add(FinancialTip(
        icon: '📊',
        title: 'Бюджет под контролем',
        detail: 'Потрачено ${(budgetUsedPercent * 100).round()}% месячного бюджета. '
            'Осталось ${budgetRemaining.round()} ₽ — планируйте расходы до конца месяца.',
        category: TipCategory.info,
      ));
    }

    if (forecastRemainingAtEndOfMonth < 0) {
      warnings.add(FinancialTip(
        icon: '🔴',
        title: 'Прогноз: превышение бюджета',
        detail: 'При текущем темпе трат вы превысите бюджет на ${(-forecastRemainingAtEndOfMonth).round()} ₽. '
            'Средний расход в день: ${dailyAverageExpense.round()} ₽. Постарайтесь сократить необязательные траты.',
        category: TipCategory.warning,
        actionLabel: 'Посмотреть аналитику',
        actionRoute: 'analytics',
      ));
    } else {
      others.add(FinancialTip(
        icon: '✅',
        title: 'Прогноз: всё идёт хорошо',
        detail: 'К концу месяца останется ~${forecastRemainingAtEndOfMonth.round()} ₽. '
            'Средний расход в день: ${dailyAverageExpense.round()} ₽. Отличный темп — продолжайте в том же духе!',
        category: TipCategory.success,
      ));
    }

    final overBudgetCats = _budgetCategories.where((c) => c.isOverBudget).toList();
    for (final cat in overBudgetCats) {
      warnings.add(FinancialTip(
        icon: '🔴',
        title: 'Превышен лимит: ${cat.title}',
        detail: 'Вы превысили лимит категории "${cat.title}" на ${(cat.spent - cat.monthlyLimit).round()} ₽ '
            '(потрачено ${cat.spent.round()} ₽ из ${cat.monthlyLimit.round()} ₽). '
            'Рекомендуем пересмотреть лимит или сократить траты в этой категории.',
        category: TipCategory.warning,
        actionLabel: 'Изменить лимит',
        actionRoute: 'profile',
      ));
    }

    if (_goals.isNotEmpty) {
      final tripGoal = _goals.firstWhere((g) => g.id == 'g2', orElse: () => _goals.first);
      others.add(FinancialTip(
        icon: '🎯',
        title: '${tripGoal.title}: ${(tripGoal.progressPercent * 100).round()}%',
        detail: 'До цели осталось ${tripGoal.remaining.round()} ₽. '
            'Рекомендуемый ежемесячный взнос: ~${tripGoal.recommendedMonthlySaving.round()} ₽/мес. '
            'Срок: до ${tripGoal.targetDate.month}.${tripGoal.targetDate.year}.',
        category: TipCategory.goal,
        actionLabel: 'Пополнить цель',
        actionRoute: 'goals',
      ));

      final macbookGoal = _goals.firstWhere((g) => g.id == 'g1', orElse: () => _goals.first);
      others.add(FinancialTip(
        icon: '💰',
        title: '${macbookGoal.title}: ${(macbookGoal.progressPercent * 100).round()}%',
        detail: 'Откладывайте ~${macbookGoal.recommendedMonthlySaving.round()} ₽/мес. '
            'Накоплено: ${macbookGoal.currentAmount.round()} ₽ из ${macbookGoal.targetAmount.round()} ₽.',
        category: TipCategory.goal,
        actionLabel: 'Пополнить цель',
        actionRoute: 'goals',
      ));
    }

    // Еженедельный итог — по воскресеньям (или всегда если есть данные за неделю)
    if (DateTime.now().weekday == DateTime.sunday || weeklyExpense > 0) {
      others.add(FinancialTip(
        icon: '📅',
        title: 'Итог недели: ${NumberFormat('#,##0', 'ru_RU').format(weeklyExpense)} ₽',
        detail: 'За последние 7 дней вы потратили ${NumberFormat('#,##0', 'ru_RU').format(weeklyExpense)} ₽. '
            'Это ${dailyAverageExpense > 0 ? (weeklyExpense / (dailyAverageExpense * 7) * 100).round() : 100}% '
            'от прогнозируемого недельного расхода.',
        category: TipCategory.info,
        actionLabel: 'Все транзакции',
        actionRoute: 'transactions',
      ));
    }

    others.add(FinancialTip(
      icon: '💡',
      title: 'Правило 50/30/20',
      detail: 'Средний расход в день: ${dailyAverageExpense.round()} ₽. '
          'Правило: 50% дохода — нужды (жильё, еда, транспорт), '
          '30% — желания (развлечения, кафе), 20% — накопления и цели.',
      category: TipCategory.info,
    ));

    return [...warnings, ...others];
  }

  int get financialScore {
    final breakdown = financialScoreBreakdown;
    return (breakdown['budget']! + breakdown['goals']! + breakdown['activity']!).clamp(0, 100);
  }

  Map<String, int> get financialScoreBreakdown {
    final budgetScore = ((1.0 - budgetUsedPercent.clamp(0.0, 1.0)) * 40).round().clamp(0, 40);
    final goalScore = _goals.isEmpty
        ? 0
        : (_goals.fold(0.0, (s, g) => s + g.progressPercent) / _goals.length * 35).round().clamp(0, 35);
    final activityScore = ((_transactions.length / 50.0).clamp(0.0, 1.0) * 25).round().clamp(0, 25);
    return {'budget': budgetScore, 'goals': goalScore, 'activity': activityScore};
  }

  List<Map<String, dynamic>> get achievements {
    final history = MockData.monthlyHistory;
    int streak = 0;
    for (int i = history.length - 1; i >= 0; i--) {
      final inc = history[i]['income'] as double;
      final exp = history[i]['expense'] as double;
      if (exp <= inc) {
        streak++;
      } else {
        break;
      }
    }
    final budgetStreak = streak >= 2;
    final firstGoalDone = _goals.any((g) => g.isCompleted);
    final manyTransactions = _transactions.length >= 50;
    final bigSavings = totalGoalsSaved > 50000;

    return [
      {
        'title': 'Бюджет под контролем',
        'description': 'Не превысил бюджет 2 месяца подряд',
        'icon': '🏆',
        'unlocked': budgetStreak,
      },
      {
        'title': 'Первая победа',
        'description': 'Первая цель выполнена',
        'icon': '🎯',
        'unlocked': firstGoalDone,
      },
      {
        'title': 'Активный пользователь',
        'description': '50+ операций записано',
        'icon': '📊',
        'unlocked': manyTransactions,
      },
      {
        'title': 'Серьёзные накопления',
        'description': 'Накоплено более 50 000 ₽',
        'icon': '💰',
        'unlocked': bigSavings,
      },
    ];
  }

  // --- Мутации ---
  void addTransaction(Transaction transaction) {
    _transactions.insert(0, transaction);
    if (transaction.isExpense) {
      final catIndex = _budgetCategories
          .indexWhere((c) => c.category == transaction.category);
      if (catIndex != -1) {
        _budgetCategories[catIndex].spent += transaction.amount;
      }
    }
    notifyListeners();
    _persist();
  }

  /// Возвращает null при успехе, или строку с ошибкой
  String? contributeToGoal(String goalId, double amount) {
    if (amount > totalBalance) {
      return 'Недостаточно средств на балансе';
    }
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      _goals[index].currentAmount =
          min(_goals[index].targetAmount, _goals[index].currentAmount + amount);
      if (_goals[index].isCompleted) {
        _goals[index].status = GoalStatus.completed;
      }
      notifyListeners();
      _persist();
    }
    return null;
  }

  void addGoal(Goal goal) {
    _goals.add(goal);
    notifyListeners();
    _persist();
  }

  void deleteGoal(String goalId) {
    _goals.removeWhere((g) => g.id == goalId);
    notifyListeners();
    _persist();
  }

  void updateMonthlyBudget(double amount) {
    _userProfile.monthlyBudget = amount;
    notifyListeners();
  }

  void updateUserProfile({
    String? name,
    String? avatarInitials,
    String? university,
    String? faculty,
    int? yearOfStudy,
  }) {
    if (name != null) _userProfile.name = name;
    if (avatarInitials != null) _userProfile.avatarInitials = avatarInitials;
    if (university != null) _userProfile.university = university;
    if (faculty != null) _userProfile.faculty = faculty;
    if (yearOfStudy != null) _userProfile.yearOfStudy = yearOfStudy;
    notifyListeners();
  }

  String generateId() =>
      DateTime.now().millisecondsSinceEpoch.toString();
  
  void updateCategoryLimit(BudgetCategory category, double newLimit) {
    // 1. Находим индекс нужной категории в списке
    final index = _budgetCategories.indexOf(category);
    if (index != -1) {
      // 2. Создаем новую категорию с обновленным лимитом (если модель immutabe)
      // categories[index] = category.copyWith(limit: newLimit);

      // Или, если модель mutable, просто меняем лимит

    _budgetCategories[index] = BudgetCategory(
        category: category.category, // Копируем старое
        monthlyLimit: newLimit, // Устанавливаем новое
        spent: category.spent, // Копируем старое
      );
    

      // 3. Уведомляем слушателей (профиль перерисуется с новым лимитом)
      notifyListeners();
    }
  }
}
