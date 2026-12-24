# 02 – Veri Modelleri

## Amaç

Veritabanındaki tabloları Dart sınıfları ile temsil
etmek ve uygulama ile Supabase arasındaki veri
dönüşümlerini gerçekleştirmek.

## Bağlam

- prompts/README.md
- prompts/01-mimari-ve-kurulum.md

Bu prompt, PatiYuva uygulamasının veri modellerini
harici veritabanı dokümanlarına ihtiyaç duymadan
oluşturmak için gerekli alanları, veri tiplerini,
isimlendirme kurallarını ve JSON dönüşümlerini
içermektedir.

## İlgili Gereksinimler

Tüm modüllerin veri yapıları.

## Ortak Model Kuralları

Aşağıdaki kurallar bütün veri modelleri için geçerlidir.

- Her model ayrı bir Dart dosyasında oluşturulmalıdır.
- Dosyalar lib/models/ klasöründe bulunmalıdır.
- Dosya isimlerinde snake_case kullanılmalıdır.
- Sınıf isimlerinde PascalCase kullanılmalıdır.
- Alan isimlerinde camelCase kullanılmalıdır.
- Bütün alanlar final olarak tanımlanmalıdır.
- const constructor kullanılmalıdır.
- Constructor parametreleri named parameter olmalıdır.
- Zorunlu alanlarda required kullanılmalıdır.
- Nullable alanlar soru işareti (?) ile belirtilmiştir.
- Nullable alanlar constructor içerisinde isteğe
  bağlı olmalıdır.
- UUID alanları String olarak tanımlanmalıdır.
- PostgreSQL INTEGER alanları int olmalıdır.
- PostgreSQL BOOLEAN alanları bool olmalıdır.
- PostgreSQL TEXT alanları String olmalıdır.
- DATE ve TIMESTAMPTZ alanları DateTime olmalıdır.
- Her modelde fromJson factory constructor bulunmalıdır.
- Her modelde toJson metodu bulunmalıdır.
- JSON işlemlerinde Map<String, dynamic> kullanılmalıdır.
- JSON anahtarları snake_case olmalıdır.
- Nullable alanların JSON dönüşümlerinde null
  değerleri korunmalıdır.
- Harici model oluşturma paketleri kullanılmamalıdır.
- Model sınıflarında arayüz, veritabanı sorgusu
  ve iş mantığı bulunmamalıdır.
- Dosya başına ilgili prompt numarası yorum
  satırı olarak eklenmelidir.
- Belirtilen alanların isimleri, sıraları ve veri
  tipleri korunmalıdır.
- Belirtilmeyen alanlar eklenmemelidir.
- Belirtilen alanlar kaldırılmamalıdır.

### JSON Dönüşüm Kuralları

Dart alanları JSON anahtarlarına aşağıdaki
isimlendirme kuralıyla dönüştürülmelidir.

- userId → user_id
- shelterId → shelter_id
- animalId → animal_id
- fullName → full_name
- createdAt → created_at
- isPrimary → is_primary
- requiredDailyMinutes → required_daily_minutes

Aynı dönüşüm bütün model alanlarına uygulanmalıdır.

### Tarih Dönüşüm Kuralları

DATE türündeki aşağıdaki alanlar JSON çıktısında
YYYY-MM-DD formatında saklanmalıdır.

- birthDate
- adoptionDate
- taskDate
- examinationDate
- vaccinationDate
- nextVaccinationDate

TIMESTAMPTZ türündeki aşağıdaki alanlar ISO 8601
tarih ve saat formatında saklanmalıdır.

- createdAt
- joinedAt
- reviewedAt
- updatedAt
- completedAt

JSON verisinden tarih okunurken DateTime.parse()
kullanılmalıdır.

Tarih ve saat değerleri JSON formatına dönüştürülürken
toIso8601String() kullanılmalıdır.

Yalnızca tarih içeren alanlarda saat bilgisi
JSON çıktısına dahil edilmemelidir.

Nullable tarih alanlarında null kontrolü yapılmalıdır.

## Promptlar

### P-2.1 – Kullanıcı, rol ve barınak modelleri

```text
PatiYuva uygulaması için aşağıdaki dört Dart model
sınıfını lib/models/ klasöründe oluştur.

Ortak Model Kuralları, JSON Dönüşüm Kuralları
ve Tarih Dönüşüm Kurallarını uygula.

1. role.dart
Sınıf: Role
Veritabanı tablosu: roles

Alanlar:
- int id
- String name
- String? description

2. user_profile.dart
Sınıf: UserProfile
Veritabanı tablosu: profiles

Alanlar:
- String id
- int roleId
- String fullName
- String phone
- String city
- String? avatarUrl
- DateTime createdAt

3. shelter.dart
Sınıf: Shelter
Veritabanı tablosu: shelters

Alanlar:
- String id
- String name
- String city
- String address
- String phone
- int capacity
- DateTime createdAt

4. shelter_member.dart
Sınıf: ShelterMember
Veritabanı tablosu: shelter_members

Alanlar:
- String id
- String shelterId
- String userId
- DateTime joinedAt

Ek kurallar:

- UserProfile.id alanı Supabase Auth kullanıcı
  kimliğini temsil etsin.
- Kullanıcı şifresini model içerisinde saklama.
- Role.id ve UserProfile.roleId alanlarını int kullan.
- ShelterMember içerisinde üyelik tarihini
  joinedAt alanıyla temsil et.
- Her model için fromJson ve toJson oluştur.
- Dosya başına P-2.1 yorumunu ekle.
- Alanların veri tiplerini ve sorumluluklarını açıkla.
```

### P-2.2 – Hayvan modelleri

```text
PatiYuva uygulaması için aşağıdaki beş Dart model
sınıfını lib/models/ klasöründe oluştur.

Ortak Model Kuralları, JSON Dönüşüm Kuralları
ve Tarih Dönüşüm Kurallarını uygula.

1. animal_type.dart
Sınıf: AnimalType
Veritabanı tablosu: animal_types

Alanlar:
- int id
- String name

2. breed.dart
Sınıf: Breed
Veritabanı tablosu: breeds

Alanlar:
- int id
- int animalTypeId
- String name

3. animal.dart
Sınıf: Animal
Veritabanı tablosu: animals

Alanlar:
- String id
- String shelterId
- int animalTypeId
- int? breedId
- String name
- DateTime? birthDate
- String gender
- String? description
- String status
- DateTime createdAt

4. animal_photo.dart
Sınıf: AnimalPhoto
Veritabanı tablosu: animal_photos

Alanlar:
- String id
- String animalId
- String photoPath
- bool isPrimary

5. animal_need.dart
Sınıf: AnimalNeed
Veritabanı tablosu: animal_needs

Alanlar:
- String id
- String animalId
- bool apartmentFriendly
- bool needsGarden
- bool childFriendly
- bool petFriendly
- int requiredDailyMinutes
- bool requiresExperience

Ek kurallar:

- Animal.status alanı aşağıdaki durumları temsil etsin.
  available, under_treatment, adopted.
- Hayvanın yaşını ayrı bir alan olarak saklama.
- Yaş hesaplama işlemini model içerisinde gerçekleştirme.
- AnimalPhoto.photoPath alanı Supabase Storage
  içerisindeki dosya yolunu temsil etsin.
- Fotoğraf alanının JSON anahtarı photo_path olsun.
- Hayvanın bakım ve yaşam koşullarını AnimalNeed
  modeli içerisinde sakla.
- requiredDailyMinutes alanını AnimalNeed
  modelinde tanımla.
- AnimalNeed içerisindeki mantıksal alanları
  bool olarak tanımla.
- Her model için fromJson ve toJson oluştur.
- Dosya başına P-2.2 yorumunu ekle.
```

### P-2.3 – Favori, sahiplendirme ve uyumluluk modelleri

```text
PatiYuva uygulaması için aşağıdaki dört Dart model
sınıfını lib/models/ klasöründe oluştur.

Ortak Model Kuralları, JSON Dönüşüm Kuralları
ve Tarih Dönüşüm Kurallarını uygula.

1. favorite.dart
Sınıf: Favorite
Veritabanı tablosu: favorites

Alanlar:
- String id
- String userId
- String animalId
- DateTime createdAt

2. adoption_application.dart
Sınıf: AdoptionApplication
Veritabanı tablosu: adoption_applications

Alanlar:
- String id
- String userId
- String animalId
- String applicationNote
- String status
- DateTime createdAt
- DateTime? reviewedAt
- String? reviewedBy

3. adoption.dart
Sınıf: Adoption
Veritabanı tablosu: adoptions

Alanlar:
- String id
- String applicationId
- String animalId
- DateTime adoptionDate

4. compatibility_profile.dart
Sınıf: CompatibilityProfile
Veritabanı tablosu: compatibility_profiles

Alanlar:
- String id
- String userId
- String housingType
- bool hasGarden
- bool hasChildren
- bool hasOtherPets
- int dailyAvailableMinutes
- bool hasExperience
- DateTime updatedAt

Ek kurallar:

- AdoptionApplication.status alanı aşağıdaki
  durumları temsil etsin.
  pending, approved, rejected.
- Başvuru açıklamasını applicationNote alanında sakla.
- Değerlendirme yapılmamış başvurularda reviewedAt
  ve reviewedBy null olabilsin.
- Adoption modelinde yalnızca belirtilen dört
  alanı kullan.
- Sahiplenen kullanıcı bilgisine ilgili başvuru
  üzerinden erişileceğini dikkate al.
- housingType alanı apartment ve house
  değerlerini temsil etsin.
- dailyAvailableMinutes kullanıcının günlük
  ayırabileceği bakım süresini dakika olarak saklasın.
- Uyumluluk puanını model içerisinde hesaplama.
- Her model için fromJson ve toJson oluştur.
- Dosya başına P-2.3 yorumunu ekle.
```

### P-2.4 – Görev, sağlık, aşı ve bildirim modelleri

```text
PatiYuva uygulaması için aşağıdaki beş Dart model
sınıfını lib/models/ klasöründe oluştur.

Ortak Model Kuralları, JSON Dönüşüm Kuralları
ve Tarih Dönüşüm Kurallarını uygula.

1. task.dart
Sınıf: Task
Veritabanı tablosu: tasks

Alanlar:
- String id
- String shelterId
- String? animalId
- String createdBy
- String? assignedTo
- String title
- String description
- DateTime taskDate
- String status
- DateTime? completedAt

2. health_record.dart
Sınıf: HealthRecord
Veritabanı tablosu: health_records

Alanlar:
- String id
- String animalId
- String veterinarianId
- String diagnosis
- String? treatment
- String? notes
- DateTime examinationDate

3. vaccine.dart
Sınıf: Vaccine
Veritabanı tablosu: vaccines

Alanlar:
- int id
- String name
- String? description

4. vaccination_record.dart
Sınıf: VaccinationRecord
Veritabanı tablosu: vaccination_records

Alanlar:
- String id
- String animalId
- int vaccineId
- String veterinarianId
- DateTime vaccinationDate
- DateTime? nextVaccinationDate
- String? notes

5. app_notification.dart
Sınıf: AppNotification
Veritabanı tablosu: notifications

Alanlar:
- String id
- String userId
- String title
- String message
- bool isRead
- DateTime createdAt

Ek kurallar:

- Task.status alanı aşağıdaki durumları temsil etsin.
  available, assigned, completed.
- Hayvanla ilişkili olmayan görevlerde animalId
  null olabilsin.
- Henüz üstlenilmemiş görevlerde assignedTo
  null olabilsin.
- Tamamlanmamış görevlerde completedAt null olabilsin.
- Görev tarihini taskDate alanında sakla.
- Sağlık kayıtlarında teşhis bilgisini diagnosis,
  tedavi bilgisini treatment alanında sakla.
- Aşı uygulama tarihini vaccinationDate alanında
  sakla.
- Sonraki aşı tarihini nextVaccinationDate
  alanında sakla.
- Bildirim sınıfını Flutter'ın Notification sınıfıyla
  isim çakışmasını önlemek için AppNotification
  olarak adlandır.
- Bildirim içeriğini message alanında sakla.
- Her model için fromJson ve toJson oluştur.
- Dosya başına P-2.4 yorumunu ekle.
```

### P-2.5 – Veri modellerinin birim testleri

```text
P-2.1, P-2.2, P-2.3 ve P-2.4 kapsamında oluşturulan
18 veri modelinin birim testlerini yaz.

Testleri test/models_test.dart dosyasında oluştur.

Teknik kurallar:

- flutter_test paketini kullan.
- Testleri ilgili prompt gruplarına göre group()
  kullanarak düzenle.
- Örnek JSON verilerini Map<String, dynamic>
  yapısıyla oluştur.
- Her model için ayrı bir JSON dönüşüm testi yaz.
- fromJson ile oluşturulan nesnelerin alanlarını
  kontrol et.
- toJson ile elde edilen verileri beklenen
  değerlerle karşılaştır.
- Tarih ve saat dönüşümlerini kontrol et.
- JSON anahtarlarının snake_case formatında
  olduğunu doğrula.
- Test isimlerini Türkçe ve açıklayıcı yaz.
- Gerçek veritabanı bağlantısı kullanma.

Aşağıdaki 18 model için birer JSON dönüşüm
testi oluştur.

1. Role
2. UserProfile
3. Shelter
4. ShelterMember
5. AnimalType
6. Breed
7. Animal
8. AnimalPhoto
9. AnimalNeed
10. Favorite
11. AdoptionApplication
12. Adoption
13. CompatibilityProfile
14. Task
15. HealthRecord
16. Vaccine
17. VaccinationRecord
18. AppNotification

Aşağıdaki sekiz ek nullable alan testini oluştur.

1. Role.description null olabilmeli.
2. UserProfile.avatarUrl null olabilmeli.
3. Animal.breedId, birthDate ve description
   null olabilmeli.
4. AdoptionApplication.reviewedAt ve reviewedBy
   null olabilmeli.
5. Task.animalId, assignedTo ve completedAt
   null olabilmeli.
6. HealthRecord.treatment ve notes null olabilmeli.
7. Vaccine.description null olabilmeli.
8. VaccinationRecord.nextVaccinationDate ve notes
   null olabilmeli.

Toplam 26 model birim testi oluştur.

Mevcut başlangıç ekranı widget testini koru.

Bu aşamanın sonunda toplam 27 otomatik testin
başarılı olması beklenmektedir.

Aşağıdaki komutları çalıştır.

dart format lib/models/ test/models_test.dart
flutter analyze
flutter test

Analiz ve test sonuçlarını raporla.
Çalıştırılmayan testleri başarılı olarak bildirme.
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
- AC-2.8 Toplam 18 modelde 106 veri alanı bulunmalıdır.
- AC-2.9 Alan isimleri ve veri tipleri promptlarda
  belirtilen tanımlarla uyumlu olmalıdır.
- AC-2.10 JSON anahtarları snake_case formatında
  olmalıdır.
- AC-2.11 DATE alanları YYYY-MM-DD formatında
  dönüştürülmelidir.
- AC-2.12 TIMESTAMPTZ alanları ISO 8601 formatında
  dönüştürülmelidir.
- AC-2.13 Toplam 26 model birim testi başarılı
  olmalıdır.
- AC-2.14 Mevcut başlangıç ekranı widget testi
  başarılı olmalıdır.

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