import 'package:best_mobile_app_tb/providers/finance_provider.dart';
import '../../../core/theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/tbank_card.dart';
import '../../../data/models/transaction.dart';
import '../../transactions/widgets/add_transaction_sheet.dart';
import 'purchase_preview_sheet.dart';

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

  Future<void> _checkPurchase(BuildContext context) async {
    final amount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const PurchasePreviewSheet(),
    );
    if (amount == null || !context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(
        initialAmount: amount,
        initialExpenseCategory: TransactionCategory.shopping,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FinanceProvider>();
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPositive = forecast >= 0;
    final incomeText = isDark ? palette.income : const Color(0xFF087544);
    final expenseText = isDark ? palette.expense : const Color(0xFFC52A2D);
    final forecastColor = isPositive ? incomeText : expenseText;
    // Красный — только если бюджет уже исчерпан; до этого полоска жёлтая, как и статус «в норме»
    final progressColor = budgetUsedPercent >= 1.0 ? AppColors.expense : AppColors.primaryYellow;

    return TBankCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.insights_rounded, size: 18, color: palette.textSecondary),
              const SizedBox(width: 6),
              Flexible(child: Text(l10n.forecastTitle, style: AppTextStyles.bodySmall.copyWith(color: palette.textSecondary))),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                '${isPositive ? '+' : '−'}${provider.formatAmount(forecast.abs())} ${currencySymbol}',
                style: AppTextStyles.h2.copyWith(color: forecastColor),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive ? palette.incomeSoft : palette.expenseSoft,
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
            style: AppTextStyles.bodySmall.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                '${l10n.forecastBudget}: ${provider.formatAmount(monthlyBudget)} $currencySymbol',
                style: AppTextStyles.bodySmall.copyWith(color: palette.textSecondary),
              ),
              Text(
                '${l10n.forecastRemaining}: ${provider.formatAmount(budgetRemaining)} $currencySymbol',
                style: AppTextStyles.bodySmall.copyWith(
                  color: budgetUsedPercent >= 1.0 ? expenseText : palette.textSecondary,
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
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: () => _checkPurchase(context),
            style: TextButton.styleFrom(
              backgroundColor: palette.accentSoft,
              foregroundColor: palette.textPrimary,
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.calculate_outlined, size: 21),
            label: Text(l10n.checkPurchase),
          ),
        ],
      ),
    );
  }
}
