// Демо-профиль пользователя. От профиля зависят вымышленная история операций,
// цели, лимиты и (на следующих этапах) тексты подсказок.
enum Persona { college, student, workingStudent }

extension PersonaInfo on Persona {
  String get emoji {
    switch (this) {
      case Persona.college:
        return '🎒';
      case Persona.student:
        return '🎓';
      case Persona.workingStudent:
        return '💼';
    }
  }

  String title(bool isRu) {
    switch (this) {
      case Persona.college:
        return isRu ? 'Студент колледжа' : 'College student';
      case Persona.student:
        return isRu ? 'Студент на стипендии' : 'Student on scholarship';
      case Persona.workingStudent:
        return isRu ? 'Студент с подработкой' : 'Working student';
    }
  }

  String description(bool isRu) {
    switch (this) {
      case Persona.college:
        return isRu
            ? '16 лет, живёт с родителями, карманные деньги ~5 500 ₽ в месяц'
            : '16 y.o., lives with parents, ~5,500 ₽ pocket money a month';
      case Persona.student:
        return isRu
            ? 'Живёт в общежитии, стипендия и помощь родителей ~17 000 ₽'
            : 'Lives in a dorm, scholarship and parents’ help ~17,000 ₽';
      case Persona.workingStudent:
        return isRu
            ? 'Снимает комнату, работает бариста, доход ~33 000 ₽'
            : 'Rents a room, works as a barista, income ~33,000 ₽';
    }
  }
}
