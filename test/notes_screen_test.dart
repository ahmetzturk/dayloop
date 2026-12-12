import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/models/note.dart';
import 'package:dayloop/screens/notes/notes_screen.dart';
import 'package:dayloop/services/database_service.dart';

import 'test_helpers.dart';

void main() {
  setUp(setUpTestDatabase);

  testWidgets('Not yokken bilgi mesajı görünüyor', (WidgetTester tester) async {
    await tester.pumpWidget(testApp(const NotesScreen()));
    // Notların veritabanından yüklenmesini bekle
    await tester.pumpAndSettle();

    expect(find.textContaining('Henüz not yok'), findsOneWidget);
  });

  testWidgets('Başlık boşken not kaydedilmiyor', (WidgetTester tester) async {
    await tester.pumpWidget(testApp(const NotesScreen()));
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
    await tester.pumpWidget(testApp(const NotesScreen()));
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

    await tester.pumpWidget(testApp(const NotesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Kayıtlı not'), findsOneWidget);
  });

  testWidgets('Sola kaydırılan not siliniyor', (WidgetTester tester) async {
    await DatabaseService.insertNote(
      Note(title: 'Silinecek not', createdAt: DateTime(2026, 12, 2, 10)),
    );
    await tester.pumpWidget(testApp(const NotesScreen()));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Silinecek not'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Silinecek not'), findsNothing);
    expect(await DatabaseService.getNotes(), isEmpty);
  });

  testWidgets('Nota dokununca düzenlenip rengi değiştirilebiliyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertNote(
      Note(title: 'Eski not', createdAt: DateTime(2026, 12, 2, 10)),
    );
    await tester.pumpWidget(testApp(const NotesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Eski not'));
    await tester.pumpAndSettle();
    expect(find.text('Notu Düzenle'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Yeni not',
    );
    // Üçüncü rengi (mor) seç
    await tester.tap(find.byKey(const ValueKey('color_2')));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Yeni not'), findsOneWidget);
    final note = (await DatabaseService.getNotes()).single;
    expect(note.title, 'Yeni not');
    expect(note.colorIndex, 2);
  });

  testWidgets('Arama kutusu notları süzüyor', (WidgetTester tester) async {
    await DatabaseService.insertNote(
      Note(
        title: 'Market',
        content: 'Süt, ekmek',
        createdAt: DateTime(2026, 12, 1),
      ),
    );
    await DatabaseService.insertNote(
      Note(title: 'Kitaplar', createdAt: DateTime(2026, 12, 2)),
    );
    await tester.pumpWidget(testApp(const NotesScreen()));
    await tester.pumpAndSettle();

    // İçerikte geçen kelimeyle arama
    await tester.enterText(find.byType(TextField), 'ekmek');
    await tester.pumpAndSettle();
    expect(find.text('Market'), findsOneWidget);
    expect(find.text('Kitaplar'), findsNothing);

    await tester.enterText(find.byType(TextField), 'yok böyle');
    await tester.pumpAndSettle();
    expect(find.text('Aramayla eşleşen not yok.'), findsOneWidget);
  });
}
