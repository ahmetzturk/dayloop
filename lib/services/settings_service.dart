import 'package:flutter/material.dart';

import 'package:dayloop/services/database_service.dart';

// Uygulama ayarları. Her ayar bir ValueNotifier: değeri değişince onu
// dinleyen yer (ör. MaterialApp) kendini yeniden çizer.
// Değerler SQLite'taki settings tablosunda saklanır, uygulama kapansa da kalır.
class SettingsService {
  static final themeMode = ValueNotifier<ThemeMode>(ThemeMode.light);
  static final language = ValueNotifier<String>('tr');
  static final textScale = ValueNotifier<double>(1.0);
  static final timeZone = ValueNotifier<String>(autoTimeZone);

  // "Otomatik": telefonun kendi saat dilimi kullanılır
  static const autoTimeZone = 'auto';

  // Seçilebilen yazı boyutları (1.0 normal boyut)
  static const textScales = [0.9, 1.0, 1.15, 1.3];

  // Seçilebilen saat dilimleri
  static const timeZones = [
    autoTimeZone,
    'Europe/Istanbul',
    'Europe/London',
    'Europe/Berlin',
    'America/New_York',
    'Asia/Tokyo',
  ];

  // Uygulama açılırken kayıtlı ayarlar okunur
  static Future<void> load() async {
    final values = await DatabaseService.getSettings();
    themeMode.value = values['themeMode'] == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;
    language.value = values['language'] ?? 'tr';
    textScale.value = double.tryParse(values['textScale'] ?? '') ?? 1.0;
    timeZone.value = values['timeZone'] ?? autoTimeZone;
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    await DatabaseService.saveSetting(
      'themeMode',
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  static Future<void> setLanguage(String code) async {
    language.value = code;
    await DatabaseService.saveSetting('language', code);
  }

  static Future<void> setTextScale(double scale) async {
    textScale.value = scale;
    await DatabaseService.saveSetting('textScale', scale.toString());
  }

  static Future<void> setTimeZone(String name) async {
    timeZone.value = name;
    await DatabaseService.saveSetting('timeZone', name);
  }

  // Testlerde her test varsayılan ayarlarla başlar
  static void reset() {
    themeMode.value = ThemeMode.light;
    language.value = 'tr';
    textScale.value = 1.0;
    timeZone.value = autoTimeZone;
  }
}
