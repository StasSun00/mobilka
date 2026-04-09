// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/finance_provider.dart';
import 'navigation/main_navigation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'data/service/notification_service.dart';
import 'package:flutter/services.dart';

void main() async {
  // 1. Инициализация привязок Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // 2. ФИКСАЦИЯ ОРИЕНТАЦИИ (Только вертикально)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 3. Остальная инициализация сервисов
  await NotificationService.init();

  final financeProvider = FinanceProvider();
  await financeProvider.init();

  await NotificationService.scheduleDailyNotification(financeProvider.dailyReminder);
  
  await initializeDateFormatting('ru_RU', null);
  await initializeDateFormatting('en_US', null);

  runApp(
    ChangeNotifierProvider.value(
      value: financeProvider,
      child: const MyApp(),
    ),
  );
}

// Класс MyApp остается без изменений...
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();

    return MaterialApp(
      title: 'ДоЖитьДо', // Отличное название для студенческого бюджета!
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ru', 'RU'),
        Locale('en', 'US'),
      ],
      locale: provider.locale,

      themeMode: provider.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        colorSchemeSeed: const Color(0xFFFFDD2D),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorSchemeSeed: const Color(0xFFFFDD2D),
      ),
      home: const MainNavigation(),
    );
  }
}