import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/services/settings_service.dart';
import 'package:dayloop/theme/app_theme.dart';

bool _ffiReady = false;

// Testler telefonda değil bilgisayarda çalışır. sqflite'ın bilgisayar sürümü
// (ffi) kullanılır ve her test boş bir bellek veritabanıyla başlar.
Future<void> setUpTestDatabase() async {
  if (!_ffiReady) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    _ffiReady = true;
  }
  DatabaseService.inMemory = true;
  DatabaseService.customPath = null;
  // Bilgisayarda bildirim gösterilemez, testlerde kapatılır
  NotificationService.enabled = false;
  // Her test varsayılan ayarlarla (Türkçe, açık tema) başlar
  SettingsService.reset();
  await DatabaseService.close();
}

// Tek bir ekranı uygulamadaki gibi Türkçe ve aynı temayla açar
Widget testApp(Widget home, {String language = 'tr'}) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: Locale(language),
    supportedLocales: const [Locale('tr'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: home,
  );
}
