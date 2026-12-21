# 02 – Veri Modelleri

## Amaç

Veritabanındaki tabloları Dart sınıfları ile temsil
etmek ve uygulama ile Supabase arasındaki veri
dönüşümlerini gerçekleştirmek.

## Bağlam

- prompts/README.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- prompts/01-mimari-ve-kurulum.md

## İlgili Gereksinimler

Tüm modüllerin veri yapıları.

## Promptlar

### P-2.1 – Kullanıcı, rol ve barınak modelleri

```text
lib/models klasörü altında aşağıdaki Dart model
sınıflarını oluştur.

- role.dart → Role
- user_profile.dart → UserProfile
- shelter.dart → Shelter
- shelter_member.dart → ShelterMember

Alanları docs/04-veritabani-tasarimi.md dosyasındaki
roles, profiles, shelters ve shelter_members tablolarına
uygun şekilde tanımla.

Her model için aşağıdaki kuralları uygula.

- Alanları final olarak tanımla.
- İsimlendirmede camelCase kullan.
- Parametreli ve const constructor oluştur.
- Zorunlu alanlarda required kullan.
- İsteğe bağlı alanlarda nullable veri tipleri kullan.
- fromJson factory constructor oluştur.
- toJson metodu oluştur.
- Veritabanındaki snake_case alan adlarını Dart
  tarafında camelCase ile eşleştir.
- UUID alanlarını String olarak tanımla.
- roles.id ve profiles.role_id alanlarını int olarak tanımla.
- Tarih alanlarında DateTime kullan.
- Tarihleri ISO 8601 formatında dönüştür.
- Harici paket kullanma.
- Dosya başına ilgili prompt numarasını yaz.
- Alanların veri tiplerini ve sorumluluklarını açıkla.
```

### P-2.2 – Hayvan modelleri

```text
P-2.1 kapsamında belirlenen model yapısına uygun
şekilde aşağıdaki sınıfları oluştur.

- animal_type.dart → AnimalType
- breed.dart → Breed
- animal.dart → Animal
- animal_photo.dart → AnimalPhoto
- animal_need.dart → AnimalNeed

Veritabanı tasarımındaki ilgili tablo ve alanları
eksiksiz şekilde kullan.

- Hayvan türü ve ırk kimliklerini int olarak tanımla.
- Hayvan kimliği ve barınak kimliğini String olarak tanımla.
- Irk ve doğum tarihi alanlarını nullable olarak tanımla.
- Boolean alanlarda bool kullan.
- requiredDailyMinutes alanını int olarak tanımla.
- Hayvanın durumunu String olarak sakla.
- Yaşı veritabanında ayrı bir alan olarak saklama.
- Yaş hesaplama işlemini model içerisinde gerçekleştirme.
- animal_needs tablosunu AnimalNeed sınıfıyla temsil et.
- Her modelde fromJson ve toJson dönüşümlerini uygula.
- Tarih türündeki birth_date alanını YYYY-MM-DD
  formatında sakla.
- Dosya başına ilgili prompt numarasını yaz.
```

### P-2.3 – Favori, sahiplendirme ve uyumluluk modelleri

```text
Aşağıdaki Dart model sınıflarını oluştur.

- favorite.dart → Favorite
- adoption_application.dart → AdoptionApplication
- adoption.dart → Adoption
- compatibility_profile.dart → CompatibilityProfile

Veritabanındaki ilgili alanları eksiksiz şekilde tanımla.

- Kullanıcı ve hayvan kimliklerini String olarak tanımla.
- Başvuru durumunu String olarak sakla.
- reviewedAt ve reviewedBy alanlarını nullable tanımla.
- Günlük bakım süresi için int kullan.
- Yaşam koşullarına ilişkin mantıksal alanlarda bool kullan.
- Uyumluluk puanını model içerisinde hesaplama.
- İş kurallarını model sınıflarına ekleme.
- P-2.1 kapsamında belirlenen constructor ve veri
  dönüşüm standartlarını uygula.
- Dosya başına ilgili prompt numarasını yaz.
```

### P-2.4 – Görev, sağlık, aşı ve bildirim modelleri

```text
Aşağıdaki Dart model sınıflarını oluştur.

- task.dart → Task
- health_record.dart → HealthRecord
- vaccine.dart → Vaccine
- vaccination_record.dart → VaccinationRecord
- app_notification.dart → AppNotification

Veritabanı tasarımındaki alanları kullan.

- Görev durumunu String olarak tanımla.
- assignedTo, animalId ve completedAt alanlarını
  Task sınıfında nullable tanımla.
- Aşı çeşidi kimliğini int olarak tanımla.
- Sonraki aşı tarihini nullable tanımla.
- Bildirim okunma durumunu bool olarak tanımla.
- Bildirim sınıfını Flutter'ın Notification sınıfıyla
  isim çakışmasını önlemek için AppNotification
  olarak adlandır.
- Tarih ve saat alanlarını uygun ISO 8601 formatında
  dönüştür.
- P-2.1 model standartlarını uygula.
- Dosya başına ilgili prompt numarasını yaz.
```
### P-2.5 – Veri modellerinin birim testleri

```text
P-2.1, P-2.2, P-2.3 ve P-2.4 kapsamında oluşturulan
18 veri modelinin birim testlerini yaz.

Testleri test/models_test.dart dosyasında oluştur.

- flutter_test paketini kullan.
- Her model için ayrı bir test tanımla.
- Testleri ilgili prompt gruplarına göre group()
  kullanarak düzenle.
- Örnek JSON verilerini Map<String, dynamic>
  yapısıyla oluştur.
- fromJson ile oluşturulan nesnelerin alanlarını
  kontrol et.
- toJson ile elde edilen verileri beklenen
  değerlerle karşılaştır.
- Nullable alanların null değer aldığında hata
  oluşturmadığını doğrula.
- Tarih alanlarının doğru formata
  dönüştürüldüğünü kontrol et.
- Test isimlerini Türkçe ve açıklayıcı yaz.
- Gerçek veritabanı bağlantısı kullanma.
- Testleri flutter test komutuyla çalıştır.
- Kodları flutter analyze ile kontrol et.
```
## Kabul Kriterleri

- AC-2.1 Veritabanındaki 18 tabloya karşılık
  gelen model sınıfları oluşturulmalıdır.
- AC-2.2 Tüm modeller JSON verisinden
  oluşturulabilmelidir.
- AC-2.3 Tüm modeller JSON verisine
  dönüştürülebilmelidir.
- AC-2.4 Nullable alanlar null değer aldığında
  dönüşüm hatası oluşmamalıdır.
- AC-2.5 Model sınıflarında veritabanı sorgusu
  bulunmamalıdır.
- AC-2.6 Model sınıflarında arayüz kodu
  bulunmamalıdır.
- AC-2.7 Kod analizinde hata bulunmamalıdır.

## Kapsam Dışı

- Supabase bağlantısı
- Veritabanı sorguları
- Kullanıcı arayüzü
- Durum yönetimi
- İş kurallarının uygulanması

## Beklenen Çıktılar

- 18 adet Dart model sınıfı
- Her model için fromJson constructor
- Her model için toJson metodu
- test/models_test.dart

## İlgili Testler

Her modelin JSON verisinden doğru oluşturulduğu
ve tekrar JSON formatına dönüştürülebildiği
kontrol edilecektir.

Nullable alanların dönüşümleri ayrıca test edilecektir.
## Uygulama ve Doğrulama Sonuçları

P-2.1 ile P-2.4 arasındaki promptlar uygulanarak
veritabanı tasarımına uygun 18 adet Dart model
sınıfı oluşturuldu.

P-2.5 kapsamında modellerin JSON dönüşümlerini,
nullable alanlarını ve tarih dönüşümlerini kontrol
eden 26 birim testi yazıldı.

### Test Sonuçları

- flutter analyze – Hata veya uyarı bulunmadı.
- flutter test – 27 test başarıyla tamamlandı.
- 26 model birim testi başarılı.
- 1 başlangıç ekranı widget testi başarılı.

### Oluşturulan Dosyalar

- lib/models/ klasörü altında 18 model sınıfı
- test/models_test.dart