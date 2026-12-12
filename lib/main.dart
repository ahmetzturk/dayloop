import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:dayloop/app.dart';
import 'package:dayloop/firebase_options.dart';
import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/services/settings_service.dart';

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
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
  } catch (e) {
    debugPrint('Firebase başlatılamadı: $e');
  }

  runApp(const DayloopApp());
}
