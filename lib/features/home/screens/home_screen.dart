import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/models/transaction.dart';
import '../widgets/balance_card.dart';
import '../widgets/forecast_card.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/recent_transactions_list.dart';
import '../../transactions/widgets/add_transaction_sheet.dart';
import '../widgets/recommendations_list.dart';
import '../../assistant/widgets/assistant_entry_card.dart';
import '../widgets/active_challenges_card.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onGoToTransactions;
  final VoidCallback? onGoToGoals;
  final VoidCallback? onGoToAnalytics;
  final VoidCallback? onGoToProfile;
  final VoidCallback? onGoToLearning;

  const HomeScreen({
    super.key,
    this.onGoToTransactions,
    this.onGoToGoals,
    this.onGoToAnalytics,
    this.onGoToProfile,
    this.onGoToLearning,
  });

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 6) return l10n.greetingNight;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 18) return l10n.greetingDay;
    return l10n.greetingEvening;
  }

  void _showAddSheet(BuildContext context, TransactionType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(initialType: type),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final l10n = AppLocalizations.of(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white70 : AppColors.textSecondary;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryYellow,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Шапка
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting(l10n)},',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: secondaryColor,
                        ),
                      ),
                      Text(
                        provider.userProfile.name.split(' ').first,
                        style: AppTextStyles.h2.copyWith(color: textColor),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: onGoToProfile,
                    child: CircleAvatar(
                      backgroundColor: AppColors.primaryYellow,
                      radius: 22,
                      child: Text(
                        provider.userProfile.avatarInitials,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOnYellow,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Баланс
              BalanceCard(
                balance: provider.totalBalance,
                monthlyIncome: provider.monthlyIncome,
                monthlyExpense: provider.monthlyExpense,
                currency: provider.currencySymbol,
              ),
              const SizedBox(height: 12),

              // Прогноз
              ForecastCard(
                forecast: provider.forecastRemainingAtEndOfMonth,
                budgetUsedPercent: provider.budgetUsedPercent,
                budgetRemaining: provider.budgetRemaining,
                monthlyBudget: provider.monthlyBudget,
                currencySymbol: provider.currencySymbol,
              ),
              const SizedBox(height: 12),

              // Помощник
              const AssistantEntryCard(),
              const SizedBox(height: 20),

              // Быстрые действия
              Text(l10n.quickActions, style: AppTextStyles.h3.copyWith(color: textColor)),
              const SizedBox(height: 12),
              QuickActionsRow(
                onAddExpense: () => _showAddSheet(context, TransactionType.expense),
                onAddIncome: () => _showAddSheet(context, TransactionType.income),
                onGoToGoals: onGoToGoals ?? () {},
                onGoToAnalytics: onGoToAnalytics ?? () {},
              ),
              const SizedBox(height: 24),

              // Подсказки навигатора — главное по кейсу, поэтому выше списка операций
              RecommendationsList(
                tips: provider.recommendations,
                onGoToGoals: onGoToGoals,
                onGoToProfile: onGoToProfile,
                onGoToAnalytics: onGoToAnalytics,
                onGoToTransactions: onGoToTransactions,
                onGoToLearning: onGoToLearning,
              ),

              // Активные задания
              ActiveChallengesCard(onOpenAll: onGoToLearning),
              const SizedBox(height: 24),

              // Последние транзакции
              RecentTransactionsList(
                transactions: provider.recentTransactions,
                onSeeAll: onGoToTransactions ?? () {},
                currencySymbol: provider.currencySymbol,
              ),

                const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
