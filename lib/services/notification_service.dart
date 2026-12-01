import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:dayloop/models/task.dart';

// Görev hatırlatma bildirimlerini kurar ve iptal eder
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  // Testlerde telefon olmadığı için bildirimler kapatılır
  static bool enabled = true;

  // Uygulama açılırken bir kez çağrılır
  static Future<void> init() async {
    if (!enabled) return;

    // Zamanlanmış bildirim için saat dilimi verisi gerekiyor
    tz_data.initializeTimeZones();

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);

    // Android 13 ve sonrasında kullanıcıdan bildirim izni istenir
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // Görevin saatinde bildirim kurar. Bildirimin numarası görevin id'sidir,
  // böylece görev değişince ya da silinince aynı bildirim bulunabilir.
  static Future<void> scheduleTaskReminder(Task task) async {
    if (!enabled || task.id == null) return;

    // Önce eski bildirim varsa kaldırılır
    await cancel(task.id!);

    // Hatırlatma kapalıysa, görev bittiyse ya da saati geçtiyse kurulmaz
    if (!task.hasReminder ||
        task.isDone ||
        task.dateTime.isBefore(DateTime.now())) {
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminders',
        'Görev hatırlatmaları',
        channelDescription: 'Saati gelen görevler için bildirim',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _plugin.zonedSchedule(
      id: task.id!,
      title: task.title,
      body: task.description.isEmpty
          ? 'Görevin zamanı geldi'
          : task.description,
      scheduledDate: tz.TZDateTime.from(task.dateTime, tz.local),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Future<void> cancel(int taskId) async {
    if (!enabled) return;
    await _plugin.cancel(id: taskId);
  }
}
