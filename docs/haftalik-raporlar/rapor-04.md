# Haftalık İlerleme Raporu – Rapor 4

- **Dönem:** 03.12.2026 – 12.12.2026
- **Hazırlayan:** Aykut Demir
- **Genel durum:** 🟢 Plana uygun

## Özet

Kapsamdaki son özellikler tamamlandı: Rutinler, Ayarlar'da dil, yazı boyutu ve saat dilimi, hatırlatma zamanı seçimi. Ekranlar ilk sunumdaki taslaklara yaklaştırıldı. Uygulama emülatörde baştan sona denendi. Ahmet'in kalan işlerini Aykut devraldı; proje raporu hazırlandı. Kalan işler yapay zekanın Türkçe testinin çalıştırılması ve tanıtım videosu.

## Bu hafta yapılanlar

### Ahmet Öztürk

- (Bu dönemde commit yok)

### Aykut Demir

- ✅ Rutinler: ekleme ve düzenleme, adım adım işaretleme (her gün sıfırlanır), her gün hatırlatma
- ✅ Ayarlar: dil (Türkçe / İngilizce), yazı boyutu, saat dilimi; ayarlar SQLite'ta saklanıyor
- ✅ Veritabanı 2. sürüm: eski veritabanı silinmeden yükseltiliyor
- ✅ Hatırlatma zamanı seçimi: tam saatinde, 15 dakika, 30 dakika, 1 saat, 2 saat ya da 1 gün önce
- ✅ Ekranlar taslaklara yaklaştırıldı: Bugün'de özet kartı, görev kartları ve zil simgesi, renkli not kartları, not arama ve düzenleme, yeni alt menü simgeleri
- ✅ Yapay zekanın Türkçe testi yazıldı (30 örnek cümle, `integration_test/ai_turkish_test.dart`)
- ✅ Testler 27'den 51'e çıktı; emülatörde uçtan uca deneme yapıldı
- ✅ Kapsam dokümanı, performans takibi, kurulum rehberi ve 3. ve 4. raporlar güncellendi
- ✅ Proje raporu ve son ekran görüntüleri hazırlandı (Ahmet'ten devralındı)
- 🔄 Yapay zekanın Türkçe testi emülatörde çalıştırıldı, App Check kaydı olmadığı için Firebase isteği reddetti; kayıt bekleniyor

## Karşılaşılan sorunlar ve çözümleri

- **Sorun:** Telefonlardaki eski veritabanında yeni sütunlar ve tablolar yoktu.
  **Çözüm:** Veritabanı sürüm 2'ye çıkarıldı; `onUpgrade` eski verileri silmeden yeni sütunları ve tabloları ekliyor. Eski veriyle emülatörde ve testte denendi.
- **Sorun:** Yapay zeka testi Aykut'un emülatöründe çalıştırılamadı; App Check debug token'ı Firebase konsoluna kayıtlı değil.
  **Çözüm:** Test Ahmet'in cihazında çalıştırılacak ya da token konsola eklenecek.
- **Sorun:** Pull Request #6 Ahmet'in incelemesi beklenmeden birleştirildi; reviewer olarak Ahmet eklenmemişti.
  **Çözüm:** Ahmet'ten birleştirme sonrası inceleme istendi. Bundan sonra reviewer olarak Ahmet eklenecek ve birleştirmeyi o yapacak.

## Uçtan uca deneme (emülatör)

- Eski sürümün verisi üzerine kurulumda görevler ve notlar korundu
- 17:00'deki göreve "30 dakika önce" seçildi, bildirim 16:30'da geldi
- Saat dilimi değişince rutin hatırlatması yeni saat dilimine göre kuruldu
- Uygulama kapatılıp açılınca tema, yazı boyutu ve rutin işaretleri korundu
- İngilizce seçilince bütün ekranlar ve tarihler İngilizce oldu

## Tanıtım faaliyetleri

- Bu dönem için paylaşım linki henüz eklenmedi.

## GitHub katkıları

- Ahmet Öztürk: 0 commit
- Aykut Demir: 6 commit, 1 Pull Request (#6, birleştirildi)

## Gelecek hafta planı

- **Ahmet:** Firebase konsolunda Aykut'un proje üyesi yapılması ya da debug token'ın kaydedilmesi
- **Aykut (Ahmet'in kalan işleri dahil):** Yapay zekanın Türkçe testinin çalıştırılıp sonucun rapora eklenmesi, tanıtım videosu, Medium paylaşımı
