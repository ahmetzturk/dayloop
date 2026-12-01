import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/app.dart';
import 'package:dayloop/theme/app_theme.dart';

import 'test_helpers.dart';

void main() {
  setUp(() async {
    await setUpTestDatabase();
    // Her test açık temayla başlar
    AppTheme.themeMode.value = ThemeMode.light;
  });

  // Alt menüden Ayarlar sekmesini açar
  Future<void> openSettings(WidgetTester tester) async {
    await tester.pumpWidget(const DayloopApp());
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Ayarlar'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Uygulama açık temayla başlıyor', (WidgetTester tester) async {
    await openSettings(tester);

    final switchTile = tester.widget<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(switchTile.value, isFalse);
    expect(
      Theme.of(tester.element(find.text('Koyu tema'))).brightness,
      Brightness.light,
    );
  });

  testWidgets('Anahtar açılınca uygulama koyu temaya geçiyor', (
    WidgetTester tester,
  ) async {
    await openSettings(tester);

    await tester.tap(find.text('Koyu tema'));
    await tester.pumpAndSettle();

    expect(AppTheme.themeMode.value, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Koyu tema'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('Anahtar kapatılınca açık temaya dönülüyor', (
    WidgetTester tester,
  ) async {
    await openSettings(tester);

    await tester.tap(find.text('Koyu tema'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Koyu tema'));
    await tester.pumpAndSettle();

    expect(AppTheme.themeMode.value, ThemeMode.light);
    expect(
      Theme.of(tester.element(find.text('Koyu tema'))).brightness,
      Brightness.light,
    );
  });
}
