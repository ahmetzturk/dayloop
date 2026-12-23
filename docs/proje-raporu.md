# Dayloop – Proje Raporu

- **Ders:** Mobile Programming – İstanbul Üniversitesi Cerrahpaşa
- **Ekip:** Ahmet Öztürk (Proje Yöneticisi, Geliştirici), Aykut Demir (Halkla İlişkiler Sorumlusu, Geliştirici)
- **Repo:** <https://github.com/ahmetzturk/dayloop>
- **Rapor tarihi:** 23 Aralık 2026

## 1. Proje Özeti

**Dayloop**, günlük işleri tek bir yerde toplayan, zamanı gelince hatırlatan ve tekrar eden rutinleri adım adım yürütmeye yardım eden **yapay zeka destekli bir kişisel sekreter** uygulamasıdır. Flutter ile Android için geliştirildi. Veriler cihazda SQLite'ta saklanır, uygulama internet olmadan çalışır. Yapay zeka yalnızca bir cümleden görev oluşturmak için kullanılır ve isteğe bağlıdır.

- **Hedef kullanıcı:** Ders, iş ve kişisel işlerini birlikte yönetmeye çalışan öğrenciler ve çalışanlar; günlük rutinlerini düzenli takip etmek isteyenler
- **Ayırt edici özellik:** Görev eklemek için form doldurmak yerine "Yarın saat 10'da dişçi randevum var" gibi bir cümle yazmak yeterli; yapay zeka formu doldurur, kullanıcı kontrol edip kaydeder.

## 2. Kapsam ve Gerçekleşme

### Temel özellikler (hepsi tamamlandı)

- **Görev yönetimi:** ekleme, düzenleme, sola kaydırarak silme, tamamlandı işareti; görevler güne göre gruplanır (Bugün, Yarın, tarih)
- **Bugün ekranı:** selamlama, günün özeti, sıradaki görev, ilerleme çubuğu ve bugünün görevleri
- **Notlar:** başlık, içerik ve renkten oluşan notlar; arama, düzenleme, sola kaydırarak silme
- **Hatırlatma bildirimi:** görevin saatinde ya da seçilen süre kadar önce (15 dakika, 30 dakika, 1 saat, 2 saat, 1 gün); uygulama kapalıyken de gelir
- **Yerel veri saklama:** SQLite; veritabanı sürüm yükseltmesinde eski veriler korunur
- **Gezinme:** alt menü ile beş ekran (Bugün, Görevler, Notlar, Rutinler, Ayarlar)

### Ek özellikler

- ✅ **Doğal dilden görev (YZ):** Gemini, Firebase üzerinden; istekler App Check ile korunur
- ✅ **Rutinler:** adım adım kontrol listesi; işaretler her gün sıfırlanır; isteğe bağlı her gün hatırlatma
- ✅ **Ayarlar:** açık / koyu tema, Türkçe / İngilizce, yazı boyutu, saat dilimi; ayarlar cihazda saklanır
- ✅ **Günlük özet:** görevler sayılarak hazırlanır, internetsiz çalışır; dersin şartına uygun olarak yapay zeka yalnızca doğal dilden görev için kullanıldı

### Kapsam dışı bırakılanlar

- Serbest sohbet eden bir sohbet botu
- Harici takvimlerle eşitleme
- Sesli komut
- Kullanıcılar arasında görev paylaşımı

## 3. Ekranlar

Görüntüler Android emülatöründen alındı.

![Bugün](ekran-goruntuleri/01-bugun.png)
![Görevler](ekran-goruntuleri/02-gorevler.png)
![Yeni görev](ekran-goruntuleri/03-yeni-gorev.png)
![Notlar](ekran-goruntuleri/04-notlar.png)
![Rutinler](ekran-goruntuleri/05-rutinler.png)
![Ayarlar](ekran-goruntuleri/06-ayarlar.png)
![Bugün, koyu tema](ekran-goruntuleri/07-bugun-koyu-tema.png)
![Notlar, koyu tema](ekran-goruntuleri/08-notlar-koyu-tema.png)
![Bugün, İngilizce](ekran-goruntuleri/09-bugun-ingilizce.png)
![Hatırlatma bildirimi](ekran-goruntuleri/10-bildirim.png)

İlk ekran taslakları: [taslaklar](taslaklar/)

## 4. Teknolojiler

- **Flutter 3.47.7 / Dart 3.13.5**, hedef platform Android
- **SQLite (sqflite):** görevler, notlar, rutinler ve ayarlar
- **flutter_local_notifications, timezone:** zamanlanmış ve her gün tekrar eden bildirimler
- **Firebase (firebase_core, firebase_ai, firebase_app_check):** Gemini'ye güvenli erişim; API anahtarı uygulamada ve repoda bulunmaz
- **flutter_localizations:** Türkçe / İngilizce hazır bileşen metinleri
- **Test:** flutter_test, sqflite_common_ffi, integration_test
- **Git ve GitHub:** her özellik ayrı branch'te, Pull Request ile birleştirildi

Paketlerin ayrıntısı: [Kapsam ve İş Planı, 4. bölüm](kapsam-ve-is-plani.md)

## 5. Mimari

Uygulama üç katmana ayrıldı. Ekranlar veritabanını ya da Firebase'i doğrudan bilmez, servisleri çağırır.

- **Ekranlar (`lib/screens`):** Bugün, Görevler, Notlar, Rutinler, Ayarlar ve ekleme / düzenleme formları. `HomeShell` alt menüyü ve beş ekranı `IndexedStack` ile yönetir; sekme değişince ekranların durumu kaybolmaz.
- **Tekrar kullanılan parçalar (`lib/widgets`):** görev kartı, not kartı, rutin kartı, ekran başlığı
- **Servisler (`lib/services`):**
  - `DatabaseService`: SQLite işlemleri ve sürüm yükseltme; görevler değişince ekranlara haber verir (`ValueNotifier`)
  - `NotificationService`: bildirimleri kurar, iptal eder; saat dilimi ayarına göre zamanlar
  - `AiService`: cümleyi Gemini'ye gönderir, JSON cevabı şemayla alır ve kontrol eder
  - `SettingsService`: tema, dil, yazı boyutu ve saat dilimi; değişince uygulama yeniden çizilir
- **Modeller (`lib/models`):** `Task`, `Note`, `Routine`, `RoutineStep`
- **Yardımcılar (`lib/utils`):** tarih biçimi, günlük özet, Türkçe / İngilizce metinler

Durum yönetimi `setState` ve `ValueNotifier` ile yapıldı; ek bir kütüphane kullanılmadı.

### Veritabanı (sürüm 2)

- **tasks:** başlık, açıklama, tarih ve saat, hatırlatma açık mı, kaç dakika önce, tamamlandı mı
- **notes:** başlık, içerik, renk, eklenme tarihi
- **routines:** ad, hatırlatma saati, simge
- **routine_steps:** rutin, adım metni, sıra, işaretlendiği gün
- **settings:** anahtar ve değer

### Yapay zeka akışı

1. Kullanıcı Yeni Görev ekranında bir cümle yazar.
2. Uygulama cümleyi bugünün tarihi ve kurallarla birlikte Firebase üzerinden Gemini'ye gönderir; App Check isteğin bu uygulamadan geldiğini doğrular.
3. Gemini başlık, tarih ve saati JSON olarak döndürür; cevabın biçimi şemayla sabittir.
4. Kod cevabı kontrol eder, bozuk tarih ya da saat kullanılmaz.
5. Form doldurulur; kullanıcı kontrol edip kaydeder. İnternet yoksa form elle doldurulur.

## 6. Test ve Kalite

- **51 otomatik test** (`test/`): ekranlar, veritabanı, ayarlar, rutinler, tarih ve özet yardımcıları. Hepsi geçiyor; `flutter analyze` uyarısız.
- **Sürüm yükseltme testi:** eski (1. sürüm) veritabanı yeni sürümle açılınca görevler ve notlar korunuyor.
- **Yapay zekanın Türkçe testi** (`integration_test/ai_turkish_test.dart`): 30 örnek cümle; başlık, tarih ve saat kontrol edilir, en az %80 doğruluk beklenir. **Sonuç (emülatör, 23.12.2026): 30 cümlenin 30'u doğru.** Ücretsiz katmanın dakikada 15 istek sınırı nedeniyle cümleler araya bekleme konarak gönderildi.
- **Uçtan uca deneme (emülatör, 12.12.2026):**
  - Eski sürümün verisi üzerine kurulumda veriler korundu
  - 17:00'deki göreve "30 dakika önce" seçildi; bildirim 16:30'da geldi
  - Rutin hatırlatması her gün için kuruldu; saat dilimi değişince yeni saate taşındı
  - Uygulama kapatılıp açılınca ayarlar ve rutin işaretleri korundu
  - İngilizce seçilince bütün ekranlar ve tarihler İngilizce oldu

## 7. Süreç

### Zaman çizelgesi

- **19.10.2026 (Hafta 5):** Geliştirme ortamı, repo, kapsam dokümanı, ekran taslakları; uygulama iskeleti ve alt menü (PR #1)
- **01.11.2026 (Hafta 6):** Görev ekleme ve listeleme (PR #2); ilk Medium tanıtım yazısı
- **18.11.2026 (Hafta 9):** İlk sunum
- **02.12.2026 (Hafta 11):** SQLite, bildirimler, Bugün ekranı ve yapay zeka (PR #3); Notlar (PR #4); koyu tema (PR #5); ikinci sunum
- **12.12.2026 (Hafta 12):** Rutinler, ayarlar, hatırlatma zamanı seçimi, arayüzün taslaklara yaklaştırılması, yapay zeka testi (PR #6); App Check debug token'ının komut satırından verilmesi (PR #7)
- **23.12.2026 (Hafta 14):** Büyük yazıdaki taşmaların düzeltilmesi, hatırlatmaların açılışta yeniden kurulması (PR #8)

### Pull Request'ler

- **#1** Uygulama iskeleti ve alt menü – Aykut
- **#2** Görev ekleme ve listeleme ekranları – Ahmet
- **#3** Görev kalıcılığı, düzenleme ve silme, bildirimler, Bugün ekranı ve yapay zeka – Ahmet
- **#4** Notlar ekranı ve not veritabanı işlemleri – Aykut
- **#5** Ayarlar ekranına koyu tema – Aykut
- **#6** Rutinler, ayarlar, hatırlatma seçenekleri ve arayüz – Aykut
- **#7** App Check debug token'ının komut satırından verilmesi – Aykut
- **#8** Büyük yazıdaki taşmalar ve hatırlatmaların açılışta yeniden kurulması – Aykut

### Plandan sapmalar

- SQLite altyapısı, görevlerin kaydedilmesiyle iç içe olduğu için Aykut'tan Ahmet'in Pull Request'ine (#3) alındı.
- Rutinler Hafta 9–10 yerine Hafta 12'de tamamlandı.
- #5, #6, #7 ve #8 inceleme beklenmeden birleştirildi; #5 ve #6 birleştirme sonrası incelemeye alındı.

Haftalık ayrıntılar: [haftalık raporlar](haftalik-raporlar/) · üye bazında: [performans takibi](performans-takibi.md)

## 8. Ekip ve Katkılar

- **Ahmet Öztürk:** proje yönetimi, kapsam ve plan dokümanları, ekran taslakları, haftalık raporlar ve performans takibi; görev ekranları, SQLite altyapısı, bildirimler, Bugün ekranı, yapay zeka · 30 commit, 2 Pull Request
- **Aykut Demir:** tanıtım (Medium); uygulama iskeleti ve alt menü, Notlar, Rutinler, Ayarlar (tema, dil, yazı boyutu, saat dilimi), veritabanı 2. sürüm, hatırlatma zamanı seçimi, arayüz iyileştirmeleri, yapay zeka testi, App Check token düzeni · 17 commit, 6 Pull Request

Commit sayıları 23.12.2026 itibarıyla, birleştirme commit'leri hariç.

## 9. Karşılaşılan Sorunlar ve Çözümleri

- **Android bildirim izinleri:** Android 13 ve sonrasında izin ilk açılışta isteniyor; saatinde gelmesi için tam zamanlı alarm izni eklendi.
- **Eski veritabanı:** yeni sütun ve tablolar `onUpgrade` ile eklendi, veriler silinmedi.
- **API anahtarının güvenliği:** Gemini'ye Firebase üzerinden erişildi; anahtar uygulamada ve repoda yok, istekler App Check ile doğrulanıyor.
- **Farklı sürücülerde Kotlin derleme hatası:** `kotlin.incremental=false` ayarı ([kurulum rehberi](kurulum-rehberi.md))
- **Yarım inen paketler:** `flutter pub cache repair`

## 10. Tanıtım

- Medium – Dayloop'u Geliştiriyoruz: Yapay Zeka Destekli Kişisel Sekreter – <https://medium.com/@demiraykut9607/dayloopu-geli%C5%9Ftiriyoruz-yapay-zeka-destekli-ki%C5%9Fisel-sekreter-1f135a094984>

## 11. Geliştirilebilecekler

- Bir görev için birden fazla hatırlatma (ör. 1 saat ve 15 dakika önce)
- Tekrar eden görevler (her hafta, her ay)
- Verilerin bulutta yedeklenmesi

## 12. Proje Dosyaları

- [Kapsam ve İş Planı](kapsam-ve-is-plani.md)
- [Organizasyon Şeması](organizasyon-semasi.svg)
- [Performans Takibi](performans-takibi.md)
- [Haftalık İlerleme Raporları](haftalik-raporlar/)
- [Ekran Taslakları](taslaklar/)
- [Ekran Görüntüleri](ekran-goruntuleri/)
- [Kurulum Rehberi](kurulum-rehberi.md)
- Kaynak kod: `lib/`, testler: `test/` ve `integration_test/`
