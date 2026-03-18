import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AchievementsCard extends StatelessWidget {
  final List<Map<String, dynamic>> achievements;

  const AchievementsCard({super.key, required this.achievements});

  void _showBadgeModal(BuildContext context, Map<String, dynamic> badge) {
    final unlocked = badge['unlocked'] as bool;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _BadgeModal(badge: badge, unlocked: unlocked),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Достижения', style: AppTextStyles.h3),
        const SizedBox(height: 4),
        Text('Нажми на бейдж, чтобы узнать подробнее', style: AppTextStyles.bodySmall),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisExtent: 84,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: achievements.length,
          itemBuilder: (ctx, index) {
            final badge = achievements[index];
            final unlocked = badge['unlocked'] as bool;

            return GestureDetector(
              onTap: () => _showBadgeModal(context, badge),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: unlocked
                          ? AppColors.primaryYellow
                          : AppColors.surface,
                      border: Border.all(
                        color: unlocked ? AppColors.primaryYellow : AppColors.border,
                        width: 2,
                      ),
                      boxShadow: unlocked
                          ? [
                              BoxShadow(
                                color: AppColors.primaryYellow.withValues(alpha: 0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        badge['icon'] as String,
                        style: TextStyle(
                          fontSize: 24,
                          color: unlocked ? null : const Color(0x55000000),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    badge['title'] as String,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: unlocked ? AppColors.textPrimary : AppColors.textSecondary,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

class _BadgeModal extends StatelessWidget {
  final Map<String, dynamic> badge;
  final bool unlocked;

  const _BadgeModal({required this.badge, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Ручка
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 28),

          // Большая иконка
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: unlocked ? AppColors.primaryYellow : AppColors.surface,
              border: Border.all(
                color: unlocked ? AppColors.primaryYellow : AppColors.border,
                width: 3,
              ),
              boxShadow: unlocked
                  ? [
                      BoxShadow(
                        color: AppColors.primaryYellow.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                badge['icon'] as String,
                style: TextStyle(
                  fontSize: 48,
                  color: unlocked ? null : const Color(0x55000000),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Статус
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: unlocked
                  ? AppColors.income.withValues(alpha: 0.1)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: unlocked ? AppColors.income : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  unlocked ? Icons.check_circle : Icons.lock_outline,
                  size: 14,
                  color: unlocked ? AppColors.income : AppColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  unlocked ? 'Получено!' : 'Ещё не получено',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: unlocked ? AppColors.income : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Название
          Text(
            badge['title'] as String,
            style: AppTextStyles.h2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),

          // Описание — условие получения
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Условие',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  badge['description'] as String,
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Закрыть
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryYellow,
                foregroundColor: AppColors.textOnYellow,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Понятно', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
