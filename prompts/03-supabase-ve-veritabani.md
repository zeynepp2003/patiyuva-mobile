# 03 – Supabase ve Veritabanı Kurulumu

## Amaç

PatiYuva uygulamasının merkezi veritabanını oluşturmak,
tablolar arasındaki ilişkileri tanımlamak ve Flutter
uygulamasının Supabase ile bağlantısını sağlamak.

## Bağlam

- prompts/README.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/07-kimlik-dogrulama-ve-yetkilendirme.md
- docs/modules/
- prompts/02-veri-modelleri.md
- lib/models/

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
```

### P-3.2 – Veritabanı tablolarının oluşturulması

```text
docs/04-veritabani-tasarimi.md dosyasını ve
lib/models/ klasöründeki Dart modellerini referans
alarak PostgreSQL veritabanı şemasını oluştur.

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

Başlangıç verisi olarak dört kullanıcı rolünü ve
temel hayvan türlerini ekle.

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
- Durum alanları yalnızca dokümanlarda belirtilen
  değerleri kabul etsin.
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

SQL komutlarını supabase/sql/02_business_rules.sql
dosyasında oluştur.
```

### P-3.4 – Row Level Security politikaları

```text
docs/07-kimlik-dogrulama-ve-yetkilendirme.md
dosyasındaki kuralları referans alarak Supabase
RLS politikalarını oluştur.

Dört kullanıcı rolünü dikkate al.

- user
- volunteer
- veterinarian
- shelter_manager

Her tablo için gerekli SELECT, INSERT, UPDATE
ve DELETE izinlerini ayrı değerlendir.

- Kimlik doğrulaması yapılmamış kullanıcıların
  uygulama tablolarına erişimini engelle.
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
- Kullanıcı doğrudan bildirim oluşturamasın,
  bildirim içeriğini değiştiremesin ve silemesin.
- Bildirimler ilgili iş kuralları kapsamında
  sistem tarafından oluşturulsun.
Yetki kontrollerinde auth.uid() kullan.
Tekrarlanan yetki kontrolleri için private şemasında
is_shelter_member ve has_shelter_role isimli
yardımcı fonksiyonlar oluştur.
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