# 03 – Supabase ve Veritabanı Kurulumu

## Amaç

PatiYuva uygulamasının merkezi veritabanını oluşturmak,
tablolar arasındaki ilişkileri tanımlamak ve Flutter
uygulamasının Supabase ile bağlantısını sağlamak.

## Bağlam

- prompts/README.md
- prompts/01-mimari-ve-kurulum.md
- prompts/02-veri-modelleri.md

Bu aşamada önceki promptlar kapsamında oluşturulan
Flutter projesi ve Dart veri modelleri kullanılacaktır.

Veritabanı şeması, 02-veri-modelleri.md dosyasında
tanımlanan 18 model ve 106 veri alanıyla uyumlu
olmalıdır.

Tablo isimleri, sütun isimleri, veri tipleri,
nullable özellikleri ve ilişkiler bu promptta
belirtilen kurallara göre oluşturulmalıdır.

Harici proje dokümanlarına veya mevcut bir
veritabanına ihtiyaç duyulmamalıdır.

## İlgili Gereksinimler

FR-01–FR-50 kapsamında ihtiyaç duyulan veri erişimi,
veri bütünlüğü ve yetkilendirme altyapısı.

## Promptlar

### P-3.1 – Supabase projesinin oluşturulması

```text
PatiYuva Flutter uygulaması için Supabase üzerinde
bir backend projesi oluşturma adımlarını açıkla.

- Proje adı patiyuva olsun.
- PostgreSQL veritabanı kullan.
- Türkiye'ye yakın uygun bir Avrupa bölgesi seç.
- Geliştirme ortamı için gerekli yapılandırmaları açıkla.
- Project URL ve publishable key bilgilerinin
  nereden alınacağını belirt.
- Gizli anahtarların ve veritabanı şifresinin
  kaynak koduna eklenmesini engelle.
- Kurulum aşamalarını sırasıyla açıkla.
- Yeniden üretilebilirlik testi sırasında gerçek
  bir Supabase projesi oluşturma.
- Gerçek veritabanına bağlanma.
- SQL komutlarını yalnızca proje içerisindeki
  ilgili dosyalarda oluştur.
- Gerçek API anahtarları veya şifreler kullanma.
- Manuel olarak gerçekleştirilmesi gereken
  işlemleri ayrıca açıkla.
```

### P-3.2 – Veritabanı tablolarının oluşturulması

```text
prompts/02-veri-modelleri.md dosyasında tanımlanan
18 veri modelini ve bu modeller kapsamında oluşturulan
lib/models/ klasöründeki Dart sınıflarını referans
alarak PostgreSQL veritabanı şemasını oluştur.

Her Dart modeli ilgili veritabanı tablosuyla
birebir alan eşleşmesine sahip olmalıdır.

Dart alan isimlerini PostgreSQL tarafında
snake_case formatına dönüştür.

Alan isimlerini değiştirme, yeni sütun ekleme
ve belirtilen sütunları kaldırma.

Toplam 18 tablo ve 106 sütun oluştur.

Aşağıdaki 18 tabloyu public şeması altında oluştur.

1. roles
2. profiles
3. shelters
4. shelter_members
5. animal_types
6. breeds
7. animals
8. animal_photos
9. favorites
10. adoption_applications
11. adoptions
12. compatibility_profiles
13. animal_needs
14. tasks
15. health_records
16. vaccines
17. vaccination_records
18. notifications

Teknik kurallar:

- Tablo ve sütun isimlerinde snake_case kullan.
- roles, animal_types, breeds ve vaccines tablolarının
  birincil anahtarlarında integer identity kullan.
- Diğer tabloların birincil anahtarlarında UUID kullan.
- profiles.id alanını auth.users.id ile ilişkilendir.
- profiles dışındaki UUID birincil anahtarlarına
  gen_random_uuid() varsayılan değeri tanımla.
- Foreign Key ilişkilerini eksiksiz oluştur.
- Dart modellerindeki nullable alanlarla uyumlu
  sütunlar oluştur.
- Tarih alanlarında DATE kullan.
- Tarih ve saat alanlarında TIMESTAMPTZ kullan.
- created_at alanlarında varsayılan değer olarak
  now() kullan.
- Gerekli UNIQUE, NOT NULL ve CHECK kısıtlarını ekle.
- Sık sorgulanan yabancı anahtarlar için indeks oluştur.
- Tüm tablolarda RLS özelliğini etkinleştir.
- Mevcut verileri silen komutlar kullanma.
Veri tipi eşleştirmeleri:

- UUID kimlikler → UUID
- Integer kimlikler → INTEGER
- Dart String metin alanları → TEXT
- Dart int alanları → INTEGER
- Dart bool alanları → BOOLEAN
- Yalnızca tarih içeren DateTime alanları → DATE
- Tarih ve saat içeren DateTime alanları → TIMESTAMPTZ

02-veri-modelleri.md dosyasında soru işaretiyle
belirtilen nullable alanların NULL değer almasına
izin ver.

Diğer alanlara NOT NULL kısıtı uygula.

Tablo ilişkileri:

1. roles
- id INTEGER identity primary key
- name UNIQUE

2. profiles
- id → auth.users.id
- role_id → roles.id

3. shelters
- id UUID primary key
- capacity sıfırdan büyük olmalı.

4. shelter_members
- shelter_id → shelters.id
- user_id → profiles.id
- (shelter_id, user_id) UNIQUE

5. animal_types
- id INTEGER identity primary key
- name UNIQUE

6. breeds
- animal_type_id → animal_types.id
- (animal_type_id, name) UNIQUE
- (id, animal_type_id) UNIQUE

7. animals
- shelter_id → shelters.id
- animal_type_id → animal_types.id
- (breed_id, animal_type_id) →
  breeds(id, animal_type_id)
- (id, shelter_id) UNIQUE

8. animal_photos
- animal_id → animals.id
- photo_path UNIQUE
- is_primary varsayılan değeri false

9. favorites
- user_id → profiles.id
- animal_id → animals.id
- (user_id, animal_id) UNIQUE

10. adoption_applications
- user_id → profiles.id
- animal_id → animals.id
- reviewed_by → profiles.id
- (id, animal_id) UNIQUE

11. adoptions
- application_id UNIQUE
- animal_id UNIQUE
- animal_id → animals.id
- (application_id, animal_id) →
  adoption_applications(id, animal_id)
- adoption_date varsayılan değeri CURRENT_DATE

12. compatibility_profiles
- user_id → profiles.id
- user_id UNIQUE
- updated_at varsayılan değeri now()

13. animal_needs
- animal_id → animals.id
- animal_id UNIQUE

14. tasks
- shelter_id → shelters.id
- created_by → profiles.id
- assigned_to → profiles.id
- (animal_id, shelter_id) →
  animals(id, shelter_id)

15. health_records
- animal_id → animals.id
- veterinarian_id → profiles.id

16. vaccines
- id INTEGER identity primary key
- name UNIQUE

17. vaccination_records
- animal_id → animals.id
- vaccine_id → vaccines.id
- veterinarian_id → profiles.id

18. notifications
- user_id → profiles.id
- is_read varsayılan değeri false

Ek kurallar:

- joined_at alanının varsayılan değeri now() olsun.
- animal_photos.photo_path alanında dosya yolu sakla.
- Hayvan bakım ihtiyaçlarını animal_needs
  tablosunda sakla.
- Kullanıcının yaşam koşullarını
  compatibility_profiles tablosunda sakla.
- Görev tarihini task_date alanında sakla.
- Bildirim içeriğini message alanında sakla.
- Hayvanın yaşını ayrı bir sütunda saklama.
- Uyumluluk puanı için ek sütun oluşturma.

Silme kuralları:

- Hayvan silindiğinde ilişkili fotoğraf,
  favori ve bakım ihtiyacı kayıtlarında
  ON DELETE CASCADE kullan.
- Profil silindiğinde ilişkili favori,
  uyumluluk profili ve bildirim kayıtlarında
  ON DELETE CASCADE kullan.
- Diğer ilişkilerde geçmiş kayıtların
  silinmesini engelleyecek şekilde varsayılan
  NO ACTION davranışını koru.

Başlangıç verisi olarak aşağıdaki kullanıcı
rollerini belirtilen sırayla ekle.

- user → Standart kullanıcı
- volunteer → Gönüllü
- veterinarian → Veteriner
- shelter_manager → Barınak yöneticisi

Aşağıdaki hayvan türlerini belirtilen sırayla ekle.

- Kedi
- Köpek
- Kuş
- Tavşan
- Diğer

Bunların dışında örnek kullanıcı, barınak veya
hayvan kaydı oluşturma.

SQL komutlarını supabase/sql/01_schema.sql
dosyasında oluştur.
```

### P-3.3 – Veri bütünlüğü ve iş kuralları

```text
PatiYuva veritabanı için gerekli veri bütünlüğü
kurallarını PostgreSQL kullanarak uygula.

- Aynı kullanıcı aynı hayvanı iki kez favorilerine
  ekleyemesin.
- Aynı kullanıcı aynı hayvan için birden fazla
  bekleyen başvuru oluşturamasın.
- Bir hayvan yalnızca bir kez sahiplendirilebilsin.
- Bir hayvana en fazla bir ana fotoğraf atanabilsin.
- Aynı kullanıcı aynı barınağa iki kez eklenemesin.
- Barınak kapasitesi sıfırdan büyük olsun.
- Barınak kapasitesinin aşılması engellensin.
- Sahiplendirilmiş hayvanlar kapasiteye dahil edilmesin.
- Günlük bakım süresi 0 ile 1440 dakika arasında olsun.
- Hayvanın doğum tarihi gelecekte olamasın.
- Sonraki aşı tarihi uygulama tarihinden önce olamasın.
- Hayvan türü ile seçilen ırk uyumlu olsun.
- Görevde belirtilen hayvan ilgili barınağa ait olsun.
- animals.status yalnızca available,
  under_treatment ve adopted değerlerini kabul etsin.
  Varsayılan değer available olsun.

- adoption_applications.status yalnızca pending,
  approved ve rejected değerlerini kabul etsin.
  Varsayılan değer pending olsun.

- tasks.status yalnızca available, assigned
  ve completed değerlerini kabul etsin.
  Varsayılan değer available olsun.

- compatibility_profiles.housing_type yalnızca
  apartment ve house değerlerini kabul etsin.

- application_note boş veya yalnızca boşluklardan
  oluşan bir metin olamasın.

- examination_date gelecekte olamasın.

- vaccination_date gelecekte olamasın.

- Görev available durumundaysa assigned_to
  ve completed_at NULL olsun.

- Görev assigned durumundaysa assigned_to dolu,
  completed_at NULL olsun.

- Görev completed durumundaysa assigned_to
  ve completed_at dolu olsun.

- Aynı kullanıcı ve hayvan için tek bir pending
  başvuruyu koşullu benzersiz indeksle sağla.

- Her hayvan için tek bir ana fotoğrafı
  koşullu benzersiz indeksle sağla.
- Silme işlemlerinde geçmiş sağlık ve sahiplendirme
  kayıtları korunsun.
- Yalnızca available durumundaki hayvanlara
  sahiplendirme başvurusu yapılabilsin.
- Yeni başvurular pending durumunda oluşturulsun.

Barınak kapasitesi kontrolü, başvuru oluşturma,
başvuru onaylama ve görev üstlenme işlemlerinde
eş zamanlı isteklerin veri tutarsızlığı oluşturmasını
engelle.

Başvuru onaylama işlemini tek bir transaction içinde
gerçekleştirecek PostgreSQL fonksiyonu oluştur.

Başvuru onaylandığında hayvanın durumunu güncelle,
sahiplendirme kaydını oluştur, diğer bekleyen
başvuruları reddet ve ilgili bildirimleri oluştur.

Barınak yöneticisinin bekleyen bir başvuruyu
reddedebilmesini sağla. Başvuru reddedildiğinde
hayvanın durumunu değiştirmeden ilgili kullanıcıya
bildirim oluştur.
Gönüllülerin yalnızca üyesi oldukları barınağın
uygun görevlerini üstlenebilmesini sağla.

Bir görev aynı anda yalnızca bir gönüllü tarafından
üstlenilebilsin.

Gönüllü yalnızca kendi üstlendiği görevi tamamlayabilsin.
Görev tamamlandığında durumunu completed olarak
güncelle ve tamamlanma zamanını completed_at
alanına kaydet.

Yeni kullanıcı kaydı oluşturulduğunda profiles
tablosuna varsayılan user rolü ile güvenli şekilde
profil eklenmesini sağla.

Kullanıcı tarafından gönderilen rol bilgisine güvenme.
PostgreSQL fonksiyonlarını aşağıdaki isimlerle
ve sorumluluklarla oluştur.

1. handle_new_user()

- Yeni Auth kullanıcısı oluşturulduğunda çalışsın.
- Kullanıcının profil kaydını oluştursun.
- Varsayılan user rolünü roles tablosundan bulsun.
- full_name, phone ve city alanlarını kullanıcı
  kayıt bilgilerinden alsın.
- Kullanıcının gönderdiği rol bilgisini kullanmasın.

2. check_shelter_capacity()

- Hayvan eklenirken kapasiteyi kontrol etsin.
- Hayvanın barınağı veya durumu değiştiğinde
  kapasiteyi kontrol etsin.
- Barınak kapasitesi güncellendiğinde mevcut
  hayvan sayısını kontrol etsin.
- available ve under_treatment durumundaki
  hayvanları kapasiteye dahil etsin.
- adopted durumundaki hayvanları dahil etmesin.
- Eş zamanlı işlemlerde barınak satırını kilitlesin.

3. check_adoption_application()

- Yeni başvuru oluşturulmadan önce çalışsın.
- Hayvanın available durumunda olduğunu doğrulasın.
- Başvurunun pending durumunda olmasını sağlasın.
- reviewed_at ve reviewed_by alanları NULL olsun.
- İlgili hayvan kaydını FOR UPDATE ile kilitlesin.

4. approve_adoption(p_application_id UUID)

- Giriş yapan kullanıcıyı auth.uid() ile belirlesin.
- Kullanıcının ilgili barınağın yöneticisi olduğunu
  doğrulasın.
- Kendi başvurusunu onaylamasını engellesin.
- Hayvan ve başvuru kayıtlarını kilitlesin.
- Yalnızca pending başvuruları onaylasın.
- Hayvanın available durumunda olduğunu doğrulasın.
- Başvuruyu approved durumuna getirsin.
- reviewed_at ve reviewed_by alanlarını güncellesin.
- Hayvanın durumunu adopted olarak değiştirsin.
- adoptions tablosuna kayıt eklesin.
- Diğer bekleyen başvuruları reddetsin.
- İlgili kullanıcılara bildirim oluştursun.
- Bütün işlemleri tek transaction içinde tamamlasın.

5. reject_adoption(p_application_id UUID)

- İlgili barınağın yöneticisini doğrulasın.
- Yalnızca bekleyen başvuruyu reddetsin.
- Başvuruyu rejected durumuna getirsin.
- reviewed_at ve reviewed_by alanlarını güncellesin.
- Hayvanın durumunu değiştirmesin.
- Başvuru sahibine bildirim oluştursun.

6. claim_task(p_task_id UUID)

- Giriş yapan kullanıcının gönüllü olduğunu doğrulasın.
- İlgili barınağa üyeliğini kontrol etsin.
- Yalnızca available durumundaki görevleri
  üstlenmesine izin versin.
- Eş zamanlı görev üstlenme işlemlerini engellesin.
- assigned_to alanına kullanıcının kimliğini yazsın.
- Görev durumunu assigned olarak güncellesin.

7. complete_task(p_task_id UUID)

- Kullanıcının ilgili barınağın gönüllüsü olduğunu
  doğrulasın.
- Yalnızca kendi üstlendiği görevi tamamlayabilsin.
- Görevin assigned durumunda olduğunu doğrulasın.
- Görev durumunu completed olarak güncellesin.
- completed_at alanına now() değerini yazsın.

Fonksiyon kuralları:

- PostgreSQL PL/pgSQL kullan.
- Kritik işlemlerde eş zamanlı istekleri kontrol et.
- Gereken fonksiyonlarda SECURITY DEFINER kullan.
- SECURITY DEFINER fonksiyonlarında search_path
  değerini boş olarak ayarla.
- Tablo isimlerini şema adıyla birlikte kullan.
- Yetkisiz fonksiyon çalıştırmalarını engelle.
- Hata mesajlarını Türkçe yaz.
- Gerekli trigger yapılarını oluştur.

SQL komutlarını supabase/sql/02_business_rules.sql
dosyasında oluştur.
```

### P-3.4 – Row Level Security politikaları

```text
Bu promptta belirtilen kullanıcı rolleri, erişim
kuralları ve P-3.2 kapsamında oluşturulan 18 tablo
için Supabase Row Level Security politikalarını oluştur.

P-3.3 kapsamında oluşturulan PostgreSQL
fonksiyonlarıyla uyumlu çalışmasını sağla.

Dört kullanıcı rolünü dikkate al.

- user
- volunteer
- veterinarian
- shelter_manager

Her tablo için gerekli SELECT, INSERT, UPDATE
ve DELETE izinlerini ayrı değerlendir.

- Kimlik doğrulaması yapılmamış kullanıcıların
  uygulama tablolarına erişimini engelle.
  - Kullanıcı yalnızca kendi profilini görüntüleyebilsin.
- profiles tablosunun SELECT politikasında
  id = auth.uid() koşulu kullanılsın.
- Kullanıcıların diğer kullanıcıların profil,
  telefon ve şehir bilgilerine doğrudan erişimi
  engellensin.
- Kullanıcı yalnızca kendi profilini güncelleyebilsin.
- Kullanıcı kendi rolünü değiştiremesin.
- Kullanıcı yalnızca kendi favorilerini yönetebilsin.
- Kullanıcı yalnızca kendi uyumluluk profilini
  oluşturabilsin, görüntüleyebilsin, güncelleyebilsin
  ve silebilsin.
- Kullanıcı görüntüleyebildiği hayvanların bakım
  ihtiyaçlarını inceleyebilsin.
- Barınak yöneticisi yalnızca kendi barınağındaki
  hayvanların ihtiyaç bilgilerini yönetebilsin.
- Uyumluluk profili güncellendiğinde updated_at
  alanı otomatik güncellensin.
- Kullanıcı yalnızca kendi başvurularını görebilsin.
- Yönetici kendi barınağına ait başvuruları
  görüntüleyebilsin ve değerlendirebilsin.
- Kullanıcı kendi başvurusunu onaylayamasın.
- Kullanıcı yalnızca kendi adına başvuru oluşturabilsin.
- Başvurular doğrudan güncellenemesin veya silinemesin.
- Başvuru değerlendirme işlemleri yalnızca ilgili
  PostgreSQL fonksiyonları üzerinden gerçekleştirilsin.
- Kullanıcı kendi sahiplendirme kayıtlarını görebilsin.
- Yönetici kendi barınağındaki sahiplendirme
  kayıtlarını görüntüleyebilsin.
- Gönüllü yalnızca üyesi olduğu barınağın uygun
  görevlerini üstlenebilsin.
- Gönüllü üyesi olduğu barınaktaki müsait görevleri
  ve kendi üstlendiği görevleri görüntüleyebilsin.
- Barınak yöneticisi kendi barınağındaki görevleri
  oluşturabilsin ve görüntüleyebilsin.
- Yönetici yalnızca henüz üstlenilmemiş görevleri
  düzenleyebilsin ve silebilsin.
- Görev üstlenme ve tamamlama işlemleri yalnızca
  ilgili PostgreSQL fonksiyonlarıyla gerçekleştirilsin.
- Veteriner yalnızca görevli olduğu barınağın
  sağlık ve aşı kayıtlarını yönetebilsin.
- Veteriner görevli olduğu barınaktaki hayvanların
  sağlık ve aşı kayıtlarını görüntüleyebilsin.
- Veteriner yalnızca kendi adına kayıt oluşturabilsin
  ve kendi oluşturduğu kayıtları güncelleyebilsin.
- Sağlık ve aşı geçmişinin korunması için kayıtların
  doğrudan silinmesini engelle.
- Giriş yapan kullanıcılar aşı türlerini
  görüntüleyebilsin.
- Sağlık ve aşı kayıtlarındaki hayvan ve veteriner
  kimlikleri sonradan değiştirilemesin.
- Yönetici yalnızca sorumlu olduğu barınağın
  verilerini yönetebilsin.
- Giriş yapan kullanıcılar barınakları görüntüleyebilsin.
- Kullanıcı kendi barınak üyeliklerini görebilsin.
- Yönetici kendi barınağının üyelerini görüntüleyebilsin.
- Kullanıcı kendisini doğrudan bir barınağa üye yapamasın.
- Giriş yapan kullanıcılar hayvan türlerini ve
  ırklarını görüntüleyebilsin.
- Kullanıcılar sahiplenilebilir hayvanları görebilsin.
- Barınak üyeleri kendi barınaklarındaki tüm
  hayvanları görüntüleyebilsin.
- Yalnızca barınak yöneticisi kendi barınağına
  hayvan ekleyebilsin ve bilgilerini güncelleyebilsin.
- Sahiplendirme durumu doğrudan değiştirilemesin.
- Kullanıcılar yalnızca görüntüleme yetkisine sahip
  oldukları hayvanların fotoğraflarını görebilsin.
- Barınak yöneticisi yalnızca kendi barınağındaki
  hayvanların fotoğraf kayıtlarını ekleyebilsin,
  güncelleyebilsin ve silebilsin.
- Kullanıcı yalnızca görüntüleyebildiği hayvanları
  favorilerine ekleyebilsin.
- Kullanıcı yalnızca kendi bildirimlerini okuyabilsin
  ve okundu olarak işaretleyebilsin.
- Bildirim güncelleme işleminde yalnızca is_read
  sütununun true olarak değiştirilmesine izin verilsin.
- Okunmuş bildirim tekrar okunmadı yapılamasın.
- UPDATE politikasının WITH CHECK koşulunda
  user_id = auth.uid() ve is_read = true
  kontrolleri birlikte uygulansın.
- Kullanıcı doğrudan bildirim oluşturamasın,
  bildirim içeriğini değiştiremesin ve silemesin.
- Bildirimler ilgili iş kuralları kapsamında
  sistem tarafından oluşturulsun.
Yetki kontrollerinde auth.uid() kullan.
Tekrarlanan yetki kontrolleri için private şemasında
is_shelter_member ve has_shelter_role isimli
yardımcı fonksiyonlar oluştur.
Private şemasında aşağıdaki yardımcı fonksiyonları
tanımla.

- is_shelter_member
- has_shelter_role
- is_animal_vet
- update_profile_time

Sütun bazlı güncelleme izinlerini aşağıdaki
kurallara göre sınırlandır.

- profiles:
  full_name, phone, city, avatar_url

- shelters:
  name, city, address, phone, capacity

- animals:
  animal_type_id, breed_id, name, birth_date,
  gender, description

- animal_photos:
  photo_path, is_primary

- compatibility_profiles:
  housing_type, has_garden, has_children,
  has_other_pets, daily_available_minutes,
  has_experience

- animal_needs:
  apartment_friendly, needs_garden, child_friendly,
  pet_friendly, required_daily_minutes,
  requires_experience

- tasks:
  animal_id, title, description, task_date

- health_records:
  diagnosis, treatment, notes, examination_date

- vaccination_records:
  vaccine_id, vaccination_date,
  next_vaccination_date, notes

- notifications:
  is_read

Bu sütun izinlerini ilgili rol ve kayıt sahipliği
kontrolleriyle birlikte uygula.

Diğer sütunların doğrudan güncellenmesine izin verme.

Anonim kullanıcıların uygulama tablolarına erişimini
engelle.

Tablo ve sütun izinlerini GRANT ve REVOKE
komutlarıyla açıkça tanımla.

Her tablo için ihtiyaç duyulan işlemlere uygun
RLS politikalarıyla birlikte gerekli sütun ve
fonksiyon izinlerini tanımla.

Rol değiştirme, başvuru onaylama ve görev üstlenme
gibi kritik işlemlerin doğrudan tablo güncellemeleriyle
atlatılmasını engelle.

Her rol için izin verilen ve reddedilen işlemleri
doğrulayacak test senaryoları hazırla.

SQL komutlarını supabase/sql/03_rls_policies.sql
dosyasında oluştur.
```

### P-3.5 – Flutter ve Supabase bağlantısı

```text
Mevcut PatiYuva Flutter projesine supabase_flutter
paketini ekle.

lib/config/supabase_config.dart dosyasında
SupabaseConfig sınıfını oluştur.

- Project URL ve publishable key değerlerini
  String.fromEnvironment ile al.
- Ortam değişkenleri için SUPABASE_URL ve
  SUPABASE_PUBLISHABLE_KEY isimlerini kullan.
- Gizli anahtarları ve veritabanı şifresini
  mobil uygulamaya ekleme.
- Backend bağlantısını main.dart içerisinde
  runApp çağrısından önce başlat.
- WidgetsFlutterBinding.ensureInitialized() kullan.
- Supabase.initialize işlemini await ile gerçekleştir.
- Eksik yapılandırma durumunda açıklayıcı hata üret.
- Mevcut StartScreen ekranını koru.
- Repository katmanı dışında doğrudan veritabanı
  sorgusu çalıştırma.
- Mevcut model ve widget testlerini bozma.
- Bağlantının doğrulanması için gerekli adımları açıkla.
- flutter analyze ve flutter test komutlarını çalıştır.
- İlgili dosyalara prompt numarasını ekle.
- SupabaseConfig sınıfında url ve publishableKey
  isimli static const String alanları kullan.
- SupabaseConfig sınıfında validate() isimli
  static metot oluştur.
- Eksik yapılandırmada StateError üret.
- main() metodunu Future<void> ve async
  olarak tanımla.
- Uygulama başlangıcında aşağıdaki sırayı uygula.

1. WidgetsFlutterBinding.ensureInitialized()
2. SupabaseConfig.validate()
3. await Supabase.initialize()
4. runApp(const PatiYuvaApp())

- Supabase.initialize içerisinde url ve
  publishableKey parametrelerini kullan.
- PatiYuvaApp sınıfını koru.
- StartScreen ekranının görünümünü değiştirme.
- Mevcut 26 model testi ve bir widget testini koru.
- Kodları dart format ile biçimlendir.
Android uygulamasının geliştirme ve yayın
sürümlerinde Supabase servislerine erişebilmesi
için android/app/src/main/AndroidManifest.xml
dosyasına android.permission.INTERNET iznini ekle.
```

## Kabul Kriterleri

- AC-3.1 Supabase projesi oluşturulmalıdır.
- AC-3.2 Veritabanında 18 uygulama tablosu bulunmalıdır.
- AC-3.3 Tablolar Dart modelleriyle uyumlu olmalıdır.
- AC-3.4 Foreign Key ilişkileri doğru kurulmalıdır.
- AC-3.5 Veri bütünlüğü kuralları uygulanmalıdır.
- AC-3.6 Tüm uygulama tablolarında RLS etkin olmalıdır.
- AC-3.7 Yetkisiz işlemler engellenmelidir.
- AC-3.8 Flutter uygulaması Supabase ile
  bağlantı kurabilmelidir.
- AC-3.9 Gizli bilgiler GitHub'a gönderilmemelidir.
- AC-3.10 Mevcut otomatik testler başarılı olmalıdır.
- AC-3.11 Veritabanında toplam 106 uygulama sütunu
  bulunmalıdır.
- AC-3.12 Model alanları ve veritabanı sütunları
  isim, veri tipi ve nullable özellikleri bakımından
  uyumlu olmalıdır.
- AC-3.13 Belirtilen yedi iş kuralı fonksiyonu
  oluşturulmalıdır.
- AC-3.14 Eş zamanlı işlemler veri bütünlüğünü
  bozmamalıdır.
- AC-3.15 Kritik işlemler doğrudan tablo
  güncellemeleriyle gerçekleştirilememelidir.

## Kapsam Dışı

- Giriş ve kayıt ekranlarının tasarlanması
- Hayvan listeleme ekranlarının oluşturulması
- Kullanıcı arayüzü tasarımı
- Modüllere ait ekranların geliştirilmesi

## Beklenen Çıktılar

- supabase/sql/01_schema.sql
- supabase/sql/02_business_rules.sql
- supabase/sql/03_rls_policies.sql
- lib/config/supabase_config.dart
- lib/main.dart
- pubspec.yaml

## İlgili Testler

TC-16, TC-17, TC-18, TC-19, TC-25, TC-29,
TC-30, TC-31, TC-32, TC-33, TC-34 ve TC-37