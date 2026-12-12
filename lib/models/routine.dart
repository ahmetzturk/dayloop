// Rutin: her gün tekrar eden, adım adım işaretlenen işler (ör. Sabah rutini)
class Routine {
  Routine({
    this.id,
    required this.name,
    this.time,
    this.iconIndex = 0,
    required this.steps,
  });

  int? id;
  final String name;
  // Her gün hatırlatılacak saat, "07:30" biçiminde; hatırlatma yoksa boş
  final String? time;
  // Rutin kartındaki simgenin sırası (RoutineCard.icons listesinde)
  final int iconIndex;
  final List<RoutineStep> steps;

  int? get hour => time == null ? null : int.parse(time!.split(':')[0]);
  int? get minute => time == null ? null : int.parse(time!.split(':')[1]);

  // Verilen günde kaç adımın işaretlendiği
  int doneCount(DateTime day) => steps.where((s) => s.isDoneOn(day)).length;

  Map<String, Object?> toMap() {
    return {'id': id, 'name': name, 'time': time, 'iconIndex': iconIndex};
  }

  // Adımlar ayrı tablodan okunur, bu yüzden ayrıca verilir
  factory Routine.fromMap(Map<String, Object?> map, List<RoutineStep> steps) {
    return Routine(
      id: map['id'] as int,
      name: map['name'] as String,
      time: map['time'] as String?,
      iconIndex: map['iconIndex'] as int,
      steps: steps,
    );
  }
}

// Rutinin bir adımı. Adım her gün yeniden işaretlenir: hangi gün
// işaretlendiği saklanır, o gün bugünse adım tamamlanmış sayılır.
class RoutineStep {
  RoutineStep({this.id, required this.text, this.doneDate});

  int? id;
  final String text;
  // İşaretlendiği gün, "2026-12-12" biçiminde; işaretli değilse boş
  String? doneDate;

  bool isDoneOn(DateTime day) => doneDate == dayKey(day);

  Map<String, Object?> toMap(int routineId, int position) {
    return {
      'id': id,
      'routineId': routineId,
      'text': text,
      'position': position,
      'doneDate': doneDate,
    };
  }

  factory RoutineStep.fromMap(Map<String, Object?> map) {
    return RoutineStep(
      id: map['id'] as int,
      text: map['text'] as String,
      doneDate: map['doneDate'] as String?,
    );
  }
}

// Günü saatsiz metne çevirir, ör. 2026-12-12
String dayKey(DateTime day) {
  final month = day.month.toString().padLeft(2, '0');
  final d = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$d';
}
