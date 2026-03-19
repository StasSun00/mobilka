import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'navigation/main_navigation.dart';
import 'providers/finance_provider.dart';

class StudentFinancialNavigatorApp extends StatelessWidget {
  const StudentFinancialNavigatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider = FinanceProvider();
        provider.init();
        return provider;
      },
      child: Consumer<FinanceProvider>(
        builder: (context, provider, _) => MaterialApp(
          title: 'Финансовый навигатор студента',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: provider.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 400),
          themeAnimationCurve: Curves.easeInOut,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ru'),
            Locale('en'),
          ],
          locale: const Locale('ru'),
          home: const MainNavigation(),
        ),
      ),
    );
  }
}
