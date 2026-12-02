import 'dart:math';
import 'package:intl/intl.dart';
import '../../providers/finance_provider.dart';
import '../learning/challenges_data.dart';
import '../learning/lessons_data.dart';
import '../models/financial_tip.dart';
import '../models/goal.dart';
import '../models/persona.dart';
import '../models/transaction.dart';

// Строит ленту подсказок по вымышленным операциям. Каждая подсказка:
// что видно в данных → маленький шаг → почему это поможет (с цифрами).
// Набор подсказок зависит от профиля пользователя.
class TipsEngine {
  final FinanceProvider p;

  TipsEngine(this.p);

  static const _maxTips = 7;

  // Категории, где траты реально сократить, и маленькие шаги для них
  static const Map<TransactionCategory, String> smallActions = {
    TransactionCategory.delivery: 'Готовь сам два раза в неделю вместо доставки.',
    TransactionCategory.cafe: 'Бери кофе или перекус из дома хотя бы через день.',
    TransactionCategory.transport: 'Заменяй такси автобусом, когда не спешишь.',
    TransactionCategory.entertainment: 'Неделю не покупай ничего в играх и поищи бесплатные развлечения.',
    TransactionCategory.shopping: 'Перед незапланированной покупкой подожди 24 часа.',
    TransactionCategory.supermarket: 'Ходи в магазин со списком покупок.',
    TransactionCategory.subscriptions: 'Отключи подписку, которой не пользовался месяц.',
    TransactionCategory.food: 'Бери перекус из дома пару раз в неделю.',
  };

  // Задание, подходящее к категории
  static const Map<TransactionCategory, String> _categoryChallenge = {
    TransactionCategory.delivery: ChallengeIds.noDelivery,
    TransactionCategory.cafe: ChallengeIds.noCafe,
    TransactionCategory.entertainment: ChallengeIds.noGames,
    TransactionCategory.shopping: ChallengeIds.noShopping,
  };

  List<FinancialTip> build() {
    final growth = _categoryGrowthTips();
    final tips = <FinancialTip>[
      ..._budgetTips(),
      ...growth,
      // Категорию из подсказки о росте трат второй раз не показываем
      ..._limitTips(exclude: _growthCategory),
      ..._personaTips(),
      ..._goalTips(),
      ..._learningTips(),
    ];
    return tips.take(_maxTips).toList();
  }

  TransactionCategory? _growthCategory;

  // ─── Бюджет месяца ─────────────────────────────────────────────────────────

  List<FinancialTip> _budgetTips() {
    if (p.monthlyBudget <= 0) return [];
    final now = DateTime.now();
    final daysLeft = max(1, DateTime(now.year, now.month + 1, 0).day - now.day);
    final forecast = p.forecastRemainingAtEndOfMonth;
    final usedPct = (p.budgetUsedPercent * 100).round();

    if (forecast < 0) {
      final safeDaily = max(0.0, p.budgetRemaining / daysLeft);
      return [
        FinancialTip(
          icon: '🔴',
          title: 'Бюджет закончится раньше месяца',
          detail: 'Потрачено $usedPct% бюджета. При текущем темпе перерасход к концу месяца — ${_m(-forecast)}.',
          action: safeDaily > 0
              ? 'Трать не больше ${_m(safeDaily)} в день до конца месяца.'
              : 'Бюджет исчерпан: до конца месяца — только необходимое.',
          why: 'Сейчас ты тратишь в среднем ${_m(p.dailyAverageExpense)} в день, а на оставшиеся '
              '$daysLeft дн. в бюджете ${_m(max(0, p.budgetRemaining))}.',
          lessonId: LessonIds.budget,
          category: TipCategory.warning,
          actionLabel: 'Изменить бюджет',
          actionRoute: 'profile',
        ),
      ];
    }
    if (p.budgetUsedPercent > 0.7) {
      return [
        FinancialTip(
          icon: '⚠️',
          title: 'Потрачено $usedPct% бюджета',
          detail: 'До конца месяца $daysLeft дн., в бюджете осталось ${_m(p.budgetRemaining)}.',
          action: 'Трать не больше ${_m(p.budgetRemaining / daysLeft)} в день.',
          why: 'Если держать этот лимит, месяц закончится без перерасхода, а остаток можно отложить в цель.',
          lessonId: LessonIds.budget,
          category: TipCategory.warning,
        ),
      ];
    }
    return [];
  }

  // ─── Рост трат в категории ─────────────────────────────────────────────────

  List<FinancialTip> _categoryGrowthTips() {
    final now = DateTime.now();
    final prev = DateTime(now.year, now.month - 1);
    final prevDays = DateTime(prev.year, prev.month + 1, 0).day;
    final share = min(1.0, now.day / prevDays); // какая часть прошлого месяца прошла «к этому дню»

    TransactionCategory? best;
    double bestRatio = 0;
    double bestNow = 0;
    double bestPrev = 0;
    for (final cat in smallActions.keys) {
      final spentNow = p.getSpentForCategory(cat);
      if (spentNow < 300) continue;
      final spentPrev = _spentInMonth(cat, prev) * share;
      final ratio = spentPrev > 0 ? spentNow / spentPrev : 2.0;
      if (ratio > bestRatio) {
        best = cat;
        bestRatio = ratio;
        bestNow = spentNow;
        bestPrev = spentPrev;
      }
    }
    if (best == null) return [];
    _growthCategory = best;

    final growing = bestRatio >= 1.2 && bestPrev > 0;
    final saving = bestNow * 0.3;
    return [
      FinancialTip(
        icon: growing ? '📈' : '💡',
        title: growing
            ? '«${best.title}»: траты выросли на ${((bestRatio - 1) * 100).round()}%'
            : 'Где можно сэкономить: «${best.title}»',
        detail: growing
            ? 'За ${now.day} дн. этого месяца — ${_m(bestNow)}, а к этому дню прошлого месяца было ${_m(bestPrev)}.'
            : 'В этом месяце на «${best.title}» ушло ${_m(bestNow)} — это одна из самых гибких категорий.',
        action: smallActions[best],
        why: 'Если сократить эти траты на треть, освободится около ${_m(saving)} в месяц — '
            'их можно отложить в цель.',
        lessonId: LessonIds.smallSpends,
        challengeId: _categoryChallenge[best],
        category: growing ? TipCategory.warning : TipCategory.info,
        actionLabel: 'Аналитика',
        actionRoute: 'analytics',
      ),
    ];
  }

  // ─── Превышенные лимиты ────────────────────────────────────────────────────

  List<FinancialTip> _limitTips({TransactionCategory? exclude}) {
    final over = p.budgetCategories
        .where((c) =>
            c.monthlyLimit > 0 &&
            (c.isCustom || c.category != exclude) &&
            p.getSpentForBudgetCategory(c) > c.monthlyLimit)
        .toList()
      ..sort((a, b) => (p.getSpentForBudgetCategory(b) - b.monthlyLimit)
          .compareTo(p.getSpentForBudgetCategory(a) - a.monthlyLimit));

    return over.take(1).map((cat) {
      final spent = p.getSpentForBudgetCategory(cat);
      return FinancialTip(
        icon: '🚫',
        title: 'Превышен лимит: ${cat.title}',
        detail: 'Потрачено ${_m(spent)} из ${_m(cat.monthlyLimit)} — на ${_m(spent - cat.monthlyLimit)} больше плана.',
        action: smallActions[cat.category] ?? 'До конца месяца постарайся не тратить в этой категории.',
        why: 'Лимит — это твой собственный план. Если его постоянно превышать, стоит либо сократить траты, '
            'либо честно пересмотреть лимит.',
        lessonId: LessonIds.budget,
        challengeId: _categoryChallenge[cat.category],
        category: TipCategory.warning,
        actionLabel: 'Изменить лимит',
        actionRoute: 'profile',
      );
    }).toList();
  }

  // ─── Подсказки под профиль ─────────────────────────────────────────────────

  List<FinancialTip> _personaTips() {
    final income = p.monthlyIncome;
    switch (p.persona) {
      case Persona.college:
        if (income <= 0) return [];
        return [
          FinancialTip(
            icon: '🎒',
            title: 'Сначала заплати себе',
            detail: 'В этом месяце пришло ${_m(income)} карманных и подарков.',
            action: 'Сразу отложи 10% — ${_m(income * 0.1)} — в цель, а тратить начинай с остального.',
            why: 'То, что отложено сразу, не потратится на мелочи. За год так набирается '
                '${_m(income * 0.1 * 12)} — хватит на хорошие наушники или подарок близким.',
            lessonId: LessonIds.budget,
            challengeId: ChallengeIds.save500,
            category: TipCategory.goal,
            actionLabel: 'К целям',
            actionRoute: 'goals',
          ),
        ];
      case Persona.student:
        if (income <= 0) return [];
        return [
          FinancialTip(
            icon: '🎓',
            title: 'Раздели доход по правилу 50/30/20',
            detail: 'Доход этого месяца — ${_m(income)} (стипендия и помощь родителей).',
            action: 'Необходимое — до ${_m(income * 0.5)}, желания — до ${_m(income * 0.3)}, '
                'накопления — ${_m(income * 0.2)}.',
            why: 'Стипендия приходит раз в месяц, и без плана её легко потратить за пару недель. '
                'Готовые рамки помогают дотянуть до следующей выплаты.',
            lessonId: LessonIds.budget,
            category: TipCategory.info,
          ),
        ];
      case Persona.workingStudent:
        return [_cushionTip()];
    }
  }

  FinancialTip _cushionTip() {
    final now = DateTime.now();
    final prev = DateTime(now.year, now.month - 1);
    final monthlyExpense = p.transactions
        .where((t) => t.isExpense && t.date.year == prev.year && t.date.month == prev.month)
        .fold(0.0, (s, t) => s + t.amount);
    final target = monthlyExpense * 3;
    Goal? cushion;
    for (final g in p.goals) {
      if (g.title.toLowerCase().contains('подушк')) cushion = g;
    }
    final saved = cushion?.currentAmount ?? 0;
    final months = monthlyExpense > 0 ? saved / monthlyExpense : 0.0;

    return FinancialTip(
      icon: '🛟',
      title: cushion == null
          ? 'Заведи подушку безопасности'
          : 'Подушка покрывает ${months.toStringAsFixed(1)} мес. расходов',
      detail: 'Твои расходы — около ${_m(monthlyExpense)} в месяц. Ориентир подушки — 3 месяца, то есть ${_m(target)}.',
      action: cushion == null
          ? 'Создай цель «Подушка безопасности» и откладывай 10% с каждой зарплаты.'
          : 'Откладывай 10% с каждой зарплаты, пока подушка не дойдёт до 3 месяцев.',
      why: 'Подработка может пропасть, а аренду платить нужно. Подушка позволяет пережить трудный месяц без долгов.',
      lessonId: LessonIds.cushion,
      category: TipCategory.goal,
      actionLabel: 'К целям',
      actionRoute: 'goals',
    );
  }

  // ─── Цели ──────────────────────────────────────────────────────────────────

  List<FinancialTip> _goalTips() {
    final tips = <FinancialTip>[];
    final freeWeekly = p.freeMoneyPerWeek;
    for (final goal in p.goals.where((g) => !g.isCompleted)) {
      final weekly = goal.weeklyAmount;
      final percent = (goal.progressPercent * 100).round();
      if (weekly > freeWeekly) {
        final canReschedule = goal.suggestedDeadline(freeWeekly) != null;
        tips.add(FinancialTip(
          icon: '🎯',
          title: '${goal.title}: план не по силам',
          detail: 'Чтобы успеть к сроку, нужно откладывать ${_m(weekly)} в неделю, '
              'а свободных денег у тебя около ${_m(max(0, freeWeekly))} в неделю.',
          action: canReschedule
              ? 'Открой цель и перенеси срок — приложение подскажет реальную дату.'
              : 'Посмотри в аналитике, на что уходит больше всего денег, и выбери одну трату, которую можно сократить.',
          why: canReschedule
              ? 'При более позднем сроке еженедельный взнос будет меньше.'
              : 'В прошлом месяце расходы были не ниже доходов. Чтобы начать копить, нужен свободный остаток.',
          lessonId: LessonIds.cushion,
          category: TipCategory.warning,
          actionLabel: canReschedule ? 'К целям' : 'Разобрать расходы',
          actionRoute: canReschedule ? 'goals' : 'analytics',
        ));
      } else {
        tips.add(FinancialTip(
          icon: goal.emoji,
          title: '${goal.title}: $percent%',
          detail: 'Осталось ${_m(goal.remaining)}, до срока ${goal.weeksLeft} нед.',
          action: 'Отложи ${_m(weekly)} на этой неделе.',
          why: 'Это ${(weekly / max(1, freeWeekly) * 100).round()}% твоих свободных денег за неделю — '
              'по силам, если откладывать сразу после поступления.',
          lessonId: LessonIds.cushion,
          challengeId: p.contributions.isEmpty ? ChallengeIds.save500 : null,
          category: TipCategory.goal,
          actionLabel: 'К целям',
          actionRoute: 'goals',
        ));
      }
    }
    return tips.take(2).toList();
  }

  // ─── Обучение ──────────────────────────────────────────────────────────────

  List<FinancialTip> _learningTips() {
    if (p.passedLessonsCount == 0) {
      return const [
        FinancialTip(
          icon: '📘',
          title: 'Начни с урока про бюджет',
          detail: '3 минуты и тест из трёх вопросов.',
          action: 'Пройди урок «Бюджет по правилу 50/30/20».',
          why: 'Бюджет — основа всех остальных советов: без него непонятно, сколько можно тратить и сколько копить.',
          lessonId: LessonIds.budget,
          category: TipCategory.info,
        ),
      ];
    }
    final fraud = LessonsData.byId(LessonIds.fraud)!;
    if (!p.isLessonPassed(fraud)) {
      return const [
        FinancialTip(
          icon: '🔒',
          title: 'Проверь себя: мошенники',
          detail: 'Молодёжь — частая цель телефонных мошенников.',
          action: 'Пройди урок «Мошенники и безопасность».',
          why: 'Достаточно запомнить одно правило — код из СМС не сообщают никому, — чтобы защититься от большинства схем.',
          lessonId: LessonIds.fraud,
          challengeId: ChallengeIds.lessonFraud,
          category: TipCategory.info,
        ),
      ];
    }
    return [];
  }

  // ─── Вспомогательное ───────────────────────────────────────────────────────

  double _spentInMonth(TransactionCategory cat, DateTime month) => p.transactions
      .where((t) => t.isExpense && t.category == cat && t.date.year == month.year && t.date.month == month.month)
      .fold(0.0, (s, t) => s + t.amount);

  String _m(double rub) =>
      '${NumberFormat.decimalPattern('ru').format(p.convert(rub).round())} ${p.currencySymbol}';
}
