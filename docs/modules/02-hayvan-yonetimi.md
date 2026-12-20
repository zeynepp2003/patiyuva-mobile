# Hayvan Yönetimi Modülü

## 1. Amaç

Barınaklarda bulunan hayvanların bilgilerinin kaydedilmesi,
güncellenmesi, listelenmesi ve kullanıcılar tarafından
incelenmesini sağlamak.

## 2. İlgili Gereksinimler

FR-07, FR-08, FR-09, FR-10, FR-11, FR-12

## 3. İlgili Ekranlar

- S-03 Ana Sayfa
- S-04 Hayvan Keşfet
- S-05 Hayvan Detay
- S-18 Hayvan Yönetimi

## 4. Kullanılacak Tablolar

- animals
- animal_types
- breeds
- animal_photos
- animal_needs
- shelters

## 5. Hayvan Ekleme

Barınak yöneticisi aşağıdaki bilgileri girerek
yeni bir hayvan kaydı oluşturabilir.

- Hayvan adı
- Tür
- Irk
- Doğum tarihi
- Cinsiyet
- Açıklama
- Hayvan durumu
- Fotoğraflar
- Bakım ihtiyaçları

Girilen bilgiler doğrulandıktan sonra ilgili
barınak ile ilişkilendirilerek kaydedilir.

## 6. Hayvan Listeleme ve Filtreleme

Kullanıcılar sahiplendirilmeye uygun hayvanları
listeleyebilir.

Hayvanlar aşağıdaki kriterlere göre filtrelenebilir.

- İsim
- Tür
- Yaş
- Cinsiyet

Hayvan kartlarında fotoğraf, isim, yaş ve tür
bilgileri gösterilir.

Bir hayvan kartına dokunulduğunda detay ekranına
geçiş yapılır.

## 7. Hayvan Güncelleme ve Silme

Barınak yöneticisi yalnızca sorumlu olduğu
barınaktaki hayvanların bilgilerini düzenleyebilir.

Silme işleminden önce kullanıcıdan onay alınır.
Geçmiş sağlık veya sahiplendirme kayıtları bulunan
hayvanların silinmesine izin verilmez.

## 8. Fotoğraf Yönetimi

Hayvan fotoğrafları Supabase Storage üzerinde
saklanacaktır.

Fotoğrafların dosya yolları animal_photos
tablosunda tutulacaktır.

Bir hayvana birden fazla fotoğraf eklenebilir.
Yalnızca bir fotoğraf ana fotoğraf olarak seçilebilir.

## 9. İş Kuralları

- Hayvan adı, türü, cinsiyeti ve durumu zorunludur.
- Doğum tarihi gelecekte olamaz.
- Hayvanın yaşı doğum tarihinden hesaplanır.
- Seçilen ırk hayvanın türüne uygun olmalıdır.
- Yeni hayvan kaydı bir barınağa bağlı olmalıdır.
- Sahiplendirilen hayvanlar keşfet ekranında
  gösterilmez.
- Tedavi altındaki hayvanlara başvuru yapılamaz.
- Yetkisiz kullanıcılar hayvan bilgilerini
  değiştiremez.

## 10. Hata Durumları

- Zorunlu bilgilerin eksik olması
- Geçersiz doğum tarihi
- Fotoğraf yükleme hatası
- Hayvan kaydının bulunamaması
- Yetkisiz işlem girişimi
- Veritabanı bağlantı hatası

## 11. İlgili Test Senaryoları

TC-07, TC-08, TC-09, TC-10, TC-11 ve TC-32

## 12. Kabul Kriterleri

- Geçerli bilgilerle hayvan kaydı oluşturulmalıdır.
- Güncellenen bilgiler ekrana yansımalıdır.
- Filtreleme işlemleri doğru sonuç vermelidir.
- Hayvan detayları doğru görüntülenmelidir.
- Yetkisiz ekleme, güncelleme ve silme
  işlemleri engellenmelidir.
- Sahiplendirilen hayvanlar keşfet ekranında
  bulunmamalıdır.