class Task {
  Task({
    this.id,
    required this.title,
    this.description = '',
    required this.dateTime,
    this.hasReminder = true,
    this.reminderMinutes = 0,
    this.isDone = false,
  });

  // Kullanıcının seçebileceği hatırlatma zamanları: görevden kaç dakika önce
  static const reminderOptions = [0, 15, 30, 60, 120, 1440];

  // Veritabanındaki satır numarası; görev henüz kaydedilmediyse boş
  int? id;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool hasReminder;
  // Hatırlatmanın görevden kaç dakika önce geleceği; 0 ise tam saatinde
  final int reminderMinutes;
  bool isDone;

  // Bildirimin geleceği an
  DateTime get reminderTime =>
      dateTime.subtract(Duration(minutes: reminderMinutes));

  // Veritabanına yazmak için görevi Map'e çevirir.
  // SQLite'ta bool tipi yok, bu yüzden true/false yerine 1/0 yazılır.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'hasReminder': hasReminder ? 1 : 0,
      'reminderMinutes': reminderMinutes,
      'isDone': isDone ? 1 : 0,
    };
  }

  // Veritabanından okunan satırdan Task nesnesi oluşturur
  factory Task.fromMap(Map<String, Object?> map) {
    return Task(
      id: map['id'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      dateTime: DateTime.parse(map['dateTime'] as String),
      hasReminder: map['hasReminder'] == 1,
      reminderMinutes: map['reminderMinutes'] as int? ?? 0,
      isDone: map['isDone'] == 1,
    );
  }
}
