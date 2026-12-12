import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/models/routine.dart';
import 'package:dayloop/models/task.dart';
import 'package:dayloop/services/settings_service.dart';
import 'package:dayloop/utils/daily_summary.dart';
import 'package:dayloop/utils/date_format.dart';
import 'package:dayloop/utils/strings.dart';

void main() {
  setUp(SettingsService.reset);

  test('Tarih Türkçe ve İngilizce biçimleniyor', () {
    final date = DateTime(2026, 12, 3, 10, 5);
    expect(formatDate(date), '3 Aralık 2026, Perşembe');
    expect(formatTime(date), '10:05');

    SettingsService.language.value = 'en';
    expect(formatDate(date), 'Thursday, December 3, 2026');
  });

  test('Gün adı bugüne göre yazılıyor', () {
    final now = DateTime(2026, 12, 12, 15);
    expect(formatRelativeDay(DateTime(2026, 12, 12, 9), now), 'Bugün');
    expect(formatRelativeDay(DateTime(2026, 12, 13, 9), now), 'Yarın');
    expect(formatRelativeDay(DateTime(2026, 12, 11, 9), now), 'Dün');
    expect(formatRelativeDay(DateTime(2026, 12, 20), now), '20 Aralık, Pazar');
  });

  test('Günlük özet İngilizce de yazılıyor', () {
    SettingsService.language.value = 'en';
    final now = DateTime(2026, 12, 1, 15);
    final tasks = [
      Task(title: 'Spor', dateTime: DateTime(2026, 12, 1, 8), isDone: true),
      Task(title: 'Ders', dateTime: DateTime(2026, 12, 1, 18)),
    ];
    expect(buildDailySummary(tasks, now), 'You have 2 tasks today, 1 done.');
  });

  test('Hatırlatma zamanı seçilen süre kadar önce', () {
    final task = Task(
      title: 'Toplantı',
      dateTime: DateTime(2026, 12, 3, 10),
      reminderMinutes: 120,
    );
    expect(task.reminderTime, DateTime(2026, 12, 3, 8));
    // Görev Map'e yazılıp geri okununca hatırlatma süresi korunuyor
    final copy = Task.fromMap({...task.toMap(), 'id': 1});
    expect(copy.reminderMinutes, 120);
  });

  test('Hatırlatma seçeneklerinin adları', () {
    const s = S(false);
    expect(s.reminderOption(0), 'Tam saatinde');
    expect(s.reminderOption(15), '15 dakika önce');
    expect(s.reminderOption(60), '1 saat önce');
    expect(s.reminderOption(1440), '1 gün önce');
    expect(const S(true).reminderOption(120), '2 hours before');
  });

  test('Rutin adımı sadece işaretlendiği gün tamamlanmış sayılıyor', () {
    final today = DateTime(2026, 12, 12, 9);
    final step = RoutineStep(text: 'Su iç', doneDate: dayKey(today));
    expect(step.isDoneOn(today), isTrue);
    expect(step.isDoneOn(today.add(const Duration(days: 1))), isFalse);
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
  });
}
