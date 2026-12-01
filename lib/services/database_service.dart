import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'package:dayloop/models/note.dart';
import 'package:dayloop/models/task.dart';

// Uygulamanın SQLite veritabanı. Tüm ekranlar veriye bu sınıf üzerinden ulaşır.
class DatabaseService {
  static Database? _database;

  // Görevler her değiştiğinde artar. Görevler ve Bugün ekranı bunu dinler,
  // böylece bir ekranda yapılan değişiklik diğerinde de hemen görünür.
  static final tasksChanged = ValueNotifier<int>(0);

  // Testlerde veritabanı diske değil belleğe açılır
  static bool inMemory = false;

  // Veritabanı ilk kullanımda bir kez açılır, sonra aynı bağlantı kullanılır
  static Future<Database> get database async {
    _database ??= await _open();
    return _database!;
  }

  static Future<Database> _open() async {
    final path = inMemory
        ? inMemoryDatabasePath
        : join(await getDatabasesPath(), 'dayloop.db');

    return openDatabase(
      path,
      version: 1,
      // Tablolar sadece veritabanı ilk oluşturulurken kurulur
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            dateTime TEXT NOT NULL,
            hasReminder INTEGER NOT NULL,
            isDone INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  static Future<void> close() async {
    await _database?.close();
    _database = null;
  }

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

  static Future<void> deleteNote(int id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
