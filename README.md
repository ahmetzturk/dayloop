# Dayloop

**Dayloop**, günlük işleri tek bir yerde toplayan yapay zeka destekli bir kişisel sekreter uygulamasıdır. Görevleri ve notları saklar, zamanı gelince hatırlatır ve tekrar eden rutinleri adım adım yürütmeye yardımcı olur. Görev eklemek için "Yarın saat 10'da dişçi randevum var" gibi bir cümle yazmak yeterlidir.

> Bu proje, İstanbul Üniversitesi Cerrahpaşa **Mobile Programming** dersi kapsamında geliştirilmiştir.
> Durum: ✅ Planlanan özellikler tamamlandı

<p>
  <img src="docs/ekran-goruntuleri/01-bugun.png" alt="Bugün ekranı" width="190">
  <img src="docs/ekran-goruntuleri/03-yeni-gorev.png" alt="Yeni görev ekranı" width="190">
  <img src="docs/ekran-goruntuleri/05-rutinler.png" alt="Rutinler ekranı" width="190">
  <img src="docs/ekran-goruntuleri/07-bugun-koyu-tema.png" alt="Koyu temada Bugün ekranı" width="190">
</p>

## Özellikler

- **Bugün:** günün özeti, ilerleme halkası ve bugünün görevleri
- **Görevler:** ekleme, düzenleme, silme, tamamlandı işareti
- **Cümleden görev (yapay zeka):** yazılan cümleden başlık, tarih ve saati Gemini doldurur, kullanıcı kontrol edip kaydeder
- **Hatırlatmalar:** görevin saatinde ya da seçilen süre kadar önce bildirim
- **Notlar:** renkli notlar, arama, düzenleme
- **Rutinler:** her gün sıfırlanan adım adım kontrol listesi, isteğe bağlı günlük hatırlatma
- **Ayarlar:** Türkçe / İngilizce, açık / koyu tema, yazı boyutu, saat dilimi

Veriler telefonda saklanır. Yapay zeka dışındaki bütün özellikler internetsiz çalışır.

## Ekip

- **Ahmet Öztürk** – Proje Yöneticisi, Geliştirici
- **Aykut Demir** – Halkla İlişkiler Sorumlusu, Geliştirici

## Teknolojiler

- [Flutter](https://flutter.dev/) 3.47.7 (stable) / Dart 3.13.5, platform: Android
- SQLite (`sqflite`): görevler, notlar, rutinler ve ayarlar
- `flutter_local_notifications`: hatırlatma bildirimleri
- Google Gemini, Firebase AI Logic üzerinden; istekler App Check ile korunur, API anahtarı repoda yoktur

## Kurulum ve Çalıştırma

Gereksinimler: Flutter 3.47.7, Android Studio (Android SDK ve bir emülatör).

```bash
git clone https://github.com/ahmetzturk/dayloop.git
cd dayloop
flutter pub get
flutter run
```

Cümleden görev özelliği yalnızca App Check'e kayıtlı cihazlarda çalışır. Kayıtlı olmayan cihazda görev formu elle doldurulur, uygulamanın geri kalanı aynı şekilde çalışır. Ayrıntılar: [Kurulum Rehberi](docs/kurulum-rehberi.md)

Testler:

```bash
flutter test
```

## Dokümanlar

- [Proje Raporu](docs/proje-raporu.md)
- [Kapsam ve İş Planı](docs/kapsam-ve-is-plani.md)
- [Haftalık İlerleme Raporları](docs/haftalik-raporlar/)
- [Tüm dokümanlar](docs/README.md)

## Klasör Yapısı

```text
dayloop/
├─ lib/               # Uygulama kaynak kodu
├─ test/              # Bilgisayarda çalışan testler
├─ integration_test/  # Cihazda çalışan yapay zeka testi
├─ android/           # Android platform dosyaları
└─ docs/              # Proje dokümanları
```
