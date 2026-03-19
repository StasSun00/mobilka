import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/models/financial_tip.dart';

class RecommendationsList extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final l10n = AppLocalizations.of(context);

    if (tips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(l10n.navigatorTips, style: AppTextStyles.h3.copyWith(color: textColor)),
        const SizedBox(height: 12),
        ...tips.map((tip) => _TipCard(
              tip: tip,
              onGoToGoals: onGoToGoals,
              onGoToProfile: onGoToProfile,
              onGoToAnalytics: onGoToAnalytics,
              onGoToTransactions: onGoToTransactions,
            )),
      ],
    );
  }
}

class _TipCard extends StatefulWidget {
  final FinancialTip tip;
  final VoidCallback? onGoToGoals;
  final VoidCallback? onGoToProfile;
  final VoidCallback? onGoToAnalytics;
  final VoidCallback? onGoToTransactions;

  const _TipCard({
    required this.tip,
    this.onGoToGoals,
    this.onGoToProfile,
    this.onGoToAnalytics,
    this.onGoToTransactions,
  });

  @override
  State<_TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<_TipCard> {
  bool _expanded = false;

  Color _bgColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (widget.tip.category) {
      case TipCategory.warning:
        return isDark ? const Color(0xFF3D1515) : const Color(0xFFFFEEEE);
      case TipCategory.goal:
        return isDark ? const Color(0xFF2C2A14) : const Color(0xFFFFFDE7);
      case TipCategory.success:
        return isDark ? const Color(0xFF0D2818) : const Color(0xFFE8F5E9);
      case TipCategory.info:
        return isDark ? const Color(0xFF1A2A3A) : const Color(0xFFF5F5F5);
    }
  }

  Color _borderColor() {
    switch (widget.tip.category) {
      case TipCategory.warning:
        return const Color(0xFFFFCDD2);
      case TipCategory.goal:
        return AppColors.primaryYellow.withOpacity(0.5);
      case TipCategory.success:
        return const Color(0xFFC8E6C9);
      case TipCategory.info:
        return AppColors.border;
    }
  }

  void _handleAction() {
    switch (widget.tip.actionRoute) {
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white70 : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: _bgColor(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor()),
        ),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Text(widget.tip.icon, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.tip.title,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(Icons.keyboard_arrow_down, size: 20, color: secondaryColor),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 220),
              crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              firstChild: const SizedBox(width: double.infinity, height: 0),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 1, color: _borderColor()),
                    const SizedBox(height: 10),
                    Text(
                      widget.tip.detail,
                      style: AppTextStyles.bodyMedium.copyWith(color: secondaryColor),
                    ),
                    if (widget.tip.actionLabel != null) ...[
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _handleAction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryYellow,
                          foregroundColor: AppColors.textOnYellow,
                          elevation: 0,
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        child: Text(widget.tip.actionLabel!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
