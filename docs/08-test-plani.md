# PatiYuva – Test Planı

## 1. Testlerin Amacı

Testlerin amacı, uygulamanın belirlenen fonksiyonel
gereksinimlere uygun çalıştığını kontrol etmek,
hatalı kullanıcı girişlerini tespit etmek ve iş
kurallarının doğru uygulandığını doğrulamaktır.

## 2. Test Türleri

### 2.1. Birim Testleri (Unit Test)

Uygulamadaki iş kurallarının ve yardımcı fonksiyonların
birbirinden bağımsız olarak test edilmesi amaçlanmaktadır.

- E-posta ve şifre doğrulama işlemleri
- Uyumluluk puanının hesaplanması
- Hayvan yaşının hesaplanması
- Görev durumlarının kontrol edilmesi
- Başvuru durumlarının kontrol edilmesi

### 2.2. Widget Testleri

Arayüz bileşenlerinin kullanıcı etkileşimlerine
verdiği tepkiler kontrol edilecektir.

- Form alanlarının doğrulanması
- Butonların doğru çalışması
- Hayvan kartlarının görüntülenmesi
- Hata mesajlarının gösterilmesi
- Yükleniyor ve boş liste durumları
- Rol bazlı ekran yönlendirmeleri

### 2.3. Entegrasyon Testleri

Flutter uygulaması ile Supabase arasındaki veri
alışverişinin doğru çalışması kontrol edilecektir.

- Kullanıcı kayıt ve giriş işlemleri
- Veritabanına veri ekleme ve güncelleme
- Verilerin listelenmesi ve silinmesi
- Fotoğraf yükleme işlemleri
- Kullanıcı yetkilerinin kontrol edilmesi

## 3. Test Senaryoları

### 3.1. Kimlik Doğrulama

- TC-01: Geçerli bilgilerle giriş yapan kullanıcı,
  rolüne uygun ana sayfaya yönlendirilmelidir.
- TC-02: Yanlış şifre ile giriş engellenmelidir.
- TC-03: Geçersiz e-posta adresi kabul edilmemelidir.
- TC-04: Yedi karakterli şifre reddedilmelidir.
- TC-05: Diğer koşulları sağlayan sekiz karakterli
  şifre kabul edilmelidir.
- TC-06: Şifre ve şifre tekrarı farklı olduğunda
  kayıt işlemi engellenmelidir.

### 3.2. Hayvan Yönetimi

- TC-07: Yönetici geçerli bilgilerle hayvan
  kaydı oluşturabilmelidir.
- TC-08: Zorunlu alanlar boş bırakıldığında
  kayıt oluşturulmamalıdır.
- TC-09: Hayvan bilgileri güncellendiğinde
  değişiklikler listeye yansımalıdır.
- TC-10: Filtreleme sonucunda yalnızca seçilen
  kriterlere uygun hayvanlar gösterilmelidir.
- TC-11: Sahiplendirilen hayvanlar keşfet
  ekranında listelenmemelidir.

### 3.3. Favoriler

- TC-12: Favorilere eklenen hayvan favoriler
  ekranında görüntülenmelidir.
- TC-13: Aynı hayvan favorilere ikinci kez
  eklenememelidir.
- TC-14: Favorilerden çıkarılan hayvan listeden
  kaldırılmalıdır.

### 3.4. Sahiplendirme Başvuruları

- TC-15: Yeni başvuru beklemede durumuyla
  oluşturulmalıdır.
- TC-16: Aynı hayvan için aynı kullanıcı tarafından
  ikinci bir bekleyen başvuru oluşturulamamalıdır.
- TC-17: Başvuru onaylandığında hayvanın durumu
  sahiplendirildi olarak güncellenmelidir.
- TC-18: Onaylanan hayvana ait diğer bekleyen
  başvurular reddedilmelidir.
- TC-19: Sahiplendirilen hayvan için yeni başvuru
  oluşturulamamalıdır.

### 3.5. Uyumluluk Sistemi

- TC-20: Uyumluluk puanı 0 ile 100 arasında olmalıdır.
- TC-21: Tüm kriterler sağlandığında uyumluluk
  puanı 100 olmalıdır.
- TC-22: Eksik cevaplarla test tamamlanamamalıdır.
- TC-23: Düşük uyumluluk puanı başvuru yapılmasını
  engellememelidir.

### 3.6. Gönüllü Görevleri

- TC-24: Gönüllü uygun bir görevi üstlenebilmelidir.
- TC-25: Üstlenilmiş bir görev başka bir gönüllü
  tarafından üstlenilememelidir.
- TC-26: Tamamlanan görev, görev geçmişinde
  görüntülenmelidir.

### 3.7. Sağlık ve Aşı Kayıtları

- TC-27: Veteriner sağlık kaydı oluşturabilmelidir.
- TC-28: Eklenen aşı kaydı hayvanın aşı
  geçmişinde görüntülenmelidir.
- TC-29: Sonraki aşı tarihi uygulama tarihinden
  önce olamamalıdır.

### 3.8. Yetkilendirme

- TC-30: Kullanıcı başka bir kullanıcının
  başvurularını görüntüleyememelidir.
- TC-31: Gönüllü sağlık kaydı oluşturamamalıdır.
- TC-32: Yönetici başka bir barınağın hayvan
  kayıtlarını değiştirememelidir.
- TC-33: Kullanıcı kendi rolünü değiştirememelidir.
- TC-34: Yetkisiz veritabanı işlemleri RLS
  politikaları tarafından engellenmelidir.

### 3.9. Bildirimler

- TC-35: Başvuru sonuçlandığında kullanıcıya
  bildirim oluşturulmalıdır.
- TC-36: Okunan bildirimin durumu güncellenmelidir.
- TC-37: Kullanıcı başka bir kullanıcının
  bildirimlerini görüntüleyememelidir.

### 3.10. Barınak Yönetimi

- TC-38: Yönetici kendi barınak bilgilerini
  güncelleyebilmelidir.
- TC-39: Paneldeki hayvan sayısı veritabanındaki
  ilgili kayıtlarla eşleşmelidir.
- TC-40: Başvuru sonuçlandırıldığında bekleyen
  başvuru sayısı güncellenmelidir.

## 4. Kullanılacak Test Teknikleri

- Pozitif ve negatif test senaryoları
- Sınır değer analizi
- Eşdeğer bölümlere ayırma
- Durum geçiş testi
- Rol bazlı yetkilendirme testleri

## 5. Testlerin Çalıştırılması

Birim ve widget testleri Flutter test araçları
kullanılarak gerçekleştirilecektir.

Kod analizinde flutter analyze, otomatik testlerin
çalıştırılmasında flutter test komutları kullanılacaktır.

Entegrasyon ve kullanıcı senaryoları Android emülatörü
üzerinden ayrıca kontrol edilecektir.

## 6. Kabul Kriterleri

- Kritik kullanıcı işlemleri hatasız tamamlanmalıdır.
- Yetkisiz veri erişimleri engellenmelidir.
- Form doğrulama kuralları doğru çalışmalıdır.
- Otomatik testler başarıyla tamamlanmalıdır.
- Kod analizinde hata ve uyarı bulunmamalıdır.
- Tespit edilen hatalar giderildikten sonra ilgili
  testler yeniden çalıştırılmalıdır.