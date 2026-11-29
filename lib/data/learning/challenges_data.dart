import '../models/challenge.dart';
import '../models/transaction.dart';
import 'lessons_data.dart';

// Идентификаторы заданий: на них ссылаются подсказки
class ChallengeIds {
  static const noDelivery = 'no_delivery';
  static const noCafe = 'no_cafe';
  static const noGames = 'no_games';
  static const noShopping = 'no_shopping';
  static const logDays = 'log_days';
  static const save500 = 'save_500';
  static const lessonCredit = 'lesson_credit';
  static const lessonFraud = 'lesson_fraud';
}

class ChallengesData {
  static Challenge? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  static const List<Challenge> all = [
    Challenge(
      id: ChallengeIds.noDelivery,
      emoji: '🍳',
      title: 'Неделя без доставки',
      description: '7 дней не заказывать доставку еды. Готовь сам — это дешевле в 2–3 раза.',
      type: ChallengeType.noCategory,
      category: TransactionCategory.delivery,
      days: 7,
      xp: 50,
    ),
    Challenge(
      id: ChallengeIds.noCafe,
      emoji: '☕',
      title: '5 дней без кафе',
      description: '5 дней без кофе навынос и перекусов в кафе. Бери еду и напитки из дома.',
      type: ChallengeType.noCategory,
      category: TransactionCategory.cafe,
      days: 5,
      xp: 40,
    ),
    Challenge(
      id: ChallengeIds.noGames,
      emoji: '🎮',
      title: 'Неделя без покупок в играх',
      description: '7 дней без трат на игры и развлечения. Попробуй бесплатные занятия.',
      type: ChallengeType.noCategory,
      category: TransactionCategory.entertainment,
      days: 7,
      xp: 50,
    ),
    Challenge(
      id: ChallengeIds.noShopping,
      emoji: '🛍️',
      title: 'Неделя без импульсных покупок',
      description: '7 дней без покупок одежды и на маркетплейсах. Помни про правило 24 часов.',
      type: ChallengeType.noCategory,
      category: TransactionCategory.shopping,
      days: 7,
      xp: 50,
    ),
    Challenge(
      id: ChallengeIds.logDays,
      emoji: '📝',
      title: 'Дневник трат',
      description: 'Записывай траты в приложение 5 разных дней. Так видно, куда уходят деньги.',
      type: ChallengeType.logDays,
      days: 5,
      xp: 40,
    ),
    Challenge(
      id: ChallengeIds.save500,
      emoji: '🐷',
      title: 'Первые 500 ₽ в копилку',
      description: 'Отложи в любую цель 500 ₽. Маленький шаг, с которого начинается привычка копить.',
      type: ChallengeType.saveToGoal,
      amount: 500,
      xp: 30,
    ),
    Challenge(
      id: ChallengeIds.lessonCredit,
      emoji: '⚠️',
      title: 'Разберись с кредитами',
      description: 'Пройди урок «Кредиты и долги» и сдай тест.',
      type: ChallengeType.passLesson,
      lessonId: LessonIds.credit,
      xp: 20,
    ),
    Challenge(
      id: ChallengeIds.lessonFraud,
      emoji: '🔒',
      title: 'Защитись от мошенников',
      description: 'Пройди урок «Мошенники и безопасность» и сдай тест.',
      type: ChallengeType.passLesson,
      lessonId: LessonIds.fraud,
      xp: 20,
    ),
  ];
}
