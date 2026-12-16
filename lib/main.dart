import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:dayloop/app.dart';
import 'package:dayloop/firebase_options.dart';
import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/services/settings_service.dart';

// Geliştirirken kullanılacak App Check debug token'ı. Gizli olduğu için koda
// yazılmaz, çalıştırırken verilir:
//   flutter run --dart-define=APP_CHECK_DEBUG_TOKEN=<konsola kayıtlı token>
// Verilmezse cihaz kendi token'ını üretir (o da konsola kaydedilmelidir).
const _appCheckDebugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

Future<void> main() async {
  // runApp'ten önce eklenti (plugin) kullanılacaksa bu satır gerekli
  WidgetsFlutterBinding.ensureInitialized();
  // Kayıtlı ayarlar (tema, dil, yazı boyutu, saat dilimi) önce okunur
  await SettingsService.load();
  await NotificationService.init();

  // Firebase sadece yapay zeka özelliği için kullanılıyor. Kurulamazsa
  // uygulama yapay zekasız, normal formla çalışmaya devam eder.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // App Check: isteklerin gerçekten bizim uygulamamızdan geldiğini kanıtlar.
    // Geliştirme sırasında (debug) her cihazın debug token'ı konsola kaydedilir.
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? AndroidDebugProvider(
              debugToken: _appCheckDebugToken.isEmpty
                  ? null
                  : _appCheckDebugToken,
            )
          : const AndroidPlayIntegrityProvider(),
    );
  } catch (e) {
    debugPrint('Firebase başlatılamadı: $e');
  }

  runApp(const DayloopApp());

  // Hatırlatmalar her açılışta veritabanındaki görev ve rutinlerden yeniden
  // kurulur. Uygulama güncellenince ya da Android alarmları silince
  // bildirimler kaybolmaz. Ekranı bekletmemek için runApp'ten sonra çalışır.
  NotificationService.rescheduleAll();
}
