import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/transaction.dart';
import '../../transactions/widgets/transaction_detail_sheet.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';

class RecentTransactionsList extends StatelessWidget {
  final List<Transaction> transactions;
  final VoidCallback onSeeAll;
  final String currencySymbol;

  const RecentTransactionsList({
    super.key,
    required this.transactions,
    required this.onSeeAll,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white70 : AppColors.textSecondary;
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.recentTransactions, style: AppTextStyles.h3.copyWith(color: textColor)),
            GestureDetector(
              onTap: onSeeAll,
              child: Text(
                l10n.seeAll,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: secondaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...transactions.map((t) => _TransactionItem(transaction: t, currencySymbol: currencySymbol,)),
      ],
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final Transaction transaction;
  final String currencySymbol;

  const _TransactionItem({
    required this.transaction,
    required this.currencySymbol,
  });

  void _showDetail(BuildContext context) {
    final currency = context.read<FinanceProvider>().currencySymbol;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionDetailSheet(transaction: transaction, currencySymbol: currency),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final dateStr = DateFormat('d MMM', Localizations.localeOf(context).toString()).format(transaction.date);

    return InkWell(
      onTap: () => _showDetail(context),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: transaction.category.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                transaction.category.emoji,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: textColor)),
                Text(dateStr, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(
            '${transaction.isExpense ? '−' : '+'}${(provider.convert(transaction.amount)).toStringAsFixed(2)} ${currencySymbol}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: transaction.isExpense ? AppColors.expense : AppColors.income,
            ),
          ),
        ],
      ),
    ),
    );
  }
}
