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

  Future<FinanceProvider> openPreview(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final provider = FinanceProvider();
    addTearDown(provider.dispose);
    provider.toggleLimitNotifications(false);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: provider, child: const MyApp()),
    );
    await tester.pumpAndSettle();
    final button = find.text('Проверить покупку');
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
