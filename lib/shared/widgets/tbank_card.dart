import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class TBankCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final VoidCallback? onTap;
  final double borderRadius;

  const TBankCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.onTap,
    this.borderRadius = 16,
  });

  // shared/widgets/tbank_card.dart

@override
Widget build(BuildContext context) {
  // Определяем, какая тема сейчас активна
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return Container(
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      // ВМЕСТО Colors.white используем адаптивный цвет:
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white, 
      borderRadius: BorderRadius.circular(20),
      // Убираем или меняем тень для темной темы, чтобы не было «грязного» свечения
      boxShadow: isDark ? [] : [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      border: Border.all(
        color: isDark ? Colors.white10 : const Color(0xFFF0F0F0),
      ),
    ),
    child: child,
  );
}

}
