import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/tbank_card.dart';

class FinancialScoreCard extends StatelessWidget {
  final int score;

  const FinancialScoreCard({super.key, required this.score});

  Color get _scoreColor {
    if (score >= 70) return AppColors.income;
    if (score >= 40) return AppColors.primaryYellow;
    return AppColors.expense;
  }

  String get _scoreLabel {
    if (score >= 70) return 'Отличный результат';
    if (score >= 40) return 'Хороший результат';
    return 'Есть куда расти';
  }

  String get _scoreEmoji {
    if (score >= 70) return '🌟';
    if (score >= 40) return '👍';
    return '💪';
  }

  @override
  Widget build(BuildContext context) {
    return TBankCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Финансовый рейтинг',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$score',
                      style: AppTextStyles.h2.copyWith(color: _scoreColor),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3, left: 2),
                      child: Text(
                        ' / 100',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: score / 100,
                    minHeight: 8,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(_scoreColor),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _scoreLabel,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: _scoreColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            _scoreEmoji,
            style: const TextStyle(fontSize: 48),
          ),
        ],
      ),
    );
  }
}
