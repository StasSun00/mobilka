import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/transaction.dart';
import '../data/models/goal.dart';
import '../data/models/budget_category.dart';
import '../data/models/user_profile.dart';
import '../data/models/financial_tip.dart';
import '../data/models/persona.dart';
import '../data/models/lesson.dart';
import '../data/learning/lessons_data.dart';
import '../data/learning/challenges_data.dart';
import '../data/models/challenge.dart';
import '../data/mock/mock_data.dart';
import '../data/service/notification_service.dart';
import '../data/service/tips_engine.dart';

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

  bool _dailyReminder = false;
  bool _updatingDailyReminder = false;
  bool _limitNotifications = true;
  Set<String> _sentAlerts = {};

  // Версия формата демо-данных. При изменении все сохранённые данные сбрасываются
  // на свежие демо-данные профиля (старые моки были датированы 2025 годом).
  static const _mockVersion = 3;
  static const _demoPrefix = 'demo_';

  Persona _persona = Persona.student;
  Persona get persona => _persona;
  Set<String> _deletedDemoIds = {};

  // Лучший результат квиза по каждому уроку: id урока → число правильных ответов.
  // Это прогресс обучения пользователя, при смене демо-профиля он не сбрасывается.
  Map<String, int> _lessonScores = {};

  int lessonScore(String lessonId) => _lessonScores[lessonId] ?? 0;

  bool isLessonPassed(Lesson lesson) => lessonScore(lesson.id) >= lesson.passScore;

  int get passedLessonsCount => LessonsData.all.where(isLessonPassed).length;

  int get learningXp =>
      _lessonScores.values.fold(0, (sum, score) => sum + score * Lesson.xpPerCorrect);

  // Сохраняет результат квиза, если он лучше прежнего
  Future<void> saveQuizResult(String lessonId, int correct) async {
    if (correct <= lessonScore(lessonId)) return;
    _lessonScores[lessonId] = correct;
    _checkChallenges();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lesson_scores', jsonEncode(_lessonScores));
  }

  // ─── Игровые задания ───────────────────────────────────────────────────────

  // Активные задания: id → когда начато. Выполненные хранятся отдельно и дают XP.
  Map<String, DateTime> _activeChallenges = {};
  Set<String> _completedChallenges = {};
  List<GoalContribution> _contributions = [];

  List<GoalContribution> get contributions => List.unmodifiable(_contributions);

  bool isChallengeActive(String id) => _activeChallenges.containsKey(id);
  bool isChallengeCompleted(String id) => _completedChallenges.contains(id);
  int get completedChallengesCount => _completedChallenges.length;

  List<Challenge> get activeChallenges =>
      ChallengesData.all.where((c) => isChallengeActive(c.id)).toList();

  int get challengesXp => ChallengesData.all
      .where((c) => isChallengeCompleted(c.id))
      .fold(0, (sum, c) => sum + c.xp);

  // Весь опыт пользователя: тесты + задания
  int get totalXp => learningXp + challengesXp;

  // Операции, которые пользователь добавил сам (демо-операции в задания не засчитываются)
  Iterable<Transaction> _userTransactionsSince(DateTime start) =>
      _transactions.where((t) => !t.id.startsWith(_demoPrefix) && !t.date.isBefore(start));

  ChallengeProgress challengeProgress(Challenge c) {
    if (isChallengeCompleted(c.id)) {
      return const ChallengeProgress(1, 1);
    }
    final start = _activeChallenges[c.id];
    if (start == null) return ChallengeProgress(0, _challengeTarget(c));

    switch (c.type) {
      case ChallengeType.noCategory:
        final broken = _userTransactionsSince(start).any((t) => t.isExpense && t.category == c.category);
        final days = DateTime.now().difference(start).inDays.toDouble();
        return ChallengeProgress(min(days, c.days.toDouble()), c.days.toDouble(), failed: broken);
      case ChallengeType.logDays:
        final dates = _userTransactionsSince(start)
            .map((t) => DateTime(t.date.year, t.date.month, t.date.day))
            .toSet();
        return ChallengeProgress(dates.length.toDouble(), c.days.toDouble());
      case ChallengeType.saveToGoal:
        final saved = _contributions
            .where((e) => !e.date.isBefore(start))
            .fold(0.0, (s, e) => s + e.amount);
        return ChallengeProgress(saved, c.amount);
      case ChallengeType.passLesson:
        final lesson = LessonsData.byId(c.lessonId ?? '');
        return ChallengeProgress(lesson != null && isLessonPassed(lesson) ? 1 : 0, 1);
    }
  }

  double _challengeTarget(Challenge c) {
    switch (c.type) {
      case ChallengeType.noCategory:
      case ChallengeType.logDays:
        return c.days.toDouble();
      case ChallengeType.saveToGoal:
        return c.amount;
      case ChallengeType.passLesson:
        return 1;
    }
  }

  // Начать (или начать заново после срыва) задание
  void acceptChallenge(String id) {
    if (isChallengeCompleted(id)) return;
    _activeChallenges[id] = DateTime.now();
    _checkChallenges();
    notifyListeners();
    _persistChallenges();
  }

  void abandonChallenge(String id) {
    _activeChallenges.remove(id);
    notifyListeners();
    _persistChallenges();
  }

  // Переводит выполненные активные задания в завершённые
  void _checkChallenges() {
    final done = _activeChallenges.keys.where((id) {
      final c = ChallengesData.byId(id);
      return c != null && challengeProgress(c).done;
    }).toList();
    if (done.isEmpty) return;
    for (final id in done) {
      _activeChallenges.remove(id);
      _completedChallenges.add(id);
    }
    _persistChallenges();
  }

  Future<void> _persistChallenges() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_challenges',
        jsonEncode(_activeChallenges.map((k, v) => MapEntry(k, v.toIso8601String()))));
    await prefs.setStringList('completed_challenges', _completedChallenges.toList());
    await prefs.setString('goal_contributions', jsonEncode(_contributions.map((e) => e.toJson()).toList()));
  }

  void _loadChallenges(SharedPreferences prefs) {
    final activeJson = prefs.getString('active_challenges');
    if (activeJson != null) {
      _activeChallenges = (jsonDecode(activeJson) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, DateTime.parse(v as String)));
    }
    _completedChallenges = (prefs.getStringList('completed_challenges') ?? []).toSet();
    final contributionsJson = prefs.getString('goal_contributions');
    if (contributionsJson != null) {
      _contributions = (jsonDecode(contributionsJson) as List)
          .map((e) => GoalContribution.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  FinanceProvider() {
    _applyBundle(MockData.forPersona(_persona));
  }

  void _applyBundle(MockBundle bundle) {
    _userProfile = bundle.profile;
    _transactions = List.of(bundle.transactions);
    _goals = List.of(bundle.goals);
    _budgetCategories = List.of(bundle.budgetCategories);
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    
    _selectedCurrency = prefs.getString('selected_currency') ?? 'RUB';
    _locale = Locale(prefs.getString('locale') ?? 'ru');
    
    _dailyReminder = prefs.getBool('daily_reminder') ?? false;
    _limitNotifications = prefs.getBool('limit_notifications') ?? true;
    _sentAlerts = (prefs.getStringList('sent_alerts') ?? []).toSet();

    final scoresJson = prefs.getString('lesson_scores');
    if (scoresJson != null) {
      _lessonScores = (jsonDecode(scoresJson) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as num).toInt()));
    }
    _loadChallenges(prefs);


    final savedTheme = prefs.getString('theme_mode');
    if (savedTheme != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (e) => e.name == savedTheme,
        orElse: () => ThemeMode.light,
      );
    }

    final savedPersona = prefs.getString('persona');
    _persona = Persona.values.firstWhere(
      (p) => p.name == savedPersona,
      orElse: () => Persona.student,
    );
    final bundle = MockData.forPersona(_persona);
    _applyBundle(bundle);

    // Старый формат данных: начинаем с чистых демо-данных профиля
    if (prefs.getInt('mock_version') != _mockVersion) {
      await prefs.setInt('mock_version', _mockVersion);
      await prefs.setString('persona', _persona.name);
      _initialized = true;
      notifyListeners();
      await _persist();
      return;
    }

    _deletedDemoIds = (prefs.getStringList('deleted_demo_ids') ?? []).toSet();

    final profileJson = prefs.getString('user_profile');
    if (profileJson != null){
      _userProfile = UserProfile.fromJson(jsonDecode(profileJson));
    }

    // Демо-операции генерируются заново при каждом запуске, чтобы история всегда
    // доходила до сегодняшнего дня. Из сохранённых берём только добавленные пользователем.
    final txJson = prefs.getString('transactions');
    if (txJson != null) {
      final list = jsonDecode(txJson) as List;
      final userTxs = list
          .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
          .where((t) => !t.id.startsWith(_demoPrefix));
      _transactions = [
        ...userTxs,
        ...bundle.transactions.where((t) => !_deletedDemoIds.contains(t.id)),
      ]..sort((a, b) => b.date.compareTo(a.date));
    }

    final goalsJson = prefs.getString('goals');
    if (goalsJson != null) {
      final list = jsonDecode(goalsJson) as List;
      _goals = list.map((e) => Goal.fromJson(e as Map<String, dynamic>)).toList();
    }

    final categoriesJson = prefs.getString('budget_categories');
    if (categoriesJson != null) {
      final list = jsonDecode(categoriesJson) as List;
      _budgetCategories = list.map((e) => BudgetCategory.fromJson(e as Map<String, dynamic>)).toList();
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('transactions', jsonEncode(_transactions.map((t) => t.toJson()).toList()));
    await prefs.setString('goals', jsonEncode(_goals.map((g) => g.toJson()).toList()));
    await prefs.setString('budget_categories', jsonEncode(_budgetCategories.map((c) => c.toJson()).toList()));
    await prefs.setString('user_profile', jsonEncode(_userProfile.toJson()));
  }

  Future<void> _persistNotificationSettingsDaily(bool value) async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('daily_reminder', value);
  }

  Future<void> _persistNotificationSettingsLimit(bool value) async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('limit_notifications', value);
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
  // При бюджете 0 деление дало бы NaN и падение на .round(), поэтому возвращаем 0
  double get budgetUsedPercent =>
      monthlyBudget > 0 ? (monthlyExpense / monthlyBudget).clamp(0.0, 1.0) : 0.0;

  // Обязательные платежи раз в месяц: их нельзя «размазывать» по дням при прогнозе
  static const _fixedCategories = {
    TransactionCategory.housing,
    TransactionCategory.subscriptions,
    TransactionCategory.sport,
  };

  double _expenseInMonth(DateTime month, {required bool fixed}) => _transactions
      .where((t) =>
          t.isExpense &&
          t.date.year == month.year &&
          t.date.month == month.month &&
          _fixedCategories.contains(t.category) == fixed)
      .fold(0.0, (s, t) => s + t.amount);

  // Остаток бюджета к концу месяца: повседневные траты продлеваются по среднему за день,
  // а обязательные платежи учитываются один раз (те, что ещё не оплачены, — по прошлому месяцу)
  double get forecastRemainingAtEndOfMonth {
    final now = DateTime.now();
    final daysLeft = DateTime(now.year, now.month + 1, 0).day - now.day;
    final prev = DateTime(now.year, now.month - 1);
    final fixedLeft = max(0.0, _expenseInMonth(prev, fixed: true) - _expenseInMonth(now, fixed: true));
    return budgetRemaining - dailyAverageExpense * daysLeft - fixedLeft;
  }

  // Средние повседневные траты в день (без аренды и подписок).
  // В первую неделю месяца данных мало, поэтому берём среднее прошлого месяца.
  double get dailyAverageExpense {
    final now = DateTime.now();
    if (now.day < 7) {
      final prev = DateTime(now.year, now.month - 1);
      final prevVariable = _expenseInMonth(prev, fixed: false);
      if (prevVariable > 0) return prevVariable / DateTime(prev.year, prev.month + 1, 0).day;
    }
    return _expenseInMonth(now, fixed: false) / now.day;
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

  // Свободные деньги: баланс минус то, что уже отложено в цели
  double get availableBalance => max(0, totalBalance - totalGoalsSaved);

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

  // Лента подсказок строится в TipsEngine: наблюдение → маленький шаг → почему
  List<FinancialTip> get financialTips => TipsEngine(this).build();

  // Свободные деньги в неделю: доход минус расходы прошлого полного месяца.
  // По ним проверяется, реалистичен ли недельный план цели.
  double get freeMoneyPerWeek {
    final now = DateTime.now();
    final prev = DateTime(now.year, now.month - 1);
    final txs = _transactions.where((t) => t.date.year == prev.year && t.date.month == prev.month);
    final income = txs.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
    final expense = txs.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
    final weeksInMonth = DateTime(prev.year, prev.month + 1, 0).day / 7;
    return max(0.0, income - expense) / weeksInMonth;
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
    // 0–25 баллов за обучение: максимум при 300 XP (тесты и задания).
    // Раньше считалось по числу операций, но демо-данные всегда давали максимум.
    return ((totalXp / 300) * 25).round().clamp(0, 25);
  }

  List<Map<String, dynamic>> get achievements {
    final hasOverBudget = _budgetCategories.any((c) {
      final actualSpent = getSpentForBudgetCategory(c);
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
        'icon': '🐷',
        'title': _isRu ? 'Первый взнос' : 'First deposit',
        'description': _isRu
            ? 'Пополни любую цель накопления.'
            : 'Add money to any savings goal.',
        'unlocked': _contributions.isNotEmpty,
      },
      {
        'icon': '📘',
        'title': _isRu ? 'Первый урок' : 'First lesson',
        'description': _isRu
            ? 'Пройди любой урок во вкладке «Учёба» и сдай тест.'
            : 'Pass any lesson in the Learning tab.',
        'unlocked': passedLessonsCount >= 1,
      },
      {
        'icon': '🎓',
        'title': _isRu ? 'Отличник' : 'Top student',
        'description': _isRu
            ? 'Пройди все уроки.'
            : 'Pass all lessons.',
        'unlocked': passedLessonsCount == LessonsData.all.length,
      },
      {
        'icon': '⚡',
        'title': _isRu ? 'Испытатель' : 'Challenger',
        'description': _isRu
            ? 'Выполни первое игровое задание.'
            : 'Complete your first challenge.',
        'unlocked': completedChallengesCount >= 1,
      },
      {
        'icon': '🔥',
        'title': _isRu ? 'Мастер привычек' : 'Habit master',
        'description': _isRu
            ? 'Выполни 3 игровых задания.'
            : 'Complete 3 challenges.',
        'unlocked': completedChallengesCount >= 3,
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
      _checkBudgetNotifications(transaction);
    }
    _checkChallenges();
    notifyListeners();
    _persist();
  }

  // Ключ отметки «уведомление уже было в этом месяце», например "2026-11:budget80"
  String _alertKey(String name) {
    final now = DateTime.now();
    return '${now.year}-${now.month}:$name';
  }

  // Показывает уведомление не чаще одного раза в месяц для каждого ключа
  void _notifyOncePerMonth({
    required String name,
    required int id,
    required String title,
    required String body,
  }) {
    final key = _alertKey(name);
    if (_sentAlerts.contains(key)) return;
    _sentAlerts.add(key);
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setStringList('sent_alerts', _sentAlerts.toList()));
    NotificationService.showInstantNotification(id: id, title: title, body: body);
  }

  void _checkBudgetNotifications(Transaction lastTx) {
    if (!limitNotifications) return;

    // Общий месячный бюджет
    final double usedPercent = budgetUsedPercent;
    if (usedPercent >= 1.0) {
      _notifyOncePerMonth(
        name: 'budget100',
        id: 2,
        title: _isRu ? 'Лимит превышен! 🚨' : 'Limit exceeded! 🚨',
        body: _isRu
            ? 'Вы израсходовали 100% месячного бюджета.'
            : 'You have spent 100% of your monthly budget.',
      );
    } else if (usedPercent >= 0.8) {
      _notifyOncePerMonth(
        name: 'budget80',
        id: 3,
        title: _isRu ? 'Бюджет на исходе ⚠️' : 'Budget is running out ⚠️',
        body: _isRu
            ? 'Потрачено уже 80% вашего лимита. Будьте осторожны!'
            : '80% of your budget is spent. Be careful!',
      );
    }

    // Лимит категории, в которую пришла трата
    final index = _budgetCategories
        .indexWhere((c) => !c.isCustom && c.category == lastTx.category);
    if (index == -1) return;
    final category = _budgetCategories[index];

    if (category.monthlyLimit > 0 &&
        getSpentForBudgetCategory(category) > category.monthlyLimit) {
      _notifyOncePerMonth(
        name: 'cat_${category.category.name}',
        // id от 1000 и выше не пересекается с 2, 3 и ежедневным 101
        id: 1000 + category.category.index,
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
      _transactions.removeAt(index);

      // Демо-операции пересоздаются при запуске, поэтому запоминаем удалённые
      if (transactionId.startsWith(_demoPrefix)) {
        _deletedDemoIds.add(transactionId);
        SharedPreferences.getInstance()
            .then((prefs) => prefs.setStringList('deleted_demo_ids', _deletedDemoIds.toList()));
      }

      notifyListeners();

      _persist();
    }
  }

  // Переключает демо-профиль: все данные заменяются на демо-данные выбранного профиля
  Future<void> setPersona(Persona persona) async {
    _persona = persona;
    _applyBundle(MockData.forPersona(persona));
    _sentAlerts.clear();
    _deletedDemoIds.clear();
    // Взносы и активные задания относятся к данным старого профиля; выполненные задания и XP остаются
    _contributions.clear();
    _activeChallenges.clear();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('persona', persona.name);
    await prefs.remove('sent_alerts');
    await prefs.remove('deleted_demo_ids');
    await _persist();
    await _persistChallenges();
  }

  String? contributeToGoal(String goalId, double amount) {
    if (amount > availableBalance) {
      return _isRu ? 'Недостаточно свободных средств' : 'Insufficient available funds';
    }
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      final goal = _goals[index];
      // Взнос не больше остатка до цели
      final added = min(goal.remaining, amount);
      goal.currentAmount += added;
      if (goal.isCompleted) {
        goal.status = GoalStatus.completed;
      }
      if (added > 0) {
        _contributions.add(GoalContribution(goalId: goalId, amount: added, date: DateTime.now()));
      }
      _checkChallenges();
      notifyListeners();
      _persist();
      _persistChallenges();
    }
    return null;
  }

  // Перенос срока цели, если недельный план не по силам
  void updateGoalDeadline(String goalId, DateTime newDate) {
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index == -1) return;
    _goals[index].targetDate = newDate;
    notifyListeners();
    _persist();
  }

  void setCurrency(String code) async {
  _selectedCurrency = code;
  notifyListeners();

  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('selected_currency', code);
}

// Сумма для показа в выбранной валюте: «57 957», мелкие суммы в долларах и евро — с копейками («0,46»)
String formatAmount(double amountInRub) {
  final value = convert(amountInRub);
  final needsCents = value.abs() < 100 && value != value.roundToDouble();
  return NumberFormat.decimalPatternDigits(locale: 'ru', decimalDigits: needsCents ? 2 : 0).format(value);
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

  Future<bool> toggleDailyReminder(bool value) async {
    if (_updatingDailyReminder || value == _dailyReminder) return true;
    _updatingDailyReminder = true;
    try {
      if (!await NotificationService.scheduleDailyNotification(value)) return false;
      await _persistNotificationSettingsDaily(value);
      _dailyReminder = value;
      notifyListeners();
      return true;
    } finally {
      _updatingDailyReminder = false;
    }

  }

  void toggleLimitNotifications(bool value) {
    _limitNotifications = value;

    notifyListeners();
    _persistNotificationSettingsLimit(value); 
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
    // Меняем лимит на месте, чтобы не потерять название и эмодзи своей категории
    if (!_budgetCategories.contains(category)) return;
    category.monthlyLimit = newLimit;
    notifyListeners();
    _persist();
  }

  void addBudgetCategory(String title, String emoji) {
    final newCat = BudgetCategory(
      category: TransactionCategory.other,
      monthlyLimit: 1000,
      customTitle: title,
      customEmoji: emoji,
    );
    _budgetCategories.add(newCat);
    notifyListeners();
    _persist();
  }

  void removeBudgetCategory(BudgetCategory cat) {
    _budgetCategories.remove(cat);
    notifyListeners();
    _persist();
  }

  // Расходы по категории за текущий месяц: лимиты месячные
  double getSpentForCategory(TransactionCategory category){
    return currentMonthTransactions
        .where((t) => t.isExpense && t.category == category)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Расходы по лимиту. Свои категории пока не связаны с транзакциями,
  // поэтому для них 0, а не траты из «Прочего»
  double getSpentForBudgetCategory(BudgetCategory cat) {
    if (cat.isCustom) return 0;
    return getSpentForCategory(cat.category);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', _themeMode.name);
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', _locale.languageCode);
  }

}
