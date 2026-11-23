import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/purchase_preview.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/finance_provider.dart';

class PurchasePreviewSheet extends StatefulWidget {
  const PurchasePreviewSheet({super.key});

  @override
  State<PurchasePreviewSheet> createState() => _PurchasePreviewSheetState();
}

class _PurchasePreviewSheetState extends State<PurchasePreviewSheet> {
  String _input = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final palette = context.palette;
    final strings = AppLocalizations.of(context);
    final price = PurchasePreview.parsePrice(_input);
    final preview = PurchasePreview(
      budget: (provider.convert(provider.budgetRemaining) * 100).round(),
      available: (provider.convert(provider.availableBalance) * 100).round(),
      price: price ?? 0,
      today: DateTime.now(),
    );

    final format = NumberFormat.decimalPattern(strings.locale.languageCode)
      ..maximumFractionDigits = 2;
    String money(int cents) =>
        '${format.format(cents / 100)} ${provider.currencySymbol}';
    final warning = preview.availableAfter < 0
        ? strings.purchaseOverFunds
        : preview.budgetAfter < 0
        ? strings.purchaseOverBudget
        : null;
    final small = AppTextStyles.bodySmall.copyWith(
      color: palette.textSecondary,
    );
    final heading = AppTextStyles.h3.copyWith(color: palette.textPrimary);

    Widget balance(String label, int amount) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: palette.textSecondary,
            ),
          ),
          Text(
            money(amount),
            style: AppTextStyles.bodyMedium.copyWith(
              color: amount < 0 ? palette.expense : palette.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.track,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Text(strings.checkPurchase, style: heading)),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text(strings.purchaseNote, style: small),
              const SizedBox(height: 18),
              TextField(
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onChanged: (value) => setState(() => _input = value),
                style: heading,
                decoration: InputDecoration(
                  labelText: strings.purchasePrice,
                  hintText: '0',
                  suffixText: provider.currencySymbol,
                  errorText: _input.isNotEmpty && price == null
                      ? strings.purchaseInputError
                      : null,
                  errorMaxLines: 3,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: price == null
                        ? palette.surfaceAlt
                        : warning == null
                        ? palette.incomeSoft
                        : palette.expenseSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.purchaseDaily, style: small),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (price != null) ...[
                            Text(
                              money(preview.dailyBefore),
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: palette.textSecondary,
                              size: 18,
                            ),
                          ],
                          Text(
                            money(preview.dailyAfter),
                            style: AppTextStyles.h2.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      if (price != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              warning == null
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.info_outline_rounded,
                              size: 19,
                              color: warning == null
                                  ? palette.income
                                  : palette.expense,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                warning ?? strings.purchaseFits,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              balance(strings.purchaseBudget, preview.budgetAfter),
              balance(strings.purchaseFunds, preview.availableAfter),
              const SizedBox(height: 8),
              Text(strings.purchaseMethod, style: small),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: price == null
                    ? null
                    : () => Navigator.pop(context, price / 100),
                child: Text(strings.prepareExpense),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
