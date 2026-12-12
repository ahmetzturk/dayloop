import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/models/routine.dart';
import 'package:dayloop/screens/routines/routines_screen.dart';
import 'package:dayloop/services/database_service.dart';

import 'test_helpers.dart';

void main() {
  setUp(setUpTestDatabase);

  // Formun altındaki Kaydet düğmesine kaydırıp basar
  Future<void> tapSave(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
  }

  testWidgets('Rutin yokken bilgi mesajı görünüyor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(const RoutinesScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Henüz rutin yok'), findsOneWidget);
  });

  testWidgets('Adımlarıyla birlikte yeni rutin ekleniyor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(const RoutinesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Yeni Rutin'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Rutin adı'),
      'Sabah rutini',
    );
    // İki adım ekle
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni adım'),
      'Su iç',
    );
    await tester.tap(find.byTooltip('Adım ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni adım'),
      'Kahvaltı yap',
    );
    await tester.tap(find.byTooltip('Adım ekle'));
    await tester.pumpAndSettle();
    await tapSave(tester);

    expect(find.text('Sabah rutini'), findsOneWidget);
    expect(find.text('Su iç'), findsOneWidget);
    expect(find.text('0 / 2'), findsOneWidget);
    final routine = (await DatabaseService.getRoutines()).single;
    expect(routine.steps.map((s) => s.text), ['Su iç', 'Kahvaltı yap']);
  });

  testWidgets('Adımsız rutin kaydedilmiyor', (WidgetTester tester) async {
    await tester.pumpWidget(testApp(const RoutinesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Rutin adı'),
      'Boş rutin',
    );
    await tapSave(tester);

    // Formda kalınır ve uyarı görünür
    expect(find.text('En az bir adım ekle'), findsOneWidget);
    expect(find.text('Yeni Rutin'), findsOneWidget);
    expect(await DatabaseService.getRoutines(), isEmpty);
  });

  testWidgets('Adım işaretlenince ilerleme artıyor ve kaydediliyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertRoutine(
      Routine(
        name: 'Akşam rutini',
        steps: [
          RoutineStep(text: 'Kitap oku'),
          RoutineStep(text: 'Uyu'),
        ],
      ),
    );
    await tester.pumpWidget(testApp(const RoutinesScreen()));
    await tester.pumpAndSettle();

    // İlk adım "Sıradaki" olarak işaretli
    expect(find.text('Sıradaki'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1 / 2'), findsOneWidget);
    final step = (await DatabaseService.getRoutines()).single.steps.first;
    expect(step.isDoneOn(DateTime.now()), isTrue);
  });

  testWidgets('Dünkü işaretler bugün boş görünüyor', (
    WidgetTester tester,
  ) async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    await DatabaseService.insertRoutine(
      Routine(
        name: 'Spor',
        steps: [RoutineStep(text: 'Koşu', doneDate: dayKey(yesterday))],
      ),
    );
    await tester.pumpWidget(testApp(const RoutinesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('0 / 1'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
  });

  testWidgets('Bütün adımlar bitince rutin tamamlanıyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertRoutine(
      Routine(
        name: 'Kısa rutin',
        steps: [RoutineStep(text: 'Tek adım')],
      ),
    );
    await tester.pumpWidget(testApp(const RoutinesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(find.textContaining('Bugün tamamlandı'), findsOneWidget);
  });

  testWidgets('Rutine dokununca düzenleniyor, işaretler korunuyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertRoutine(
      Routine(
        name: 'Eski ad',
        steps: [RoutineStep(text: 'Adım', doneDate: dayKey(DateTime.now()))],
      ),
    );
    await tester.pumpWidget(testApp(const RoutinesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Eski ad'));
    await tester.pumpAndSettle();
    expect(find.text('Rutini Düzenle'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Rutin adı'),
      'Yeni ad',
    );
    await tapSave(tester);

    expect(find.text('Yeni ad'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);
  });

  testWidgets('Sola kaydırılan rutin adımlarıyla siliniyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.insertRoutine(
      Routine(
        name: 'Silinecek',
        steps: [RoutineStep(text: 'Adım')],
      ),
    );
    await tester.pumpWidget(testApp(const RoutinesScreen()));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Silinecek'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Silinecek'), findsNothing);
    expect(await DatabaseService.getRoutines(), isEmpty);
  });
}
