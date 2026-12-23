import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/app.dart';
import 'package:dayloop/models/note.dart';
import 'package:dayloop/models/task.dart';
import 'package:dayloop/screens/notes/notes_screen.dart';
import 'package:dayloop/screens/tasks/add_task_screen.dart';
import 'package:dayloop/screens/tasks/tasks_screen.dart';
import 'package:dayloop/screens/today/today_screen.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/settings_service.dart';
import 'package:dayloop/theme/app_theme.dart';
import 'package:dayloop/widgets/note_card.dart';

import 'test_helpers.dart';

// Arayüzün görünüşüyle ilgili testler
void main() {
  setUp(setUpTestDatabase);

  testWidgets('Saati geçen görevde uyarı var, tamamlananda yok', (
    WidgetTester tester,
  ) async {
    final past = DateTime.now().subtract(const Duration(days: 1));
    await DatabaseService.insertTask(Task(title: 'Geciken', dateTime: past));
    await DatabaseService.insertTask(
      Task(title: 'Biten', dateTime: past, isDone: true),
    );
    await tester.pumpWidget(testApp(const TasksScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Saati geçti'), findsOneWidget);
    // Gün başlığının yanındaki sayaç
    expect(find.text('1 / 2'), findsOneWidget);
  });

  testWidgets('Bugün ekranında tamamlanan görev alta iniyor', (
    WidgetTester tester,
  ) async {
    final now = DateTime.now();
    for (final (minute, title) in [(58, 'Birinci'), (59, 'İkinci')]) {
      await DatabaseService.insertTask(
        Task(
          title: title,
          dateTime: DateTime(now.year, now.month, now.day, 23, minute),
        ),
      );
    }
    await tester.pumpWidget(testApp(const TodayScreen()));
    await tester.pumpAndSettle();
    expect(find.text('0/2'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1/2'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Birinci')).dy,
      greaterThan(tester.getTopLeft(find.text('İkinci')).dy),
    );
  });

  testWidgets('Not kartları yazı kısa olsa da aynı genişlikte', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertNote(
      Note(title: 'A', content: 'Kısa', createdAt: DateTime(2026, 12, 2)),
    );
    await DatabaseService.insertNote(
      Note(
        title: 'B',
        content: 'Satıra sığmayacak kadar uzun bir not içeriği ' * 3,
        createdAt: DateTime(2026, 12, 2),
      ),
    );
    await tester.pumpWidget(testApp(const NotesScreen()));
    await tester.pumpAndSettle();

    final cards = find.byType(NoteCard);
    expect(cards, findsNWidgets(2));
    expect(
      tester.getSize(cards.at(0)).width,
      tester.getSize(cards.at(1)).width,
    );
  });

  test('Koyu temada her not renginin bir karşılığı var', () {
    expect(AppTheme.darkNoteColors.length, AppTheme.noteColors.length);
  });

  // Küçük bir telefonda en büyük yazıyla taşma olursa Flutter hata verir ve
  // test kırmızı olur
  for (final language in ['tr', 'en']) {
    testWidgets('Büyük yazıda ekranlar taşmıyor ($language)', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SettingsService.textScale.value = 1.3;
      SettingsService.language.value = language;
      final now = DateTime.now();
      await DatabaseService.insertTask(
        Task(
          title: 'Mobile Programming projesinin son teslimi',
          dateTime: DateTime(now.year, now.month, now.day),
        ),
      );
      await DatabaseService.insertNote(
        Note(
          title: 'Uzun başlıklı bir alışveriş listesi',
          content: 'Süt, ekmek, yumurta',
          createdAt: now,
        ),
      );

      await tester.pumpWidget(const DayloopApp());
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byType(NavigationDestination).at(i));
        await tester.pumpAndSettle();
      }

      // Görev formu: en uzun hatırlatma metni seçiliyken
      final context = tester.element(find.byType(NavigationBar));
      Navigator.push(
        context,
        MaterialPageRoute<Task>(
          builder: (context) => AddTaskScreen(
            task: Task(title: 'Deneme', dateTime: now, reminderMinutes: 30),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DropdownButton<int>), findsOneWidget);
    });
  }
}
