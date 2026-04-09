import 'package:best_mobile_app_tb/features/profile/screens/profile_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/finance_provider.dart';
import '../../../shared/widgets/tbank_card.dart';
import '../../../l10n/app_localizations.dart';
import './widgets/budget_categories_list.dart';
import './widgets/financial_score_card.dart';
import './widgets/monthly_history_card.dart';
import './widgets/achievements_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showBudgetDialog(BuildContext context, double current) {
    final l10n = AppLocalizations.of(context);
    final provider = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    final convertedAmount = provider.convert(current);

    final controller = TextEditingController(text: convertedAmount.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.monthlyBudget, style: AppTextStyles.h3.copyWith(color: textColor)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.amountHint,
            suffixText: '${provider.currencySymbol}',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel, style: const TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text);
              final baseAmount = provider.convertToBase(amount ?? 0.0);
              if (amount != null && amount > 0) {
                ctx.read<FinanceProvider>().updateMonthlyBudget(baseAmount);
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryYellow,
              foregroundColor: AppColors.textOnYellow,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    final l10n = AppLocalizations.of(context);
    final provider = context.watch<FinanceProvider>();
    final profile = context.select<FinanceProvider, dynamic>((p) => p.userProfile);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle, style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: textColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileSettingsScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Шапка профиля
            TBankCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primaryYellow,
                    child: Text(
                      profile.avatarInitials,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnYellow,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.name, style: AppTextStyles.h3.copyWith(color: textColor)),
                        Text(
                          '${profile.university} · ${l10n.studyYearLabel(profile.yearOfStudy)}',
                          style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.8)),
                        ),
                        Text(
                          profile.faculty,
                          style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.8)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: textColor.withOpacity(0.5), size: 20),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ProfileSettingsScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Статистика
            Row(
              children: [
                Expanded(child: _StatCard(label: l10n.balanceStat, color: textColor, value: '${provider.convert(provider.totalBalance).toStringAsFixed(2)} ${provider.currencySymbol}')),
                const SizedBox(width: 8),
                Expanded(child: _StatCard(label: l10n.goalsStat, color: textColor, value: '${provider.goals.length}')),
                const SizedBox(width: 8),
                Expanded(child: _StatCard(label: l10n.transactionsStat, color: textColor, value: '${provider.transactions.length}')),
              ],
            ),
            const SizedBox(height: 12),

            // Финансовый рейтинг
            FinancialScoreCard(
              score: provider.financialScore,
              breakdown: provider.scoreBreakdown,
            ),
            const SizedBox(height: 12),

            // Бюджет
            TBankCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.monthlyBudget, style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.8))),
                      const SizedBox(height: 2),
                      Text('${provider.convert(provider.monthlyBudget).toStringAsFixed(2)} ${provider.currencySymbol}', style: AppTextStyles.h3.copyWith(color: textColor)),
                    ],
                  ),
                  OutlinedButton(
                    onPressed: () => _showBudgetDialog(context, provider.monthlyBudget),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryYellow, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    child: Text(l10n.editBudget, style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Управление бюджетом
            BudgetCategoriesList(categories: provider.budgetCategories),

            const SizedBox(height: 20),

            // История по месяцам
            MonthlyHistoryCard(history: provider.monthlyHistory),

            const SizedBox(height: 20),

            // Достижения
            AchievementsCard(achievements: provider.achievements),

            const SizedBox(height: 20),

            // О приложении
            TBankCard(
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryYellow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text('Т', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.textOnYellow)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.appName, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600, color: textColor)),
                      Text(l10n.appVersion, style: AppTextStyles.bodySmall.copyWith(color: textColor.withOpacity(0.6))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final Color color;
  final String value;

  const _StatCard({required this.label, required this.color, required this.value});

  @override
  Widget build(BuildContext context) {
    return TBankCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: color.withOpacity(0.8))),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, color: color), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
