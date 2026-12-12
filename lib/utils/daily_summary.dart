import 'package:dayloop/models/task.dart';
import 'package:dayloop/services/settings_service.dart';

// İki tarih aynı günü mü gösteriyor (saat önemsiz)
bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// Bugünün görevlerinden kısa bir özet cümlesi üretir.
// Yapay zeka kullanılmaz, görevler sayılır.
String buildDailySummary(List<Task> todayTasks, DateTime now) {
  final isEn = SettingsService.language.value == 'en';
  if (todayTasks.isEmpty) {
    return isEn
        ? 'No tasks planned for today.'
        : 'Bugün için planlanmış görev yok.';
  }

  final total = todayTasks.length;
  final done = todayTasks.where((task) => task.isDone).length;
  final late = todayTasks
      .where((task) => !task.isDone && task.dateTime.isBefore(now))
      .length;

  var summary = isEn
      ? 'You have $total ${total == 1 ? 'task' : 'tasks'} today, $done done.'
      : 'Bugün $total işin var, $done tanesi tamamlandı.';
  if (done == total) {
    summary += isEn ? ' All done, well done!' : ' Hepsini bitirdin, tebrikler!';
  } else if (late > 0) {
    summary += isEn
        ? ' $late ${late == 1 ? 'task is' : 'tasks are'} overdue.'
        : ' $late görevin saati geçti.';
  }
  return summary;
}
