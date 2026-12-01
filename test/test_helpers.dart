import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/notification_service.dart';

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
  // Bilgisayarda bildirim gösterilemez, testlerde kapatılır
  NotificationService.enabled = false;
  await DatabaseService.close();
}
