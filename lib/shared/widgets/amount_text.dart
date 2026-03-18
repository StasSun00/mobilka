import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';

class AmountText extends StatelessWidget {
  final double amount;
  final bool isExpense;
  final double fontSize;
  final FontWeight fontWeight;
  final bool showSign;

  const AmountText({
    super.key,
    required this.amount,
    this.isExpense = false,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w600,
    this.showSign = true,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0', 'ru_RU');
    final formatted = formatter.format(amount.abs());
    final sign = showSign ? (isExpense ? '−' : '+') : '';
    final color = isExpense ? AppColors.expense : AppColors.income;

    return Text(
      '$sign$formatted ₽',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      ),
    );
  }
}

class BalanceAmountText extends StatelessWidget {
  final double amount;
  final double fontSize;

  const BalanceAmountText({
    super.key,
    required this.amount,
    this.fontSize = 32,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0', 'ru_RU');
    return Text(
      '${formatter.format(amount)} ₽',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: AppColors.textOnYellow,
      ),
    );
  }
}
