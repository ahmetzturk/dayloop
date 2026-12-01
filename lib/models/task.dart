class Task {
  Task({
    this.id,
    required this.title,
    this.description = '',
    required this.dateTime,
    this.hasReminder = true,
    this.isDone = false,
  });

  // Veritabanındaki satır numarası; görev henüz kaydedilmediyse boş
  int? id;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool hasReminder;
  bool isDone;

  // Veritabanına yazmak için görevi Map'e çevirir.
  // SQLite'ta bool tipi yok, bu yüzden true/false yerine 1/0 yazılır.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'hasReminder': hasReminder ? 1 : 0,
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
      isDone: map['isDone'] == 1,
    );
  }
}
