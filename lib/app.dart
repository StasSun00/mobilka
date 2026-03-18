import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'navigation/main_navigation.dart';

class StudentFinancialNavigatorApp extends StatelessWidget {
  const StudentFinancialNavigatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Финансовый навигатор студента',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const MainNavigation(),
    );
  }
}
