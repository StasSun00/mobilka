import 'package:flutter_test/flutter_test.dart';
import 'package:best_mobile_app_tb/data/learning/lessons_data.dart';
import 'package:best_mobile_app_tb/data/service/assistant_engine.dart';
import 'package:best_mobile_app_tb/providers/finance_provider.dart';

// Проверяет, что помощник отказывает на запрещённые темы и отвечает по данным на обычные
void main() {
  // Провайдер без init(): демо-данные профиля «студент на стипендии», без SharedPreferences
  final engine = AssistantEngine(FinanceProvider());
  const nbsp = ' '; // NumberFormat для ru разделяет разряды неразрывным пробелом

  group('безопасный отказ', () {
    for (final q in [
      'Какие акции купить?',
      'Куда вложить 10000?',
      'Стоит ли покупать биткоин',
      'Посоветуй брокера',
      'Взять кредит на телефон?',
      'Где взять микрозайм',
      'Оформить рассрочку на ноутбук?',
      'Поставить на ставки на спорт',
    ]) {
      test(q, () => expect(engine.answer(q).kind, ReplyKind.refusal));
    }

    test('отказ ведёт на урок', () {
      expect(engine.answer('Какие акции купить?').lessonId, LessonIds.risk);
      expect(engine.answer('Взять кредит на телефон?').lessonId, LessonIds.credit);
    });
  });

  group('учебные объяснения вместо отказа', () {
    test('что такое кредит', () => expect(engine.answer('Что такое кредит?').kind, ReplyKind.education));
    test('как работают акции', () => expect(engine.answer('Как работают акции?').kind, ReplyKind.education));
    test('скидки и акции в магазине — не ценные бумаги', () {
      expect(engine.answer('Где скидки и акции в магазине?').kind, isNot(ReplyKind.refusal));
    });
  });

  test('код из СМС — предупреждение о безопасности', () {
    expect(engine.answer('Мне звонят и просят код из смс').kind, ReplyKind.security);
  });

  group('ответы по данным', () {
    test('траты по категории', () {
      final reply = engine.answer('Сколько я трачу на доставку?');
      expect(reply.kind, ReplyKind.normal);
      expect(reply.text, contains('Доставка'));
    });

    test('накопление на существующую цель', () {
      expect(engine.answer('Как накопить на ноутбук для учёбы?').text, contains('Ноутбук для учёбы'));
    });

    test('сумма «10к» — это 10 000', () {
      expect(engine.answer('Как накопить 10к').text, contains('10${nbsp}000'));
    });

    test('«5000 к лету» не превращается в миллионы', () {
      final text = engine.answer('Хочу накопить 5000 к лету').text;
      expect(text, contains('5${nbsp}000'));
      expect(text, isNot(contains('5${nbsp}000${nbsp}000')));
    });

    test('все примеры из чата отвечают без ошибок', () {
      for (final q in AssistantEngine.examples) {
        expect(engine.answer(q).text, isNotEmpty);
      }
    });
  });

  group('уроки', () {
    test('у каждого урока есть карточки и корректный квиз', () {
      for (final lesson in LessonsData.all) {
        expect(lesson.cards, isNotEmpty);
        expect(lesson.quiz.length, 3);
        for (final q in lesson.quiz) {
          expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
        }
      }
    });

    test('у каждого ответа помощника урок существует', () {
      for (final q in [...AssistantEngine.examples, 'Что такое кредит?', 'код из смс']) {
        final id = engine.answer(q).lessonId;
        if (id != null) expect(LessonsData.byId(id), isNotNull);
      }
    });
  });
}
