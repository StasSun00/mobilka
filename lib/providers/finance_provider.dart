import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/transaction.dart';
import '../data/models/goal.dart';
import '../data/models/budget_category.dart';
import '../data/models/user_profile.dart';
import '../data/models/financial_tip.dart';
import '../data/mock/mock_data.dart';
import '../data/service/notification_service.dart';

class FinanceProvider extends ChangeNotifier {
  late List<Transaction> _transactions;
  late List<Goal> _goals;
  late List<BudgetCategory> _budgetCategories;
  late UserProfile _userProfile;
  ThemeMode _themeMode = ThemeMode.light;
  String _selectedCurrency = 'RUB';
  Locale _locale = const Locale('ru');
  bool _initialized = false;
  int _historyPeriod = 6;

  bool get initialized => _initialized;
  Locale get locale => _locale;
  bool get _isRu => _locale.languageCode == 'ru';

  bool _dailyReminder = true;
  bool _limitNotifications = true;
  bool _marketingEmail = false;
  bool _isEmailSending = false;

  FinanceProvider() {
    _transactions = List.from(MockData.transactions);
    _goals = List.from(MockData.goals);
    _budgetCategories = List.from(MockData.budgetCategories);
    _userProfile = MockData.userProfile;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    
    _selectedCurrency = prefs.getString('selected_currency') ?? 'RUB';
    _locale = Locale(prefs.getString('locale') ?? 'ru');
    
    _dailyReminder = prefs.getBool('daily_reminder') ?? true;
    _limitNotifications = prefs.getBool('limit_notifications') ?? true;
    _marketingEmail = prefs.getBool('marketing_email') ?? false;


    final savedTheme = prefs.getString('theme_mode');
    if (savedTheme != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (e) => e.name == savedTheme,
        orElse: () => ThemeMode.light,
      );
    }

    final profileJson = prefs.getString('user_profile');
    if (profileJson != null){
      _userProfile = UserProfile.fromJson(jsonDecode(profileJson));
    }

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
    await prefs.setString('user_profile', jsonEncode(_userProfile.toJson()));
    await prefs.setString('theme_mode', _themeMode.name);
  }

  Future<void> _persistNotificationSettingsDaily(bool value) async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('daily_reminder', value);
  }

  Future<void> _persistNotificationSettingsLimit(bool value) async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('limit_notifications', value);
  }

  Future<void> _persistNotificationSettingsMarket(bool value) async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('marketing_email', value);
  }

  // --- Геттеры ---
  List<Transaction> get transactions => List.unmodifiable(_transactions);
  List<Goal> get goals => List.unmodifiable(_goals);
  List<BudgetCategory> get budgetCategories => List.unmodifiable(_budgetCategories);
  UserProfile get userProfile => _userProfile;
  ThemeMode get themeMode => _themeMode;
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

  bool get dailyReminder => _dailyReminder;
  bool get limitNotifications => _limitNotifications;
  bool get marketingEmail => _marketingEmail;
  bool get isEmailSending => _isEmailSending;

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

  int get historyPeriod => _historyPeriod;

  void setHistoryPeriod(int months) {
    _historyPeriod = months;
    notifyListeners();
  }

  List<String> get _monthNames => _isRu
      ? ['Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн', 'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек']
      : ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  List<Map<String, dynamic>> get monthlyHistory {
    final now = DateTime.now();
    return List.generate(_historyPeriod, (i) {
      final monthOffset = _historyPeriod - 1 - i;
      // DateTime handles year rollover automatically when month <= 0
      final target = DateTime(now.year, now.month - monthOffset);
      final txs = _transactions.where(
        (t) => t.date.year == target.year && t.date.month == target.month,
      );
      return {
        'month': _monthNames[target.month - 1],
        'income': txs.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount),
        'expense': txs.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount),
      };
    });
  }

  List<FinancialTip> get recommendations => financialTips;

  List<FinancialTip> get financialTips {
    final tips = <FinancialTip>[];

    // Предупреждение: бюджет почти закончился
    if (budgetUsedPercent > 0.9) {
      final remaining = convert(budgetRemaining);
      tips.add(FinancialTip(
        icon: '⚠️',
        title: _isRu ? 'Бюджет на исходе' : 'Budget running out',
        detail: _isRu
            ? 'Вы потратили ${(budgetUsedPercent * 100).round()}% месячного бюджета. '
              'Осталось всего ${remaining.toStringAsFixed(0)} $currencySymbol — будьте осторожны с расходами до конца месяца.'
            : 'You have spent ${(budgetUsedPercent * 100).round()}% of your monthly budget. '
              'Only ${remaining.toStringAsFixed(0)} $currencySymbol left — be careful with spending until the end of the month.',
        category: TipCategory.warning,
        actionLabel: _isRu ? 'Изменить лимиты' : 'Edit limits',
        actionRoute: 'profile',
      ));
    } else if (budgetUsedPercent > 0.7) {
      tips.add(FinancialTip(
        icon: '⚠️',
        title: _isRu ? 'Бюджет заканчивается' : 'Budget is ending',
        detail: _isRu
            ? 'Потрачено ${(budgetUsedPercent * 100).round()}% месячного бюджета. Планируйте расходы до конца месяца.'
            : 'Spent ${(budgetUsedPercent * 100).round()}% of monthly budget. Plan your expenses until the end of the month.',
        category: TipCategory.warning,
        actionLabel: _isRu ? 'Изменить лимиты' : 'Edit limits',
        actionRoute: 'profile',
      ));
    }

    // Прогноз
    if (forecastRemainingAtEndOfMonth < 0) {
      tips.add(FinancialTip(
        icon: '🔴',
        title: _isRu ? 'Прогноз: превышение бюджета' : 'Forecast: budget overrun',
        detail: _isRu
            ? 'При текущем темпе трат вы превысите бюджет на ${convert(-forecastRemainingAtEndOfMonth).toStringAsFixed(0)} $currencySymbol к концу месяца.'
            : 'At the current spending rate you will exceed the budget by ${convert(-forecastRemainingAtEndOfMonth).toStringAsFixed(0)} $currencySymbol by end of month.',
        category: TipCategory.warning,
      ));
    }

    // Превышение лимитов по категориям
    for (final cat in _budgetCategories) {
      final double actualSpent = getSpentForCategory(cat.category);

      if (actualSpent > cat.monthlyLimit && cat.monthlyLimit > 0) {
        tips.add(FinancialTip(
          icon: '🔴',
          title: _isRu ? 'Превышен лимит: ${cat.title}' : 'Limit exceeded: ${cat.title}',
          detail: _isRu
              ? 'Вы превысили лимит категории "${cat.title}" на ${convert(actualSpent - cat.monthlyLimit).toStringAsFixed(0)} $currencySymbol '
                '(потрачено ${convert(actualSpent).toStringAsFixed(0)} $currencySymbol из ${convert(cat.monthlyLimit).toStringAsFixed(0)} $currencySymbol). '
                'Рекомендуем пересмотреть лимит или сократить траты в этой категории.'
              : 'You exceeded the "${cat.title}" category limit by ${convert(actualSpent - cat.monthlyLimit).toStringAsFixed(0)} $currencySymbol '
                '(spent ${convert(actualSpent).toStringAsFixed(0)} $currencySymbol of ${convert(cat.monthlyLimit).toStringAsFixed(0)} $currencySymbol). '
                'Consider revising the limit or reducing spending in this category.',
          category: TipCategory.warning,
          actionLabel: _isRu ? 'Изменить лимит' : 'Edit limit',
          actionRoute: 'profile',
        ));
      }
    }

    // Советы по целям
    for (final goal in _goals.where((g) => !g.isCompleted)) {
      final percent = (goal.progressPercent * 100).round();
      tips.add(FinancialTip(
        icon: '🎯',
        title: '${goal.title}: $percent%',
        detail: _isRu
            ? 'Прогресс по цели: $percent%. Ещё ${convert(goal.remaining).toStringAsFixed(0)} $currencySymbol до цели. '
              'Рекомендуем откладывать ~${convert(goal.recommendedMonthlySaving).toStringAsFixed(0)} $currencySymbol/мес.'
            : 'Goal progress: $percent%. ${convert(goal.remaining).toStringAsFixed(0)} $currencySymbol left to go. '
              'We recommend saving ~${convert(goal.recommendedMonthlySaving).toStringAsFixed(0)} $currencySymbol/month.',
        category: TipCategory.goal,
        actionRoute: 'goals',
      ));
    }

    // Итог недели
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekExpense = _transactions
        .where((t) => t.isExpense && t.date.isAfter(weekStart.subtract(const Duration(days: 1))))
        .fold(0.0, (sum, t) => sum + t.amount);
    if (weekExpense > 0) {
      tips.add(FinancialTip(
        icon: '📅',
        title: _isRu
            ? 'Итог недели: ${convert(weekExpense).toStringAsFixed(0)} $currencySymbol'
            : 'Weekly total: ${convert(weekExpense).toStringAsFixed(0)} $currencySymbol',
        detail: _isRu
            ? 'За эту неделю вы потратили ${convert(weekExpense).toStringAsFixed(0)} $currencySymbol. '
              'Средний расход в день: ${convert(dailyAverageExpense).toStringAsFixed(0)} $currencySymbol.'
            : 'This week you spent ${convert(weekExpense).toStringAsFixed(0)} $currencySymbol. '
              'Average daily expense: ${convert(dailyAverageExpense).toStringAsFixed(0)} $currencySymbol.',
        category: TipCategory.info,
        actionRoute: 'transactions',
      ));
    }

    return tips;
  }

  int get warningTipsCount =>
      financialTips.where((t) => t.category == TipCategory.warning).length;

  int get financialScore {
    final budget = _calcBudgetScore();
    final goals = _calcGoalsScore();
    final activity = _calcActivityScore();
    return budget + goals + activity;
  }

  Map<String, int> get scoreBreakdown => {
    'budget': _calcBudgetScore(),
    'goals': _calcGoalsScore(),
    'activity': _calcActivityScore(),
  };

  int _calcBudgetScore() {
    // 0–40 баллов: чем меньше % использованного бюджета, тем выше
    final ratio = budgetUsedPercent.clamp(0.0, 1.0);
    return ((1 - ratio) * 40).round().clamp(0, 40);
  }

  int _calcGoalsScore() {
    // 0–35 баллов: средний % выполнения всех целей
    if (_goals.isEmpty) return 0;
    final avg = _goals.fold(0.0, (s, g) => s + g.progressPercent) / _goals.length;
    return (avg * 35).round().clamp(0, 35);
  }

  int _calcActivityScore() {
    // 0–25 баллов: максимум при 50+ операциях
    return ((_transactions.length / 50) * 25).round().clamp(0, 25);
  }

  List<Map<String, dynamic>> get achievements {
    final txCount = _transactions.length;
    final hasOverBudget = _budgetCategories.any((c) {
      final actualSpent = getSpentForCategory(c.category);
      return c.monthlyLimit > 0 && actualSpent > c.monthlyLimit;
    });
    
    final completedGoals = _goals.where((g) => g.isCompleted).length;
    final score = financialScore;

    return [
      {
        'icon': '🏆',
        'title': _isRu ? 'Бюджет под контролем' : 'Budget in control',
        'description': _isRu
            ? 'Не превышай лимиты ни в одной категории в течение месяца.'
            : 'Don\'t exceed limits in any category for a whole month.',
        'unlocked': !hasOverBudget,
      },
      {
        'icon': '🎯',
        'title': _isRu ? 'Первая победа' : 'First victory',
        'description': _isRu
            ? 'Выполни хотя бы одну цель накопления.'
            : 'Complete at least one savings goal.',
        'unlocked': completedGoals > 0,
      },
      {
        'icon': '📊',
        'title': _isRu ? 'Активный пользователь' : 'Active user',
        'description': _isRu
            ? 'Добавь 50 или более операций.'
            : 'Add 50 or more transactions.',
        'unlocked': txCount >= 50,
      },
      {
        'icon': '💰',
        'title': _isRu ? 'Серьёзные накопления' : 'Serious savings',
        'description': _isRu
            ? 'Набери 60 и более баллов финансового рейтинга.'
            : 'Reach 60 or more points in the financial rating.',
        'unlocked': score >= 60,
      },
    ];
  }

  void updateUserProfile({String? firstName, String? lastName, String? university, String? faculty, int? year, String? email}) {
    final newFirstName = firstName ?? _userProfile.firstName;
    final newLastName = lastName ?? _userProfile.lastName;
    _userProfile = UserProfile(
      firstName: newFirstName,
      lastName: newLastName,
      avatarInitials: (firstName != null || lastName != null)
          ? '${newFirstName.isNotEmpty ? newFirstName[0].toUpperCase() : ''}${newLastName.isNotEmpty ? newLastName[0].toUpperCase() : ''}'
          : _userProfile.avatarInitials,
      university: university ?? _userProfile.university,
      faculty: faculty ?? _userProfile.faculty,
      yearOfStudy: year ?? _userProfile.yearOfStudy,
      monthlyBudget: _userProfile.monthlyBudget,
      email: email ?? _userProfile.email,
    );
    notifyListeners();
    _persist();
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

      _checkBudgetNotifications(transaction);
    }
    notifyListeners();
    _persist();
  }

  void _checkBudgetNotifications(Transaction lastTx) {
    if (!limitNotifications) return; // Если в настройках выключено — выходим

    // 1. Проверка общего месячного бюджета (через твой геттер)
    final double usedPercent = budgetUsedPercent;
    
    if (usedPercent >= 1.0) {
      NotificationService.showInstantNotification(
        id: 2,
        title: _isRu ? 'Лимит превышен! 🚨' : 'Limit exceeded! 🚨',
        body: _isRu 
            ? 'Вы израсходовали 100% месячного бюджета.' 
            : 'You have spent 100% of your monthly budget.',
      );
    } else if (usedPercent >= 0.8) {
      // Чтобы уведомление не спамило при каждой покупке после 80%, 
      // можно добавить логику проверки, но для демо-версии и так отлично.
      NotificationService.showInstantNotification(
        id: 3,
        title: _isRu ? 'Бюджет на исходе ⚠️' : 'Budget is running out ⚠️',
        body: _isRu 
            ? 'Потрачено уже 80% вашего лимита. Будьте осторожны!' 
            : '80% of your budget is spent. Be careful!',
      );
    }

    // 2. Дополнительно: проверка лимита конкретной категории
    final category = _budgetCategories.firstWhere(
      (c) => c.category == lastTx.category,
      orElse: () => _budgetCategories[0],
    );

    if (category.spent > category.monthlyLimit && category.monthlyLimit > 0) {
      NotificationService.showInstantNotification(
        id: category.hashCode, // Уникальный ID для каждой категории
        title: _isRu ? 'Лимит категории превышен' : 'Category limit exceeded',
        body: _isRu 
            ? 'В категории "${category.title}" превышен лимит!' 
            : 'Limit for "${category.title}" has been exceeded!',
      );
    }
  }

  void deleteTransaction(String transactionId) {
    final index = _transactions.indexWhere((t) => t.id == transactionId);
  
    if (index != -1) {
      final transaction = _transactions[index];

      if (transaction.isExpense) {
        final catIndex = _budgetCategories
            .indexWhere((c) => c.category == transaction.category);
        if (catIndex != -1) {
          _budgetCategories[catIndex].spent -= transaction.amount;
        }
      }

      _transactions.removeAt(index);

      notifyListeners();

      _persist();
    }
}

  String? contributeToGoal(String goalId, double amount) {
    if (amount > totalBalance) {
      return _isRu ? 'Недостаточно средств на балансе' : 'Insufficient balance';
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

  void toggleDailyReminder(bool value) {
    _dailyReminder = value;
    NotificationService.scheduleDailyNotification(value);

    notifyListeners(); 
    _persistNotificationSettingsDaily(value); 

  }

  void toggleLimitNotifications(bool value) {
    _limitNotifications = value;

    notifyListeners();
    _persistNotificationSettingsLimit(value); 
  }

  void toggleMarketingEmail(bool value) {
    _marketingEmail = value;

    notifyListeners();
    _persistNotificationSettingsMarket(value);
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
    _persist();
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

  void addBudgetCategory(String title, String emoji) {
    final newCat = BudgetCategory(
      category: TransactionCategory.other,
      monthlyLimit: 1000,
      spent: 0,
      customTitle: title,
      customEmoji: emoji,
    );
    _budgetCategories.add(newCat);
    notifyListeners();
  }

  void removeBudgetCategory(BudgetCategory cat) {
    _budgetCategories.remove(cat);
    notifyListeners();
  }

  double getSpentForCategory(TransactionCategory category){
    return _transactions
    .where((t) => 
      t.type == TransactionType.expense && 
      t.category == category)
      .fold(0.0, (sum, t) => sum + t.amount);
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    _persist();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', locale.languageCode);
    notifyListeners();
  }

  Future<void> sendPromoEmail(String email, String name, double monthlyBudget, String university, String avatarInitials) async {
  
  if (email.isEmpty) return;

  final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

  _isEmailSending = true;
  notifyListeners();

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'service_id': 'service_9cwn6l9',
        'template_id': 'template_f57lcok',
        'user_id': 'kOYr-Z7dj9JnOxvEu',
        'template_params': {
          'name': name,
          'email': email,
          'promo_code': 'STUDENT2026',
          'message': monthlyBudget.toString(),
          'DataTime': DateTime.now().toString(),
          'university': university,
          'AI': avatarInitials,
        },
      }),
    );

    if (response.statusCode == 200) {
      print('Письмо успешно отправлено!');
    } else {
      print('Ошибка: ${response.body}');
    }
  } catch (e) {
    print('Ошибка сети: $e');
  } finally {
    _isEmailSending = false;
    notifyListeners();
  }
}

}
