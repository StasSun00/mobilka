import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/finance_provider.dart';
import '../../learning/widgets/challenge_tile.dart';

// Активные задания на главной. Если заданий нет — блок не показывается.
class ActiveChallengesCard extends StatelessWidget {
  final VoidCallback? onOpenAll;

  const ActiveChallengesCard({super.key, this.onOpenAll});

  @override
  Widget build(BuildContext context) {
    final active = context.watch<FinanceProvider>().activeChallenges;
    if (active.isEmpty) return const SizedBox.shrink();

    final textColor = context.palette.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: Text('Мои задания', style: AppTextStyles.h3.copyWith(color: textColor))),
            TextButton(onPressed: onOpenAll, child: const Text('Все')),
          ],
        ),
        const SizedBox(height: 4),
        ...active.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: onOpenAll,
                child: ChallengeTile(challenge: c, compact: true),
              ),
            )),
      ],
    );
  }
}
