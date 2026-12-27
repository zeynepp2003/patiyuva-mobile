# 06 – Hayvan Yönetimi

## Amaç

Sahiplendirilmeye uygun hayvanların listelenmesini,
aranmasını, filtrelenmesini ve detaylarının
görüntülenmesini sağlamak.

Barınak yöneticilerinin kendi barınaklarındaki
hayvan kayıtlarını ve fotoğraflarını yönetebilmesini
sağlamak.

## Bağlam

- prompts/README.md
- prompts/01-mimari-ve-kurulum.md
- prompts/02-veri-modelleri.md
- prompts/03-supabase-ve-veritabani.md
- prompts/04-tema-ve-tasarim.md
- prompts/05-kimlik-dogrulama-ve-profil.md

Önceki aşamalarda oluşturulan veri modelleri,
Supabase bağlantısı, kimlik doğrulama sistemi,
tema ve ortak bileşenler kullanılacaktır.

## İlgili Dokümanlar

- docs/02-fonksiyonel-gereksinimler.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/05-ekranlar-ve-kullanici-akislari.md
- docs/06-arayuz-tasarimi.md
- docs/07-kimlik-dogrulama-ve-yetkilendirme.md
- docs/08-test-plani.md
- docs/modules/02-hayvan-yonetimi.md

## İlgili Gereksinimler

- FR-07
- FR-08
- FR-09
- FR-10
- FR-11
- FR-12

## İlgili Ekranlar

- S-03 – Ana Sayfa
- S-04 – Hayvan Keşfet
- S-05 – Hayvan Detay
- S-18 – Hayvan Yönetimi

## İlgili Test Senaryoları

- TC-07
- TC-08
- TC-09
- TC-10
- TC-11
- TC-32

## Genel Geliştirme Kuralları

Aşağıdaki kurallar bütün P-6 promptları için geçerlidir.

- Mevcut proje mimarisini koru.
- Önceki aşamalarda oluşturulan dosyaları incele.
- Repository Pattern ve ChangeNotifier kullan.
- Supabase sorgularını repository katmanında gerçekleştir.
- Mevcut modelleri yeniden oluşturma.
- Veritabanı sütunlarını SQL dosyalarından doğrula.
- RLS politikalarını koru.
- Yetkilendirmeyi sunucu tarafında uygula.
- Gerçek uygulamada sabit örnek veri kullanma.
- Gizli bağlantı bilgilerini kaynak koduna ekleme.
- Kullanıcıya gösterilen metinleri Türkçe hazırla.
- Mevcut kimlik doğrulama ve profil işlemlerini koru.
- Gereksiz paket ve bağımlılık ekleme.
- Yüklenme, hata ve boş veri durumlarını yönet.
- Asenkron işlemlerde yaşam döngüsü kontrollerini yap.
- Oluşturulan dosyalara ilgili prompt numarasını ekle.
- Güncellenen dosyalarda önceki prompt numaralarını koru.

## Ortak Tasarım Kuralları

Material 3, AppTheme ve AppColors sınıflarını kullan.

- Ana arka plan AppColors.background
- Ana renk AppColors.primary
- Açık yeşil AppColors.lightSage
- Pudra pembesi AppColors.lightPink
- Beyaz yüzey AppColors.surface
- Başlıklar AppColors.textPrimary
- Açıklamalar AppColors.textSecondary
- Favori rengi AppColors.favorite
- Kenarlık AppColors.border

Ortak ölçüler

- Ekran yatay boşlukları 20
- Bölümler arası boşluk 24
- Bileşenler arası boşluk 12
- Küçük boşluk 8
- Kart köşe yarıçapı 20
- Form alanı köşe yarıçapı 16
- Form alanı minimum yüksekliği 56
- Buton minimum yüksekliği 52
- Minimum dokunma alanı 48 x 48

Ekranlarda SafeArea kullan.
Metinlerin ve bileşenlerin taşmasını engelle.
320, 360, 390, 430 ve 600 birim ekran genişliklerini
ve büyütülmüş sistem yazı boyutlarını destekle.

## Ortak Test Kuralları

Her prompt tamamlandığında

- İlgili birim ve widget testlerini oluştur.
- Testlerde sahte veri kaynakları kullan.
- Gerçek internet bağlantısına bağımlı test oluşturma.
- Önceki testleri koru.
- Gerektiğinde değişen widget bulucularını güncelle.
- Testlerin işlevsel kapsamını zayıflatma.
- flutter analyze çalıştır.
- flutter test çalıştır.
- Başarılı ve başarısız test sayılarını bildir.
- Oluşturulan ve değiştirilen dosyaları listele.
- Tamamlanmayan işlemleri açıkça belirt.

Git commit ve git push işlemi gerçekleştirme.
## Modül Genelinde Uygulanacak Teknik Kararlar

### Navigasyon

Standart kullanıcı navigasyonu bu geliştirme
aşamasında beş sekmeli olacak şekilde güncellenmiştir.

- Ana Sayfa
- Keşfet
- Favoriler
- Başvurularım
- Profil

Bu düzen standart kullanıcı için önceki arayüz
dokümanındaki dört sekmeli navigasyon düzeninin
yerini alacaktır.

Diğer kullanıcı rollerinin yetkileri korunacaktır.

### Hayvan Durumları

Veritabanında tanımlanan mevcut durum değerleri
korunacaktır.

- available
- under_treatment
- adopted

Yeni hayvan kayıtları available durumunda
oluşturulacaktır.

Hayvan ekleme ve düzenleme formundan doğrudan
durum değişikliği gerçekleştirilmeyecektir.

Tedavi durumları ilgili sağlık işlemlerinde,
sahiplendirme durumları ise sahiplendirme
başvurusunun onaylanması sürecinde yönetilecektir.

### Aşamalar Arası Bağımlılıklar

Promptlar numara sırasına göre uygulanacaktır.

Henüz geliştirilmemiş sınıflar doğrudan
import edilmeyecektir.

Sonraki aşamalara ait işlemler için gerektiğinde
callback parametreleri ve geçici bilgilendirme
görünümleri kullanılacaktır.

İlgili özellik tamamlandığında geçici bağlantılar
gerçek işlemlerle değiştirilecektir.

Her aşama tamamlandığında proje derlenebilir
durumda tutulacaktır.

### Fotoğraf Yönetimi

Fotoğraf yönetimi tamamlanana kadar fotoğraf
alanlarında mevcut varsayılan pati görünümü
kullanılabilecektir.

P-6.10 tamamlandığında ana sayfa, keşfet,
hayvan detay ve yönetim ekranlarının gerçek
Storage fotoğraflarıyla bağlantısı kurulacaktır.

### Veritabanı Güvenliği

Mevcut veritabanı şeması, yabancı anahtarlar,
RLS politikaları ve veri bütünlüğü kuralları
incelenmeden yeni SQL işlemleri oluşturulmayacaktır.

Hayvan ekleme, güncelleme ve silme işlemlerindeki
kritik iş kuralları veritabanı seviyesinde
korunacaktır.

Doğrudan tablo işlemleri üzerinden RPC
fonksiyonlarındaki iş kurallarının atlanmasına
izin verilmeyecektir.

Yeni SQL dosyaları mevcut dosyaların devamı
olarak hazırlanacaktır.

Mevcut tablolar, kayıtlar ve politikalar
gereksiz yere silinmeyecektir.

### Test ve Doğrulama

Uygulama testleri ile gerçek veritabanı
entegrasyon testleri ayrı değerlendirilecektir.

Sahte veri kaynaklarıyla gerçekleştirilen
testler gerçek RLS ve Storage kontrollerinin
yerine geçmeyecektir.

Çalıştırılmayan testler başarılı olarak
raporlanmayacaktır.

Her geliştirme aşamasında önceki özelliklerin
çalışmaya devam ettiği doğrulanacaktır.

## Promptlar

### P-6.1 – Hayvan repository sınıfı ve veri erişimi

```text
lib/repositories/animal_repository.dart dosyasında
AnimalRepository sınıfını oluştur.

SupabaseClient nesnesini constructor üzerinden al.
Mevcut ProfileRepository yaklaşımını incele.

Mevcut modelleri kullan.

- Animal
- AnimalType
- Breed
- AnimalPhoto
- Shelter
- AnimalNeed

İlgili tablolar

- animals
- animal_types
- breeds
- animal_photos
- shelters
- animal_needs

Yardımcı veri sınıfları oluştur.

lib/models/animal_card_data.dart

AnimalCardData alanları

- Animal animal
- String typeName
- String shelterCity
- String? primaryPhotoPath

lib/models/animal_page_result.dart

AnimalPageResult alanları

- List<AnimalCardData> items
- int totalCount
- int page
- int pageSize
- bool hasMore

Bu sınıflar yeni veritabanı tabloları oluşturmasın.

Repository metotları

1. getAnimalTypes

Hayvan türlerini alfabetik sırayla getir.
List<AnimalType> döndür.

2. getBreedsByType

Seçilen türe ait ırkları alfabetik sırayla getir.
List<Breed> döndür.

3. getRecentAnimals

- Yalnızca available durumundaki hayvanları getir.
- En fazla 6 kayıt döndür.
- Tür ve çoklu tür filtrelerini destekle.
- created_at azalan, id artan sıralama kullan.
- List<AnimalCardData> döndür.

4. getAvailableAnimalsPage

AnimalPageResult döndür.

Aşağıdaki parametreleri destekle.

- Arama metni
- Hayvan türü kimlikleri
- Minimum yaş
- Maksimum yaş
- Cinsiyet
- Sayfa numarası
- Sayfa boyutu

Varsayılan sayfa 1, sayfa boyutu 12 olsun.

Yalnızca available durumundaki hayvanları getir.

İsim aramasında büyük ve küçük harf
duyarlılığını kaldır.

Arama metninin çevresindeki boşlukları temizle.

Bütün filtreler birlikte çalışabilsin.

Yaş filtrelerini birth_date alanı üzerinden
tamamlanmış yaşa göre hesapla.

Yaş filtresi aktifken doğum tarihi bilinmeyen
hayvanları sonuçlara dahil etme.

Filtreleme, sıralama ve sayfalama işlemlerini
veritabanı seviyesinde gerçekleştir.

Toplam kayıt sayısını aynı filtreler üzerinden
hesapla.

hasMore değerini toplam kayıt sayısına,
sayfa numarasına ve sayfa boyutuna göre belirle.

5. getAnimalById

UUID üzerinden ilgili hayvanı getir.
Animal? döndür.

6. getAnimalPhotos

Hayvana ait fotoğrafları getir.
Ana fotoğraf ilk sırada bulunsun.
List<AnimalPhoto> döndür.

7. getAnimalNeeds

Hayvanın bakım ihtiyaçlarını getir.
AnimalNeed? döndür.

8. getShelterById

İlgili barınağın bilgilerini getir.
Shelter? döndür.

Kart verilerinin hazırlanması

- Tür adını animal_types tablosundan al.
- Şehir bilgisini shelters tablosundan al.
- Ana fotoğrafı is_primary üzerinden belirle.
- Fotoğrafsız hayvanları listeden çıkarma.
- Ana fotoğraf yoksa primaryPhotoPath null olsun.

İlişkisel veya toplu sorgular kullan.
Her hayvan için ayrı sorgu gönderme.

Kategoriler

- Tümü bütün uygun hayvanları getirir.
- Kedi yalnızca kedileri getirir.
- Köpek yalnızca köpekleri getirir.
- Diğer kedi ve köpek dışındaki türleri getirir.

Tür kimliklerini sabit olarak yazma.

Hata yönetimi

Kayıt bulunamaması, boş sonuç, bağlantı hatası
ve yetkisiz erişim durumlarını ayır.

Gerçek sorgu hatalarını boş listeye dönüştürme.
Hataları provider katmanına ilet.

Testler

test/animal_repository_test.dart dosyasında
aşağıdaki durumları doğrula.

- Model dönüşümleri
- İlişkili kart verilerinin hazırlanması
- Fotoğrafsız hayvanlar
- Tür ve ırk sorguları
- Birleşik filtreler
- Yaş filtrelerinin sınır değerleri
- Sayfalama ve toplam kayıt sayısı
- Eksik kayıtlar
- Sorgu hatalarının iletilmesi

Repository testlerinde http paketini
dev_dependencies içerisine ekle.

MockClient kullanarak sahte HTTP yanıtları oluştur.

http.Response ve http.Response.bytes
oluşturulurken request parametresine gelen
HTTP isteğini aktar.

Başarılı ve başarısız HTTP yanıtlarını
ayrı ayrı doğrula.

Testlerde gerçek Supabase bağlantısı kullanma.

Bu aşamada ekleme, güncelleme ve silme
işlemlerini oluşturma.
```

### P-6.2 – Hayvan yaş hesaplama ve form doğrulama

```text
lib/utils/animal_age_helper.dart dosyasında
AnimalAgeHelper sınıfını oluştur.

Static metotlar ve private constructor kullan.

1. calculateAgeInYears

DateTime? birthDate parametresi al.

Tamamlanmış yılı hesapla.
Doğum günü henüz gelmemişse bir yıl düş.

2. calculateAgeInMonths

Tamamlanmış ay sayısını hesapla.
Ay sonlarını ve artık yılları destekle.

Doğum günü hedef ayda bulunmuyorsa o ayın
son geçerli gününü kullan.

3. formatAge

Aşağıdaki Türkçe gösterimleri destekle.

- 1 aydan küçük
- 1 aylık
- 6 aylık
- 1 yaşında
- 3 yaşında
- Yaşı bilinmiyor

Bir yaşından küçük hayvanları ay,
diğer hayvanları yıl üzerinden göster.

Bütün yaş hesaplamalarında isteğe bağlı
referenceDate parametresini destekle.

Saat bilgilerini dikkate alma.
Toplam gün sayısını 365'e bölme.

Bilinmeyen ve gelecekteki doğum tarihlerinde
sayısal yaş metotları null döndürsün.

Yaş bilgisini veritabanında saklama.

Form doğrulamaları

lib/utils/animal_validators.dart dosyasında
AnimalValidators sınıfını oluştur.

Mevcut Validators yaklaşımını kullan.

Geçerli değerlerde null, geçersiz değerlerde
Türkçe hata mesajı döndür.

validateName

Boş veya yalnızca boşluk içeren isimleri reddet.
Türkçe karakterleri destekle.

validateAnimalType

Geçerli bir hayvan türü seçilmesini zorunlu tut.

validateBreed

Irk isteğe bağlı olsun.
Seçilen ırkın hayvan türüne ait olduğunu doğrula.

validateBirthDate

Doğum tarihi isteğe bağlı olsun.
Gelecekteki tarihleri reddet.
Bugünün tarihini kabul et.

validateGender

Cinsiyet seçimini zorunlu tut.

validateStatus

Aşağıdaki durumları destekle.

- available – Sahiplendirilmeye Uygun
- under_treatment – Tedavi Altında
- adopted – Sahiplendirildi

Yeni kayıtlarda available kullan.

Sahiplendirildi durumuna doğrudan düzenleme
formundan geçilmesine izin verme.

validateShelter

Barınak kimliğini zorunlu tut.

validateAgeRange

- Minimum ve maksimum yaş isteğe bağlı olsun.
- Negatif değerleri reddet.
- Minimum yaş maksimum yaştan büyük olamasın.
- Eşit değerleri ve sıfır yaşını destekle.

Test dosyaları

- test/animal_age_helper_test.dart
- test/animal_validators_test.dart

Sabit referans tarihleriyle doğum günü,
ay sonu, artık yıl, bilinmeyen tarih ve
gelecekteki tarih senaryolarını doğrula.

Her doğrulama metodu için geçerli, geçersiz
ve sınır değerlerini test et.
```

### P-6.3 – Hayvan listeleme ve durum yönetimi

```text
lib/providers/animal_provider.dart dosyasında
ChangeNotifier tabanlı AnimalProvider oluştur.

AnimalRepository nesnesini constructor üzerinden al.

Ana sayfa ve keşfet ekranlarının durumlarını
birbirinden bağımsız yönet.

Durum alanları

- Son eklenen hayvanlar
- Keşfet hayvan listesi
- Hayvan türleri
- Ana sayfa kategorisi
- Keşfet kategorisi
- Seçilen tür kimlikleri
- Arama metni
- Minimum ve maksimum yaş
- Cinsiyet filtresi
- Sayfa numarası
- Toplam sonuç sayısı
- Yeni sayfa bulunma durumu
- Yüklenme ve yenileme durumları
- Hata mesajları

Private alanlar ve salt okunur getter kullan.
Listelerin dışarıdan değiştirilmesini engelle.

Başlangıçta kategoriler Tümü, arama metni boş,
filtreler null ve sayfa numarası 1 olsun.

Aşağıdaki metotları oluştur.

loadAnimalTypes

Türleri getir ve bellekte sakla.
Gereksiz tekrar sorgularını engelle.

loadRecentAnimals

Seçili kategoriye uygun son 6 hayvanı yükle.

selectCategory

Ana sayfa kategorisini güncelle.
Yalnızca son eklenen hayvanları yeniden yükle.

selectExploreCategory

Keşfet kategorisini güncelle.
Arama, yaş ve cinsiyet filtrelerini koru.

loadAnimals

getAvailableAnimalsPage üzerinden ilk sayfayı getir.
Listeyi, toplam sonuç sayısını ve hasMore
değerini güncelle.

setSearchQuery

Arama metnini güncelle.
400 milisaniyelik debounce uygula.
Önceki Timer nesnesini iptal et.

submitSearch

Bekleyen zamanlayıcıyı iptal ederek
aramayı hemen gerçekleştir.

applyFilters

Tür, yaş ve cinsiyet filtrelerini birlikte uygula.
AnimalValidators üzerinden yaş aralığını doğrula.

Arama metnini koru.
Sayfalamayı sıfırla.

clearFilters

Arama metnini koruyarak filtreleri temizle.

resetSearchAndFilters

Arama metnini ve bütün filtreleri temizle.

loadMoreAnimals

Sonraki sayfayı mevcut listenin sonuna ekle.

- Aynı anda birden fazla istek gönderme.
- UUID üzerinden tekrar eden kayıtları engelle.
- hasMore false olduğunda istek gönderme.
- Hata durumunda mevcut listeyi koru.
- Sayfa numarasını başarılı işlemden sonra artır.

refreshAnimals

Mevcut filtrelerle keşfet listesini yenile.

refreshRecentAnimals

Mevcut kategoriyle ana sayfa listesini yenile.

hasActiveFilters ve activeFilterCount
getter metotlarını oluştur.

Yaş aralığını tek filtre olarak değerlendir.
Arama metnini filtre sayısına dahil etme.

Eş zamanlı istekler

Ana sayfa ve keşfet için bağımsız istek
numaraları kullan.

Eski sorguların yeni sonuçların üzerine
yazılmasını engelle.

Yeni filtreler uygulandığında eski sayfalama
sonuçlarını geçersiz kıl.

Yaşam döngüsü

dispose içerisinde Timer nesnelerini iptal et.
Bekleyen istekleri geçersiz kıl.
Dispose sonrasında notifyListeners çağırma.

Oturum kapandığında kullanıcıya ait
durumları temizle.

Testler

test/animal_provider_test.dart dosyasını oluştur.

Sahte repository kullanarak aşağıdaki
senaryoları doğrula.

- Başlangıç durumu
- Ana sayfa ve keşfet bağımsızlığı
- Kategori değişiklikleri
- Türlerin bellekte saklanması
- Arama ve debounce
- Anında arama
- Birleşik filtreler
- Filtrelerin temizlenmesi
- Aktif filtre sayısı
- Sayfalama ve tekrar eden kayıtlar
- Son sayfanın belirlenmesi
- Yenileme işlemleri
- Boş sonuç ve bağlantı hatası
- Hata sonrasında tekrar deneme
- Eski sorguların geçersiz kılınması
- Dispose sonrasında bildirim engelleme

Eş zamanlı istek testlerinde Completer kullan.
Gerçek zamanlı beklemeye bağımlı test oluşturma.
```
### P-6.4 – Ortak hayvan kartı bileşeni

```text
lib/widgets/animal_card.dart dosyasında
StatelessWidget tabanlı AnimalCard oluştur.

Ana sayfa, keşfet ve favoriler ekranlarında
tekrar kullanılabilir bir bileşen hazırla.

Constructor parametreleri

- AnimalCardData data
- String? imageUrl
- bool isFavorite
- bool isFavoriteLoading
- VoidCallback onTap
- VoidCallback? onFavoriteTap

data ve onTap zorunlu olsun.
Boolean değerlerin başlangıç değeri false olsun.

Kart tasarımı

- Arka plan AppColors.surface
- Bilgi alanı AppColors.lightPink
- Köşe yarıçapı 20
- Kenarlık AppColors.border
- Kenarlık kalınlığı 1
- Gölge bulanıklığı 8
- Gölge dikey uzaklığı 3
- Gölge opaklığı yüzde 6

Kartın üst bölümünde fotoğraf, alt bölümünde
hayvan bilgileri yer alsın.

Fotoğraf alanı

- Kart genişliğinin tamamını kaplasın.
- En boy oranı 4:3 olsun.
- BoxFit.cover kullan.
- Üst köşeleri kartla uyumlu yuvarlat.
- Fotoğraf yüklenirken gösterge kullan.
- Fotoğraf yoksa veya yüklenemezse açık yeşil
  zemin üzerinde 48 boyutunda pati simgesi göster.

Storage dosya yolunu doğrudan URL olarak kullanma.
Hazırlanmış fotoğraf adresini dışarıdan al.

Favori butonu

Stack ve Positioned kullanarak fotoğrafın
sağ üst köşesine yerleştir.

- Üst ve sağ boşluk 8
- Beyaz dairesel arka plan
- Görsel daire çapı 36
- Dokunma alanı 48 x 48
- Simge boyutu 22

Favorilerde bulunmayan hayvanlar için
Icons.favorite_border_rounded ve AppColors.primary
kullan.

Favorilerde bulunan hayvanlar için
Icons.favorite_rounded ve AppColors.favorite kullan.

Durum değişikliğinde 200 milisaniyelik
AnimatedSwitcher kullan.

Favori işlemi sırasında tekrar basılmasını engelle.

Favori butonuna dokunulduğunda kartın detay
işlemi tetiklenmesin.

Bilgi alanı

Yatay ve dikey iç boşluk 12 olsun.

İlk satırda hayvan adı ve cinsiyet simgesi
bulunsun.

- Hayvan adı 18 punto, FontWeight.w600
- Metin rengi AppColors.textPrimary
- Uzun isimlerde TextOverflow.ellipsis
- Cinsiyet simgesi boyutu 20

Dişi hayvanlarda Icons.female_rounded ve
AppColors.favorite kullan.

Erkek hayvanlarda Icons.male_rounded ve
AppColors.primary kullan.

İkinci satırda tür ve yaş bilgisini göster.

Örnek

Kedi · 6 aylık

Üçüncü satırda konum simgesi ve şehir
bilgisi bulunsun.

- Tür ve yaş yazı boyutu 14
- Şehir yazı boyutu 13
- Satırlar arası boşluk 6
- Metin rengi AppColors.textSecondary

Yaş bilgisini AnimalAgeHelper ile hesapla.

Kart etkileşimleri

- Material ve InkWell kullan.
- Kartın tamamı detay ekranını açabilsin.
- Yönlendirmeyi onTap üzerinden gerçekleştir.
- Favori işlemini onFavoriteTap üzerinden yönet.
- Tooltip ve Semantics desteği sağla.
- Sabit toplam kart yüksekliği kullanma.

Testler

test/animal_card_test.dart dosyasını oluştur.

Aşağıdaki senaryoları doğrula.

- Hayvan bilgilerinin görüntülenmesi
- Yaş ve cinsiyet gösterimleri
- Eksik ve yüklenemeyen fotoğraflar
- Favori durumları ve yüklenme göstergesi
- Kart ve favori butonunun bağımsız çalışması
- Uzun isimler ve şehir bilgileri
- Dar ekran ve büyütülmüş yazı boyutları
- Erişilebilirlik açıklamaları

Ağ görseli testlerinde kontrollü sahte
görsel yanıtları kullan.
```

### P-6.5 – Kullanıcı ana sayfası ve navigasyon

```text
S-03 Ana Sayfa ekranını geliştir.

Aşağıdaki dosyaları oluştur veya güncelle.

- lib/screens/home/user_main_screen.dart
- lib/screens/home/user_home_screen.dart
- lib/widgets/user_bottom_navigation.dart
- lib/widgets/animal_category_chip.dart
- lib/widgets/compatibility_banner.dart

Mevcut AuthGate, AuthProvider ve AnimalProvider
yapılarını kullan.

1. Navigasyon mimarisi

UserMainScreen standart kullanıcının alt
navigasyonunu ve sekme durumlarını yönetsin.

UserHomeScreen ana sayfa içeriğini oluştursun.

AuthGate içerisinde user rolünü UserMainScreen
ekranına yönlendir.

Diğer üç kullanıcı rolünün mevcut ekranlarını
ve yönlendirme kurallarını koru.

AnimalRepository ve AnimalProvider bağımlılıklarını
mevcut SupabaseClient üzerinden oluştur.

Oturum boyunca gerekli durumları koru.
Çıkış yapıldığında ilgili kaynakları serbest bırak.

Sekmeler arasında geçişlerde kaydırma konumlarını
ve filtreleri koru.

IndexedStack veya eşdeğer bir yaklaşım kullan.
Henüz açılmamış ekranların gereksiz veri
yüklemesini engelle.

2. Ana sayfa yerleşimi

Aşağıdaki bileşenleri belirtilen sırayla oluştur.

- Kullanıcı karşılama alanı
- Arama ve filtreleme alanı
- Hayvan kategorileri
- Uyumluluk testi tanıtım kartı
- Son eklenenler başlığı
- Hayvan kartları

CustomScrollView ve uygun Sliver bileşenleri
kullan.

Alt navigasyon sabit kalsın.
Gereksiz AppBar oluşturma.

3. Kullanıcı karşılama alanı

Yatay Row içerisinde profil fotoğrafı,
karşılama metni ve bildirim butonu oluştur.

Profil fotoğrafı

- Dairesel görünüm
- Boyut 52 x 52
- Arka plan AppColors.lightPink
- BoxFit.cover

AuthProvider.getAvatarUrl üzerinden fotoğrafı al.

Her build işleminde tekrar sorgu gönderme.
Fotoğraf değiştiğinde görüntüyü güncelle.
Fotoğraf yoksa pati simgesi göster.

Fotoğrafa dokunulduğunda profil ekranını aç.

Karşılama metni

Merhaba, Zeynep!

Oturum açmış kullanıcının ilk adını kullan.
Ad bilgisi yoksa Merhaba! göster.

- Yazı boyutu 22
- FontWeight.w700
- AppColors.textPrimary

Alt açıklama

Bugün yeni bir dostla tanış.

- Yazı boyutu 14
- AppColors.textSecondary
- Üst boşluk 4

Bildirim butonu

- Beyaz dairesel yüzey
- Boyut 48 x 48
- Icons.notifications_none_rounded
- Simge boyutu 26
- AppColors.primary

Bildirim modülüne bağlanabilecek callback
tanımla. Sahte bildirim gösterme.

4. Arama ve filtreleme alanı

Karşılama alanının altında 24 birim boşluk bırak.

Yatay Row içerisinde Expanded arama alanı
ve filtre butonu oluştur.

Arama alanı

- Beyaz arka plan
- Sol tarafta arama simgesi
- İpucu metni Hayvan ara...
- Yazı boyutu 15
- TextInputAction.search
- Metin girildiğinde temizleme butonu

Filtre butonu

- Boyut 56 x 56
- Köşe yarıçapı 16
- Arka plan AppColors.primary
- Beyaz Icons.tune_rounded simgesi

Arama tamamlandığında S-04 ekranına geç.
Arama metnini ve seçili kategoriyi aktar.

Filtre butonuna basıldığında S-04 ekranına
geçerek filtre panelini aç.

Ana sayfada ayrı arama sorgusu gerçekleştirme.

5. Hayvan kategorileri

AnimalCategoryChip bileşenini oluştur.

Kategorileri yatay kaydırılabilir biçimde göster.

- Tümü
- Kedi
- Köpek
- Diğer

Başlangıçta Tümü seçili olsun.

Kategori özellikleri

- Minimum yükseklik 48
- Yatay iç boşluk 5
- Dikey iç boşluk 10
- Butonlar arası boşluk 10
- Köşe yarıçapı 24
- Simge ve metin arası boşluk 4
- Yazı boyutu 13
- FontWeight.w600

Normal telefon ekranlarında dört kategorinin
aynı anda görüntülenmesini hedefle.

Dar ekranlarda ve büyütülmüş yazı boyutlarında
yatay kaydırmayı destekle.

Seçili kategoride AppColors.primary zemin
ve beyaz metin kullan.

Diğer kategorilerde beyaz zemin, yeşil
simge ve ince kenarlık kullan.

Kategori simgeleri için font_awesome_flutter
paketini projeye ekle.

Aşağıdaki simgeleri kullan.

- Tümü için Icons.grid_view_rounded
- Kedi için FontAwesomeIcons.cat
- Köpek için FontAwesomeIcons.dog
- Diğer için FontAwesomeIcons.paw

Font Awesome simgelerini FaIcon ile göster.

Material simge boyutu 20, Font Awesome simge
boyutu 18 olsun.

Simgeleri 20 x 20 boyutunda bir alanın
merkezine yerleştir.

Seçili kategorinin simgesi beyaz,
diğer kategorilerin simgeleri AppColors.primary
renginde olsun.

200 milisaniyelik AnimatedContainer ile
seçim geçişi oluştur.

Kategori seçildiğinde AnimalProvider üzerinden
yalnızca son eklenen hayvanları güncelle.

6. Uyumluluk testi tanıtım kartı

CompatibilityBanner bileşenini oluştur.

- Arka plan AppColors.lightPink
- Minimum yükseklik 150
- Köşe yarıçapı 24
- İç boşluk 20

Sol bölümde başlık, açıklama ve buton,
sağ bölümde kedi ve köpek illüstrasyonu bulunsun.

Başlık

Sana uygun dostu bul

Yazı boyutu 20, FontWeight.w700 kullan.

Açıklama

Yaşam tarzına en uygun dostunu keşfet.

Yazı boyutu 13 ve AppColors.textSecondary kullan.

Buton

Uyum testine başla

Yeşil zemin, beyaz metin ve ileri ok
simgesi kullan.

İllüstrasyon dosyası

assets/images/compatibility_pets.png

Görsel kart genişliğinin yaklaşık yüzde 35'ini
kaplasın. BoxFit.contain kullan.

Dosya mevcut değilse geçici dekoratif pati
simgeleri kullan.

Mevcut olmayan görseli pubspec.yaml dosyasına
ekleme.

Uyumluluk işlemi için onStartTest callback
parametresi tanımla.

7. Son eklenen hayvanlar

Sol tarafta Son eklenenler başlığı,
sağ tarafta Tümünü gör butonu oluştur.

- Başlık 20 punto, FontWeight.w700
- Buton 14 punto, FontWeight.w600
- Buton rengi AppColors.primary

Tümünü gör butonuyla seçili kategoriyi
keşfet ekranına aktar.

AnimalCard bileşenlerini kullanarak en fazla
6 hayvan göster.

Hayvan kartlarını telefonlarda varsayılan olarak
yan yana iki sütunlu düzende göster.

Normal telefon ekranlarında her satırda iki
hayvan kartı bulunmalıdır.

Kartları tek tek alt alta listeleme.

SliverLayoutBuilder kullanarak kullanılabilir
içerik genişliğini constraints.crossAxisExtent
üzerinden belirle.

Metin ölçeğini MediaQuery.textScalerOf(context)
üzerinden 14 punto referans alınarak hesapla.

Sütun sayısını aşağıdaki sırayla belirle.

- Kullanılabilir genişlik 300 mantıksal pikselden
  küçükse veya metin ölçeği 1.6 değerinden
  büyükse tek sütun kullan.

- Kullanılabilir genişlik en az 680 mantıksal
  piksel ve metin ölçeği en fazla 1.3 ise
  üç sütun kullan.

- Diğer bütün durumlarda iki sütun kullan.

SliverList, Row ve Expanded bileşenleriyle
dinamik yüksekliğe sahip kart düzeni oluştur.

Kartlar arasında yatay 12 ve dikey 16
mantıksal piksel boşluk bırak.

Her satırdaki kartların genişlikleri eşit olsun.

Son satırda tek hayvan kaldığında kartın
ekranın tamamına genişlemesini engelle.

Normal metin ölçeğinde 360, 390 ve 400
mantıksal piksel genişliğindeki telefonlarda
iki kartın yan yana görüntülendiğini doğrula.

Widget testlerinde ilk iki hayvan kartının
aynı yatay satırda bulunduğunu ve farklı
yatay konumlara sahip olduğunu kontrol et.

- Yatay kart boşluğu 12
- Dikey kart boşluğu 16

Hayvan kartına dokunulduğunda ilgili UUID
bilgisini detay ekranına aktar.

Ana sayfada sonsuz kaydırma oluşturma.

8. Veri durumları

İlk açılışta gerekli verileri bir kez yükle.

Yalnızca liste alanında LoadingView,
EmptyView veya ErrorView göster.

Boş liste mesajı

Henüz sahiplendirilmeyi bekleyen bir dost bulunmuyor.

Boş kategori mesajı

Bu kategoride henüz bir dost bulunmuyor.

Tekrar Dene işlemi seçili kategoriyi korusun.

RefreshIndicator ile aşağı çekerek yenilemeyi
destekle.

9. Alt navigasyon

UserBottomNavigation bileşeninde Material 3
NavigationBar kullan.

Standart kullanıcı için beş sekme oluştur.

- Ana Sayfa – Icons.home_rounded
- Keşfet – Icons.explore_rounded
- Favoriler – Icons.favorite_rounded
- Başvurular – Icons.assignment_rounded
- Profil – Icons.person_rounded

Seçili olmayan simgelerde outlined karşılıklarını
kullan.

- Arka plan AppColors.surface
- Seçili simge AppColors.primary
- Seçili gösterge AppColors.lightSage
- Diğer simgeler AppColors.textSecondary
- Simge boyutu 24
- Etiket yazı boyutu 11
- Alt navigasyon etiketleri normal yazı ölçeğinde
  tek satırda görüntülensin.
- Başvurular sekmesinin ekran başlığı ve
  Tooltip açıklaması Başvurularım olsun.

Başlangıçta Ana Sayfa seçili olsun.

Profil sekmesini mevcut profil ekranına bağla.

Çıkış Yap işlemini profil ekranından erişilebilir
hâle getir.

Mevcut AuthProvider.signOut metodunu kullan.

Henüz geliştirilmeyen sekmelerde geçici
bilgilendirme mesajı göster.

Eksik Dart dosyalarını import etme.

10. Testler

test/user_home_screen_test.dart dosyasını oluştur.

Aşağıdaki senaryoları doğrula.

- Kişiselleştirilmiş karşılama
- Profil fotoğrafı ve profil yönlendirmesi
- Bildirim butonu
- Arama ve filtre butonları
- Kategori seçimi
- Uyumluluk kartı
- Son eklenen 6 hayvan sınırı
- Tümünü gör işlemi
- Hayvan detay yönlendirmesi
- Yüklenme, hata ve boş veri durumları
- Yenileme işlemi
- Beş navigasyon sekmesi
- Profil ekranından geri dönüş
- Oturum kapatma
- Diğer rollerin mevcut yönlendirmeleri
- Responsive görünüm
- Profil fotoğrafı bulunmadığında pati simgesi
- Fotoğraf adresi alınamadığında hata yönetimi
- Fotoğraf değiştiğinde ana sayfanın güncellenmesi
- Aynı fotoğraf için gereksiz URL sorgularının önlenmesi
- Profil fotoğrafı kaldırıldığında varsayılan görünüm
- Kaydedilmemiş profil değişikliklerinde sekme
  geçişinin kontrol edilmesi

Profil fotoğrafı testlerinde FakeProfileRepository
üzerinden URL sorgu sayısını ve sorgulanan dosya
yolunu takip et.

Mevcut profil güncelleme ve profil okuma
sayaçlarını koru.

Testlerde gerçek Supabase bağlantısı kullanma.
```

### P-6.6 – Hayvan keşfet ve filtreleme ekranı

```text
S-04 Hayvan Keşfet ekranını oluştur.

Dosyalar

- lib/screens/animals/animal_explore_screen.dart
- lib/widgets/animal_filter_sheet.dart

AnimalExploreScreen ve AnimalFilterSheet
isimli StatefulWidget sınıflarını oluştur.

P-6.3 aşamasındaki AnimalProvider ve önceki
ortak bileşenleri yeniden kullan.

1. Keşfet ekranı yerleşimi

Aşağıdaki bileşenleri sırasıyla oluştur.

- Keşfet başlığı
- Arama ve filtre alanı
- Hayvan kategorileri
- Dostlarımız başlığı ve sonuç sayısı
- Hayvan kartları
- Sayfalama göstergesi

UserMainScreen içerisindeki ortak navigasyonu
kullan.

İkinci bir navigasyon çubuğu oluşturma.

2. Başlık alanı

Sol tarafta Keşfet başlığını göster.

- Yazı boyutu 28
- FontWeight.w700
- AppColors.textPrimary

Başlığın sağında 24 boyutunda yeşil pati
simgesi kullan.

Ekranın sağ üst köşesinde ana sayfadaki
bildirim butonunu göster.

3. Arama ve filtre alanı

Ana sayfadaki arama düzenini kullan.

Arama alanının arka planı AppColors.lightSage
olsun.

İpucu metni

Hayvan ara...

TextEditingController kullan.

Metin değişikliklerini AnimalProvider
içerisindeki setSearchQuery metoduna ilet.

Mevcut 400 milisaniyelik debounce
mekanizmasını kullan.

Klavye arama butonuyla submitSearch
metodunu çağır.

Arama temizlendiğinde diğer filtreleri koru.

Filtre butonuna basıldığında AnimalFilterSheet
panelini aç.

Aktif filtre bulunuyorsa butonun sağ üst
köşesinde activeFilterCount değerini göster.

Gösterge AppColors.favorite zeminli,
beyaz yazılı ve dairesel olsun.

4. Kategoriler

AnimalCategoryChip bileşenini yeniden kullan.

- Tümü
- Kedi
- Köpek
- Diğer

selectExploreCategory metodunu kullan.

Kategori değiştiğinde arama metnini,
yaş ve cinsiyet filtrelerini koru.

Sayfalamayı sıfırla.

Ana sayfanın kategori durumunu değiştirme.

5. Sonuçlar ve listeleme

Sol tarafta Dostlarımız başlığını göster.

- Yazı boyutu 22
- FontWeight.w700

Sağ tarafta filtrelere uygun toplam kayıt
sayısını göster.

Örnek

6 sonuç

Sonuç sayısını AnimalProvider.totalCount
üzerinden al.

Yalnızca yüklenen sayfanın kayıt sayısını
toplam sonuç olarak gösterme.

AnimalCard bileşenlerini ana sayfadaki
kart düzeniyle görüntüle.

Sayfa başına 12 kayıt yükle.

Yeni kayıtlar listenin sonuna eklensin.

6. Filtre paneli

showModalBottomSheet kullan.

- isScrollControlled true
- useSafeArea true
- Yarı saydam koyu arka plan
- Panel zemini AppColors.background
- Üst köşe yarıçapları 28
- Yatay iç boşluk 20
- Bölümler arası boşluk 24

Normal telefon ekranlarında panel yaklaşık
ekran yüksekliğinin yüzde 65 ile yüzde 75
arasını kaplasın.

Küçük ekranlarda kaydırmayı destekle.

Klavye açıldığında MediaQuery.viewInsets
ile alt boşluğu güncelle.

Panelin üst bölümünde ortalanmış,
44 x 5 boyutunda AppColors.sage renginde
sürükleme göstergesi oluştur.

Sol tarafta Filtrele başlığı,
sağ tarafta kapatma simgesi göster.

- Başlık 24 punto, FontWeight.w700
- Kapatma simgesi 28

Altına ince ayırıcı çizgi ekle.

7. Hayvan türü filtresi

Hayvan türü başlığının altında açılır
seçim alanı oluştur.

- Beyaz arka plan
- AppColors.sage kenarlık
- Köşe yarıçapı 16
- Minimum yükseklik 56

Türleri AnimalProvider üzerinden getir.

İlk seçenek Tümü olsun.

Kategori satırındaki Diğer seçimi ile
veritabanındaki Diğer türünü ayır.

Çoklu tür kategorisi için Diğer türlerin
tümü seçeneğini kullan.

Kuş veya Tavşan gibi belirli bir tür
seçildiğinde gerçek tür kimliğini koru.

8. Yaş filtresi

Yaş aralığı (yıl) başlığını oluştur.

Yan yana iki eşit genişlikte sayısal
giriş alanı kullan.

- En az
- En fazla

Alanlar arasında 12 birim boşluk bırak.

Yalnızca tam sayı girişini destekle.

Alt açıklama

0 yaş, 1 yaşından küçükleri kapsar.

AnimalValidators.validateAgeRange kullan.

İki alan da isteğe bağlı olsun.

Örnek davranışlar

- 0 ile 0 arasında bir yaşından küçükler
- 1 ile 3 arasında bir yaşını tamamlamış,
  dört yaşını tamamlamamış hayvanlar
- Minimum 2 için iki yaş ve üzeri
- Maksimum 5 için altı yaşından küçükler

Geçersiz aralıkta hata mesajı göster.
Paneli kapatma ve sorgu gönderme.

9. Cinsiyet filtresi

Cinsiyet başlığı altında üç seçenek oluştur.

- Tümü
- Dişi
- Erkek

Aynı anda tek seçenek seçilebilsin.

Başlangıçta Tümü seçili olsun.

Seçili seçenek yeşil zemin, beyaz metin
ve onay simgesi içersin.

Diğer seçeneklerde beyaz zemin ve
AppColors.sage kenarlık kullan.

Dişi ve erkek için uygun Material
cinsiyet simgelerini kullan.

Veritabanı karşılıkları

- Tümü null
- Dişi female
- Erkek male

10. Filtre işlemleri

Panelin altında eşit genişlikte iki buton
oluştur.

- Temizle – SecondaryButton
- Uygula – PrimaryButton

Panel açıldığında mevcut filtreleri göster.

Seçimleri geçici yerel durumda sakla.

Temizle işlemi

- Tür ve cinsiyet seçimini Tümü yap.
- Yaş alanlarını temizle.
- Doğrulama hatalarını temizle.
- Arama metnini koru.
- Paneli açık tut.
- Sorgu gönderme.

Uygula işlemi

- Formu doğrula.
- Geçerli seçimleri üst ekrana döndür.
- Paneli kapat.
- applyFilters metodunu çağır.
- Sayfalamayı sıfırla.
- Sonuçları ve filtre sayısını güncelle.

Değişiklik yoksa gereksiz sorgu gönderme.

Kapatma simgesi, geri tuşu, panel dışına
dokunma ve aşağı kaydırma durumlarında
uygulanmamış değişiklikleri iptal et.

11. Sayfalama ve yenileme

ScrollController kullan.

Liste sonuna 300 mantıksal piksel kaldığında
loadMoreAnimals metodunu çağır.

Yükleme sırasında mevcut kayıtları koru.
Listenin altında yüklenme göstergesi oluştur.

Yeni sayfa yüklenemezse tekrar deneme
seçeneği göster.

Arama ve filtre değişikliklerinde listeyi
başlangıç konumuna getir.

RefreshIndicator ile yenilemeyi destekle.

12. Boş sonuç ve hata durumları

İlk yüklemede LoadingView kullan.

Kayıt bulunmadığında EmptyView göster.

Henüz sahiplendirilmeyi bekleyen bir dost bulunmuyor.

Filtre sonucunda kayıt bulunmadığında

Aradığın kriterlere uygun bir dost bulunamadı.

Arama ve filtreleri temizle butonu oluştur.

Bu butonda resetSearchAndFilters metodunu çağır.

Bağlantı hatasında ErrorView kullan.
Tekrar denemede aktif filtreleri koru.

13. Ana sayfa entegrasyonu

Ana sayfadan aramayla gelindiğinde arama
metnini ve seçili kategoriyi aktar.

Filtre butonuyla gelindiğinde keşfet ekranını
aç ve filtre panelini bir kez göster.

Tümünü gör işleminde seçili kategoriyi koru,
önceki arama, yaş ve cinsiyet filtrelerini temizle.

Alt navigasyon üzerinden doğrudan geçişte
mevcut keşfet durumunu koru.

Hayvan detay yönlendirmesi için ilgili UUID
bilgisini callback üzerinden aktar.

Controller nesnelerini dispose içerisinde
serbest bırak.

14. Testler

Aşağıdaki dosyaları oluştur.

- test/animal_explore_screen_test.dart
- test/animal_filter_sheet_test.dart

Keşfet testleri

- Başlık ve arama alanı
- Arama işlemi ve temizleme
- Kategori değişiklikleri
- Filtre panelinin açılması
- Toplam sonuç sayısı
- Kartların görüntülenmesi
- Detay yönlendirmesi
- Yüklenme, boş sonuç ve hata durumları
- Sayfalama ve yenileme

Filtre testleri

- Mevcut filtrelerin yüklenmesi
- Tür ve cinsiyet seçimi
- Yaş aralığı doğrulamaları
- Birleşik filtreler
- Temizle ve Uygula işlemleri
- Değişikliklerin iptal edilmesi
- Uygulamadan önce sorgu gönderilmemesi
- Arama metninin korunması
- Aktif filtre sayısı

Navigasyon testleri

- Ana sayfadan aramayla geçiş
- Filtre paneline doğrudan geçiş
- Tümünü gör işlemi
- Kategori aktarımı
- Sekme durumlarının korunması
- Profil ve çıkış işlemlerinin korunması

Klavye açıkken ve küçük ekranlarda oluşabilecek
taşmaları kontrol et.
```
### P-6.7 – Hayvan detay ekranı ve fotoğraf galerisi

```text
S-05 Hayvan Detay ekranını oluştur.

Dosyalar

- lib/screens/animals/animal_detail_screen.dart
- lib/providers/animal_detail_provider.dart
- lib/widgets/animal_photo_gallery.dart
- lib/widgets/animal_need_chip.dart

Mevcut AnimalRepository, AnimalAgeHelper ve
ortak arayüz bileşenlerini kullan.

1. Veri erişimi ve durum yönetimi

ChangeNotifier tabanlı AnimalDetailProvider oluştur.

AnimalRepository nesnesini constructor üzerinden al.

Aşağıdaki bilgileri yönet.

- Hayvan bilgileri
- Hayvan türü
- Irk bilgisi
- Hayvan fotoğrafları
- Bakım ihtiyaçları
- Barınak bilgileri
- Yüklenme durumu
- Hata mesajı

loadAnimalDetail metodunu oluştur.

Hayvanın UUID bilgisi üzerinden ilgili kayıtları
getir.

Önce hayvan kaydını yükle.
Birbirinden bağımsız diğer sorguları mümkün
olduğunda Future.wait ile gerçekleştir.

Tür ve ırk bilgilerinin alınması için gerektiğinde
AnimalRepository sınıfını genişlet.

Irk, fotoğraf veya bakım ihtiyaçlarının bulunmaması
ekranın açılmasını engellemesin.

Kayıt bulunamadığında uygun hata mesajı göster.

2. Ekran yerleşimi

AnimalDetailScreen constructor üzerinden
animalId değerini alsın.

İçeriği aşağıdaki sırayla oluştur.

- Fotoğraf galerisi
- Hayvan adı ve sahiplendirme durumu
- Temel bilgiler
- Hakkında bölümü
- Bakım ihtiyaçları
- Barınak bilgileri
- Uyumluluk butonu
- Sahiplenme başvurusu butonu

Dikey kaydırılabilir bir ekran oluştur.

Detay ekranında alt navigasyon menüsünü gösterme.

3. Fotoğraf galerisi

AnimalPhotoGallery bileşenini oluştur.

PageView.builder kullanarak fotoğrafların
yatay kaydırılabilmesini sağla.

- Genişlik ekranın tamamı
- Yükseklik ekran yüksekliğinin yaklaşık yüzde 35'i
- Görüntü yerleşimi BoxFit.cover
- İlk fotoğraf ana fotoğraf

Fotoğrafın sol üst köşesinde beyaz dairesel
geri dönüş butonu oluştur.

Sağ üst köşesinde favori butonu oluştur.

Her iki buton için SafeArea kullan.

Fotoğrafın alt orta bölümünde mevcut fotoğrafı
belirten küçük dairesel göstergeler oluştur.

Tek fotoğraf bulunduğunda göstergeleri gizle.

Fotoğrafa dokunulduğunda tam ekran galeri aç.

InteractiveViewer ile yakınlaştırma ve
uzaklaştırma işlemlerini destekle.

Fotoğraf bulunmadığında açık yeşil arka plan
üzerinde pati simgesi göster.

Yüklenemeyen fotoğrafları güvenli şekilde yönet.

Geçerli Storage adreslerini repository veya
ilgili servis üzerinden al.

4. Hayvan bilgileri

Fotoğrafın altında üst köşeleri 28 birim
yuvarlatılmış krem renkli içerik alanı oluştur.

Yatay iç boşluk 20 olsun.

İlk satırda hayvan adı ve durum etiketi bulunsun.

Hayvan adı

- Yazı boyutu 28
- FontWeight.w700
- AppColors.textPrimary

Durum etiketleri

- available – Yuva arıyor
- under_treatment – Tedavi altında
- adopted – Sahiplendirildi

Yuva arıyor etiketi için açık yeşil zemin
ve koyu yeşil metin kullan.

Diğer durumlarda mevcut temayla uyumlu
ayırt edilebilir renkler kullan.

Alt satırda hayvanın temel bilgilerini
orta nokta karakteriyle ayırarak göster.

Örnek

Kedi · Tekir · 2 yaşında · Erkek

Yaş bilgisini AnimalAgeHelper üzerinden hesapla.

Irk bilgisi bulunmuyorsa ilgili alanı gösterme.

Uzun metinlerin alt satıra geçmesini destekle.

5. Hakkında bölümü

Başlık

Hakkında

Hayvanın description alanını göster.

- Başlık boyutu 20
- FontWeight.w600
- Açıklama boyutu 15
- Satır yüksekliği 1.5

Açıklama bulunmadığında aşağıdaki metni göster.

Bu dostumuz hakkında henüz açıklama eklenmemiş.

Bölümler arasında ince ayırıcı çizgiler kullan.

6. Bakım ihtiyaçları

AnimalNeedChip isimli ortak bileşen oluştur.

Bakım bilgilerini simgeli ve yuvarlatılmış
küçük bilgi etiketleri şeklinde göster.

- Arka plan AppColors.lightPink
- Köşe yarıçapı 16
- Yatay iç boşluk 12
- Dikey iç boşluk 8
- Simge boyutu 20
- Metin boyutu 14

Wrap kullanarak etiketlerin ekran genişliğine
göre alt satıra geçmesini sağla.

AnimalNeed modelindeki aşağıdaki alanları kullan.

- apartmentFriendly
- needsGarden
- childFriendly
- petFriendly
- requiredDailyMinutes
- requiresExperience

Alan adlarını mevcut model üzerinden doğrula.

İlgili değerlere göre aşağıdaki bilgileri göster.

- Apartman yaşamına uygunluk
- Bahçe ihtiyacı
- Çocuklarla uyum
- Diğer hayvanlarla uyum
- Günlük bakım süresi
- Deneyimli sahip ihtiyacı

Olumsuz değerleri olumlu özellikler gibi gösterme.

Bakım süresini dakika üzerinden göster.

Örnek

Günde 30 dk bakım

Bakım bilgileri bulunmadığında kullanıcıya
bilgilendirme mesajı göster.

7. Barınak bilgileri

Beyaz yüzeyli ve ince kenarlıklı bir kart oluştur.

- Köşe yarıçapı 16
- İç boşluk 16
- Sol tarafta yeşil barınak simgesi
- Sağ tarafta barınak adı ve şehir bilgisi

Barınak adını kalın yazıyla göster.
Şehir bilgisinde konum simgesi kullan.

Gerektiğinde genişletilebilir alan içerisinde
barınak adresi ve telefon bilgilerini göster.

Bilgileri mevcut Shelter modelinden al.

8. İşlem butonları

Ekranın alt bölümünde tam genişlikte iki
buton oluştur.

İlk buton

Uyumluluğu Kontrol Et

SecondaryButton kullan.

İkinci buton

Sahiplenme Başvurusu Yap

PrimaryButton kullan.

Butonlar arasında 12 birim boşluk bırak.

Uyumluluk ve başvuru modülleri için ilgili
hayvan kimliğini aktarabilecek callback
parametreleri hazırla.

Sahiplendirilmiş veya tedavi altındaki
hayvanlara başvuru yapılmasını engelle.

Mevcut durum bilgisine göre kullanıcıya
açıklayıcı mesaj göster.

Henüz geliştirilmeyen işlemler için sahte
başarı mesajı oluşturma.

9. Ekran yönlendirmeleri

Ana sayfa ve keşfet ekranlarındaki AnimalCard
bileşenlerini detay ekranına bağla.

Doğru hayvan UUID değerini aktar.

Geri dönüş işleminde önceki ekranın

- Kaydırma konumunu
- Arama metnini
- Seçilen kategoriyi
- Aktif filtrelerini

koru.

Detay ekranının kapanması diğer ekranların
provider nesnelerini sonlandırmasın.

10. Hata yönetimi

İlk yüklemede LoadingView kullan.

Hayvan bulunamadığında

Hayvan kaydına ulaşılamadı.

Bağlantı hatasında ErrorView ve Tekrar Dene
butonunu göster.

Kullanıcının önceki ekrana dönebilmesini sağla.

Eksik isteğe bağlı bilgilerin bütün ekranı
hata durumuna geçirmesini engelle.

11. Testler

Aşağıdaki test dosyalarını oluştur.

- test/animal_detail_provider_test.dart
- test/animal_detail_screen_test.dart
- test/animal_photo_gallery_test.dart

Provider testleri

- Hayvan bilgilerinin yüklenmesi
- İlişkili kayıtların getirilmesi
- Eksik ırk ve bakım bilgileri
- Fotoğrafsız hayvan
- Kayıt bulunamaması
- Bağlantı hatası
- Tekrar deneme
- Dispose sonrası işlemler

Ekran testleri

- Hayvan adı ve temel bilgileri
- Yaş ve durum etiketleri
- Hakkında bölümü
- Bakım ihtiyaçları
- Barınak bilgileri
- Favori butonu
- Uyumluluk yönlendirmesi
- Başvuru butonu
- Tedavi altındaki hayvana başvurunun engellenmesi
- Sahiplendirilen hayvana başvurunun engellenmesi
- Geri dönüş ve filtrelerin korunması

Galeri testleri

- Ana fotoğrafın ilk sırada gösterilmesi
- Birden fazla fotoğraf
- Yatay kaydırma
- Fotoğraf göstergeleri
- Tam ekran görüntüleme
- Eksik fotoğraf
- Fotoğraf yükleme hatası

Küçük ekranlarda ve büyütülmüş yazı
boyutlarında görünümü kontrol et.
```
### P-6.8 – Barınak yöneticisi ve hayvan yönetimi ekranı

```text
S-18 Hayvan Yönetimi ekranını oluştur.

Mevcut barınak yöneticisi ana ekranını geliştir.

Dosyalar

- lib/screens/home/shelter_manager_home_screen.dart
- lib/screens/animals/animal_management_screen.dart
- lib/repositories/shelter_repository.dart
- lib/providers/animal_management_provider.dart
- lib/widgets/animal_management_card.dart

1. Barınak veri erişimi

ShelterRepository sınıfını oluştur.

Mevcut Shelter ve ShelterMember modellerini kullan.

getManagedShelters metodunu oluştur.

Oturum açmış kullanıcının rolünü ve barınak
üyeliklerini dikkate alarak yönetebildiği
barınakları getir.

Aşağıdaki tabloları kullan.

- profiles
- roles
- shelters
- shelter_members

Kullanıcı kimliğini aktif Supabase oturumundan al.

Bir yöneticinin birden fazla barınakta
görev alabilmesini destekle.

getShelterOccupancy metodunu oluştur.

Seçilen barınaktaki mevcut hayvan sayısını
veritabanı üzerinden hesapla.

Kapasite hesabına aşağıdaki durumları dahil et.

- available
- under_treatment

adopted durumundaki hayvanları dahil etme.

Mevcut check_shelter_capacity fonksiyonundaki
iş kurallarını koru.

2. Hayvan yönetimi veri erişimi

AnimalRepository sınıfını genişlet.

getShelterAnimals metodunu oluştur.

Aşağıdaki parametreleri destekle.

- Barınak kimliği
- Hayvan adı
- Hayvan türü
- Hayvan durumu
- Sayfa numarası
- Sayfa boyutu

Yalnızca seçilen ve yönetim yetkisi bulunan
barınağın hayvanlarını getir.

Keşfet ekranından farklı olarak bütün hayvan
durumlarının görüntülenmesini destekle.

Filtreleme, sıralama ve sayfalama işlemlerini
veritabanı seviyesinde gerçekleştir.

Varsayılan sayfa boyutu 12 olsun.

3. Durum yönetimi

ChangeNotifier tabanlı AnimalManagementProvider
sınıfını oluştur.

AnimalRepository ve ShelterRepository nesnelerini
constructor üzerinden al.

Aşağıdaki durumları yönet.

- Yönetilebilen barınaklar
- Seçili barınak
- Hayvan listesi
- Toplam kapasite
- Mevcut doluluk
- Boş kapasite
- Arama metni
- Tür ve durum filtreleri
- Sayfalama bilgileri
- Yüklenme ve hata durumları

Aşağıdaki metotları oluştur.

- initialize
- selectShelter
- loadAnimals
- loadMoreAnimals
- refreshAnimals
- setSearchQuery
- applyFilters
- clearFilters
- refreshOccupancy

Tek barınak varsa otomatik seç.

Birden fazla barınak varsa seçim yapılmasını
destekle.

Barınak değiştirildiğinde önceki barınağın
liste ve filtre durumlarını temizle.

Eski sorguların yeni barınağın verilerini
değiştirmesini engelle.

4. Barınak yöneticisi ana ekranı

ShelterManagerHomeScreen sınıfını güncelle.

Mevcut profil ve çıkış işlemlerini koru.

Üst bölümde yöneticinin adı, profil fotoğrafı
ve barınak adı bulunsun.

Ana ekranda aşağıdaki özet bilgileri göster.

- Barınak kapasitesi
- Mevcut hayvan sayısı
- Boş kapasite

Bilgileri yuvarlatılmış, açık yeşil ve
pudra pembesi kartlarla göster.

Hayvan Yönetimi isimli bir yönlendirme
kartı oluştur.

Kart içerisinde pati simgesi, başlık,
kısa açıklama ve ileri ok simgesi bulunsun.

Karta dokunulduğunda S-18 ekranını aç.

5. Hayvan yönetimi ekranı

Ekran başlığı

Hayvan Yönetimi

Üst bölümde geri dönüş butonu ve barınak
seçim alanı bulunsun.

İçerik sıralaması

- Barınak bilgileri
- Kapasite göstergesi
- Arama ve filtreleme
- Hayvan durum kategorileri
- Hayvan listesi
- Hayvan Ekle butonu

Kapasite göstergesi için LinearProgressIndicator
kullan.

Örnek gösterim

Barınak kapasitesi
32 / 50
18 boş yer

Değerleri gerçek barınak verilerinden hesapla.

Kapasite tamamen dolduğunda kullanıcıya
bilgilendirme mesajı göster.

Hayvan Ekle butonunu pasif hâle getir.

Kapasite kontrolünü veritabanı seviyesinde
uygulamaya devam et.

6. Arama ve filtreleme

Hayvan adına göre arama alanı oluştur.

400 milisaniyelik debounce kullan.

Hayvan türüne göre filtrelemeyi destekle.

Durum kategorileri

- Tümü
- Yuva Arıyor
- Tedavi Altında
- Sahiplendirildi

Mevcut kategori bileşeninin tasarımıyla
uyumlu seçim alanları oluştur.

Filtreler birlikte çalışabilsin.

Filtre değişikliklerinde sayfalamayı sıfırla.

7. Hayvan yönetimi kartı

AnimalManagementCard bileşenini oluştur.

Hayvanları tek sütunlu yatay kartlar
içerisinde listele.

Kart özellikleri

- Beyaz arka plan
- Köşe yarıçapı 20
- İç boşluk 12
- Kartlar arası boşluk 12
- Hafif gölge

Sol tarafta 88 x 88 boyutunda yuvarlatılmış
hayvan fotoğrafı göster.

Fotoğraf yoksa pati simgesi kullan.

Orta bölümde aşağıdaki bilgiler bulunsun.

- Hayvan adı
- Tür ve yaş
- Cinsiyet
- Durum etiketi

Sağ tarafta Icons.more_vert_rounded
simgesine sahip işlem menüsü oluştur.

Menü seçenekleri

- Detayları Gör
- Düzenle
- Fotoğrafları Yönet
- Bakım İhtiyaçlarını Düzenle
- Sil

Sil seçeneğini AppColors.error renginde göster.

Kartın üzerine dokunulduğunda mevcut
AnimalDetailScreen ekranını aç.

Yönetici görünümünde kullanıcıya özel
sahiplenme başvurusu butonunu gösterme.

Sonraki aşamalarda geliştirilecek işlemler
için callback bağlantılarını hazırla.

8. Hayvan ekleme butonu

FloatingActionButton.extended kullan.

- Metin Hayvan Ekle
- Simge Icons.add_rounded
- Arka plan AppColors.primary
- Metin ve simge rengi AppColors.surface

Butonu ekranın sağ alt bölümüne yerleştir.

Listenin son kartının butonun altında
kalmasını engelle.

Ekleme işlemini P-6.9 aşamasına bırak.

9. Yetkilendirme

Mevcut shelter_manager rolünü ve
shelter_members üyeliklerini kullan.

Aşağıdaki kuralları koru.

- Standart kullanıcı yönetim ekranına erişemez.
- Gönüllü hayvan yönetimi işlemi gerçekleştiremez.
- Veteriner yönetici yetkisi kazanamaz.
- Yönetici başka barınağın kayıtlarını yönetemez.
- Yetkisiz barınak kimliğiyle işlem yapılamaz.

Yetkilendirmeyi yalnızca buton görünürlüğüne
bağlama.

Mevcut private.has_shelter_role fonksiyonunu
ve RLS politikalarını koru.

Genel hayvan görüntüleme izinlerinin yönetim
yetkisi anlamına gelmediğini dikkate al.

Bu aşamada yeni silme veya durum değiştirme
yetkisi oluşturma.

10. Hata ve boş veri durumları

Yöneticiye atanmış barınak bulunmadığında

Henüz bir barınağa atanmadınız.

Barınakta hayvan bulunmadığında

Bu barınakta henüz hayvan kaydı bulunmuyor.

Kapasite dolduğunda

Barınak kapasitesi dolmuştur.

Yetkisiz erişimde

Bu işlem için yetkiniz bulunmamaktadır.

Mevcut LoadingView, EmptyView ve ErrorView
bileşenlerini kullan.

11. Testler

Aşağıdaki test dosyalarını oluştur.

- test/shelter_repository_test.dart
- test/animal_management_provider_test.dart
- test/animal_management_screen_test.dart

Aşağıdaki senaryoları doğrula.

- Yönetici barınaklarının yüklenmesi
- Tek barınak seçimi
- Birden fazla barınak seçimi
- Barınak değişiminde durum temizliği
- Barınağa atanmamış yönetici
- Kapasite hesaplaması
- Sahiplendirilen hayvanların kapasiteye
  dahil edilmemesi
- Dolu kapasitede ekleme butonunun engellenmesi
- Hayvanların listelenmesi
- İsim, tür ve durum filtreleri
- Sayfalama ve yenileme
- İşlem menüsünün görüntülenmesi
- Detay ekranına geçiş
- Profil ve çıkış işlemlerinin korunması
- Yetkisiz yönetim işlemlerinin engellenmesi
- Bağlantı hatası ve tekrar deneme

Gerçek RLS politikalarının doğrulanmasını
entegrasyon testleri aşamasına bırak.

Yönetici ana ekranı için ek görsel kabul kriterleri

- Üst bölümde pembe daire içerisinde yeşil
  pati simgesi kullan.
- Yanında Hoş geldin, {ad soyad} başlığı
  ve altında yuvarlatılmış yeşil rol etiketi göster.
- Barınak bilgilerini açık yeşil bir kart
  içerisinde bina simgesi, barınak adı,
  konum simgesi ve şehir bilgisiyle göster.

Barınak özeti başlığı altında yan yana
üç eşit genişlikte kart oluştur.

- Kapasite: Açık yeşil zemin ve ev simgesi.
- Hayvan: Açık pembe zemin ve pati simgesi.
- Boş yer: Açık yeşil zemin ve ev ekleme simgesi.

Her kartta yukarıdan aşağıya simge,
büyük ve kalın sayı, açıklama bulunmalıdır.

Yönetim işlemleri başlığı altında beyaz,
yuvarlatılmış Hayvan Yönetimi kartı oluştur.
Solda pembe zeminli pati simgesi,
ortada başlık ve açıklama, sağda yön oku olsun.

Hayvan yönetimi ekranındaki durum filtrelerini
tek satırda yatay kaydırılabilir şekilde oluştur.
Seçili filtre koyu yeşil ve beyaz yazılı olsun.

Hayvan kartlarında kare fotoğraf, kalın isim,
tür, yaş, cinsiyet ve renkli durum etiketi kullan.

Ekran oluşturulurken notifyListeners çağrısının
Flutter build hatasına neden olmasını engelle.

```
### P-6.9 – Hayvan ekleme ve düzenleme işlemleri

```text
FR-07 ve FR-08 gereksinimlerini gerçekleştir.

Barınak yöneticilerinin hayvan kayıtlarını
oluşturabileceği ve güncelleyebileceği ortak
bir form ekranı geliştir.

Dosyalar

- lib/screens/animals/animal_form_screen.dart
- lib/providers/animal_form_provider.dart
- lib/widgets/animal_needs_form.dart
- supabase/sql/05_animal_management.sql

Mevcut AnimalRepository ve AnimalValidators
sınıflarını gerektiğinde genişlet.

1. Veritabanı işlemleri

Mevcut animals ve animal_needs tablolarını kullan.

Hayvan ve bakım bilgilerinin tutarlı şekilde
kaydedilmesi için PostgreSQL fonksiyonları oluştur.

Fonksiyonlar

- create_animal_with_needs
- update_animal_with_needs

Fonksiyonları Supabase RPC üzerinden çağır.

Hayvan ve bakım kayıtlarını tek transaction
içerisinde gerçekleştir.

İşlemlerden biri başarısız olduğunda yapılan
değişikliklerin tamamı geri alınsın.

SECURITY INVOKER kullan.

Mevcut RLS politikalarını ve sütun bazlı
yetkilendirmeleri koru.

Fonksiyonların çalıştırılma yetkilerini
authenticated rolüyle sınırlandır.

Yeni hayvan kaydı oluşturulurken

- Geçerli oturumu kontrol et.
- Barınak yönetim yetkisini doğrula.
- Mevcut kapasite trigger mekanizmasını koru.
- Hayvan durumunu varsayılan available olarak bırak.
- Oluşturulan hayvanın UUID değerini al.
- Bakım bilgilerini aynı UUID ile ilişkilendir.

Güncelleme sırasında

- Hayvanın mevcut barınağını doğrula.
- Yönetim yetkisini kontrol et.
- Hayvanın id, shelter_id, status ve created_at
  alanlarını değiştirme.
- Mevcut bakım kaydını güncelle.
- Bakım kaydı bulunmuyorsa oluştur.
- Aynı hayvan için ikinci bakım kaydı oluşturma.

Yetkisiz veya bulunamayan kayıtlarda işlemi
başarılı kabul etme.

SQL dosyasını mevcut kurulum sırasına uygun
hazırla.

Önceki SQL dosyalarını yeniden oluşturma.

SQL dosyasının Supabase üzerinde uygulanması
gerektiğini ayrıca bildir.

2. Repository işlemleri

AnimalRepository içerisinde aşağıdaki
metotları oluştur.

createAnimal

Hayvan ve bakım bilgilerini ilgili RPC
fonksiyonuna gönder.

Oluşturulan hayvanın UUID değerini döndür.

updateAnimal

Mevcut hayvanın düzenlenebilir bilgilerini
ilgili RPC fonksiyonu üzerinden güncelle.

Barınak ve kullanıcı yetkilerini istemci
tarafındaki seçimlere güvenerek belirleme.

Veritabanından dönen kapasite, yetkilendirme
ve doğrulama hatalarını provider katmanına ilet.

3. Form durum yönetimi

ChangeNotifier tabanlı AnimalFormProvider oluştur.

Aşağıdaki durumları yönet.

- Ekleme veya düzenleme modu
- Seçilen barınak
- Hayvan türleri
- Seçilen tür
- İlgili türe ait ırklar
- Seçilen ırk
- Doğum tarihi
- Cinsiyet
- Bakım ihtiyaçları
- Form değişiklik durumu
- Yüklenme ve kaydetme durumları
- Hata mesajları

Aşağıdaki metotları oluştur.

- initialize
- loadAnimalTypes
- selectAnimalType
- loadBreeds
- loadExistingAnimal
- updateAnimalNeeds
- saveAnimal
- clearError

Düzenleme modunda mevcut hayvan ve bakım
bilgilerini yükle.

Tür değiştirildiğinde önceki ırk seçimini
temizle ve yeni türe ait ırkları getir.

Eski ırk sorgularının yeni seçimin üzerine
yazılmasını engelle.

Kaydetme işlemi devam ederken ikinci bir
istek gönderilmesini engelle.

4. Ortak form ekranı

AnimalFormScreen sınıfını oluştur.

Aynı ekranı ekleme ve düzenleme işlemlerinde
yeniden kullan.

Constructor parametreleri

- String shelterId
- String? animalId

animalId null olduğunda ekleme,
mevcut olduğunda düzenleme modunu kullan.

Ekran başlıkları

- Hayvan Ekle
- Hayvan Düzenle

Üst bölümde geri dönüş butonu ve ekran
başlığı bulunsun.

Form ve GlobalKey<FormState> kullan.

Alanları aşağıdaki sırayla oluştur.

- Barınak bilgisi
- Temel bilgiler
- Hayvan açıklaması
- Bakım ihtiyaçları
- Fotoğraf yönetimi
- Kaydetme butonu

İçeriği dikey kaydırılabilir yap.

Bölümleri beyaz yüzeyli, yuvarlatılmış
kartlarla birbirinden ayır.

Bölüm başlıklarında uygun yeşil Material
simgeleri kullan.

5. Barınak bilgisi

Seçili barınağın adını ve şehrini göster.

Açık yeşil arka plan ve barınak simgesi kullan.

Barınak bilgisini salt okunur göster.

Düzenleme sırasında hayvanın başka bir
barınağa taşınmasına izin verme.

6. Temel bilgiler

Aşağıdaki form alanlarını oluştur.

Hayvan adı

- AppTextField kullan.
- Zorunlu alan olsun.
- Pati simgesi kullan.
- Boşluklardan oluşan değerleri reddet.

Hayvan türü

- Açılır seçim alanı kullan.
- Türleri veritabanından getir.
- Seçimi zorunlu tut.

Hayvan ırkı

- Açılır seçim alanı kullan.
- Tür seçilmeden pasif olsun.
- Yalnızca seçilen türe ait ırkları göster.
- Bilinmiyor seçeneğini destekle.
- Irk seçilmediğinde null değerini kullan.

Cinsiyet

- Dişi ve Erkek seçeneklerini göster.
- Uygun cinsiyet simgelerini kullan.
- Tekli seçim uygula.
- Veritabanına female veya male gönder.

Doğum tarihi

- Tarih seçim penceresi kullan.
- Gelecekteki tarihleri engelle.
- Tarih seçimini isteğe bağlı bırak.
- Tarihi gün, ay ve yıl biçiminde göster.
- Seçilen tarihi temizleme işlemini destekle.

Tarih seçildiğinde AnimalAgeHelper ile
hesaplanan yaşı bilgilendirme amacıyla göster.

Hayvan durumu

Yeni hayvanlarda Yuva arıyor bilgisini göster.

Düzenleme modunda mevcut durumu salt okunur
göster.

Durum değişikliklerini ilgili iş süreçlerine bırak.

7. Hayvan açıklaması

Çok satırlı metin giriş alanı oluştur.

- Minimum 4 satır
- Maksimum 8 görünür satır
- İsteğe bağlı alan
- Açıklama simgesi

İpucu metni

Hayvanın karakteri, alışkanlıkları ve özel
durumları hakkında bilgi veriniz.

Boş açıklamaları null olarak kaydet.

8. Bakım ihtiyaçları

AnimalNeedsForm isimli ortak bileşen oluştur.

Aşağıdaki özellikleri kullanıcı dostu
seçim alanlarıyla göster.

- Apartman yaşamına uygun
- Bahçeye ihtiyaç duyuyor
- Çocuklarla uyumlu
- Diğer hayvanlarla uyumlu
- Deneyimli bir sahibe ihtiyaç duyuyor

Her özellik için uygun simge, açıklayıcı
metin ve SwitchListTile kullan.

Seçimleri mevcut AnimalNeed modeliyle eşleştir.

Günlük bakım süresi için sayısal giriş
alanı oluştur.

Alan etiketi

Günlük bakım süresi (dakika)

- Tam sayı girişi
- Minimum değer 0
- Maksimum değer 1440
- Zorunlu alan

Geçersiz değerlerde aşağıdaki mesajı göster.

Bakım süresi 0 ile 1440 dakika arasında olmalıdır.

Mevcut animal_needs tablosundaki bütün
zorunlu alanların gönderilmesini sağla.

9. Fotoğraf yönetimi

Hayvan fotoğrafları için ayrı bir bölüm ayır.

Yeni hayvan kaydında fotoğrafların kayıt
sonrasında eklenebileceğini belirt.

Düzenleme ekranında mevcut hayvanın
fotoğraflarının yönetilebilmesini destekle.

Fotoğraf yükleme ve Storage işlemlerini
P-6.10 aşamasına bırak.

Sahte fotoğraf yükleme işlemi gerçekleştirme.

10. Form doğrulamaları

AnimalValidators sınıfını yeniden kullan.

Aşağıdaki durumları kontrol et.

- Eksik hayvan adı
- Seçilmemiş hayvan türü
- Tür ve ırk uyumsuzluğu
- Seçilmemiş cinsiyet
- Gelecekteki doğum tarihi
- Geçersiz bakım süresi
- Eksik barınak bilgisi
- Yetkisiz işlem
- Barınak kapasitesinin dolu olması

Gerekli yeni doğrulama metotlarını
AnimalValidators içerisine ekle.

Kapasite kontrolünü yeni kayıt sırasında uygula.

Barınak dolu olduğunda mevcut hayvanların
bilgilerinin düzenlenmesini engelleme.

11. Kaydetme işlemi

Mevcut PrimaryButton bileşenini kullan.

Ekleme modunda

Hayvanı Kaydet

Düzenleme modunda

Değişiklikleri Kaydet

Kaydetme sırasında

- Formu doğrula.
- Klavyeyi kapat.
- Kaydetme butonunu pasif yap.
- Yüklenme göstergesi göster.
- Tekrar gönderimi engelle.

Başarılı ekleme mesajı

Hayvan kaydı başarıyla oluşturuldu.

Başarılı güncelleme mesajı

Hayvan bilgileri başarıyla güncellendi.

İşlem tamamlandığında yönetim ekranına
başarılı işlem sonucunu ve hayvan kimliğini döndür.

Hayvan listesini ve kapasite bilgilerini yenile.

Düzenleme sonrasında ilgili detay ekranındaki
bilgilerin güncellenmesini sağla.

Başarısız işlemde girilen form bilgilerini koru.

12. Kaydedilmemiş değişiklikler

Formda değişiklik yapılmışsa geri dönüş
işleminde PopScope kullanarak onay penceresi aç.

Başlık

Kaydedilmemiş değişiklikler

Açıklama

Yaptığınız değişiklikler kaybolacak.
Çıkmak istediğinize emin misiniz?

Butonlar

- Vazgeç
- Çık

Formda değişiklik yapılmamışsa doğrudan
geri dönüşe izin ver.

13. Hayvan yönetimi ekranı entegrasyonu

P-6.8 aşamasındaki Hayvan Ekle butonunu
AnimalFormScreen ekranına bağla.

İşlem menüsündeki Düzenle seçeneğinden
ilgili hayvan kimliğiyle formu aç.

Bakım İhtiyaçlarını Düzenle seçeneğinde
aynı formun bakım bölümüne yönlendir.

Başarılı kayıt sonrasında mevcut barınak
seçimini koru.

14. Testler

Aşağıdaki test dosyalarını oluştur.

- test/animal_form_provider_test.dart
- test/animal_form_screen_test.dart
- test/animal_needs_form_test.dart

Aşağıdaki senaryoları doğrula.

- Ekleme modunun başlangıç durumu
- Düzenleme modunda mevcut verilerin yüklenmesi
- Hayvan türü seçimi
- Türe bağlı ırkların yüklenmesi
- Tür değişiminde ırkın temizlenmesi
- Geçerli ve geçersiz doğum tarihleri
- Otomatik yaş hesaplama
- Zorunlu alan kontrolleri
- Bakım ihtiyaçlarının güncellenmesi
- Günlük bakım süresinin sınır değerleri
- Başarılı hayvan ekleme
- Başarılı hayvan güncelleme
- Dolu barınakta yeni kayıt engeli
- Dolu barınakta mevcut kaydın düzenlenmesi
- Yetkisiz işlem hatası
- Tekrarlanan kaydetme işleminin engellenmesi
- Hata sonrasında form bilgilerinin korunması
- Kaydedilmemiş değişiklik uyarısı
- Yönetim ekranına geri dönüş

Transaction, kapasite ve gerçek veritabanı
yetkilendirme kontrollerini entegrasyon
testleri kapsamında ayrıca doğrula.
```
### P-6.10 – Hayvan fotoğrafları ve Storage yönetimi

```text
Barınak yöneticilerinin hayvan fotoğraflarını
yükleyebilmesini, görüntüleyebilmesini, ana fotoğraf
seçebilmesini ve silebilmesini sağla.

Dosyalar

- lib/screens/animals/animal_photos_screen.dart
- lib/providers/animal_photo_provider.dart
- lib/repositories/animal_photo_repository.dart
- lib/widgets/animal_photo_url_builder.dart
- supabase/sql/06_animal_storage_policies.sql

Mevcut AnimalPhoto modelini ve animal_photos
tablosunu kullan.

1. Supabase Storage yapılandırması

Hayvan fotoğrafları için ayrı bir bucket tanımla.

- Bucket adı animal-photos
- Erişim Private
- Maksimum dosya boyutu 5 MB
- İzin verilen MIME türleri image/jpeg ve image/png

Bucket oluşturma adımlarını belgele.

Dosya yolu düzeni

shelterId/animalId/benzersizDosyaAdi.jpg

Dosya uzantısını gerçek görsel türüne göre belirle.

Dosya adlarında UUID kullan.
Mevcut dosyaların üzerine yazma.

animal_photos tablosundaki photo_path alanında
yalnızca Storage dosya yolunu sakla.

Geçici erişim adreslerini veritabanına kaydetme.

2. Storage erişim politikaları

storage.objects üzerinde gerekli erişim
politikalarını oluştur.

- Oturum açmış kullanıcılar yalnızca görüntüleme
  yetkisine sahip oldukları hayvanların kayıtlı
  fotoğraflarına erişebilsin.
- Yalnızca ilgili barınağın yöneticisi fotoğraf
  yükleyebilsin ve silebilsin.
- Dosya yolundaki barınak ve hayvan kimliklerinin
  gerçek veritabanı kayıtlarıyla eşleşmesini doğrula.
- Başka barınağa ait dosyaların değiştirilmesini
  engelle.

Mevcut avatars politikalarını değiştirme.

3. Repository işlemleri

AnimalPhotoRepository içerisinde aşağıdaki
metotları oluştur.

- getAnimalPhotos
- uploadPhoto
- getPhotoUrl
- getPhotoUrls
- setPrimaryPhoto
- deletePhoto
- validatePhoto

Mevcut AnimalRepository içerisindeki fotoğraf
sorgularını gereksiz yere tekrarlama.

Görselleri private bucket üzerinden süreli
imzalı URL kullanarak görüntüle.

Birden fazla fotoğraf için toplu imzalı URL
oluşturmayı destekle.

Süresi dolan adreslerin yenilenmesini sağla.
AnimalPhotoUrlBuilder isimli ortak bir bileşen
oluştur.

Fotoğraf yollarını tekrar etmeyecek şekilde
topla ve toplu imzalı URL oluştur.

Her hayvan kartı için ayrı Storage isteği
gönderme.

İmzalı URL geçerlilik süresi 60 dakika olsun.
Bağlantıları 55 dakika sonra yenile.

Başarısız veya eksik URL isteklerini
1 dakika sonra tekrar dene.

Eski asenkron isteklerin güncel verileri
değiştirmesini engelle.

Widget kapatıldığında zamanlayıcıları temizle.

Fotoğraf yüklenemediğinde varsayılan pati
simgesini göster.
4. Fotoğraf yükleme

Mevcut image_picker bağımlılığını kullan.

Galeriden fotoğraf seçimini destekle.

Yüklemeden önce

- Dosya boyutunu kontrol et.
- Gerçek dosya biçimini doğrula.
- Boş ve geçersiz dosyaları reddet.

İlk yüklenen fotoğraf ana fotoğraf olsun.

Sonraki fotoğraflar varsayılan olarak ana
fotoğraf olmasın.

Storage yüklemesi başarılı ancak veritabanı
kaydı başarısız olursa yüklenen dosyayı
temizlemeyi dene.

Temizleme başarısızlığını ayrıca yönet.

5. Ana fotoğraf yönetimi

Her hayvan için en fazla bir ana fotoğraf
bulunmasını sağla.

Mevcut veritabanı bütünlük kurallarını koru.

Ana fotoğraf değişikliğini PostgreSQL
fonksiyonu üzerinden tek transaction
içerisinde gerçekleştir.

İlgili hayvan ve fotoğrafın eşleşmesini,
yönetim yetkisini ve eş zamanlı değişiklikleri
kontrol et.

Ana fotoğraf silindiğinde kalan fotoğraflardan
birini deterministik olarak ana fotoğraf seç.

Fotoğraf kalmadığında varsayılan pati
görünümünü kullan.

6. Durum yönetimi

ChangeNotifier tabanlı AnimalPhotoProvider oluştur.

Aşağıdaki durumları yönet.

- Hayvan fotoğrafları
- Seçilen fotoğraf
- Fotoğraf önizlemesi
- Ana fotoğraf
- Yükleme ve silme durumları
- Hata mesajları

Aynı işlemin tekrar gönderilmesini engelle.

İşlem tamamlandığında fotoğraf listesini yenile.

7. Fotoğraf yönetimi ekranı

AnimalPhotosScreen başlığı

Hayvan Fotoğrafları

Üst bölümde hayvan adı ve fotoğraf yükleme
butonu bulunsun.
Üst bilgi kartında hayvanın ana fotoğrafını,
adını ve toplam fotoğraf sayısını göster.

Ana fotoğraf bulunmadığında pati simgesi kullan.

Ana fotoğraf değiştirildiğinde üst bilgi
kartını da güncelle.

Fotoğrafları telefonlarda iki sütunlu
kart düzeninde göster.

- Kare fotoğraf alanı
- BoxFit.cover
- Köşe yarıçapı 16
- Kartlar arası boşluk 12

Ana fotoğrafın sol üst köşesinde yeşil
Ana Fotoğraf etiketi göster.

Sağ üst köşede işlem menüsü oluştur.

- Fotoğrafı Görüntüle
- Ana Fotoğraf Yap
- Fotoğrafı Sil

Fotoğrafa dokunulduğunda mevcut tam ekran
galeri bileşenini kullan.

Seçilen yeni fotoğrafı yüklemeden önce
önizleme ekranında göster.

Kullanıcı yüklemeyi onaylayabilsin veya
iptal edebilsin.

8. Fotoğraf silme

Silme işleminden önce onay penceresi göster.

Bu fotoğrafı silmek istediğinize emin misiniz?

Butonlar

- Vazgeç
- Sil

Storage dosyası ile veritabanı kaydının
tutarlılığını koru.

Kısmi başarısızlıklarda tekrar deneme ve
temizleme mekanizması uygula.

İşlem tamamlanmadan başarı mesajı gösterme.

9. Ekran entegrasyonu

Aşağıdaki ekranlarla fotoğraf yönetimini
bütünleştir.

- Hayvan ekleme ve düzenleme
- Hayvan yönetimi
- Hayvan detay
- Ana sayfa
- Hayvan keşfet

Yeni hayvan kaydı oluşturulduktan sonra
fotoğraf ekleme seçeneği sun.

Ana fotoğraf değiştirildiğinde ilgili
ekranlardaki fotoğrafları güncelle.
Hayvan düzenleme formunun Fotoğraflar
bölümünde Fotoğrafları Yönet butonu göster.

Bu buton üzerinden mevcut hayvanın
AnimalPhotosScreen ekranını aç.

Fotoğraf yönetiminden geri dönüldüğünde
değişiklik yapılmışsa yönetim listesini yenile.

AnimalPhotoRepository nesnesini constructor
üzerinden ilgili ekranlara aktar.

Ana sayfa ve Keşfet ekranlarında ortak
AnimalPhotoUrlBuilder bileşenini kullan.

Hayvan yönetimi kartlarında ana fotoğrafı,
hayvan detay ekranında bütün fotoğrafları
göster.

Fotoğraf adreslerini mevcut imageUrlBuilder
bağlantıları üzerinden kartlara aktar.
10. Testler

Aşağıdaki dosyaları oluştur.

- test/animal_photo_repository_test.dart
- test/animal_photo_provider_test.dart
- test/animal_photos_screen_test.dart

Test senaryoları

- Geçerli JPEG ve PNG dosyaları
- Geçersiz dosya biçimi
- Dosya boyutu sınırı
- Fotoğraf seçiminin iptal edilmesi
- Fotoğraf önizlemesi
- Başarılı yükleme
- İlk fotoğrafın ana fotoğraf olması
- Ana fotoğraf değiştirme
- Fotoğraf silme ve iptal
- Son fotoğrafın silinmesi
- İmzalı URL oluşturma ve yenileme
- Yetkisiz işlem hatası
- Bağlantı hatası
- Kısmi başarısızlık ve dosya temizliği
- Tekrarlanan işlemlerin engellenmesi
- Ekranlar arası fotoğraf güncelliği

Gerçek Storage ve RLS kontrollerini
entegrasyon testlerinde ayrıca doğrula.

11. Fotoğrafların ekranlar arası tutarlılığı

Ana fotoğraf aşağıdaki bütün ekranlarda
aynı şekilde görüntülenmelidir.

- Kullanıcı ana sayfası
- Hayvan keşfet ekranı
- Hayvan yönetimi ekranı
- Hayvan detay ekranı
- Fotoğraf yönetimi ekranı

Hayvan listeleme sorgularına aşağıdaki
ilişkisel verileri dahil et.

animal_photos(id, photo_path, is_primary)

Fotoğrafı olmayan hayvanların listeleme
sonuçlarından çıkarılmasını engelle.

Ana fotoğraf belirleme sırası

1. is_primary değeri true olan fotoğrafı seç.
2. Ana fotoğraf işaretlenmemiş ancak fotoğraf
   mevcutsa kimlik sırasına göre ilk geçerli
   fotoğrafı geçici olarak göster.
3. Hiç fotoğraf yoksa varsayılan pati
   simgesini göster.

Private Storage nedeniyle photo_path değerini
doğrudan Image.network içerisinde kullanma.

AnimalPhotoRepository üzerinden imzalı
URL oluştur ve ilgili karta aktar.

Listeleme sırasında toplu imzalı URL oluştur.
Sonuçları dosya yollarına göre eşleştir.
Liste sırasına güvenme.

Aşağıdaki işlemlerden sonra fotoğrafların
güncelliğini yeniden kontrol et.

- Fotoğraf yükleme
- Fotoğraf silme
- Ana fotoğraf değiştirme
- Filtreleme
- Arama
- Sayfalama
- Detay ekranından geri dönme

Eski asenkron isteklerin güncel sonuçları
ezmesini engelle.

İmzalı URL oluşturma hatalarını sessizce
yok sayma. Yeniden deneme mekanizması oluştur.

12. PostgreSQL fonksiyon sözleşmeleri

Aşağıdaki fonksiyon adlarını, parametrelerini
ve dönüş tiplerini Flutter ve SQL tarafında
aynı şekilde kullan.

add_animal_photo(
    p_animal_id UUID,
    p_photo_path TEXT
) RETURNS UUID

set_primary_animal_photo(
    p_animal_id UUID,
    p_photo_id UUID
) RETURNS VOID

delete_animal_photo(
    p_animal_id UUID,
    p_photo_id UUID
) RETURNS TEXT

Fotoğraf kayıt işlemlerini bu RPC fonksiyonları
üzerinden gerçekleştir.

Silme fonksiyonu kaldırılan fotoğrafın
Storage dosya yolunu döndürmelidir.

Storage temizliği başarısız olduğunda dosya
yolunu yeniden denemek üzere koru.

13. Ek kabul kriterleri

- Detay ekranında görünen ana fotoğraf
  liste kartlarında da görüntülenmelidir.
- Filtreleme sonrasında fotoğraf kaybolmamalıdır.
- Ana fotoğraf değişikliği uygulama yeniden
  başlatılmadan ilgili ekranlara yansımalıdır.
- Son fotoğraf silindiğinde varsayılan
  pati simgesi gösterilmelidir.
- Bu davranışlar widget ve entegrasyon
  testleriyle doğrulanmalıdır.

```
### P-6.11 – Hayvan silme ve veri bütünlüğü

```text
FR-09 gereksinimini gerçekleştir.

Barınak yöneticilerinin yalnızca yetkili oldukları
barınaklardaki uygun hayvan kayıtlarını
silebilmesini sağla.

Dosyalar

- supabase/sql/07_animal_deletion.sql
- lib/widgets/animal_delete_dialog.dart

Mevcut AnimalRepository, AnimalManagementProvider
ve AnimalManagementScreen sınıflarını genişlet.

1. Veritabanı kontrolleri

Mevcut yabancı anahtar ilişkilerini ve RLS
politikalarını incele.

Aşağıdaki tablolarla ilişkili kaydı bulunan
hayvanların silinmesini engelle.

- adoption_applications
- adoptions
- health_records
- vaccination_records
- tasks

Sahiplendirilmiş hayvanların silinmesine
izin verme.

Mevcut ON DELETE CASCADE davranışlarını
aşağıdaki tablolar için koru.

- animal_photos
- animal_needs
- favorites

İlişkili geçmiş kayıtlarını silerek veya
yabancı anahtarları kaldırarak silme işlemine
izin verme.

2. PostgreSQL silme fonksiyonu

delete_animal isimli PostgreSQL fonksiyonu
oluştur.

Parametre olarak hayvan UUID değerini al.

Aşağıdaki kontrolleri gerçekleştir.

- Aktif kullanıcı oturumu
- Hayvan kaydının varlığı
- Kullanıcının shelter_manager rolü
- İlgili barınağın yönetim yetkisi
- Hayvanın mevcut durumu
- Silmeyi engelleyen ilişkili kayıtlar

Kontrolleri ve silme işlemini tek transaction
içerisinde gerçekleştir.

Mevcut yabancı anahtar kısıtlamalarını koru.

Eş zamanlı işlemlerde veri bütünlüğünü sağla.

Gerekli DELETE yetkisini ve yalnızca ilgili
barınak yöneticisini kapsayan DELETE politikasını
tanımla.

SECURITY INVOKER kullan.

Fonksiyon dışındaki doğrudan silme işlemlerinde
de iş kurallarının atlanmasını engelle.

Gerekli kontrolleri trigger ve veritabanı
kısıtlamalarıyla destekle.

Silinen kayıt sayısını kontrol et.

Gerçekten silinmeyen bir kayıt için başarı
sonucu döndürme.

3. Fotoğrafların yönetilmesi

Storage dosyalarının sahipsiz kalmasını önle.

Fotoğrafı bulunan hayvanların silinmesinden
önce fotoğrafların yönetilmesini zorunlu tut.

Kullanıcıya aşağıdaki mesajı göster.

Bu hayvanın kayıtlı fotoğrafları bulunmaktadır.
Öncelikle fotoğrafları kaldırınız.

Fotoğraf yönetimi ekranına geçiş seçeneği sun.

Fotoğraf kayıtlarının bulunmadığını silme
işlemi sırasında sunucu tarafında tekrar doğrula.

Fotoğraflar kaldırılmadan önce diğer silme
engellerini kontrol et.

4. Repository ve durum yönetimi

AnimalRepository içerisine aşağıdaki
metotları ekle.

- checkAnimalDeletion
- deleteAnimal

Ön kontrol ile silme işlemini birbirinden ayır.

Ön kontrol başarılı olsa bile gerçek silme
işleminde sunucu kontrollerini tekrarla.

AnimalManagementProvider içerisinde aşağıdaki
durumları yönet.

- Silinmek istenen hayvan
- Silme uygunluğu
- Silme işleminin devam etmesi
- Hata mesajı

Aynı hayvan için tekrarlanan silme
isteklerini engelle.

5. Silme onay penceresi

AnimalDeleteDialog bileşenini oluştur.

Hayvan yönetimi ekranındaki Sil seçeneğini
bu bileşene bağla.

Onay penceresi özellikleri

- Beyaz arka plan
- Köşe yarıçapı 24
- Kırmızı uyarı simgesi
- Hayvan adı
- Açıklayıcı uyarı mesajı

Başlık

Hayvan kaydını sil

Açıklama

Tarçın isimli hayvanın kaydını silmek
istediğinize emin misiniz?

Bu işlem geri alınamaz.

Hayvan adını mevcut kayıttan al.

Butonlar

- Vazgeç
- Sil

Vazgeç butonunda mevcut SecondaryButton
tasarımını kullan.

Sil butonunda AppColors.error kullan.

Kullanıcı açıkça onay vermeden silme işlemi
gerçekleştirme.

İşlem devam ederken tekrar basılmasını engelle.

6. Başarılı silme işlemi

Aşağıdaki mesajı göster.

Hayvan kaydı başarıyla silindi.

Yönetim listesini ve barınak kapasitesini yenile.

Mevcut arama ve filtreleri koru.

Silinen hayvanın ana sayfa ve keşfet
listelerinde görüntülenmesini engelle.

İlgili önbellekleri geçersiz kıl.

7. Hata yönetimi

Yetkisiz işlem

Bu hayvanı silme yetkiniz bulunmamaktadır.

İlişkili kayıt bulunması

Bu hayvana ait ilişkili kayıtlar bulunduğu
için silme işlemi gerçekleştirilemez.

Sahiplendirilmiş hayvan

Sahiplendirilmiş hayvan kayıtları silinemez.

Kayıt bulunamaması

Hayvan kaydı bulunamadı.

Bağlantı hatası

Silme işlemi gerçekleştirilemedi.
Lütfen tekrar deneyiniz.

Başarısız işlemde mevcut listeyi koru.

8. Testler

Aşağıdaki test dosyalarını oluştur.

- test/animal_deletion_test.dart
- test/animal_delete_dialog_test.dart

Test senaryoları

- Başarılı silme
- Onay verilmeden silmenin engellenmesi
- Vazgeç butonunun çalışması
- Yetkisiz kullanıcının engellenmesi
- Başka barınağa ait hayvanın korunması
- Sahiplendirilmiş hayvanın korunması
- Sağlık kaydı bulunan hayvanın korunması
- Aşı kaydı bulunan hayvanın korunması
- Başvurusu bulunan hayvanın korunması
- Görev kaydı bulunan hayvanın korunması
- Fotoğrafı bulunan hayvanın korunması
- Tekrarlanan silme isteğinin engellenmesi
- Başarılı silme sonrasında listenin yenilenmesi
- Barınak kapasitesinin güncellenmesi
- Hata sonrasında mevcut listenin korunması

Gerçek yabancı anahtar, transaction ve
yetkilendirme kontrollerini entegrasyon
testlerinde ayrıca doğrula.

PostgreSQL ve Flutter silme sözleşmeleri

Silme uygunluğu kontrolü için aşağıdaki
fonksiyonu oluştur.

public.check_animal_deletion(
    p_animal_id UUID
) RETURNS TEXT

Fonksiyon aşağıdaki metin değerlerinden
yalnızca birini döndürmelidir.

- allowed
- unauthorized
- not_found
- adopted
- has_history
- has_photos

Flutter tarafında sonucu String olarak işle.
JSON, Map veya JSONB dönüş değeri bekleme.

AnimalDeletionStatus enum sınıfını oluştur.

Dönüş değerlerini aşağıdaki şekilde eşleştir.

- allowed → allowed
- unauthorized → unauthorized
- not_found → notFound
- adopted → adopted
- has_history → hasHistory
- has_photos → hasPhotos

Silme kontrol sırası

1. Aktif kullanıcı oturumu
2. Hayvan kaydının varlığı
3. İlgili barınakta yönetici yetkisi
4. Sahiplendirilme durumu
5. İlişkili geçmiş kayıtları
6. Kayıtlı fotoğraflar
7. Silme uygunluğu

Fotoğraflı hayvanlarda kullanıcıyı fotoğraf
yönetimi ekranına yönlendirme seçeneği sun.

Fotoğraflar kaldırıldığında silme uygunluğunu
yeniden kontrol et.

Fotoğrafı olmayan ve diğer silme koşullarını
sağlayan hayvanların silinmesine izin ver.

Gerçek silme işlemi için aşağıdaki
fonksiyonu oluştur.

public.delete_animal(
    p_animal_id UUID
) RETURNS BOOLEAN

Başarılı silme işleminde true döndür.

Flutter tarafında yalnızca true sonucunu
başarılı işlem olarak kabul et.

false, null veya beklenmeyen sonuçlarda
başarı mesajı gösterme.

Silme fonksiyonu bütün yetki ve veri bütünlüğü
kontrollerini işlem içerisinde tekrar yapmalıdır.

Aşağıdaki PostgreSQL hata kodlarını ve
mesajlarını kullanıcı dostu Türkçe
açıklamalara dönüştür.

- 42501
- 23503
- ANIMAL_DELETE_UNAUTHORIZED
- ANIMAL_NOT_FOUND
- ANIMAL_ALREADY_ADOPTED
- ANIMAL_HAS_HISTORY
- ANIMAL_HAS_PHOTOS

Başarılı silme işleminden sonra

- Hayvan listesini yenile.
- Toplam sonuç sayısını güncelle.
- Barınak doluluk bilgisini yenile.
- Boş kapasite bilgisini güncelle.
- Mevcut arama ve filtreleri koru.

Silme işlemi başarısız olduğunda hayvanı
listeden kaldırma.

Ek kabul kriterleri

- Fotoğrafsız ve uygun hayvan silinebilmelidir.
- Fotoğraflı hayvanda açıklayıcı uyarı gösterilmelidir.
- Sahiplendirilmiş hayvan silinememelidir.
- Geçmiş kaydı bulunan hayvan silinememelidir.
- Başka barınağın hayvanı silinememelidir.
- Vazgeç seçeneğinde silme isteği gönderilmemelidir.
- Aynı silme işlemi iki kez gönderilmemelidir.

```
### P-6.12 – Hayvan yönetimi entegrasyon ve doğrulama testleri

```text
P-6.1 ile P-6.11 arasında geliştirilen bütün
özelliklerin birlikte çalışmasını doğrula.

Mevcut testleri incele ve eksik senaryoları tamamla.

Aynı davranışı gereksiz yere tekrar test etme.

1. Gereksinim kontrolü

Aşağıdaki gereksinimlerin karşılandığını doğrula.

- FR-07 Hayvan ekleme
- FR-08 Hayvan güncelleme
- FR-09 Hayvan silme
- FR-10 Hayvan listeleme
- FR-11 Arama ve filtreleme
- FR-12 Hayvan detaylarını görüntüleme

İlgili test senaryolarını docs/08-test-plani.md
dosyasından incele.

- TC-07
- TC-08
- TC-09
- TC-10
- TC-11
- TC-32

Her gereksinimin hangi testlerle doğrulandığını
belirle.

2. Kullanıcı akışı testleri

Aşağıdaki işlemlerin birlikte çalışmasını doğrula.

- Kullanıcı girişi
- Ana sayfanın açılması
- Son eklenen hayvanların görüntülenmesi
- Kategori seçimi
- Keşfet ekranına geçiş
- Hayvan arama
- Birleşik filtrelerin uygulanması
- Filtrelerin temizlenmesi
- Hayvan detay ekranına geçiş
- Fotoğraf galerisinin görüntülenmesi
- Önceki ekrana geri dönüş
- Filtre ve kaydırma durumunun korunması
- Profil ekranına erişim
- Oturum kapatma

3. Barınak yöneticisi akışı

- Yönetici girişi
- Yetkili olunan barınağın görüntülenmesi
- Barınak kapasitesinin kontrolü
- Hayvan kaydı oluşturma
- Bakım bilgilerinin kaydedilmesi
- Fotoğraf yükleme
- Ana fotoğraf seçme
- Hayvan bilgilerinin güncellenmesi
- Güncel bilgilerin listelere yansıması
- Fotoğrafların kaldırılması
- Uygun hayvan kaydının silinmesi
- Kapasite bilgilerinin yenilenmesi

4. Yetkilendirme ve veri bütünlüğü

Aşağıdaki kontroller için gerçek Supabase
entegrasyon testleri veya uygulanabilir SQL
test senaryoları hazırla.

- Standart kullanıcı hayvan ekleyemez.
- Gönüllü hayvan silemez.
- Veteriner yönetici yetkisi kazanamaz.
- Yönetici başka barınağın kayıtlarını değiştiremez.
- Yetkisiz kullanıcı fotoğraf yükleyemez.
- Barınak kapasitesi aşılamaz.
- Gelecekteki doğum tarihi kabul edilmez.
- Tür ve ırk uyumsuzluğu engellenir.
- Aynı hayvanın birden fazla ana fotoğrafı olamaz.
- İlişkili geçmiş kayıtları bulunan hayvan silinemez.
- Sahiplendirilen hayvanlar keşfet ekranında görünmez.
- Başarısız transaction kısmi kayıt bırakmaz.

RLS kontrollerini gerçek kullanıcı yetkileriyle
doğrula.

Yönetici ayrıcalıklı bağlantı ile gerçekleştirilen
sorguları normal kullanıcı yetkilendirme testi
olarak kabul etme.

5. Entegrasyon testleri

Gerektiğinde aşağıdaki dosyaları oluştur.

- integration_test/animal_explore_flow_test.dart
- integration_test/animal_management_flow_test.dart
- supabase/tests/animal_management_test.sql
- supabase/tests/animal_authorization_test.sql
Flutter SDK içerisindeki integration_test
paketini kullan.

Gerçek veritabanı gerektiren testleri bağımsız
ve güvenli bir test ortamında çalıştırılabilecek
şekilde hazırla.

Üretim verilerini değiştirme veya silme.

Test kullanıcı bilgilerini ve gizli anahtarları
kaynak koduna ekleme.

Test sonunda yalnızca test için oluşturulan
kayıtları temizle.

Gerekli test ortamı bulunmuyorsa çalıştırılamayan
testleri açıkça belirt.

6. Arayüz doğrulaması

Aşağıdaki ekranları kontrol et.

- S-03 Ana Sayfa
- S-04 Hayvan Keşfet
- S-05 Hayvan Detay
- S-18 Hayvan Yönetimi
- Hayvan ekleme ve düzenleme formu
- Fotoğraf yönetimi ekranı
- Filtreleme paneli

Kontrol edilecek özellikler

- Tema ve renk tutarlılığı
- Kart ve buton yerleşimleri
- Küçük ekran uyumluluğu
- Büyütülmüş yazı boyutları
- Klavye açıldığında ekran davranışı
- Yüklenme göstergeleri
- Boş veri görünümleri
- Hata mesajları
- Geri dönüş işlemleri

7. Regresyon testleri

Önceki geliştirme aşamalarındaki aşağıdaki
özelliklerin çalışmaya devam ettiğini doğrula.

- Veri modelleri
- Form doğrulamaları
- Ortak arayüz bileşenleri
- Kullanıcı kaydı
- Giriş ve çıkış
- Profil güncelleme
- Profil fotoğrafı yönetimi
- Oturum kalıcılığı
- Rol bazlı yönlendirme

Önceki testleri silme veya zayıflatma.

8. Kod kalitesi

- Gereksiz importları kaldır.
- Tekrarlanan kodları kontrol et.
- Kullanılmayan değişkenleri kaldır.
- Controller ve Timer yaşam döngülerini kontrol et.
- Gereksiz veritabanı sorgularını önle.
- Repository ve provider sorumluluklarını koru.
- Mevcut proje mimarisini değiştirme.

Aşağıdaki komutları çalıştır.

flutter analyze

flutter test

Uygun cihaz ve test ortamı mevcutsa
entegrasyon testlerini ayrıca çalıştır.

9. Sonuç raporu

Aşağıdaki bilgileri ayrı ayrı bildir.

- Oluşturulan dosyalar
- Güncellenen dosyalar
- Oluşturulan SQL dosyaları
- Analiz sonuçları
- Başarılı birim testleri
- Başarılı widget testleri
- Başarısız testler
- Çalıştırılan entegrasyon testleri
- Çalıştırılamayan testler
- Manuel kontrol gerektiren işlemler
- Supabase üzerinde uygulanması gereken işlemler
- Henüz tamamlanmayan özellikler

Çalıştırılmayan testleri başarılı gösterme.

Sabit bir test sayısına ulaşmak amacıyla
gereksiz test oluşturma.

Git commit veya git push işlemi gerçekleştirme.

Ek test ve doğrulama gereksinimleri

Bütün test dosyaları çalıştırılabilir test
senaryoları içermelidir.

Aşağıdaki uygulamalardan kaçın.

- Boş test fonksiyonları
- Koşulsuz skip: true kullanımı
- Yalnızca yorum satırlarından oluşan testler
- Gerçek davranışı doğrulamayan assertion ifadeleri
- Test başarısı için mevcut kontrollerin kaldırılması

1. Hayvan yönetimi entegrasyon testi

integration_test/animal_management_flow_test.dart

Aşağıdaki kullanıcı akışlarını doğrula.

- Yönetici ekranının açılması
- Hayvan listesinin görüntülenmesi
- Hayvan ekleme formunun açılması
- Zorunlu alan kontrolleri
- Geçerli hayvan kaydı oluşturulması
- Hayvan bilgilerinin güncellenmesi
- Listeye değişikliklerin yansıması
- Silme onayının iptal edilmesi
- Uygun hayvan kaydının silinmesi
- Doluluk bilgilerinin güncellenmesi

2. Kullanıcı keşfet entegrasyon testi

integration_test/animal_explore_flow_test.dart

Aşağıdaki kullanıcı akışlarını doğrula.

- Ana sayfanın yüklenmesi
- Keşfet ekranına geçiş
- Hayvan adına göre arama
- Kategori seçimi
- Filtre uygulama ve temizleme
- Hayvan detay ekranına geçiş
- Geri dönüşte liste durumunun korunması
- Sahiplendirilmiş hayvanların gösterilmemesi

3. Fotoğraf tutarlılığı testleri

- Ana fotoğrafın liste kartında görüntülenmesi
- Detay ekranı ve kart fotoğrafının eşleşmesi
- Filtreleme sonrası fotoğrafın korunması
- Ana fotoğraf değişikliğinin ekranlara yansıması
- Son fotoğraf silindiğinde pati simgesinin gösterilmesi
- İmzalı URL süresinin dolması ve yenilenmesi

4. Veritabanı doğrulama testleri

supabase/tests/animal_management_test.sql

supabase/tests/animal_authorization_test.sql

SQL dosyaları çalıştırılabilir sorgular,
beklenen sonuçlar ve başarısızlık kontrolleri
içermelidir.

Yönetici, standart kullanıcı, gönüllü ve
veteriner yetkilerini doğrula.

Başka barınağa ait kayıtların değiştirilmesini,
yetkisiz silme işlemlerini ve yetkisiz fotoğraf
işlemlerini test et.

RLS kontrollerini ilgili kullanıcı oturumu
ve rolü üzerinden gerçekleştir.

5. Test ortamı ve raporlama

Flutter entegrasyon testlerinde kontrollü
test verileri ve sahte repository sınıfları
kullanılabilir.

Gerçek Supabase, Storage ve RLS doğrulamalarını
ayrı test ortamında gerçekleştir.

Üretim verilerini değiştirme.

Test kullanıcı bilgilerini ve gizli anahtarları
kaynak kod içerisine ekleme.

Çalıştırılamayan testleri gerekçeleriyle raporla.
Çalıştırılmayan testleri başarılı olarak gösterme.

Aşağıdaki kontrolleri gerçekleştir.

flutter analyze
flutter test
flutter test integration_test/animal_management_flow_test.dart
flutter test integration_test/animal_explore_flow_test.dart
git diff --check

Her komutun gerçek sonucunu ayrı ayrı raporla.

```

## Kabul Kriterleri

- Kullanıcılar uygun hayvanları listeleyebilmelidir.
- Hayvan arama ve filtreleme işlemleri çalışmalıdır.
- Hayvan detayları görüntülenebilmelidir.
- Fotoğraf galerisi kullanılabilmelidir.
- Yönetici kendi barınağına hayvan ekleyebilmelidir.
- Hayvan bilgileri güncellenebilmelidir.
- Bakım ihtiyaçları yönetilebilmelidir.
- Hayvan fotoğrafları yönetilebilmelidir.
- Uygun hayvan kayıtları silinebilmelidir.
- Barınak kapasitesi korunmalıdır.
- İlişkili geçmiş kayıtları korunmalıdır.
- Yetkisiz işlemler engellenmelidir.
- Önceki modüllerin işlevleri korunmalıdır.
- Flutter analizinde hata bulunmamalıdır.
- Otomatik testler başarıyla tamamlanmalıdır.

## Kapsam Dışı İşlemler

Aşağıdaki özellikler sonraki geliştirme
aşamalarında gerçekleştirilecektir.

- Favori kayıtlarının yönetilmesi
- Sahiplendirme başvurularının yönetilmesi
- Uyumluluk puanının hesaplanması
- Gönüllü görevlerinin yönetilmesi
- Sağlık ve aşı kayıtlarının yönetilmesi
- Bildirimlerin yönetilmesi