import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import 'package:dayloop/utils/date_format.dart';

// Yapay zekanın cümleden çıkardığı görev bilgileri
class AiTaskResult {
  AiTaskResult({required this.title, this.date, this.hour, this.minute});

  final String title;
  final DateTime? date; // Cümlede tarih yoksa boş
  final int? hour; // Cümlede saat yoksa boş
  final int? minute;
}

// Türkçe cümleyi Gemini ile göreve çevirir.
// Yapay zeka uygulamada yalnızca bu iş için kullanılır.
class AiService {
  // Model adı tek yerde tutulur, değiştirmek kolay olsun diye
  static const _modelName = 'gemini-3.5-flash-lite';

  static Future<AiTaskResult?> parseSentence(String sentence) async {
    // Cevabın hangi alanlarla geleceğini önceden söylüyoruz (JSON şeması)
    final model = FirebaseAI.googleAI().generativeModel(
      model: _modelName,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: Schema.object(
          properties: {
            'title': Schema.string(),
            'date': Schema.string(),
            'time': Schema.string(),
          },
          optionalProperties: ['date', 'time'],
        ),
      ),
    );

    // "Yarın", "cuma" gibi ifadeler için modelin bugünü bilmesi gerekir
    final now = DateTime.now();
    final prompt =
        '''
Kullanıcının cümlesinden bir görev çıkar. Cümle Türkçe ya da İngilizce olabilir.
Bugün: ${_isoDate(now)}, ${formatDate(now)}. Şu an saat: ${formatTime(now)}.
- title: kısa görev başlığı, cümleyle aynı dilde, tarih ve saat ifadeleri olmadan, ilk harfi büyük, Türkçe karakterleri düzgün. Örnek: "Diş hekimi randevusu".
- date: görevin tarihi, YYYY-AA-GG biçiminde. "yarın", "cuma", "haftaya" gibi ifadeleri bugüne göre hesapla. Cümlede tarih yoksa bu alanı yazma.
- time: 24 saatlik SS:dd biçiminde. "akşam 7" 19:00 demektir. Cümlede saat yoksa bu alanı yazma.
Cümle: "$sentence"
''';

    final response = await model.generateContent([Content.text(prompt)]);
    final text = response.text;
    if (text == null) return null;

    final data = jsonDecode(text) as Map<String, dynamic>;
    final title = (data['title'] as String? ?? '').trim();
    if (title.isEmpty) return null;

    // Modelin cevabı kontrol edilir; bozuk tarih ya da saat kullanılmaz
    final date = DateTime.tryParse(data['date'] as String? ?? '');
    int? hour;
    int? minute;
    final timeParts = (data['time'] as String? ?? '').split(':');
    if (timeParts.length == 2) {
      hour = int.tryParse(timeParts[0]);
      minute = int.tryParse(timeParts[1]);
      if (hour == null || minute == null || hour > 23 || minute > 59) {
        hour = null;
        minute = null;
      }
    }

    return AiTaskResult(title: title, date: date, hour: hour, minute: minute);
  }

  // Örnek: 2026-12-01
  static String _isoDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
