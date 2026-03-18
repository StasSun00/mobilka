import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/financial_tip.dart';
import '../../../providers/finance_provider.dart';

class RecommendationsList extends StatefulWidget {
  final List<FinancialTip> tips;
  final VoidCallback? onGoToGoals;
  final VoidCallback? onGoToProfile;
  final VoidCallback? onGoToAnalytics;
  final VoidCallback? onGoToTransactions;

  const RecommendationsList({
    super.key,
    required this.tips,
    this.onGoToGoals,
    this.onGoToProfile,
    this.onGoToAnalytics,
    this.onGoToTransactions,
  });

  @override
  State<RecommendationsList> createState() => _RecommendationsListState();
}

class _RecommendationsListState extends State<RecommendationsList> {
  final Set<int> _expandedIndices = {};

  void _handleAction(String? route) {
    switch (route) {
      case 'goals':
        widget.onGoToGoals?.call();
        break;
      case 'profile':
        widget.onGoToProfile?.call();
        break;
      case 'analytics':
        widget.onGoToAnalytics?.call();
        break;
      case 'transactions':
        widget.onGoToTransactions?.call();
        break;
    }
  }

  Color _bgColor(TipCategory category) {
    switch (category) {
      case TipCategory.warning:
        return AppColors.expense.withOpacity(0.07);
      case TipCategory.success:
        return AppColors.income.withOpacity(0.07);
      case TipCategory.goal:
        return AppColors.primaryYellow.withOpacity(0.12);
      case TipCategory.info:
        return AppColors.surface;
    }
  }

  Color _borderColor(TipCategory category) {
    switch (category) {
      case TipCategory.warning:
        return AppColors.expense.withOpacity(0.3);
      case TipCategory.success:
        return AppColors.income.withOpacity(0.3);
      case TipCategory.goal:
        return AppColors.primaryYellow.withOpacity(0.5);
      case TipCategory.info:
        return AppColors.border;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text('Советы навигатора 💡', style: AppTextStyles.h3),
        const SizedBox(height: 12),
        ...widget.tips.asMap().entries.map((entry) {
          final index = entry.key;
          final tip = entry.value;
          final isExpanded = _expandedIndices.contains(index);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () {
                if (!isExpanded && tip.category == TipCategory.warning) {
                  context.read<FinanceProvider>().markWarningRead(tip.title);
                }
                setState(() {
                  if (isExpanded) {
                    _expandedIndices.remove(index);
                  } else {
                    _expandedIndices.add(index);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _bgColor(tip.category),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _borderColor(tip.category)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(tip.icon, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            tip.title,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 250),
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tip.detail,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textPrimary,
                                height: 1.5,
                              ),
                            ),
                            if (tip.actionLabel != null && tip.actionRoute != null) ...[
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () => _handleAction(tip.actionRoute),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryYellow,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    tip.actionLabel!,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textOnYellow,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      crossFadeState: isExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 250),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
