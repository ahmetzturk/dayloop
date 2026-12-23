import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:dayloop/models/routine.dart';
import 'package:dayloop/models/task.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/settings_service.dart';
import 'package:dayloop/utils/date_format.dart';
import 'package:dayloop/utils/strings.dart';

// Görev ve rutin hatırlatma bildirimlerini kurar ve iptal eder
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  // Testlerde telefon olmadığı için bildirimler kapatılır
  static bool enabled = true;

  // Rutin bildirimlerinin numarası görevlerle karışmasın diye bu sayıdan başlar
  static const _routineIdStart = 1000000;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'task_reminders',
      'Görev hatırlatmaları',
      channelDescription: 'Saati gelen görevler için bildirim',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  // Uygulama açılırken bir kez çağrılır
  static Future<void> init() async {
    if (!enabled) return;

    // Zamanlanmış bildirim için saat dilimi verisi gerekiyor
    tz_data.initializeTimeZones();
    applyTimeZone();

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_notification'),
    );
    await _plugin.initialize(settings: settings);

    // Android 13 ve sonrasında kullanıcıdan bildirim izni istenir
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // Ayarlardaki saat dilimini bildirimlerin kullandığı saat dilimi yapar
  static void applyTimeZone() {
    final name = SettingsService.timeZone.value;
    tz.setLocalLocation(
      name == SettingsService.autoTimeZone
          ? _phoneLocation()
          : tz.getLocation(name),
    );
  }

  // Paket telefonun saat dilimi adını vermiyor. Bu yüzden şu anki UTC farkı
  // telefonla aynı olan bölge seçilir; önce listedeki bilinen bölgelere bakılır.
  static tz.Location _phoneLocation() {
    final offset = DateTime.now().timeZoneOffset;
    final candidates = [
      ...SettingsService.timeZones.skip(1).map(tz.getLocation),
      ...tz.timeZoneDatabase.locations.values,
    ];
    for (final location in candidates) {
      if (tz.TZDateTime.now(location).timeZoneOffset == offset) {
        return location;
      }
    }
    return tz.UTC;
  }

  // Görevin saati, seçili saat diliminde (duvar saati olarak) yorumlanır
  static tz.TZDateTime _taskReminderTime(Task task) {
    final t = task.reminderTime;
    return tz.TZDateTime(tz.local, t.year, t.month, t.day, t.hour, t.minute);
  }

  // Görevin hatırlatma zamanında bildirim kurar. Bildirimin numarası görevin
  // id'sidir, böylece görev değişince ya da silinince aynı bildirim bulunabilir.
  static Future<void> scheduleTaskReminder(Task task) async {
    if (!enabled || task.id == null) return;

    // Önce eski bildirim varsa kaldırılır
    await cancel(task.id!);

    // Hatırlatma kapalıysa, görev bittiyse ya da zamanı geçtiyse kurulmaz
    final when = _taskReminderTime(task);
    if (!task.hasReminder ||
        task.isDone ||
        when.isBefore(tz.TZDateTime.now(tz.local))) {
      return;
    }

    final s = S.current;
    final String body;
    if (task.reminderMinutes > 0) {
      body = s.reminderBody(task.reminderMinutes, formatTime(task.dateTime));
    } else {
      body = task.description.isEmpty ? s.taskDue : task.description;
    }

    await _plugin.zonedSchedule(
      id: task.id!,
      title: task.title,
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Future<void> cancel(int taskId) async {
    if (!enabled) return;
    await _plugin.cancel(id: taskId);
  }

  // Rutin için her gün aynı saatte tekrar eden bildirim kurar
  static Future<void> scheduleRoutineReminder(Routine routine) async {
    if (!enabled || routine.id == null) return;
    await cancelRoutine(routine.id!);
    if (routine.time == null) return;

    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      routine.hour!,
      routine.minute!,
    );
    // Bugünün saati geçtiyse ilk bildirim yarın gelir
    if (when.isBefore(now)) when = when.add(const Duration(days: 1));

    await _plugin.zonedSchedule(
      id: _routineIdStart + routine.id!,
      title: routine.name,
      body: S.current.routineDue,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      // Sadece saat eşleşsin: bildirim her gün tekrar eder
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelRoutine(int routineId) async {
    if (!enabled) return;
    await _plugin.cancel(id: _routineIdStart + routineId);
  }

  // Saat dilimi ya da dil değişince bütün bildirimler yeniden kurulur
  static Future<void> rescheduleAll() async {
    if (!enabled) return;
    applyTimeZone();
    for (final task in await DatabaseService.getTasks()) {
      await scheduleTaskReminder(task);
    }
    for (final routine in await DatabaseService.getRoutines()) {
      await scheduleRoutineReminder(routine);
    }
  }
}
