# 01 – Proje Kurulumu ve Mimari

## Amaç

PatiYuva mobil uygulamasının Flutter projesini oluşturmak,
temel mimariyi kurmak ve kaynak kodların düzenli bir
klasör yapısında geliştirilmesini sağlamak.

## Bağlam

Aşağıdaki dokümanları referans al.

- prompts/README.md
- docs/01-proje-tanimi.md
- docs/03-teknik-mimari.md

## İlgili Gereksinimler

Tüm modüllerin ortak teknik altyapısı.

## Promptlar

### P-1.1 – Flutter projesinin oluşturulması

```text
Flutter ve Dart kullanarak PatiYuva isimli mobil
uygulamanın başlangıç projesini oluştur.

Mevcut GitHub proje klasörü içerisinde çalış.

Proje ayarları:

- Proje adı patiyuva_mobile olsun.
- Android ve iOS platformlarını desteklesin.
- Material 3 kullan.
- Null safety kurallarına uygun kod yaz.
- Mevcut docs ve prompts klasörlerini koru.
- Mevcut README.md dosyasının içeriğini koru.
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
docs/03-teknik-mimari.md dokümanına uygun şekilde
düzenle.

lib klasörü altında aşağıdaki klasörleri oluştur.

- models
- screens
- widgets
- repositories
- services
- providers
- utils
- theme

Her klasörün sorumluluğunu açıkla.

Henüz geliştirilmemiş modüller için gereksiz
sınıflar veya örnek veriler oluşturma.

Boş klasörlerin Git tarafından takip edilebilmesi
için gerektiğinde .gitkeep dosyası kullan.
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