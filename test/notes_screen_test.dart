import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/models/note.dart';
import 'package:dayloop/screens/notes/notes_screen.dart';
import 'package:dayloop/services/database_service.dart';

import 'test_helpers.dart';

void main() {
  setUp(setUpTestDatabase);

  testWidgets('Not yokken bilgi mesajı görünüyor', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));
    // Notların veritabanından yüklenmesini bekle
    await tester.pumpAndSettle();

    expect(find.textContaining('Henüz not yok'), findsOneWidget);
  });

  testWidgets('Başlık boşken not kaydedilmiyor', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    // Form ekranında kalınır ve hata mesajı görünür
    expect(find.text('Başlık boş olamaz'), findsOneWidget);
    expect(find.text('Yeni Not'), findsOneWidget);
  });

  testWidgets('Eklenen not listede görünüyor ve kaydediliyor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Alışveriş listesi',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'İçerik'),
      'Süt, ekmek, yumurta',
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Alışveriş listesi'), findsOneWidget);
    expect(find.text('Süt, ekmek, yumurta'), findsOneWidget);
    final notes = await DatabaseService.getNotes();
    expect(notes.single.title, 'Alışveriş listesi');
  });

  testWidgets('Veritabanındaki notlar ekranda görünüyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertNote(
      Note(title: 'Kayıtlı not', createdAt: DateTime(2026, 12, 2, 10)),
    );

    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Kayıtlı not'), findsOneWidget);
  });

  testWidgets('Sola kaydırılan not siliniyor', (WidgetTester tester) async {
    await DatabaseService.insertNote(
      Note(title: 'Silinecek not', createdAt: DateTime(2026, 12, 2, 10)),
    );
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Silinecek not'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Silinecek not'), findsNothing);
    expect(await DatabaseService.getNotes(), isEmpty);
  });
}
