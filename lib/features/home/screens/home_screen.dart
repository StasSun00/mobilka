import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/learning/challenges_data.dart';
import '../../../data/models/financial_tip.dart';
import '../../../data/models/transaction.dart';
import '../widgets/balance_card.dart';
import '../widgets/forecast_card.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/recent_transactions_list.dart';
import '../../transactions/widgets/add_transaction_sheet.dart';
import '../widgets/recommendations_list.dart';
import '../../assistant/screens/assistant_screen.dart';
import '../../profile/widgets/demo_profile_picker.dart';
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

    final textColor = context.palette.textPrimary;
    final secondaryColor = context.palette.textSecondary;
    final tips = provider.recommendations;
    final featuredTip = tips.isEmpty
        ? null
        : tips.firstWhere(
            (tip) => tip.challengeId == ChallengeIds.save500,
            orElse: () => tips.first,
          );

    Widget recommendations(Iterable<FinancialTip> tips, {bool featured = false}) {
      return RecommendationsList(
        tips: tips,
        featured: featured,
        onGoToGoals: onGoToGoals,
        onGoToProfile: onGoToProfile,
        onGoToAnalytics: onGoToAnalytics,
        onGoToTransactions: onGoToTransactions,
        onGoToLearning: onGoToLearning,
      );
    }

    return Scaffold(
      floatingActionButton: AssistantLauncher(key: ValueKey(provider.persona)),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryYellow,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            children: [
              // Шапка
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting(l10n)},',
                          style: AppTextStyles.bodySmall.copyWith(color: secondaryColor),
                        ),
                        Text(
                          provider.userProfile.name.split(' ').first,
                          style: AppTextStyles.h2.copyWith(color: textColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => showDemoProfilePicker(context, provider),
                    style: TextButton.styleFrom(
                      foregroundColor: textColor,
                      backgroundColor: context.palette.accentSoft,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.demoProfileLabel),
                        const Icon(Icons.expand_more_rounded, size: 20),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Баланс
              BalanceCard(
                balance: provider.totalBalance,
                monthlyIncome: provider.monthlyIncome,
                monthlyExpense: provider.monthlyExpense,
                currency: provider.currencySymbol,
              ),
              const SizedBox(height: 12),

              if (featuredTip != null) ...[
                recommendations([featuredTip], featured: true),
                const SizedBox(height: 4),
              ],

              // Прогноз
              ForecastCard(
                forecast: provider.forecastRemainingAtEndOfMonth,
                budgetUsedPercent: provider.budgetUsedPercent,
                budgetRemaining: provider.budgetRemaining,
                monthlyBudget: provider.monthlyBudget,
                currencySymbol: provider.currencySymbol,
              ),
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

              recommendations(tips.where((tip) => tip != featuredTip)),

              // Активные задания
              ActiveChallengesCard(onOpenAll: onGoToLearning),
              const SizedBox(height: 24),

              // Последние транзакции
              RecentTransactionsList(
                transactions: provider.recentTransactions,
                onSeeAll: onGoToTransactions ?? () {},
                currencySymbol: provider.currencySymbol,
              ),

            ],
          ),
        ),
      ),
    );
  }
}
