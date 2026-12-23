# Dayloop – Kapsam ve İş Planı

- **Ders:** Mobile Programming – İstanbul Üniversitesi Cerrahpaşa
- **Proje yöneticisi:** Ahmet Öztürk
- **Halkla ilişkiler sorumlusu:** Aykut Demir
- **Ekip:** Ahmet Öztürk, Aykut Demir
- **Repo:** <https://github.com/ahmetzturk/dayloop>
- **Güncelleme:** 12 Aralık 2026

## 1. Amaç

Gün içinde yapılacak işler; kâğıt notlara, mesajlaşma uygulamalarına ve akılda tutulan listelere dağılınca kolayca unutulur. **Dayloop**, kişinin günlük işlerini tek bir yerde toplayan, zamanı geldiğinde hatırlatan ve tekrar eden rutinlerini adım adım yürütmesine yardım eden **yapay zeka destekli bir kişisel sekreter** uygulamasıdır.

Uygulamanın ayırt edici özelliği, kullanıcının görev eklemek için form doldurmak zorunda kalmamasıdır: *"Yarın saat 10'da dişçi randevum var"* gibi bir cümle yazması yeterlidir. Yapay zeka bu cümleden başlık, tarih ve saat bilgisini çıkararak görevi oluşturur.

## 2. Hedef Kullanıcı

- Ders, iş ve kişisel işlerini birlikte yönetmeye çalışan öğrenciler ve çalışanlar
- Günlük rutinlerini (sabah rutini, spor, ders çalışma vb.) düzenli takip etmek isteyenler

## 3. Kapsam

### Temel özellikler

İlk olarak bu özellikler geliştirilecek:

- **Görev yönetimi:** Görev ekleme, düzenleme, silme ve tamamlandı olarak işaretleme. Her görevin başlığı, açıklaması, tarihi ve saati olur.
- **Bugün ekranı:** Uygulama açıldığında günün görevlerini ve ilerlemeyi gösteren ana ekran.
- **Notlar:** Başlık ve içerikten oluşan basit notlar.
- **Hatırlatma bildirimi:** Saati gelen görev için telefon bildirimi. Kullanıcı bildirimin ne kadar önce geleceğini seçer (tam saatinde, 15 dakika, 30 dakika, 1 saat, 2 saat ya da 1 gün önce).
- **Yerel veri saklama:** Tüm veriler cihazda **SQLite** veritabanında saklanır, internet olmadan çalışır.
- **Gezinme:** Alt menü ile ekranlar arası geçiş (Bugün, Görevler, Notlar, Rutinler, Ayarlar).

### Ek özellikler

Temel özellikler tamamlandıktan sonra eklenecek:

- **Doğal dilden görev oluşturma (YZ):** Yazılan cümleden görevin otomatik oluşturulması. Yapay zeka uygulamada yalnızca bu iş için kullanılır.
- **Günlük özet:** Günün görevlerinden kısa bir özet (ör. "Bugün 5 işin var, 2 tanesi tamamlandı"). Yapay zeka kullanılmaz, görevler sayılarak yazılır.
- **Rutinler:** Tekrar eden işler için adım adım kontrol listesi (ör. Sabah rutini: su iç → spor → e-posta kontrol).
- **Ayarlar:** Türkçe / İngilizce dil seçimi, açık / koyu tema, yazı boyutu, saat dilimi. Ayarlar cihazda saklanır.

### Zaman kalırsa

- Firebase ile kullanıcı girişi ve bulut yedekleme
- Google Play Store'da yayın

### Kapsam dışı

- Serbest sohbet eden bir sohbet botu
- Google Takvim vb. harici takvimlerle eşitleme
- Sesli komut
- Kullanıcılar arasında görev paylaşımı

## 4. Teknolojiler

- **Flutter 3.47.7 / Dart 3.13.5:** Derste işlenen teknoloji.
- **Android:** Hedef platform; emülatörde ve gerçek cihazda test.
- **SQLite:** Cihazda yerel veritabanı, internetsiz çalışma.
- **Google Gemini (Firebase üzerinden):** Yapay zeka özellikleri için. API anahtarı uygulamanın içinde tutulmaz.
- **Git + GitHub:** Sürüm kontrolü, ekip çalışması ve katkı takibi.

### Kullanılan Flutter paketleri

- **sqflite, path:** SQLite veritabanı (görevler, notlar, rutinler, ayarlar)
- **flutter_local_notifications, timezone:** Görev ve rutin hatırlatma bildirimleri, saat dilimine göre zamanlama
- **firebase_core, firebase_ai:** Gemini'ye Firebase üzerinden bağlanma
- **firebase_app_check:** Yapay zeka isteklerinin yalnızca bizim uygulamamızdan geldiğini doğrulama
- **flutter_localizations:** Tarih ve saat seçici gibi hazır parçaların Türkçe / İngilizce metinleri
- **Testler için:** flutter_test, sqflite_common_ffi (veritabanını bilgisayarda çalıştırma), integration_test (cihazda çalışan yapay zeka testi)

## 5. Veri Modeli

Veritabanı 2. sürümdedir; eski (1. sürüm) veritabanı silinmeden yükseltilir.

- **Görev:** başlık, açıklama, tarih ve saat, hatırlatma açık mı, hatırlatmanın kaç dakika önce geleceği, tamamlandı mı
- **Not:** başlık, içerik, renk, eklenme tarihi
- **Rutin:** ad, her gün hatırlatma saati (isteğe bağlı), simge
- **Rutin adımı:** hangi rutine ait olduğu, adım metni, sırası, işaretlendiği gün (adımlar her gün sıfırlanır)
- **Ayar:** anahtar ve değer (tema, dil, yazı boyutu, saat dilimi)

## 6. Ekip ve Organizasyon

### Organizasyon şeması

![Dayloop organizasyon şeması](organizasyon-semasi.svg)

### Ahmet Öztürk – Proje Yöneticisi, Geliştirici

- Proje planlaması ve takibi
- Haftalık ilerleme raporları
- Ekip üyelerinin performans kaydı
- **Geliştirme:** Görev yönetimi, SQLite veritabanı, Bugün ekranı ve günlük özet, hatırlatma bildirimleri, YZ ile doğal dilden görev

### Aykut Demir – Halkla İlişkiler Sorumlusu, Geliştirici

- Medium / blog tanıtım paylaşımları
- Ekran görüntüleri ve tanıtım materyalleri
- Paylaşımların haftalık rapora eklenmesi
- **Geliştirme:** Uygulama iskeleti ve alt menü, Notlar, Rutinler, Ayarlar

İşler **özellik bazında** dağıtıldı: her üye kendi özelliğinin ekranını, verisini ve mantığını baştan sona yazar. Böylece iki üye de kodun tamamına hakim olur ve katkılar dengeli olur.

### Çalışma kuralları

- Kod değişiklikleri `main` dalına doğrudan atılmaz: her özellik ayrı bir dalda yapılır, **Pull Request** ile birleştirilir. Yalnızca doküman değişiklikleri doğrudan `main`'e atılabilir.
- Kod içindeki adlar İngilizce, arayüz metinleri Türkçe / İngilizce, commit mesajları Türkçe.
- Herkes kendi GitHub hesabından commit atar.
- Proje yöneticisi her hafta [performans takibini](performans-takibi.md) ve [haftalık raporu](haftalik-raporlar/) günceller.

## 7. İş Planı

Haftalar dersin haftalarıdır.

**İlk sunum:** 18 Kasım 2026, ders içinde (Ahmet ve Aykut birlikte)

**İkinci sunum:** 2 Aralık 2026, ders içinde (Ahmet ve Aykut birlikte)

### Hafta 5 – Hazırlık

- Ahmet: Geliştirme ortamı, GitHub reposu, kapsam dokümanı, ekran taslakları
- Aykut: Geliştirme ortamı, tanıtım kanalının açılması

### Hafta 6

- Ahmet: Görev ekleme ve listeleme ekranları
- Aykut: Uygulama iskeleti ve alt menü

### Hafta 7

- Ahmet: Hatırlatma bildirimleri
- Aykut: SQLite veritabanı altyapısı, görevlerin kaydedilmesi

### Hafta 8

- Ahmet: Bugün ekranı (görevler SQLite'tan okunur)
- Aykut: Notlar

### Hafta 9–10

- Ahmet: Doğal dilden görev oluşturma, günlük özet (YZ)
- Aykut: Rutinler

### Hafta 11–12

- Ahmet: Hata düzeltmeleri, testler
- Aykut: Ayarlar (dil, tema)

### Hafta 13–14 – Teslim hazırlığı

- Ahmet: Proje raporu
- Aykut: Tanıtım videosu
- Birlikte: Zaman kalırsa bulut yedekleme, son düzenlemeler

**Her hafta:** ilerleme raporu (Ahmet), en az bir tanıtım paylaşımı (Aykut), performans takibinin güncellenmesi (Ahmet).

### Plandaki değişiklikler ve durum (23 Aralık 2026)

- SQLite altyapısı ve görevlerin kaydedilmesi, bildirimler ve Bugün ekranıyla birlikte Ahmet'in Pull Request'ine (#3) alındı. Aykut bu altyapıyı Notlar'da kullandı ve 2. sürüme yükseltti (#6).
- Rutinler Hafta 9–10 yerine Hafta 12'de, Ayarlar (koyu tema #5, dil, yazı boyutu ve saat dilimi #6) Hafta 11–12'de tamamlandı.
- Temel ve ek özelliklerin hepsi uygulamada çalışıyor. Günlük özet görevler sayılarak hazırlanıyor, yapay zeka ile özet yapılmadı.
- Ahmet'in kalan işlerini Aykut devraldı. [Proje raporu](proje-raporu.md) hazırlandı.
- Yapay zekanın Türkçe testi 23 Aralık'ta çalıştırıldı, 30 cümlenin 30'u doğru çıktı. Kalan işler: tanıtım videosu (Aykut) ve uygulama anlatım videosu (birlikte).

## 8. Riskler ve Önlemler

- **Ekibin Dart / Flutter'a yeni olması:** Özellikler sade tutulur, ders konularıyla paralel ilerlenir, temel özellikler önce bitirilir.
- **Android bildirim izinlerinin karmaşıklığı:** Bildirim özelliğine erken başlanır.
- **YZ servisinde kota veya erişim sorunu:** Uygulama YZ olmadan da tam çalışır; YZ yalnızca kolaylık sağlar.
- **API anahtarının public repoda açığa çıkması:** Anahtar uygulamada tutulmaz, gizli dosyalar `.gitignore` ile dışarıda bırakılır.
- **Bir üyenin aksaması:** Haftalık takip yapılır, gerekirse işler yeniden dağıtılır.
