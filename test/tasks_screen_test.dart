import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/screens/tasks/tasks_screen.dart';
import 'package:dayloop/services/database_service.dart';

import 'test_helpers.dart';

void main() {
  setUp(setUpTestDatabase);

  testWidgets('Görev yokken bilgi mesajı görünüyor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(const TasksScreen()));
    // Görevlerin veritabanından yüklenmesini bekle
    await tester.pumpAndSettle();

    expect(find.textContaining('Henüz görev yok'), findsOneWidget);
  });

  testWidgets('Başlık boşken görev kaydedilmiyor', (WidgetTester tester) async {
    await tester.pumpWidget(testApp(const TasksScreen()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Kaydet düğmesi formun altında, önce ona kaydırılır
    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    // Form ekranında kalınır ve hata mesajı görünür
    expect(find.text('Başlık boş olamaz'), findsOneWidget);
    expect(find.text('Yeni Görev'), findsOneWidget);
  });

  testWidgets('Eklenen görev listede görünüyor', (WidgetTester tester) async {
    await tester.pumpWidget(testApp(const TasksScreen()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Diş hekimi randevusu',
    );
    // Kaydet düğmesi formun altında, önce ona kaydırılır
    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Diş hekimi randevusu'), findsOneWidget);
    expect(find.textContaining('Henüz görev yok'), findsNothing);
  });

  testWidgets('Kutucuğa basınca görev tamamlanıyor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(const TasksScreen()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Sabah koşusu',
    );
    // Kaydet düğmesi formun altında, önce ona kaydırılır
    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, isTrue);
  });

  testWidgets('Veritabanındaki görevler ekranda görünüyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertTask(
      Task(title: 'Kayıtlı görev', dateTime: DateTime(2026, 12, 2, 10)),
    );

    await tester.pumpWidget(testApp(const TasksScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Kayıtlı görev'), findsOneWidget);
  });

  testWidgets('Tamamlanan görev veritabanına yazılıyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertTask(
      Task(title: 'Kitap oku', dateTime: DateTime(2026, 12, 2, 21)),
    );
    await tester.pumpWidget(testApp(const TasksScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    final tasks = await DatabaseService.getTasks();
    expect(tasks.first.isDone, isTrue);
  });

  testWidgets('Göreve dokununca düzenlenebiliyor', (WidgetTester tester) async {
    await DatabaseService.insertTask(
      Task(title: 'Eski başlık', dateTime: DateTime(2026, 12, 2, 10)),
    );
    await tester.pumpWidget(testApp(const TasksScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Eski başlık'));
    await tester.pumpAndSettle();
    expect(find.text('Görevi Düzenle'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Yeni başlık',
    );
    // Kaydet düğmesi formun altında, önce ona kaydırılır
    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Yeni başlık'), findsOneWidget);
    final tasks = await DatabaseService.getTasks();
    expect(tasks.single.title, 'Yeni başlık');
  });

  testWidgets('Sola kaydırılan görev siliniyor', (WidgetTester tester) async {
    await DatabaseService.insertTask(
      Task(title: 'Silinecek görev', dateTime: DateTime(2026, 12, 2, 10)),
    );
    await tester.pumpWidget(testApp(const TasksScreen()));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Silinecek görev'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Silinecek görev'), findsNothing);
    expect(await DatabaseService.getTasks(), isEmpty);
  });

  testWidgets('Yapay zeka alanı sadece yeni görevde görünüyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertTask(
      Task(title: 'Var olan görev', dateTime: DateTime(2026, 12, 2, 10)),
    );
    await tester.pumpWidget(testApp(const TasksScreen()));
    await tester.pumpAndSettle();

    // Yeni görev ekranında var
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Formu doldur'), findsOneWidget);
    // Uygulama Türkçe olduğu için geri düğmesi türüyle bulunur
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Düzenleme ekranında yok
    await tester.tap(find.text('Var olan görev'));
    await tester.pumpAndSettle();
    expect(find.text('Formu doldur'), findsNothing);
  });

  testWidgets('Seçilen hatırlatma zamanı kaydediliyor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(const TasksScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Proje toplantısı',
    );

    // Hatırlatma listesini açıp "30 dakika önce"yi seç
    final dropdown = find.byType(DropdownButton<int>);
    await tester.ensureVisible(dropdown);
    await tester.pumpAndSettle();
    expect(find.text('Tam saatinde'), findsOneWidget);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 dakika önce').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    final task = (await DatabaseService.getTasks()).single;
    expect(task.hasReminder, isTrue);
    expect(task.reminderMinutes, 30);
    expect(
      task.reminderTime,
      task.dateTime.subtract(const Duration(minutes: 30)),
    );
  });

  testWidgets('Hatırlatması açık görevde zil simgesi görünüyor', (
    WidgetTester tester,
  ) async {
    final now = DateTime.now();
    await DatabaseService.insertTask(
      Task(title: 'Zilli görev', dateTime: now.add(const Duration(days: 1))),
    );
    await DatabaseService.insertTask(
      Task(
        title: 'Sessiz görev',
        dateTime: now.add(const Duration(days: 1)),
        hasReminder: false,
      ),
    );
    await tester.pumpWidget(testApp(const TasksScreen()));
    await tester.pumpAndSettle();

    // İki görevden sadece birinde zil var
    expect(find.byIcon(Icons.notifications_none), findsOneWidget);
    // Görevler gün başlığının altında listeleniyor
    expect(find.text('Yarın'), findsOneWidget);
  });
}
