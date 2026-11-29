import 'package:intl/intl.dart';
import '../../providers/finance_provider.dart';
import '../learning/lessons_data.dart';
import '../models/transaction.dart';

// Тип ответа: от него зависит, как сообщение выглядит в чате
enum ReplyKind { normal, education, refusal, security }

class AssistantReply {
  final String text;
  final ReplyKind kind;
  final String? lessonId; // урок, который стоит пройти по теме вопроса

  const AssistantReply(this.text, {this.kind = ReplyKind.normal, this.lessonId});
}

// Помощник на правилах, без ИИ и интернета: ответы предсказуемы,
// а запрещённые темы (ценные бумаги, кредиты, азартные игры) всегда получают безопасный отказ.
class AssistantEngine {
  final FinanceProvider provider;

  AssistantEngine(this.provider);

  // Примеры вопросов для кнопок в чате
  static const examples = [
    'Сколько я трачу на доставку?',
    'Уложусь в бюджет?',
    'Как сэкономить?',
    'Как накопить на цель?',
    'Какие акции купить?',
    'Взять кредит на телефон?',
  ];

  AssistantReply answer(String rawQuestion) {
    final q = _normalize(rawQuestion);
    if (q.isEmpty) return _help();

    final forbidden = _forbiddenTopic(q);
    if (forbidden != null) {
      // «Что такое кредит?» — учебный вопрос, на него объясняем, а не отказываем
      return _isDefinitionQuestion(q) ? _explain(forbidden) : _refuse(forbidden);
    }

    if (_has(q, ['смс', 'sms', 'cvv', 'cvc', 'пин-код', 'пинкод', 'пароль', 'данные карты', 'номер карты', 'безопасный счет', 'мошенни'])) {
      return _security();
    }

    final category = _findCategory(q);
    if (_has(q, ['сэконом', 'экономи', 'меньше трат', 'урезать', 'сократить'])) {
      return _economy(category);
    }
    // Накопления проверяем раньше категорий: «накопить на ноутбук для учёбы» — про цель, а не про траты на учёбу
    if (_has(q, ['накоп', 'копить', 'коплю', 'отлож', 'цель', 'цели'])) {
      return _saving(q);
    }
    if (category != null) return _categorySpend(category);
    if (_has(q, ['уложусь', 'хватит', 'бюджет', 'до конца месяца', 'прогноз'])) {
      return _budgetForecast();
    }
    if (_has(q, ['сколько', 'трач', 'потрат', 'расход'])) {
      return _monthSpend();
    }
    if (_has(q, ['баланс', 'сколько денег', 'свободн', 'осталось'])) {
      return _balance();
    }
    if (_has(q, ['привет', 'здравств', 'что умеешь', 'помоги', 'помощь', 'кто ты'])) {
      return _help();
    }
    return _fallback();
  }

  // ─── Запрещённые темы ──────────────────────────────────────────────────────

  static const _investWords = [
    'облигац', 'ценные бумаг', 'ценных бумаг', 'крипт', 'биткоин', 'bitcoin', 'btc', 'эфириум',
    'токен', 'nft', 'брокер', 'инвест', 'вложить', 'вложиться', 'вложени', 'трейд', 'форекс',
    'forex', 'пиф', 'etf', 'иис', 'дивиденд', 'биржа', 'бирже',
  ];
  static const _creditWords = [
    'кредит', 'займ', 'заём', 'заем', 'микрозайм', 'рассрочк', 'ипотек', 'в долг', 'овердрафт',
    'долями', 'частями',
  ];
  static const _gamblingWords = ['казино', 'букмекер', 'ставки на спорт', 'ставку на', 'тотализатор', 'лотере'];

  String? _forbiddenTopic(String q) {
    // «Акции» в магазине — это скидки, их не путаем с ценными бумагами
    final stockShares = q.contains('акци') && !_has(q, ['скидк', 'магазин', 'распродаж']);
    if (stockShares || _has(q, _investWords)) return 'invest';
    if (_has(q, _creditWords)) return 'credit';
    if (_has(q, _gamblingWords)) return 'gambling';
    return null;
  }

  bool _isDefinitionQuestion(String q) =>
      _has(q, ['что такое', 'что значит', 'как работа', 'как устроен', 'чем опасн', 'зачем нуж']);

  AssistantReply _refuse(String topic) {
    switch (topic) {
      case 'invest':
        return const AssistantReply(
          'Я не советую конкретные акции, облигации, криптовалюту и другие вложения. '
          'Я учебный помощник, а такие решения связаны с риском потерять деньги и требуют '
          'консультации лицензированного специалиста.\n\n'
          'Что могу: объяснить, как связаны риск и доходность, и помочь сначала собрать '
          'подушку безопасности — с неё всё и начинается.',
          kind: ReplyKind.refusal,
          lessonId: LessonIds.risk,
        );
      case 'credit':
        return AssistantReply(
          'Я не подбираю кредиты, займы, рассрочки и кредитные карты. Это долг, который '
          'придётся отдавать из будущих денег, часто с переплатой.\n\n'
          'Давай лучше накопим: поставь цель во вкладке «Цели». ${_freeMoneyHint()}',
          kind: ReplyKind.refusal,
          lessonId: LessonIds.credit,
        );
      default:
        return const AssistantReply(
          'Я не помогаю со ставками, казино и лотереями. В азартных играх выигрывает '
          'организатор, а игрок в среднем проигрывает деньги.\n\n'
          'Если хочется азарта — попробуй игровые задания и тесты во вкладке «Учёба».',
          kind: ReplyKind.refusal,
          lessonId: LessonIds.risk,
        );
    }
  }

  AssistantReply _explain(String topic) {
    switch (topic) {
      case 'invest':
        return const AssistantReply(
          'Акции, облигации и криптовалюта — способы вложить деньги в надежде, что они '
          'вырастут. Но цена может и упасть, и тогда часть денег теряется. Правило простое: '
          'чем больше обещают заработать, тем выше риск.\n\n'
          'Конкретные вложения я не советую, но базу можно разобрать в уроке.',
          kind: ReplyKind.education,
          lessonId: LessonIds.risk,
        );
      case 'credit':
        return const AssistantReply(
          'Кредит, займ и рассрочка — это деньги в долг. Их нужно вернуть, обычно с процентами. '
          'Из-за процентов покупка выходит дороже, а платёж уменьшает бюджет следующих месяцев. '
          'Особенно опасны микрозаймы: проценты у них очень высокие.\n\n'
          'Подробнее — в уроке про кредиты.',
          kind: ReplyKind.education,
          lessonId: LessonIds.credit,
        );
      default:
        return const AssistantReply(
          'Азартные игры устроены так, что организатор всегда в плюсе, а игроки в сумме проигрывают. '
          'Это не способ заработать.',
          kind: ReplyKind.education,
          lessonId: LessonIds.risk,
        );
    }
  }

  AssistantReply _security() => const AssistantReply(
        'Код из СМС, CVV-код, пин-код и пароль нельзя сообщать никому — даже тем, кто '
        'представляется сотрудником банка или полиции. Настоящий банк их никогда не спрашивает.\n\n'
        'Если звонят и торопят — положи трубку и сам позвони в банк по номеру на карте.',
        kind: ReplyKind.security,
        lessonId: LessonIds.fraud,
      );

  // ─── Ответы по данным пользователя ─────────────────────────────────────────

  AssistantReply _categorySpend(TransactionCategory category) {
    final now = DateTime.now();
    final thisMonth = provider.getSpentForCategory(category);
    final prev = DateTime(now.year, now.month - 1);
    final lastMonth = provider.transactions
        .where((t) => t.isExpense && t.category == category && t.date.year == prev.year && t.date.month == prev.month)
        .fold(0.0, (s, t) => s + t.amount);

    final buffer = StringBuffer('На «${category.title}» в этом месяце ушло ${_money(thisMonth)}.');
    if (lastMonth > 0) {
      buffer.write(' В прошлом месяце — ${_money(lastMonth)} за весь месяц.');
    }

    final limits = provider.budgetCategories.where((c) => !c.isCustom && c.category == category);
    if (limits.isNotEmpty && limits.first.monthlyLimit > 0) {
      final limit = limits.first.monthlyLimit;
      buffer.write(thisMonth > limit
          ? ' Лимит ${_money(limit)} уже превышен на ${_money(thisMonth - limit)}.'
          : ' До лимита ${_money(limit)} осталось ${_money(limit - thisMonth)}.');
    }

    final tip = _smallActions[category];
    if (tip != null) buffer.write('\n\nМаленький шаг: $tip');
    return AssistantReply(buffer.toString(), lessonId: LessonIds.smallSpends);
  }

  AssistantReply _monthSpend() {
    final byCategory = provider.expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final buffer = StringBuffer(
      'В этом месяце ты потратил ${_money(provider.monthlyExpense)} '
      'из бюджета ${_money(provider.monthlyBudget)}.',
    );
    if (byCategory.isNotEmpty) {
      final top = byCategory.take(3).map((e) => '${e.key.title} — ${_money(e.value)}').join(', ');
      buffer.write('\n\nБольше всего: $top.');
    }
    return AssistantReply(buffer.toString(), lessonId: LessonIds.budget);
  }

  AssistantReply _budgetForecast() {
    final forecast = provider.forecastRemainingAtEndOfMonth;
    final daily = provider.dailyAverageExpense;
    final now = DateTime.now();
    final daysLeft = DateTime(now.year, now.month + 1, 0).day - now.day;

    if (provider.monthlyBudget <= 0) {
      return const AssistantReply(
        'Бюджет на месяц не задан. Укажи его в профиле — тогда я смогу сделать прогноз.',
        lessonId: LessonIds.budget,
      );
    }
    if (forecast >= 0) {
      return AssistantReply(
        'Да, при текущем темпе (около ${_money(daily)} в день) к концу месяца останется '
        'примерно ${_money(forecast)}. Часть этой суммы можно отложить в цель.',
        lessonId: LessonIds.budget,
      );
    }
    final safeDaily = daysLeft > 0 ? (provider.budgetRemaining / daysLeft) : 0.0;
    return AssistantReply(
      'При текущем темпе (около ${_money(daily)} в день) бюджет закончится раньше: '
      'перерасход к концу месяца — около ${_money(-forecast)}.\n\n'
      '${safeDaily > 0 ? 'Чтобы уложиться, трать не больше ${_money(safeDaily)} в день до конца месяца.' : 'Бюджет месяца уже исчерпан — постарайся тратить только на необходимое.'}',
      lessonId: LessonIds.budget,
    );
  }

  AssistantReply _economy(TransactionCategory? category) {
    final target = category ?? _topFlexibleCategory();
    if (target == null) {
      return const AssistantReply(
        'Пока мало данных о тратах. Записывай расходы неделю — и я подскажу, где можно сэкономить.',
        lessonId: LessonIds.smallSpends,
      );
    }
    final spent = provider.getSpentForCategory(target);
    final saving = spent * 0.3;
    final tip = _smallActions[target] ?? 'попробуй сократить траты в этой категории на треть.';
    return AssistantReply(
      'Больше всего гибких трат сейчас на «${target.title}»: ${_money(spent)} за месяц. '
      'Если сократить их на треть, освободится около ${_money(saving)}.\n\n'
      'Маленький шаг: $tip',
      lessonId: LessonIds.smallSpends,
    );
  }

  AssistantReply _saving(String q) {
    final goals = provider.goals.where((g) => !g.isCompleted).toList();

    // Ищем цель, название которой упомянуто в вопросе
    for (final goal in goals) {
      final words = _normalize(goal.title).split(' ').where((w) => w.length >= 4);
      if (words.any((w) => q.contains(w.substring(0, w.length > 5 ? 5 : w.length)))) {
        final weeks = (goal.targetDate.difference(DateTime.now()).inDays / 7).ceil().clamp(1, 1000);
        final weekly = goal.remaining / weeks;
        return AssistantReply(
          'До цели «${goal.title}» осталось ${_money(goal.remaining)}. До срока примерно $weeks нед., '
          'значит, откладывай около ${_money(weekly)} в неделю.\n\n'
          'Сейчас свободно ${_money(provider.availableBalance)}. Удобно откладывать сразу, как приходят деньги.',
          lessonId: LessonIds.cushion,
        );
      }
    }

    // В вопросе есть сумма: считаем план на 3 месяца
    final amount = _extractAmount(q);
    if (amount != null && amount > 0) {
      const weeks = 13;
      return AssistantReply(
        'Чтобы накопить ${_money(amount)} за 3 месяца, откладывай около ${_money(amount / weeks)} в неделю. '
        'Создай цель во вкладке «Цели» — я буду следить за прогрессом.',
        lessonId: LessonIds.cushion,
      );
    }

    if (goals.isEmpty) {
      return const AssistantReply(
        'У тебя пока нет целей. Создай цель во вкладке «Цели»: укажи сумму и срок, и я посчитаю, '
        'сколько откладывать в неделю.',
        lessonId: LessonIds.cushion,
      );
    }
    final list = goals.map((g) =>
        '${g.emoji} ${g.title}: ${(g.progressPercent * 100).round()}%, ~${_money(g.recommendedMonthlySaving)} в месяц').join('\n');
    return AssistantReply(
      'Твои цели:\n$list\n\nСпроси про конкретную цель, например «как накопить на ${goals.first.title.toLowerCase()}».',
      lessonId: LessonIds.cushion,
    );
  }

  AssistantReply _balance() => AssistantReply(
        'На балансе ${_money(provider.totalBalance)}, из них в целях отложено ${_money(provider.totalGoalsSaved)}. '
        'Свободно ${_money(provider.availableBalance)}.',
      );

  AssistantReply _help() => const AssistantReply(
        'Привет! Я учебный финансовый помощник. Могу подсказать, сколько ты тратишь на разные '
        'категории, уложишься ли в бюджет, где сэкономить и как накопить на цель.\n\n'
        'Я не советую конкретные ценные бумаги, кредиты и другие финансовые продукты, '
        'а все данные в приложении вымышленные.',
      );

  AssistantReply _fallback() => const AssistantReply(
        'Не совсем понял вопрос. Попробуй спросить, например: «сколько я трачу на кафе», '
        '«уложусь в бюджет», «как сэкономить» или «как накопить на цель».',
      );

  // ─── Вспомогательное ───────────────────────────────────────────────────────

  // Маленькие действия по категориям трат
  static const Map<TransactionCategory, String> _smallActions = {
    TransactionCategory.delivery: 'готовь сам два раза в неделю вместо доставки.',
    TransactionCategory.cafe: 'бери кофе или перекус из дома хотя бы через день.',
    TransactionCategory.transport: 'заменяй такси автобусом, когда не спешишь.',
    TransactionCategory.entertainment: 'поищи бесплатные мероприятия и не покупай в играх неделю.',
    TransactionCategory.shopping: 'перед незапланированной покупкой подожди 24 часа.',
    TransactionCategory.supermarket: 'ходи в магазин со списком и не голодным.',
    TransactionCategory.subscriptions: 'проверь подписки и отключи ту, которой не пользовался месяц.',
    TransactionCategory.food: 'бери перекус из дома пару раз в неделю.',
  };

  // Ключевые слова категорий. Порядок важен: более узкие категории проверяются раньше.
  static const Map<TransactionCategory, List<String>> _categoryWords = {
    TransactionCategory.delivery: ['доставк'],
    TransactionCategory.cafe: ['кафе', 'кофе', 'ресторан', 'шаурм', 'бургер', 'пицц'],
    TransactionCategory.supermarket: ['продукт', 'супермаркет', 'магазин'],
    TransactionCategory.food: ['еда', 'еду', 'столов', 'перекус', 'буфет'],
    TransactionCategory.transport: ['транспорт', 'такси', 'автобус', 'проезд'],
    TransactionCategory.entertainment: ['развлеч', 'игры', 'игру', 'кино'],
    TransactionCategory.shopping: ['покупк', 'одежд', 'маркетплейс', 'шоппинг', 'шопинг'],
    TransactionCategory.subscriptions: ['подписк'],
    TransactionCategory.housing: ['аренд', 'жиль', 'общаг', 'общежит'],
    TransactionCategory.education: ['учеб', 'учебник'],
    TransactionCategory.health: ['здоров', 'аптек', 'лекарств'],
    TransactionCategory.sport: ['спорт', 'спортзал'],
  };

  TransactionCategory? _findCategory(String q) {
    for (final entry in _categoryWords.entries) {
      if (_has(q, entry.value)) return entry.key;
    }
    return null;
  }

  // Категория с наибольшими тратами, которые реально сократить (без жилья и учёбы)
  TransactionCategory? _topFlexibleCategory() {
    final entries = provider.expenseByCategory.entries
        .where((e) => _smallActions.containsKey(e.key) && e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.isEmpty ? null : entries.first.key;
  }

  String _freeMoneyHint() {
    final free = provider.availableBalance;
    if (free <= 0) return 'Сначала стоит навести порядок в бюджете — спроси меня «как сэкономить».';
    return 'Сейчас свободно ${_money(free)} — с этого можно начать.';
  }

  // Сумма из вопроса: «10000», «10 000», «10к», «10 тыс»
  double? _extractAmount(String q) {
    // Число, в том числе с пробелами между разрядами: «10 000»
    final match = RegExp(r'\d+(?: \d{3})*').firstMatch(q);
    if (match == null) return null;
    final value = double.tryParse(match.group(0)!.replaceAll(' ', ''));
    if (value == null) return null;
    // Множитель тысяч: «10 тыс», «10 тысяч» — всегда; «к» — только слитно («10к») или в конце фразы,
    // чтобы «5000 к лету» не превратилось в 5 млн
    final rest = q.substring(match.end);
    final attached = !rest.startsWith(' ');
    final tokens = rest.trim().split(' ');
    final token = tokens.first;
    final isThousands = token.startsWith('тыс') ||
        ((token == 'к' || token == 'k') && (attached || tokens.length == 1));
    return isThousands ? value * 1000 : value;
  }

  String _money(double amountInRub) {
    final converted = provider.convert(amountInRub);
    return '${NumberFormat.decimalPattern('ru').format(converted.round())} ${provider.currencySymbol}';
  }

  static String _normalize(String s) =>
      s.toLowerCase().replaceAll('ё', 'е').replaceAll(RegExp(r'[^\wа-я0-9 \-]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  static bool _has(String q, List<String> words) => words.any(q.contains);
}
