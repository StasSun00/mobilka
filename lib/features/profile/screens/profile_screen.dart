import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/finance_provider.dart';
import '../../../shared/widgets/tbank_card.dart';
import './widgets/budget_categories_list.dart';
import './widgets/monthly_history_card.dart';
import './widgets/achievements_card.dart';
import './widgets/financial_score_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditProfileDialog(BuildContext context, dynamic profile) {
    final nameParts = (profile.name as String).split(' ');
    final firstNameCtrl = TextEditingController(text: nameParts.isNotEmpty ? nameParts[0] : '');
    final lastNameCtrl = TextEditingController(text: nameParts.length > 1 ? nameParts[1] : '');
    final uniCtrl = TextEditingController(text: profile.university as String);
    final facultyCtrl = TextEditingController(text: profile.faculty as String);
    final yearCtrl = TextEditingController(text: (profile.yearOfStudy as int).toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Редактировать профиль', style: AppTextStyles.h3),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildField(firstNameCtrl, 'Имя'),
              const SizedBox(height: 12),
              _buildField(lastNameCtrl, 'Фамилия'),
              const SizedBox(height: 12),
              _buildField(uniCtrl, 'Университет'),
              const SizedBox(height: 12),
              _buildField(facultyCtrl, 'Специальность'),
              const SizedBox(height: 12),
              _buildField(yearCtrl, 'Курс', isNumber: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final year = int.tryParse(yearCtrl.text);
              final firstName = firstNameCtrl.text.trim();
              final lastName = lastNameCtrl.text.trim();
              if (firstName.isNotEmpty && year != null && year > 0) {
                final fullName = lastName.isNotEmpty ? '$firstName $lastName' : firstName;
                final initials = lastName.isNotEmpty
                    ? '${firstName[0]}${lastName[0]}'.toUpperCase()
                    : firstName[0].toUpperCase();
                ctx.read<FinanceProvider>().updateUserProfile(
                  name: fullName,
                  avatarInitials: initials,
                  university: uniCtrl.text.trim(),
                  faculty: facultyCtrl.text.trim(),
                  yearOfStudy: year,
                );
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryYellow,
              foregroundColor: AppColors.textOnYellow,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  void _showBudgetDialog(BuildContext context, double current) {
    final controller = TextEditingController(text: current.toInt().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Месячный бюджет', style: AppTextStyles.h3),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Сумма',
            suffixText: '₽',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text);
              if (amount != null && amount > 0) {
                ctx.read<FinanceProvider>().updateMonthlyBudget(amount);
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryYellow,
              foregroundColor: AppColors.textOnYellow,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final fmt = NumberFormat('#,##0', 'ru_RU');
    final profile = provider.userProfile;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Профиль', style: AppTextStyles.appBarTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Шапка профиля
            TBankCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryYellow,
                    child: Text(
                      profile.avatarInitials,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnYellow,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: AppTextStyles.h3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${profile.university} · ${profile.yearOfStudy} курс',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          profile.faculty,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.textSecondary),
                    onPressed: () => _showEditProfileDialog(context, profile),
                    tooltip: 'Редактировать профиль',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Статистика
            Row(
              children: [
                Expanded(child: _StatCard(label: 'Баланс', value: '${fmt.format(provider.totalBalance)} ₽')),
                const SizedBox(width: 8),
                Expanded(child: _StatCard(label: 'Целей', value: '${provider.goals.length}')),
                const SizedBox(width: 8),
                Expanded(child: _StatCard(label: 'Операций', value: '${provider.transactions.length}')),
              ],
            ),
            const SizedBox(height: 12),

            // Финансовый рейтинг
            FinancialScoreCard(
              score: provider.financialScore,
              breakdown: provider.financialScoreBreakdown,
            ),
            const SizedBox(height: 12),

            // Бюджет
            TBankCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Месячный бюджет', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text('${fmt.format(provider.monthlyBudget)} ₽', style: AppTextStyles.h3),
                    ],
                  ),
                  OutlinedButton(
                    onPressed: () => _showBudgetDialog(context, provider.monthlyBudget),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryYellow, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    child: const Text('Изменить', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            BudgetCategoriesList(
              categories: provider.budgetCategories,
            ),
            const SizedBox(height: 20),

            // История по месяцам
            MonthlyHistoryCard(history: provider.monthlyHistory),
            const SizedBox(height: 20),

            // Достижения
            AchievementsCard(achievements: provider.achievements),
            const SizedBox(height: 20),

            // О приложении
            TBankCard(
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryYellow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text('Т', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.textOnYellow)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Финансовый навигатор', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      Text('Версия 1.0.0 · Т-Образование', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return TBankCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
