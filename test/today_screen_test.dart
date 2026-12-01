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

    await tester.pumpWidget(const MaterialApp(home: TodayScreen()));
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
    await tester.pumpWidget(const MaterialApp(home: TodayScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(find.textContaining('1 tanesi tamamlandı'), findsOneWidget);
  });
}
