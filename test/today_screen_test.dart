import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/screens/today/today_screen.dart';
import 'package:dayloop/services/database_service.dart';

import 'test_helpers.dart';

void main() {
  setUp(setUpTestDatabase);

  testWidgets('Sadece bugünün görevleri gösteriliyor', (
    WidgetTester tester,
  ) async {
    final now = DateTime.now();
    await DatabaseService.insertTask(
      Task(
        title: 'Bugünkü görev',
        dateTime: DateTime(now.year, now.month, now.day, 23, 59),
      ),
    );
    await DatabaseService.insertTask(
      Task(title: 'Yarınki görev', dateTime: now.add(const Duration(days: 1))),
    );

    await tester.pumpWidget(testApp(const TodayScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Bugünkü görev'), findsOneWidget);
    expect(find.text('Yarınki görev'), findsNothing);
    expect(find.textContaining('Bugün 1 işin var'), findsOneWidget);
  });

  testWidgets('Bugün tamamlanan görev özete yansıyor', (
    WidgetTester tester,
  ) async {
    final now = DateTime.now();
    await DatabaseService.insertTask(
      Task(
        title: 'Akşam yürüyüşü',
        dateTime: DateTime(now.year, now.month, now.day, 23, 59),
      ),
    );
    await tester.pumpWidget(testApp(const TodayScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(find.textContaining('1 tanesi tamamlandı'), findsOneWidget);
  });

  testWidgets('Bugün ekranındaki + ile görev ekleniyor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(const TodayScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Günün özeti'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Fatura öde',
    );
    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect((await DatabaseService.getTasks()).single.title, 'Fatura öde');
  });
}
