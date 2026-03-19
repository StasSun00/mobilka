// lib/features/profile/screens/profile_settings_screen.dart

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

    return Scaffold(
      appBar: AppBar(
        title: const Text("Настройки"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Внешний вид", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined, color: AppColors.primaryYellow),
            title: const Text("Тема приложения"),
            subtitle: Text(_getThemeName(provider.themeMode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemePicker(context, provider),
          ),
          const Divider(),

          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Приложение", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),

          ListTile(
            leading: const Icon(Icons.payment_outlined, color: AppColors.primaryYellow),
            title: const Text("Валюта"),
            subtitle: Text("Текущая валюта ${provider.selectedCurrency} (${provider.currencySymbol})"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showCurrencyPicker(context, provider),
          ),
          const Divider(),
          
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Уведомления", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          SwitchListTile(
            secondary: Icon(
              Icons.notifications_active_outlined,
              color: provider.isReminderEnabled ? AppColors.primaryYellow : Colors.grey,
            ),
            title: const Text('Напоминание о тратах'),
            subtitle: const Text('Ежедневно в 21:00 напоминание о записи расходов'),
            activeColor: AppColors.primaryYellow,
            value: provider.isReminderEnabled,
            onChanged: (bool value){
              provider.toggleReminder(value);
            },
          ),
          
          SwitchListTile(
            secondary: Icon(
              Icons.notifications_active_outlined,
              color: provider.isReminderLimitEnabled ? AppColors.primaryYellow : Colors.grey,
            ),
            title: const Text('Напоминание о лимитах'),
            subtitle: const Text('Напоминание, когда бюджет по любой категории подходит к лимиту'),
            activeColor: AppColors.primaryYellow,
            value: provider.isReminderLimitEnabled,
            onChanged: (bool value){
              provider.toggleReminderLimit(value);
            },
          ),

          SwitchListTile(
            secondary: Icon(
              Icons.notifications_active_outlined,
              color: provider.isReminderSubscription ? AppColors.primaryYellow : Colors.grey,
            ),
            title: const Text('Напоминание о продлении подписок'),
            subtitle: const Text('Напоминание о продлении подписок'),
            activeColor: AppColors.primaryYellow,
            value: provider.isReminderSubscription,
            onChanged: (bool value){
              provider.toggleReminderSubscription(value);
            },
          )
          
        ],
      ),
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system: return "Системная";
      case ThemeMode.light: return "Светлая";
      case ThemeMode.dark: return "Тёмная";
    }
  }

  void _showThemePicker(BuildContext context, FinanceProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text("Системная"),
              leading: const Icon(Icons.brightness_auto),
              onTap: () {
                provider.setThemeMode(ThemeMode.system);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text("Светлая"),
              leading: const Icon(Icons.light_mode),
              onTap: () {
                provider.setThemeMode(ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text("Тёмная"),
              leading: const Icon(Icons.dark_mode),
              onTap: () {
                provider.setThemeMode(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, FinanceProvider provider) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  
  // Список валют
  final currencies = [
    {'name': 'Российские рубли', 'code': 'RUB', 'symbol': '₽'},
    {'name': 'Казахстанские тенге', 'code': 'KZT', 'symbol': '₸'},
    {'name': 'Доллары', 'code': 'USD', 'symbol': '\$'},
    {'name': 'Евро', 'code': 'EUR', 'symbol': '€'},
    {'name': 'Белорусские рубли', 'code': 'BYN', 'symbol': 'Br'},
    {'name': 'Китайские юани', 'code': 'CNY', 'symbol': '¥'},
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
          Text("Выберите валюту", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isDark ? Colors.white : Colors.black)),
          const Divider(),
          ...currencies.map((c) => ListTile(
            leading: Text(c['symbol']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryYellow)),
            title: Text(c['name']!, style: TextStyle(color: isDark ? Colors.white : Colors.black)),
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