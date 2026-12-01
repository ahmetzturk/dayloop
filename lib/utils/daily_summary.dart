import 'package:dayloop/models/task.dart';

// İki tarih aynı günü mü gösteriyor (saat önemsiz)
bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// Bugünün görevlerinden kısa bir özet cümlesi üretir.
// Yapay zeka kullanılmaz, görevler sayılır.
String buildDailySummary(List<Task> todayTasks, DateTime now) {
  if (todayTasks.isEmpty) {
    return 'Bugün için planlanmış görev yok.';
  }

  final total = todayTasks.length;
  final done = todayTasks.where((task) => task.isDone).length;
  final late = todayTasks
      .where((task) => !task.isDone && task.dateTime.isBefore(now))
      .length;

  var summary = 'Bugün $total işin var, $done tanesi tamamlandı.';
  if (done == total) {
    summary += ' Hepsini bitirdin, tebrikler!';
  } else if (late > 0) {
    summary += ' $late görevin saati geçti.';
  }
  return summary;
}
