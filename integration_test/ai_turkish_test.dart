// Yapay zekanın Türkçe testi: 30 örnek cümle gerçek Gemini'ye gönderilir ve
// başlık, tarih, saat beklenenle karşılaştırılır.
//
// Gerçek istek attığı için telefonda ya da emülatörde çalışır:
//   flutter test integration_test/ai_turkish_test.dart
//     --dart-define=APP_CHECK_DEBUG_TOKEN=<Firebase konsoluna kayıtlı token>
// Token gizlidir: koda ya da repoya yazılmaz, sadece komut satırında verilir.
// Verilmezse cihazın kendi debug token'ı kullanılır (o da kayıtlı olmalıdır).

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:dayloop/firebase_options.dart';
import 'package:dayloop/services/ai_service.dart';

// Bir test cümlesi ve beklenen sonuç
class _Case {
  const _Case(this.sentence, this.titleWord, this.day, this.time);

  final String sentence;
  // Başlıkta geçmesi gereken kelime parçası (büyük/küçük harf önemsiz)
  final String titleWord;
  // Beklenen gün: bugünden kaç gün sonra (0-6), haftanın günü ('cuma') ya da
  // tarih yoksa null
  final Object? day;
  // Beklenen saat "SS:dd" ya da saat yoksa null
  final String? time;
}

const _cases = [
  _Case("Yarın saat 10'da dişçi randevum var", 'diş', 1, '10:00'),
  _Case("Bugün akşam 7'de annemi ara", 'anne', 0, '19:00'),
  _Case("Cuma 14:30'da proje toplantısı", 'toplantı', 'cuma', '14:30'),
  _Case("Yarın sabah 8'de koşuya çık", 'koş', 1, '08:00'),
  _Case("Bu akşam 21:00'de film izle", 'film', 0, '21:00'),
  _Case("Öbür gün saat 11'de bankaya git", 'banka', 2, '11:00'),
  _Case("3 gün sonra saat 16:00'da kargo gelecek", 'kargo', 3, '16:00'),
  _Case('Yarın öğlen 12de market alışverişi yap', 'market', 1, '12:00'),
  _Case('Elektrik faturasını yarın öde', 'fatura', 1, null),
  _Case('Pazar günü saat 10da kahvaltıya git', 'kahvaltı', 'pazar', '10:00'),
  _Case("Bugün saat 17'de spor salonuna git", 'spor', 0, '17:00'),
  _Case("Yarın gece 23:30'da ilacını al", 'ilac', 1, '23:30'),
  _Case('Salı 13:00 Ayşe ile öğle yemeği', 'yemeğ', 'salı', '13:00'),
  _Case("Perşembe sabah 9'da sınav var", 'sınav', 'perşembe', '09:00'),
  _Case('Annemin doğum günü hediyesini al', 'hediye', null, null),
  _Case("Yarın 15'te kütüphaneye kitap iade et", 'kitap', 1, '15:00'),
  _Case("Bugün 18:45'te otobüse yetiş", 'otobüs', 0, '18:45'),
  _Case('Cumartesi saat 20:00 konser', 'konser', 'cumartesi', '20:00'),
  _Case('Yarın sabah 7 buçukta uyan', 'uyan', 1, '07:30'),
  _Case("Çarşamba akşam 6'da veli toplantısı", 'toplantı', 'çarşamba', '18:00'),
  _Case('2 gün sonra arabayı servise götür', 'servis', 2, null),
  _Case("Bugün öğleden sonra 3'te doktora git", 'doktor', 0, '15:00'),
  _Case('Yarın 09:15 otobüs bileti al', 'bilet', 1, '09:15'),
  _Case("Bu cuma 19:00'da sinemaya git", 'sinema', 'cuma', '19:00'),
  _Case("Pazartesi sabah 8'de işe erken git", 'iş', 'pazartesi', '08:00'),
  _Case("Yarın akşam 8'de Mehmet'le buluş", 'mehmet', 1, '20:00'),
  _Case("Bugün saat 22'de bulaşık makinesini boşalt", 'bulaşık', 0, '22:00'),
  _Case("Yarın saat 12'de toplantı notlarını gönder", 'not', 1, '12:00'),
  _Case('Cuma günü kirayı öde', 'kira', 'cuma', null),
  _Case("Bugün 16:20'de çocuğu okuldan al", 'okul', 0, '16:20'),
];

// Gemini'nin ücretsiz katmanı dakikada en fazla 15 istek kabul ediyor.
// Her cümleden sonra beklenir, böylece dakikada en fazla 12 istek gider.
const _waitBetweenRequests = Duration(seconds: 5);

const _weekdays = [
  'pazartesi',
  'salı',
  'çarşamba',
  'perşembe',
  'cuma',
  'cumartesi',
  'pazar',
];

// Beklenen gün için kabul edilen tarihler. "Cuma" bugünse hem bugün hem
// haftaya cuma doğru sayılır.
List<DateTime> _expectedDates(Object day, DateTime today) {
  if (day is int) return [today.add(Duration(days: day))];
  final weekday = _weekdays.indexOf(day as String) + 1;
  final ahead = (weekday - today.weekday) % 7;
  final next = today.add(Duration(days: ahead));
  return ahead == 0 ? [next, next.add(const Duration(days: 7))] : [next];
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

// Komut satırından verilen App Check debug token'ı (boş olabilir)
const _debugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('Yapay zeka 30 Türkçe cümlenin en az %80\'ini doğru anlıyor', () async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAppCheck.instance.activate(
      providerAndroid: AndroidDebugProvider(
        debugToken: _debugToken.isEmpty ? null : _debugToken,
      ),
    );

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var correct = 0;

    for (final c in _cases) {
      final result = await AiService.parseSentence(c.sentence);
      final problems = <String>[];

      if (result == null) {
        problems.add('cevap yok');
      } else {
        if (!result.title.toLowerCase().contains(c.titleWord)) {
          problems.add('başlık "${result.title}"');
        }
        if (c.day == null) {
          if (result.date != null) problems.add('tarih olmamalıydı');
        } else if (result.date == null ||
            !_expectedDates(
              c.day!,
              today,
            ).any((d) => _sameDay(d, result.date!))) {
          problems.add('tarih ${result.date}');
        }
        final time = result.hour == null
            ? null
            : '${result.hour.toString().padLeft(2, '0')}:'
                  '${result.minute.toString().padLeft(2, '0')}';
        if (time != c.time) problems.add('saat $time');
      }

      if (problems.isEmpty) correct++;
      debugPrint(
        '${problems.isEmpty ? 'DOĞRU ' : 'YANLIŞ'} | ${c.sentence}'
        '${problems.isEmpty ? '' : ' → ${problems.join(', ')}'}',
      );

      await Future.delayed(_waitBetweenRequests);
    }

    debugPrint('Sonuç: ${_cases.length} cümleden $correct tanesi doğru');
    expect(correct / _cases.length, greaterThanOrEqualTo(0.8));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
