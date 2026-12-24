# 01 – Proje Kurulumu ve Mimari

## Amaç

PatiYuva mobil uygulamasının Flutter projesini oluşturmak,
temel mimariyi kurmak ve kaynak kodların düzenli bir
klasör yapısında geliştirilmesini sağlamak.

## Bağlam

- prompts/README.md

Bu prompt, PatiYuva uygulamasının başlangıç projesini
ve teknik mimarisini sıfırdan oluşturmak amacıyla
hazırlanmıştır.

Uygulama Flutter ve Dart kullanılarak Android ve iOS
platformları için geliştirilecektir.

Teknik mimari:

- Arayüz: Flutter Material 3
- Programlama dili: Dart
- Durum yönetimi: ChangeNotifier
- Veri erişimi: Repository Pattern
- Backend: Supabase
- Veritabanı: PostgreSQL
- Kimlik doğrulama: Supabase Auth
- Dosya depolama: Supabase Storage

Bu aşamada yalnızca proje kurulumu ve temel klasör
yapısı hazırlanacaktır. Diğer teknolojilerin
entegrasyonu ilgili promptlarda gerçekleştirilecektir.

## İlgili Gereksinimler

Tüm modüllerin ortak teknik altyapısı.

## Promptlar

### P-1.1 – Flutter projesinin oluşturulması

```text
Flutter ve Dart kullanarak PatiYuva isimli mobil
uygulamanın başlangıç projesini oluştur.

Mevcut çalışma klasörü içerisinde sıfırdan bir
Flutter projesi oluştur.

Proje oluşturmak için aşağıdaki komutu kullan.

flutter create --project-name patiyuva_mobile --platforms=android,ios .

Çalışma klasörünün içerisinde ikinci bir proje
klasörü oluşturma.

Başka projelerin kaynak kodlarını inceleme veya
kopyalama.

Proje ayarları:

- Proje adı patiyuva_mobile olsun.
- Android ve iOS platformlarını desteklesin.
- Material 3 kullan.
- Null safety kurallarına uygun kod yaz.
- Mevcut prompts klasörünü ve içeriğini koru.
- Varsa mevcut dokümanları ve README.md
  dosyasının içeriğini koru.
- Varsayılan Flutter sayaç uygulamasını kaldır.
- Uygulama başlığını PatiYuva olarak belirle.
- Debug banner gösterilmesin.
- main.dart dosyasında PatiYuvaApp isimli
  StatelessWidget sınıfını oluştur.
- Başlangıç ekranında ortalanmış şekilde
  "PatiYuva" metni göster.
- Bu aşamada backend bağlantısı ve kullanıcı
  işlemleri oluşturma.
- Oluşturulan dosyaları ve çalıştırılması
  gereken terminal komutlarını belirt.
```

### P-1.2 – Klasör yapısının hazırlanması

```text
P-1.1 kapsamında oluşturulan Flutter projesini
katmanlı ve genişletilebilir bir mimariye uygun
şekilde düzenle.

lib klasörü altında aşağıdaki klasörleri oluştur.

- models
- screens
- widgets
- repositories
- services
- providers
- utils
- theme

Klasörlerin sorumlulukları aşağıdaki gibi olmalıdır.

models:
Veritabanı tablolarını temsil eden Dart veri
modellerini ve JSON dönüşümlerini içerir.

screens:
Uygulamanın kullanıcı arayüzü ekranlarını içerir.

widgets:
Birden fazla ekranda kullanılabilecek ortak
arayüz bileşenlerini içerir.

repositories:
Supabase üzerinden gerçekleştirilen veri okuma,
ekleme, güncelleme ve silme işlemlerini içerir.

services:
İş mantığına ilişkin servisleri ve uygulamanın
ihtiyaç duyduğu yardımcı servisleri içerir.

providers:
ChangeNotifier kullanılarak ekranların durum
yönetiminin gerçekleştirildiği sınıfları içerir.

utils:
Yardımcı fonksiyonları, doğrulama işlemlerini
ve ortak araçları içerir.

theme:
Renk paletini, yazı stillerini ve uygulamanın
ortak tema yapılandırmasını içerir.

Mimari kurallar:

- Arayüz, durum yönetimi ve veri erişimi
  sorumluluklarını birbirinden ayır.
- Ekranlarda doğrudan Supabase sorgusu çalıştırma.
- Veritabanı işlemlerini Repository Pattern
  kullanarak gerçekleştir.
- Durum yönetimi için ChangeNotifier kullan.
- Model sınıflarına arayüz kodu ekleme.
- İş kurallarını widget sınıflarına yerleştirme.
- Gereksiz mimari katmanlar oluşturma.
- Dosya isimlerinde snake_case kullan.
- Sınıf isimlerinde PascalCase kullan.
- Değişken ve metot isimlerinde camelCase kullan.

Bu aşamada yalnızca klasörleri oluştur.
Henüz geliştirilmeyen modüller için örnek sınıflar,
örnek veriler veya gereksiz bağımlılıklar ekleme.

Boş klasörlerin Git tarafından takip edilebilmesi
için .gitkeep dosyası oluştur.
```

### P-1.3 – Başlangıç ekranı ve kod düzeni

```text
Uygulamanın başlangıç ekranını main.dart
dosyasından ayır.

lib/screens/start_screen.dart dosyasında
StartScreen isimli bir StatelessWidget oluştur.

- Scaffold kullan.
- SafeArea kullan.
- Ekranın merkezinde PatiYuva metni göster.
- MaterialApp içerisindeki home özelliğini
  StartScreen olarak belirle.
- main.dart yalnızca uygulamanın başlatılması
  ve temel yapılandırmasından sorumlu olsun.
- Mümkün olan yerlerde const kullan.
- Varsayılan sayaç uygulamasına ait widget
  testini kaldır ve başlangıç ekranına uygun
  bir widget testi oluştur.
- Renk ve tema özelleştirmesi yapma.
- MaterialApp title değerini PatiYuva olarak ayarla.
- debugShowCheckedModeBanner değerini false yap.
- ThemeData içerisinde useMaterial3 değerini true yap.
- StartScreen içerisinde sırasıyla Scaffold,
  SafeArea, Center ve Text widgetlarını kullan.
- Text widgetının içeriği yalnızca PatiYuva olsun.
- Bu aşamada logo, görsel, buton, animasyon veya
  navigasyon ekleme.
- Widget testini test/widget_test.dart dosyasında
  oluştur.
- Widget testinde PatiYuvaApp sınıfını çalıştır.
- PatiYuva metninin ekranda tam olarak bir kez
  bulunduğunu doğrula.
- Dart dosyalarını dart format ile biçimlendir.
- Kodları flutter analyze ile kontrol et.
- Widget testini flutter test ile çalıştır.
```

## Kabul Kriterleri

- AC-1.1 Flutter projesi mevcut dokümanlar
  korunarak oluşturulmalıdır.
- AC-1.2 Uygulama Android emülatöründe
  açılabilmelidir.
- AC-1.3 Başlangıç ekranında PatiYuva
  metni görünmelidir.
- AC-1.4 Varsayılan sayaç uygulaması
  bulunmamalıdır.
- AC-1.5 Belirlenen klasör yapısı oluşturulmalıdır.
- AC-1.6 Debug banner görünmemelidir.
- AC-1.7 Kod analizinde hata ve uyarı bulunmamalıdır.
- AC-1.8 Başlangıç ekranı widget testi
  başarıyla tamamlanmalıdır.

## Kapsam Dışı

- Supabase bağlantısı
- Kullanıcı giriş ve kayıt işlemleri
- Veritabanı işlemleri
- Özel tema ve renk seçimi
- Modüllere ait iş kuralları

## Beklenen Çıktılar

- pubspec.yaml
- lib/main.dart
- lib/screens/start_screen.dart
- test/widget_test.dart
- Android ve iOS proje yapılandırmaları
- Teknik mimariye uygun klasör yapısı

## İlgili Testler

Başlangıç ekranının açılması ve PatiYuva
metninin görüntülenmesi widget testi ile
doğrulanacaktır.

## Uygulama ve Doğrulama Sonuçları

- P-1.1 kapsamında Flutter projesi oluşturuldu.
- P-1.2 kapsamında teknik mimariye uygun klasör
  yapısı hazırlandı.
- P-1.3 kapsamında başlangıç ekranı ayrı bir
  sınıfa taşındı ve widget testi yazıldı.

## Oluşturulan Temel Dosyalar

- lib/main.dart
- lib/screens/start_screen.dart
- test/widget_test.dart

## Test Sonuçları

- flutter analyze: Hata veya uyarı bulunmadı.
- flutter test: 1 test başarıyla tamamlandı.
- Android emülatöründe uygulamanın açılması doğrulandı.