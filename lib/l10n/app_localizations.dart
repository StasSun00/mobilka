import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/models/transaction.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  bool get _isRu => locale.languageCode == 'ru';

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // ─── Навигация ────────────────────────────────────────────────────────────
  String get navHome => _isRu ? 'Главная' : 'Home';
  String get navTransactions => transactionsTitle;
  String get navAnalytics => _isRu ? 'Аналитика' : 'Analytics';
  String get navGoals => _isRu ? 'Цели' : 'Goals';
  String get navLearning => _isRu ? 'Учёба' : 'Learning';
  String get navProfile => _isRu ? 'Профиль' : 'Profile';

  // ─── Общие ────────────────────────────────────────────────────────────────
  String get cancel => _isRu ? 'Отмена' : 'Cancel';
  String get save => _isRu ? 'Сохранить' : 'Save';
  String get add => _isRu ? 'Добавить' : 'Add';
  String get delete => _isRu ? 'Удалить' : 'Delete';
  String get edit => _isRu ? 'Изменить' : 'Edit';
  String get hide => _isRu ? 'Скрыть' : 'Hide';
  String get noData => _isRu ? 'Нет данных' : 'No data';
  String get enterValidAmount => _isRu ? 'Введите корректную сумму' : 'Enter a valid amount';
  String get enterPositiveAmount => _isRu ? 'Введите сумму больше нуля' : 'Enter an amount greater than zero';

  // ─── Главная ──────────────────────────────────────────────────────────────
  String get greetingNight => _isRu ? 'Доброй ночи' : 'Good night';
  String get greetingMorning => _isRu ? 'Доброе утро' : 'Good morning';
  String get greetingDay => _isRu ? 'Добрый день' : 'Good afternoon';
  String get greetingEvening => _isRu ? 'Добрый вечер' : 'Good evening';
  String get quickActions => _isRu ? 'Быстрые действия' : 'Quick Actions';
  String get navigatorTips => _isRu ? 'Советы навигатора 💡' : 'Navigator Tips 💡';

  // ─── Баланс ───────────────────────────────────────────────────────────────
  String get balance => _isRu ? 'Баланс' : 'Balance';
  String get income => _isRu ? 'Доходы' : 'Income';
  String get expenses => _isRu ? 'Расходы' : 'Expenses';

  // ─── Быстрые действия ─────────────────────────────────────────────────────
  String get quickExpense => _isRu ? 'Расход' : 'Expense';
  String get quickIncome => _isRu ? 'Доход' : 'Income';
  String get quickGoals => _isRu ? 'Цели' : 'Goals';
  String get quickAnalytics => _isRu ? 'Аналитика' : 'Analytics';

  // ─── Последние операции ───────────────────────────────────────────────────
  String get recentTransactions => _isRu ? 'Последние операции' : 'Recent Transactions';
  String get seeAll => _isRu ? 'Все' : 'All';

  // ─── Прогноз ──────────────────────────────────────────────────────────────
  String get checkPurchase => _isRu ? 'Проверить покупку' : 'Check a purchase';
  String get prepareExpense => _isRu ? 'Перейти к расходу' : 'Review expense';
  String get purchasePrice => _isRu ? 'Цена покупки' : 'Purchase price';
  String get purchaseNote => _isRu
      ? 'Расчёт не добавляет расход в операции.'
      : 'This preview does not record an expense.';
  String get purchaseFits => _isRu ? 'Покупка в пределах лимита' : 'Within your limit';
  String get purchaseOverBudget => _isRu ? 'Бюджет превышен' : 'Over budget';
  String get purchaseOverFunds => _isRu ? 'Не хватает свободных денег' : 'Not enough available funds';
  String get purchaseDaily => _isRu ? 'На день до конца месяца' : 'Per day until month-end';
  String get purchaseBudget => _isRu ? 'Остаток бюджета' : 'Budget left';
  String get purchaseFunds => _isRu ? 'Свободные деньги' : 'Available funds';
  String get purchaseMethod => _isRu
      ? 'Делим меньший из двух остатков на дни до конца месяца, включая сегодня. Деньги на цели исключены.'
      : 'We divide the lower balance by the days left this month, including today. Goal savings are excluded.';
  String get purchaseInputError => _isRu
      ? 'Укажите цену больше нуля, до двух знаков после запятой'
      : 'Enter a positive price with up to two decimal places';

  String get forecastTitle => _isRu ? 'Прогноз на конец месяца' : 'Month-end Forecast';
  String get forecastOnTrack => _isRu ? 'В норме' : 'On track';
  String get forecastOverspend => _isRu ? 'Превышение' : 'Overspend';
  String get forecastAtCurrentRate => _isRu ? 'При текущем темпе трат' : 'At current spending rate';
  String get forecastBudget => _isRu ? 'Бюджет' : 'Budget';
  String get forecastRemaining => _isRu ? 'Осталось' : 'Remaining';

  // ─── Транзакции ───────────────────────────────────────────────────────────
  String get transactionsTitle => _isRu ? 'Операции' : 'Transactions';
  String get filterAll => _isRu ? 'Всё' : 'All';
  String get filterToday => _isRu ? 'Сег' : 'Today';
  String get filterWeek => _isRu ? 'Нед' : 'Week';
  String get filterMonth => _isRu ? 'Мес' : 'Month';
  String get noTransactions => _isRu ? 'Нет операций' : 'No transactions';
  String get today => _isRu ? 'Сегодня' : 'Today';
  String get yesterday => _isRu ? 'Вчера' : 'Yesterday';
  String get categoryLabel => _isRu ? 'Категория' : 'Category';
  String get resetFilter => _isRu ? 'Сбросить' : 'Reset';
  String get expensesCard => _isRu ? 'Расходы' : 'Expenses';
  String get incomeCard => _isRu ? 'Доходы' : 'Income';

  // ─── Добавить транзакцию ──────────────────────────────────────────────────
  String get newTransaction => _isRu ? 'Новая операция' : 'New Transaction';
  String get expenseTab => _isRu ? 'Расход' : 'Expense';
  String get incomeTab => _isRu ? 'Доход' : 'Income';
  String get descriptionHint => _isRu ? 'Описание (необязательно)' : 'Description (optional)';
  String get addButton => _isRu ? 'Добавить' : 'Add';

  // ─── Детали транзакции ────────────────────────────────────────────────────
  String get detailCategory => _isRu ? 'Категория' : 'Category';
  String get detailType => _isRu ? 'Тип' : 'Type';
  String get detailExpense => _isRu ? 'Расход' : 'Expense';
  String get detailIncome => _isRu ? 'Доход' : 'Income';
  String get detailDateTime => _isRu ? 'Дата и время' : 'Date & Time';

  // ─── Аналитика ────────────────────────────────────────────────────────────
  String get analyticsTitle => _isRu ? 'Аналитика' : 'Analytics';
  String get spentOf => _isRu ? 'потрачено из' : 'spent of';
  String get savings => _isRu ? 'Сбережения' : 'Savings';
  String get savingsRate => _isRu ? 'Норма сбереж.' : 'Savings Rate';
  String get goodLevel => _isRu ? '✓ Хороший уровень' : '✓ Good level';
  String get recommended20 => _isRu ? 'Рекомендовано 20%' : 'Recommended 20%';
  String get perDay => _isRu ? 'В день' : 'Per day';
  String get avgExpense => _isRu ? 'ср. расход' : 'avg. expense';
  String get incomeInsight => _isRu ? 'Доходы' : 'Income';
  String get vsPrevMonthUp => _isRu ? '↑ vs прошлый мес.' : '↑ vs last month';
  String get vsPrevMonthDown => _isRu ? '↓ vs прошлый мес.' : '↓ vs last month';
  String get thisMonth => _isRu ? 'за этот месяц' : 'this month';
  String get expenseStructure => _isRu ? 'Структура расходов' : 'Expense Structure';
  String get topExpenses => _isRu ? 'Топ расходов' : 'Top Expenses';
  String get budgetByCategories => _isRu ? 'Бюджет по категориям' : 'Budget by Category';
  String get overBudgetBy => _isRu ? 'Превышен на' : 'Over by';
  String get incomeAndExpenses => _isRu ? 'Доходы и расходы' : 'Income & Expenses';
  String get period3m => _isRu ? '3 мес' : '3 mo';
  String get period6m => _isRu ? '6 мес' : '6 mo';
  String get period12m => _isRu ? '12 мес' : '12 mo';
  String get tooltipIncome => _isRu ? 'Доход' : 'Income';
  String get tooltipExpense => _isRu ? 'Расход' : 'Expense';
  String get legendIncome => _isRu ? 'Доходы' : 'Income';
  String get legendExpenses => _isRu ? 'Расходы' : 'Expenses';

  String moreCategoriesLabel(int n) {
    if (_isRu) return 'Ещё $n категорий';
    return n == 1 ? '1 more category' : '$n more categories';
  }

  // ─── Месяцы ───────────────────────────────────────────────────────────────
  String monthShort(int month) {
    const ru = ['Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн', 'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек'];
    const en = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final idx = (month - 1).clamp(0, 11);
    return _isRu ? ru[idx] : en[idx];
  }

  String monthFull(int month) {
    const ru = ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'];
    const en = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    final idx = (month - 1).clamp(0, 11);
    return _isRu ? ru[idx] : en[idx];
  }

  String monthAbbr(int month) {
    const ru = ['янв', 'фев', 'мар', 'апр', 'май', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];
    const en = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final idx = (month - 1).clamp(0, 11);
    return _isRu ? ru[idx] : en[idx];
  }

  String monthGenitive(int month) {
    const ru = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
    const en = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    final idx = (month - 1).clamp(0, 11);
    return _isRu ? ru[idx] : en[idx];
  }

  // ─── Цели ─────────────────────────────────────────────────────────────────
  String get myGoals => _isRu ? 'Мои цели' : 'My Goals';
  String get totalSaved => _isRu ? 'Всего накоплено' : 'Total Saved';
  String get addGoal => _isRu ? 'Добавить цель' : 'Add Goal';
  String get goalAchieved => _isRu ? 'Цель достигнута! 🎉' : 'Goal achieved! 🎉';
  String get untilDeadline => _isRu ? 'До срока:' : 'Until:';
  String get recommendSave => _isRu ? 'Рекомендую откладывать ~' : 'Recommend saving ~';
  String get perMonth => _isRu ? '/мес' : '/mo';
  String get contribute => _isRu ? '+ Пополнить' : '+ Contribute';
  String get available => _isRu ? 'Доступно:' : 'Available:';
  String get contributeTitle => _isRu ? 'Пополнить' : 'Contribute to';
  String get amountHint => _isRu ? 'Сумма' : 'Amount';

  String goalCountLabel(int n) {
    if (!_isRu) return n == 1 ? 'Across 1 goal' : 'Across $n goals';
    final rem10 = n % 10;
    final rem100 = n % 100;
    if (rem100 >= 11 && rem100 <= 14) return 'По $n целям';
    if (rem10 == 1) return 'По $n цели';
    return 'По $n целям';
  }

  // ─── Добавить цель ────────────────────────────────────────────────────────
  String get newGoal => _isRu ? 'Новая цель' : 'New Goal';
  String get iconLabel => _isRu ? 'Иконка' : 'Icon';
  String get goalNameHint => _isRu ? 'Название цели' : 'Goal name';
  String get targetAmountHint => _isRu ? 'Целевая сумма' : 'Target amount';
  String get deadline => _isRu ? 'Срок:' : 'Deadline:';
  String get createGoal => _isRu ? 'Создать цель' : 'Create Goal';

  // ─── Детали цели ──────────────────────────────────────────────────────────
  String get goalInProgress => _isRu ? 'В процессе' : 'In Progress';
  String get progress => _isRu ? 'Прогресс' : 'Progress';
  String get savedAmount => _isRu ? 'Накоплено' : 'Saved';
  String get targetLabel => _isRu ? 'Цель' : 'Target';
  String get remainingToSave => _isRu ? 'Осталось накопить' : 'Remaining';
  String get deadlineLabel => _isRu ? 'Срок' : 'Deadline';
  String get whyNeeded => _isRu ? 'Зачем это нужно' : 'Why this matters';
  String get savingTips => _isRu ? 'Советы по накоплению' : 'Saving Tips';
  String get contributeGoal => _isRu ? 'Пополнить цель' : 'Contribute to Goal';
  String get deleteGoal => _isRu ? 'Удалить цель' : 'Delete Goal';
  String get deleteGoalTitle => _isRu ? 'Удалить цель?' : 'Delete Goal?';
  String deleteGoalContent(String title) =>
      _isRu ? 'Цель "$title" будет удалена. Это действие нельзя отменить.'
             : 'Goal "$title" will be deleted. This action cannot be undone.';
  String get untilGoal => _isRu ? 'До цели:' : 'Until goal:';

  String goalMotivation(String emoji) {
    if (_isRu) {
      switch (emoji) {
        case '💻': return 'Хороший ноутбук — это инвестиция в продуктивность на годы вперёд. Правильный инструмент ускоряет работу и учёбу, экономя часы каждую неделю.';
        case '📱': return 'Современный смартфон — это не просто гаджет, а центр вашей цифровой жизни. Плановая покупка лучше импульсивного кредита.';
        case '✈️': return 'Путешествия расширяют кругозор и дают опыт, который невозможно купить в магазине. Каждая поездка — это истории на всю жизнь.';
        case '🎮': return 'Осознанный отдых — часть здорового баланса. Откладывая на любимое хобби заранее, вы наслаждаетесь без чувства вины.';
        case '🏠': return 'Собственное жильё или уютный быт — одна из самых важных составляющих комфортной жизни. Каждый рубль здесь работает на ваш покой.';
        case '🎓': return 'Образование — лучшее вложение в себя. Новые знания и навыки открывают двери, которые иначе остались бы закрытыми.';
        case '🚗': return 'Личный транспорт — это свобода передвижения и экономия времени. Накопить самостоятельно выгоднее автокредита.';
        case '🏋️': return 'Инвестиции в здоровье окупаются многократно. Хорошее оборудование или абонемент — это забота о себе на долгосрочную перспективу.';
        case '🎸': return 'Творчество и музыка развивают мозг и дают выход эмоциям. Качественный инструмент вдохновляет играть больше.';
        case '📷': return 'Фотография позволяет сохранять моменты навсегда. Хорошая камера — это не трата, а способ создавать ценность.';
        case '💍': return 'Особые моменты заслуживают особых подарков. Планирование такой покупки — признак зрелости и заботы.';
        default: return 'Финансовая цель — это про дисциплину и уверенность в будущем. Каждое пополнение приближает вас к мечте и укрепляет полезную привычку откладывать.';
      }
    } else {
      switch (emoji) {
        case '💻': return 'A good laptop is a long-term investment in productivity. The right tool speeds up work and study, saving hours every week.';
        case '📱': return 'A modern smartphone is more than a gadget — it\'s the hub of your digital life. A planned purchase beats an impulsive loan.';
        case '✈️': return 'Travel broadens your horizons and gives you experiences you can\'t buy in a store. Every trip creates memories for life.';
        case '🎮': return 'Mindful leisure is part of a healthy balance. Saving up for your hobby in advance lets you enjoy it guilt-free.';
        case '🏠': return 'Your own home or comfortable living space is one of the most important parts of a comfortable life. Every penny here works for your peace of mind.';
        case '🎓': return 'Education is the best investment in yourself. New knowledge and skills open doors that would otherwise stay closed.';
        case '🚗': return 'Personal transport means freedom of movement and time savings. Saving up yourself is more beneficial than a car loan.';
        case '🏋️': return 'Investing in health pays off many times over. Good equipment or a gym membership is long-term self-care.';
        case '🎸': return 'Creativity and music develop the brain and provide an emotional outlet. A quality instrument inspires you to play more.';
        case '📷': return 'Photography lets you preserve moments forever. A good camera isn\'t an expense — it\'s a way to create value.';
        case '💍': return 'Special moments deserve special gifts. Planning such a purchase is a sign of maturity and care.';
        default: return 'A financial goal is about discipline and confidence in the future. Every contribution brings you closer to your dream and strengthens the habit of saving.';
      }
    }
  }

  List<String> goalTips(double monthlySaving, String symbol, double progressPercent, double balance, double remaining) {
    final tips = <String>[];
    if (_isRu) {
      tips.add('Откладывайте ~${monthlySaving.toStringAsFixed(2)} $symbol в месяц, чтобы достичь цели к сроку.');
      if (progressPercent < 0.3) {
        tips.add('Попробуйте метод «1% от дохода»: каждый раз при получении денег сразу откладывайте 1–5% на цели.');
      } else if (progressPercent < 0.7) {
        tips.add('Вы уже на полпути! Попробуйте челлендж «52 недели»: каждую неделю откладывайте чуть больше прошлой.');
      } else {
        tips.add('Финишная прямая! Небольшие дополнительные пополнения от кэшбэка или подработок быстро закроют остаток.');
      }
      if (balance > remaining * 2) {
        tips.add('На вашем балансе есть запас — можно пополнить цель сразу на бо́льшую сумму и сократить срок.');
      }
    } else {
      tips.add('Save ~${monthlySaving.toStringAsFixed(2)} $symbol per month to reach your goal by the deadline.');
      if (progressPercent < 0.3) {
        tips.add('Try the "1% of income" method: every time you receive money, immediately set aside 1–5% for your goals.');
      } else if (progressPercent < 0.7) {
        tips.add('You\'re halfway there! Try the "52 weeks" challenge: save a little more each week than the last.');
      } else {
        tips.add('Final stretch! Small additional contributions from cashback or side gigs will quickly close the gap.');
      }
      if (balance > remaining * 2) {
        tips.add('You have a buffer in your balance — you can contribute a larger amount now and shorten the timeline.');
      }
    }
    return tips;
  }

  // ─── Профиль ──────────────────────────────────────────────────────────────
  String get profileTitle => _isRu ? 'Профиль' : 'Profile';
  String get monthlyBudget => _isRu ? 'Месячный бюджет' : 'Monthly Budget';
  String get balanceStat => _isRu ? 'Баланс' : 'Balance';
  String get goalsStat => _isRu ? 'Целей' : 'Goals';
  String get transactionsStat => _isRu ? 'Операций' : 'Transactions';
  String get editBudget => _isRu ? 'Изменить' : 'Edit';
  String get appName => _isRu ? 'Финансовый навигатор' : 'Finance Navigator';
  String get appVersion => _isRu ? 'Версия 1.0.0 · Т-Образование' : 'Version 1.0.0 · T-Education';
  String get appVersionShort => _isRu ? 'Версия 1.0.0' : 'Version 1.0.0';
  String get yearOfStudySuffix => _isRu ? 'курс' : 'year';

  // ─── Управление бюджетом ──────────────────────────────────────────────────
  String get budgetManagement => _isRu ? 'Управление бюджетом' : 'Budget Management';
  String get newCategoryLimit => _isRu ? 'Новый лимит для категории:' : 'New limit for category:';
  String get limitUpdated => _isRu ? 'Лимит категории обновлён' : 'Category limit updated';
  String get showAllCategories => _isRu ? 'Показать все' : 'Show all';
  String get budgetCategoriesTitle => _isRu ? 'Категории бюджета' : 'Budget Categories';
  String get deleteCategoryTitle => _isRu ? 'Удалить категорию?' : 'Delete Category?';
  String deleteCategoryContent(String title) =>
      _isRu ? '«$title» будет удалена из списка бюджета.' : '«$title» will be removed from the budget list.';
  String categoryDeleted(String title) => _isRu ? '«$title» удалена' : '«$title» deleted';
  String get categoryNameHint => _isRu ? 'Название категории' : 'Category name';
  String get iconColonLabel => _isRu ? 'Иконка:' : 'Icon:';
  String get addCategory => _isRu ? 'Добавить категорию' : 'Add Category';
  String categoryAdded(String title) => _isRu ? 'Категория «$title» добавлена' : 'Category «$title» added';
  String get limitLabel => _isRu ? 'Лимит' : 'Limit';
  String get categoriesCount => _isRu ? 'категорий' : 'categories';

  // ─── Финансовый рейтинг ───────────────────────────────────────────────────
  String get financialRating => _isRu ? 'Финансовый рейтинг' : 'Financial Rating';
  String get howRatingCalculated => _isRu ? 'Как считается рейтинг' : 'How rating is calculated';
  String get scoreLabelExcellent => _isRu ? 'Отличный результат' : 'Excellent Result';
  String get scoreLabelGood => _isRu ? 'Хороший результат' : 'Good Result';
  String get scoreLabelLow => _isRu ? 'Есть куда расти' : 'Room to Grow';
  String get budgetControl => _isRu ? 'Контроль бюджета' : 'Budget Control';
  String get budgetControlHint => _isRu ? 'Чем меньше трат от бюджета, тем выше балл' : 'The less you spend of your budget, the higher the score';
  String get goalProgress => _isRu ? 'Прогресс по целям' : 'Goal Progress';
  String get goalProgressHint => _isRu ? 'Средний процент выполнения всех целей' : 'Average completion percentage of all goals';
  String get activityScore => _isRu ? 'Активность записей' : 'Transaction Activity';
  String get activityHint => _isRu ? 'Максимум достигается при 50+ операциях' : 'Maximum reached at 50+ transactions';

  // ─── Достижения ───────────────────────────────────────────────────────────
  String get achievements => _isRu ? 'Достижения' : 'Achievements';
  String get tapBadgeForDetails => _isRu ? 'Нажми на бейдж, чтобы узнать подробнее' : 'Tap a badge to learn more';
  String get unlocked => _isRu ? 'Получено!' : 'Unlocked!';
  String get notUnlocked => _isRu ? 'Ещё не получено' : 'Not yet unlocked';
  String get conditionLabel => _isRu ? 'Условие' : 'Condition';
  String get understood => _isRu ? 'Понятно' : 'Got it';

  // ─── История по месяцам ───────────────────────────────────────────────────
  String get monthlyHistoryTitle => _isRu ? 'История по месяцам' : 'Monthly History';
  String get monthlyHistorySub => _isRu ? 'Доходы и расходы за последние 6 месяцев' : 'Income and expenses for the last 6 months';

  // ─── Настройки ────────────────────────────────────────────────────────────
  String get settingsTitle => _isRu ? 'Настройки' : 'Settings';
  String get sectionProfile => _isRu ? 'ПРОФИЛЬ' : 'PROFILE';
  String get sectionDemo => _isRu ? 'ДЕМО-ПРОФИЛЬ' : 'DEMO PROFILE';
  String get demoProfile => _isRu ? 'Профиль для демонстрации' : 'Demo profile';
  String get demoProfileLabel => _isRu ? 'Демо-профиль' : 'Demo profile';
  String get assistantTitle => _isRu ? 'Помощник' : 'Assistant';
  String get minimizeAssistant => _isRu ? 'Свернуть чат' : 'Minimize chat';
  String get sendMessage => _isRu ? 'Отправить сообщение' : 'Send message';
  String get askAssistant => _isRu ? 'Спросить помощника' : 'Ask the assistant';
  String get switchPersonaTitle => _isRu ? 'Сменить профиль?' : 'Switch profile?';
  String get switchPersonaWarning => _isRu
      ? 'Операции, цели и лимиты заменятся на вымышленные данные выбранного профиля.'
      : 'Transactions, goals and limits will be replaced with the selected profile’s fictional data.';
  String get switchAction => _isRu ? 'Сменить' : 'Switch';
  String get sectionAppearance => _isRu ? 'ВНЕШНИЙ ВИД' : 'APPEARANCE';
  String get sectionFinance => _isRu ? 'ФИНАНСЫ' : 'FINANCE';
  String get sectionLanguage => _isRu ? 'ЯЗЫК' : 'LANGUAGE';
  String get sectionNotifications => _isRu ? 'УВЕДОМЛЕНИЯ' : 'NOTIFICATIONS';
  String get sectionAbout => _isRu ? 'О ПРИЛОЖЕНИИ' : 'ABOUT';
  String get firstName => _isRu ? 'Имя' : 'First Name';
  String get lastName => _isRu ? 'Фамилия' : 'Last Name';
  String get university => _isRu ? 'Университет' : 'University';
  String get specialty => _isRu ? 'Специальность' : 'Major';
  String get studyYear => _isRu ? 'Курс обучения' : 'Year of Study';
  String studyYearLabel(int year) => _isRu ? '$year курс' : 'Year $year';
  String get email => _isRu ? 'Почта' : 'Email';
  String get darkTheme => _isRu ? 'Тёмная тема' : 'Dark Theme';
  String get lightTheme => _isRu ? 'Светлая тема' : 'Light Theme';
  String get darkThemeEnabled => _isRu ? 'Тёмная тема включена' : 'Dark theme enabled';
  String get lightThemeEnabled => _isRu ? 'Светлая тема включена' : 'Light theme enabled';
  String get currency => _isRu ? 'Валюта' : 'Currency';
  String get language => _isRu ? 'Язык' : 'Language';
  String get languageCurrent => _isRu ? '🇷🇺 Русский' : '🇬🇧 English';
  String get selectCurrency => _isRu ? 'Выберите валюту' : 'Select Currency';
  String get selectLanguage => _isRu ? 'Язык / Language' : 'Language';
  String get languageRussian => 'Русский';
  String get languageEnglish => 'English';
  String get recordReminder => _isRu ? 'Напоминание о необходимости обновления транзакций' : 'Reminder to update transactions';
  String get recordReminderSubTitle => _isRu ? 'Ежедневно около 21:00' : 'Daily around 9:00 PM';
  String get reminderUnavailable => _isRu
      ? 'Не удалось включить напоминание. Проверьте разрешение на уведомления в настройках устройства.'
      : 'Could not enable the reminder. Check notification permissions in your device settings.';
  String get budgetLimits => _isRu ? 'Лимиты бюджета' : 'Budget limits';
  String get budgetLimitsSubTitle => _isRu ? 'При приближении к концу лимита' : 'When approaching the limit';
  String get disclaimer => _isRu
      ? 'Учебная модель. Все операции и профили вымышленные, реальные данные клиентов не используются. '
        'Приложение не является финансовой консультацией и не рекомендует ценные бумаги, кредиты и другие финансовые продукты.'
      : 'Educational model. All transactions and profiles are fictional; no real customer data is used. '
        'This is not financial advice and does not recommend securities, loans or other financial products.';

  String currencyName(String code) {
    if (_isRu) {
      switch (code) {
        case 'RUB': return 'Рубль (₽)';
        case 'KZT': return 'Тенге (₸)';
        case 'USD': return 'Доллар (\$)';
        case 'EUR': return 'Евро (€)';
        case 'BYN': return 'Белорус. рубль (Br)';
        case 'CNY': return 'Юань (¥)';
        default: return 'Рубль (₽)';
      }
    } else {
      switch (code) {
        case 'RUB': return 'Ruble (₽)';
        case 'KZT': return 'Tenge (₸)';
        case 'USD': return 'Dollar (\$)';
        case 'EUR': return 'Euro (€)';
        case 'BYN': return 'Belarusian Ruble (Br)';
        case 'CNY': return 'Yuan (¥)';
        default: return 'Ruble (₽)';
      }
    }
  }

  List<Map<String, String>> get currencies {
    if (_isRu) {
      return [
        {'name': 'Рубль', 'full': 'Российские рубли', 'code': 'RUB', 'symbol': '₽'},
        {'name': 'Тенге', 'full': 'Казахстанские тенге', 'code': 'KZT', 'symbol': '₸'},
        {'name': 'Доллар', 'full': 'Доллары США', 'code': 'USD', 'symbol': '\$'},
        {'name': 'Евро', 'full': 'Евро', 'code': 'EUR', 'symbol': '€'},
        {'name': 'Бел. рубль', 'full': 'Белорусские рубли', 'code': 'BYN', 'symbol': 'Br'},
        {'name': 'Юань', 'full': 'Китайские юани', 'code': 'CNY', 'symbol': '¥'},
      ];
    } else {
      return [
        {'name': 'Ruble', 'full': 'Russian Rubles', 'code': 'RUB', 'symbol': '₽'},
        {'name': 'Tenge', 'full': 'Kazakhstani Tenge', 'code': 'KZT', 'symbol': '₸'},
        {'name': 'Dollar', 'full': 'US Dollars', 'code': 'USD', 'symbol': '\$'},
        {'name': 'Euro', 'full': 'Euro', 'code': 'EUR', 'symbol': '€'},
        {'name': 'Bel. Ruble', 'full': 'Belarusian Rubles', 'code': 'BYN', 'symbol': 'Br'},
        {'name': 'Yuan', 'full': 'Chinese Yuan', 'code': 'CNY', 'symbol': '¥'},
      ];
    }
  }

  // ─── Категории транзакций ─────────────────────────────────────────────────
  String categoryTitle(TransactionCategory cat) {
    if (_isRu) return cat.title;
    switch (cat) {
      case TransactionCategory.food: return 'Food & Cafes';
      case TransactionCategory.transport: return 'Transport';
      case TransactionCategory.education: return 'Education';
      case TransactionCategory.entertainment: return 'Entertainment';
      case TransactionCategory.shopping: return 'Shopping';
      case TransactionCategory.housing: return 'Housing';
      case TransactionCategory.health: return 'Health';
      case TransactionCategory.sport: return 'Sport';
      case TransactionCategory.beauty: return 'Beauty';
      case TransactionCategory.subscriptions: return 'Subscriptions';
      case TransactionCategory.pets: return 'Pets';
      case TransactionCategory.supermarket: return 'Supermarket';
      case TransactionCategory.gasStation: return 'Gas Station';
      case TransactionCategory.cafe: return 'Cafes & Restaurants';
      case TransactionCategory.delivery: return 'Food Delivery';
      case TransactionCategory.other: return 'Other';
      case TransactionCategory.scholarship: return 'Scholarship';
      case TransactionCategory.salary: return 'Part-time Job';
      case TransactionCategory.transfer: return 'Transfer';
      case TransactionCategory.freelance: return 'Freelance';
      case TransactionCategory.gift: return 'Gift';
      case TransactionCategory.cashback: return 'Cashback';
    }
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ru', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
