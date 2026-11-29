import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../shared/widgets/app_bottom_nav_bar.dart';
import '../providers/finance_provider.dart';
import '../features/home/screens/home_screen.dart';
import '../features/transactions/screens/transactions_screen.dart';
import '../features/analytics/screens/analytics_screen.dart';
import '../features/goals/screens/goals_screen.dart';
import '../features/learning/screens/learning_screen.dart';
import '../features/profile/screens/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  // Порядок вкладок: Главная, Операции, Цели, Учёба, Профиль
  static const _tabTransactions = 1;
  static const _tabGoals = 2;
  static const _tabLearning = 3;
  static const _tabProfile = 4;

  int _currentIndex = 0;

  void _onTabChanged(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  // Аналитика больше не вкладка, а отдельный экран: 6 вкладок не помещаются на телефоне
  void _openAnalytics() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen()));
  }

  List<Widget> get _screens => [
        HomeScreen(
          onGoToTransactions: () => _onTabChanged(_tabTransactions),
          onGoToGoals: () => _onTabChanged(_tabGoals),
          onGoToAnalytics: _openAnalytics,
          onGoToProfile: () => _onTabChanged(_tabProfile),
          onGoToLearning: () => _onTabChanged(_tabLearning),
        ),
        const TransactionsScreen(),
        const GoalsScreen(),
        const LearningScreen(),
        const ProfileScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabChanged,
        warningCount: context.watch<FinanceProvider>().warningTipsCount,
      ),
    );
  }
}
