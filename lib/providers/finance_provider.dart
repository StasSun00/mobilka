import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  ThemeMode _themeMode = ThemeMode.system;
  String _selectedCurrency = 'RUB';
  Map<String, double> _rates = {};
  bool _initialized = false;
  bool _isReminderEnabled = false;
  bool _isReminderLimitEnabled = false;
  bool _isReminderSubscription = false;

  bool get initialized => _initialized;

  FinanceProvider() {
    _transactions = List.from(MockData.transactions);
    _goals = List.from(MockData.goals);
    _budgetCategories = List.from(MockData.budgetCategories);
    _userProfile = MockData.userProfile;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    
    _selectedCurrency = prefs.getString('selected_currency') ?? 'RUB';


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
  ThemeMode get themeMode => _themeMode;
  bool get isReminderEnabled => _isReminderEnabled;
  bool get isReminderLimitEnabled => _isReminderLimitEnabled;
  bool get isReminderSubscription => _isReminderSubscription;
  String get selectedCurrency => _selectedCurrency;
  String get currencySymbol {
  switch (_selectedCurrency) {
    case 'RUB': return '₽';
    case 'KZT': return '₸';
    case 'USD': return '\$';
    case 'EUR': return '€';
    case 'BYN': return 'Br';
    case 'CNY': return '¥';
    default: return '₽';
  }
}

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
      tips.add('Прогноз: при текущем темпе вы превысите бюджет на ${(convert(-forecastRemainingAtEndOfMonth).toStringAsFixed(2))} ${currencySymbol}.');
    } else {
      tips.add('Прогноз: к концу месяца останется ~${convert(forecastRemainingAtEndOfMonth).toStringAsFixed(2)} ${currencySymbol}. Отличный темп!');
    }

    final overBudgetCats = _budgetCategories.where((c) => c.isOverBudget).toList();
    for (final cat in overBudgetCats) {
      tips.add('Превышен лимит "${cat.title}" на ${convert(cat.spent - cat.monthlyLimit).toStringAsFixed(2)} ${currencySymbol}.');
    }

    final macbookGoal = _goals.firstWhere((g) => g.id == 'g1', orElse: () => _goals.first);
    final tripGoal = _goals.firstWhere((g) => g.id == 'g2', orElse: () => _goals.first);

    tips.add(
        '"${tripGoal.title}": цель выполнена на ${(tripGoal.progressPercent * 100).round()}%. '
        'Ещё ${convert(tripGoal.remaining).toStringAsFixed(2)} ${currencySymbol}!');

    tips.add(
        'Для "${macbookGoal.title}" откладывайте ~${convert(macbookGoal.recommendedMonthlySaving).toStringAsFixed(2)} ${currencySymbol}/мес.');

    tips.add(
        'Средний расход в день: ${convert(dailyAverageExpense).toStringAsFixed(2)} ${currencySymbol}. '
        'Правило 50/30/20: 50% на нужды, 30% желания, 20% накопления.');

    return tips;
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

  void setCurrency(String code) async {
  _selectedCurrency = code;
  notifyListeners();

  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('selected_currency', code);
}

double convert(double amount){
  
  switch (_selectedCurrency) {
    case 'RUB': return amount;
    case 'KZT': return amount*5.760000;
    case 'USD': return amount*0.012030;
    case 'EUR': return amount*0.010563;
    case 'BYN': return amount*0.036458;
    case 'CNY': return amount*0.082539;
    default: return amount;
  }
}

double convertToBase(double amount){
  switch (_selectedCurrency) {
    case 'RUB': return amount;
    case 'KZT': return amount / 5.760000;
    case 'USD': return amount / 0.012030;
    case 'EUR': return amount / 0.010563;
    case 'BYN': return amount / 0.036458;
    case 'CNY': return amount / 0.082539;
    default: return amount;
  }
}

  void toggleReminder(bool value){
    _isReminderEnabled = value;
    notifyListeners();
  }

  void toggleReminderLimit(bool value){
    _isReminderLimitEnabled = value;
    notifyListeners();
  }

  void toggleReminderSubscription(bool value){
    _isReminderSubscription = value;
    notifyListeners();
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

  void setThemeMode(ThemeMode mode) {
  _themeMode = mode;
  notifyListeners(); // Это заставит всё приложение перерисоваться в новых цветах
}
}
