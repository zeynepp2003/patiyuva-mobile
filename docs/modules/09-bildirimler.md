# Bildirimler Modülü

## 1. Amaç

Kullanıcıların sahiplendirme başvuruları ve gönüllü
görevleri ile ilgili gelişmelerden uygulama üzerinden
haberdar olmalarını sağlamak.

## 2. İlgili Gereksinimler

FR-47, FR-48, FR-49, FR-50

## 3. İlgili Ekranlar

- S-03 Kullanıcı Ana Sayfası
- S-11 Gönüllü Ana Sayfası
- S-14 Veteriner Ana Sayfası
- S-17 Yönetici Paneli
- S-21 Bildirimler

## 4. Kullanılacak Tablolar

- notifications
- profiles
- adoption_applications
- tasks

## 5. Bildirim Oluşturma

Uygulamada belirlenen işlemler sonucunda ilgili
kullanıcı için otomatik olarak bildirim oluşturulur.

### 5.1. Sahiplendirme Bildirimleri

- Sahiplendirme başvurusunun onaylanması
- Sahiplendirme başvurusunun reddedilmesi
- Başvurulan hayvanın başka bir kullanıcıya
  sahiplendirilmesi

### 5.2. Gönüllü Görev Bildirimleri

- Görevin başarıyla üstlenilmesi
- Üstlenilen görevin bilgilerinin değiştirilmesi
- Üstlenilen görevin tamamlanması

## 6. Bildirimlerin Listelenmesi

Kullanıcı ana sayfada bulunan bildirim simgesine
dokunarak bildirim ekranına ulaşabilir.

Bildirimler oluşturulma tarihine göre en yeniden
en eskiye doğru sıralanır.

Her bildirimde aşağıdaki bilgiler gösterilir.

- Bildirim başlığı
- Bildirim mesajı
- Oluşturulma tarihi
- Okunma durumu

Okunmamış bildirimler görsel olarak diğer
bildirimlerden ayrılacaktır.

## 7. Bildirimin Okundu Olarak İşaretlenmesi

Yeni oluşturulan bildirimlerde is_read alanı
varsayılan olarak false değerini alır.

Kullanıcı bildirime dokunduğunda ilgili alan
true olarak güncellenir.

Ana sayfadaki bildirim simgesinde okunmamış
bildirim sayısı gösterilir.

## 8. İş Kuralları

- Her bildirim bir kullanıcıya ait olmalıdır.
- Kullanıcı yalnızca kendi bildirimlerini
  görüntüleyebilir.
- Kullanıcı başka bir kullanıcının bildirimini
  okundu olarak işaretleyemez.
- Bildirimler ilgili işlem başarıyla
  gerçekleştirildiğinde oluşturulmalıdır.
- Başarısız işlemler sonucunda bildirim
  oluşturulmamalıdır.
- Aynı işlem sonucunda tekrarlanan bildirimler
  oluşturulmamalıdır.
- Bildirimler uygulama kapatıldığında korunmalıdır.
- Bildirim oluşturma işlemi backend tarafından
  gerçekleştirilmelidir.

## 9. Örnek Bildirim Mesajları

- Pamuk için yaptığınız sahiplendirme başvurusu
  onaylandı.
- Max için yaptığınız sahiplendirme başvurusu
  reddedildi.
- Mama dağıtımı görevini başarıyla üstlendiniz.
- Üstlendiğiniz görevin bilgileri güncellendi.
- Bakım görevini başarıyla tamamladınız.

## 10. Hata Durumları

- Bildirimlerin yüklenememesi
- Okunma durumunun güncellenememesi
- İnternet bağlantısının bulunamaması
- Yetkisiz erişim girişimi

Bildirim bulunmadığında kullanıcıya
"Henüz bildiriminiz bulunmuyor." mesajı gösterilir.

## 11. İlgili Test Senaryoları

TC-35, TC-36 ve TC-37

## 12. Kabul Kriterleri

- Başvuru sonucu ilgili kullanıcıya bildirilmelidir.
- Görev değişiklikleri ilgili gönüllüye
  bildirilmelidir.
- Okunmamış bildirim sayısı doğru hesaplanmalıdır.
- Okunan bildirimlerin durumu güncellenmelidir.
- Kullanıcı başka bir kullanıcının bildirimlerine
  erişememelidir.