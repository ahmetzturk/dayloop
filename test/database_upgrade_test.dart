import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:dayloop/services/database_service.dart';

import 'test_helpers.dart';

void main() {
  late String path;

  setUp(() async {
    await setUpTestDatabase();
    path = '${Directory.systemTemp.path}/dayloop_upgrade_test.db';
    if (File(path).existsSync()) File(path).deleteSync();
  });

  tearDown(() async {
    await DatabaseService.close();
    DatabaseService.customPath = null;
    if (File(path).existsSync()) File(path).deleteSync();
  });

  test('Eski (sürüm 1) veritabanı yükseltilince veriler kaybolmuyor', () async {
    // Telefonlarda şu an duran eski veritabanının aynısını oluştur
    final old = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE tasks(id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'title TEXT NOT NULL, description TEXT NOT NULL, '
          'dateTime TEXT NOT NULL, hasReminder INTEGER NOT NULL, '
          'isDone INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE notes(id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'title TEXT NOT NULL, content TEXT NOT NULL, createdAt TEXT NOT NULL)',
        );
      },
    );
    await old.insert('tasks', {
      'title': 'Eski görev',
      'description': '',
      'dateTime': DateTime(2026, 12, 1, 10).toIso8601String(),
      'hasReminder': 1,
      'isDone': 0,
    });
    await old.insert('notes', {
      'title': 'Eski not',
      'content': 'İçerik',
      'createdAt': DateTime(2026, 12, 1).toIso8601String(),
    });
    await old.close();

    // Yeni kod aynı dosyayı açınca sürüm 2'ye yükseltir
    DatabaseService.inMemory = false;
    DatabaseService.customPath = path;

    final task = (await DatabaseService.getTasks()).single;
    expect(task.title, 'Eski görev');
    expect(task.reminderMinutes, 0);

    final note = (await DatabaseService.getNotes()).single;
    expect(note.title, 'Eski not');
    expect(note.colorIndex, 0);

    // Yeni tablolar da kullanılabilir durumda
    expect(await DatabaseService.getRoutines(), isEmpty);
    await DatabaseService.saveSetting('language', 'en');
    expect((await DatabaseService.getSettings())['language'], 'en');
  });
}
