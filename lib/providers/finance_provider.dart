import 'dart:math';
import 'package:flutter/foundation.dart';
import '../data/models/transaction.dart';
import '../data/models/goal.dart';
import '../data/models/budget_category.dart';
import '../data/models/user_profile.dart';
import '../data/mock/mock_data.dart';

class FinanceProvider extends ChangeNotifier {
  late List<Transaction> _transactions;
  late List<Goal> _goals;
  late List<BudgetCategory> _budgetCategories;
  late UserProfile _userProfile;

  FinanceProvider() {
    _transactions = List.from(MockData.transactions);
    _goals = List.from(MockData.goals);
    _budgetCategories = List.from(MockData.budgetCategories);
    _userProfile = MockData.userProfile;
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

  List<String> get recommendations {
    final tips = <String>[];

    if (budgetUsedPercent > 0.9) {
      tips.add('Вы потратили ${(budgetUsedPercent * 100).round()}% бюджета. Будьте осторожны с расходами!');
    } else if (budgetUsedPercent > 0.7) {
      tips.add('Потрачено ${(budgetUsedPercent * 100).round()}% месячного бюджета. Планируйте расходы до конца месяца.');
    }

    if (forecastRemainingAtEndOfMonth < 0) {
      tips.add('Прогноз: при текущем темпе вы превысите бюджет на ${(-forecastRemainingAtEndOfMonth).round()} ₽.');
    } else {
      tips.add('Прогноз: к концу месяца останется ~${forecastRemainingAtEndOfMonth.round()} ₽. Отличный темп!');
    }

    final overBudgetCats = _budgetCategories.where((c) => c.isOverBudget).toList();
    for (final cat in overBudgetCats) {
      tips.add('Превышен лимит "${cat.title}" на ${(cat.spent - cat.monthlyLimit).round()} ₽.');
    }

    final macbookGoal = _goals.firstWhere((g) => g.id == 'g1', orElse: () => _goals.first);
    final tripGoal = _goals.firstWhere((g) => g.id == 'g2', orElse: () => _goals.first);

    tips.add(
        '"${tripGoal.title}": цель выполнена на ${(tripGoal.progressPercent * 100).round()}%. '
        'Ещё ${tripGoal.remaining.round()} ₽!');

    tips.add(
        'Для "${macbookGoal.title}" откладывайте ~${macbookGoal.recommendedMonthlySaving.round()} ₽/мес.');

    tips.add(
        'Средний расход в день: ${dailyAverageExpense.round()} ₽. '
        'Правило 50/30/20: 50% на нужды, 30% желания, 20% накопления.');

    return tips;
  }

  // --- Мутации ---
  void addTransaction(Transaction transaction) {
    _transactions.insert(0, transaction);
    // Обновить бюджетную категорию если это расход
    if (transaction.isExpense) {
      final catIndex = _budgetCategories
          .indexWhere((c) => c.category == transaction.category);
      if (catIndex != -1) {
        _budgetCategories[catIndex].spent += transaction.amount;
      }
    }
    notifyListeners();
  }

  void contributeToGoal(String goalId, double amount) {
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      _goals[index].currentAmount =
          min(_goals[index].targetAmount, _goals[index].currentAmount + amount);
      if (_goals[index].isCompleted) {
        _goals[index].status = GoalStatus.completed;
      }
      notifyListeners();
    }
  }

  void addGoal(Goal goal) {
    _goals.add(goal);
    notifyListeners();
  }

  void updateMonthlyBudget(double amount) {
    _userProfile.monthlyBudget = amount;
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
