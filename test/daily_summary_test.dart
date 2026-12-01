import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/utils/daily_summary.dart';

void main() {
  final now = DateTime(2026, 12, 1, 15);

  test('Görev yoksa bilgi cümlesi döner', () {
    expect(buildDailySummary([], now), 'Bugün için planlanmış görev yok.');
  });

  test('Görev sayısı ve tamamlananlar sayılıyor', () {
    final tasks = [
      Task(title: 'Spor', dateTime: DateTime(2026, 12, 1, 8), isDone: true),
      Task(title: 'Ders', dateTime: DateTime(2026, 12, 1, 18)),
    ];
    expect(
      buildDailySummary(tasks, now),
      'Bugün 2 işin var, 1 tanesi tamamlandı.',
    );
  });

  test('Saati geçen görev ayrıca belirtiliyor', () {
    final tasks = [
      Task(title: 'Kargo', dateTime: DateTime(2026, 12, 1, 12)),
      Task(title: 'Ders', dateTime: DateTime(2026, 12, 1, 18)),
    ];
    expect(
      buildDailySummary(tasks, now),
      'Bugün 2 işin var, 0 tanesi tamamlandı. 1 görevin saati geçti.',
    );
  });

  test('Hepsi bittiyse tebrik ediliyor', () {
    final tasks = [
      Task(title: 'Spor', dateTime: DateTime(2026, 12, 1, 8), isDone: true),
    ];
    expect(buildDailySummary(tasks, now), contains('tebrikler'));
  });

  test('isSameDay saati önemsemiyor', () {
    expect(
      isSameDay(DateTime(2026, 12, 1, 0), DateTime(2026, 12, 1, 23)),
      isTrue,
    );
    expect(isSameDay(DateTime(2026, 12, 1), DateTime(2026, 12, 2)), isFalse);
  });
}
