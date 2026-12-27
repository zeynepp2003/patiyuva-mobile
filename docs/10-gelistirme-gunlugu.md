# 10 – Geliştirme Günlüğü

## Amaç

Bu doküman, PatiYuva mobil uygulamasının geliştirilmesi
sırasında gerçekleştirilen çalışmaları, alınan teknik
kararları, karşılaşılan sorunları ve uygulanan çözümleri
kayıt altına almak amacıyla hazırlanmıştır.

Geliştirme sürecinde Prompt Driven Development (PDD)
yaklaşımı kullanılmıştır.

İlk geliştirme aşamalarına ait kayıtlar Git geçmişi
ve gerçekleştirilen çalışmalar esas alınarak
25 Aralık 2026 tarihinde derlenmiştir.

## 9 Aralık 2026 – Proje Deposunun Oluşturulması

PatiYuva mobil uygulaması için GitHub deposu
oluşturuldu.

Projenin sürüm kontrolü için Git kullanılmasına
karar verildi.

İlgili commit:

- dff09f2

## 20 Aralık 2026 – Proje Analizi ve Teknik Tasarım

### Gerçekleştirilen Çalışmalar

- Projenin amacı ve kapsamı belirlendi.
- Kullanıcı rolleri tanımlandı.
- Fonksiyonel gereksinimler hazırlandı.
- Teknik mimari belirlendi.
- Veritabanı tabloları ve ilişkileri tasarlandı.
- Kimlik doğrulama ve yetkilendirme kuralları oluşturuldu.

### Alınan Teknik Kararlar

- Mobil uygulama Flutter ve Dart ile geliştirilecektir.
- Backend hizmeti olarak Supabase kullanılacaktır.
- Veritabanı olarak PostgreSQL kullanılacaktır.
- Durum yönetimi ChangeNotifier ile sağlanacaktır.
- Veri erişim işlemlerinde Repository Pattern uygulanacaktır.
- Kullanıcı yetkilendirmesi backend seviyesinde
  kontrol edilecektir.

### İlgili Commitler

- fd410f1
- 0c18888
- c12776d
- b5f2cab
- cd7cafc

## 21 Aralık 2026 – Gereksinimler ve PDD Yapısı

### Gerçekleştirilen Çalışmalar

- Mobil ekranlar ve kullanıcı akışları belirlendi.
- Test planı hazırlandı.
- Dokuz uygulama modülünün gereksinimleri tanımlandı.
- Modüllere ait iş kuralları ve kabul kriterleri oluşturuldu.
- Prompt dosyalarının düzeni belirlendi.
- Yapay zekâya verilecek genel geliştirme kuralları hazırlandı.

### İzlenebilirlik

Geliştirme sürecinin takip edilebilmesi için
numaralandırma sistemi kullanıldı.

- FR – Fonksiyonel gereksinimler
- S – Uygulama ekranları
- P – Geliştirme promptları
- TC – Test senaryoları

### İlgili Commitler

- 9276c5d
- fdd12a7
- ee294d0
- 985efc1
- 49d7906

## 21 Aralık 2026 – P01 Proje Kurulumu

### Gerçekleştirilen Çalışmalar

- Flutter proje yapılandırması oluşturuldu.
- Android ve iOS platformları yapılandırıldı.
- Katmanlı klasör yapısı hazırlandı.
- Uygulamanın başlangıç ekranı oluşturuldu.
- Başlangıç ekranına ait widget testi hazırlandı.

### İlgili Commitler

- 3218477
- b7fb5c0

## 21 Aralık 2026 – P02 Veri Modelleri

### Gerçekleştirilen Çalışmalar

Veritabanı tasarımına uygun 18 veri modeli
oluşturuldu.

Model alanlarının veri tipleri, zorunluluk durumları
ve veritabanı sütunlarıyla uyumu kontrol edildi.

JSON dönüşümlerinin doğrulanması amacıyla
birim testleri hazırlandı.

### Test Sonuçları

- Veri modelleri için 26 birim testi oluşturuldu.
- Başlangıç ekranı testiyle birlikte 27 test geçti.
- Flutter analizinde hata tespit edilmedi.

### İlgili Commitler

- 3e2a821
- 61aa359

## 21 Aralık 2026 – P03 Supabase ve Veritabanı

### Gerçekleştirilen Çalışmalar

- Supabase projesi oluşturuldu.
- PostgreSQL veritabanı şeması hazırlandı.
- 18 ilişkili tablo oluşturuldu.
- Birincil ve yabancı anahtarlar tanımlandı.
- Veri bütünlüğü kuralları oluşturuldu.
- Sahiplendirme işlemlerine ait iş kuralları hazırlandı.
- Barınak kapasitesi kontrolleri tanımlandı.
- Gönüllü görevlerine ait kontroller oluşturuldu.
- Row Level Security etkinleştirildi.
- Rol bazlı erişim politikaları tanımlandı.
- Flutter ve Supabase bağlantısı yapılandırıldı.

### Alınan Teknik Kararlar

Supabase bağlantı bilgilerinin uygulamaya
--dart-define parametreleri üzerinden verilmesine
karar verildi.

Veritabanı işlemlerinin ekranlardan bağımsız
repository sınıfları üzerinden gerçekleştirilmesi
planlandı.

SQL dosyaları yeniden kurulum ve sürüm kontrolü
amacıyla proje içerisinde saklandı.

### İlgili Commitler

- ce20141
- 91ff5ff
- 88091fd
- b700391
- 881ab5a
- 5e907cc
- 31d733c

## 24 Aralık 2026 – Yeniden Üretilebilirlik Kontrolü

### Gerçekleştirilen Çalışmalar

İlk üç geliştirme aşamasına ait promptlar
yeniden üretilebilirlik açısından incelendi.

Oluşturulan projelerin klasör yapıları, veri
modelleri, teknik mimarileri ve veritabanı
gereksinimleri değerlendirildi.

Belirsiz kalan açıklamalar detaylandırıldı.

### İlgili Commit

- cc67a9c

## 24 Aralık 2026 – P04 Tema ve Ortak Bileşenler

### Gerçekleştirilen Çalışmalar

- Arayüz tasarım standartları belirlendi.
- Uygulama renk paleti oluşturuldu.
- Material 3 tabanlı uygulama teması hazırlandı.
- Ortak metin giriş bileşeni oluşturuldu.
- Birincil ve ikincil butonlar oluşturuldu.
- Yüklenme görünümü hazırlandı.
- Hata görünümü hazırlandı.
- Boş veri görünümü hazırlandı.
- Başlangıç ekranı tema ile uyumlu hâle getirildi.
- Ortak bileşenlere ait widget testleri oluşturuldu.

### Alınan Teknik Kararlar

Ekranlar arasında tasarım tutarlılığını sağlamak
ve kod tekrarını azaltmak amacıyla ortak arayüz
bileşenleri kullanıldı.

### İlgili Commitler

- 255e0f5
- a72b85e
- 0ec8577

## 24 Aralık 2026 – Android İnternet İzni

Android uygulamasının uzaktaki backend servisine
erişebilmesi için AndroidManifest.xml dosyasına
internet izni eklendi.

İlgili Supabase bağlantı promptu güncellendi.

### İlgili Commit

- 94236f6

## 24 Aralık 2026 – P05 Kimlik Doğrulama ve Profil

### Gerçekleştirilen Çalışmalar

- Form doğrulama metotları oluşturuldu.
- AuthRepository sınıfı hazırlandı.
- ProfileRepository sınıfı hazırlandı.
- AuthProvider sınıfı oluşturuldu.
- Kullanıcı kayıt ekranı geliştirildi.
- Kullanıcı giriş ekranı geliştirildi.
- Oturum kontrol mekanizması oluşturuldu.
- Rol bazlı ekran yönlendirmesi gerçekleştirildi.
- Dört kullanıcı rolüne ait ana ekranlar hazırlandı.
- Profil görüntüleme ve güncelleme işlemleri geliştirildi.
- Profil fotoğrafı seçme ve yükleme işlemleri eklendi.
- Supabase Storage erişim politikaları oluşturuldu.
- E-posta doğrulama sayfası hazırlandı.
- GitHub Pages yapılandırması oluşturuldu.

### Test Sürecinde Karşılaşılan Sorun

Profil ekranına ait widget testlerinde kullanılan
pickImage parametresinin ilgili ekranın
constructor tanımında bulunmadığı tespit edildi.

### Uygulanan Çözüm

Profil ekranı ile widget testleri arasındaki
parametre uyumsuzluğu giderildi.

Analiz ve test işlemleri tekrar gerçekleştirildi.

### Test Sonuçları

- Form doğrulama testleri başarılı oldu.
- AuthProvider testleri başarılı oldu.
- Kimlik doğrulama ve profil ekranı testleri
  başarılı oldu.
- Toplam 118 otomatik test geçti.
- Flutter analizinde hata tespit edilmedi.

### İlgili Commitler

- d6494d8
- bc0da96
- 851d1b6
- eece940
- b07434d
- 99b1faa

## 24 Aralık 2026 – P05 Yeniden Üretim Denemeleri

### Gerçekleştirilen Çalışmalar

Hazırlanan prompt dosyaları ayrı bir proje
klasöründe Cursor kullanılarak yeniden uygulandı.

Ana projenin kaynak kodları yeni proje klasörüne
kopyalanmadı.

Yeniden oluşturulan uygulamanın arayüzü,
dosya yapısı ve test sonuçları incelendi.

### Tespit Edilen Farklılıklar

- Bazı arayüz bileşenlerinin görünümünde
  farklılıklar oluştu.
- Profil fotoğrafının kaydetme sonrasında
  görüntülenmesinde sorun gözlemlendi.
- Oluşturulan otomatik testlerin sayısı
  ana projeden farklı oldu.

### Uygulanan Çözüm

Arayüz bileşenleri, profil yönetimi ve
test senaryolarına ait promptlar detaylandırıldı.

Güncellenen promptlarla yeni bir proje
oluşturularak tekrar kontrol gerçekleştirildi.

### Test Sonuçları

- Üçüncü denemede 78 otomatik test geçti.
- Dördüncü denemede 118 otomatik test geçti.
- Dördüncü denemede Flutter analizinde
  hata tespit edilmedi.

### İlgili Commit

- 6ff3868

## 24 Aralık 2026 – E-posta Doğrulama ve Manuel Testler

### Gerçekleştirilen Çalışmalar

- GitHub Actions üzerinden doğrulama sayfası yayımlandı.
- Gmail SMTP yapılandırması gerçekleştirildi.
- Türkçe doğrulama e-postası hazırlandı.
- Gerçek kullanıcı hesabı üzerinden kayıt ve
  giriş işlemleri test edildi.

### Karşılaşılan Sorun

Android emülatöründe Supabase sunucusuna
erişim sırasında ağ bağlantısı hatası alındı.

### Uygulanan Çözüm

Emülatör kayıtlı anlık görüntü yüklenmeden
özel DNS ayarlarıyla yeniden başlatıldı.

Supabase erişimi tekrar kontrol edildi ve
bağlantının sağlandığı doğrulandı.

### Manuel Test Sonuçları

- Kullanıcı kaydı başarılı oldu.
- Doğrulama e-postası gönderildi.
- Doğrulama öncesinde giriş engellendi.
- E-posta doğrulama gerçekleştirildi.
- Doğrulama sonrasında giriş yapıldı.
- Profil bilgileri güncellendi.
- Profil fotoğrafının korunduğu doğrulandı.
- Oturum kalıcılığı doğrulandı.
- Oturum kapatma işlemi gerçekleştirildi.

### Gözlemler

Doğrulama e-postasının spam klasörüne
düşebildiği gözlemlendi.

Ağ bağlantısının sağlanamadığı durumlarda
uygulama başlangıç ekranındaki bekleme
süresinin iyileştirilmesi gerektiği belirlendi.

## 25 Aralık 2026 – Test Sonuçlarının Belgelenmesi

E-posta doğrulama yapılandırması, güvenlik
kuralları, kullanıcı akışı ve manuel test
sonuçları dokümante edildi.

### İlgili Commit

- 1e5a414

## 25-26 Aralık 2026 – P06 Hayvan Yönetimi

### Gerçekleştirilen Çalışmalar

- Hayvan veri erişim katmanı oluşturuldu.
- Hayvan yaş hesaplama ve form doğrulama
  yardımcı sınıfları geliştirildi.
- ChangeNotifier tabanlı durum yönetimi oluşturuldu.
- Kullanıcı ana sayfası ve alt navigasyon geliştirildi.
- Hayvan keşfet, arama ve filtreleme ekranları oluşturuldu.
- Hayvan detay ekranı ve fotoğraf galerisi geliştirildi.
- Barınak yöneticisi ana ekranı oluşturuldu.
- Barınak kapasitesi ve doluluk bilgileri gösterildi.
- Hayvan ekleme ve düzenleme işlemleri gerçekleştirildi.
- Hayvan bakım ihtiyaçları forma dahil edildi.
- Fotoğraf yükleme, görüntüleme, ana fotoğraf
  belirleme ve silme işlemleri geliştirildi.
- Veri bütünlüğünü koruyan hayvan silme
  işlemleri oluşturuldu.

### Teknik Kararlar

- Veri erişiminde Repository Pattern kullanıldı.
- Durum yönetiminde ChangeNotifier tercih edildi.
- Hayvan ve bakım bilgilerinin birlikte kaydedilmesi
  için PostgreSQL fonksiyonları oluşturuldu.
- Fotoğraflar için animal-photos isimli private
  Supabase Storage bucket kullanıldı.
- Fotoğraf erişiminde süreli imzalı URL kullanıldı.
- Dosya adlarında UUID tercih edildi.
- Fotoğraf boyutu 5 MB ile sınırlandırıldı.
- JPEG ve PNG dosya biçimleri desteklendi.
- Barınak bazlı yetkilendirme için RLS
  politikaları oluşturuldu.
- Sahiplendirilmiş ve ilişkili geçmiş kayıtları
  bulunan hayvanların silinmesi engellendi.

### Karşılaşılan Sorunlar ve Çözümler

Bakım ihtiyaçları formunda ListTile bileşeninin
arka plan ve dokunma efektleriyle ilgili Flutter
hatası tespit edildi. Material bileşeni kullanılarak
sorun giderildi.

Fotoğraf testlerinde geçersiz Base64 verisi
nedeniyle test yükleme hatası oluştu.
Test verisi düzeltilerek sorun giderildi.

Yüklenen hayvan fotoğraflarının yalnızca fotoğraf
yönetimi ekranında görüntülendiği tespit edildi.
İmzalı URL oluşturma mekanizması ilgili listeleme
ve detay ekranlarına entegre edildi.

### Otomatik Test Sonuçları

- Flutter analyze sonucunda hata tespit edilmedi.
- Proje genelinde 775 birim ve widget testi geçti.
- Hayvan yönetimi entegrasyon testi geçti.
- Hayvan keşfet entegrasyon testi geçti.
- Git diff kontrolünde hata tespit edilmedi.

### Manuel Test Sonuçları

- Barınak yöneticisi hesabıyla giriş yapıldı.
- Barınak bilgilerinin görüntülendiği doğrulandı.
- Yeni hayvan kaydı oluşturuldu.
- Hayvan bilgilerinin güncellendiği doğrulandı.
- Kapasite ve boş yer bilgilerinin güncellendiği görüldü.
- Hayvan fotoğrafı yükleme işlemi gerçekleştirildi.
- Fotoğrafların kullanıcı ve yönetici ekranlarında
  görüntülendiği doğrulandı.
- Tam ekran fotoğraf görüntüleme kontrol edildi.

### İlgili Commitler

- 316ca86
- b25238a
- c1b54b1
- 9288795
- c8ed7aa
- deb61d6
- 0ef54e9
- e0909a7

## 26 Aralık 2026 – P06 Yeniden Üretilebilirlik Kontrolü

### Testin Amacı

Hazırlanan prompt dosyalarının bağımsız bir
yapay zeka geliştirme aracına verilmesiyle
projenin yeniden üretilebilirliğini değerlendirmek.

### Uygulanan Yöntem

- Orijinal projeden bağımsız bir çalışma
  klasörü oluşturuldu.
- P01-P06 prompt dosyaları kullanıldı.
- Grok Build üzerinden yeniden üretim
  denemesi gerçekleştirildi.
- Üretilen kaynak kodlar ve proje yapısı incelendi.
- Flutter analiz ve otomatik testleri çalıştırıldı.
- Android emülatöründe arayüz ve kullanıcı
  akışları karşılaştırıldı.

### Yeniden Üretilen Projenin Test Sonuçları

- Flutter analyze sonucunda hata tespit edilmedi.
- 206 otomatik test geçti.
- Uygulama Android emülatöründe çalıştırıldı.
- Mevcut Supabase projesine bağlantı sağlandı.

### Tespit Edilen Farklılıklar

- Yönetici ana ekranının görsel tasarımında
  farklılıklar gözlemlendi.
- Hayvan kartlarının ve filtre bileşenlerinin
  görsel ayrıntılarında farklılıklar bulundu.
- Ana fotoğrafların bazı listeleme ekranlarında
  görüntülenmediği tespit edildi.
- Hayvan silme fonksiyonlarının dönüş tiplerinde
  mevcut veritabanıyla uyumsuzluk belirlendi.
- Bazı entegrasyon testlerinin boş bırakıldığı
  ve çalıştırılmadan atlandığı görüldü.
- SQL test dosyalarının çalıştırılabilir senaryolar
  yerine açıklamalardan oluştuğu tespit edildi.

### Prompt İyileştirmeleri

- P-6.8 kapsamında yönetici ekranının görsel
  kabul kriterleri detaylandırıldı.
- P-6.10 kapsamında fotoğraf görüntüleme ve
  ekranlar arası tutarlılık gereksinimleri genişletildi.
- P-6.11 kapsamında PostgreSQL fonksiyonlarının
  parametreleri ve dönüş tipleri açıkça tanımlandı.
- P-6.12 kapsamında çalıştırılabilir entegrasyon
  ve veritabanı testlerinin gereksinimleri detaylandırıldı.

### Değerlendirme

Yeniden üretim denemesinde temel mimarinin,
veri modellerinin ve kullanıcı akışlarının önemli
bir bölümünün oluşturulabildiği gözlemlendi.

Tespit edilen farklılıklar doğrultusunda prompt
dokümanı güncellendi.

Güncellenen promptların yeniden üretilebilirlik
sonuçları sonraki doğrulama çalışmasında
değerlendirilecektir.

## 27 Aralık 2026 – P07 Favoriler

### Gerçekleştirilen Çalışmalar

- Favoriler modülünün gereksinimleri ve kabul
  kriterleri belirlendi.
- Favori veri erişim katmanı oluşturuldu.
- ChangeNotifier tabanlı favori durum yönetimi
  geliştirildi.
- Favorilere ekleme ve favorilerden çıkarma
  işlemleri gerçekleştirildi.
- Ana sayfa, keşfet ve hayvan detay ekranlarına
  favori işlemleri entegre edildi.
- Favorilerim ekranı oluşturuldu.
- Favori sayısının dinamik olarak gösterilmesi sağlandı.
- Favori hayvanların ana fotoğrafları görüntülendi.
- Sayfalama ve aşağı çekerek yenileme özellikleri
  geliştirildi.
- Boş liste, yükleme ve hata durumları oluşturuldu.
- Sahiplendirilmiş favori hayvanlar için durum
  etiketi eklendi.
- Kullanıcı oturumları arasında favori bilgilerinin
  korunması sağlandı.

### İlgili Gereksinimler

- FR-13 – Favorilere hayvan ekleme
- FR-14 – Favorilerden hayvan çıkarma
- FR-15 – Favori hayvanları listeleme
- FR-16 – Tekrarlanan favori kayıtlarını engelleme

### Teknik Kararlar

- Mevcut Favorite modeli ve favorites tablosu
  kullanıldı.
- Veri erişimi FavoriteRepository içerisinde
  gerçekleştirildi.
- Favori bilgilerinin merkezi yönetimi için
  FavoriteProvider oluşturuldu.
- Favori hayvan kimlikleri Set veri yapısında tutuldu.
- Aynı hayvan üzerinde tekrarlanan işlemler
  engellendi.
- Farklı hayvanlar üzerinde eş zamanlı işlemler
  desteklendi.
- Kullanıcı oturumuna bağlı provider yaşam
  döngüsü oluşturuldu.
- Eski asenkron sorguların güncel verileri
  değiştirmesi engellendi.
- Favori listesinin sayfa boyutu 12 kayıt
  olarak belirlendi.
- Kartların görüntülenmesinde mevcut AnimalCard
  bileşeni yeniden kullanıldı.
- Fotoğraf erişimi için AnimalPhotoUrlBuilder
  bileşeni kullanıldı.
- Ekranlar arası durum tutarlılığı ortak
  FavoriteProvider üzerinden sağlandı.

### Veritabanı ve Yetkilendirme

- Kullanıcıların yalnızca kendi favorilerini
  yönetebilmesi sağlandı.
- Kullanıcı kimliği auth.uid() üzerinden doğrulandı.
- Tekrarlanan kayıtların engellenmesi için mevcut
  UNIQUE (user_id, animal_id) kısıtı korundu.
- Yalnızca available durumundaki hayvanların
  favorilere eklenmesine izin verildi.
- Önceden favorilere eklenen hayvanların
  sahiplendirildikten sonra görüntülenebilmesi sağlandı.
- Hayvan silindiğinde ilişkili favori kayıtlarının
  kaldırılması doğrulandı.

### Karşılaşılan Sorunlar ve Çözümler

Favorilere ekleme işlemi sırasında PostgreSQL
42P17 infinite recursion hatası alındı.

animals_select ve favorites_insert_own
politikaları arasındaki karşılıklı tablo
erişiminin sonsuz özyinelemeye neden olduğu
tespit edildi.

Favori sahipliğini kontrol eden
private.is_own_favorite fonksiyonu oluşturuldu.

Fonksiyon SECURITY DEFINER olarak tanımlandı.
Arama yolu sınırlandırıldı ve çalıştırma
izinleri düzenlendi.

Mevcut RLS korumaları devre dışı bırakılmadan
sorun giderildi.

Android emülatöründeki entegrasyon testlerinde
görünür ekran alanının dışında kalan hayvan
kartlarına erişim sorunu yaşandı.

Kaydırılabilir alanlarda scrollUntilVisible
kullanılarak ilgili karta erişim sağlandı.

Arama temizleme işleminin doğrulanmasında
mevcut arayüzdeki temizleme butonu kullanıldı.

### Birim ve Widget Test Sonuçları

- FavoriteRepository için 26 test geçti.
- FavoriteProvider için 43 test geçti.
- Favori ekran entegrasyonu için 16 test geçti.
- Favorilerim ekranı için 24 test geçti.
- İmzalı fotoğraf URL yönetimi için 10 test geçti.
- P07 kapsamında 119 yeni test eklendi.
- Proje genelinde 894 Flutter testi geçti.
- Flutter analyze sonucunda hata ve uyarı
  tespit edilmedi.

### Entegrasyon Testleri

Android 14 API 34 emülatöründe kontrollü
test verileri ve gerçek uygulama ekranları
kullanılarak aşağıdaki akışlar doğrulandı.

- Ana sayfadan favorilere hayvan ekleme
- Favorilerim ekranında ilgili hayvanı görüntüleme
- Favorilerden hayvan detayına geçiş
- Detay ekranından favoriyi kaldırma
- Ana sayfadaki favori durumunun güncellenmesi
- Keşfet ekranında arama ve filtreleme
- Filtre değişikliklerinde favori durumunun korunması
- Favorilerden çıkarma işleminin keşfet
  ekranına yansıması

Favoriler modülüne ait iki entegrasyon
testi başarıyla tamamlandı.

### Veritabanı Test Sonuçları

Docker üzerinde PostgreSQL 17 kullanılarak
bağımsız bir test ortamı oluşturuldu.

Supabase kullanıcı rollerinin ve auth.uid()
fonksiyonunun davranışı test ortamında
taklit edildi.

- 18 veritabanı tablosu doğrulandı.
- 18 tabloda RLS etkinliği doğrulandı.
- Hayvan ve favori tablolarına ait 7 erişim
  politikası kontrol edildi.
- 14 çalıştırılabilir SQL test senaryosu geçti.

Yetkilendirme kontrolleri authenticated ve
anon rolleri kullanılarak gerçekleştirildi.

Test verileri işlem sonunda ROLLBACK
ile geri alındı.

Bağımsız PostgreSQL ortamındaki testler
gerçek Supabase Auth ve Storage servislerini
kapsamamaktadır.

### Manuel Test Sonuçları

- Standart kullanıcı hesabıyla giriş yapıldı.
- Favorilere hayvan ekleme işlemi gerçekleştirildi.
- Favorilerim ekranında kayıtlar görüntülendi.
- Favorilerden çıkarma işlemi kontrol edildi.
- Ekranlar arasındaki favori değişiklikleri
  kontrol edildi.
- Boş favori listesi görünümü incelendi.
- Hayvanları Keşfet butonunun çalışması
  kontrol edildi.

### İlgili Test Senaryoları

- TC-12 – Favorilere hayvan ekleme
- TC-13 – Tekrarlanan favori kaydının engellenmesi
- TC-14 – Favorilerden hayvan çıkarma

### Değerlendirme

Favoriler modülü mevcut uygulama mimarisi
ve tasarım bileşenleriyle bütünleştirildi.

Veri bütünlüğü, kullanıcı bazlı erişim,
ekranlar arası durum tutarlılığı ve hata
yönetimi farklı test seviyelerinde doğrulandı.
