import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AchievementsCard extends StatefulWidget {
  final List<Map<String, dynamic>> achievements;

  const AchievementsCard({super.key, required this.achievements});

  @override
  State<AchievementsCard> createState() => _AchievementsCardState();
}

class _AchievementsCardState extends State<AchievementsCard> {
  int? _expandedIndex;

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
            crossAxisCount: 2,
            mainAxisExtent: 110,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: widget.achievements.length,
          itemBuilder: (ctx, index) {
            final badge = widget.achievements[index];
            final unlocked = badge['unlocked'] as bool;
            final isExpanded = _expandedIndex == index;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _expandedIndex = isExpanded ? null : index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: unlocked
                      ? AppColors.primaryYellow.withValues(alpha: 0.15)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isExpanded
                        ? AppColors.primaryYellow
                        : unlocked
                            ? AppColors.primaryYellow.withValues(alpha: 0.6)
                            : AppColors.border,
                    width: isExpanded ? 2 : 1,
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: AnimatedCrossFade(
                  duration: const Duration(milliseconds: 200),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: _BadgeCollapsed(badge: badge, unlocked: unlocked),
                  secondChild: _BadgeExpanded(badge: badge, unlocked: unlocked),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _BadgeCollapsed extends StatelessWidget {
  final Map<String, dynamic> badge;
  final bool unlocked;

  const _BadgeCollapsed({required this.badge, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              badge['icon'] as String,
              style: TextStyle(
                fontSize: 26,
                color: unlocked ? null : const Color(0x44000000),
              ),
            ),
            const Spacer(),
            if (!unlocked)
              const Text('🔒', style: TextStyle(fontSize: 13))
            else
              const Icon(Icons.check_circle, size: 16, color: AppColors.income),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          badge['title'] as String,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            color: unlocked ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: 11,
            height: 1.3,
          ),
          softWrap: true,
          overflow: TextOverflow.clip,
        ),
      ],
    );
  }
}

class _BadgeExpanded extends StatelessWidget {
  final Map<String, dynamic> badge;
  final bool unlocked;

  const _BadgeExpanded({required this.badge, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          badge['title'] as String,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            color: unlocked ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: 11,
            height: 1.3,
          ),
          softWrap: true,
        ),
        const SizedBox(height: 5),
        Text(
          badge['description'] as String,
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: 10,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
          softWrap: true,
        ),
        if (!unlocked) ...[
          const SizedBox(height: 4),
          Text(
            'Ещё не получено 🔒',
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
