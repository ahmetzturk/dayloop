# Haftalık İlerleme Raporu – Rapor 5

- **Dönem:** 13.12.2026 – 23.12.2026
- **Hazırlayan:** Ahmet Öztürk (Proje Yöneticisi)
- **Genel durum:** 🟡 Küçük gecikme

## Özet

Yeni özellik eklenmedi; uygulamaya kendi simgesi yapıldı, arayüz iyileştirildi, küçük hatalar düzeltildi ve hatırlatmalar daha güvenilir hale getirildi. Dokümanlar uygulamanın son haliyle karşılaştırılıp güncellendi. Yapay zekanın Türkçe testi çalıştırıldı ve 30 cümlenin 30'u doğru çıktı. Tanıtım videosu bu dönemde tamamlanamadı.

## Bu hafta yapılanlar

### Ahmet Öztürk

- ✅ `main` dalının son hali kontrol edildi: 51 testin hepsi geçiyor, `flutter analyze` uyarısız (23.12.2026)
- ✅ Yapay zekanın Türkçe testi emülatörde çalıştırıldı: başlık, tarih ve saat 30 cümlenin 30'unda doğru (23.12.2026)
- ✅ Yapay zeka testi düzeltildi: istekler arasına bekleme eklendi, bir cümlenin beklenen kelimesi düzeltildi
- ✅ Kapsam dokümanı ve organizasyon şeması güncellendi: SQLite iş bölümü ve günlük özetin yapay zekasız olduğu düzeltildi
- ✅ Proje raporu ve performans takibi 23 Aralık durumuna getirildi
- ✅ Proje raporuna gereksinimler, iş planı ve görev tanımları, iş takip çizelgesi, risk analizi ve B planı eklendi
- ✅ Uygulama simgesi ve bildirim simgesi yapıldı, telefondaki ad "Dayloop" olarak düzeltildi (#9)
- ✅ Arayüz iyileştirildi: ilerleme halkası, saati geçen görev uyarısı, günlük sayaç, yeni görev formu, koyu temada not renkleri, boş ekranlar (#9)
- ✅ Arayüz için 6 test eklendi, toplam 57 test geçiyor; ekran görüntüleri yenilendi (#9)

### Aykut Demir

- ✅ Büyük yazı boyutunda taşan yerler düzeltildi: görev formundaki hatırlatma seçimi ve Bugün ekranındaki "Günün özeti" (#8)
- ✅ Hatırlatmalar her açılışta veritabanından yeniden kuruluyor (#8)
- ✅ Hatırlatma zamanı geçen görevde zil simgesi artık görünmüyor (#8)
- ✅ App Check debug token'ı koda yazılmadan komut satırından verilebiliyor (#7; 12.12.2026'da birleştirildi, 4. raporda yer almamıştı)
- ✅ Simge ve arayüz Pull Request'i (#9) incelendi, onaylandı ve birleştirildi
- ⏳ Tanıtım videosu

## Karşılaşılan sorunlar ve çözümleri

- **Sorun:** Yazı boyutu büyütülünce bazı yazılar satıra sığmıyordu.
  **Çözüm:** Hatırlatma seçimi başlığın altına alındı, "Günün özeti" yazısı gerektiğinde alt satıra geçiyor.
- **Sorun:** Uygulama güncellenince ya da Android alarmları silince kurulmuş hatırlatmalar kaybolabiliyordu.
  **Çözüm:** Hatırlatmalar her açılışta veritabanındaki görev ve rutinlerden yeniden kuruluyor.
- **Sorun:** Yapay zeka testi 30 isteği ara vermeden gönderdiği için Gemini'nin ücretsiz katmanındaki dakikada 15 istek sınırına takıldı.
  **Çözüm:** Teste her cümleden sonra 5 saniye bekleme eklendi.
- **Sorun:** Kapsam dokümanı ve organizasyon şeması uygulamanın son haliyle uyuşmuyordu.
  **Çözüm:** Dokümanlar kod ve GitHub kayıtlarıyla karşılaştırılıp düzeltildi.
- **Sorun:** Pull Request #7 ve #8 Ahmet'in incelemesi beklenmeden birleştirildi.
  **Çözüm:** Birleşen kod testlerden geçiyor. Bundan sonraki Pull Request'leri Ahmet inceleyip birleştirecek.
- **Sorun:** Yazısı kısa olan not kartları diğerlerinden dar görünüyordu.
  **Çözüm:** Kart, bulunduğu sütunun tamamını kaplayacak şekilde düzeltildi ve bunun için test eklendi.

## Tanıtım faaliyetleri

- Bu dönem için paylaşım linki henüz eklenmedi.

## GitHub katkıları

- Ahmet Öztürk: 13 commit, 1 Pull Request (#9, birleştirildi)
- Aykut Demir: 1 commit, 1 Pull Request (#8, birleştirildi)

4. raporda sayılmayan 12.12.2026 tarihli işler: Aykut Demir, 4 commit ve 1 Pull Request (#7, birleştirildi).

## Gelecek hafta planı

- **Ahmet:** Yeni Pull Request'lerin incelenmesi
- **Aykut:** Tanıtım videosu, Medium paylaşımı
- **Birlikte:** Uygulama anlatım videosu, 27.12.2026 teslimi
