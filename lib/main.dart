// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/finance_provider.dart';
import 'navigation/main_navigation.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // Пакет для локализации

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final financeProvider = FinanceProvider();
  await financeProvider.init();

  await initializeDateFormatting('ru_RU', null);

  runApp(
    ChangeNotifierProvider.value(
      value: financeProvider,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<FinanceProvider>().themeMode;

    return MaterialApp(
      title: 'ДоЖитьДо',
      debugShowCheckedModeBanner: false,
      
      // --- ВОТ ЭТИ ТРИ ПАРАМЕТРА НУЖНО ДОБАВИТЬ ---
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ru', 'RU'), // Русский
        Locale('en', 'US'), // Английский (на всякий случай)
      ],
      locale: const Locale('ru'), // Принудительно ставим русский язык
      // --------------------------------------------

      themeMode: themeMode,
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