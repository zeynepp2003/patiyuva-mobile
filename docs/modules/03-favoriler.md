# Favoriler Modülü

## 1. Amaç

Kullanıcıların ilgilendikleri hayvanları favorilerine
ekleyerek daha sonra kolayca ulaşabilmelerini sağlamak.

## 2. İlgili Gereksinimler

FR-13, FR-14, FR-15, FR-16

## 3. İlgili Ekranlar

- S-03 Ana Sayfa
- S-04 Hayvan Keşfet
- S-05 Hayvan Detay
- S-06 Favorilerim

## 4. Kullanılacak Tablolar

- favorites
- animals
- animal_photos
- profiles

## 5. Favorilere Ekleme

Kullanıcı, hayvan kartında veya hayvan detay ekranında
bulunan kalp simgesine dokunarak ilgili hayvanı
favorilerine ekleyebilir.

İşlem başarılı olduğunda favorites tablosuna kullanıcı
ve hayvan bilgilerini ilişkilendiren bir kayıt eklenir.
Kalp simgesi dolu olarak gösterilir.

## 6. Favorilerden Çıkarma

Kullanıcı favorilerine eklediği bir hayvanın kalp
simgesine tekrar dokunarak favorilerinden çıkarabilir.

İlgili kayıt favorites tablosundan silinir ve
arayüz güncellenir.

## 7. Favorilerin Listelenmesi

Kullanıcının favorilerine eklediği hayvanlar
Favorilerim ekranında listelenir.

Favori hayvan bulunmuyorsa kullanıcıya
"Henüz favorilerine eklediğin bir hayvan yok."
mesajı gösterilir.

Sahiplendirilmiş hayvanlar favorilerde
"Sahiplendirildi" etiketiyle gösterilir.

## 8. İş Kuralları

- Kullanıcı yalnızca kendi favorilerini yönetebilir.
- Aynı hayvan bir kullanıcının favorilerine
  birden fazla kez eklenemez.
- Favori bilgileri kullanıcı çıkış yaptığında korunur.
- Favori durumundaki değişiklikler ilgili tüm
  ekranlara yansıtılır.
- Sahiplendirilmiş hayvanlara başvuru yapılamaz.

## 9. Hata Durumları

- Hayvan kaydının bulunamaması
- Tekrarlanan favori kaydı
- İnternet bağlantısının bulunmaması
- Yetkisiz erişim girişimi

## 10. İlgili Test Senaryoları

TC-12, TC-13 ve TC-14

## 11. Kabul Kriterleri

- Favorilere eklenen hayvan listede görünmelidir.
- Favorilerden çıkarılan hayvan listeden kaldırılmalıdır.
- Aynı hayvan için tekrarlanan kayıt oluşmamalıdır.
- Kullanıcı başka bir kullanıcının favorilerine
  erişememelidir.
- Favori bilgileri uygulama yeniden açıldığında
  korunmalıdır.