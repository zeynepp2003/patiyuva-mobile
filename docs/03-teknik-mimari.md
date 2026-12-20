# PatiYuva – Teknik Mimari

## 1. Genel Mimari

PatiYuva, Flutter ve Dart kullanılarak geliştirilecek
bir mobil uygulamadır. Uygulamada katmanlı mimari
yaklaşımı kullanılacaktır.

Arayüz, iş kuralları ve veri erişim işlemleri ayrı
sınıflarda ele alınacaktır. Böylece kodun okunabilirliği,
test edilebilirliği ve bakım kolaylığı artırılacaktır.

Backend işlemleri Supabase üzerinden gerçekleştirilecek
ve uygulama verileri PostgreSQL veritabanında saklanacaktır.

## 2. Proje Klasör Yapısı

Uygulamanın kaynak kodları lib klasörü altında
aşağıdaki şekilde düzenlenecektir.

- models/ – Veri modelleri
- screens/ – Uygulama ekranları
- widgets/ – Tekrar kullanılabilir arayüz bileşenleri
- repositories/ – Veritabanı erişim işlemleri
- services/ – İş kuralları ve servis işlemleri
- providers/ – Durum yönetimi
- utils/ – Yardımcı fonksiyonlar ve doğrulama işlemleri
- theme/ – Renk, yazı tipi ve tema tanımları
- main.dart – Uygulamanın başlangıç noktası

## 3. Veri Modelleri

Veritabanındaki temel varlıklar Dart sınıfları ile
temsil edilecektir.

Örneğin Animal, UserProfile, Shelter, AdoptionApplication,
Task ve HealthRecord sınıfları oluşturulacaktır.

Supabase üzerinden alınan veriler fromJson metodu ile
Dart nesnelerine dönüştürülecek, veritabanına gönderilecek
veriler ise toJson metodu ile hazırlanacaktır.

## 4. Veri Erişimi

Veritabanı işlemlerinde Repository tasarım kalıbı
kullanılacaktır.

Her modülün veri erişim işlemleri ilgili repository
sınıfında gerçekleştirilecektir. Ekran sınıfları
doğrudan veritabanı sorgusu çalıştırmayacaktır.

Örnek repository sınıfları:

- AnimalRepository
- FavoriteRepository
- AdoptionRepository
- TaskRepository
- HealthRepository
- ShelterRepository

Bu sınıflar ilgili verilerin eklenmesi, listelenmesi,
güncellenmesi ve silinmesinden sorumlu olacaktır.

## 5. Durum Yönetimi

Uygulamanın durum yönetiminde ChangeNotifier
kullanılacaktır.

Verilerde meydana gelen değişiklikler notifyListeners()
metodu ile ilgili arayüz bileşenlerine bildirilecektir.

Her modül kendi durumunu yönetecek ve aşağıdaki
durumları ele alacaktır.

- Verilerin yüklenmesi
- Verilerin başarılı şekilde alınması
- Veri bulunamaması
- Hata oluşması

## 6. Servis Katmanı

Uygulamanın iş kuralları servis sınıflarında
tanımlanacaktır.

Hayvan ve kullanıcı uyumluluk puanının hesaplanması,
kimlik doğrulama işlemleri ve dosya yükleme gibi
işlemler ilgili servisler üzerinden gerçekleştirilecektir.

Örnek servis sınıfları:

- AuthService
- CompatibilityService
- StorageService

## 7. Kimlik Doğrulama ve Yetkilendirme

Kullanıcı kayıt, giriş ve çıkış işlemleri Supabase Auth
üzerinden gerçekleştirilecektir.

Uygulamada dört farklı kullanıcı rolü bulunacaktır.

- Kullanıcı
- Gönüllü
- Veteriner
- Barınak yöneticisi

Kullanıcılar giriş yaptıktan sonra rollerine uygun
ekranlara yönlendirilecektir.

Veritabanı seviyesindeki erişim kontrolleri Row Level
Security (RLS) politikaları ile sağlanacaktır.

Kullanıcılar kendi rollerini doğrudan değiştiremeyecek
ve yetkileri dışında kalan verilere erişemeyecektir.

## 8. Veri Akışı

Uygulamadaki veri akışı, hayvan listeleme işlemi
üzerinden aşağıdaki şekilde açıklanabilir.

1. Kullanıcı hayvan listeleme ekranını açar.
2. AnimalProvider, hayvan listesinin yüklenmesini başlatır.
3. AnimalRepository, Supabase üzerinden verileri alır.
4. Gelen veriler Animal nesnelerine dönüştürülür.
5. AnimalProvider listeyi günceller.
6. notifyListeners() metodu çağrılır.
7. Arayüz güncel hayvan listesini gösterir.

## 9. Hata Yönetimi

Asenkron işlemlerde async ve await yapıları
kullanılacaktır. Oluşabilecek hatalar try-catch
blokları ile yönetilecektir.

Kullanıcıya bağlantı hataları, eksik bilgiler ve
başarısız işlemler hakkında anlaşılır Türkçe
mesajlar gösterilecektir.

## 10. Kodlama Standartları

- Sınıf ve değişken isimleri İngilizce olacaktır.
- Kullanıcı arayüzü Türkçe olacaktır.
- Sınıf isimlerinde PascalCase kullanılacaktır.
- Metot ve değişken isimlerinde camelCase kullanılacaktır.
- Dosya isimlerinde snake_case kullanılacaktır.
- Tekrarlanan arayüz bileşenleri ayrı widget
  sınıflarında tanımlanacaktır.
- İş kuralları arayüz kodlarından ayrı tutulacaktır.
- Kaynak kodlarında ilgili prompt numaralarına
  yorum satırı olarak yer verilecektir.

## 11. Test Yaklaşımı

İş kurallarının doğruluğunu kontrol etmek amacıyla
birim testleri, arayüz bileşenlerinin davranışlarını
kontrol etmek amacıyla widget testleri yazılacaktır.

Testler ilgili kabul kriterleri ile ilişkilendirilecektir.

Kod analizi ve test işlemlerinde flutter analyze
ve flutter test komutları kullanılacaktır.