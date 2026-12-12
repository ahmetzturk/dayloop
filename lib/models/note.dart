class Note {
  Note({
    this.id,
    required this.title,
    this.content = '',
    this.colorIndex = 0,
    required this.createdAt,
  });

  // Veritabanındaki satır numarası; not henüz kaydedilmediyse boş
  int? id;
  final String title;
  final String content;
  // Not kartının rengi, AppTheme.noteColors listesindeki sırası
  final int colorIndex;
  final DateTime createdAt;

  // Veritabanına yazmak için notu Map'e çevirir
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'colorIndex': colorIndex,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Veritabanından okunan satırdan Note nesnesi oluşturur
  factory Note.fromMap(Map<String, Object?> map) {
    return Note(
      id: map['id'] as int,
      title: map['title'] as String,
      content: map['content'] as String,
      colorIndex: map['colorIndex'] as int? ?? 0,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
