// lib/features/home/widgets/recommendations_list.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class RecommendationsList extends StatelessWidget {
  final List<String> recommendations;

  const RecommendationsList({
    super.key,
    required this.recommendations,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white70 : AppColors.textSecondary;

    if (recommendations.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24), // Отступ от предыдущего блока (транзакций)
        // Заголовок
        Text('Советы навигатора 💡', style: AppTextStyles.h3.copyWith(color: textColor)),
        const SizedBox(height: 12),
        // Список советов
        ...recommendations.map((tip) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryYellow.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primaryYellow.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(tip, style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}