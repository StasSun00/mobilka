import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'navigation/main_navigation.dart';
import 'providers/finance_provider.dart';

class StudentFinancialNavigatorApp extends StatelessWidget {
  const StudentFinancialNavigatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FinanceProvider()),
      ],
      child: MaterialApp(
        title: 'Финансовый навигатор студента',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const MainNavigation(),
      ),
    );
  }
}
