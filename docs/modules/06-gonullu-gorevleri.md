# Gönüllü ve Görev Yönetimi Modülü

## 1. Amaç

Barınaklardaki günlük bakım faaliyetlerinin düzenlenmesini,
gönüllülerin uygun görevleri üstlenmesini ve görevlerin
tamamlanma durumlarının takip edilmesini sağlamak.

## 2. İlgili Gereksinimler

FR-29, FR-30, FR-31, FR-32, FR-33, FR-34, FR-35

## 3. İlgili Ekranlar

- S-11 Gönüllü Ana Sayfası
- S-12 Görev Detay
- S-13 Görevlerim
- S-20 Görev Yönetimi

## 4. Kullanılacak Tablolar

- tasks
- profiles
- shelters
- shelter_members
- animals
- notifications

## 5. Görev Oluşturma

Barınak yöneticisi aşağıdaki bilgileri girerek
yeni bir görev oluşturabilir.

- Görev başlığı
- Görev açıklaması
- Görev tarihi
- İlgili hayvan (isteğe bağlı)

Görevler yöneticinin sorumlu olduğu barınakla
ilişkilendirilir.

Yeni oluşturulan görevler available durumunda
kaydedilir.

Örnek görevler:

- Hayvanların beslenmesi
- Mama ve su kaplarının temizlenmesi
- Köpeklerin gezdirilmesi
- Barınak temizliği
- Hayvanların günlük bakımının yapılması

## 6. Görevlerin Listelenmesi

Gönüllüler üyesi oldukları barınaklara ait uygun
görevleri görüntüleyebilir.

Görevler tarih sırasına göre listelenir.

Her görev kartında görev başlığı, barınak adı,
görev tarihi ve görev durumu gösterilir.

## 7. Görev Üstlenme

1. Gönüllü uygun bir görevi seçer.
2. Görev detaylarını inceler.
3. Görevi Üstlen butonuna dokunur.
4. Görevin hâlâ uygun olduğu kontrol edilir.
5. Gönüllünün kullanıcı kimliği assigned_to
   alanına kaydedilir.
6. Görev durumu assigned olarak güncellenir.
7. Görev, gönüllünün aktif görevlerine eklenir.

Görev üstlenme işlemi veritabanı seviyesinde
koşullu güncelleme ile gerçekleştirilecektir.

## 8. Görev Tamamlama

Gönüllü üstlendiği görevi tamamladıktan sonra
Görevi Tamamla butonuna dokunur.

Görev durumu completed olarak güncellenir ve
tamamlanma zamanı completed_at alanına kaydedilir.

Tamamlanan görevler görev geçmişinde görüntülenir.

## 9. Görev Durumları

- available – Üstlenilmeye uygun
- assigned – Gönüllü tarafından üstlenildi
- completed – Tamamlandı

Görevler sırasıyla available, assigned ve completed
durumlarından geçer.

## 10. İş Kuralları

- Görevleri yalnızca barınak yöneticisi oluşturabilir.
- Görev başlığı, açıklaması ve tarihi zorunludur.
- Yeni görev tarihi geçmiş bir tarih olamaz.
- Gönüllü yalnızca üyesi olduğu barınağın
  görevlerini üstlenebilir.
- Aynı görev birden fazla gönüllü tarafından
  üstlenilemez.
- Gönüllü birden fazla görev üstlenebilir.
- Görev yalnızca ilgili gönüllü tarafından
  tamamlanabilir.
- Tamamlanan görev tekrar üstlenilemez.
- Tamamlanan görevler geçmiş kayıtlarının korunması
  amacıyla silinemez.
- Üstlenilmiş bir görev düzenlendiğinde ilgili
  gönüllüye bildirim gönderilir.
- Göreve bağlanan hayvan ilgili barınağa ait olmalıdır.

## 11. Hata Durumları

- Eksik görev bilgileri
- Geçersiz görev tarihi
- Görevin başka bir gönüllü tarafından üstlenilmesi
- Görev kaydının bulunamaması
- Yetkisiz işlem girişimi
- Veritabanı bağlantı hatası

## 12. İlgili Test Senaryoları

TC-24, TC-25, TC-26 ve TC-34

## 13. Kabul Kriterleri

- Yönetici geçerli bilgilerle görev oluşturabilmelidir.
- Gönüllü uygun görevleri listeleyebilmelidir.
- Üstlenilen görev aktif görevler listesine eklenmelidir.
- Aynı görev iki gönüllüye atanamamalıdır.
- Tamamlanan görev geçmiş görevler listesine taşınmalıdır.
- Yetkisiz görev değişiklikleri engellenmelidir.