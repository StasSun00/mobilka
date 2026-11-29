import 'package:best_mobile_app_tb/providers/finance_provider.dart';
import '../../../core/theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/tbank_card.dart';

class ForecastCard extends StatelessWidget {
  final double forecast;
  final double budgetUsedPercent;
  final double budgetRemaining;
  final double monthlyBudget;
  final String currencySymbol;

  const ForecastCard({
    super.key,
    required this.forecast,
    required this.budgetUsedPercent,
    required this.budgetRemaining,
    required this.monthlyBudget,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FinanceProvider>();
    final l10n = AppLocalizations.of(context);
    final isPositive = forecast >= 0;
    final forecastColor = isPositive ? AppColors.income : AppColors.expense;
    // Красный — только если бюджет уже исчерпан; до этого полоска жёлтая, как и статус «в норме»
    final progressColor = budgetUsedPercent >= 1.0 ? AppColors.expense : AppColors.primaryYellow;

    return TBankCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.insights_rounded, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(l10n.forecastTitle, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isPositive ? '+' : '−'}${provider.formatAmount(forecast.abs())} ${currencySymbol}',
                style: AppTextStyles.h2.copyWith(color: forecastColor),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive
                      ? AppColors.income.withOpacity(0.1)
                      : AppColors.expense.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isPositive ? l10n.forecastOnTrack : l10n.forecastOverspend,
                  style: TextStyle(
                    fontSize: 11,
                    color: forecastColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.forecastAtCurrentRate,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${l10n.forecastBudget}: ${provider.formatAmount(monthlyBudget)} $currencySymbol',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              Text(
                '${l10n.forecastRemaining}: ${provider.formatAmount(budgetRemaining)} $currencySymbol',
                style: AppTextStyles.bodySmall.copyWith(
                  color: budgetUsedPercent >= 1.0 ? AppColors.expense : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: budgetUsedPercent),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: context.palette.track,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
