import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../data/models/financial_tip.dart';
import '../../../data/learning/challenges_data.dart';
import '../../../data/learning/lessons_data.dart';
import '../../../providers/finance_provider.dart';
import '../../learning/screens/lesson_screen.dart';

class RecommendationsList extends StatelessWidget {
  final Iterable<FinancialTip> tips;
  final bool featured;
  final VoidCallback? onGoToGoals;
  final VoidCallback? onGoToProfile;
  final VoidCallback? onGoToAnalytics;
  final VoidCallback? onGoToTransactions;
  final VoidCallback? onGoToLearning;

  const RecommendationsList({
    super.key,
    required this.tips,
    this.featured = false,
    this.onGoToGoals,
    this.onGoToProfile,
    this.onGoToAnalytics,
    this.onGoToTransactions,
    this.onGoToLearning,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = context.palette.textPrimary;
    final l10n = AppLocalizations.of(context);

    if (tips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!featured) ...[
          Text(l10n.navigatorTips, style: AppTextStyles.h3.copyWith(color: textColor)),
          const SizedBox(height: 12),
        ],
        ...tips.map((tip) => _TipCard(
              key: ValueKey(tip.title),
              tip: tip,
              featured: featured,
              onGoToGoals: onGoToGoals,
              onGoToProfile: onGoToProfile,
              onGoToAnalytics: onGoToAnalytics,
              onGoToTransactions: onGoToTransactions,
              onGoToLearning: onGoToLearning,
            )),
      ],
    );
  }
}

class _TipCard extends StatefulWidget {
  final FinancialTip tip;
  final bool featured;
  final VoidCallback? onGoToGoals;
  final VoidCallback? onGoToProfile;
  final VoidCallback? onGoToAnalytics;
  final VoidCallback? onGoToTransactions;
  final VoidCallback? onGoToLearning;

  const _TipCard({
    super.key,
    required this.tip,
    required this.featured,
    this.onGoToGoals,
    this.onGoToProfile,
    this.onGoToAnalytics,
    this.onGoToTransactions,
    this.onGoToLearning,
  });

  @override
  State<_TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<_TipCard> {
  late bool _expanded = widget.featured;
  bool _whyShown = false;

  // Карточка всегда цвета поверхности; тип подсказки показывает мягкий кружок под иконкой
  Color _bgColor(BuildContext context) => context.palette.surface;

  Color _borderColor() => context.palette.border;

  Color _iconBg(BuildContext context) {
    final p = context.palette;
    switch (widget.tip.category) {
      case TipCategory.warning:
        return p.expenseSoft;
      case TipCategory.goal:
        return p.accentSoft;
      case TipCategory.success:
        return p.incomeSoft;
      case TipCategory.info:
        return p.surfaceAlt;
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
      case 'learning':
        widget.onGoToLearning?.call();
        break;
    }
  }

  // Небольшая кнопка для действий подсказки: урок, задание, переход
  Widget _smallButton(String label, VoidCallback? onPressed, {bool primary = false}) {
    final textColor = context.palette.textPrimary;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
    const padding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);
    const textStyle = TextStyle(fontWeight: FontWeight.w600, fontSize: 13);
    if (primary) {
      return ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryYellow,
          foregroundColor: AppColors.textOnYellow,
          elevation: 0,
          minimumSize: Size.zero,
          padding: padding,
          shape: shape,
          textStyle: textStyle,
        ),
        child: Text(label),
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: textColor,
        side: BorderSide(color: textColor.withValues(alpha: 0.3)),
        minimumSize: Size.zero,
        padding: padding,
        shape: shape,
        textStyle: textStyle,
      ),
      child: Text(label),
    );
  }

  List<Widget> _buttons(FinanceProvider provider) {
    final tip = widget.tip;
    final buttons = <Widget>[];

    final challenge = tip.challengeId == null ? null : ChallengesData.byId(tip.challengeId!);
    if (challenge != null) {
      if (provider.isChallengeCompleted(challenge.id)) {
        buttons.add(_smallButton('✅ Задание выполнено', null));
      } else if (provider.isChallengeActive(challenge.id)) {
        buttons.add(_smallButton('Задание активно', widget.onGoToLearning));
      } else {
        buttons.add(_smallButton('Принять задание: ${challenge.title}', () {
          provider.acceptChallenge(challenge.id);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Задание «${challenge.title}» добавлено. Прогресс — во вкладке «Учёба».'),
          ));
        }, primary: true));
      }
    }

    final lesson = tip.lessonId == null ? null : LessonsData.byId(tip.lessonId!);
    if (lesson != null) {
      buttons.add(_smallButton('${lesson.emoji} Урок', () => openLesson(context, lesson.id)));
    }

    if (tip.actionLabel != null) {
      buttons.add(_smallButton(tip.actionLabel!, _handleAction));
    }
    return buttons;
  }

  @override
  Widget build(BuildContext context) {
    final textColor = context.palette.textPrimary;
    final secondaryColor = context.palette.textSecondary;
    final buttons = _buttons(context.watch<FinanceProvider>());

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: _bgColor(context),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: _iconBg(context), shape: BoxShape.circle),
                      child: Text(widget.tip.icon, style: const TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(width: 12),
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
                    // Наблюдение по данным
                    if (!widget.featured)
                      Text(
                        widget.tip.detail,
                        style: AppTextStyles.bodyMedium.copyWith(color: secondaryColor),
                      ),
                    // Маленький шаг
                    if (widget.tip.action != null) ...[
                      if (!widget.featured) const SizedBox(height: 8),
                      Text(
                        '👉 ${widget.tip.action}',
                        style: AppTextStyles.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w600),
                      ),
                    ],
                    // Объяснение по кнопке «Почему?»
                    if (widget.tip.why != null) ...[
                      TextButton(
                        onPressed: () => setState(() => _whyShown = !_whyShown),
                        style: TextButton.styleFrom(
                          foregroundColor: textColor,
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                        ),
                        child: Text(
                          _whyShown ? 'Скрыть объяснение' : 'Почему?',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: textColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      if (_whyShown)
                        Text(
                          widget.featured ? '${widget.tip.detail}\n${widget.tip.why}' : widget.tip.why!,
                          style: AppTextStyles.bodyMedium.copyWith(color: secondaryColor, height: 1.35),
                        ),
                    ],
                    if (buttons.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: buttons),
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
