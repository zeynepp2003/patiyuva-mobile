# Sahiplendirme Modülü

## 1. Amaç

Hayvan sahiplenmek isteyen kullanıcıların başvuru
oluşturmasını, başvurularını takip etmesini ve barınak
yöneticilerinin başvuruları değerlendirmesini sağlamak.

## 2. İlgili Gereksinimler

FR-17, FR-18, FR-19, FR-20, FR-21, FR-22, FR-23

## 3. İlgili Ekranlar

- S-05 Hayvan Detay
- S-07 Sahiplendirme Başvurusu
- S-08 Başvurularım
- S-10 Uyumluluk Sonucu
- S-19 Başvuru Yönetimi

## 4. Kullanılacak Tablolar

- adoption_applications
- adoptions
- animals
- profiles
- shelters
- notifications

## 5. Başvuru Oluşturma

Kullanıcı, hayvan detay veya uyumluluk sonucu ekranından
sahiplendirme başvurusu oluşturabilir.

Başvuru formunda aşağıdaki bilgiler bulunur.

- Hayvan bilgileri
- Kullanıcının adı ve soyadı
- Telefon numarası
- Şehir
- Sahiplenme gerekçesi
- Başvuru onay kutusu

Kullanıcının iletişim bilgileri profilinden alınır.

Form doğrulandıktan sonra başvuru pending durumuyla
kaydedilir ve kullanıcı Başvurularım ekranına yönlendirilir.

## 6. Başvuru Takibi

Kullanıcı kendi başvurularını ve başvurularının
güncel durumlarını görüntüleyebilir.

Başvurular en yeniden en eskiye doğru sıralanır.

Başvuru durumları:

- pending – Beklemede
- approved – Onaylandı
- rejected – Reddedildi

## 7. Başvuruların Değerlendirilmesi

Barınak yöneticisi yalnızca sorumlu olduğu barınağa
ait başvuruları görüntüleyebilir.

Başvuru sahibinin bilgilerini ve sahiplenme
gerekçesini inceleyerek başvuruyu onaylayabilir
veya reddedebilir.

### 7.1. Başvurunun Onaylanması

1. Başvurunun beklemede olduğu kontrol edilir.
2. Hayvanın sahiplendirilmeye uygunluğu kontrol edilir.
3. Başvuru durumu approved olarak güncellenir.
4. Hayvanın durumu adopted olarak değiştirilir.
5. Adoptions tablosunda sahiplendirme kaydı oluşturulur.
6. Aynı hayvana ait diğer bekleyen başvurular reddedilir.
7. İlgili kullanıcılara sonuç bildirimi oluşturulur.

Veri tutarlılığını korumak amacıyla bu işlemler
tek bir veritabanı transaction'ı içerisinde
gerçekleştirilecektir.

### 7.2. Başvurunun Reddedilmesi

Başvuru durumu rejected olarak güncellenir.

Hayvanın mevcut durumu değiştirilmez.
Başvuru sahibine sonuç bildirimi gönderilir.

## 8. İş Kuralları

- Yalnızca sahiplendirilmeye uygun hayvanlara
  başvuru yapılabilir.
- Kullanıcı aynı hayvan için birden fazla bekleyen
  başvuru oluşturamaz.
- Bir hayvan için farklı kullanıcılar başvurabilir.
- Bir hayvan yalnızca bir kullanıcıya sahiplendirilebilir.
- Sonuçlandırılmış başvurular tekrar değerlendirilemez.
- Başvuru onay kutusu işaretlenmeden başvuru
  gönderilemez.
- Uyumluluk puanı başvuru yapılmasını engellemez.
- Başvuru değerlendirme tarihi ve değerlendiren
  yönetici bilgisi kaydedilir.

## 9. Hata Durumları

- Eksik başvuru bilgileri
- Tekrarlanan başvuru
- Hayvanın daha önce sahiplendirilmiş olması
- Başvurunun daha önce sonuçlandırılmış olması
- Yetkisiz değerlendirme girişimi
- Veritabanı bağlantı hatası

## 10. İlgili Test Senaryoları

TC-15, TC-16, TC-17, TC-18, TC-19, TC-30 ve TC-35

## 11. Kabul Kriterleri

- Geçerli başvuru beklemede durumuyla kaydedilmelidir.
- Tekrarlanan bekleyen başvurular engellenmelidir.
- Başvuru onaylandığında sahiplendirme kaydı
  oluşturulmalıdır.
- Sahiplendirilen hayvan yeni başvuru almamalıdır.
- Aynı hayvana ait diğer bekleyen başvurular
  otomatik olarak reddedilmelidir.
- Başvuru sonucu kullanıcıya bildirilmelidir.
- Yetkisiz kullanıcılar başvuruları
  sonuçlandıramamalıdır.