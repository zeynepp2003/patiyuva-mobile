# PatiYuva – Veritabanı Tasarımı

## 1. Genel Yapı

Uygulamanın verileri Supabase üzerinde PostgreSQL
veritabanında saklanacaktır. Veritabanı ilişkisel
olarak tasarlanmıştır.

Her tablo birincil anahtar (Primary Key) ile
tanımlanacak, tablolar arasındaki ilişkiler yabancı
anahtarlar (Foreign Key) aracılığıyla kurulacaktır.

Kullanıcı kimlik doğrulama işlemleri Supabase Auth
tarafından gerçekleştirilecektir. Kullanıcı şifreleri
uygulamaya ait tablolarda saklanmayacaktır.

## 2. Veritabanı Tabloları

### 2.1. roles

Sistemde bulunan kullanıcı rollerini tutar.

- id (PK)
- name (UNIQUE)
- description

Roller user, volunteer, veterinarian ve
shelter_manager olarak tanımlanacaktır.

### 2.2. profiles

Kullanıcıların kişisel bilgilerini tutar.

- id (PK, FK - auth.users.id)
- role_id (FK - roles.id)
- full_name
- phone
- city
- avatar_url
- created_at

### 2.3. shelters

Barınaklara ait temel bilgileri tutar.

- id (PK)
- name
- city
- address
- phone
- capacity
- created_at

### 2.4. shelter_members

Gönüllülerin, veterinerlerin ve yöneticilerin
bağlı oldukları barınakları tutar.

- id (PK)
- shelter_id (FK - shelters.id)
- user_id (FK - profiles.id)
- joined_at

Aynı kullanıcı aynı barınağa birden fazla
kez eklenemez.

### 2.5. animal_types

Hayvan türlerini tutar.

- id (PK)
- name (UNIQUE)

### 2.6. breeds

Hayvan türlerine ait ırk bilgilerini tutar.

- id (PK)
- animal_type_id (FK - animal_types.id)
- name

### 2.7. animals

Barınaklarda bulunan hayvanların bilgilerini tutar.

- id (PK)
- shelter_id (FK - shelters.id)
- animal_type_id (FK - animal_types.id)
- breed_id (FK - breeds.id, isteğe bağlı)
- name
- birth_date
- gender
- description
- status
- created_at

Hayvan durumları:

- available
- under_treatment
- adopted

Seçilen ırk, hayvanın türü ile uyumlu olmalıdır.

### 2.8. animal_photos

Hayvanlara ait fotoğrafların depolama yollarını tutar.

- id (PK)
- animal_id (FK - animals.id)
- photo_path
- is_primary

Bir hayvana birden fazla fotoğraf eklenebilir.
En fazla bir fotoğraf ana fotoğraf olarak seçilebilir.

### 2.9. favorites

Kullanıcıların favorilerine eklediği hayvanları tutar.

- id (PK)
- user_id (FK - profiles.id)
- animal_id (FK - animals.id)
- created_at

Aynı kullanıcı ve hayvan ikilisi tekrar edemez.

### 2.10. adoption_applications

Kullanıcıların sahiplendirme başvurularını tutar.

- id (PK)
- user_id (FK - profiles.id)
- animal_id (FK - animals.id)
- application_note
- status
- created_at
- reviewed_at
- reviewed_by (FK - profiles.id)

Başvuru durumları:

- pending
- approved
- rejected

Aynı kullanıcı aynı hayvan için birden fazla
bekleyen başvuru oluşturamaz.

### 2.11. adoptions

Onaylanan başvurular sonucunda gerçekleşen
sahiplendirme işlemlerini tutar.

- id (PK)
- application_id (FK - adoption_applications.id, UNIQUE)
- animal_id (FK - animals.id, UNIQUE)
- adoption_date

Her hayvan için yalnızca bir sahiplendirme
kaydı oluşturulabilir. Hayvan bilgisi onaylanan
başvurudaki hayvan ile aynı olmalıdır.

### 2.12. compatibility_profiles

Kullanıcıların yaşam koşullarını ve hayvan
bakımına ilişkin bilgilerini tutar.

- id (PK)
- user_id (FK - profiles.id, UNIQUE)
- housing_type
- has_garden
- has_children
- has_other_pets
- daily_available_minutes
- has_experience
- updated_at

### 2.13. animal_needs

Hayvanların bakım ihtiyaçlarını ve yaşam
koşullarına uygunluk bilgilerini tutar.

- id (PK)
- animal_id (FK - animals.id, UNIQUE)
- apartment_friendly
- needs_garden
- child_friendly
- pet_friendly
- required_daily_minutes
- requires_experience

Uyumluluk hesaplamasında compatibility_profiles
ve animal_needs tabloları birlikte kullanılacaktır.

### 2.14. tasks

Barınak yöneticileri tarafından oluşturulan
gönüllü bakım görevlerini tutar.

- id (PK)
- shelter_id (FK - shelters.id)
- animal_id (FK - animals.id, isteğe bağlı)
- created_by (FK - profiles.id)
- assigned_to (FK - profiles.id, isteğe bağlı)
- title
- description
- task_date
- status
- completed_at

Görev durumları:

- available
- assigned
- completed

Bir görev aynı anda yalnızca bir gönüllü
tarafından üstlenilebilir.

### 2.15. health_records

Hayvanlara ait muayene ve tedavi bilgilerini tutar.

- id (PK)
- animal_id (FK - animals.id)
- veterinarian_id (FK - profiles.id)
- diagnosis
- treatment
- notes
- examination_date

### 2.16. vaccines

Uygulanabilecek aşı çeşitlerini tutar.

- id (PK)
- name
- description

### 2.17. vaccination_records

Hayvanlara uygulanan aşıların geçmişini tutar.

- id (PK)
- animal_id (FK - animals.id)
- vaccine_id (FK - vaccines.id)
- veterinarian_id (FK - profiles.id)
- vaccination_date
- next_vaccination_date
- notes

### 2.18. notifications

Kullanıcılara gönderilen uygulama içi
bildirimleri tutar.

- id (PK)
- user_id (FK - profiles.id)
- title
- message
- is_read
- created_at

## 3. Temel Tablo İlişkileri

- Bir rol birden fazla kullanıcıya atanabilir.
- Bir barınakta birden fazla hayvan bulunabilir.
- Bir kullanıcı birden fazla barınağa üye olabilir.
- Bir hayvan türüne ait birden fazla ırk bulunabilir.
- Bir hayvanın birden fazla fotoğrafı olabilir.
- Bir kullanıcı birden fazla hayvanı favorilerine ekleyebilir.
- Bir hayvan için birden fazla başvuru oluşturulabilir.
- Bir başvuru en fazla bir sahiplendirme ile sonuçlanabilir.
- Bir kullanıcının en fazla bir uyumluluk profili olabilir.
- Bir hayvanın en fazla bir bakım ihtiyaç kaydı olabilir.
- Bir hayvanın birden fazla sağlık ve aşı kaydı olabilir.
- Bir kullanıcıya birden fazla bildirim gönderilebilir.

## 4. Veri Bütünlüğü

Veritabanı seviyesinde Primary Key, Foreign Key,
Unique, Not Null ve Check kısıtları kullanılacaktır.

Hayvan sayısı, yaş, kapasite ve bakım süresi gibi
sayısal değerlerin geçerliliği kontrol edilecektir.
Hayvanın yaşı doğum tarihinden hesaplanacaktır.

Sahiplendirme onaylandığında başvuru durumu,
hayvan durumu ve sahiplendirme kaydı tek bir
veritabanı işlemi içerisinde güncellenecektir.

Aynı hayvana ait diğer bekleyen başvurular
reddedilecektir.

## 5. Veri Güvenliği

Uygulama tablolarında Row Level Security (RLS)
politikaları uygulanacaktır.

Kullanıcılar yalnızca kendi favorilerine,
başvurularına ve bildirimlerine erişebilecektir.
Barınak yöneticileri kendi barınaklarına yapılan
başvuruları inceleyebilecektir.

Veterinerler yalnızca görevli oldukları barınakların
sağlık kayıtlarını yönetebilecektir.

Gönüllüler üyesi oldukları barınakların uygun
görevlerini üstlenebilecektir.

Rol ve barınak üyeliği değişiklikleri yalnızca
yetkili işlemler üzerinden gerçekleştirilecektir.