# 04 – Tema ve Arayüz Tasarımı

## Amaç

PatiYuva uygulamasında kullanılacak renk paletini,
yazı stillerini, tema ayarlarını ve ortak arayüz
bileşenlerini oluşturmak.

Uygulamanın farklı ekranlarında aynı tasarım
özelliklerinin kullanılmasını ve arayüz kodlarının
tekrar kullanılabilir olmasını sağlamak.

## Bağlam

- prompts/README.md
- prompts/01-mimari-ve-kurulum.md
- prompts/02-veri-modelleri.md
- prompts/03-supabase-ve-veritabani.md

Uygulamada sıcak, sade ve doğal bir görünüm
oluşturulacaktır.

Ana renk olarak adaçayı yeşili, yardımcı renk
olarak pudra pembesi kullanılacaktır.

Bu aşamada belirlenen tasarım kuralları sonraki
modüllerde oluşturulacak ekranlarda da uygulanacaktır.

## İlgili Gereksinimler

Uygulamanın bütün modüllerinde kullanılacak
ortak arayüz altyapısı.

## Promptlar

### P-4.1 – Renk paletinin oluşturulması

```text
PatiYuva Flutter uygulaması için merkezi bir renk
paleti oluştur.

lib/theme/app_colors.dart dosyasında AppColors
isimli bir sınıf tanımla.

Sınıftan nesne oluşturulmasını engellemek için
private constructor kullan.

Renkleri static const Color olarak tanımla.

Aşağıdaki renk isimlerini ve HEX değerlerini
değiştirmeden kullan.

- primary → #456B58
- sage → #A8C3A0
- lightSage → #E6F0E3
- secondary → #F3C6D3
- lightPink → #FCE8EE
- favorite → #A44162
- background → #FFFAF7
- surface → #FFFFFF
- textPrimary → #263D32
- textSecondary → #5F7066
- border → #E5E7E5
- success → #38734D
- error → #B3261E
- warning → #946200

Flutter Color değerlerinde tam opaklık için
0xFF ön ekini kullan.

Renk kullanım kuralları:

- Ana işlem butonlarında primary kullan.
- Genel ekran arka planında background kullan.
- Kart ve form yüzeylerinde surface kullan.
- Ana metin ve başlıklarda textPrimary kullan.
- Yardımcı metinlerde textSecondary kullan.
- Favori ikonlarında favorite kullan.
- Filtreleme butonlarında secondary kullan.
- Hayvan kartlarının bilgi alanında lightPink kullan.
- Arama alanlarında lightSage kullan.
- Hata mesajlarında error kullan.

Dosyanın başına P-4.1 yorumunu ekle.
```

### P-4.2 – Uygulama temasının oluşturulması

```text
lib/theme/app_theme.dart dosyasında AppTheme
isimli bir sınıf oluştur.

AppColors sınıfında tanımlanan renkleri kullanarak
Material 3 uyumlu bir açık tema oluştur.

Tema için static ThemeData get lightTheme tanımla.

Aşağıdaki kuralları uygula.

- useMaterial3 değerini true olarak ayarla.
- Brightness.light kullan.
- Genel arka plan rengini AppColors.background yap.
- ColorScheme içerisinde ana ve yardımcı renkleri
  AppColors üzerinden belirle.
- Ana renklerin HEX değerlerini koru.
- Platformun varsayılan yazı tipini kullan.
- Türkçe karakter desteğini koru.
- Harici yazı tipi paketi ekleme.
- Standart ikon boyutunu 24 olarak belirle.
- Etkileşimli alanlarda minimum 48 x 48
  dokunma alanı sağla.
- Sistem yazı boyutu ayarlarını destekle.
- İkon butonlarına erişilebilirlik için
  açıklayıcı etiketler ekle.

TextTheme ayarlarını aşağıdaki şekilde oluştur.

- headlineLarge: 28, FontWeight.w700
- headlineMedium: 24, FontWeight.w700
- titleLarge: 20, FontWeight.w600
- titleMedium: 18, FontWeight.w600
- bodyLarge: 16, FontWeight.w400
- bodyMedium: 14, FontWeight.w400
- bodySmall: 12, FontWeight.w400
- labelLarge: 16, FontWeight.w600

AppBar tasarımı:

- Kırık beyaz arka plan
- Koyu yeşil başlık ve ikonlar
- Gölge yüksekliği 0
- Başlık boyutu 20
- Başlık kalınlığı FontWeight.w600

Ana buton tasarımı:

- AppColors.primary arka plan
- Beyaz metin
- Minimum yükseklik 52
- Köşe yarıçapı 16
- Yazı boyutu 16
- FontWeight.w600

İkincil buton tasarımı:

- Beyaz veya şeffaf arka plan
- AppColors.primary kenarlık
- AppColors.primary metin
- Minimum yükseklik 52
- Köşe yarıçapı 16

Form alanı tasarımı:

- Beyaz arka plan
- Köşe yarıçapı 16
- Normal durumda AppColors.border kenarlık
- Odaklanıldığında AppColors.primary kenarlık
- Hata durumunda AppColors.error kenarlık
- Yatay iç boşluk 16
- Dikey iç boşluk 16

Kart tasarımı:

- Beyaz arka plan
- Köşe yarıçapı 20
- Hafif gölge
- Gereksiz renk filtresi kullanma.

NavigationBar tasarımı:

- Beyaz arka plan
- Seçili öğede açık adaçayı yeşili gösterge
- Seçili ikonda koyu adaçayı yeşili
- Seçili olmayan ikonlarda gri yeşil
- Okunabilir Türkçe sekme isimleri

Tema ayarlarını ilgili ThemeData bileşenleri
üzerinden merkezi olarak tanımla.

Mevcut lib/main.dart dosyasında MaterialApp
temasını AppTheme.lightTheme olarak değiştir.

Mevcut Supabase başlangıç işlemlerini,
PatiYuvaApp sınıfını ve StartScreen ekranını koru.

Dosyaların başına ilgili prompt numarasını ekle.
```

### P-4.3 – Ortak buton bileşenleri

```text
lib/widgets/ klasöründe aşağıdaki iki ortak
buton bileşenini oluştur.

1. primary_button.dart
Sınıf: PrimaryButton

2. secondary_button.dart
Sınıf: SecondaryButton

Her iki bileşen de StatelessWidget olsun.

Constructor parametreleri:

- String text
- VoidCallback? onPressed
- bool isLoading

text ve onPressed parametreleri required olsun.
isLoading varsayılan olarak false olsun.

PrimaryButton için ElevatedButton kullan.
SecondaryButton için OutlinedButton kullan.

Tasarım kuralları:

- AppTheme içerisinde tanımlanan stilleri kullan.
- Minimum yükseklik 52 olsun.
- Köşe yarıçapı 16 olsun.
- Kullanılabilir yatay genişliği doldursun.
- Metin ortalanmış şekilde gösterilsin.
- isLoading true olduğunda işlem göstergesi göster.
- İşlem göstergesi 22 birim boyutunda olsun.
- Yüklenme sırasında buton devre dışı bırakılsın.
- onPressed null olduğunda devre dışı çalışsın.
- Birden fazla ekranda kullanılabilecek yapıda olsun.

Dosyaların başına P-4.3 yorumunu ekle.
```

### P-4.4 – Ortak metin giriş alanı

```text
lib/widgets/app_text_field.dart dosyasında
AppTextField isimli ortak form bileşeni oluştur.

Şifre görünürlüğü gibi yerel durumların yönetilmesi
için StatefulWidget kullan.

TextFormField bileşenini temel al.

Aşağıdaki constructor parametrelerini destekle.

- TextEditingController controller
- String label
- String? hint
- IconData? prefixIcon
- bool obscureText
- TextInputType? keyboardType
- String? Function(String?)? validator
- int maxLines
- bool enabled

controller ve label parametreleri required olsun.

Varsayılan değerler:

- obscureText false
- maxLines 1
- enabled true

Tasarım ve davranış kuralları:

- AppTheme form alanı stilini kullan.
- Minimum yükseklik 56 olsun.
- Köşe yarıçapı 16 olsun.
- İsteğe bağlı başlangıç ikonu destekle.
- Şifre alanlarında gösterme ve gizleme ikonu kullan.
- Şifre alanlarında tek satır kullan.
- Doğrulama hatalarını alanın altında göster.
- Hata mesajları Türkçe olsun.
- Dışarıdan alınan controller nesnesini bileşen
  içerisinde dispose etme.
- Form alanında veritabanı işlemi gerçekleştirme.

Dosyanın başına P-4.4 yorumunu ekle.
```

### P-4.5 – Yüklenme, hata ve boş durum bileşenleri

```text
Uygulamanın farklı ekranlarında kullanılabilecek
ortak durum bileşenleri oluştur.

1. lib/widgets/loading_view.dart
Sınıf: LoadingView

- StatelessWidget kullan.
- CircularProgressIndicator göster.
- Gösterge rengini AppColors.primary yap.
- İsteğe bağlı String? message parametresi al.
- İçeriği ortala.

2. lib/widgets/error_view.dart
Sınıf: ErrorView

- StatelessWidget kullan.
- Hata ikonu göster.
- String message parametresi required olsun.
- VoidCallback? onRetry parametresi al.
- onRetry verilmişse Tekrar Dene butonu göster.
- Teknik hata detaylarını kullanıcıya gösterme.
- Hata ikonunda AppColors.error kullan.

3. lib/widgets/empty_view.dart
Sınıf: EmptyView

- StatelessWidget kullan.
- String message parametresi required olsun.
- İsteğe bağlı IconData icon parametresi al.
- Varsayılan ikon Icons.pets olsun.
- İsteğe bağlı String? actionText parametresi al.
- İsteğe bağlı VoidCallback? onAction parametresi al.
- actionText ve onAction birlikte verilmişse
  ilgili işlem butonunu göster.

Bütün bileşenlerde aşağıdaki kuralları uygula.

- Ortak tema renklerini kullan.
- Türkçe metinleri destekle.
- İçeriği ortalanmış göster.
- Standart yatay boşluk olarak 20 kullan.
- Küçük ekranlarda taşma oluşmasını engelle.
- Gereksiz bağımlılık ekleme.

Dosyaların başına P-4.5 yorumunu ekle.
```

### P-4.6 – Başlangıç ekranının tasarlanması

```text
Mevcut lib/screens/start_screen.dart dosyasındaki
StartScreen ekranını PatiYuva tasarımına uygun
şekilde düzenle.

StartScreen bir StatelessWidget olarak kalsın.

Tasarım özellikleri:

- Scaffold kullan.
- SafeArea kullan.
- Arka plan rengi AppColors.background olsun.
- Column içerisinde mainAxisSize değerini
  MainAxisSize.min olarak ayarla.
- İçerik yatay ve dikey olarak ortalansın.

- Üst bölümde 120 x 120 boyutunda dairesel
  bir alan oluştur.
- Dairesel alanın arka planı AppColors.lightPink olsun.
- Dairenin merkezinde Icons.pets ikonunu kullan.
- Pati ikonunun boyutu 68 olsun.
- Pati ikonunun rengi AppColors.primary olsun.
- İkon ile uygulama adı arasında 20 birim boşluk bırak.
- Uygulama adı PatiYuva olsun.
- Uygulama adı 28 boyutunda ve FontWeight.w700
  kalınlığında olsun.
- Uygulama adı AppColors.textPrimary renginde olsun.
- Uygulama adının altında 8 birim boşluk bırak.
- Açıklama olarak "Her pati bir yuva hak eder."
  metnini göster.
- Açıklama boyutu 14 olsun.
- Açıklama renginde AppColors.textSecondary kullan.

Bu aşamada giriş butonu, kayıt formu, hayvan
listesi, navigasyon veya otomatik ekran geçişi
ekleme.

Harici görsel ve animasyon paketi kullanma.

Mevcut başlangıç ekranı widget testini koru.

Dosyanın başına P-4.6 yorumunu ekle.
```

### P-4.7 – Tema ve ortak bileşen testleri

```text
P-4.1 ile P-4.6 arasında oluşturulan tema ve
ortak arayüz bileşenleri için widget testleri yaz.

Testleri test/theme_widgets_test.dart
dosyasında oluştur.

flutter_test paketini kullan.

Aşağıdaki test senaryolarını uygula.

1. Uygulama açık tema kullanmalıdır.
2. Ana tema rengi AppColors.primary olmalıdır.
3. PrimaryButton verilen metni göstermelidir.
4. PrimaryButton tıklandığında ilgili fonksiyon
   çalışmalıdır.
5. Yüklenme durumundaki PrimaryButton tekrar
   tıklanamamalıdır.
6. SecondaryButton verilen metni göstermelidir.
7. AppTextField verilen etiketi göstermelidir.
8. AppTextField doğrulama hatasını göstermelidir.
9. Şifre alanında görünürlük değiştirilebilmelidir.
10. LoadingView işlem göstergesi göstermelidir.
11. ErrorView hata mesajını göstermelidir.
12. ErrorView tekrar deneme işlemini çalıştırmalıdır.
13. EmptyView boş durum mesajını göstermelidir.
14. StartScreen içerisinde pati ikonu görünmelidir.
15. StartScreen içerisinde uygulama sloganı
    görünmelidir.

Testlerde gerçek Supabase bağlantısı kullanma.

Mevcut 27 otomatik testi koru.

Aşağıdaki komutları çalıştır.

dart format lib/ test/
flutter analyze
flutter test

Analiz ve test sonuçlarını raporla.
Çalıştırılmayan testleri başarılı olarak bildirme.
```

## Kabul Kriterleri

- AC-4.1 Belirlenen 14 renk AppColors sınıfında
  tanımlanmalıdır.
- AC-4.2 Uygulama Material 3 açık tema kullanmalıdır.
- AC-4.3 Tema ayarları merkezi olarak yönetilmelidir.
- AC-4.4 Ortak buton bileşenleri oluşturulmalıdır.
- AC-4.5 Ortak form alanı oluşturulmalıdır.
- AC-4.6 Yüklenme, hata ve boş durum bileşenleri
  oluşturulmalıdır.
- AC-4.7 Başlangıç ekranı belirlenen tasarıma
  uygun olmalıdır.
- AC-4.8 Mevcut Supabase yapılandırması korunmalıdır.
- AC-4.9 Küçük ekranlarda içerik taşması olmamalıdır.
- AC-4.10 Kod analizinde hata ve uyarı bulunmamalıdır.
- AC-4.11 Mevcut testler başarılı olmalıdır.
- AC-4.12 Yeni oluşturulan 15 test başarılı olmalıdır.

## Kapsam Dışı

- Giriş ve kayıt işlemleri
- Kimlik doğrulama ekranları
- Hayvan listeleme ve detay ekranları
- Hayvan kartlarının geliştirilmesi
- Alt navigasyonun işlevsel olarak oluşturulması
- Veritabanı sorguları
- Karanlık tema
- Animasyonlar

## Beklenen Çıktılar

- lib/theme/app_colors.dart
- lib/theme/app_theme.dart
- lib/widgets/primary_button.dart
- lib/widgets/secondary_button.dart
- lib/widgets/app_text_field.dart
- lib/widgets/loading_view.dart
- lib/widgets/error_view.dart
- lib/widgets/empty_view.dart
- lib/screens/start_screen.dart
- lib/main.dart
- test/theme_widgets_test.dart

## İlgili Testler

Tema ayarları, ortak butonların davranışları,
form doğrulamaları, durum bileşenleri ve başlangıç
ekranı widget testleri ile kontrol edilecektir.