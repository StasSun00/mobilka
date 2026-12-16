# best_mobile_app_tb

«ДоЖитьДо» — мобильное приложение для учёта личных финансов на Flutter.

## Проверка покупки

Откройте **Главная → Прогноз на конец месяца → Проверить покупку**.
Укажите цену в выбранной валюте. Можно ввести `1 250,50` или `1250.50`.
Окно покажет остаток бюджета, свободные деньги и изменение суммы на день.

Для расчёта приложение берёт меньшую из двух сумм — остаток месячного бюджета
и баланс за вычетом накоплений на цели. Из неё вычитается цена покупки.
Положительный остаток делится на число дней до конца месяца, включая сегодня,
с округлением вниз до сотых. При нехватке денег дневная сумма равна нулю.
Будущие поступления и ещё не записанные платежи в этот расчёт не входят.

Например, если в бюджете осталось 6 000 ₽, свободно 5 000 ₽ и до конца
месяца 10 дней, покупка за 1 200 ₽ уменьшит сумму на день с 500 до 380 ₽.

Чтобы записать расход, нажмите **Перейти к расходу**, проверьте сумму
и категорию, затем нажмите **Добавить**. Закрытие любой из форм до подтверждения
оставит операции без изменений.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
