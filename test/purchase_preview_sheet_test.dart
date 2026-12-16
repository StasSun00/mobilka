import 'package:best_mobile_app_tb/features/home/widgets/purchase_preview_sheet.dart';
import 'package:best_mobile_app_tb/main.dart';
import 'package:best_mobile_app_tb/providers/finance_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting());
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<FinanceProvider> openPreview(
    WidgetTester tester, {
    bool english = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final provider = FinanceProvider();
    addTearDown(provider.dispose);
    provider.toggleLimitNotifications(false);
    if (english) {
      await provider.setLocale(const Locale('en'));
      await provider.setThemeMode(ThemeMode.dark);
      provider.setCurrency('USD');
    }
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: provider, child: const MyApp()),
    );
    await tester.pumpAndSettle();
    final button = find.text(
      english ? 'Check a purchase' : 'Проверить покупку',
    );
    await tester.scrollUntilVisible(
      button,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(PurchasePreviewSheet), findsOneWidget);
    return provider;
  }

  testWidgets('цена переносится в расход и сохраняется только по кнопке', (
    tester,
  ) async {
    final provider = await openPreview(tester);
    final count = provider.transactions.length;
    final review = find.text('Перейти к расходу');
    final button = find.widgetWithText(ElevatedButton, 'Перейти к расходу');
    expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '1 200,50');
    await tester.pumpAndSettle();
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.text('Новая операция'), findsOneWidget);
    expect(find.text('1200.50'), findsOneWidget);
    expect(provider.transactions, hasLength(count));
    final save = find.widgetWithText(ElevatedButton, 'Добавить');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(provider.transactions, hasLength(count + 1));
    final expense = provider.transactions.first;
    expect(expense.isExpense, isTrue);
    expect(expense.amount, 1200.50);
    expect(expense.title, 'Покупки');
  });

  testWidgets('в тёмной теме сумма в долларах конвертируется один раз', (
    tester,
  ) async {
    final provider = await openPreview(tester, english: true);
    final sheet = find.byType(PurchasePreviewSheet);
    expect(Theme.of(tester.element(sheet)).brightness, Brightness.dark);
    expect(find.text('Available funds'), findsOneWidget);
    provider.updateMonthlyBudget(
      provider.monthlyExpense + provider.convertToBase(20),
    );
    await tester.enterText(find.byType(TextField), '12.34');
    await tester.pumpAndSettle();
    expect(find.text(r'7.66 $'), findsOneWidget);
    final review = find.text('Review expense');
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.text('12.34'), findsOneWidget);
    final save = find.widgetWithText(ElevatedButton, 'Add');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      provider.convert(provider.transactions.first.amount),
      closeTo(12.34, 0.00001),
    );
    expect(provider.convert(provider.budgetRemaining), closeTo(7.66, 0.00001));
  });

  testWidgets('отмена в форме расхода не списывает деньги', (tester) async {
    final provider = await openPreview(tester);
    final before = provider.transactions;
    await tester.enterText(find.byType(TextField), '19,99');
    await tester.pumpAndSettle();
    final review = find.text('Перейти к расходу');
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.text('19.99'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Новая операция'), findsNothing);
    expect(provider.transactions, before);
  });

  testWidgets('расчёт и закрытие не меняют операции и баланс', (tester) async {
    final provider = await openPreview(tester);
    final before = provider.transactions;
    final balance = provider.totalBalance;
    final field = find.byType(TextField);
    await tester.enterText(field, '0');
    await tester.pumpAndSettle();
    expect(find.textContaining('Укажите цену'), findsOneWidget);
    await tester.enterText(field, '999999999,99');
    await tester.pumpAndSettle();
    expect(find.text('Не хватает свободных денег'), findsOneWidget);
    expect(find.textContaining('Укажите цену'), findsNothing);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(PurchasePreviewSheet), findsNothing);
    expect(provider.transactions, before);
    expect(provider.totalBalance, balance);
  });
}
