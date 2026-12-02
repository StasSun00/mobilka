import 'package:flutter/material.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/tbank_card.dart';
import '../../../../l10n/app_localizations.dart';

class FinancialScoreCard extends StatefulWidget {
  final int score;
  final Map<String, int> breakdown;

  const FinancialScoreCard({
    super.key,
    required this.score,
    required this.breakdown,
  });

  @override
  State<FinancialScoreCard> createState() => _FinancialScoreCardState();
}

class _FinancialScoreCardState extends State<FinancialScoreCard> {
  bool _expanded = false;

  Color get _scoreColor {
    if (widget.score >= 70) return AppColors.income;
    if (widget.score >= 40) return AppColors.primaryYellow;
    return AppColors.expense;
  }

  String _getScoreLabel(AppLocalizations l10n) {
    if (widget.score >= 70) return l10n.scoreLabelExcellent;
    if (widget.score >= 40) return l10n.scoreLabelGood;
    return l10n.scoreLabelLow;
  }

  String get _scoreEmoji {
    if (widget.score >= 70) return '🌟';
    if (widget.score >= 40) return '👍';
    return '💪';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textColor = Theme.of(context).colorScheme.onSurface;
    final scoreTextColor = _scoreColor == AppColors.primaryYellow
        ? context.palette.accentText
        : textColor;
    final budgetScore = widget.breakdown['budget'] ?? 0;
    final goalScore = widget.breakdown['goals'] ?? 0;
    final activityScore = widget.breakdown['activity'] ?? 0;

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: TBankCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(l10n.financialRating, style: AppTextStyles.bodySmall.copyWith(color: context.palette.textSecondary)),
                          const SizedBox(width: 4),
                          AnimatedRotation(
                            turns: _expanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(Icons.keyboard_arrow_down, size: 16, color: context.palette.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${widget.score}', style: AppTextStyles.h2.copyWith(color: scoreTextColor)),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3, left: 2),
                            child: Text(' / 100', style: AppTextStyles.bodyMedium.copyWith(color: context.palette.textSecondary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: widget.score / 100,
                          minHeight: 8,
                          backgroundColor: context.palette.track,
                          valueColor: AlwaysStoppedAnimation<Color>(_scoreColor),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _getScoreLabel(l10n),
                        style: AppTextStyles.bodySmall.copyWith(color: scoreTextColor, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(_scoreEmoji, style: const TextStyle(fontSize: 48)),
              ],
            ),
            ClipRect(
              child: AnimatedCrossFade(
                duration: const Duration(milliseconds: 280),
                crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                firstChild: const SizedBox(width: double.infinity, height: 0),
                secondChild: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 14),
                    Container(height: 1, color: context.palette.border),
                    const SizedBox(height: 12),
                    Text(
                      l10n.howRatingCalculated,
                      style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700, color: textColor),
                    ),
                    const SizedBox(height: 10),
                    _ScoreRow(
                      label: l10n.budgetControl,
                      score: budgetScore,
                      maxScore: 40,
                      hint: l10n.budgetControlHint,
                      color: budgetScore >= 28 ? AppColors.income : budgetScore >= 16 ? AppColors.primaryYellow : AppColors.expense,
                      textColor: textColor,
                    ),
                    const SizedBox(height: 8),
                    _ScoreRow(
                      label: l10n.goalProgress,
                      score: goalScore,
                      maxScore: 35,
                      hint: l10n.goalProgressHint,
                      color: goalScore >= 25 ? AppColors.income : goalScore >= 12 ? AppColors.primaryYellow : AppColors.expense,
                      textColor: textColor,
                    ),
                    const SizedBox(height: 8),
                    _ScoreRow(
                      label: l10n.activityScore,
                      score: activityScore,
                      maxScore: 25,
                      hint: l10n.activityHint,
                      color: activityScore >= 20 ? AppColors.income : activityScore >= 10 ? AppColors.primaryYellow : AppColors.expense,
                      textColor: textColor,
                    ),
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

class _ScoreRow extends StatelessWidget {
  final String label;
  final int score;
  final int maxScore;
  final String hint;
  final Color color;
  final Color textColor;

  const _ScoreRow({
    required this.label,
    required this.score,
    required this.maxScore,
    required this.hint,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.bodySmall.copyWith(color: textColor)),
            Text(
              '$score / $maxScore',
              style: AppTextStyles.bodySmall.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: score / maxScore,
            minHeight: 5,
            backgroundColor: context.palette.track,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 2),
        Text(hint, style: AppTextStyles.bodySmall.copyWith(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}
