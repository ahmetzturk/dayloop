import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'package:dayloop/models/note.dart';
import 'package:dayloop/models/routine.dart';
import 'package:dayloop/models/task.dart';

// Uygulamanın SQLite veritabanı. Tüm ekranlar veriye bu sınıf üzerinden ulaşır.
class DatabaseService {
  static Database? _database;

  // Görevler her değiştiğinde artar. Görevler ve Bugün ekranı bunu dinler,
  // böylece bir ekranda yapılan değişiklik diğerinde de hemen görünür.
  static final tasksChanged = ValueNotifier<int>(0);

  // Testlerde veritabanı diske değil belleğe açılır
  static bool inMemory = false;
  // Testlerde belirli bir dosya kullanmak için (sürüm yükseltme testi)
  static String? customPath;

  // Veritabanı ilk kullanımda bir kez açılır, sonra aynı bağlantı kullanılır
  static Future<Database> get database async {
    _database ??= await _open();
    return _database!;
  }

  static Future<Database> _open() async {
    final path =
        customPath ??
        (inMemory
            ? inMemoryDatabasePath
            : join(await getDatabasesPath(), 'dayloop.db'));

    return openDatabase(
      path,
      // Sürüm 2: hatırlatma zamanı, not rengi, ayarlar ve rutinler eklendi
      version: 2,
      // Veritabanı ilk kez oluşturulurken bütün tablolar kurulur
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            dateTime TEXT NOT NULL,
            hasReminder INTEGER NOT NULL,
            reminderMinutes INTEGER NOT NULL DEFAULT 0,
            isDone INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            colorIndex INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL
          )
        ''');
        await _createVersion2Tables(db);
      },
      // Telefonda eski (sürüm 1) veritabanı varsa veriler silinmeden
      // yeni sütunlar ve tablolar eklenir
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE tasks ADD COLUMN reminderMinutes INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE notes ADD COLUMN colorIndex INTEGER NOT NULL DEFAULT 0',
          );
          await _createVersion2Tables(db);
        }
      },
    );
  }

  static Future<void> _createVersion2Tables(Database db) async {
    // Ayarlar anahtar-değer çiftleri olarak saklanır (ör. language = en)
    await db.execute('''
      CREATE TABLE settings(
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE routines(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        time TEXT,
        iconIndex INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE routine_steps(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        routineId INTEGER NOT NULL,
        text TEXT NOT NULL,
        position INTEGER NOT NULL,
        doneDate TEXT
      )
    ''');
  }

  static Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  // ---------- Görevler ----------

  // Tüm görevleri tarihe göre sıralı getirir
  static Future<List<Task>> getTasks() async {
    final db = await database;
    final rows = await db.query('tasks', orderBy: 'dateTime');
    return rows.map((row) => Task.fromMap(row)).toList();
  }

  // Yeni görevi kaydeder ve veritabanının verdiği id'yi göreve yazar
  static Future<void> insertTask(Task task) async {
    final db = await database;
    task.id = await db.insert('tasks', task.toMap());
    tasksChanged.value++;
  }

  static Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    tasksChanged.value++;
  }

  static Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    tasksChanged.value++;
  }

  // ---------- Notlar ----------

  // Tüm notları getirir, en yeni not en üstte
  static Future<List<Note>> getNotes() async {
    final db = await database;
    final rows = await db.query('notes', orderBy: 'createdAt DESC');
    return rows.map((row) => Note.fromMap(row)).toList();
  }

  // Yeni notu kaydeder ve veritabanının verdiği id'yi nota yazar
  static Future<void> insertNote(Note note) async {
    final db = await database;
    note.id = await db.insert('notes', note.toMap());
  }

  static Future<void> updateNote(Note note) async {
    final db = await database;
    await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  static Future<void> deleteNote(int id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Rutinler ----------

  // Tüm rutinleri adımlarıyla birlikte getirir
  static Future<List<Routine>> getRoutines() async {
    final db = await database;
    final rows = await db.query('routines', orderBy: 'id');
    final routines = <Routine>[];
    for (final row in rows) {
      final stepRows = await db.query(
        'routine_steps',
        where: 'routineId = ?',
        whereArgs: [row['id']],
        orderBy: 'position',
      );
      final steps = stepRows.map((s) => RoutineStep.fromMap(s)).toList();
      routines.add(Routine.fromMap(row, steps));
    }
    return routines;
  }

  // Rutini ve adımlarını kaydeder, verilen id'leri nesnelere yazar
  static Future<void> insertRoutine(Routine routine) async {
    final db = await database;
    routine.id = await db.insert('routines', routine.toMap());
    await _insertSteps(db, routine);
  }

  // Rutin değişince adımları silinip sırasıyla yeniden yazılır
  static Future<void> updateRoutine(Routine routine) async {
    final db = await database;
    await db.update(
      'routines',
      routine.toMap(),
      where: 'id = ?',
      whereArgs: [routine.id],
    );
    await db.delete(
      'routine_steps',
      where: 'routineId = ?',
      whereArgs: [routine.id],
    );
    await _insertSteps(db, routine);
  }

  static Future<void> _insertSteps(Database db, Routine routine) async {
    for (var i = 0; i < routine.steps.length; i++) {
      final step = routine.steps[i];
      step.id = null;
      step.id = await db.insert('routine_steps', step.toMap(routine.id!, i));
    }
  }

  static Future<void> deleteRoutine(int id) async {
    final db = await database;
    await db.delete('routine_steps', where: 'routineId = ?', whereArgs: [id]);
    await db.delete('routines', where: 'id = ?', whereArgs: [id]);
  }

  // Adım işaretlenince ya da işaret kaldırılınca sadece o gün güncellenir
  static Future<void> updateStepDone(RoutineStep step) async {
    final db = await database;
    await db.update(
      'routine_steps',
      {'doneDate': step.doneDate},
      where: 'id = ?',
      whereArgs: [step.id],
    );
  }

  // ---------- Ayarlar ----------

  static Future<Map<String, String>> getSettings() async {
    final db = await database;
    final rows = await db.query('settings');
    return {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };
  }

  // Ayar varsa değeri değişir, yoksa eklenir
  static Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
