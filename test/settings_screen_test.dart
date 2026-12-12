import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayloop/app.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/settings_service.dart';

import 'test_helpers.dart';

void main() {
  setUp(setUpTestDatabase);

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

  // Ayarlar listesinde aşağı kaydırıp verilen yazıyı görünür yapar
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).last,
    );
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

  testWidgets('Anahtar açılınca koyu tema seçiliyor ve kaydediliyor', (
    WidgetTester tester,
  ) async {
    await openSettings(tester);

    await tester.tap(find.text('Koyu tema'));
    await tester.pumpAndSettle();

    expect(SettingsService.themeMode.value, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Koyu tema'))).brightness,
      Brightness.dark,
    );
    // Seçim veritabanına yazıldı, uygulama yeniden açılınca hatırlanır
    expect((await DatabaseService.getSettings())['themeMode'], 'dark');
  });

  testWidgets('Anahtar kapatılınca açık temaya dönülüyor', (
    WidgetTester tester,
  ) async {
    await openSettings(tester);

    await tester.tap(find.text('Koyu tema'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Koyu tema'));
    await tester.pumpAndSettle();

    expect(SettingsService.themeMode.value, ThemeMode.light);
  });

  testWidgets('Dil İngilizce seçilince bütün metinler değişiyor', (
    WidgetTester tester,
  ) async {
    await openSettings(tester);

    await scrollTo(tester, find.text('Türkçe'));
    await tester.tap(find.text('Türkçe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(SettingsService.language.value, 'en');
    // Alt menü ve ekran başlığı İngilizce oldu
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Dark theme'), findsOneWidget);
    expect((await DatabaseService.getSettings())['language'], 'en');
  });

  testWidgets('Yazı boyutu büyütülünce bütün yazılar büyüyor', (
    WidgetTester tester,
  ) async {
    await openSettings(tester);

    await tester.tap(find.text('Normal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Büyük').last);
    await tester.pumpAndSettle();

    expect(SettingsService.textScale.value, 1.15);
    final context = tester.element(find.text('Koyu tema'));
    expect(MediaQuery.textScalerOf(context).scale(10), closeTo(11.5, 0.01));
  });

  testWidgets('Saat dilimi seçilip kaydediliyor', (WidgetTester tester) async {
    await openSettings(tester);

    await scrollTo(tester, find.text('Otomatik (telefon)'));
    await tester.tap(find.text('Otomatik (telefon)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İstanbul (UTC+3)').last);
    await tester.pumpAndSettle();

    expect(SettingsService.timeZone.value, 'Europe/Istanbul');
    expect(
      (await DatabaseService.getSettings())['timeZone'],
      'Europe/Istanbul',
    );
  });

  testWidgets('Kayıtlı ayarlar uygulama açılırken okunuyor', (
    WidgetTester tester,
  ) async {
    await DatabaseService.saveSetting('themeMode', 'dark');
    await DatabaseService.saveSetting('language', 'en');
    await DatabaseService.saveSetting('textScale', '1.3');

    await SettingsService.load();

    expect(SettingsService.themeMode.value, ThemeMode.dark);
    expect(SettingsService.language.value, 'en');
    expect(SettingsService.textScale.value, 1.3);
    expect(SettingsService.timeZone.value, SettingsService.autoTimeZone);
  });
}
