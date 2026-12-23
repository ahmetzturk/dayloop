# Dayloop – Proje Raporu

- **Proje adı:** Dayloop – Yapay Zeka Destekli Kişisel Sekreter
- **Ders:** Mobile Programming – İstanbul Üniversitesi Cerrahpaşa
- **Proje ekibi:** Ahmet Öztürk, Aykut Demir
- **GitHub:** <https://github.com/ahmetzturk/dayloop>
- **Uygulama tanıtım videosu (YouTube):** _link eklenecek_
- **Uygulama anlatım videosu (Drive):** _link eklenecek_
- **Rapor tarihi:** 23 Aralık 2026

## 1. Proje Ekibi ve Organizasyon Şeması

- **Ahmet Öztürk:** Proje Yöneticisi, Geliştirici
- **Aykut Demir:** Halkla İlişkiler Sorumlusu, Geliştirici

### Organizasyon şeması

![Dayloop organizasyon şeması](organizasyon-semasi.svg)

## 2. Projenin Amacı

Gün içinde yapılacak işler kâğıt notlara, mesajlaşma uygulamalarına ve akılda tutulan listelere dağılınca kolayca unutulur. **Dayloop**, günlük işleri tek bir yerde toplayan, zamanı gelince hatırlatan ve tekrar eden rutinleri adım adım yürütmeye yardım eden **yapay zeka destekli bir kişisel sekreter** uygulamasıdır. Flutter ile Android için geliştirildi.

- **Hedef kullanıcı:** Ders, iş ve kişisel işlerini birlikte yönetmeye çalışan öğrenciler ve çalışanlar; günlük rutinlerini düzenli takip etmek isteyenler
- **Ayırt edici özellik:** Görev eklemek için form doldurmak yerine "Yarın saat 10'da dişçi randevum var" gibi bir cümle yazmak yeterli; yapay zeka formu doldurur, kullanıcı kontrol edip kaydeder.

## 3. Gereksinimler

### Fonksiyonel gereksinimler

Uygulamanın yaptığı işler. Hepsi uygulamada çalışıyor.

**Görevler**

- **F1:** Kullanıcı başlık, açıklama, tarih ve saat girerek görev ekler. Başlık zorunludur.
- **F2:** Göreve dokununca aynı form dolu açılır ve görev düzenlenir. Görev sola kaydırılınca silinir.
- **F3:** Görev tamamlandı olarak işaretlenir, işaret geri alınabilir.
- **F4:** Görevler güne göre gruplanır (Bugün, Yarın, tarih) ve her günün yanında tamamlanan görev sayısı yazar. Saati geçen görev turuncu gösterilir.

**Yapay zeka ile görev ekleme**

- **F5:** Kullanıcı Türkçe ya da İngilizce bir cümle yazar; uygulama cümleden başlık, tarih ve saati çıkarıp formu doldurur.
- **F6:** Görev kendiliğinden kaydedilmez. Kullanıcı formu kontrol eder, gerekirse düzeltir ve kendisi kaydeder.

**Bugün ekranı**

- **F7:** Günün özeti, sıradaki görev, ilerleme halkası ve bugünün görevleri gösterilir. Tamamlanan görevler listenin altına iner.

**Hatırlatmalar**

- **F8:** Görev için bildirim gönderilir. Zamanı seçilebilir: tam saatinde, 15 dakika, 30 dakika, 1 saat, 2 saat ya da 1 gün önce.
- **F9:** Görev tamamlanınca ya da silinince hatırlatması iptal edilir.

**Notlar**

- **F10:** Kullanıcı başlık, içerik ve renkten oluşan not ekler, düzenler ve siler.
- **F11:** Notlarda başlığa ve içeriğe göre arama yapılır.

**Rutinler**

- **F12:** Kullanıcı ad, simge ve en az bir adımdan oluşan rutin ekler, düzenler ve siler.
- **F13:** Adımlar tek tek işaretlenir, işaretler her gün sıfırlanır.
- **F14:** İsteğe bağlı olarak her gün aynı saatte rutin hatırlatması gönderilir.

**Ayarlar**

- **F15:** Açık / koyu tema, Türkçe / İngilizce dil, yazı boyutu ve saat dilimi seçilir. Seçimler uygulama kapansa da korunur.

### Fonksiyonel olmayan gereksinimler

Uygulamanın bu işleri nasıl yapması gerektiği.

- **İnternetsiz çalışma:** Yapay zeka dışındaki bütün özellikler internet olmadan çalışır.
- **Güvenilirlik:** Hatırlatmalar uygulama kapalıyken de gelir ve her açılışta yeniden kurulur. Yapay zeka cevap vermezse uygulama uyarı gösterir, form elle doldurulur.
- **Verinin korunması:** Veriler cihazda SQLite'ta saklanır. Uygulama güncellenip veritabanı sürümü yükselince eski veriler silinmez.
- **Gizlilik:** Yapay zekaya yalnızca kullanıcının yazdığı cümle ile o günün tarihi ve saati gönderilir. Kayıtlı görevler, notlar ve rutinler gönderilmez.
- **Güvenlik:** Gemini API anahtarı uygulamada ve repoda bulunmaz. İstekler Firebase App Check ile doğrulanır. Repodaki `google-services.json` yalnızca uygulamayı Firebase'e tanıtan ayar dosyasıdır, gizli bilgi değildir.
- **Doğruluk:** Yapay zeka, Türkçe test cümlelerinin en az %80'ini doğru çevirmelidir (ölçülen: 30 cümlenin 30'u).
- **Kullanılabilirlik:** Beş ana ekrana alt menüden tek dokunuşla geçilir. Yazı boyutu büyütülebilir.
- **Uyumluluk:** Android 7.0 (API 24) ve üzeri.
- **Bakım kolaylığı:** Ekranlar, servisler ve modeller ayrı klasörlerdedir. Otomatik testlerin hepsi geçmeli, `flutter analyze` uyarı vermemelidir.

## 4. İş Planı ve Görev Tanımları

### Görev tanımları

**Ahmet Öztürk – Proje Yöneticisi, Geliştirici**

- Proje planlaması ve takibi, haftalık raporlar, performans kaydı
- Görev yönetimi, SQLite veritabanı, hatırlatma bildirimleri
- Bugün ekranı ve günlük özet, yapay zeka ile cümleden görev
- Uygulama simgesi ve son arayüz iyileştirmeleri

**Aykut Demir – Halkla İlişkiler Sorumlusu, Geliştirici**

- Medium tanıtım yazıları, ekran görüntüleri, tanıtım videosu
- Uygulama iskeleti ve alt menü, Notlar, Rutinler, Ayarlar
- Veritabanının 2. sürümü, hatırlatma zamanı seçimi, arayüz iyileştirmeleri

**Birlikte:** sunumlar, testler, proje raporu, uygulama anlatım videosu

İşler özellik bazında dağıtıldı: her üye kendi özelliğinin ekranını, verisini ve mantığını yazdı.

### Başlangıçtaki haftalık plan

- **Hafta 5:** Geliştirme ortamı, repo, kapsam dokümanı, ekran taslakları (Ahmet); geliştirme ortamı, tanıtım kanalı (Aykut)
- **Hafta 6:** Görev ekleme ve listeleme (Ahmet); uygulama iskeleti ve alt menü (Aykut)
- **Hafta 7:** Hatırlatma bildirimleri (Ahmet); SQLite altyapısı (Aykut)
- **Hafta 8:** Bugün ekranı (Ahmet); Notlar (Aykut)
- **Hafta 9–10:** Cümleden görev, günlük özet (Ahmet); Rutinler (Aykut)
- **Hafta 11–12:** Hata düzeltmeleri, testler (Ahmet); Ayarlar (Aykut)
- **Hafta 13–14:** Proje raporu (Ahmet); tanıtım videosu (Aykut)

Her hafta ayrıca ilerleme raporu ve performans takibi (Ahmet) ile tanıtım paylaşımı (Aykut) planlandı. Ayrıntı: [Kapsam ve İş Planı, 7. bölüm](kapsam-ve-is-plani.md)

## 5. İş Takip Çizelgesi

Gri çubuklar planı, renkli çubuklar işin yapıldığı haftayı gösterir. Yapılan haftalar GitHub'daki commit tarihlerinden alındı.

![İş takip çizelgesi](is-takip-cizelgesi.svg)

### Gerçekleşen zaman çizelgesi

- **19.10.2026 (Hafta 5):** Geliştirme ortamı, repo, kapsam dokümanı, ekran taslakları; uygulama iskeleti ve alt menü (PR #1)
- **01.11.2026 (Hafta 6):** Görev ekleme ve listeleme (PR #2); ilk Medium tanıtım yazısı
- **18.11.2026 (Hafta 9):** İlk sunum
- **02.12.2026 (Hafta 11):** SQLite, bildirimler, Bugün ekranı ve yapay zeka (PR #3); Notlar (PR #4); koyu tema (PR #5); ikinci sunum
- **12.12.2026 (Hafta 12):** Rutinler, ayarlar, hatırlatma zamanı seçimi, arayüzün taslaklara yaklaştırılması, yapay zeka testi (PR #6); App Check debug token'ının komut satırından verilmesi (PR #7)
- **23.12.2026 (Hafta 14):** Büyük yazıdaki taşmaların düzeltilmesi, hatırlatmaların açılışta yeniden kurulması (PR #8); uygulama simgesi ve arayüz iyileştirmeleri (PR #9)

### Plandan sapmalar

- SQLite altyapısı, görevlerin kaydedilmesiyle iç içe olduğu için Aykut'tan Ahmet'in Pull Request'ine (#3) alındı.
- Uygulama iskeleti plandan bir hafta önce, Hafta 5'te bitti.
- Hafta 7–8 ara sınavlara denk geldi. Bu haftalara planlanan bildirimler, SQLite, Bugün ekranı ve Notlar Hafta 11'de tamamlandı.
- Cümleden görev özelliği Hafta 9–10 yerine Hafta 11'de tamamlandı.
- Rutinler Hafta 9–10 yerine Hafta 12'de tamamlandı.
- #5, #6, #7 ve #8 inceleme beklenmeden birleştirildi.

Haftalık ayrıntılar: [haftalık raporlar](haftalik-raporlar/)

## 6. Risk Analizi ve B Planı

Her risk için önce alınan önlem, sonra önlem yetmezse uygulanacak B planı yazıldı.

### R1 – Yapay zeka servisinde kota ya da erişim sorunu

- **Olasılık:** Orta · **Etki:** Orta
- **Önlem:** Yapay zeka yalnızca tek bir iş için, isteğe bağlı kullanılır. Model adı kodda tek yerde tutulur.
- **B planı:** Görev normal formla elle eklenir. Sorun kalıcı olursa model adı değiştirilir.
- **Ne oldu:** Test sırasında dakikada 15 istek sınırına takılındı, istekler arasına bekleme eklendi.

### R2 – İşlerin plandan geç bitmesi

- **Olasılık:** Yüksek · **Etki:** Yüksek
- **Önlem:** Temel özellikler önce yapılır, durum her hafta takip edilir.
- **B planı:** Bulut yedekleme ve Google Play yayını gibi "zaman kalırsa" yapılacak işler bırakılır.
- **Ne oldu:** Birçok özellik plandan geç, Hafta 11 ve 12'de bitti. Bulut yedekleme ve Google Play yayını yapılmadı.

### R3 – Bir üyenin işini yetiştirememesi

- **Olasılık:** Orta · **Etki:** Yüksek
- **Önlem:** Haftalık takip yapılır, işler özellik bazında ayrılır.
- **B planı:** İş diğer üyeye devredilir.
- **Ne oldu:** SQLite altyapısını Ahmet, proje raporunun ilk halini Aykut devraldı.

### R4 – Hatırlatma bildirimlerinin gelmemesi

- **Olasılık:** Orta · **Etki:** Yüksek
- **Önlem:** Bildirim izni ilk açılışta istenir, tam zamanlı alarm izni kullanılır, hatırlatmalar her açılışta yeniden kurulur.
- **B planı:** Kullanıcı izin vermezse günün işlerini ve sıradaki görevi Bugün ekranından takip eder.
- **Ne oldu:** Emülatör denemesinde bildirim seçilen saatte geldi.

### R5 – Gemini API anahtarının herkese açık repoda görünmesi

- **Olasılık:** Düşük · **Etki:** Yüksek
- **Önlem:** Gemini'ye Firebase üzerinden erişilir, anahtar uygulamada ve repoda tutulmaz.
- **B planı:** Sızan anahtar ya da App Check token'ı Firebase konsolundan iptal edilip yenisi oluşturulur.
- **Ne oldu:** Yaşanmadı.

### R6 – Güncellemede kullanıcı verisinin kaybolması

- **Olasılık:** Düşük · **Etki:** Yüksek
- **Önlem:** Veritabanı sürümü yükselirken tablolar silinmez, yalnızca eklenir. Bu geçiş otomatik testle kontrol edilir.
- **B planı:** Hatalı sürüm geri çekilir, GitHub'daki önceki çalışan sürüme dönülür.
- **Ne oldu:** 1. sürümden 2. sürüme geçişte veriler korundu.

### R7 – Ekibin Flutter'a yeni olması

- **Olasılık:** Yüksek · **Etki:** Orta
- **Önlem:** Kod ders konularına yakın ve sade tutulur, ek durum yönetimi kütüphanesi kullanılmaz.
- **B planı:** Zor gelen özellik daha basit haliyle yapılır.
- **Ne oldu:** Planlanan temel ve ek özelliklerin hepsi tamamlandı.

### R8 – Sunumda canlı gösterimin çalışmaması

- **Olasılık:** Düşük · **Etki:** Orta
- **Önlem:** Uygulama ve emülatör sunumdan önce açılıp denenir.
- **B planı:** Rapordaki ekran görüntüleri ve uygulama videosu gösterilir.

## 7. Kapsam ve Gerçekleşme

### Temel özellikler (hepsi tamamlandı)

- **Görev yönetimi:** ekleme, düzenleme, sola kaydırarak silme, tamamlandı işareti; görevler güne göre gruplanır (Bugün, Yarın, tarih)
- **Bugün ekranı:** selamlama, günün özeti, sıradaki görev, ilerleme halkası ve bugünün görevleri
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

## 8. Ekranlar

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

## 9. Teknolojiler

- **Flutter 3.47.7 / Dart 3.13.5**, hedef platform Android
- **SQLite (sqflite):** görevler, notlar, rutinler ve ayarlar
- **flutter_local_notifications, timezone:** zamanlanmış ve her gün tekrar eden bildirimler
- **Firebase (firebase_core, firebase_ai, firebase_app_check):** Gemini'ye güvenli erişim; Gemini API anahtarı uygulamada ve repoda bulunmaz
- **flutter_localizations:** Türkçe / İngilizce hazır bileşen metinleri
- **Test:** flutter_test, sqflite_common_ffi, integration_test
- **Git ve GitHub:** her özellik ayrı branch'te, Pull Request ile birleştirildi

Paketlerin ayrıntısı: [Kapsam ve İş Planı, 4. bölüm](kapsam-ve-is-plani.md)

## 10. Mimari

Uygulama üç katmana ayrıldı. Ekranlar veritabanını ya da Firebase'i doğrudan bilmez, servisleri çağırır.

- **Ekranlar (`lib/screens`):** Bugün, Görevler, Notlar, Rutinler, Ayarlar ve ekleme / düzenleme formları. `HomeShell` alt menüyü ve beş ekranı `IndexedStack` ile yönetir; sekme değişince ekranların durumu kaybolmaz.
- **Tekrar kullanılan parçalar (`lib/widgets`):** görev kartı, not kartı, rutin kartı, ekran başlığı, boş liste görünümü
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

## 11. Test ve Kalite

- **57 otomatik test** (`test/`): ekranlar, veritabanı, ayarlar, rutinler, arayüz, tarih ve özet yardımcıları. En büyük yazıda ekranların taşmadığı iki dilde kontrol edilir. Hepsi geçiyor; `flutter analyze` uyarısız.
- **Sürüm yükseltme testi:** eski (1. sürüm) veritabanı yeni sürümle açılınca görevler ve notlar korunuyor.
- **Yapay zekanın Türkçe testi** (`integration_test/ai_turkish_test.dart`): 30 örnek cümle; başlık, tarih ve saat kontrol edilir, en az %80 doğruluk beklenir. **Sonuç (emülatör, 23.12.2026): 30 cümlenin 30'u doğru.** Ücretsiz katmanın dakikada 15 istek sınırı nedeniyle cümleler araya bekleme konarak gönderildi.
- **Uçtan uca deneme (emülatör, 12.12.2026):**
  - Eski sürümün verisi üzerine kurulumda veriler korundu
  - 17:00'deki göreve "30 dakika önce" seçildi; bildirim 16:30'da geldi
  - Rutin hatırlatması her gün için kuruldu; saat dilimi değişince yeni saate taşındı
  - Uygulama kapatılıp açılınca ayarlar ve rutin işaretleri korundu
  - İngilizce seçilince bütün ekranlar ve tarihler İngilizce oldu

## 12. Ekip Katkıları

- **Ahmet Öztürk:** proje yönetimi, kapsam ve plan dokümanları, ekran taslakları, haftalık raporlar ve performans takibi; görev ekranları, SQLite altyapısı, bildirimler, Bugün ekranı, yapay zeka, uygulama simgesi ve arayüz iyileştirmeleri · 37 commit, 3 Pull Request
- **Aykut Demir:** tanıtım (Medium); uygulama iskeleti ve alt menü, Notlar, Rutinler, Ayarlar (tema, dil, yazı boyutu, saat dilimi), veritabanı 2. sürüm, hatırlatma zamanı seçimi, arayüz iyileştirmeleri, yapay zeka testi, App Check token düzeni · 17 commit, 6 Pull Request

Commit sayıları 23.12.2026 itibarıyla, birleştirme commit'leri hariç.

### Pull Request'ler

- **#1** Uygulama iskeleti ve alt menü – Aykut
- **#2** Görev ekleme ve listeleme ekranları – Ahmet
- **#3** Görev kalıcılığı, düzenleme ve silme, bildirimler, Bugün ekranı ve yapay zeka – Ahmet
- **#4** Notlar ekranı ve not veritabanı işlemleri – Aykut
- **#5** Ayarlar ekranına koyu tema – Aykut
- **#6** Rutinler, ayarlar, hatırlatma seçenekleri ve arayüz – Aykut
- **#7** App Check debug token'ının komut satırından verilmesi – Aykut
- **#8** Büyük yazıdaki taşmalar ve hatırlatmaların açılışta yeniden kurulması – Aykut
- **#9** Uygulama simgesi ve arayüz iyileştirmeleri – Ahmet

Üye bazında ayrıntı: [performans takibi](performans-takibi.md)

## 13. Karşılaşılan Sorunlar ve Çözümleri

- **Android bildirim izinleri:** Android 13 ve sonrasında izin ilk açılışta isteniyor; saatinde gelmesi için tam zamanlı alarm izni eklendi.
- **Eski veritabanı:** yeni sütun ve tablolar `onUpgrade` ile eklendi, veriler silinmedi.
- **Gemini API anahtarının güvenliği:** Gemini'ye Firebase üzerinden erişildi; anahtar uygulamada ve repoda yok, istekler App Check ile doğrulanıyor.
- **Farklı sürücülerde Kotlin derleme hatası:** `kotlin.incremental=false` ayarı ([kurulum rehberi](kurulum-rehberi.md))
- **Yarım inen paketler:** `flutter pub cache repair`

## 14. Tanıtım ve Videolar

- **Uygulama tanıtım videosu (YouTube):** _link eklenecek_
- **Uygulama anlatım videosu (Drive):** _link eklenecek_
- Medium – Dayloop'u Geliştiriyoruz: Yapay Zeka Destekli Kişisel Sekreter – <https://medium.com/@demiraykut9607/dayloopu-geli%C5%9Ftiriyoruz-yapay-zeka-destekli-ki%C5%9Fisel-sekreter-1f135a094984>

## 15. Geliştirilebilecekler

- Bir görev için birden fazla hatırlatma (ör. 1 saat ve 15 dakika önce)
- Tekrar eden görevler (her hafta, her ay)
- Verilerin bulutta yedeklenmesi

## 16. Proje Dosyaları

- [Kapsam ve İş Planı](kapsam-ve-is-plani.md)
- [Organizasyon Şeması](organizasyon-semasi.svg)
- [İş Takip Çizelgesi](is-takip-cizelgesi.svg)
- [Performans Takibi](performans-takibi.md)
- [Haftalık İlerleme Raporları](haftalik-raporlar/)
- [Ekran Taslakları](taslaklar/)
- [Ekran Görüntüleri](ekran-goruntuleri/)
- [Kurulum Rehberi](kurulum-rehberi.md)
- Kaynak kod: `lib/`, testler: `test/` ve `integration_test/`
