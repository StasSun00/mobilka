import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    // Берём часовой пояс устройства, чтобы напоминание приходило в 21:00 по местному времени
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (e) {
      debugPrint('Не удалось определить часовой пояс устройства, используется UTC: $e');
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings);
    
    // Запрос разрешений для Android 13+
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();
    }
  }

  // ТОТ САМЫЙ МЕТОД, КОТОРОГО НЕ ХВАТАЛО
  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'budget_alerts', // ID канала
      'Уведомления о бюджете', // Имя канала
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notifications.show(id, title, body, platformDetails);
  }

  // Метод для ежедневного планирования
  static Future<void> scheduleDailyNotification(bool enabled) async {
  await _notifications.cancel(101); 

  if (!enabled) {
    print("Уведомления отключены пользователем");
    return;
  }

  try {
    await _notifications.zonedSchedule(
      101,
      'Финансовый навигатор',
      'Пора записать расходы!',
      _nextInstanceOfNinePM(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder', // Поменяй ID канала (создаст новый с чистыми настройками)
          'Напоминания',
          importance: Importance.max, // Максимальная важность
          priority: Priority.high,
          ongoing: false, 
          autoCancel: true,
          showWhen: true,
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // ИСПОЛЬЗУЕМ EXACT_ALLOW_WHILE_IDLE
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, 
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
    print("Уведомление успешно встало в очередь ОС");
  } catch (e) {
    print("ОШИБКА ПЛАНИРОВАНИЯ: $e");
  }
}

  static tz.TZDateTime _nextInstanceOfNinePM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, 21);
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    print("--- DEBUG NOTIFICATIONS ---");
    print("Device Time (now): $now");
    print("Scheduled Time: $scheduledDate");
    print("---------------------------");

    return scheduledDate;
  }
}