import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/models/persona.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF2F2F7);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final headerColor = isDark ? Colors.white54 : const Color(0xFF6C6C70);
    final isSending = provider.isEmailSending;

    final profile = provider.userProfile;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: Text(l10n.settingsTitle, style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: ListView(
        children: [
          // ─── ДЕМО-ПРОФИЛЬ ─────────────────────────────────────
          _SectionHeader(title: l10n.sectionDemo, color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.switch_account_outlined,
                iconBg: AppColors.primaryYellow,
                title: l10n.demoProfile,
                subtitle: '${provider.persona.emoji} ${provider.persona.title(provider.locale.languageCode == 'ru')}',
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showPersonaDialog(context, provider, l10n),
              ),
            ],
          ),

          // ─── ПРОФИЛЬ ──────────────────────────────────────────
          _SectionHeader(title: l10n.sectionProfile, color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.person_outline,
                iconBg: const Color(0xFF3478F6),
                title: l10n.firstName,
                subtitle: profile.firstName,
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showEditDialog(
                  context,
                  title: l10n.firstName,
                  current: profile.firstName,
                  onSave: (v) => provider.updateUserProfile(firstName: v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.badge_outlined,
                iconBg: const Color(0xFF3478F6),
                title: l10n.lastName,
                subtitle: profile.lastName,
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showEditDialog(
                  context,
                  title: l10n.lastName,
                  current: profile.lastName,
                  onSave: (v) => provider.updateUserProfile(lastName: v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.school_outlined,
                iconBg: const Color(0xFF34C759),
                title: l10n.university,
                subtitle: profile.university,
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showEditDialog(
                  context,
                  title: l10n.university,
                  current: profile.university,
                  onSave: (v) => provider.updateUserProfile(university: v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.description_outlined,
                iconBg: const Color(0xFFFF9500),
                title: l10n.specialty,
                subtitle: profile.faculty,
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showEditDialog(
                  context,
                  title: l10n.specialty,
                  current: profile.faculty,
                  onSave: (v) => provider.updateUserProfile(faculty: v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.star_outline_rounded,
                iconBg: const Color(0xFF5856D6),
                title: l10n.studyYear,
                subtitle: l10n.studyYearLabel(profile.yearOfStudy),
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showYearDialog(context, provider, l10n),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.email_outlined,
                iconBg: const Color.fromARGB(255, 99, 97, 210),
                title: l10n.email,
                subtitle: profile.email,
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showEditDialog(
                  context,
                  title: l10n.email,
                  current: profile.email,
                  onSave: (v) => provider.updateUserProfile(email: v),
                ),
              ),
            ],
          ),

          // ─── ВНЕШНИЙ ВИД ──────────────────────────────────────
          _SectionHeader(title: l10n.sectionAppearance, color: headerColor),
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
          _SectionHeader(title: l10n.sectionFinance, color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.currency_exchange_outlined,
                iconBg: const Color(0xFF34C759),
                title: l10n.currency,
                subtitle: l10n.currencyName(provider.selectedCurrency),
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showCurrencyPicker(context, provider, l10n),
              ),
            ],
          ),

          // ─── ЯЗЫК ─────────────────────────────────────────────
          _SectionHeader(title: l10n.sectionLanguage, color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.language_outlined,
                iconBg: const Color(0xFF3478F6),
                title: l10n.language,
                subtitle: provider.locale.languageCode == 'ru' ? '🇷🇺 Русский' : '🇬🇧 English',
                textColor: textColor,
                subtitleColor: secondaryColor,
                onTap: () => _showLanguagePicker(context, provider, l10n),
              ),
            ],
          ),

          // ─── УВЕДОМЛЕНИЯ ──────────────────────────────────────
          _SectionHeader(title: l10n.sectionNotifications, color: headerColor),
          _SettingsCard(
            color: cardColor,
            children: [
              _NotificationSwitchTile(
                icon: Icons.alarm_rounded,
                iconBg: const Color(0xFF5856D6),
                title: l10n.recordReminder,
                subtitle: l10n.recordReminderSubTitle,
                value: provider.dailyReminder, 
                textColor: textColor,
                secondaryColor: secondaryColor,
                onChanged: (v) => provider.toggleDailyReminder(v),
              ),
              _Divider(),
              _NotificationSwitchTile(
                icon: Icons.warning_amber_rounded,
                iconBg: const Color(0xFFFF9500),
                title: l10n.budgetLimits,
                subtitle: l10n.budgetLimitsSubTitle,
                value: provider.limitNotifications,
                textColor: textColor,
                secondaryColor: secondaryColor,
                onChanged: (v) => provider.toggleLimitNotifications(v),
              ),
              _Divider(),
              _NotificationSwitchTile(
                icon: Icons.alternate_email_rounded,
                iconBg: const Color(0xFF34C759),
                title: l10n.promoEmailing,
                subtitle: profile.email,
                value: provider.marketingEmail,
                textColor: textColor,
                secondaryColor: secondaryColor,
                onChanged: (v) => provider.toggleMarketingEmail(v),
              ),
            ],
          ),

          // Внутри ListView в настройках:
          ListTile(
            title: const Text('Получать спецпредложения'),
            subtitle: const Text('Отправить тестовое рекламное письмо на почту'),
            leading: const Icon(Icons.mail_outline, color: AppColors.primaryYellow),
            trailing: isSending 
              ? const SizedBox(
                  width: 20, height: 20, 
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryYellow)
                )
              : const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: isSending ? null : () async {
              if (provider.marketingEmail){
                // Берём messenger до await, чтобы не обращаться к context после асинхронной паузы
                final messenger = ScaffoldMessenger.of(context);
                final sent = await provider.sendPromoEmail(
                  profile.email,
                  '${profile.firstName} ${profile.lastName}',
                );

                messenger.showSnackBar(SnackBar(
                  content: Text(sent
                      ? 'Рекламное письмо отправлено на вашу почту!'
                      : 'Не удалось отправить письмо. Проверьте интернет и почту в профиле'),
                  backgroundColor: sent ? Colors.green : Colors.red,
                ));
              }else{
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                  content: Text('Сначала включите «Маркетинговые рассылки» в настройках выше'),
                  backgroundColor: Colors.orange,
                  ),
                );
              }
            },
          ),

          // ─── О ПРИЛОЖЕНИИ ─────────────────────────────────────
          _SectionHeader(title: l10n.sectionAbout, color: headerColor),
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
                          Text(l10n.appName, style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                          Text(l10n.appVersion, style: AppTextStyles.bodySmall.copyWith(color: secondaryColor)),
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

  void _showEditDialog(BuildContext context, {
    required String title,
    required String current,
    required void Function(String) onSave,
  }) {
    final l10n = AppLocalizations.of(context);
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
            child: Text(l10n.cancel, style: const TextStyle(color: AppColors.textSecondary)),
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
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  // Выбор демо-профиля: список профилей, затем подтверждение замены данных
  void _showPersonaDialog(BuildContext context, FinanceProvider provider, AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final isRu = provider.locale.languageCode == 'ru';

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(l10n.demoProfile, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
            const Divider(),
            ...Persona.values.map((p) => ListTile(
              leading: Text(p.emoji, style: const TextStyle(fontSize: 26)),
              title: Text(p.title(isRu), style: TextStyle(color: textColor)),
              subtitle: Text(p.description(isRu), style: TextStyle(color: secondaryColor, fontSize: 12)),
              trailing: provider.persona == p
                  ? const Icon(Icons.check, color: AppColors.primaryYellow)
                  : null,
              onTap: () async {
                Navigator.pop(sheetContext);
                if (provider.persona == p) return;
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(l10n.switchPersonaTitle),
                    content: Text(l10n.switchPersonaWarning),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: Text(l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: Text(l10n.switchAction),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) await provider.setPersona(p);
              },
            )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showYearDialog(BuildContext context, FinanceProvider provider, AppLocalizations l10n) {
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
            Text(l10n.studyYear, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
            const Divider(),
            ...List.generate(6, (i) => i + 1).map((year) => ListTile(
              title: Text(l10n.studyYearLabel(year), style: TextStyle(color: textColor)),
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

  void _showCurrencyPicker(BuildContext context, FinanceProvider provider, AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final currencies = l10n.currencies;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(l10n.selectCurrency, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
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

  void _showLanguagePicker(BuildContext context, FinanceProvider provider, AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final languages = [
      {'flag': '🇷🇺', 'name': 'Русский', 'code': 'ru'},
      {'flag': '🇬🇧', 'name': 'English', 'code': 'en'},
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
            Text(l10n.selectLanguage, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
            const Divider(),
            ...languages.map((lang) => ListTile(
              leading: Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
              title: Text(lang['name']!, style: TextStyle(color: textColor)),
              trailing: provider.locale.languageCode == lang['code']
                  ? const Icon(Icons.check, color: AppColors.primaryYellow)
                  : null,
              onTap: () {
                provider.setLocale(Locale(lang['code']!));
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
    final l10n = AppLocalizations.of(context);
    final darkEnabled = themeMode == ThemeMode.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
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
                      darkEnabled ? l10n.darkTheme : l10n.lightTheme,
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
                      darkEnabled ? l10n.darkThemeEnabled : l10n.lightThemeEnabled,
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

class _NotificationSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final bool value;
  final Color textColor;
  final Color secondaryColor;
  final ValueChanged<bool> onChanged;

  const _NotificationSwitchTile({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.textColor,
    required this.secondaryColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _IconBox(icon: icon, bg: iconBg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: secondaryColor)),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: AppColors.textOnYellow,
            activeTrackColor: AppColors.primaryYellow,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
