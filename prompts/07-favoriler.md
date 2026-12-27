# 07 – Favoriler

## Amaç

Kullanıcıların ilgilendikleri hayvanları favorilerine
ekleyebilmelerini, favorilerinden çıkarabilmelerini
ve favori hayvanlarına daha sonra kolayca
ulaşabilmelerini sağlamak.

Favori bilgilerinin oturumlar arasında korunmasını
ve ilgili ekranlarda tutarlı şekilde gösterilmesini
sağlamak.

## Bağlam

Önceki aşamalarda aşağıdaki bileşenler oluşturulmuştur.

- Flutter ve Supabase bağlantısı
- Kimlik doğrulama ve oturum yönetimi
- Rol bazlı yönlendirme
- Repository Pattern
- ChangeNotifier tabanlı durum yönetimi
- Material 3 uygulama teması
- Hayvan listeleme ve filtreleme
- Hayvan detay ekranı
- Hayvan fotoğraf yönetimi
- Kullanıcı alt navigasyon bileşeni
- Favorite veri modeli
- favorites tablosu
- Favorilere ait temel RLS politikaları

Mevcut bileşenleri koru ve yeniden kullan.
Aynı işlevi gerçekleştiren gereksiz sınıflar oluşturma.

## İlgili Dokümanlar

- docs/02-fonksiyonel-gereksinimler.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/05-ekranlar-ve-kullanici-akislari.md
- docs/06-arayuz-tasarimi.md
- docs/07-kimlik-dogrulama-ve-yetkilendirme.md
- docs/08-test-plani.md
- docs/modules/03-favoriler.md

## İlgili Gereksinimler

- FR-13 Favorilere hayvan ekleme
- FR-14 Favorilerden hayvan çıkarma
- FR-15 Favori hayvanları listeleme
- FR-16 Tekrarlanan favori kayıtlarını engelleme

## İlgili Ekranlar

- S-03 Ana Sayfa
- S-04 Hayvan Keşfet
- S-05 Hayvan Detay
- S-06 Favorilerim

## İlgili Test Senaryoları

- TC-12 Favorilere eklenen hayvanın listede görünmesi
- TC-13 Tekrarlanan favori kaydının engellenmesi
- TC-14 Favorilerden çıkarılan hayvanın listeden kaldırılması

## Genel Geliştirme Kuralları

- Flutter ve Dart kullan.
- Mevcut proje mimarisini koru.
- Repository Pattern kullan.
- Durum yönetiminde ChangeNotifier kullan.
- Ekranlardan doğrudan Supabase sorgusu çalıştırma.
- Gereksiz bağımlılık ekleme.
- Mevcut testleri ve çalışan özellikleri koru.
- Kullanıcıya gösterilen mesajları Türkçe hazırla.
- Kullanıcıya teknik hata ayrıntıları gösterme.
- Gizli anahtarları kaynak kod içerisinde saklama.
- Her kaynak dosyasının başına ilgili prompt
  numarasını yorum olarak ekle.
- Asenkron işlemlerde dispose ve mounted
  kontrollerini gerçekleştir.
- Build sırasında durum değişikliğine neden olan
  bildirimlerin gönderilmesini engelle.
- Kullanıcı değiştiğinde önceki kullanıcıya ait
  favori verilerini bellekten temizle.

## Ortak Tasarım Kuralları

Material 3, AppTheme ve AppColors kullan.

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
- Buton minimum yüksekliği 52
- Minimum dokunma alanı 48 x 48

SafeArea kullan.

320, 360, 390, 430 ve 600 birim ekran genişliklerini
ve büyütülmüş sistem yazı boyutlarını destekle.

Mevcut hayvan kartlarının görünümünü koru.

## Ortak Test Kuralları

- flutter_test kullan.
- Kontrollü test verileri oluştur.
- Gerektiğinde sahte repository sınıfları kullan.
- Başarılı ve başarısız işlemleri doğrula.
- Asenkron işlem çakışmalarını test et.
- Boş test fonksiyonları oluşturma.
- Koşulsuz skip kullanma.
- Çalıştırılmayan testleri başarılı olarak raporlama.
- Gerçek veritabanı kontrollerini ayrı test
  ortamında gerçekleştir.

## Promptlar

### P-7.1 – Favoriler veritabanı ve erişim politikaları

```text
Favoriler modülünün veritabanı yapısını ve
erişim politikalarını incele.

Mevcut favorites tablosunu ve önceki aşamalarda
oluşturulan RLS politikalarını koru.

Dosya

- supabase/sql/08_favorites.sql

1. Mevcut tablo yapısı

public.favorites

- id UUID PRIMARY KEY DEFAULT gen_random_uuid()
- user_id UUID NOT NULL
- animal_id UUID NOT NULL
- created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

İlişkiler

- user_id alanı public.profiles(id)
  alanına bağlıdır.
- animal_id alanı public.animals(id)
  alanına bağlıdır.
- Her iki yabancı anahtarda ON DELETE CASCADE
  davranışı bulunmaktadır.

UNIQUE (user_id, animal_id) kısıtını koru.

Mevcut tabloyu yeniden oluşturma.
Mevcut kullanıcı verilerini silme.
Gereksiz sütun veya tablo ekleme.

2. Favori erişim kuralları

Kullanıcı yalnızca kendi favorilerini görebilir.

Kullanıcı yalnızca kendi adına favori kaydı
oluşturabilir.

Kullanıcı yalnızca kendi favori kayıtlarını
silebilir.

Kullanıcı başka bir kullanıcı adına favori
ekleyemez veya silemez.

Oturum açmamış kullanıcıların favori
işlemlerine erişmesini engelle.

Kullanıcı kimliğini auth.uid() üzerinden doğrula.

Favori kayıtlarının UPDATE işlemiyle
değiştirilmesine izin verme.

3. Favorilere ekleme kuralları

Yalnızca status değeri available olan
hayvanların yeni favori olarak eklenmesine
izin ver.

Sahiplendirilmiş veya tedavi altında bulunan
hayvanların yeni favori olarak eklenmesini
veritabanı seviyesinde engelle.

Mevcut favorites_insert_own politikasını
bu kuralları karşılayacak şekilde güncelle.

Aynı işlem için eklenen izin verici RLS
politikalarının mevcut kısıtlamaları etkisiz
hale getirmemesine dikkat et.

4. Sahiplendirilmiş hayvanların görüntülenmesi

Kullanıcı bir hayvanı favorilerine ekledikten
sonra hayvan sahiplendirilirse favori kaydı
korunmalıdır.

Favorilerim ekranında ilgili hayvan
Sahiplendirildi etiketiyle gösterilmelidir.

Kullanıcı bu hayvanı favorilerinden
çıkarabilmelidir.

Bu hayvan için yeni sahiplendirme başvurusu
oluşturulamamalıdır.

Mevcut animals_select politikası standart
kullanıcılara available durumundaki hayvanları
göstermektedir.

Favorilerde yer alan sahiplendirilmiş hayvanların
görüntülenebilmesi için gerekli erişim
mekanizmasını oluştur.

Ana Sayfa ve Keşfet ekranlarında yalnızca
available durumundaki hayvanların gösterilmesini
koru.

Favoriler üzerinden başka kullanıcıların
kayıtlarına veya ilgisiz hayvanlara erişim verme.

Birbirini çağıran RLS politikalarının sonsuz
özyinelemeye neden olmasını engelle.

4.1. RLS politikaları arasındaki bağımlılıklar

favorites_insert_own politikası animals tablosu
üzerinden hayvanın durumunu kontrol eder.

animals_select politikası içerisinde favorites
tablosuna doğrudan sorgu gönderilmesi karşılıklı
bağımlılık oluşturabilir.

PostgreSQL 42P17 infinite recursion hatasının
oluşmasını engelle.

Favori sahipliği kontrolü için aşağıdaki yardımcı
fonksiyonu oluştur.

- Şema private
- Fonksiyon adı is_own_favorite
- Parametre p_animal_id UUID
- Dönüş tipi BOOLEAN
- LANGUAGE sql
- STABLE
- SECURITY DEFINER
- SET search_path = ''

Fonksiyon yalnızca aktif kullanıcının ilgili
hayvanı favorilerine ekleyip eklemediğini
kontrol etmelidir.

Kullanıcı kimliğini auth.uid() üzerinden al.

Dışarıdan kullanıcı kimliği parametresi kabul etme.

Tablo isimlerini şema adıyla birlikte kullan.

Fonksiyon sahibinin gerekli tablo erişimine
ve RLS davranışına sahip olduğunu doğrula.

Fonksiyonun çalıştırma izinlerini sınırlandır.

- PUBLIC ve anon erişimini kaldır.
- authenticated rolüne EXECUTE izni ver.

animals_select politikasında aşağıdaki
koşulları koru.

- Yuva arayan hayvanlar
- İlgili barınağın üyelerinin erişimi
- Aktif kullanıcının önceden favorilerine
  eklediği sahiplendirilmiş hayvanlar

Sahiplendirilmiş hayvanların favori kontrolünde
private.is_own_favorite(id) fonksiyonunu kullan.

Mevcut politikaları ALTER POLICY ile güncelle.

Gereksiz yeni izin verici politikalar oluşturma.

Favori kaydının eklenmesi, listelenmesi ve
silinmesi sırasında RLS bağımlılık döngüsü
oluşmadığını gerçek PostgreSQL sorgularıyla doğrula.


5. Fotoğraf erişimi

Mevcut animal_photos tablosunu ve private
animal-photos Storage bucket yapısını kullan.

Favorilerde görüntülenen hayvanların ana
fotoğraflarına erişimi doğrula.

Mevcut Storage güvenlik kurallarını koru.

Hayvan fotoğraflarını public erişime açma.

6. Veri bütünlüğü

Aynı kullanıcı aynı hayvanı birden fazla
kez favorilerine ekleyememelidir.

Farklı kullanıcılar aynı hayvanı kendi
favorilerine ekleyebilmelidir.

Hayvan kaydı silindiğinde ilişkili favori
kayıtları mevcut yabancı anahtar kurallarına
uygun şekilde kaldırılmalıdır.

Kullanıcının oturumunu kapatması favori
kayıtlarını silmemelidir.

7. Güvenlik ve uyumluluk

Mevcut veritabanı fonksiyonlarını ve
yetkilendirme kurallarını incele.

Yalnızca gerekli değişiklikleri uygula.

SQL değişikliklerini transaction içerisinde
gerçekleştir.

Mevcut RLS korumalarını devre dışı bırakma.

Uygulama içerisinde service_role kullanma.

8. Kabul kriterleri

- Kullanıcı kendi favorilerini listeleyebilmelidir.
- Kullanıcı başka bir kullanıcının favorilerine
  erişememelidir.
- Geçerli hayvan favorilere eklenebilmelidir.
- Tekrarlanan kayıt engellenmelidir.
- Favori kaydı kaldırılabilmelidir.
- Sahiplendirilen favori hayvan korunmalıdır.
- Sahiplendirilen hayvan keşfet ekranında
  gösterilmemelidir.
- Hayvan yönetimi ve fotoğraf erişimi
  özellikleri bozulmamalıdır.

9. Beklenen çıktı

supabase/sql/08_favorites.sql dosyasını oluştur.

Yapılan değişiklikleri ve tercih edilen
erişim mekanizmasını açıkla.

Mevcut yapıda değişiklik gerekmeyen kuralları
yeniden oluşturma.

Gerekli doğrulama sorgularını hazırla.
```

### P-7.2 – Favori veri erişim katmanı

```text
Favoriler modülü için Repository Pattern
kullanarak veri erişim katmanını oluştur.

Dosya

- lib/repositories/favorite_repository.dart

1. Mevcut modeller

Aşağıdaki modelleri yeniden oluşturma.

- Favorite
- Animal
- AnimalCardData

Favorite modeli

- id String
- userId String
- animalId String
- createdAt DateTime

AnimalCardData modeli

- animal Animal
- typeName String
- shelterCity String
- primaryPhotoPath String?

Mevcut fromJson ve toJson metotlarını koru.

2. Repository sınıfı

FavoriteRepository sınıfını oluştur.

SupabaseClient bağımlılığını constructor
üzerinden al.

Uygulamanın mevcut repository mimarisine uy.

Ekran ve provider sınıflarından doğrudan
Supabase sorgusu çalıştırma.

3. Favori hayvan kimliklerini getirme

Future<Set<String>> getFavoriteAnimalIds()

Aktif kullanıcının favorilerindeki hayvan
kimliklerini getir.

Yalnızca gerekli animal_id alanını sorgula.

Sonuçları Set<String> olarak döndür.

Veritabanı sorgu satır sınırının favori
kimliklerinin eksik yüklenmesine neden
olmamasını sağla.

Favori bulunmadığında boş Set döndür.

4. Favori hayvanları listeleme

Future<List<AnimalCardData>> getFavoriteAnimals({
  int page = 1,
  int pageSize = 12,
})

Aktif kullanıcının favori hayvanlarını getir.

Aşağıdaki bilgileri kullan.

- favorites.created_at
- animals
- animal_types.name
- shelters.city
- animal_photos.photo_path
- animal_photos.is_primary

Favorileri eklenme tarihine göre yeniden
eskiye sırala.

Aynı tarih değerlerinde favorites.id üzerinden
kararlı bir sıralama gerçekleştir.

Sayfalama desteği oluştur.

Geçersiz sayfa ve sayfa boyutu değerlerini reddet.

Her hayvan için ayrı veritabanı sorgusu
çalıştırmaktan kaçın.

Hayvan fotoğrafı bulunmayan kayıtların
listeleme sonuçlarından çıkarılmasını engelle.

Ana fotoğraf yolunu primaryPhotoPath alanına aktar.

Mevcut AnimalCardData.fromJson metodunun
beklediği veri yapısını koru.

Sahiplendirilmiş favori hayvanların
listelenmesini destekle.

P-7.1 kapsamında tanımlanan erişim
mekanizmasıyla uyumlu çalış.

5. Favorilere ekleme

Future<void> addFavorite(String animalId)

Aktif kullanıcı kimliğini Supabase Auth
oturumundan al.

Kullanıcı kimliğini dışarıdan parametre
olarak kabul etme.

favorites tablosuna yalnızca aşağıdaki
alanları gönder.

- user_id
- animal_id

id ve created_at alanlarının veritabanı
tarafından oluşturulmasını sağla.

Boş veya geçersiz hayvan kimliklerini reddet.

Aynı hayvan için ikinci bir kayıt oluşturma.

UNIQUE kısıtından kaynaklanan 23505 hata
kodunu uygun şekilde yönet.

Yetkisiz işlemleri istemci tarafındaki
kontrollerle sınırlı bırakma.

6. Favorilerden çıkarma

Future<void> removeFavorite(String animalId)

Aktif kullanıcıya ve belirtilen hayvana
ait favori kaydını kaldır.

Silme sorgusunda hem user_id hem animal_id
koşullarını kullan.

Başka kullanıcıların favori kayıtlarını etkileme.

Hayvanın kendisini veya fotoğraflarını silme.

Sahiplendirilmiş hayvanların favorilerden
çıkarılmasına izin ver.

Daha önce kaldırılmış bir favori için
tekrarlanan isteği tutarlı şekilde yönet.

7. Oturum kontrolü

Bütün repository işlemlerinde aktif kullanıcı
oturumunu doğrula.

Oturum bulunmuyorsa sorgu çalıştırma.

Aşağıdaki mesajı kullan.

Oturumunuz sona ermiştir. Lütfen tekrar giriş yapınız.

8. Hata yönetimi

FavoriteException sınıfını oluştur.

Kullanıcı dostu Türkçe hata mesajları kullan.

- Favorileriniz yüklenemedi.
- Hayvan favorilere eklenemedi.
- Hayvan favorilerden çıkarılamadı.
- Bu hayvan zaten favorilerinizde.
- Hayvan kaydı bulunamadı.
- Bu işlem için yetkiniz bulunmamaktadır.
- İnternet bağlantınızı kontrol ediniz.

PostgreSQL hata kodlarını uygun şekilde yönet.

- 23505 Tekrarlanan kayıt
- 23503 İlişkili kayıt bulunamaması
- 42501 Yetkisiz erişim

Teknik hata ayrıntılarını kullanıcıya gösterme.

Başarısız sorgularda hatayı boş liste veya
başarılı işlem olarak döndürme.

9. Fotoğraf yönetimi

FavoriteRepository içerisinde Storage
işlemlerini yeniden oluşturma.

Mevcut AnimalPhotoRepository ve
AnimalPhotoUrlBuilder bileşenlerini kullan.

Veritabanından yalnızca fotoğraf yolunu getir.

İmzalı URL değerlerini favorites tablosunda
veya başka bir tabloda saklama.

10. Testler

test/favorite_repository_test.dart
dosyasını oluştur.

Aşağıdaki senaryoları doğrula.

- Favori kimliklerinin getirilmesi
- Boş favori listesi
- Favori hayvanların listelenmesi
- Doğru sıralama
- Sayfalama
- Geçersiz sayfa parametreleri
- Fotoğrafsız hayvanların listelenmesi
- Sahiplendirilen favori hayvanların korunması
- Başarılı favori ekleme
- Başarılı favori çıkarma
- Tekrarlanan favori kaydı
- Oturumsuz kullanıcı
- Yetkisiz işlem
- Geçersiz hayvan kimliği
- İnternet bağlantısı hatası
- Silme sorgusunda kullanıcı ve hayvan
  kimliklerinin birlikte kullanılması

Gerçek üretim veritabanına bağlanmadan
kontrollü test verileriyle doğrulama yap.
```

### P-7.3 – Favori durum yönetimi

```text
Favoriler modülünün durum yönetimini
ChangeNotifier kullanarak oluştur.

Dosya

- lib/providers/favorite_provider.dart

1. Provider sınıfı

FavoriteProvider extends ChangeNotifier
sınıfını oluştur.

FavoriteRepository bağımlılığını
constructor üzerinden al.

Mevcut provider mimarisine uy.

2. Yönetilecek durumlar

Aşağıdaki durumları yönet.

- Favori hayvan kimlikleri
- Favori hayvan listesi
- İşlem yapılan hayvan kimlikleri
- Aktif kullanıcıya ait oturum durumu
- İlk yükleme durumu
- Liste yükleme durumu
- Yenileme durumu
- Sonraki sayfa yükleme durumu
- Mevcut sayfa
- Daha fazla kayıt bulunma durumu
- Liste yükleme hatası
- Favori işlem hatası
- Sayfalama hatası

Favori kimliklerini Set<String> ile sakla.

Favori hayvanlarını List<AnimalCardData>
içerisinde sakla.

İşlem yapılan hayvan kimliklerini ayrı bir
Set<String> içerisinde sakla.

Dışarıya değiştirilemeyen koleksiyonlar sun.

3. Getter metotları

Aşağıdaki getter ve metotları oluştur.

Set<String> get favoriteAnimalIds

List<AnimalCardData> get favoriteAnimals

int get favoriteCount

bool get isInitialized

bool get isLoading

bool get isRefreshing

bool get isLoadingMore

bool get hasMore

String? get errorMessage

String? get loadMoreError

bool isFavorite(String animalId)

bool isProcessing(String animalId)

favoriteCount değerini yalnızca yüklenmiş
sayfadaki kayıt sayısından hesaplama.

Favori kimliklerinin toplam sayısını kullan.

4. Favori bilgilerinin başlatılması

Future<void> initialize()

Aktif kullanıcı oturumu doğrulandıktan sonra
favori hayvan kimliklerini yükle.

Aynı oturum için gereksiz tekrarlanan
başlatma isteklerini engelle.

Favori kimlikleri yüklenmeden bütün hayvanları
favori değilmiş gibi işleme açma.

Başlatma hatasında yeniden deneme desteği sun.

5. Favori listesini yükleme

Future<void> loadFavorites()

İlk sayfadaki favori hayvanlarını getir.

Varsayılan sayfa boyutunu 12 olarak belirle.

Favorilerim ekranı ilk açıldığında listeyi yükle.

Her sekme geçişinde gereksiz sorgu çalıştırma.

6. Sayfalama

Future<void> loadMoreFavorites()

Daha fazla kayıt bulunuyorsa sonraki
sayfayı yükle.

Aynı sayfanın birden fazla kez yüklenmesini engelle.

Mevcut listeye aynı hayvanı tekrar ekleme.

Sonraki sayfa yüklenemediğinde mevcut
hayvan listesini koru.

Tekrar deneme seçeneği sun.

7. Favorileri yenileme

Future<void> refreshFavorites()

Favori kimliklerini ve favori listesini
sunucudan yeniden getir.

Sayfalama durumunu tutarlı şekilde güncelle.

Pull-to-refresh işlemini destekle.

Yenileme sırasında mevcut listeyi koru.

8. Favori durumunu değiştirme

Future<bool> toggleFavorite(String animalId)

Hayvan kullanıcının favorilerinde bulunuyorsa
removeFavorite işlemini gerçekleştir.

Favorilerinde bulunmuyorsa addFavorite
işlemini gerçekleştir.

İşlem başarılı olduğunda favori kimliklerini
ve ilgili ekranları güncelle.

Başarılı işlemde true döndür.

Başarısız işlemde false döndür ve kullanıcıya
gösterilecek hata mesajını hazırla.

Aynı hayvan için devam eden işlem varsa
ikinci bir istek gönderme.

İşlem sırasında yalnızca ilgili hayvanın
kalp butonunu yükleme durumuna getir.

Diğer hayvanların favori butonlarının
kullanılabilmesini engelleme.

Sunucu işlemi başarısız olduğunda önceki
favori durumunu koru.

Sunucu kaydı başarılı ancak liste yenilemesi
başarısız olmuşsa bu iki durumu ayrı yönet.

9. Ekranlar arası senkronizasyon

Aşağıdaki ekranlarda aynı FavoriteProvider
örneğini kullan.

- UserHomeScreen
- AnimalExploreScreen
- AnimalDetailScreen
- FavoritesScreen

Her ekran için ayrı FavoriteProvider oluşturma.

Ana sayfada favorilere eklenen hayvanın
kalp simgesi Keşfet ve Detay ekranlarında
da güncellenmelidir.

Detay ekranında favorilerden çıkarılan hayvan
Favorilerim ekranından kaldırılmalıdır.

Favorilerim ekranında kaldırılan hayvanın
diğer ekranlardaki kalp simgesi boş olmalıdır.

Favoriler listesi daha önce yüklenmişse
ekleme ve çıkarma işlemlerinden sonra liste
ve sayfalama bilgilerini güncel tut.

Kaydırma konumunu ve diğer ekranların
arama ve filtre durumlarını gereksiz yere sıfırlama.

10. Oturum yönetimi

Oturum temizliği için senkron çalışan

void reset()

metodunu oluştur.

Kullanıcı çıkış yaptığında aşağıdaki
bilgileri bellekten temizle.

- Favori hayvan kimlikleri
- Favori hayvan listesi
- Devam eden işlem bilgileri
- Hata mesajları
- Sayfalama bilgileri
- Başlatma ve yükleme durumları

Veritabanındaki favori kayıtlarını silme.

Farklı kullanıcı giriş yaptığında önceki
kullanıcının favorilerini hiçbir ekranda gösterme.

11. Asenkron işlem güvenliği

Eski sorguların güncel sonuçların üzerine
yazmasını engelle.

İstek kimliği veya eşdeğer bir mekanizma kullan.

Oturum değişikliğinden önce başlatılan
isteklerin yeni oturumu etkilemesini engelle.

dispose sonrasında notifyListeners çağırma.

Widget build işlemi sırasında durum
değişikliği bildirimi gönderme.

Gereksiz notifyListeners çağrılarını azalt.

12. Testler

test/favorite_provider_test.dart
dosyasını oluştur.

Aşağıdaki senaryoları doğrula.

- Başlangıç durumu
- Favori kimliklerinin yüklenmesi
- Başarılı başlatma
- Başlatma hatası ve yeniden deneme
- Favori listesinin yüklenmesi
- Boş favori listesi
- Favorilere ekleme
- Favorilerden çıkarma
- Favori sayısının güncellenmesi
- Aynı hayvana art arda dokunulması
- Farklı hayvanlarda eş zamanlı işlem
- Başarısız işlemde önceki durumun korunması
- Sonraki sayfanın yüklenmesi
- Sayfalama hatasında mevcut listenin korunması
- Favori listesinin yenilenmesi
- Eski isteklerin yeni sonuçları değiştirememesi
- Kullanıcı çıkışında durumun temizlenmesi
- Farklı kullanıcının giriş yapması
- dispose sonrasında bildirim gönderilmemesi

FakeFavoriteRepository kullan.

Asenkron işlem testlerinde gerektiğinde
Completer kullanarak isteklerin tamamlanma
sırasını kontrol et.
```

### P-7.4 – Favori butonları ve ekran entegrasyonu

```text
Mevcut hayvan kartlarında ve hayvan detay
ekranında bulunan favori butonlarını aktif
hale getir.

Dosyalar

- lib/main.dart
- lib/screens/auth/auth_gate.dart
- lib/screens/home/user_main_screen.dart
- lib/screens/home/user_home_screen.dart
- lib/screens/animals/animal_explore_screen.dart
- lib/screens/animals/animal_detail_screen.dart
- lib/widgets/animal_card.dart

1. Mevcut bileşenlerin korunması

AnimalCard içerisindeki mevcut parametreleri kullan.

- isFavorite
- isFavoriteLoading
- onFavoriteTap

AnimalDetailScreen içerisindeki mevcut
favori parametrelerini kullan.

- isFavorite
- isFavoriteLoading
- onFavoriteTap

Mevcut hayvan kartlarını yeniden tasarlama.

Fotoğraf, hayvan adı, tür, yaş, şehir ve
diğer bilgilerin mevcut yerleşimini koru.

Mevcut fotoğraf görüntüleme mekanizmasını
ve imzalı URL yönetimini bozma.

2. Bağımlılık yönetimi

FavoriteRepository ve FavoriteProvider
bağımlılıklarını mevcut uygulama mimarisine
uygun şekilde oluştur.

Standart kullanıcı oturumu boyunca tek bir
FavoriteProvider örneği kullan.

Aynı provider örneğini aşağıdaki ekranlarla
paylaş.

- UserMainScreen
- UserHomeScreen
- AnimalExploreScreen
- AnimalDetailScreen
- FavoritesScreen

Her build işleminde yeni provider oluşturma.

Provider yaşam döngüsünü yönet.
Provider nesnesini oluşturan bileşen
gerektiğinde dispose işlemini gerçekleştirsin.

3. Ana sayfa entegrasyonu

UserHomeScreen içerisindeki hayvan kartlarının
favori durumunu FavoriteProvider üzerinden al.

Her hayvan için aşağıdaki bilgileri kullan.

- isFavorite(animal.id)
- isProcessing(animal.id)
- toggleFavorite(animal.id)

Kalp simgesine dokunulduğunda yalnızca
favori işlemi gerçekleştirilsin.

Hayvan kartının diğer bölümlerine dokunulduğunda
mevcut hayvan detay ekranı açılsın.

Favori işlemi sırasında ana sayfanın tamamını
yükleme ekranına dönüştürme.

4. Keşfet ekranı entegrasyonu

AnimalExploreScreen içerisindeki bütün
hayvan kartlarında favori durumunu göster.

Aşağıdaki işlemler favori durumunu bozmamalıdır.

- Hayvan adına göre arama
- Kategori değiştirme
- Filtre uygulama
- Filtreleri temizleme
- Sayfalama
- Liste yenileme
- Detay ekranına girme ve geri dönme

Favori işlemi sonrasında mevcut arama
metnini, filtreleri ve kaydırma konumunu koru.

5. Hayvan detay ekranı entegrasyonu

AnimalDetailScreen içerisindeki mevcut
kalp butonunu aktif hale getir.

Fotoğraf alanının sağ üst köşesindeki
kalp butonunun konumunu koru.

Sol üst köşedeki geri butonunu koru.

Favori değişikliklerini ekran açıkken
anlık olarak yansıt.

Navigator ile açılan detay ekranının
FavoriteProvider değişikliklerini dinlemesini sağla.

Yalnızca ekran açılırken alınan sabit
favori değerine bağlı kalma.

Mevcut geçici favori geliştirme mesajını
standart kullanıcı akışından kaldır.

6. Kalp butonunun görsel tasarımı

Favorilere eklenmemiş hayvanlarda

- Icons.favorite_border_rounded
- Açık veya beyaz dairesel arka plan
- Mevcut tema ile uyumlu simge rengi

Favorilere eklenmiş hayvanlarda

- Icons.favorite_rounded
- AppColors.favorite simge rengi
- Açık veya beyaz dairesel arka plan

Ortak özellikler

- Minimum dokunma alanı 48 x 48
- Simge boyutu 24
- Fotoğrafın sağ üst köşesinde konumlandırma
- Fotoğraf kenarlarından 8 birim boşluk
- Dairesel görünüm
- Mevcut kart köşe yuvarlaklıklarını koruma

Favori durumunun değişiminde yaklaşık
200 milisaniyelik AnimatedSwitcher veya
eşdeğer hafif bir animasyon kullan.

Yükleme sırasında kalp simgesi yerine
küçük bir CircularProgressIndicator göster.

İşlem tamamlanana kadar ilgili butona
tekrar dokunulmasını engelle.

7. Kullanıcı geri bildirimleri

Başarılı favori ekleme mesajı

Favorilerine eklendi.

Başarılı favori çıkarma mesajı

Favorilerinden çıkarıldı.

Mesajları SnackBar ile göster.

Hızlı işlemlerde eski SnackBar mesajlarının
gereksiz şekilde birikmesini engelle.

Hata durumunda ilgili Türkçe hata mesajını
göster ve önceki favori durumunu koru.

8. Durum ve yetki kuralları

Yalnızca available durumundaki hayvanlar
yeni favori olarak eklenebilmelidir.

Daha önce favorilere eklenmiş bir hayvan
sahiplendirilmiş olsa bile favorilerden
çıkarılabilmelidir.

Favori butonunun etkinliğini belirlerken
hem hayvan durumunu hem mevcut favori
durumunu dikkate al.

İşlem devam etmiyorsa ve callback mevcutsa
aşağıdaki koşullardan biri sağlandığında
buton kullanılabilir olmalıdır.

- Hayvan available durumundadır.
- Hayvan zaten kullanıcının favorisindedir.

Barınak yöneticisi ekranlarının mevcut
işlevlerini koru.

9. Erişilebilirlik

Kalp butonu için uygun Semantics ve
Tooltip açıklamalarını kullan.

- Favorilere ekle
- Favorilerden çıkar
- Favori işlemi devam ediyor

Favori durumunu yalnızca renk değişikliğiyle
ifade etme. Dolu ve boş kalp simgelerini kullan.

10. Testler

test/favorite_integration_widgets_test.dart
dosyasını oluştur.

Aşağıdaki senaryoları doğrula.

- Boş kalp simgesinin görüntülenmesi
- Dolu kalp simgesinin görüntülenmesi
- Kalbe dokunulduğunda favorilere ekleme
- Dolu kalbe dokunulduğunda favorilerden çıkarma
- Kalbe dokunulduğunda detay ekranının açılmaması
- Karta dokunulduğunda detay ekranının açılması
- İşlem sırasında yükleme göstergesi
- Tekrarlanan dokunmanın engellenmesi
- Ana sayfa ve keşfet ekranı senkronizasyonu
- Detay ekranının favori durumunu güncellemesi
- Filtreleme sonrasında favori durumunun korunması
- Başarısız işlemde önceki durumun korunması
- Sahiplendirilen favori hayvanın çıkarılabilmesi
- Erişilebilirlik açıklamaları
```

### P-7.5 – Favorilerim ekranı

```text
S-06 Favorilerim ekranını oluştur.

Dosyalar

- lib/screens/favorites/favorites_screen.dart
- lib/screens/home/user_main_screen.dart

1. Ekran sınıfı

FavoritesScreen isimli StatefulWidget oluştur.

Aşağıdaki bağımlılıkları constructor
üzerinden al.

- FavoriteProvider
- AnimalPhotoRepository
- Hayvan detay ekranına geçiş callback metodu
- Keşfet sekmesine geçiş için VoidCallback onExplore

Mevcut FavoriteProvider örneğini kullan.

Ekran içerisinde yeni repository veya
provider nesnesi oluşturma.

2. Alt navigasyon entegrasyonu

UserMainScreen içerisinde bulunan
Favorilerim geçici ekranını kaldır.

Mevcut alt navigasyon sıralamasını koru.

- 0 Ana Sayfa
- 1 Keşfet
- 2 Favorilerim
- 3 Başvurularım
- 4 Profil

İkinci indeks içerisindeki _TemporaryTab
yerine FavoritesScreen kullan.

Diğer sekmelerin davranışını değiştirme.

Mevcut IndexedStack ve ziyaret edilen
sekmelerin yönetim mekanizmasını koru.

Favorilerim ekranından başka bir sekmeye
geçilip geri dönüldüğünde kaydırma
konumunu koru.

3. Genel ekran tasarımı

- Arka plan AppColors.background
- SafeArea kullanımı
- Yatay ekran boşluğu 20
- Üst ekran boşluğu 20
- Bölümler arası boşluk 24
- Bileşenler arası boşluk 12

Başlık bölümünü ekranın üst kısmına yerleştir.

Sol tarafta pudra pembesi dairesel zemin
içerisinde dolu kalp simgesi göster.

- Daire boyutu 52 x 52
- Arka plan AppColors.lightPink
- Simge Icons.favorite_rounded
- Simge rengi AppColors.favorite
- Simge boyutu 28

Simgenin sağında aşağıdaki başlığı göster.

Favorilerim

Başlık özellikleri

- Yazı boyutu 26
- FontWeight.bold
- AppColors.textPrimary

Başlığın altında aşağıdaki açıklamayı göster.

Kalbine dokunan dostların burada.

Açıklama özellikleri

- Yazı boyutu 14
- AppColors.textSecondary
- Gerektiğinde birden fazla satır desteği

Ekran alt navigasyon üzerinden açıldığı
için ayrıca geri butonu ekleme.

4. Favori sayısı

Favori listesi boş değilse üst bölümün
altında bir bilgi satırı oluştur.

Sol tarafta

Favori dostlarım

Sağ tarafta toplam favori sayısını gösteren
yuvarlatılmış bir etiket kullan.

Örnek

3 favori

Etiket özellikleri

- AppColors.lightPink arka plan
- AppColors.favorite yazı rengi
- Köşe yarıçapı 20
- Yatay iç boşluk 12
- Dikey iç boşluk 6
- FontWeight.w600

Favori sayısını FavoriteProvider üzerinden al.

Sabit sayı kullanma.

5. Hayvan kartları

Mevcut AnimalCard bileşenini yeniden kullan.

Ana sayfa ve keşfet ekranlarındaki kartların
görsel bütünlüğünü koru.

Telefon ekranlarında yeterli alan varsa
iki sütunlu kart düzeni kullan.

Kartların içerik yüksekliğine göre dinamik
olarak boyutlandırılmasını sağla.

ListView.builder ve Row bileşenleriyle
satır tabanlı bir kart düzeni oluştur.

Her satırdaki kartları Expanded ile
eşit genişlikte göster.

Satır içerisindeki kartları üstten hizala.

Son satırda eksik kart bulunması durumunda
mevcut kartın gereksiz şekilde genişlemesini
engelle.

Ekran genişliği 360 mantıksal pikselin
altındaysa tek sütun kullan.

Metin ölçeği 1.3 değerini aştığında
tek sütunlu düzene geç.

700 mantıksal piksel ve üzerindeki ekranlarda
kart genişliğine göre sütun sayısını belirle.

En fazla altı sütun kullan.

Sabit kart yüksekliği nedeniyle oluşabilecek
RenderFlex overflow hatalarını engelle.

PageStorageKey ve mevcut IndexedStack
yapısıyla sekme değişimlerinde kaydırma
konumunu koru.


Kartlar arası yatay boşluk 12.
Kartlar arası dikey boşluk 16.

Dar ekranlarda veya büyütülmüş metinlerde
taşma oluşuyorsa tek sütunlu düzene geç.

Geniş ekranlarda kart genişliğine göre
uygun sütun sayısını belirle.

Kart içerisinde aşağıdaki bilgiler bulunsun.

- Ana fotoğraf veya varsayılan pati simgesi
- Sağ üst köşede dolu favori kalbi
- Hayvan adı
- Hayvan türü
- Yaş bilgisi
- Barınağın bulunduğu şehir
- Gerekli durumlarda hayvan durum etiketi

Kart köşe yarıçapı 20 olmalıdır.

Fotoğrafları BoxFit.cover ile görüntüle.

Gereksiz yeni kart bileşeni oluşturma.

6. Fotoğrafların görüntülenmesi

Mevcut AnimalPhotoUrlBuilder bileşenini kullan.

FavoriteProvider tarafından getirilen
primaryPhotoPath değerlerini topla.

Geçerli fotoğraf yollarını tekilleştir.

AnimalPhotoRepository üzerinden toplu
imzalı URL oluşturulmasını sağla.

Oluşturulan URL değerlerini ilgili hayvan
kartlarına dosya yolu üzerinden aktar.

Favorilerim ekranında görünen ana fotoğraf
Ana Sayfa, Keşfet ve Hayvan Detay ekranlarında
görünen ana fotoğraf ile aynı olmalıdır.

Fotoğrafı bulunmayan hayvanlarda mevcut
varsayılan pati görünümünü kullan.

İmzalı URL süresi dolduğunda yenile.

Kartların yeniden oluşturulması sırasında
gereksiz URL istekleri gönderme.

7. Hayvan detay ekranına geçiş

Kullanıcı uygun bir favori hayvan kartına
dokunduğunda mevcut AnimalDetailScreen
ekranını aç.

Hayvan kimliğini mevcut navigasyon
mekanizması üzerinden gönder.

Detay ekranında favori durumu değiştirildiğinde
Favorilerim ekranı güncellenmelidir.

Geri dönüşte kaldırılan favori yeniden
listelenmemelidir.

8. Favorilerden çıkarma

Dolu kalp simgesine dokunulduğunda ilgili
hayvanı favorilerden çıkar.

İşlem sırasında yalnızca ilgili kartın
favori butonunu devre dışı bırak.

Başarılı işlemden sonra

- İlgili kartı listeden kaldır.
- Favori sayısını güncelle.
- Diğer ekranlardaki kalp simgelerini güncelle.
- Kullanıcıya başarı mesajı göster.

Son favori kaldırıldığında boş durum
ekranına otomatik olarak geç.

Başarısız işlemde kartı listeden kaldırma.

9. Sahiplendirilmiş hayvanlar

Favorilere eklendikten sonra sahiplendirilen
hayvanları listeden otomatik olarak kaldırma.

Kart üzerinde aşağıdaki etiketi göster.

Sahiplendirildi

Etiketin mevcut tema ile uyumlu olmasını sağla.

Bu hayvanlar için sahiplendirme başvurusu
oluşturulmasına izin verme.

Favorilerden çıkarma işlemi aktif kalmalıdır.

Hayvan detay ekranına erişildiğinde mevcut
durum ve yetki kurallarına uy.

10. Boş durum ekranı

Favori hayvan bulunmadığında ekranın
üst başlık bölümünü koru.

İçerik alanında ortalanmış bir boş durum
görünümü oluştur.

Mevcut EmptyView bileşenini uygun olduğunda
yeniden kullan.

Görsel özellikler

- Pudra pembesi dairesel arka plan
- Daire boyutu 100 x 100
- Icons.favorite_border_rounded
- Simge boyutu 48
- Simge rengi AppColors.favorite

Simgenin altında aşağıdaki mesajı göster.

Henüz favorilerine eklediğin bir hayvan yok.

Mesajın altında aşağıdaki açıklamayı göster.

Beğendiğin dostların kalp simgesine dokunarak
onları favorilerine ekleyebilirsin.

Alt bölümde PrimaryButton kullan.

Buton metni

Hayvanları Keşfet

Butona dokunulduğunda mevcut alt navigasyonun
Keşfet sekmesine geç.

Yeni bir UserMainScreen veya gereksiz
bir navigasyon katmanı oluşturma.

11. Yükleme durumu

İlk yükleme sırasında mevcut LoadingView
bileşenini kullan.

Mesaj

Favorilerin yükleniyor...

İlk yükleme tamamlanmadan boş durum
mesajını gösterme.

12. Hata durumu

Favori listesi yüklenemediğinde mevcut
ErrorView bileşenini kullan.

Mesaj

Favorilerin yüklenemedi. Lütfen tekrar dene.

Tekrar Dene butonu oluştur.

Butona dokunulduğunda favori bilgilerini
yeniden yükle.

Mevcut liste varken yenileme hatası oluşursa
listeyi koru ve kullanıcıyı bilgilendir.

13. Yenileme ve sayfalama

RefreshIndicator kullanarak aşağı çekerek
yenileme özelliğini destekle.

Boş liste durumunda da yenileme çalışmalıdır.

Kullanıcı listenin sonuna yaklaştığında
sonraki sayfayı yükle.

Sayfa başına 12 kayıt getir.

Sonraki sayfa yüklenirken listenin altında
küçük bir yükleme göstergesi oluştur.

Sonraki sayfa yüklenemediğinde mevcut listeyi
koru ve tekrar deneme seçeneği sun.

ScrollController nesnesinin yaşam döngüsünü
uygun şekilde yönet.

14. Testler

test/favorites_screen_test.dart
dosyasını oluştur.

Aşağıdaki senaryoları doğrula.

- Favorilerim başlığının görüntülenmesi
- Favori sayısının doğru görüntülenmesi
- İlk yükleme görünümü
- Boş favori listesi
- Hayvanları Keşfet butonu
- Keşfet sekmesine geçiş
- Hata görünümü
- Tekrar deneme işlemi
- Favori hayvan kartlarının görüntülenmesi
- Ana fotoğrafın görüntülenmesi
- Fotoğrafsız hayvanda pati simgesi
- Hayvan detay ekranına geçiş
- Favorilerden çıkarma
- Son favorinin kaldırılması
- Başarısız çıkarma işleminde kartın korunması
- Sahiplendirildi etiketinin görüntülenmesi
- Pull-to-refresh
- Sayfalama
- Sekme değişiminde liste durumunun korunması
- Küçük ekranlarda taşma olmaması
- Büyütülmüş yazı boyutlarında taşma olmaması
```

### P-7.6 – Favoriler entegrasyon ve doğrulama testleri

```text
Favoriler modülünün bütün bileşenlerini
birlikte doğrula.

Mevcut özelliklerin ve önceki aşamalarda
oluşturulan testlerin çalışmaya devam
etmesini sağla.

Dosyalar

- integration_test/favorites_flow_test.dart
- supabase/tests/favorites_test.sql

1. Flutter entegrasyon testi

Mevcut integration_test altyapısını kullan.

Test ortamında gerektiğinde sahte repository
sınıfları ve kontrollü test verileri oluştur.

Gerçek ekranları ve mevcut navigasyon
mekanizmasını kullan.

Aşağıdaki kullanıcı akışını doğrula.

- Standart kullanıcı oturumu oluşturulur.
- Ana sayfa görüntülenir.
- Hayvan kartındaki boş kalbe dokunulur.
- Kalp simgesi dolu hale gelir.
- Favorilerim sekmesine geçilir.
- Eklenen hayvanın listede olduğu doğrulanır.
- Favori sayısı kontrol edilir.
- Hayvan detay ekranı açılır.
- Detay ekranındaki kalp durumu doğrulanır.
- Hayvan favorilerden çıkarılır.
- Favorilerim ekranına geri dönülür.
- İlgili hayvanın listeden kaldırıldığı doğrulanır.
- Ana sayfadaki kalp durumunun güncellendiği doğrulanır.

2. Keşfet ekranı entegrasyonu

- Keşfet ekranına geçiş yap.
- Hayvan adına göre arama gerçekleştir.
- Filtre uygula.
- Bir hayvanı favorilere ekle.
- Filtreyi temizle.
- Favori durumunun korunduğunu doğrula.
- Favorilerim ekranında ilgili hayvanı kontrol et.
- Favorilerden çıkar.
- Keşfet ekranındaki değişikliği doğrula.

3. Oturum ve veri kalıcılığı

Aşağıdaki senaryoları doğrula.

- Kullanıcı favorilerine hayvan ekler.
- Kullanıcı oturumunu kapatır.
- Bellekteki favori bilgileri temizlenir.
- Aynı kullanıcı tekrar giriş yapar.
- Önceki favorileri yeniden yüklenir.
- Farklı kullanıcı giriş yaptığında önceki
  kullanıcının favorileri görüntülenmez.

4. Eş zamanlı işlem kontrolleri

- Aynı kalp butonuna hızlı şekilde art arda dokunma
- Farklı hayvanları eş zamanlı favorilere ekleme
- Favori işlemi sırasında ekran değiştirme
- Favori işlemi sırasında oturum kapatma
- Liste yenilenirken favori durumunu değiştirme
- Eski sorgu sonuçlarının güncel verileri
  değiştirmesinin engellenmesi

5. Fotoğraf doğrulama kontrolleri

- Ana fotoğrafı bulunan hayvanın görüntülenmesi
- Fotoğrafsız hayvanın görüntülenmesi
- Ana sayfa ve favorilerde aynı fotoğrafın gösterilmesi
- Sahiplendirilen favori hayvanın fotoğraf erişimi
- İmzalı URL yenileme işlemi

6. Veritabanı ve RLS testleri

supabase/tests/favorites_test.sql
dosyasını oluştur.

Testleri üretim veritabanından bağımsız
bir test ortamında çalıştır.

En az iki farklı standart kullanıcı ve
farklı durumlarda hayvan kayıtları kullan.

Aşağıdaki senaryoları doğrula.

- Kullanıcının kendi favorilerini listelemesi
- Geçerli favori kaydı oluşturulması
- Aynı favorinin tekrar eklenmesinin engellenmesi
- İki farklı kullanıcının aynı hayvanı
  favorilerine ekleyebilmesi
- Başka kullanıcının favorilerine erişimin engellenmesi
- Başka kullanıcı adına favori eklenememesi
- Başka kullanıcının favorisinin silinememesi
- Oturumsuz kullanıcının işlemlerinin engellenmesi
- Sahiplendirilen hayvanın yeni favori olarak
  eklenememesi
- Tedavi altındaki hayvanın yeni favori olarak
  eklenememesi
- Önceden favorilere eklenmiş hayvanın
  sahiplendirildikten sonra korunması
- Favori kaydının başarıyla kaldırılması
- Hayvan silindiğinde ilişkili favorinin kaldırılması

RLS kontrollerinde ilgili kullanıcı kimliği
ve authenticated rolünü kullan.

Yönetici yetkili veritabanı bağlantısından
elde edilen sonuçları standart kullanıcı
yetkilendirme testi olarak kabul etme.

SQL testlerinde beklenen sonuçları doğrula.

Beklenmeyen sonuçlarda hata üreten
çalıştırılabilir kontroller oluştur.

Test verilerini işlem sonunda temizle.

7. İlgili test senaryoları

TC-12 Favorilere ekleme

Beklenen sonuç

Hayvan favori listesinde görüntülenmeli
ve kalp simgesi dolu olmalıdır.

TC-13 Tekrarlanan favori kaydı

Beklenen sonuç

Aynı kullanıcı ve hayvan için yalnızca
bir favori kaydı bulunmalıdır.

TC-14 Favorilerden çıkarma

Beklenen sonuç

Hayvan favori listesinden kaldırılmalı ve
ilgili ekranlardaki kalp simgesi boş olmalıdır.

8. Regresyon testleri

Aşağıdaki mevcut özellikleri kontrol et.

- Kimlik doğrulama
- Oturum yönetimi
- Profil yönetimi
- Ana sayfa
- Hayvan keşfet
- Hayvan filtreleme
- Hayvan detay ekranı
- Hayvan fotoğraf yönetimi
- Barınak yöneticisi ekranı
- Hayvan ekleme ve düzenleme
- Hayvan silme
- Alt navigasyon

Önceki aşamalardaki çalışan özellikleri
ve testleri bozma.

8.1. Emülatör testlerinde ekran etkileşimleri

Android emülatöründe gerçek uygulama ekranlarını
ve mevcut navigasyon mekanizmasını kullan.

Testlerde ekran boyutunun sabit olduğunu varsayma.

Kaydırılabilir ekranlarda henüz oluşturulmamış
hayvan kartlarına erişmek için scrollUntilVisible
ve gerektiğinde ensureVisible kullan.

Kartları hayvan kimliği üzerinden belirle.

Alt navigasyondaki kalp simgesi ile hayvan
kartındaki kalp simgesinin karıştırılmasını
engelle.

Favori butonlarını ilgili AnimalCard veya
AnimalPhotoGallery altında ara.

Arama alanını temizlemek için mevcut
Aramayı temizle butonunu kullan.

Arama gecikmesini ve asenkron ekran
güncellemelerini dikkate al.

İşlem devam ederken sonsuz animasyonların
pumpAndSettle zaman aşımına neden olmasını
engelle.

8.2. İmzalı fotoğraf adreslerinin test edilmesi

test/animal_photo_url_builder_test.dart
dosyasını oluştur.

Mevcut AnimalPhotoUrlBuilder bileşenini
kontrollü repository ile test et.

Aşağıdaki senaryoları doğrula.

- Birden fazla fotoğraf için toplu URL oluşturma
- Tekrarlanan yolların tekilleştirilmesi
- Boş ve null yolların yok sayılması
- Aynı yollar için gereksiz istek gönderilmemesi
- Fotoğraf yolu değiştiğinde URL yenilenmesi
- 55 dakika sonunda imzalı adresin yenilenmesi
- Bağlantı hatasında 1 dakika sonra tekrar deneme
- Eksik URL sonucunda 1 dakika sonra tekrar deneme
- Eski sorgunun güncel adresi değiştirememesi
- Ekran kapatıldığında zamanlayıcının durdurulması

Zamanlayıcı testlerinde gerçek bekleme yerine
WidgetTester.pump ve Duration kullan.

8.3. Favoriler ekranı ek doğrulamaları

- İlk sayfada en fazla 12 kayıt yüklenmesi
- İkinci sayfanın mevcut listeye eklenmesi
- Sayfalama hatasında mevcut listenin korunması
- Başarısız sayfalamanın tekrar denenebilmesi
- Boş listede aşağı çekerek yenileme
- Sekme değişiminde liste durumunun korunması
- Favorilerden hayvan detayına geçiş
- Detaydan kaldırılan favorinin geri dönmemesi
- Favori işlemi sırasında ekran değiştirme
- Yenileme sırasında favori durumunun korunması
- Aynı kullanıcının tekrar girişinde favorilerin
  yeniden yüklenmesi

8.4. Bağımsız PostgreSQL test ortamı

Veritabanı testlerini üretim ortamından
bağımsız olarak çalıştır.

PostgreSQL 17 tabanlı geçici Docker
ortamı kullanılabilir.

Test ortamında gerekli Supabase rollerini
ve kullanıcı kimliği davranışını oluştur.

- authenticated
- anon
- service_role
- auth.users
- auth.uid()

Test ortamına gerekli SQL dosyalarını
bağımlılık sırasına göre yükle.

- 01_schema.sql
- 02_business_rules.sql
- 03_rls_policies.sql
- 05_animal_management.sql
- 07_animal_deletion.sql
- 08_favorites.sql

Storage altyapısı bulunmayan PostgreSQL
ortamında Storage politikalarını ayrı değerlendir.

Test verilerini otomatik oluştur.

- İki standart kullanıcı
- Bir barınak yöneticisi
- Bir barınak
- Barınak yöneticisi üyeliği
- Yuva arayan hayvan
- Sahiplendirilmiş hayvan
- Tedavi altındaki hayvan

Yetkilendirme testlerinde SET LOCAL ROLE
ve request.jwt.claim.sub kullan.

Aktif kullanıcı kimliğini auth.uid()
üzerinden doğrula.

Beklenmeyen sonuçlarda RAISE EXCEPTION
ile testi başarısız hale getir.

Beklenen yetki ve benzersizlik hatalarını
ayrı ayrı kontrol et.

Test işlemlerini BEGIN ile başlat ve
ROLLBACK ile tamamla.

Üretim ortamındaki kayıtları değiştirme.

Bağımsız PostgreSQL testleri ile gerçek
Supabase Auth ve Storage servis testlerini
ayrı ayrı raporla.


9. Kalite kontrolleri

Aşağıdaki komutları çalıştır.

flutter analyze
flutter test
flutter test integration_test/favorites_flow_test.dart
git diff --check

Gerekli durumlarda hedef cihaz kimliğini belirt.

Boş test fonksiyonları oluşturma.
Koşulsuz skip kullanma.
Testleri yalnızca başarılı göstermek amacıyla
assertion ifadelerini kaldırma.

Gerçek servis testleri ile sahte veri
kullanılan testleri ayrı raporla.

Çalıştırılamayan testlerin nedenlerini belirt.

10. Sonuç raporu

Aşağıdaki bilgileri raporla.

- Oluşturulan dosyalar
- Güncellenen dosyalar
- Veritabanı değişiklikleri
- Başarılı test sayısı
- Başarısız test sayısı
- Çalıştırılmayan testler
- Flutter analiz sonucu
- Karşılaşılan sorunlar
- Uygulanan çözümler
- Eksik kalan gereksinimler
```

## Kabul Kriterleri

- AC-07.01 Kullanıcı hayvan kartından favorilere
  hayvan ekleyebilmelidir.
- AC-07.02 Kullanıcı detay ekranından favorilere
  hayvan ekleyebilmelidir.
- AC-07.03 Kullanıcı favorilerinden hayvan
  çıkarabilmelidir.
- AC-07.04 Kullanıcı favori hayvanlarını
  listeleyebilmelidir.
- AC-07.05 Tekrarlanan favori kaydı oluşmamalıdır.
- AC-07.06 Favori durumu bütün ilgili ekranlarda
  tutarlı olmalıdır.
- AC-07.07 Favoriler oturumlar arasında korunmalıdır.
- AC-07.08 Kullanıcı başka bir kullanıcının
  favorilerine erişememelidir.
- AC-07.09 Sahiplendirilen favori hayvanlar
  uygun durum etiketiyle gösterilmelidir.
- AC-07.10 Sahiplendirilen hayvanlara başvuru
  yapılamamalıdır.
- AC-07.11 Favori hayvan fotoğrafları doğru
  şekilde görüntülenmelidir.
- AC-07.12 Boş liste, hata ve yükleme durumları
  yönetilmelidir.
- AC-07.13 Arama ve filtreleme işlemleri favori
  durumunu bozmamalıdır.
- AC-07.14 Önceki modüller çalışmaya devam etmelidir.
- AC-07.15 Flutter analizinde hata bulunmamalıdır.
- AC-07.16 Otomatik testler başarılı olmalıdır.

## Beklenen Çıktılar

### Yeni Dosyalar

- supabase/sql/08_favorites.sql
- lib/repositories/favorite_repository.dart
- lib/providers/favorite_provider.dart
- lib/screens/favorites/favorites_screen.dart
- test/favorite_repository_test.dart
- test/favorite_provider_test.dart
- test/favorite_integration_widgets_test.dart
- test/favorites_screen_test.dart
- test/animal_photo_url_builder_test.dart
- integration_test/favorites_flow_test.dart
- supabase/tests/favorites_test.sql

### Güncellenecek Dosyalar

- lib/main.dart
- lib/screens/auth/auth_gate.dart
- lib/screens/home/user_main_screen.dart
- lib/screens/home/user_home_screen.dart
- lib/screens/animals/animal_explore_screen.dart
- lib/screens/animals/animal_detail_screen.dart
- lib/widgets/animal_card.dart

## İlgili Testler

- TC-12 Favorilere hayvan ekleme
- TC-13 Tekrarlanan favori kaydının engellenmesi
- TC-14 Favorilerden hayvan çıkarma
- Kullanıcı verilerinin izolasyonu
- Ekranlar arası durum senkronizasyonu
- Fotoğraf görüntüleme
- Oturum kalıcılığı
- RLS yetkilendirme kontrolleri
- Regresyon testleri
