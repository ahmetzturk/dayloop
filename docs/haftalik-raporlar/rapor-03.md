# Haftalık İlerleme Raporu – Rapor 3

- **Dönem:** 02.11.2026 – 02.12.2026
- **Hazırlayan:** Aykut Demir
- **Genel durum:** 🟡 Küçük gecikme

## Özet

İlk sunum 18 Kasım'da, ikinci sunum 2 Aralık'ta derste yapıldı. Görevler artık SQLite'ta kalıcı; hatırlatma bildirimleri, Bugün ekranı ve yapay zeka ile görev ekleme tamamlandı. Notlar ekranı ve koyu tema eklendi. Rutinler planlanan haftada yapılamadı, bir sonraki döneme kaldı.

## Bu hafta yapılanlar

### Ahmet Öztürk

- ✅ İlk sunum (18.11.2026, Aykut ile birlikte)
- ✅ SQLite veritabanı altyapısı; görevlerin kaydedilmesi, düzenlenmesi ve sola kaydırarak silinmesi
- ✅ Görevin saatinde hatırlatma bildirimi
- ✅ Bugün ekranı ve günlük özet
- ✅ Yapay zeka ile cümleden görev oluşturma (Gemini, Firebase, App Check)
- ✅ Görevler, Bugün ekranı ve günlük özet için testler
- ✅ Görevler Pull Request'i (#3) açıldı; Notlar Pull Request'i (#4) incelendi ve birleştirildi
- ✅ İkinci sunum (02.12.2026, Aykut ile birlikte)

### Aykut Demir

- ✅ İlk sunum (18.11.2026, Ahmet ile birlikte)
- ✅ Notlar ekranı: not ekleme, listeleme, sola kaydırarak silme ve SQLite'ta saklama (#4)
- ✅ Ayarlar ekranına koyu tema anahtarı (#5)
- ✅ Notlar ve koyu tema için widget testleri
- ✅ Görevler Pull Request'i (#3) birleştirildi
- ✅ İkinci sunum (02.12.2026, Ahmet ile birlikte)
- ⚠️ Rutinler: Hafta 9–10'da planlanmıştı, bir sonraki döneme kaldı

## Karşılaşılan sorunlar ve çözümleri

- **Sorun:** SQLite altyapısı, görevlerin kaydedilmesiyle iç içe olduğu için bildirimler ve Bugün ekranıyla aynı anda yazılması gerekti.
  **Çözüm:** İş yeniden dağıtıldı; altyapı Ahmet'in Pull Request'ine (#3) alındı, Aykut Notlar'ı bu altyapı üzerine kurdu.
- **Sorun:** Aykut'un bilgisayarında Android derlemesi Kotlin önbellek hatasıyla durdu (proje D sürücüsünde, Flutter paketleri C sürücüsünde).
  **Çözüm:** `flutter run --android-project-arg=kotlin.incremental=false` ile derlendi.
- **Sorun:** Paket önbelleğinde bazı paketlerin dosyaları eksik indi, testler derlenmedi.
  **Çözüm:** `flutter pub cache repair` ile paketler yeniden indirildi.
- **Sorun:** Koyu tema Pull Request'i (#5) Ahmet'in incelemesi beklenmeden birleştirildi.
  **Çözüm:** Kod testlerden geçiyordu, geri alınmadı. Bundan sonra Ahmet reviewer olarak eklenecek.

## Tanıtım faaliyetleri

- Bu dönem için paylaşım linki henüz eklenmedi.

## GitHub katkıları

- Ahmet Öztürk: 8 commit (7'si kod, 1'i doküman), 1 Pull Request (#3, birleştirildi); #4'ün birleştirilmesi
- Aykut Demir: 2 commit, 2 Pull Request (#4 ve #5, birleştirildi); #3'ün birleştirilmesi

## Gelecek hafta planı

- **Ahmet:** Yapay zekanın Türkçe testi, hata düzeltmeleri
- **Aykut:** Rutinler, Ayarlar'da dil seçimi
