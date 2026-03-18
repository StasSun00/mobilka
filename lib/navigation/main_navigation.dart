import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../shared/widgets/app_bottom_nav_bar.dart';
import '../providers/finance_provider.dart';
import '../features/home/screens/home_screen.dart';
import '../features/transactions/screens/transactions_screen.dart';
import '../features/analytics/screens/analytics_screen.dart';
import '../features/goals/screens/goals_screen.dart';
import '../features/profile/screens/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  void _onTabChanged(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  List<Widget> get _screens => [
        HomeScreen(
          onGoToTransactions: () => _onTabChanged(1),
          onGoToGoals: () => _onTabChanged(3),
          onGoToAnalytics: () => _onTabChanged(2),
          onGoToProfile: () => _onTabChanged(4),
        ),
        const TransactionsScreen(),
        const AnalyticsScreen(),
        const GoalsScreen(),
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
