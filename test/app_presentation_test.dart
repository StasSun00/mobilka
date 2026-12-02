import 'package:best_mobile_app_tb/core/theme/app_palette.dart';
import 'package:best_mobile_app_tb/features/assistant/screens/assistant_screen.dart';
import 'package:best_mobile_app_tb/features/home/screens/home_screen.dart';
import 'package:best_mobile_app_tb/features/profile/screens/profile_settings_screen.dart';
import 'package:best_mobile_app_tb/main.dart';
import 'package:best_mobile_app_tb/providers/finance_provider.dart';
import 'package:best_mobile_app_tb/shared/widgets/app_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting());
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<FinanceProvider> startApp(WidgetTester tester) async {
    final provider = FinanceProvider();
    addTearDown(provider.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: provider, child: const MyApp()),
    );
    await tester.pumpAndSettle();
    return provider;
  }

  testWidgets('кнопка помощника остаётся над навигацией при прокрутке', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await startApp(tester);

    final button = find.byTooltip('Спросить помощника');
    final nav = find.byType(AppBottomNavBar);
    final start = tester.getCenter(button);
    expect(
      tester.getBottomRight(button).dy,
      lessThan(tester.getTopLeft(nav).dy),
    );

    final home = find.byType(HomeScreen);
    final feed = find
        .descendant(of: home, matching: find.byType(ListView))
        .first;
    expect(tester.getSize(button), const Size.square(48));
    expect(tester.getBottomRight(feed).dy, tester.getTopLeft(nav).dy);
    await tester.drag(feed, const Offset(0, -460));
    await tester.pumpAndSettle();
    expect(tester.getCenter(button), start);

    final assistant = find.byType(AssistantScreen, skipOffstage: false);
    final launcherBounds = tester.getRect(button);
    final reveal = find.ancestor(
      of: assistant,
      matching: find.byWidgetPredicate(
        (w) => w is ClipRRect && w.clipper != null,
        skipOffstage: false,
      ),
    );
    Rect revealBounds() => tester
        .widget<ClipRRect>(reveal)
        .clipper!
        .getClip(const Size(360, 640))
        .outerRect;

    await tester.tap(button);
    await tester.pump();
    // Let the route become visible after Flutter checks for Hero widgets.
    await tester.pump();
    expect(assistant, findsOneWidget);
    expect(revealBounds(), launcherBounds);
    await tester.pump(const Duration(milliseconds: 150));
    expect(revealBounds().width, inExclusiveRange(launcherBounds.width, 360));
    await tester.pumpAndSettle();
    expect(revealBounds(), const Rect.fromLTWH(0, 0, 360, 640));
    await tester.enterText(find.byType(TextField), 'Сколько свободно?');
    await tester.tap(find.byTooltip('Отправить сообщение'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Черновик');
    await tester.tap(find.byTooltip('Свернуть чат'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(revealBounds().width, inExclusiveRange(launcherBounds.width, 360));
    await tester.pumpAndSettle();
    expect(assistant, findsNothing);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Сколько свободно?'), findsOneWidget);
    expect(find.text('Черновик'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: nav, matching: find.text('Операции')));
    await tester.pumpAndSettle();
    expect(button.hitTestable(), findsNothing);
  });

  testWidgets(
    'на iOS чат можно свернуть свайпом от края',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await startApp(tester);

      await tester.tap(find.byTooltip('Спросить помощника'));
      await tester.pumpAndSettle();
      final assistant = find.byType(AssistantScreen);
      expect(assistant, findsOneWidget);

      await tester.dragFrom(const Offset(2, 300), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(assistant, findsNothing);
      expect(
        find.byTooltip('Спросить помощника').hitTestable(),
        findsOneWidget,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('подложка навбара скользит к последней выбранной вкладке', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await startApp(tester);

    final nav = find.byType(AppBottomNavBar);
    Finder inNav(Finder finder) => find.descendant(of: nav, matching: finder);
    final indicator = inNav(find.byType(AnimatedPositioned));
    final home = inNav(find.text('Главная'));
    final goals = inNav(find.text('Цели'));
    final transactions = inNav(find.text('Операции'));

    expect(
      tester.getCenter(indicator).dx,
      closeTo(tester.getCenter(home).dx, 0.01),
    );
    await tester.tap(goals);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final moving = tester.getCenter(indicator).dx;
    expect(
      moving,
      inExclusiveRange(tester.getCenter(home).dx, tester.getCenter(goals).dx),
    );

    await tester.tap(transactions);
    await tester.pump();
    expect(tester.getCenter(indicator).dx, closeTo(moving, 0.01));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(indicator).dx,
      closeTo(tester.getCenter(transactions).dx, 0.01),
    );
  });

  testWidgets('сокращение движения отключает переходы чата и навбара', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await startApp(tester);

    await tester.tap(find.byTooltip('Спросить помощника'));
    await tester.pump();
    final assistant = find.byType(AssistantScreen);
    final route = ModalRoute.of(tester.element(assistant))!;
    expect(route.animation!.isCompleted, isTrue);
    expect(route.reverseTransitionDuration, Duration.zero);
    await tester.tap(find.byTooltip('Свернуть чат'));
    await tester.pumpAndSettle();

    final nav = find.byType(AppBottomNavBar);
    final goals = find.descendant(of: nav, matching: find.text('Цели'));
    final indicator = find.descendant(
      of: nav,
      matching: find.byType(AnimatedPositioned),
    );
    await tester.tap(goals);
    await tester.pump();
    expect(
      tester.getCenter(indicator).dx,
      closeTo(tester.getCenter(goals).dx, 0.01),
    );
  });

  testWidgets(
    'тема переключается плавно, язык меняется после закрытия шторки',
    (tester) async {
      final provider = await startApp(tester);
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) => const ProfileSettingsScreen(),
            ),
          );
      await tester.pumpAndSettle();

      Color background() => Theme.of(
        tester.element(find.byType(ProfileSettingsScreen)),
      ).scaffoldBackgroundColor;

      final settings = find.byType(ProfileSettingsScreen);
      final list = find.descendant(
        of: settings,
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Светлая тема'),
        150,
        scrollable: list,
      );
      final toggle = find
          .descendant(of: settings, matching: find.byType(Switch))
          .first;
      await tester.tap(toggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
      expect(background(), isNot(AppPalette.light.background));
      expect(background(), isNot(AppPalette.dark.background));
      await tester.pumpAndSettle();
      expect(background(), AppPalette.dark.background);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(background(), AppPalette.light.background);

      final language = find.text('🇷🇺 Русский');
      await tester.scrollUntilVisible(language, 150, scrollable: list);
      await tester.tap(language);
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(provider.locale.languageCode, 'ru');
      expect(find.text('Настройки'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('🇬🇧 English').hitTestable(), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('locale'), 'en');
      expect(prefs.getString('theme_mode'), 'light');
    },
  );
}
