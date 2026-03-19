import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/finance_provider.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF2F2F7);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final headerColor = isDark ? Colors.white54 : const Color(0xFF6C6C70);

    final profile = provider.userProfile;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: Text('Настройки', style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: ListView(
        children: [
          // ─── ПРОФИЛЬ ──────────────────────────────────────────
          _SectionHeader(title: 'ПРОФИЛЬ', color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.person_outline,
                iconBg: const Color(0xFF3478F6),
                title: 'Имя',
                subtitle: profile.firstName,
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showEditDialog(
                  context,
                  title: 'Имя',
                  current: profile.firstName,
                  onSave: (v) => provider.updateUserProfile(firstName: v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.badge_outlined,
                iconBg: const Color(0xFF3478F6),
                title: 'Фамилия',
                subtitle: profile.lastName,
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showEditDialog(
                  context,
                  title: 'Фамилия',
                  current: profile.lastName,
                  onSave: (v) => provider.updateUserProfile(lastName: v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.school_outlined,
                iconBg: const Color(0xFF34C759),
                title: 'Университет',
                subtitle: profile.university,
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showEditDialog(
                  context,
                  title: 'Университет',
                  current: profile.university,
                  onSave: (v) => provider.updateUserProfile(university: v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.description_outlined,
                iconBg: const Color(0xFFFF9500),
                title: 'Специальность',
                subtitle: profile.faculty,
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showEditDialog(
                  context,
                  title: 'Специальность',
                  current: profile.faculty,
                  onSave: (v) => provider.updateUserProfile(faculty: v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.star_outline_rounded,
                iconBg: const Color(0xFF5856D6),
                title: 'Курс обучения',
                subtitle: '${profile.yearOfStudy} курс',
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showYearDialog(context, provider),
              ),
            ],
          ),

          // ─── ВНЕШНИЙ ВИД ──────────────────────────────────────
          _SectionHeader(title: 'ВНЕШНИЙ ВИД', color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              _ThemeToggleTile(
                isDark: isDark,
                themeMode: provider.themeMode,
                textColor: textColor,
                secondaryColor: secondaryColor,
                onChanged: (v) => provider.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
              ),
            ],
          ),

          // ─── ФИНАНСЫ ──────────────────────────────────────────
          _SectionHeader(title: 'ФИНАНСЫ', color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.currency_exchange_outlined,
                iconBg: const Color(0xFF34C759),
                title: 'Валюта',
                subtitle: _currencyName(provider.selectedCurrency),
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showCurrencyPicker(context, provider),
              ),
            ],
          ),

          // ─── ЯЗЫК ─────────────────────────────────────────────
          _SectionHeader(title: 'ЯЗЫК', color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.language_outlined,
                iconBg: const Color(0xFF3478F6),
                title: 'Язык',
                subtitle: '🇷🇺 Русский',
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: null,
              ),
            ],
          ),

          // ─── О ПРИЛОЖЕНИИ ─────────────────────────────────────
          _SectionHeader(title: 'О ПРИЛОЖЕНИИ', color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    _IconBox(
                      bg: AppColors.primaryYellow,
                      child: const Text('Т', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textOnYellow)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Финансовый навигатор', style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                          Text('Версия 1.0.0', style: AppTextStyles.bodySmall.copyWith(color: secondaryColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _currencyName(String code) {
    switch (code) {
      case 'RUB': return 'Рубль (₽)';
      case 'KZT': return 'Тенге (₸)';
      case 'USD': return 'Доллар (\$)';
      case 'EUR': return 'Евро (€)';
      case 'BYN': return 'Белорус. рубль (Br)';
      case 'CNY': return 'Юань (¥)';
      default: return 'Рубль (₽)';
    }
  }

  void _showEditDialog(BuildContext context, {
    required String title,
    required String current,
    required void Function(String) onSave,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final controller = TextEditingController(text: current);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: AppTextStyles.h3.copyWith(color: textColor)),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: title,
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
              final value = controller.text.trim();
              if (value.isNotEmpty) {
                onSave(value);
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

  void _showYearDialog(BuildContext context, FinanceProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text('Курс обучения', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
            const Divider(),
            ...List.generate(6, (i) => i + 1).map((year) => ListTile(
              title: Text('$year курс', style: TextStyle(color: textColor)),
              trailing: provider.userProfile.yearOfStudy == year
                  ? const Icon(Icons.check, color: AppColors.primaryYellow)
                  : null,
              onTap: () {
                provider.updateUserProfile(year: year);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, FinanceProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final currencies = [
      {'name': 'Рубль', 'full': 'Российские рубли', 'code': 'RUB', 'symbol': '₽'},
      {'name': 'Тенге', 'full': 'Казахстанские тенге', 'code': 'KZT', 'symbol': '₸'},
      {'name': 'Доллар', 'full': 'Доллары США', 'code': 'USD', 'symbol': '\$'},
      {'name': 'Евро', 'full': 'Евро', 'code': 'EUR', 'symbol': '€'},
      {'name': 'Бел. рубль', 'full': 'Белорусские рубли', 'code': 'BYN', 'symbol': 'Br'},
      {'name': 'Юань', 'full': 'Китайские юани', 'code': 'CNY', 'symbol': '¥'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text('Выберите валюту', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
            const Divider(),
            ...currencies.map((c) => ListTile(
              leading: Text(c['symbol']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryYellow)),
              title: Text(c['full']!, style: TextStyle(color: textColor)),
              trailing: provider.selectedCurrency == c['code'] ? const Icon(Icons.check, color: AppColors.primaryYellow) : null,
              onTap: () {
                provider.setCurrency(c['code']!);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }
}

// ─── Анимированный переключатель темы ────────────────────────────────────────

class _ThemeToggleTile extends StatelessWidget {
  final bool isDark;
  final ThemeMode themeMode;
  final Color textColor;
  final Color secondaryColor;
  final ValueChanged<bool> onChanged;

  const _ThemeToggleTile({
    required this.isDark,
    required this.themeMode,
    required this.textColor,
    required this.secondaryColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final darkEnabled = themeMode == ThemeMode.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          // Анимированная иконка: солнце ↔ луна
          SizedBox(
            width: 32,
            height: 32,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Container(
                key: ValueKey(darkEnabled),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: darkEnabled ? const Color(0xFF5856D6) : const Color(0xFFFF9500),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  darkEnabled ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
                          .animate(animation),
                      child: child,
                    ),
                  ),
                  child: Align(
                    key: ValueKey(darkEnabled),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      darkEnabled ? 'Тёмная тема' : 'Светлая тема',
                      style: AppTextStyles.bodyMedium.copyWith(color: textColor),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                  child: Align(
                    key: ValueKey('sub_$darkEnabled'),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      darkEnabled ? 'Тёмная тема включена' : 'Светлая тема включена',
                      style: AppTextStyles.bodySmall.copyWith(color: secondaryColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: darkEnabled,
            activeColor: AppColors.textOnYellow,
            activeTrackColor: AppColors.primaryYellow,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey.shade300,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ─── Вспомогательные виджеты ────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;
  const _SectionHeader({required this.title, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color, letterSpacing: 0.5)),
      );
}

class _SettingsCard extends StatelessWidget {
  final Color color;
  final List<Widget> children;
  const _SettingsCard({required this.color, required this.children});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
        child: Column(children: children),
      );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(left: 60),
        child: Divider(height: 1, thickness: 0.5),
      );
}

class _IconBox extends StatelessWidget {
  final Color bg;
  final IconData? icon;
  final Widget? child;
  const _IconBox({required this.bg, this.icon, this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: icon != null
            ? Icon(icon, color: Colors.white, size: 18)
            : Center(child: child),
      );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Color textColor;
  final Color subtitleColor;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.textColor,
    required this.subtitleColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _IconBox(icon: icon, bg: iconBg),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                    Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: subtitleColor)),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right, color: subtitleColor, size: 20),
            ],
          ),
        ),
      );
}
