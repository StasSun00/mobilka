// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/finance_provider.dart';
import 'navigation/main_navigation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';

void main() async {
  // 1. Инициализация привязок Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // 2. ФИКСАЦИЯ ОРИЕНТАЦИИ (Только вертикально)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final financeProvider = FinanceProvider();
  await financeProvider.init();
  
  await initializeDateFormatting('ru_RU', null);
  await initializeDateFormatting('en_US', null);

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
    final locale = context.select((FinanceProvider provider) => provider.locale);
    final themeMode = context.select((FinanceProvider provider) => provider.themeMode);

    return MaterialApp(
      title: 'ДоЖитьДо',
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
      locale: locale,

      themeMode: themeMode,
      // Темы строятся из палитры AppPalette (lib/core/theme)
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeAnimationDuration: const Duration(milliseconds: 220),
      themeAnimationCurve: Curves.easeInOutCubic,
      home: const MainNavigation(),
    );
  }
}
