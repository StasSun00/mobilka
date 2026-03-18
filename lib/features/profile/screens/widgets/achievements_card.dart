import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AchievementsCard extends StatelessWidget {
  final List<Map<String, dynamic>> achievements;

  const AchievementsCard({super.key, required this.achievements});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Достижения', style: AppTextStyles.h3),
        const SizedBox(height: 4),
        Text(
          'Бейджи за финансовые успехи',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 100,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: achievements.length,
          itemBuilder: (ctx, index) {
            final badge = achievements[index];
            final unlocked = badge['unlocked'] as bool;

            return Container(
              decoration: BoxDecoration(
                color: unlocked ? AppColors.primaryYellow.withOpacity(0.15) : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: unlocked
                      ? AppColors.primaryYellow
                      : AppColors.border,
                  width: unlocked ? 1.5 : 1,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    badge['icon'] as String,
                    style: TextStyle(
                      fontSize: 28,
                      color: unlocked ? null : Colors.black.withOpacity(0.25),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          badge['title'] as String,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: unlocked ? AppColors.textPrimary : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          badge['description'] as String,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (!unlocked)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Text('🔒', style: TextStyle(fontSize: 14)),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
