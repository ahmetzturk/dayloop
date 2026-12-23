# Haftalık İlerleme Raporu – Rapor 5

- **Dönem:** 13.12.2026 – 23.12.2026
- **Hazırlayan:** Ahmet Öztürk (Proje Yöneticisi)
- **Genel durum:** 🟡 Küçük gecikme

## Özet

Yeni özellik eklenmedi; küçük arayüz hataları düzeltildi ve hatırlatmalar daha güvenilir hale getirildi. Dokümanlar uygulamanın son haliyle karşılaştırılıp güncellendi. Yapay zekanın Türkçe testi çalıştırıldı ve 30 cümlenin 30'u doğru çıktı. Tanıtım videosu bu dönemde tamamlanamadı.

## Bu hafta yapılanlar

### Ahmet Öztürk

- ✅ `main` dalının son hali kontrol edildi: 51 testin hepsi geçiyor, `flutter analyze` uyarısız (23.12.2026)
- ✅ Yapay zekanın Türkçe testi emülatörde çalıştırıldı: başlık, tarih ve saat 30 cümlenin 30'unda doğru (23.12.2026)
- ✅ Kapsam dokümanı ve organizasyon şeması güncellendi: SQLite iş bölümü ve günlük özetin yapay zekasız olduğu düzeltildi
- ✅ Proje raporu ve performans takibi 23 Aralık durumuna getirildi

### Aykut Demir

- ✅ Büyük yazı boyutunda taşan yerler düzeltildi: görev formundaki hatırlatma seçimi ve Bugün ekranındaki "Günün özeti" (#8)
- ✅ Hatırlatmalar her açılışta veritabanından yeniden kuruluyor (#8)
- ✅ Hatırlatma zamanı geçen görevde zil simgesi artık görünmüyor (#8)
- ✅ App Check debug token'ı koda yazılmadan komut satırından verilebiliyor (#7; 12.12.2026'da birleştirildi, 4. raporda yer almamıştı)
- ⏳ Tanıtım videosu

## Karşılaşılan sorunlar ve çözümleri

- **Sorun:** Yazı boyutu büyütülünce bazı yazılar satıra sığmıyordu.
  **Çözüm:** Hatırlatma seçimi başlığın altına alındı, "Günün özeti" yazısı gerektiğinde alt satıra geçiyor.
- **Sorun:** Uygulama güncellenince ya da Android alarmları silince kurulmuş hatırlatmalar kaybolabiliyordu.
  **Çözüm:** Hatırlatmalar her açılışta veritabanındaki görev ve rutinlerden yeniden kuruluyor.
- **Sorun:** Yapay zeka testi 30 isteği ara vermeden gönderdiği için Gemini'nin ücretsiz katmanındaki dakikada 15 istek sınırına takıldı.
  **Çözüm:** Cümleler araya bekleme konarak gönderildi. Bekleme, test dosyasına bir sonraki Pull Request ile eklenecek.
- **Sorun:** Kapsam dokümanı ve organizasyon şeması uygulamanın son haliyle uyuşmuyordu.
  **Çözüm:** Dokümanlar kod ve GitHub kayıtlarıyla karşılaştırılıp düzeltildi.
- **Sorun:** Pull Request #7 ve #8 Ahmet'in incelemesi beklenmeden birleştirildi.
  **Çözüm:** Birleşen kod testlerden geçiyor. Bundan sonraki Pull Request'leri Ahmet inceleyip birleştirecek.

## Tanıtım faaliyetleri

- Bu dönem için paylaşım linki henüz eklenmedi.

## GitHub katkıları

- Ahmet Öztürk: 5 commit
- Aykut Demir: 1 commit, 1 Pull Request (#8, birleştirildi)

4. raporda sayılmayan 12.12.2026 tarihli işler: Aykut Demir, 4 commit ve 1 Pull Request (#7, birleştirildi).

## Gelecek hafta planı

- **Ahmet:** Yapay zeka testinin kota sınırına göre düzeltilmesi, yeni Pull Request'lerin incelenmesi
- **Aykut:** Tanıtım videosu, Medium paylaşımı
